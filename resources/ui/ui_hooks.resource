*** Settings ***
Documentation       UI-specific hooks, Playwright browser lifecycle, and failure evidence capture.

Library             Browser
Resource            ../common/hooks.resource


*** Variables ***
${CHROME_UA}        Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36


*** Keywords ***
Setup UI Suite
    [Documentation]    Initializes environment, API session for seeding, and Playwright browser.
    Setup API Suite
    ${args}=    Create List    --disable-blink-features=AutomationControlled    --no-sandbox
    New Browser    browser=${BROWSER}    headless=${HEADLESS}    args=${args}
    Set Browser Timeout    30s
    Register Keyword To Run On Failure    Capture UI Failure Evidence

Setup UI Test
    [Documentation]    Opens a fresh isolated browser context and page for each test.
    New Context    viewport={'width': 1280, 'height': 800}    userAgent=${CHROME_UA}
    New Page    ${UI_BASE_URL}    wait_until=domcontentloaded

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
