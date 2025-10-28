*** Settings ***
Library           RequestsLibrary
Library           Collections
Library           JSONLibrary

*** Variables ***
${BASE_URL}       https://api.tindertrip.phitik.com/api/v1
${TIMEOUT}        30
${TOKEN}          ${EMPTY}

*** Keywords ***
Create API Session
    [Documentation]    สร้าง session สำหรับเรียก API
    [Arguments]        ${alias}=api_session    ${base_url}=${BASE_URL}
    Create Session     ${alias}    ${base_url}    verify=True    timeout=${TIMEOUT}

Get Request And Verify Status
    [Documentation]    ส่ง GET request และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${expected_status}=200    ${alias}=api_session
    ${response}=       GET On Session    ${alias}    ${endpoint}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Post Request And Verify Status
    [Documentation]    ส่ง POST request และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${json_data}    ${expected_status}=201    ${alias}=api_session
    ${response}=       POST On Session    ${alias}    ${endpoint}    json=${json_data}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Put Request And Verify Status
    [Documentation]    ส่ง PUT request และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${json_data}    ${expected_status}=200    ${alias}=api_session
    ${response}=       PUT On Session    ${alias}    ${endpoint}    json=${json_data}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Delete Request And Verify Status
    [Documentation]    ส่ง DELETE request และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${expected_status}=200    ${alias}=api_session
    ${response}=       DELETE On Session    ${alias}    ${endpoint}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Verify Response Contains Key
    [Documentation]    ตรวจสอบว่า response มี key ที่ระบุ
    [Arguments]        ${response}    ${key}
    ${json}=           Set Variable    ${response.json()}
    Dictionary Should Contain Key    ${json}    ${key}

Verify Response Value
    [Documentation]    ตรวจสอบค่าใน response
    [Arguments]        ${response}    ${key}    ${expected_value}
    ${json}=           Set Variable    ${response.json()}
    ${actual_value}=   Get From Dictionary    ${json}    ${key}
    Should Be Equal    ${actual_value}    ${expected_value}

Get Response Json
    [Documentation]    แปลง response เป็น JSON
    [Arguments]        ${response}
    ${json}=           Set Variable    ${response.json()}
    RETURN             ${json}

Set Auth Token
    [Documentation]    ตั้งค่า token สำหรับ authentication
    [Arguments]        ${token}
    Set Global Variable    ${TOKEN}    ${token}

Create Auth Session
    [Documentation]    สร้าง session พร้อม Authorization header
    [Arguments]        ${token}=${TOKEN}    ${alias}=api_session    ${base_url}=${BASE_URL}
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    Create Session     ${alias}    ${base_url}    headers=${headers}    verify=True    timeout=${TIMEOUT}

Post Request With Auth And Verify Status
    [Documentation]    ส่ง POST request พร้อม auth และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${json_data}    ${token}=${TOKEN}    ${expected_status}=200    ${alias}=api_session
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       POST On Session    ${alias}    ${endpoint}    json=${json_data}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Get Request With Auth And Verify Status
    [Documentation]    ส่ง GET request พร้อม auth และตรวจสอบ status code
    [Arguments]        ${endpoint}    ${token}=${TOKEN}    ${expected_status}=200    ${alias}=api_session
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       GET On Session    ${alias}    ${endpoint}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Extract Token From Response
    [Documentation]    ดึง token จาก response
    [Arguments]        ${response}
    ${json}=           Get Response Json    ${response}
    ${token}=          Get From Dictionary    ${json}    token
    RETURN             ${token}

