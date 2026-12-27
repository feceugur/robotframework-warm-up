"""Unit tests: only the business rules. The server does not need to run."""
from decimal import Decimal

import pytest

from app.portfolio import OrderRejected, check_order, order_amount


def test_order_amount_is_quantity_times_price():
    assert order_amount(3, Decimal("25.50")) == Decimal("76.50")


@pytest.mark.parametrize(
    "price, expected",
    [
        ("10.004", "10.00"),
        ("10.005", "10.01"),
    ],
    ids=["rounds down", "rounds half up"],
)
def test_order_amount_is_rounded_to_cents(price, expected):
    assert order_amount(1, Decimal(price)) == Decimal(expected)


@pytest.mark.parametrize("price", ["10.00", "10.01"])
def test_amount_at_or_above_minimum_is_accepted(price):
    amount = check_order("BUY", 1, Decimal(price), cash=Decimal("100"), held=0)
    assert amount == Decimal(price)


@pytest.mark.parametrize(
    "side, quantity, price, message",
    [
        ("HOLD", 1, "20.00", "side must be"),
        ("BUY", 0, "20.00", "quantity must be positive"),
        ("BUY", 1, "9.99", "below the minimum"),
        ("BUY", 6, "20.00", "not enough cash"),
        ("SELL", 4, "20.00", "not enough shares"),
    ],
)
def test_order_that_breaks_a_rule_is_rejected(side, quantity, price, message):
    with pytest.raises(OrderRejected, match=message):
        check_order(side, quantity, Decimal(price), cash=Decimal("100"), held=3)
