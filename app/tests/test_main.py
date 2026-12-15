from fastapi.testclient import TestClient
from src.main import app

client = TestClient(app)


def test_root():
    response = client.get("/")

    assert response.status_code == 200
    assert response.json() == {
        "application": "DevOps Production Platform",
        "status": "running",
        "version": "1.0.0",
    }


def test_liveness():
    response = client.get("/health/live")

    assert response.status_code == 200
    assert response.json() == {"status": "alive"}


def test_create_task_validation():
    response = client.post(
        "/api/v1/tasks",
        json={"title": ""},
    )

    assert response.status_code == 422


def test_create_task_missing_title():
    response = client.post(
        "/api/v1/tasks",
        json={"description": "Missing title"},
    )

    assert response.status_code == 422
