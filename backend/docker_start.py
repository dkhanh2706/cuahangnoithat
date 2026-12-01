"""Container entry point: prepare the database, then serve the API."""
import os
import secrets
from pathlib import Path

import uvicorn

from setup_project import prepare_data

if not os.getenv("SECRET_KEY"):
    # Generated once and kept in a volume, so no shared signing key ships with the project.
    key_file = Path("secrets/secret_key")
    if not key_file.exists():
        key_file.parent.mkdir(exist_ok=True)
        key_file.write_text(secrets.token_hex(32))
    os.environ["SECRET_KEY"] = key_file.read_text().strip()

prepare_data()
# One worker: live chat sessions are held in memory.
uvicorn.run("main:app", host="0.0.0.0", port=8000)
