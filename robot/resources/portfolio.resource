*** Settings ***
Documentation     Shared keywords. Tests use these and do not see HTTP details.
Library           RequestsLibrary
Library           Collections
Library           ../libraries/PortfolioLibrary.py

*** Variables ***
${BASE_URL}       http://localhost:5056
${CUSTOMER_ID}    ${EMPTY}    # Create Customer sets the real ID before each test

*** Keywords ***
Connect To API
    Create Session    api    ${BASE_URL}
    GET On Session    api    /health

Create Customer
    [Documentation]    Creates a new customer and keeps the ID for this test.
    [Arguments]    ${cash}=1000.00
    ${body}=    Create Dictionary    name=Robot customer    cash=${cash}
    ${response}=    POST On Session    api    /customers    json=${body}    expected_status=201
    Set Test Variable    ${CUSTOMER_ID}    ${response.json()}[id]

Place Order
    [Documentation]    Sends an order and checks the status code. Returns the response body.
    [Arguments]    ${side}    ${quantity}    ${fund}=GLOBAL    ${status}=201
    ${quantity}=    Convert To Integer    ${quantity}
    ${body}=    Create Dictionary
    ...    customer_id=${CUSTOMER_ID}    side=${side}    fund=${fund}    quantity=${quantity}
    ${response}=    POST On Session    api    /orders    json=${body}    expected_status=${status}
    RETURN    ${response.json()}

Get Portfolio
    ${response}=    GET On Session    api    /customers/${CUSTOMER_ID}/portfolio
    RETURN    ${response.json()}

Cash Should Be
    [Arguments]    ${expected}
    ${portfolio}=    Get Portfolio
    Should Be Equal    ${portfolio}[cash]    ${expected}

Position Should Be
    [Arguments]    ${fund}    ${expected}
    ${portfolio}=    Get Portfolio
    ${held}=    Get From Dictionary    ${portfolio}[positions]    ${fund}    default=${0}
    Should Be Equal As Integers    ${held}    ${expected}
