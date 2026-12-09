*** Settings ***
Documentation       API contract tests for Products endpoint.

Resource            ../../resources/common/hooks.resource
Resource            ../../resources/api/auth_service.resource
Resource            ../../resources/api/product_service.resource

Suite Setup         Setup API Suite
Suite Teardown      Teardown API Suite


*** Test Cases ***
Validate Products List Contract And Headers
    [Documentation]    Validates HTTP 200, JSON Content-Type header, and products_schema.json contract.
    [Tags]    smoke    api    contract
    ${response}=    Get Products List    expected_status=200
    ${content_type}=    Get From Dictionary    ${response.headers}    Content-Type
    Should Contain    ${content_type}    application/json
    ${body}=    Set Variable    ${response.json()}
    Validate JSON Against Schema    ${body}    products_schema.json
