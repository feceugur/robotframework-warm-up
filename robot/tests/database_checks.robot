*** Settings ***
Documentation     The API answer can look correct while the saved data is wrong, so these tests use SQL.
Resource          ../resources/database.resource
Suite Setup       Connect To API And Database
Suite Teardown    Disconnect From Database
Test Setup        Create Customer    cash=1000.00
Test Tags         database

*** Test Cases ***
Cash Matches The Order History After Many Orders
    Place Order    BUY     10    fund=GLOBAL
    Place Order    BUY     50    fund=GREEN
    Place Order    SELL    4     fund=GLOBAL
    Saved Order Count Should Be    3
    Cash Should Match The Order History    opening_cash=1000.00

Customer Can Sell Shares From An Older Order
    Customer Already Owns Shares    GLOBAL    20    510.00
    Place Order    SELL    5    fund=GLOBAL
    Position Should Be    GLOBAL    15
    Cash Should Be    1127.50

Rejected Order Is Not Saved
    Place Order    BUY    40    fund=GLOBAL    status=422
    Saved Order Count Should Be    0
