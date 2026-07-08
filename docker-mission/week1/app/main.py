import os
import psycopg2
from fastapi import FastAPI

app = FastAPI()

DB_HOST = os.getenv("DB_HOST", "db")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "mydb")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "pass1234")


@app.get("/")
def read_root():
    return {"message": "Hello from Docker!"}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/db-health")
def db_health():
    try:
        conn = psycopg2.connect(
            host=DB_HOST,
            port=DB_PORT,
            dbname=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD,
            connect_timeout=3,
        )
        conn.close()
        return {"db_status": "connected", "db_host": DB_HOST}
    except Exception as e:
        return {"db_status": "failed", "error": str(e), "db_host": DB_HOST}


@app.post("/notes")
def create_note(content: str = "샘플 노트"):
    conn = psycopg2.connect(
        host=DB_HOST, port=DB_PORT, dbname=DB_NAME,
        user=DB_USER, password=DB_PASSWORD,
    )
    cur = conn.cursor()
    cur.execute(
        "CREATE TABLE IF NOT EXISTS notes (id SERIAL PRIMARY KEY, content TEXT)"
    )
    cur.execute("INSERT INTO notes (content) VALUES (%s) RETURNING id", (content,))
    note_id = cur.fetchone()[0]
    conn.commit()
    cur.close()
    conn.close()
    return {"id": note_id, "content": content}


@app.get("/notes")
def list_notes():
    conn = psycopg2.connect(
        host=DB_HOST, port=DB_PORT, dbname=DB_NAME,
        user=DB_USER, password=DB_PASSWORD,
    )
    cur = conn.cursor()
    cur.execute(
        "CREATE TABLE IF NOT EXISTS notes (id SERIAL PRIMARY KEY, content TEXT)"
    )
    cur.execute("SELECT id, content FROM notes ORDER BY id")
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return [{"id": r[0], "content": r[1]} for r in rows]
