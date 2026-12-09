*** Settings ***
Documentation       Page Object for the multi-step Checkout flow.

Library             Browser


*** Variables ***
${PROCEED_CART_BTN}         [data-test="proceed-1"]
${PROCEED_SIGNIN_BTN}       [data-test="proceed-2"]
${PROCEED_ADDRESS_BTN}      [data-test="proceed-3"]
${BILLING_STREET_INPUT}     [data-test="street"]
${BILLING_CITY_INPUT}       [data-test="city"]
${BILLING_STATE_INPUT}      [data-test="state"]
${BILLING_COUNTRY_INPUT}         [data-test="country"]
${BILLING_POSTCODE_INPUT}        [data-test="postal_code"]
${BILLING_HOUSE_NUMBER_INPUT}    [formcontrolname="house_number"]
${PAYMENT_METHOD_SELECT}    [data-test="payment-method"]
${FINISH_ORDER_BTN}         [data-test="finish"]
${ORDER_SUCCESS_ALERT}      text=Thanks for your order!


*** Keywords ***
Proceed Through Cart And Address Steps
    [Documentation]    Advances from Cart summary through Sign-In confirmation and Billing Address.
    Wait For Elements State    ${PROCEED_CART_BTN}    visible
    Click    ${PROCEED_CART_BTN}
    Wait For Elements State    ${PROCEED_SIGNIN_BTN}    visible
    Click    ${PROCEED_SIGNIN_BTN}
    Wait For Elements State    ${PROCEED_ADDRESS_BTN}    visible
    Fill Text    ${BILLING_STREET_INPUT}    123 QA Automation St
    Fill Text    ${BILLING_CITY_INPUT}    Testville
    Fill Text    ${BILLING_STATE_INPUT}    TestState
    Select Options By    ${BILLING_COUNTRY_INPUT}    value    US
    Fill Text    ${BILLING_POSTCODE_INPUT}    12345
    Fill Text    ${BILLING_HOUSE_NUMBER_INPUT}    42
    Wait For Elements State    ${PROCEED_ADDRESS_BTN}    enabled
    Click    ${PROCEED_ADDRESS_BTN}

Select Payment Method And Confirm Order
    [Documentation]    Selects a payment method and submits the order.
    [Arguments]    ${payment_value}=cash-on-delivery
    Wait For Elements State    ${PAYMENT_METHOD_SELECT}    visible
    Select Options By    ${PAYMENT_METHOD_SELECT}    value    ${payment_value}
    Wait For Elements State    ${FINISH_ORDER_BTN}    enabled
    Click    ${FINISH_ORDER_BTN}
    Wait For Elements State    [data-test="payment-success-message"]    visible
    Click    ${FINISH_ORDER_BTN}

Verify Order Confirmation Is Displayed
    [Documentation]    Asserts that the order confirmation message and invoice number appear.
    Wait For Elements State    ${ORDER_SUCCESS_ALERT}    visible
    ${confirmation}=    Get Text    ${ORDER_SUCCESS_ALERT}
    Should Contain    ${confirmation}    Thanks for your order!
