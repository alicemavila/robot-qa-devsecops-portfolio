*** Settings ***
Documentation       Service Object for Authentication and User endpoints.

Library             Collections
Library             OperatingSystem
Library             RequestsLibrary
Resource            ../common/hooks.resource


*** Keywords ***
Register User Via API
    [Documentation]    Registers a new user via POST /users/register.
    [Arguments]    ${user_payload}    ${expected_status}=201
    ${prev_level}=    Set Log Level    NONE
    TRY
        ${response}=    POST On Session
        ...    ${API_SESSION}
        ...    /users/register
        ...    json=${user_payload}
        ...    expected_status=${expected_status}
    FINALLY
        Set Log Level    ${prev_level}
    END
    RETURN    ${response}

Login User Via API
    [Documentation]    Authenticates a user via POST /users/login.
    [Arguments]    ${email}    ${password}    ${expected_status}=200
    ${prev_level}=    Set Log Level    NONE
    TRY
        ${payload}=    Create Dictionary    email=${email}    password=${password}
        ${response}=    POST On Session
        ...    ${API_SESSION}
        ...    /users/login
        ...    json=${payload}
        ...    expected_status=${expected_status}
    FINALLY
        Set Log Level    ${prev_level}
    END
    RETURN    ${response}

Register And Authenticate User
    [Documentation]    Registers a fresh user and returns credentials alongside the Bearer access token.
    [Arguments]    ${user_payload}
    Register User Via API    ${user_payload}    expected_status=201
    ${login_resp}=    Login User Via API
    ...    ${user_payload}[email]
    ...    ${user_payload}[password]
    ...    expected_status=200
    ${body}=    Set Variable    ${login_resp.json()}
    ${token}=    Get From Dictionary    ${body}    access_token
    ${auth_data}=    Create Dictionary
    ...    email=${user_payload}[email]
    ...    password=${user_payload}[password]
    ...    access_token=${token}
    ...    user=${user_payload}
    RETURN    ${auth_data}

Get Current User Profile
    [Documentation]    Calls GET /users/me with an optional Bearer token.
    [Arguments]    ${token}=${EMPTY}    ${expected_status}=200
    ${prev_level}=    Set Log Level    NONE
    TRY
        ${headers}=    Create Dictionary    Accept=application/json
        IF    '${token}' != '${EMPTY}'
            Set To Dictionary    ${headers}    Authorization=Bearer ${token}
        END
        ${response}=    GET On Session
        ...    ${API_SESSION}
        ...    /users/me
        ...    headers=${headers}
        ...    expected_status=${expected_status}
    FINALLY
        Set Log Level    ${prev_level}
    END
    RETURN    ${response}

Validate JSON Against Schema
    [Documentation]    Validates a JSON dictionary against a JSON Schema file.
    [Arguments]    ${json_data}    ${schema_filename}
    ${schema_path}=    Set Variable    ${EXECDIR}/resources/api/schemas/${schema_filename}
    ${schema_raw}=    Get File    ${schema_path}
    ${schema_obj}=    Evaluate    json.loads('''${schema_raw}''')    modules=json
    Evaluate    jsonschema.validate(instance=$json_data, schema=$schema_obj)    modules=jsonschema
