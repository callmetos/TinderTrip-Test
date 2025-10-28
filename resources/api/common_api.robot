*** Settings ***
Documentation     Common API keywords for HTTP operations
Library           RequestsLibrary
Library           Collections
Library           JSONLibrary
Resource          ../../config/environments.robot

*** Variables ***
${SESSION_ALIAS}    api_session

*** Keywords ***
Initialize API Session
    [Documentation]    Initialize HTTP session with API server
    [Arguments]        ${alias}=${SESSION_ALIAS}
    ${base_url}=       Get Base URL
    ${timeout}=        Get Timeout
    Create Session     ${alias}    ${base_url}    verify=True    timeout=${timeout}
    Log                Session created: ${alias} -> ${base_url}

Close API Session
    [Documentation]    Close API session
    [Arguments]        ${alias}=${SESSION_ALIAS}
    Delete All Sessions
    Log                All sessions closed

Send GET Request
    [Documentation]    Send GET request to API
    [Arguments]        ${endpoint}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${response}=       GET On Session    ${alias}    ${endpoint}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send POST Request
    [Documentation]    Send POST request to API
    [Arguments]        ${endpoint}    ${json_data}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${response}=       POST On Session    ${alias}    ${endpoint}    json=${json_data}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send PUT Request
    [Documentation]    Send PUT request to API
    [Arguments]        ${endpoint}    ${json_data}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${response}=       PUT On Session    ${alias}    ${endpoint}    json=${json_data}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send DELETE Request
    [Documentation]    Send DELETE request to API
    [Arguments]        ${endpoint}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${response}=       DELETE On Session    ${alias}    ${endpoint}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send Authenticated GET Request
    [Documentation]    Send GET request with Authorization header
    [Arguments]        ${endpoint}    ${token}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       GET On Session    ${alias}    ${endpoint}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send Authenticated POST Request
    [Documentation]    Send POST request with Authorization header
    [Arguments]        ${endpoint}    ${json_data}    ${token}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       POST On Session    ${alias}    ${endpoint}    json=${json_data}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send Authenticated PUT Request
    [Documentation]    Send PUT request with Authorization header
    [Arguments]        ${endpoint}    ${json_data}    ${token}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       PUT On Session    ${alias}    ${endpoint}    json=${json_data}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send Authenticated DELETE Request
    [Documentation]    Send DELETE request with Authorization header
    [Arguments]        ${endpoint}    ${token}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${headers}=        Create Dictionary    Authorization=Bearer ${token}
    ${response}=       DELETE On Session    ${alias}    ${endpoint}    headers=${headers}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Send GET Request With Params
    [Documentation]    Send GET request with query parameters
    [Arguments]        ${endpoint}    ${params}    ${expected_status}=200    ${alias}=${SESSION_ALIAS}
    ${response}=       GET On Session    ${alias}    ${endpoint}    params=${params}    expected_status=any
    Should Be Equal As Numbers    ${response.status_code}    ${expected_status}
    RETURN             ${response}

Parse JSON Response
    [Documentation]    Parse JSON from response
    [Arguments]        ${response}
    ${json}=           Set Variable    ${response.json()}
    RETURN             ${json}

Verify Response Field
    [Documentation]    Verify response contains specific field
    [Arguments]        ${response}    ${field_name}
    ${json}=           Parse JSON Response    ${response}
    Dictionary Should Contain Key    ${json}    ${field_name}

Verify Response Field Value
    [Documentation]    Verify response field has expected value
    [Arguments]        ${response}    ${field_name}    ${expected_value}
    ${json}=           Parse JSON Response    ${response}
    ${actual_value}=   Get From Dictionary    ${json}    ${field_name}
    Should Be Equal    ${actual_value}    ${expected_value}

Verify Response Field Contains
    [Documentation]    Verify response field contains expected text
    [Arguments]        ${response}    ${field_name}    ${expected_text}
    ${json}=           Parse JSON Response    ${response}
    ${actual_value}=   Get From Dictionary    ${json}    ${field_name}
    Should Contain     ${actual_value}    ${expected_text}


