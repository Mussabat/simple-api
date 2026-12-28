from itertools import count

from fastapi import FastAPI, HTTPException, status
from pydantic import BaseModel, Field

APP_VERSION = "0.3.0"

app = FastAPI(title="Simple Task Management API", version=APP_VERSION)


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/version")
def version():
    return {"version": APP_VERSION}


class TaskCreate(BaseModel):
    title: str = Field(min_length=1)
    description: str | None = None


class Task(TaskCreate):
    id: int


tasks: dict[int, Task] = {}
next_id = count(1)


@app.get("/tasks")
def list_tasks() -> list[Task]:
    return list(tasks.values())


@app.post("/tasks", status_code=status.HTTP_201_CREATED)
def create_task(new_task: TaskCreate) -> Task:
    task = Task(id=next(next_id), **new_task.model_dump())
    tasks[task.id] = task
    return task


@app.delete("/tasks/{id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(id: int) -> None:
    if id not in tasks:
        raise HTTPException(status_code=404, detail="Task not found")
    del tasks[id]
