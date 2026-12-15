import os

import psycopg
from fastapi import FastAPI, HTTPException
from psycopg.rows import dict_row
from pydantic import BaseModel, Field

DATABASE_URL = os.getenv("DATABASE_URL")

app = FastAPI(
    title="DevOps Production Platform API",
    description="REST API for DevOps portfolio project",
    version="1.0.0",
)


class TaskCreate(BaseModel):
    title: str = Field(min_length=1, max_length=255)
    description: str | None = None


def get_connection():
    if not DATABASE_URL:
        raise RuntimeError("DATABASE_URL is not configured")

    return psycopg.connect(
        DATABASE_URL,
        row_factory=dict_row,
        connect_timeout=3,
    )


@app.get("/")
def root():
    return {
        "application": "DevOps Production Platform",
        "status": "running",
        "version": "1.0.0",
    }


@app.get("/health/live")
def liveness():
    return {"status": "alive"}


@app.get("/health/ready")
def readiness():
    try:
        with get_connection() as conn:
            conn.execute("SELECT 1")

        return {
            "status": "ready",
            "database": "connected",
        }

    except psycopg.Error as err:
        raise HTTPException(
            status_code=503,
            detail="Database unavailable",
        ) from err


@app.get("/api/v1/tasks")
def list_tasks():
    try:
        with get_connection() as conn:
            result = conn.execute(
                """
                SELECT id, title, description, completed, created_at
                FROM tasks
                ORDER BY created_at DESC
                """
            ).fetchall()

        return {"items": result}

    except psycopg.Error as err:
        raise HTTPException(
            status_code=503,
            detail="Database error",
        ) from err


@app.post("/api/v1/tasks", status_code=201)
def create_task(task: TaskCreate):
    try:
        with get_connection() as conn:
            result = conn.execute(
                """
                INSERT INTO tasks (title, description)
                VALUES (%s, %s)
                RETURNING id, title, description, completed, created_at
                """,
                (task.title, task.description),
            ).fetchone()

        return result

    except psycopg.Error as err:
        raise HTTPException(
            status_code=503,
            detail="Database error",
        ) from err
