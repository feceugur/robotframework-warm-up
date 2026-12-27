# Robot Framework warm-up

[![Tests](https://github.com/feceugur/robotframework-warm-up/actions/workflows/tests.yml/badge.svg)](https://github.com/feceugur/robotframework-warm-up/actions/workflows/tests.yml)

Hi! 👋 This is a small project I use to learn the syntax of **pytest** and **Robot Framework**.
I want to feel comfortable when I open a new project: read the code easily and adapt quickly.
It is not finished, and it is not meant to be. I will keep trying different things here.

## What is inside?

A tiny investment API and a simple order page. A customer buys and sells funds, and the tests
check the cash balance and the position.

- **pytest**: unit tests for the business rules and API tests
- **Robot Framework**: API tests, data-driven tests, UI tests and SQL checks with DatabaseLibrary
- **Two UI libraries**: SeleniumLibrary and Browser Library (Playwright), to compare them on the same page
- **GitHub Actions**: runs all tests after every push and keeps the Robot Framework report

## The bug I like most here

What happens if a customer sends five orders at the same moment? I added a test for this risk, and it
failed: a customer with 1000.00 could buy funds for more than 3000.00.

| | |
|---|---|
| Expected | One order is accepted, the others get 422 "not enough cash" |
| Actual | Three or more orders were accepted, but the cash went down only once |
| Severity / priority | Critical / high, because the cash and the position are wrong |
| Root cause | Every request read the same cash before another request saved the new value |
| Fix | The order takes a database lock before it reads the cash (`db.lock` in `server.py`) |

The tests are in `tests/api/test_concurrent_orders.py`. Remove the `db.lock(con)` line, restart the
server and run `pytest -m risk` to see them fail.

```
robotframework-warm-up/
├── app/                               The application under test
│   ├── portfolio.py                   Business rules (plain Python)
│   ├── database.py                    SQL queries (SQLite)
│   ├── server.py                      REST API (Flask, port 5056)
│   └── templates/orders.html          Order page for the UI tests
├── tests/                             pytest
│   ├── conftest.py                    Shared fixtures
│   ├── unit/test_portfolio.py         Business rules, no server needed
│   ├── api/test_orders_api.py         API tests over HTTP
│   └── api/test_concurrent_orders.py  Orders at the same moment
├── robot/                             Robot Framework
│   ├── tests/orders.robot             Main order flows
│   ├── tests/order_rules.robot        Data-driven tests with Test Template
│   ├── tests/ui_orders.robot          UI tests with SeleniumLibrary
│   ├── tests/ui_playwright.robot      UI tests with Browser Library (Playwright)
│   ├── tests/database_checks.robot    SQL test data and reconciliation
│   ├── resources/database.resource    SQL keywords
│   ├── resources/portfolio.resource   Shared API keywords
│   ├── resources/ui.resource          Selenium keywords and locators, like a Page Object
│   ├── resources/playwright.resource  Playwright keywords
│   └── libraries/PortfolioLibrary.py  A keyword written in Python
├── .github/workflows/tests.yml        CI pipeline
├── pytest.ini                         pytest settings and markers
├── robot.toml                         RobotCode settings for VS Code
└── requirements.txt                   Packages
```

## Setup

You need Python 3.11 or newer, and Chrome for the UI tests.

```bash
git clone https://github.com/feceugur/robotframework-warm-up.git
cd robotframework-warm-up
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

## Run

Start the server in one terminal:

```bash
source .venv/bin/activate
python -m app.server
```

Run the tests in another terminal:

```bash
source .venv/bin/activate

pytest tests/unit -v                    # no server needed
pytest -v                               # all pytest tests
pytest -m smoke                         # only the smoke test
pytest -m risk                          # orders at the same moment

robot -d results robot/tests            # all Robot Framework tests
robot -d results -i smoke robot/tests   # only smoke tests
robot -d results -i database robot/tests   # only SQL checks
robot -d results -i ui robot/tests      # only Selenium UI tests
robot -d results -i playwright robot/tests   # only Playwright UI tests
robot -d results -i ui -v BROWSER:headlesschrome robot/tests   # Selenium without a window
robot -d results -i playwright -v HEADLESS:True robot/tests   # Playwright without a window
```

After a Robot Framework run, open `results/log.html` to see every step.

In VS Code with the RobotCode extension, choose **UI tests: step by step** (Selenium) or
**Playwright tests: debug** in Run and Debug to go through the UI tests one keyword at a time.

## Business rules

| Rule | Response when it is broken |
|---|---|
| Quantity must be a whole number | 400 |
| Fund and customer must exist | 404 |
| Quantity must be more than 0 | 422 |
| Order amount must be at least 10.00 | 422 |
| A buy order needs enough cash | 422 |
| A sell order needs enough shares | 422 |

Fund prices: `GLOBAL` 25.50, `GREEN` 4.20.
