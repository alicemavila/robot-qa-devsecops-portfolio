*** Settings ***
Documentation       Page Object for the Product Catalog and Product Details pages.

Library             Browser


*** Variables ***
${SEARCH_INPUT}             [data-test="search-query"]
${SEARCH_SUBMIT_BTN}        [data-test="search-submit"]
${PRODUCT_CARD}             a.card
${PRODUCT_DETAIL_NAME}      [data-test="product-name"]
${PRODUCT_DETAIL_PRICE}     [data-test="unit-price"]
${ADD_TO_CART_BTN}          [data-test="add-to-cart"]
${TOAST_MESSAGE}            div.toast-message


*** Keywords ***
Search Product In Catalog
    [Documentation]    Searches for a product by name in the catalog search bar.
    [Arguments]    ${product_name}
    Wait For Elements State    ${SEARCH_INPUT}    visible
    Fill Text    ${SEARCH_INPUT}    ${product_name}
    Click    ${SEARCH_SUBMIT_BTN}

Select First Product From Results
    [Documentation]    Clicks the first product card in the catalog grid.
    Wait For Elements State    ${PRODUCT_CARD} >> nth=0    visible
    Click    ${PRODUCT_CARD} >> nth=0

Verify Product Details Are Displayed
    [Documentation]    Verifies product name and unit price are visible on the product detail page.
    [Arguments]    ${expected_name}=${EMPTY}
    Wait For Elements State    ${PRODUCT_DETAIL_NAME}    visible
    Wait For Elements State    ${PRODUCT_DETAIL_PRICE}    visible
    IF    '${expected_name}' != '${EMPTY}'
        Get Text    ${PRODUCT_DETAIL_NAME}    contains    ${expected_name}
    END

Add Current Product To Cart
    [Documentation]    Clicks Add to Cart and waits for the confirmation toast.
    Wait For Elements State    ${ADD_TO_CART_BTN}    enabled
    Click    ${ADD_TO_CART_BTN}
    Wait For Elements State    ${TOAST_MESSAGE}    visible

Filter Catalog By Category
    [Documentation]    Selects a category checkbox by its visible label text.
    [Arguments]    ${category_name}
    ${checkbox}=    Set Variable    xpath=//label[contains(., '${category_name}')]/input[@type='checkbox']
    Wait For Elements State    ${checkbox}    visible
    Check Checkbox    ${checkbox}
    Wait For Elements State    ${PRODUCT_CARD} >> nth=0    visible
