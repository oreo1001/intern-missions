import os
import psycopg2
from fastapi import FastAPI

app = FastAPI()

DB_HOST = os.getenv("DB_HOST", "db")
DB_PORT = os.getenv("DB_PORT", "5432")
DB_NAME = os.getenv("DB_NAME", "mydb")
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASSWORD = os.getenv("DB_PASSWORD", "pass1234")


def get_conn():
    return psycopg2.connect(
        host=DB_HOST, port=DB_PORT, dbname=DB_NAME,
        user=DB_USER, password=DB_PASSWORD,
    )


@app.on_event("startup")
def init_db():
    # 앱이 뜨자마자 DB에 테이블을 만듭니다. DB가 아직 준비 안 됐으면
    # 여기서 바로 예외가 나면서 uvicorn 프로세스가 죽습니다 (재시도 없음).
    conn = get_conn()
    cur = conn.cursor()
    cur.execute(
        "CREATE TABLE IF NOT EXISTS notes (id SERIAL PRIMARY KEY, content TEXT)"
    )
    conn.commit()
    cur.close()
    conn.close()


@app.get("/")
def read_root():
    return {"message": "Hello from Docker!"}


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/db-health")
def db_health():
    try:
        conn = get_conn()
        conn.close()
        return {"db_status": "connected", "db_host": DB_HOST}
    except Exception as e:
        return {"db_status": "failed", "error": str(e), "db_host": DB_HOST}


@app.post("/notes")
def create_note(content: str = "샘플 노트"):
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("INSERT INTO notes (content) VALUES (%s) RETURNING id", (content,))
    note_id = cur.fetchone()[0]
    conn.commit()
    cur.close()
    conn.close()
    return {"id": note_id, "content": content}


@app.get("/notes")
def list_notes():
    conn = get_conn()
    cur = conn.cursor()
    cur.execute("SELECT id, content FROM notes ORDER BY id")
    rows = cur.fetchall()
    cur.close()
    conn.close()
    return [{"id": r[0], "content": r[1]} for r in rows]
