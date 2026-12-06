import argparse
import json
import sqlite3
from contextlib import closing
from pathlib import Path


def export_layout(database, snapshot, keys):
    if not database.is_file():
        return

    with closing(sqlite3.connect(database.resolve().as_uri() + "?mode=ro", uri=True)) as db:
        db.execute("BEGIN")
        state = {}
        for key in keys:
            row = db.execute("SELECT value FROM ItemTable WHERE key = ?", (key,)).fetchone()
            if row:
                state[key] = json.loads(row[0])

    content = json.dumps(state, ensure_ascii=False, indent=2, sort_keys=True) + "\n"
    if snapshot.read_text(encoding="utf-8") != content:
        snapshot.write_text(content, encoding="utf-8")


def restore_layout(database, snapshot, keys):
    state = json.loads(snapshot.read_text(encoding="utf-8"))
    if not isinstance(state, dict) or state.keys() - keys:
        raise ValueError("Snapshot contains keys outside the VS Code layout allowlist")
    if not state:
        return

    database.parent.mkdir(parents=True, exist_ok=True)
    with closing(sqlite3.connect(database)) as db, db:
        db.execute("BEGIN IMMEDIATE")
        db.execute("CREATE TABLE IF NOT EXISTS ItemTable (key TEXT UNIQUE ON CONFLICT REPLACE, value BLOB)")
        db.executemany(
            "INSERT INTO ItemTable (key, value) VALUES (?, ?) "
            "ON CONFLICT(key) DO UPDATE SET value = excluded.value",
            ((key, json.dumps(value, ensure_ascii=False, separators=(",", ":"))) for key, value in state.items()),
        )


parser = argparse.ArgumentParser()
parser.add_argument("action", choices=("export", "restore"))
parser.add_argument("profile", type=Path)
parser.add_argument("snapshot", type=Path)
args = parser.parse_args()
database = args.profile / "globalStorage" / "state.vscdb"
keys = set(json.loads(args.snapshot.with_name("ui-layout-keys.json").read_text(encoding="utf-8")))
if args.action == "export":
    export_layout(database, args.snapshot, keys)
else:
    restore_layout(database, args.snapshot, keys)
