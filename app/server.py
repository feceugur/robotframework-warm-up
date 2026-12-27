"""The application under test: a very small investment API.

Start it from the project folder:  python -m app.server
"""
from decimal import Decimal

from flask import Flask, jsonify, render_template, request

from app import database as db
from app.portfolio import OrderRejected, check_order

PRICES = {"GLOBAL": Decimal("25.50"), "GREEN": Decimal("4.20")}

app = Flask(__name__)


@app.get("/")
def order_page():
    """The web page for the UI tests. Open it as /?customer=1"""
    return render_template("orders.html")


@app.get("/health")
def health():
    return jsonify(status="UP")


@app.post("/customers")
def create_customer():
    body = request.get_json()
    with db.connect() as con:
        customer_id = db.add_customer(con, body["name"], Decimal(body["cash"]))
    return jsonify(id=customer_id), 201


@app.post("/orders")
def create_order():
    body = request.get_json()
    price = PRICES.get(body.get("fund"))
    if price is None:
        return jsonify(error="unknown fund"), 404
    if type(body.get("quantity")) is not int:
        return jsonify(error="quantity must be a whole number"), 400

    with db.connect() as con:
        db.lock(con)  # one order at a time, so two orders cannot use the same cash
        customer_id, fund = body.get("customer_id"), body["fund"]
        cash = db.get_cash(con, customer_id)
        if cash is None:
            return jsonify(error="unknown customer"), 404
        held = db.get_positions(con, customer_id).get(fund, 0)
        try:
            amount = check_order(body.get("side"), body["quantity"], price, cash, held)
        except OrderRejected as error:
            return jsonify(error=str(error)), 422

        new_cash = cash - amount if body["side"] == "BUY" else cash + amount
        db.set_cash(con, customer_id, new_cash)
        order_id = db.add_order(con, customer_id, fund, body["side"], body["quantity"], amount)
    return jsonify(id=order_id, amount=str(amount)), 201


@app.get("/customers/<int:customer_id>/portfolio")
def portfolio(customer_id):
    with db.connect() as con:
        cash = db.get_cash(con, customer_id)
        if cash is None:
            return jsonify(error="unknown customer"), 404
        return jsonify(cash=str(cash), positions=db.get_positions(con, customer_id))


if __name__ == "__main__":
    db.reset()
    app.run(port=5056)
