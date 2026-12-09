*** Settings ***
Documentation       Service Object for Products endpoints.

Library             Collections
Library             RequestsLibrary
Resource            ../common/hooks.resource


*** Keywords ***
Get Products List
    [Documentation]    Retrieves the paginated list of products via GET /products.
    [Arguments]    ${params}=${NONE}    ${expected_status}=200
    ${response}=    GET On Session
    ...    ${API_SESSION}
    ...    /products
    ...    params=${params}
    ...    expected_status=${expected_status}
    RETURN    ${response}

Find First In-Stock Product
    [Documentation]    Returns the first product from GET /products that has in_stock=True and price > 0.
    ${response}=    Get Products List
    ${body}=    Set Variable    ${response.json()}
    ${products}=    Get From Dictionary    ${body}    data
    FOR    ${product}    IN    @{products}
        ${in_stock}=    Get From Dictionary    ${product}    in_stock
        ${price}=    Get From Dictionary    ${product}    price
        IF    ${in_stock} and ${price} > 0    RETURN    ${product}
    END
    Fail    No in-stock product found in catalog.
