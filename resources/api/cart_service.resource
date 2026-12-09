*** Settings ***
Documentation       Service Object for Cart and Invoice endpoints.

Library             Collections
Library             RequestsLibrary
Resource            ../common/hooks.resource


*** Keywords ***
Create Cart
    [Documentation]    Creates a new shopping cart via POST /carts.
    [Arguments]    ${expected_status}=201
    ${response}=    POST On Session
    ...    ${API_SESSION}
    ...    /carts
    ...    expected_status=${expected_status}
    RETURN    ${response}

Add Item To Cart
    [Documentation]    Adds a product with quantity to an existing cart via POST /carts/{cart_id}.
    [Arguments]    ${cart_id}    ${product_id}    ${quantity}=1    ${expected_status}=200
    ${payload}=    Create Dictionary    product_id=${product_id}    quantity=${quantity}
    ${response}=    POST On Session
    ...    ${API_SESSION}
    ...    /carts/${cart_id}
    ...    json=${payload}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Get Cart Details
    [Documentation]    Retrieves cart contents and totals via GET /carts/{cart_id}.
    [Arguments]    ${cart_id}    ${expected_status}=200    ${token}=${EMPTY}
    ${headers}=    Create Dictionary    Accept=application/json
    ${prev_level}=    Set Log Level    NONE
    TRY
        IF    '${token}' != '${EMPTY}'
            Set To Dictionary    ${headers}    Authorization=Bearer ${token}
        END
        ${response}=    GET On Session
        ...    ${API_SESSION}
        ...    /carts/${cart_id}
        ...    headers=${headers}
        ...    expected_status=${expected_status}
    FINALLY
        Set Log Level    ${prev_level}
    END
    RETURN    ${response}

Delete Cart Item
    [Documentation]    Removes a product from the cart via DELETE /carts/{cart_id}/product/{product_id}.
    [Arguments]    ${cart_id}    ${product_id}    ${expected_status}=204
    ${response}=    DELETE On Session
    ...    ${API_SESSION}
    ...    /carts/${cart_id}/product/${product_id}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Update Cart Item Quantity
    [Documentation]    Updates the quantity of a product in the cart via PUT /carts/{cart_id}/product/quantity.
    [Arguments]    ${cart_id}    ${product_id}    ${quantity}    ${expected_status}=200
    ${payload}=    Create Dictionary    product_id=${product_id}    quantity=${quantity}
    ${response}=    PUT On Session
    ...    ${API_SESSION}
    ...    /carts/${cart_id}/product/quantity
    ...    json=${payload}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Create Invoice From Cart
    [Documentation]    Creates an invoice via POST /invoices using Bearer token authentication.
    [Arguments]    ${token}    ${cart_id}    ${user_payload}    ${expected_status}=201
    ${headers}=    Create Dictionary
    ...    Accept=application/json
    ...    Content-Type=application/json
    ...    Authorization=Bearer ${token}
    ${address}=    Get From Dictionary    ${user_payload}    address
    VAR    &{payment_details}=    &{EMPTY}
    ${payload}=    Create Dictionary
    ...    billing_street=${address}[street]
    ...    billing_city=${address}[city]
    ...    billing_state=${address}[state]
    ...    billing_country=${address}[country]
    ...    billing_postal_code=${address}[postal_code]
    ...    payment_method=cash-on-delivery
    ...    payment_details=${payment_details}
    ...    cart_id=${cart_id}
    ${response}=    POST On Session
    ...    ${API_SESSION}
    ...    /invoices
    ...    headers=${headers}
    ...    json=${payload}
    ...    expected_status=${expected_status}
    RETURN    ${response}
