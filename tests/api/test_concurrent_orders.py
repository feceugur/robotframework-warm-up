"""Risk: two orders at the same moment must not spend the same money twice."""
from concurrent.futures import ThreadPoolExecutor

import pytest


@pytest.mark.risk
def test_orders_at_the_same_time_cannot_spend_the_same_cash(place_order, get_portfolio):
    # The customer has 1000.00. One order costs 765.00, so only one of the five can be accepted.
    with ThreadPoolExecutor(max_workers=5) as pool:
        responses = list(pool.map(lambda _: place_order(side="BUY", quantity=30), range(5)))

    status_codes = sorted(response.status_code for response in responses)
    assert status_codes == [201, 422, 422, 422, 422]
    assert get_portfolio() == {"cash": "235.00", "positions": {"GLOBAL": 30}}


@pytest.mark.risk
def test_shares_cannot_be_sold_twice_at_the_same_time(place_order, get_portfolio):
    place_order(side="BUY", quantity=10)

    with ThreadPoolExecutor(max_workers=5) as pool:
        responses = list(pool.map(lambda _: place_order(side="SELL", quantity=10), range(5)))

    assert [response.status_code for response in responses].count(201) == 1
    assert get_portfolio() == {"cash": "1000.00", "positions": {}}
