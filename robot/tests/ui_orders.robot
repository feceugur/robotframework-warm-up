*** Settings ***
Documentation     UI tests: they use the order page in a real browser.
Resource          ../resources/ui.resource
Suite Setup       Open Order Browser
Suite Teardown    Close All Browsers
Test Setup        Open Order Page For New Customer    cash=1000.00
Test Tags         ui

*** Test Cases ***
Customer Can Buy A Fund On The Page
    [Tags]    smoke
    Buy Fund    GLOBAL    10
    Message Should Be    Order accepted: 255.00 EUR
    Page Should Show Cash    745.00
    Page Should Show Position    GLOBAL    10
    # The same result must be in the backend, not only on the screen
    Cash Should Be    745.00

Fund Disappears From The Page When Everything Is Sold
    Buy Fund    GREEN    50
    Message Should Be    Order accepted: 210.00 EUR
    Page Should Show Position    GREEN    50
    Sell Fund    GREEN    50
    Page Should Show Cash    1000.00
    Page Should Not Show Position    GREEN

Error Is Shown When Cash Is Not Enough
    Buy Fund    GLOBAL    40
    Message Should Be    not enough cash
    Page Should Show Cash    1000.00
    Page Should Not Show Position    GLOBAL

Error Is Shown When Quantity Is Zero
    Buy Fund    GLOBAL    0
    Message Should Be    quantity must be positive
    Page Should Show Cash    1000.00
