import os
from contextlib import contextmanager

import pymysql


@contextmanager
def transaction():
    conn = pymysql.connect(
        host=os.environ.get("DB_HOST", "roombook-db-svc"),
        port=int(os.environ.get("DB_PORT", "3306")),
        user=os.environ["DB_USER"],
        password=os.environ["DB_PASS"],
        database=os.environ.get("DB_NAME", "roombook_db"),
        charset="utf8mb4",
        cursorclass=pymysql.cursors.DictCursor,
        connect_timeout=3,
    )
    try:
        with conn.cursor() as cur:
            # Setiap SELECT harus melihat booking yang baru di-commit pod lain.
            cur.execute("SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED")
            yield cur
        conn.commit()
    except BaseException:
        conn.rollback()
        raise
    finally:
        conn.close()
