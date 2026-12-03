import os
from collections.abc import AsyncIterator, Iterator
from contextlib import asynccontextmanager

import psycopg
from fastapi import Depends, FastAPI
from psycopg.rows import dict_row
from pydantic import BaseModel

DATABASE_URL = os.environ["DATABASE_URL"]

SCHEMA = """
create table if not exists items (
    id         serial primary key,
    name       text not null,
    created_at timestamptz not null default now()
);
"""


@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    # Create tables on startup
    with psycopg.connect(DATABASE_URL, autocommit=True) as conn:
        conn.execute(SCHEMA)
    yield


app = FastAPI(title="Fullstack API", lifespan=lifespan)


def get_conn() -> Iterator[psycopg.Connection]:
    # One connection per request; the `with` block commits on success
    # and rolls back on error.
    with psycopg.connect(DATABASE_URL, row_factory=dict_row) as conn:
        yield conn


class ItemIn(BaseModel):
    name: str


class Item(BaseModel):
    id: int
    name: str


@app.get("/api/items", response_model=list[Item])
def list_items(conn: psycopg.Connection = Depends(get_conn)):
    return conn.execute("select id, name from items order by id").fetchall()


@app.post("/api/items", response_model=Item, status_code=201)
def create_item(body: ItemIn, conn: psycopg.Connection = Depends(get_conn)):
    return conn.execute(
        "insert into items (name) values (%s) returning id, name",
        (body.name,),
    ).fetchone()
