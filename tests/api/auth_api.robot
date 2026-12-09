*** Settings ***
Documentation       API functional, contract, and security tests for Authentication endpoints.

Resource            ../../resources/common/hooks.resource
Resource            ../../resources/common/faker_data.resource
Resource            ../../resources/api/auth_service.resource
Resource            ../../resources/api/cart_service.resource
Resource            ../../resources/api/product_service.resource

Suite Setup         Setup API Suite
Suite Teardown      Teardown API Suite


*** Test Cases ***
Register New User Successfully
    [Documentation]    Validates user registration with dynamic Faker data returns HTTP 201.
    [Tags]    smoke    api
    ${user_payload}=    Generate Unique User Payload
    ${response}=    Register User Via API    ${user_payload}    expected_status=201
    ${body}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${body}    id
    Should Be Equal As Strings    ${body}[email]    ${user_payload}[email]

Authenticate User And Validate Login Contract
    [Documentation]    Validates login returns access_token and conforms to login_schema.json.
    [Tags]    smoke    api    contract
    ${user_payload}=    Generate Unique User Payload
    Register User Via API    ${user_payload}    expected_status=201
    ${response}=    Login User Via API
    ...    ${user_payload}[email]
    ...    ${user_payload}[password]
    ...    expected_status=200
    ${body}=    Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${body}    access_token
    Validate JSON Against Schema    ${body}    login_schema.json

Reject Login With Invalid Credentials
    [Documentation]    Validates that invalid credentials return HTTP 401 without stack trace leakage.
    [Tags]    api    negative    security
    ${response}=    Login User Via API
    ...    nonexistent.qa@example.com
    ...    WrongPassword123!
    ...    expected_status=401
    ${body_text}=    Set Variable    ${response.text}
    Should Not Contain    ${body_text}    Stack trace
    Should Not Contain    ${body_text}    Exception

Reject User Registration With Malformed Payload
    [Documentation]    Validates that an incomplete registration payload returns HTTP 422.
    [Tags]    api    negative
    ${invalid_payload}=    Create Dictionary    email=invalid-email-format
    ${response}=    Register User Via API    ${invalid_payload}    expected_status=422
    Should Not Contain    ${response.text}    Stack trace

Deny Protected Endpoint Access Without Token
    [Documentation]    Validates that accessing /users/me without a Bearer token returns HTTP 401.
    [Tags]    api    negative    security
    ${response}=    Get Current User Profile    token=${EMPTY}    expected_status=401
    Should Not Contain    ${response.text}    Stack trace

Deny Protected Endpoint Access With Tampered Token
    [Documentation]    Validates that accessing /users/me with a tampered JWT returns HTTP 401.
    [Tags]    api    negative    security
    ${response}=    Get Current User Profile    token=eyJhbGciOiJIUzI1NiJ9.tampered.sig    expected_status=401
    Should Not Contain    ${response.text}    Stack trace

Deny Cross-User Resource Access (BOLA / IDOR)
    [Documentation]    Validates that User B cannot access User A's protected user resource (BOLA/IDOR protection).
    [Tags]    api    negative    security    bola
    ${user_a}=    Generate Unique User Payload
    ${auth_a}=    Register And Authenticate User    ${user_a}
    ${profile_a}=    Get Current User Profile    ${auth_a}[access_token]    expected_status=200
    ${user_a_id}=    Set Variable    ${profile_a.json()}[id]
    ${user_b}=    Generate Unique User Payload
    ${auth_b}=    Register And Authenticate User    ${user_b}
    ${prev_level}=    Set Log Level    NONE
    TRY
        ${headers}=    Create Dictionary
        ...    Accept=application/json
        ...    Authorization=Bearer ${auth_b}[access_token]
        ${idor_resp}=    GET On Session
        ...    ${API_SESSION}
        ...    /users/${user_a_id}
        ...    headers=${headers}
        ...    expected_status=any
    FINALLY
        Set Log Level    ${prev_level}
    END
    Should Be True    ${idor_resp.status_code} in [403, 404]
    Should Not Contain    ${idor_resp.text}    Stack trace
