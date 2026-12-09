from __future__ import annotations

import argparse
import hashlib
import os
import re
import sqlite3
import sys
from datetime import datetime, timezone
from pathlib import Path

DB_DIR = Path(__file__).resolve().parent
ROOT = DB_DIR.parent
MIGRATIONS_DIR = DB_DIR / "migrations"
SEED_DIR = DB_DIR / "seed"
DEFAULT_DB = ROOT / "data" / "techvomeck.db"
MIGRATION_NAME = re.compile(r"^(\d{3})_[a-z0-9_]+(\.sql)?$")  # NNN_name.sql or a folder NNN_name/
PART_NAME = re.compile(r"^\d{2}_[a-z0-9_]+\.sql$")  # file inside a migration folder, e.g. 03_geraet.sql


class MigrationError(Exception):
    """A migration could not be applied or an applied one was changed afterwards."""


def db_path() -> Path:
    return Path(os.environ.get("DATABASE_PATH", DEFAULT_DB))


def connect(path: Path | str | None = None) -> sqlite3.Connection:
    """Open the database. Foreign keys are off by default in SQLite, so every connection must enable them."""
    target = Path(path) if path else db_path()
    target.parent.mkdir(parents=True, exist_ok=True)
    conn = sqlite3.connect(target, isolation_level=None)  # autocommit, we control transactions ourselves
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON")
    return conn


def _read_file(path: Path) -> str:
    # Normalise line endings so the checksum is the same on Windows (Git may convert them) and macOS.
    return path.read_text(encoding="utf-8").replace("\r\n", "\n")


def _read(path: Path) -> str:
    """SQL of a migration. A folder is the concatenation of its files in file name order (01_..., 02_...)."""
    if not path.is_dir():
        return _read_file(path)
    parts = sorted(p for p in path.iterdir() if not p.name.startswith("."))  # ignore .DS_Store etc.
    for part in parts:
        if not PART_NAME.match(part.name):
            raise MigrationError(f"Invalid file name {part.name!r} in {path.name}/, expected e.g. 03_tablename.sql")
    if not parts:
        raise MigrationError(f"Migration folder {path.name}/ is empty")
    return "\n".join(_read_file(part) for part in parts)


def _checksum(sql: str) -> str:
    return hashlib.sha256(sql.encode("utf-8")).hexdigest()


def find_migrations(directory: Path = MIGRATIONS_DIR) -> list[tuple[str, Path]]:
    """All migrations (files or folders), sorted by version."""
    found: dict[str, Path] = {}
    for path in sorted(directory.iterdir()):
        if path.is_file() and path.suffix != ".sql":
            continue
        match = MIGRATION_NAME.match(path.name)
        if not match or path.is_dir() == bool(match.group(2)):
            raise MigrationError(
                f"Invalid migration name {path.name!r}, expected e.g. 002_add_something.sql or a folder 002_add_something/"
            )
        version = match.group(1)
        if version in found:
            raise MigrationError(f"Version {version} exists twice: {found[version].name} and {path.name}")
        found[version] = path
    return sorted(found.items())


def _ensure_bookkeeping(conn: sqlite3.Connection) -> None:
    conn.execute(
        """CREATE TABLE IF NOT EXISTS schema_migrations (
               version     TEXT NOT NULL PRIMARY KEY,
               name        TEXT NOT NULL,
               checksum    TEXT NOT NULL,
               applied_at  TEXT NOT NULL
           )"""
    )


def applied_versions(conn: sqlite3.Connection) -> dict[str, str]:
    _ensure_bookkeeping(conn)
    return {row["version"]: row["checksum"] for row in conn.execute("SELECT version, checksum FROM schema_migrations")}


def _run_in_transaction(conn: sqlite3.Connection, sql: str, label: str) -> None:
    try:
        conn.executescript(f"BEGIN;\n{sql}\nCOMMIT;")
    except sqlite3.Error as exc:
        if conn.in_transaction:
            conn.execute("ROLLBACK")
        raise MigrationError(f"{label} failed and was rolled back: {exc}") from exc


def apply_migrations(conn: sqlite3.Connection, directory: Path = MIGRATIONS_DIR) -> list[str]:
    """Apply every migration that is not applied yet, in order. Returns the applied file names."""
    done = applied_versions(conn)
    applied_now: list[str] = []
    for version, path in find_migrations(directory):
        sql = _read(path)
        checksum = _checksum(sql)
        if version in done:
            if done[version] != checksum:
                raise MigrationError(
                    f"{path.name} was changed after it had been applied. Never edit an applied migration, "
                    "put the change into a new migration file instead."
                )
            continue
        # Transaction control is not allowed (the runner wraps each file in a transaction). A plain BEGIN that opens
        # a trigger body (CREATE TRIGGER ... BEGIN <statements> END) is fine.
        if re.search(
            r"^\s*(BEGIN\s*(;|TRANSACTION\b|DEFERRED\b|IMMEDIATE\b|EXCLUSIVE\b)|COMMIT\b|ROLLBACK\b)",
            sql, re.IGNORECASE | re.MULTILINE,
        ):
            raise MigrationError(f"{path.name} must not contain BEGIN/COMMIT/ROLLBACK, the runner wraps it in a transaction")
        record = (
            "INSERT INTO schema_migrations (version, name, checksum, applied_at) VALUES "
            f"('{version}', '{path.name}', '{checksum}', '{datetime.now(timezone.utc).isoformat(timespec='seconds')}');"
        )
        _run_in_transaction(conn, f"{sql}\n{record}", path.name)
        applied_now.append(path.name)
    return applied_now


def load_seed(conn: sqlite3.Connection, seed_dir: Path = SEED_DIR) -> None:
    """Load all sample data files in alphabetical order (safe to repeat)."""
    for seed_file in sorted(seed_dir.glob("*.sql")):
        _run_in_transaction(conn, _read(seed_file), seed_file.name)
    problems = conn.execute("PRAGMA foreign_key_check").fetchall()
    if problems:
        raise MigrationError(f"Sample data violates foreign keys: {[tuple(p) for p in problems]}")


def status(conn: sqlite3.Connection, directory: Path = MIGRATIONS_DIR) -> list[tuple[str, str]]:
    """List of (file name, 'applied' | 'pending' | 'CHANGED')."""
    done = applied_versions(conn)
    result = []
    for version, path in find_migrations(directory):
        if version not in done:
            result.append((path.name, "pending"))
        elif done[version] != _checksum(_read(path)):
            result.append((path.name, "CHANGED"))
        else:
            result.append((path.name, "applied"))
    return result


def delete_database_files(path: Path) -> None:
    for suffix in ("", "-journal", "-wal", "-shm"):
        Path(str(path) + suffix).unlink(missing_ok=True)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--seed", action="store_true", help="also load the fictional sample data")
    parser.add_argument("--status", action="store_true", help="only show the migration status")
    parser.add_argument("--reset", action="store_true", help="delete the database file first")
    parser.add_argument("--yes", action="store_true", help="do not ask for confirmation (with --reset)")
    args = parser.parse_args(argv)

    path = db_path()
    try:
        if args.reset:
            if not args.yes and input(f"Delete {path} and all data in it? [y/N]: ").strip().lower() not in ("y", "yes", "j", "ja"):
                print("Cancelled, nothing deleted.")
                return 1
            delete_database_files(path)
            print(f"Deleted {path}")

        conn = connect(path)
        try:
            if args.status:
                for name, state in status(conn):
                    print(f"  {state:<8} {name}")
                return 0

            applied = apply_migrations(conn)
            for name in applied:
                print(f"Applied {name}")
            if not applied:
                print("Database is up to date.")
            if args.seed:
                load_seed(conn)
                print("Sample data loaded.")
        finally:
            conn.close()
    except MigrationError as exc:
        print(f"Error: {exc}", file=sys.stderr)
        return 1
    print(f"Database: {path}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
