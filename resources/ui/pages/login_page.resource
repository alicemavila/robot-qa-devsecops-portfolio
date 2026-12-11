*** Settings ***
Documentation       Page Object for the Login page.

Library             Browser
Resource            ../components/navbar_component.resource


*** Variables ***
${LOGIN_EMAIL_INPUT}        [data-test="email"]
${LOGIN_PASSWORD_INPUT}     [data-test="password"]
${LOGIN_SUBMIT_BTN}         [data-test="login-submit"]
${LOGIN_ERROR_ALERT}        [data-test="login-error"]


*** Keywords ***
Login Through UI
    [Documentation]    Navigates to Sign In and submits email and password.
    [Arguments]    ${email}    ${password}
    Navigate To Sign In Page
    Submit Login Credentials    ${email}    ${password}

Submit Login Credentials
    [Documentation]    Fills email and password directly on the login form and submits.
    [Arguments]    ${email}    ${password}
    Wait For Elements State    ${LOGIN_EMAIL_INPUT}    visible
    Fill Text    ${LOGIN_EMAIL_INPUT}    ${email}
    Fill Secret    ${LOGIN_PASSWORD_INPUT}    $password
    Click    ${LOGIN_SUBMIT_BTN}

Inject Auth Token And Reload
    [Documentation]    Seeds the browser localStorage with an API-obtained JWT token and ensures authenticated UI state.
    [Arguments]    ${access_token}    ${user_payload}=${NONE}
    Evaluate JavaScript    ${NONE}    window.localStorage.setItem('auth-token', '${access_token}')
    Go To    ${UI_BASE_URL}/account
    ${hydrated}=    Run Keyword And Return Status    Wait For Elements State    [data-test="nav-menu"]    visible    timeout=10s
    IF    not $hydrated and $user_payload != $NONE
        Go To    ${UI_BASE_URL}/auth/login
        Submit Login Credentials    ${user_payload}[email]    ${user_payload}[password]
    END
    Verify User Is Logged In
    Go To    ${UI_BASE_URL}

Verify Login Error Message Is Displayed
    [Documentation]    Asserts that the invalid credentials error alert is visible.
    Wait For Elements State    ${LOGIN_ERROR_ALERT}    visible
    ${error_text}=    Get Text    ${LOGIN_ERROR_ALERT}
    Should Not Be Empty    ${error_text}
