*** Settings ***
Documentation       Component Object for the top navigation bar.

Library             Browser


*** Variables ***
${NAV_SIGN_IN}      [data-test="nav-sign-in"]
${NAV_CART}         [data-test="nav-cart"]
${NAV_HOME}         [data-test="nav-home"]
${NAV_USER_MENU}    [data-test="nav-menu"]


*** Keywords ***
Navigate To Sign In Page
    [Documentation]    Clicks the Sign In link in the navigation bar.
    Wait For Elements State    ${NAV_SIGN_IN}    visible
    Click    ${NAV_SIGN_IN}

Open Shopping Cart
    [Documentation]    Clicks the shopping cart icon in the navigation bar.
    Wait For Elements State    ${NAV_CART}    visible
    Click    ${NAV_CART}

Navigate To Home Catalog
    [Documentation]    Clicks the Home link in the navigation bar.
    Wait For Elements State    ${NAV_HOME}    visible
    Click    ${NAV_HOME}

Verify User Is Logged In
    [Documentation]    Verifies that the authenticated user menu is visible in the navbar.
    Wait For Elements State    ${NAV_USER_MENU}    visible
