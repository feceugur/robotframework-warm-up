*** Settings ***
Documentation     Keywords for the order page. Locators are only here, like in a Page Object.
Library           SeleniumLibrary    timeout=5s
Resource          portfolio.resource

*** Variables ***
${BROWSER}            chrome    # No window: robot -v BROWSER:headlesschrome ...
${FUND_LIST}          id:fund
${QUANTITY_FIELD}     id:quantity
${CASH_TEXT}          id:cash
${MESSAGE_TEXT}       id:message

*** Keywords ***
Open Order Browser
    [Documentation]    Checks the API first, then opens one browser for all tests in the file.
    Connect To API
    Open Browser    about:blank    ${BROWSER}

Open Order Page For New Customer
    [Documentation]    Creates the customer with the API, because it is faster than the UI.
    [Arguments]    ${cash}=1000.00
    Create Customer    cash=${cash}
    Go To    ${BASE_URL}/?customer=${CUSTOMER_ID}
    Wait Until Element Contains    ${CASH_TEXT}    ${cash}

Buy Fund
    [Arguments]    ${fund}    ${quantity}
    Fill Order Form    ${fund}    ${quantity}
    Click Button    id:buy

Sell Fund
    [Arguments]    ${fund}    ${quantity}
    Fill Order Form    ${fund}    ${quantity}
    Click Button    id:sell

Fill Order Form
    [Arguments]    ${fund}    ${quantity}
    Select From List By Value    ${FUND_LIST}    ${fund}
    Input Text    ${QUANTITY_FIELD}    ${quantity}

Message Should Be
    [Documentation]    Waits, because the page sends the order in the background.
    [Arguments]    ${expected}
    Wait Until Element Contains    ${MESSAGE_TEXT}    ${expected}
    Element Text Should Be    ${MESSAGE_TEXT}    ${expected}

Page Should Show Cash
    [Arguments]    ${expected}
    Wait Until Element Contains    ${CASH_TEXT}    ${expected}
    Element Text Should Be    ${CASH_TEXT}    ${expected}

Page Should Show Position
    [Arguments]    ${fund}    ${quantity}
    Element Text Should Be    css:#position-${fund} td:nth-child(2)    ${quantity}

Page Should Not Show Position
    [Arguments]    ${fund}
    Page Should Not Contain Element    id:position-${fund}
