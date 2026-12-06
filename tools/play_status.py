"""Read-only Google Play status: lists uploaded bundle version codes and track releases.

Opens a temporary edit, reads it and deletes it, so nothing is published.
Run: python tools/play_status.py
"""
import os
from pathlib import Path

from google.oauth2 import service_account
from googleapiclient.discovery import build

PACKAGE = "flightdyn.rotorcalculator"
key_file = os.environ.get("GOOGLE_PLAY_SERVICE_ACCOUNT_JSON") or os.environ.get("GOOGLE_APPLICATION_CREDENTIALS")
if not key_file or not Path(key_file).is_file():
    raise SystemExit("Set GOOGLE_PLAY_SERVICE_ACCOUNT_JSON to the local service account file.")
KEY = Path(key_file)

creds = service_account.Credentials.from_service_account_file(
    str(KEY), scopes=["https://www.googleapis.com/auth/androidpublisher"]
)
api = build("androidpublisher", "v3", credentials=creds, cache_discovery=False)
edit = api.edits().insert(packageName=PACKAGE, body={}).execute()
try:
    bundles = api.edits().bundles().list(packageName=PACKAGE, editId=edit["id"]).execute().get("bundles", [])
    print("bundles:", [b["versionCode"] for b in bundles])
    tracks = api.edits().tracks().list(packageName=PACKAGE, editId=edit["id"]).execute().get("tracks", [])
    for track in tracks:
        for rel in track.get("releases", []):
            print(f'{track["track"]}: {rel.get("name")} {rel.get("versionCodes")} {rel.get("status")}')
finally:
    api.edits().delete(packageName=PACKAGE, editId=edit["id"]).execute()
