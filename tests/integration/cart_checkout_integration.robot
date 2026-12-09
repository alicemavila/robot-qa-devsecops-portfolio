*** Settings ***
Documentation       Service integration tests chaining User, Auth, Product, Cart, and Invoice APIs.

Resource            ../../resources/common/hooks.resource
Resource            ../../resources/common/faker_data.resource
Resource            ../../resources/api/auth_service.resource
Resource            ../../resources/api/product_service.resource
Resource            ../../resources/api/cart_service.resource

Suite Setup         Setup API Suite
Suite Teardown      Teardown API Suite


*** Test Cases ***
Complete Chained API Cart And Invoice Flow
    [Documentation]    Chains User/Auth, Catalog/Cart persistence, Cart mutation, and Invoice boundary validation.
    [Tags]    integration    api    smoke
    ${user_payload}=    Generate Unique User Payload
    ${auth_data}=    Register And Authenticate User    ${user_payload}
    ${profile_resp}=    Get Current User Profile    ${auth_data}[access_token]    expected_status=200
    Should Be Equal As Strings    ${profile_resp.json()}[email]    ${user_payload}[email]

    ${product}=    Find First In-Stock Product
    ${cart_resp}=    Create Cart    expected_status=201
    ${cart_id}=    Set Variable    ${cart_resp.json()}[id]
    Add Item To Cart    ${cart_id}    ${product}[id]    quantity=2    expected_status=200

    ${cart_details}=    Get Cart Details    ${cart_id}    expected_status=200
    ${cart_items}=    Set Variable    ${cart_details.json()}[cart_items]
    Length Should Be    ${cart_items}    1
    Should Be Equal As Strings    ${cart_items}[0][product_id]    ${product}[id]
    Should Be Equal As Integers    ${cart_items}[0][quantity]    2

    Update Cart Item Quantity    ${cart_id}    ${product}[id]    quantity=3    expected_status=200
    ${updated_cart}=    Get Cart Details    ${cart_id}    expected_status=200
    Should Be Equal As Integers    ${updated_cart.json()}[cart_items][0][quantity]    3

    ${invoice_resp}=    Create Invoice From Cart
    ...    ${auth_data}[access_token]
    ...    ${cart_id}
    ...    ${user_payload}
    ...    expected_status=any
    IF    ${invoice_resp.status_code} == 201
        Dictionary Should Contain Key    ${invoice_resp.json()}    invoice_number
    ELSE
        Should Be Equal As Integers    ${invoice_resp.status_code}    422
        Dictionary Should Contain Key    ${invoice_resp.json()}    billing_country
        Should Not Contain    ${invoice_resp.text}    Stack trace
        Should Not Contain    ${invoice_resp.text}    Exception
        Should Not Contain    ${invoice_resp.text}    SQLSTATE
        Should Not Contain    ${invoice_resp.text}    vendor/
    END

Remove Cart Item And Verify Persistence
    [Documentation]    Deletes an item from the cart via DELETE and verifies persistence via GET.
    [Tags]    integration    api
    ${product}=    Find First In-Stock Product
    ${cart_resp}=    Create Cart    expected_status=201
    ${cart_id}=    Set Variable    ${cart_resp.json()}[id]
    Add Item To Cart    ${cart_id}    ${product}[id]    quantity=1    expected_status=200
    Delete Cart Item    ${cart_id}    ${product}[id]    expected_status=204
    ${cart_after}=    Get Cart Details    ${cart_id}    expected_status=200
    Length Should Be    ${cart_after.json()}[cart_items]    0
