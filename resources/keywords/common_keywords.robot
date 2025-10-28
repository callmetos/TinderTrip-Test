*** Settings ***
Documentation     Common reusable keywords
Library           DateTime
Library           String

*** Keywords ***
Wait For Condition
    [Documentation]    Wait for condition to be true
    [Arguments]        ${keyword}    ${max_wait}=30    ${interval}=1
    ${timeout}=        Evaluate    ${max_wait}
    ${start_time}=     Get Time    epoch
    
    WHILE    True
        ${status}=     Run Keyword And Return Status    ${keyword}
        IF    ${status}
            Log        Condition met
            RETURN
        END
        
        ${current_time}=    Get Time    epoch
        ${elapsed}=         Evaluate    ${current_time} - ${start_time}
        
        IF    ${elapsed} >= ${timeout}
            Fail    Timeout waiting for condition: ${keyword}
        END
        
        Sleep    ${interval}
    END

Retry Keyword On Failure
    [Documentation]    Retry keyword if it fails
    [Arguments]        ${keyword}    ${max_retries}=3    ${delay}=2    @{args}
    
    FOR    ${attempt}    IN RANGE    1    ${max_retries}+1
        ${status}    ${result}=    Run Keyword And Ignore Error    ${keyword}    @{args}
        
        IF    '${status}' == 'PASS'
            Log        Keyword succeeded on attempt ${attempt}
            RETURN     ${result}
        END
        
        Log        Attempt ${attempt} failed: ${result}
        
        IF    ${attempt} < ${max_retries}
            Sleep    ${delay}
        END
    END
    
    Fail    Keyword failed after ${max_retries} attempts

Log Test Info
    [Documentation]    Log test information
    [Arguments]        ${message}
    ${timestamp}=      Get Current Date    result_format=%Y-%m-%d %H:%M:%S
    Log                [${timestamp}] ${message}    console=True

Should Eventually Be Equal
    [Documentation]    Assert values become equal within timeout
    [Arguments]        ${actual_keyword}    ${expected}    ${timeout}=10    ${interval}=1
    ${start_time}=     Get Time    epoch
    
    WHILE    True
        ${actual}=     Run Keyword    ${actual_keyword}
        ${equal}=      Evaluate    '${actual}' == '${expected}'
        
        IF    ${equal}
            Log        Values are equal: ${actual}
            RETURN
        END
        
        ${current_time}=    Get Time    epoch
        ${elapsed}=         Evaluate    ${current_time} - ${start_time}
        
        IF    ${elapsed} >= ${timeout}
            Fail    Values not equal after ${timeout}s. Expected: ${expected}, Actual: ${actual}
        END
        
        Sleep    ${interval}
    END

Generate Unique ID
    [Documentation]    Generate unique identifier
    ${timestamp}=      Get Time    epoch
    ${random}=         Generate Random String    4    [NUMBERS]
    ${unique_id}=      Set Variable    ${timestamp}${random}
    RETURN             ${unique_id}

Sleep With Log
    [Documentation]    Sleep with logging
    [Arguments]        ${seconds}    ${reason}=Waiting
    Log                ${reason} - sleeping for ${seconds} seconds
    Sleep              ${seconds}


