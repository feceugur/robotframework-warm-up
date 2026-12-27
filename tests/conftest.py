"""Shared fixtures. pytest finds this file by itself, no import is needed."""
import pytest
import requests

BASE_URL = "http://localhost:5056"


@pytest.fixture(scope="session")
def api():
    """One HTTP session for all API tests."""
    with requests.Session() as session:
        try:
            session.get(f"{BASE_URL}/health", timeout=2)
        except requests.ConnectionError:
            pytest.fail("The server is not running. Start it with: python -m app.server")
        yield session


@pytest.fixture
def customer(api):
    """A new customer with 1000 euros for each test, so tests are independent."""
    response = api.post(f"{BASE_URL}/customers", json={"name": "Test customer", "cash": "1000.00"})
    assert response.status_code == 201
    return response.json()["id"]


@pytest.fixture
def place_order(api, customer):
    """Return a function, so a test can place more than one order."""

    def _place_order(side="BUY", fund="GLOBAL", quantity=10):
        body = {"customer_id": customer, "side": side, "fund": fund, "quantity": quantity}
        return api.post(f"{BASE_URL}/orders", json=body)

    return _place_order


@pytest.fixture
def get_portfolio(api, customer):
    def _get_portfolio():
        return api.get(f"{BASE_URL}/customers/{customer}/portfolio").json()

    return _get_portfolio
