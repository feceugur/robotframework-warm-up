*** Settings ***
Documentation     Main order flows, written as business steps.
Resource          ../resources/portfolio.resource
Suite Setup       Connect To API
Test Setup        Create Customer    cash=1000.00
Test Tags         orders

*** Test Cases ***
Buy Order Updates Cash And Position
    [Tags]    smoke
    ${order}=    Place Order    BUY    10
    Should Be Equal    ${order}[amount]    255.00
    Cash Should Be    745.00
    Position Should Be    GLOBAL    10

Customer Can Sell A Part Of The Position
    Place Order    BUY    10
    Place Order    SELL    4
    Position Should Be    GLOBAL    6

Two Different Funds Are Kept Separately
    ${first}=     Place Order    BUY    10    fund=GLOBAL
    ${second}=    Place Order    BUY    50    fund=GREEN
    Position Should Be    GLOBAL    10
    Position Should Be    GREEN    50
    ${expected}=    Calculate Remaining Cash    1000.00    ${first}[amount]    ${second}[amount]
    Cash Should Be    ${expected}
