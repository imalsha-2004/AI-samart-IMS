import mysql.connector
from config import DB_CONFIG


def get_connection():
    try:
        return mysql.connector.connect(**DB_CONFIG)
    except mysql.connector.Error as e:
        print(f"[DB] Connection error: {e}")
        return None


def fetch_all(cursor, sql, params=None):
    cursor.execute(sql, params or ())
    return cursor.fetchall()


def fetch_one(cursor, sql, params=None):
    cursor.execute(sql, params or ())
    return cursor.fetchone()


def query_dict(sql, params=None):
    conn = get_connection()
    if not conn:
        return []
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute(sql, params or ())
        rows = cursor.fetchall()
        cursor.close()
        return rows
    except mysql.connector.Error as e:
        print(f"[DB] Query error: {e}")
        return []
    finally:
        if conn.is_connected():
            conn.close()


def query_dict_one(sql, params=None):
    rows = query_dict(sql, params)
    return rows[0] if rows else None


def execute(sql, params=None):
    conn = get_connection()
    if not conn:
        return False
    try:
        cursor = conn.cursor()
        cursor.execute(sql, params or ())
        conn.commit()
        cursor.close()
        return True
    except mysql.connector.Error as e:
        print(f"[DB] Execute error: {e}")
        return False
    finally:
        if conn.is_connected():
            conn.close()
