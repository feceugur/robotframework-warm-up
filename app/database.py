"""All SQL is in this file."""
import sqlite3
from decimal import Decimal
from pathlib import Path

DB_FILE = Path(__file__).parent / "portfolio.db"


def connect():
    return sqlite3.connect(DB_FILE)


def lock(con):
    """Other writers wait until this transaction ends."""
    con.execute("BEGIN IMMEDIATE")


def reset():
    with connect() as con:
        con.executescript("""
            DROP TABLE IF EXISTS orders;
            DROP TABLE IF EXISTS customers;
            CREATE TABLE customers (
                id INTEGER PRIMARY KEY,
                name TEXT NOT NULL,
                cash TEXT NOT NULL
            );
            CREATE TABLE orders (
                id INTEGER PRIMARY KEY,
                customer_id INTEGER NOT NULL REFERENCES customers(id),
                fund TEXT NOT NULL,
                side TEXT NOT NULL,
                quantity INTEGER NOT NULL,
                amount TEXT NOT NULL
            );
        """)


def add_customer(con, name, cash):
    return con.execute(
        "INSERT INTO customers (name, cash) VALUES (?, ?)", (name, str(cash))
    ).lastrowid


def get_cash(con, customer_id):
    row = con.execute("SELECT cash FROM customers WHERE id = ?", (customer_id,)).fetchone()
    return Decimal(row[0]) if row else None


def set_cash(con, customer_id, cash):
    con.execute("UPDATE customers SET cash = ? WHERE id = ?", (str(cash), customer_id))


def add_order(con, customer_id, fund, side, quantity, amount):
    return con.execute(
        "INSERT INTO orders (customer_id, fund, side, quantity, amount) VALUES (?, ?, ?, ?, ?)",
        (customer_id, fund, side, quantity, str(amount)),
    ).lastrowid


def get_positions(con, customer_id):
    """Buys add to the position, sells reduce it."""
    rows = con.execute(
        """
        SELECT fund, SUM(CASE WHEN side = 'BUY' THEN quantity ELSE -quantity END) AS held
        FROM orders
        WHERE customer_id = ?
        GROUP BY fund
        HAVING SUM(CASE WHEN side = 'BUY' THEN quantity ELSE -quantity END) <> 0
        """,
        (customer_id,),
    )
    return dict(rows.fetchall())
