"""API tests: they send real HTTP requests to the running server."""
import pytest


@pytest.mark.smoke
def test_buy_order_updates_cash_and_position(place_order, get_portfolio):
    response = place_order(side="BUY", fund="GLOBAL", quantity=10)

    assert response.status_code == 201
    assert response.json()["amount"] == "255.00"
    assert get_portfolio() == {"cash": "745.00", "positions": {"GLOBAL": 10}}


def test_customer_can_sell_a_part_of_the_position(place_order, get_portfolio):
    place_order(side="BUY", quantity=10)

    response = place_order(side="SELL", quantity=4)

    assert response.status_code == 201
    assert get_portfolio()["positions"] == {"GLOBAL": 6}


def test_fund_disappears_when_everything_is_sold(place_order, get_portfolio):
    place_order(side="BUY", quantity=10)
    place_order(side="SELL", quantity=10)

    assert get_portfolio() == {"cash": "1000.00", "positions": {}}


def test_rejected_order_does_not_change_the_portfolio(place_order, get_portfolio):
    before = get_portfolio()

    response = place_order(quantity=40)  # 1020.00 euros, the customer has 1000.00

    assert response.status_code == 422
    assert response.json()["error"] == "not enough cash"
    assert get_portfolio() == before


@pytest.mark.parametrize("quantity", ["ten", 1.5, None])
def test_quantity_must_be_a_whole_number(place_order, quantity):
    response = place_order(quantity=quantity)

    assert response.status_code == 400
    assert "whole number" in response.json()["error"]


def test_unknown_fund_returns_404(place_order):
    assert place_order(fund="UNKNOWN").status_code == 404
