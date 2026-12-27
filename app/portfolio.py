"""Business rules. No HTTP and no database here, so unit tests are fast."""
from decimal import ROUND_HALF_UP, Decimal

MIN_ORDER_AMOUNT = Decimal("10.00")


class OrderRejected(Exception):
    """The order breaks a business rule."""


def order_amount(quantity: int, price: Decimal) -> Decimal:
    return (quantity * price).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)


def check_order(side: str, quantity: int, price: Decimal, cash: Decimal, held: int) -> Decimal:
    """Return the order amount, or raise OrderRejected."""
    if side not in ("BUY", "SELL"):
        raise OrderRejected("side must be BUY or SELL")
    if quantity <= 0:
        raise OrderRejected("quantity must be positive")

    amount = order_amount(quantity, price)
    if amount < MIN_ORDER_AMOUNT:
        raise OrderRejected("order amount is below the minimum")
    if side == "BUY" and amount > cash:
        raise OrderRejected("not enough cash")
    if side == "SELL" and quantity > held:
        raise OrderRejected("not enough shares")
    return amount
