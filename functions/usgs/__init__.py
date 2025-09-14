import logging, os, json, time
import azure.functions as func
import requests, pandas as pd
from datetime import datetime, timezone
import pyarrow as pa, pyarrow.parquet as pq
from azure.identity import DefaultAzureCredential
import fsspec

USGS_URL = "https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_hour.geojson"

def write_parquet_to_adls(df: pd.DataFrame, account: str, container: str):
    cred = DefaultAzureCredential(exclude_interactive_browser_credential=False)
    dt = datetime.now(timezone.utc).strftime("%Y-%m-%d")
    path = f"abfss://{container}@{account}.dfs.core.windows.net/raw/usgs/dt={dt}/part-{time.time()}.parquet"
    fs = fsspec.filesystem("abfs", account_name=account, credential=cred)
    with fs.open(path, "wb") as f:
        table = pa.Table.from_pandas(df)
        pq.write_table(table, f)
    return path

def fetch_usgs():
    r = requests.get(USGS_URL, timeout=30)
    r.raise_for_status()
    data = r.json()
    rows = []
    for f in data.get("features", []):
        prop = f.get("properties", {}) or {}
        geo  = f.get("geometry", {}) or {}
        coords = geo.get("coordinates") or [None, None, None]
        rows.append({
            "id": f.get("id"),
            "time_ms": prop.get("time"),
            "updated_ms": prop.get("updated"),
            "mag": prop.get("mag"),
            "place": prop.get("place"),
            "type": prop.get("type"),
            "status": prop.get("status"),
            "tsunami": prop.get("tsunami"),
            "sig": prop.get("sig"),
            "lng": coords[0],
            "lat": coords[1],
            "depth_km": coords[2],
        })
    return pd.DataFrame(rows)

app = func.FunctionApp(http_auth_level=func.AuthLevel.FUNCTION)

@app.function_name(name="usgs_ingest_http")
@app.route(route="ingest/usgs")
def run_http(req: func.HttpRequest) -> func.HttpResponse:
    try:
        df = fetch_usgs()
        if df.empty:
            return func.HttpResponse(json.dumps({"status":"no_data"}), status_code=200)
        account = os.environ["ADLS_ACCOUNT"]
        container = os.environ.get("ADLS_CONTAINER", "lake")
        path = write_parquet_to_adls(df, account, container)
        return func.HttpResponse(json.dumps({"status":"ok", "rows": len(df), "path": path}), status_code=200)
    except Exception as e:
        logging.exception("ingest failed")
        return func.HttpResponse(json.dumps({"status":"error","message":str(e)}), status_code=500)
