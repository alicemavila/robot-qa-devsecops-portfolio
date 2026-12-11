*** Settings ***
Documentation       End-to-End UI tests with API Seeding for Practice Software Testing.

Resource            ../../resources/common/hooks.resource
Resource            ../../resources/ui/ui_hooks.resource
Resource            ../../resources/common/faker_data.resource
Resource            ../../resources/api/auth_service.resource
Resource            ../../resources/api/product_service.resource
Resource            ../../resources/ui/components/navbar_component.resource
Resource            ../../resources/ui/pages/login_page.resource
Resource            ../../resources/ui/pages/catalog_page.resource
Resource            ../../resources/ui/pages/checkout_page.resource

Suite Setup         Setup UI Suite
Suite Teardown      Teardown UI Suite
Test Setup          Setup UI Test
Test Teardown       Teardown UI Test


*** Test Cases ***
Complete Purchase Flow With API Seeded User
    [Documentation]    Seeds a fresh user via API, injects auth token, searches product, and completes checkout in UI.
    [Tags]    e2e    smoke
    ${user_payload}=    Generate Unique User Payload
    ${auth_data}=    Register And Authenticate User    ${user_payload}
    ${product}=    Find First In-Stock Product
    Inject Auth Token And Reload    ${auth_data}[access_token]    ${user_payload}
    Search Product In Catalog    ${product}[name]
    Select First Product From Results
    Verify Product Details Are Displayed    ${product}[name]
    Add Current Product To Cart
    Open Shopping Cart
    Proceed Through Cart And Address Steps
    Select Payment Method And Confirm Order    cash-on-delivery
    Verify Order Confirmation Is Displayed

Display Error Feedback On Invalid UI Login
    [Documentation]    Verifies that submitting invalid credentials on the login page shows an error alert.
    [Tags]    e2e    negative
    Login Through UI    invalid.qa.user@example.com    WrongPass123!
    Verify Login Error Message Is Displayed

Filter Catalog By Category In UI
    [Documentation]    Verifies that selecting a category filter updates the displayed catalog products.
    [Tags]    e2e
    Filter Catalog By Category    Hand Tools
    Select First Product From Results
    Verify Product Details Are Displayed

Redirect Anonymous User From Protected Account Route
    [Documentation]    Verifies that an unauthenticated user accessing /account is redirected to /auth/login.
    [Tags]    e2e    security    negative
    Go To    ${UI_BASE_URL}/account
    Wait For Condition    Url    contains    /auth/login
    Wait For Elements State    ${LOGIN_EMAIL_INPUT}    visible
    Wait For Elements State    ${LOGIN_SUBMIT_BTN}    visible
