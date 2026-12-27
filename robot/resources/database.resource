*** Settings ***
Documentation     SQL keywords. They prepare test data and check what the application really saved.
Library           DatabaseLibrary
Resource          portfolio.resource

*** Variables ***
${DB_FILE}    ${CURDIR}/../../app/portfolio.db

*** Keywords ***
Connect To API And Database
    Connect To API
    Connect To Database    sqlite3    database=${DB_FILE}

Customer Already Owns Shares
    [Documentation]    Prepares old data with SQL, so the test does not need a BUY order first.
    [Arguments]    ${fund}    ${quantity}    ${amount}
    Execute Sql String
    ...    INSERT INTO orders (customer_id, fund, side, quantity, amount) VALUES (${CUSTOMER_ID}, '${fund}', 'BUY', ${quantity}, '${amount}')

Saved Order Count Should Be
    [Arguments]    ${expected}
    ${rows}=    Query    SELECT COUNT(*) FROM orders WHERE customer_id = ${CUSTOMER_ID}
    Should Be Equal As Integers    ${rows}[0][0]    ${expected}

Cash Should Match The Order History
    [Documentation]    Reconciliation: opening cash - buys + sells must be equal to the cash we show.
    [Arguments]    ${opening_cash}
    ${rows}=    Query
    ...    SELECT printf('%.2f', ${opening_cash} - SUM(CASE WHEN side = 'BUY' THEN amount ELSE -amount END)) FROM orders WHERE customer_id = ${CUSTOMER_ID}
    Cash Should Be    ${rows}[0][0]
