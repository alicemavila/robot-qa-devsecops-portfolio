*** Settings ***
Documentation       Dynamic test data generation using Faker for isolated test execution.


*** Keywords ***
Generate Unique User Payload
    [Documentation]    Generates a unique user registration payload compliant with Practice Software Testing API.
    ${fake}    Evaluate    faker.Faker()    modules=faker
    ${first_name}    Evaluate    $fake.first_name()
    ${last_name}    Evaluate    $fake.last_name()
    ${email}    Evaluate    $fake.email()
    ${uuid}    Evaluate    str($fake.uuid4())
    VAR    ${unique_email}    qa.${uuid[:8]}.${email}
    VAR    ${password}    QaTest!${uuid[:8]}9
    VAR    ${street}    Damrak 1
    VAR    ${city}    Amsterdam
    VAR    ${state}    North Holland
    VAR    ${country}    NL
    VAR    ${postal_code}    1012 LG
    ${phone}    Evaluate    $fake.numerify('##########')
    VAR    ${dob}    1992-05-15
    VAR    &{address}
    ...    street=${street}
    ...    city=${city}
    ...    state=${state}
    ...    country=${country}
    ...    postal_code=${postal_code}
    VAR    &{payload}
    ...    first_name=${first_name}
    ...    last_name=${last_name}
    ...    address=${address}
    ...    phone=${phone}
    ...    dob=${dob}
    ...    password=${password}
    ...    email=${unique_email}
    RETURN    ${payload}
