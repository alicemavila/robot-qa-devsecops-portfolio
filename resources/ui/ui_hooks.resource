*** Settings ***
Documentation       UI-specific hooks, Playwright browser lifecycle, and failure evidence capture.

Library             Browser
Resource            ../common/hooks.resource


*** Keywords ***
Setup UI Suite
    [Documentation]    Initializes environment, API session for seeding, and Playwright browser.
    Setup API Suite
    New Browser    browser=${BROWSER}    headless=${HEADLESS}
    Set Browser Timeout    30s
    Register Keyword To Run On Failure    Capture UI Failure Evidence

Setup UI Test
    [Documentation]    Opens a fresh isolated browser context and page for each test.
    New Context    viewport={'width': 1280, 'height': 800}
    New Page    ${UI_BASE_URL}
    Wait For Load State    networkidle    timeout=30s

Teardown UI Test
    [Documentation]    Captures an evidence screenshot and closes the browser context after each test.
    Run Keyword And Ignore Error    Take Screenshot    filename=${TEST NAME}
    Close Context

Teardown UI Suite
    [Documentation]    Closes the browser and all HTTP sessions.
    Close Browser
    Teardown API Suite

Capture UI Failure Evidence
    [Documentation]    Captures a full-page screenshot on UI test failure.
    Run Keyword And Ignore Error    Take Screenshot    fullPage=True
