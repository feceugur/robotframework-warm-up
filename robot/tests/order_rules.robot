*** Settings ***
Documentation     Data-driven tests: one keyword, many rows of data.
Resource          ../resources/portfolio.resource
Suite Setup       Connect To API
Test Setup        Create Customer    cash=100.00
Test Template     Order Should Be Rejected
Test Tags         rules

*** Test Cases ***         SIDE    QUANTITY    FUND      MESSAGE
Quantity Is Zero           BUY     0           GLOBAL    quantity must be positive
Amount Is Too Small        BUY     2           GREEN     order amount is below the minimum
Cash Is Not Enough         BUY     4           GLOBAL    not enough cash
Shares Are Not Enough      SELL    1           GLOBAL    not enough shares

*** Keywords ***
Order Should Be Rejected
    [Arguments]    ${side}    ${quantity}    ${fund}    ${message}
    ${body}=    Place Order    ${side}    ${quantity}    fund=${fund}    status=422
    Should Be Equal    ${body}[error]    ${message}
    Cash Should Be    100.00
    Position Should Be    ${fund}    0
