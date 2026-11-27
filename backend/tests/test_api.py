"""API tests. They use a temporary in-memory SQLite database, never the real PostgreSQL."""
import os
import sys

os.environ.setdefault("DATABASE_URL", "sqlite://")
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.exc import OperationalError
from sqlalchemy.orm import sessionmaker
from sqlalchemy.pool import StaticPool

from database import Base, get_db
from main import app
from models import CategoryModel

DEFAULT_CATEGORIES = ["Tacos", "Seafood", "Snacks", "Desserts", "Drinks", "Other"]


@pytest.fixture
def client():
    """Fresh database with the 6 default categories for every test."""
    engine = create_engine("sqlite://", connect_args={"check_same_thread": False}, poolclass=StaticPool)
    Base.metadata.create_all(bind=engine)
    TestingSession = sessionmaker(autocommit=False, autoflush=False, bind=engine)
    with TestingSession() as db:
        db.add_all([CategoryModel(id=i + 1, name=n) for i, n in enumerate(DEFAULT_CATEGORIES)])
        db.commit()

    def override_get_db():
        db = TestingSession()
        try:
            yield db
        finally:
            db.close()

    app.dependency_overrides[get_db] = override_get_db
    yield TestClient(app)
    app.dependency_overrides.clear()


def spot_body(**changes):
    """Valid request body for POST /spots, with optional changes."""
    body = {
        "name": "Tacos Don Pepe",
        "review": "Best pastor in town",
        "latitude": 20.9674,
        "longitude": -89.5926,
        "category_name": "Tacos",
        "created_at": "2026-11-27T10:00:00",
        "first_visit": {"visit_date": "2026-11-26", "price": 85.5, "would_return": True},
    }
    body.update(changes)
    return body


def test_list_categories(client):
    response = client.get("/api/v1/categories")
    assert response.status_code == 200
    assert [c["name"] for c in response.json()] == DEFAULT_CATEGORIES


def test_create_spot_with_existing_category(client):
    response = client.post("/api/v1/spots", json=spot_body())
    assert response.status_code == 201
    data = response.json()
    assert data["category_name"] == "Tacos"
    assert len(data["visits"]) == 1
    assert data["visits"][0]["price"] == 85.5
    assert len(client.get("/api/v1/categories").json()) == 6


def test_create_spot_creates_new_category(client):
    response = client.post("/api/v1/spots", json=spot_body(category_name="Tamales"))
    assert response.status_code == 201
    assert response.json()["category_name"] == "Tamales"
    names = [c["name"] for c in client.get("/api/v1/categories").json()]
    assert "Tamales" in names


def test_category_name_ignores_case(client):
    response = client.post("/api/v1/spots", json=spot_body(category_name="tacos"))
    assert response.json()["category_name"] == "Tacos"
    assert len(client.get("/api/v1/categories").json()) == 6


def test_negative_price_is_rejected(client):
    body = spot_body(first_visit={"visit_date": "2026-11-26", "price": -5, "would_return": True})
    assert client.post("/api/v1/spots", json=body).status_code == 422


def test_missing_name_is_rejected(client):
    assert client.post("/api/v1/spots", json=spot_body(name="")).status_code == 422


def test_list_and_get_spots(client):
    created = client.post("/api/v1/spots", json=spot_body()).json()
    listed = client.get("/api/v1/spots").json()
    assert [s["id"] for s in listed] == [created["id"]]
    assert client.get(f"/api/v1/spots/{created['id']}").json()["name"] == "Tacos Don Pepe"


def test_get_missing_spot_returns_404(client):
    assert client.get("/api/v1/spots/999").status_code == 404


def test_add_visit(client):
    spot_id = client.post("/api/v1/spots", json=spot_body()).json()["id"]
    visit = {"visit_date": "2026-11-27", "price": 90, "would_return": False}
    assert client.post(f"/api/v1/spots/{spot_id}/visits", json=visit).status_code == 201
    assert len(client.get(f"/api/v1/spots/{spot_id}").json()["visits"]) == 2


def test_add_visit_to_missing_spot_returns_404(client):
    visit = {"visit_date": "2026-11-27", "price": 90, "would_return": False}
    assert client.post("/api/v1/spots/999/visits", json=visit).status_code == 404


def test_database_down_returns_503(client):
    def broken_db():
        raise OperationalError("SELECT 1", {}, Exception("connection refused"))
        yield  # pragma: no cover

    app.dependency_overrides[get_db] = broken_db
    response = client.get("/api/v1/spots")
    assert response.status_code == 503
    assert "not available" in response.json()["detail"]
