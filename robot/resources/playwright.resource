*** Settings ***
Library     Browser    timeout=5s
Library     String
Resource    portfolio.resource

*** Variables ***
${HEADLESS}    ${False}

*** Keywords ***
Open Playwright Browser
    Connect To API
    New Browser    chromium    headless=${HEADLESS}    channel=chrome

Open Order Page For New Customer
    [Arguments]    ${cash}=1000.00
    Create Customer    ${cash}
    New Page    ${BASE_URL}/?customer=${CUSTOMER_ID}
    Get Text    id=cash    ==    ${cash}

Buy Fund
    [Arguments]    ${fund}    ${quantity}
    Select Options By    id=fund    value    ${fund}
    Fill Text    id=quantity    ${quantity}
    Click    id=buy

Calculate Order Amount
    [Arguments]    ${fund}    ${quantity}
    ${option}=    Get Text    css=#fund option[value=${fund}]
    ${prices}=    Get Regexp Matches    ${option}    \\d+\\.\\d+
    ${amount}=    Evaluate    str(decimal.Decimal('${prices}[0]') * ${quantity})
    RETURN    ${amount}

Calculate Remaining Cash
    [Arguments]    ${cash}    ${amount}
    ${remaining}=    Evaluate    str(decimal.Decimal('${cash}') - decimal.Decimal('${amount}'))
    RETURN    ${remaining}