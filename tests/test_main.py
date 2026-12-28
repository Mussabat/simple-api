import pytest
from fastapi.testclient import TestClient

from app.main import APP_VERSION, app, tasks

client = TestClient(app)


@pytest.fixture(autouse=True)
def clear_tasks():
    tasks.clear()


def test_health():
    response = client.get("/health")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_version():
    response = client.get("/version")
    assert response.status_code == 200
    assert response.json() == {"version": APP_VERSION}


def test_list_tasks_starts_empty():
    response = client.get("/tasks")
    assert response.status_code == 200
    assert response.json() == []


def test_create_task():
    response = client.post(
        "/tasks", json={"title": "Buy milk", "description": "2 litres"}
    )
    assert response.status_code == 201
    task = response.json()
    assert task["title"] == "Buy milk"
    assert task["description"] == "2 litres"
    assert client.get("/tasks").json() == [task]


def test_create_task_without_description():
    response = client.post("/tasks", json={"title": "Buy milk"})
    assert response.status_code == 201
    assert response.json()["description"] is None


@pytest.mark.parametrize("body", [{}, {"title": ""}])
def test_create_task_rejects_invalid_title(body):
    response = client.post("/tasks", json=body)
    assert response.status_code == 422
    assert client.get("/tasks").json() == []


def test_delete_task():
    first = client.post("/tasks", json={"title": "First"}).json()
    second = client.post("/tasks", json={"title": "Second"}).json()
    response = client.delete(f"/tasks/{first['id']}")
    assert response.status_code == 204
    assert client.get("/tasks").json() == [second]


def test_delete_missing_task():
    response = client.delete("/tasks/999")
    assert response.status_code == 404
    assert response.json() == {"detail": "Task not found"}
