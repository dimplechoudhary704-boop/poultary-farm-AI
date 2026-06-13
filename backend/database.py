import os

from sqlalchemy import create_engine
from sqlalchemy.orm import declarative_base, sessionmaker

DB_FILE = os.path.join(os.path.dirname(__file__), 'users.db')
SQLALCHEMY_DATABASE_URL = f'sqlite:///{DB_FILE}'

engine = create_engine(
    SQLALCHEMY_DATABASE_URL,
    connect_args={'check_same_thread': False},
    future=True,
)

SessionLocal = sessionmaker(
    bind=engine,
    autoflush=False,
    autocommit=False,
    future=True,
)

Base = declarative_base()


def init_db() -> None:
    import models  # noqa: F401
    import sqlite3
    import shutil
    import time

    # Ensure tables from models exist (will create missing tables but won't alter existing columns)
    Base.metadata.create_all(bind=engine)

    # Check for egg_production schema mismatch (missing expected columns)
    expected_cols = {'date', 'eggs_count'}
    if os.path.exists(DB_FILE):
        try:
            conn = sqlite3.connect(DB_FILE)
            cur = conn.cursor()
            cur.execute("PRAGMA table_info('egg_production')")
            cols = [row[1] for row in cur.fetchall()]
            conn.close()

            if not expected_cols.issubset(set(cols)):
                # Backup current DB before destructive recreate
                backup_path = DB_FILE.replace('.db', '_backup.db')
                if os.path.exists(backup_path):
                    backup_path = DB_FILE.replace('.db', f'_backup_{int(time.time())}.db')
                shutil.copy2(DB_FILE, backup_path)

                # Remove old DB and recreate using models
                try:
                    os.remove(DB_FILE)
                except OSError:
                    pass

                Base.metadata.create_all(bind=engine)

                # Try to seed sample data if a seed module exists
                try:
                    from seed_db import seed_db  # type: ignore
                    seed_db()
                except Exception:
                    # If seeding fails, continue silently; user can run seed manually
                    pass
        except Exception:
            # If any error checking the DB, skip automatic migration to avoid data loss
            pass
