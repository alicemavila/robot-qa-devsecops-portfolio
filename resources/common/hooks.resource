*** Settings ***
Documentation       Common hooks and environment loading for API and Integration suites.

Library             Collections
Library             OperatingSystem
Library             RequestsLibrary


*** Variables ***
${UI_BASE_URL}      https://practicesoftwaretesting.com
${API_BASE_URL}     https://api.practicesoftwaretesting.com
${BROWSER}          chromium
${HEADLESS}         ${True}
${TIMEOUT}          15s
${API_TIMEOUT}      15
${API_SESSION}      pst_api


*** Keywords ***
Load Environment Configuration
    [Documentation]    Loads .env variables if present and overrides defaults from config/environments.yaml.
    Evaluate    dotenv.load_dotenv()    modules=dotenv
    VAR    ${config_path}=    ${EXECDIR}/config/environments.yaml
    ${file_exists}=    Run Keyword And Return Status    File Should Exist    ${config_path}
    IF    ${file_exists}
        ${yaml_content}=    Get File    ${config_path}
        ${config}=    Evaluate    yaml.safe_load('''${yaml_content}''')    modules=yaml
        ${env}=    Get From Dictionary    ${config}    default
        Set Suite Variable    ${UI_BASE_URL}    %{UI_BASE_URL=${env}[ui_base_url]}
        Set Suite Variable    ${API_BASE_URL}    %{API_BASE_URL=${env}[api_base_url]}
        Set Suite Variable    ${BROWSER}    %{BROWSER=${env}[browser]}
        Set Suite Variable    ${HEADLESS}    %{HEADLESS=${env}[headless]}
        Set Suite Variable    ${TIMEOUT}    %{TIMEOUT=${env}[timeout]}
        Set Suite Variable    ${API_TIMEOUT}    ${env}[api_timeout]
    END

Setup API Suite
    [Documentation]    Initializes environment configuration and creates a shared RequestsLibrary session.
    Load Environment Configuration
    VAR    &{headers}=    Accept=application/json    Content-Type=application/json
    Create Session    ${API_SESSION}    ${API_BASE_URL}    headers=${headers}    timeout=${API_TIMEOUT}

Teardown API Suite
    [Documentation]    Closes all active HTTP sessions.
    Delete All Sessions
