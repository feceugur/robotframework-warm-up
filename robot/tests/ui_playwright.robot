*** Settings ***
Resource    ../resources/playwright.resource
Suite Setup    Open Playwright Browser
Test Setup    Open Order Page For New Customer  cash=1000.00
Test Tags    playwright

*** Test Cases ***
Order Page Opens
    New Page    http://localhost:5056
    Get Title  ==   Investment demo
    Get Text  id=message  ==    unknown customer

Order Page Shows Customer Cash
    Get Title    ==    Investment demo
    Get Text    id=cash    ==    1000.00

Customer Can Buy A Fund
    ${amount}=    Calculate Order Amount    GLOBAL    10
    ${cash}=    Calculate Remaining Cash    1000.00    ${amount}
    Buy Fund    GLOBAL    10
    Get Text    id=message    ==    Order accepted: ${amount} EUR
    Get Text    id=cash    ==    ${cash}
    Get Text    id=position-GLOBAL    contains    10
    Cash Should Be    ${cash}

Error Is Shown When Cash Is Not Enough
    Buy Fund    GLOBAL    40
    Get Text    id=message    ==    not enough cash
    Get Text    id=cash    ==    1000.00
    Get Element Count    id=position-GLOBAL    ==    0
    