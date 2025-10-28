*** Settings ***
Documentation     Utility helper keywords
Library           OperatingSystem
Library           DateTime

*** Keywords ***
Create Test Report Directory
    [Documentation]    Create directory for test reports
    ${date}=           Get Current Date    result_format=%Y%m%d
    ${dir}=            Set Variable    ${EXECDIR}/results/${date}
    Create Directory   ${dir}
    RETURN             ${dir}

Clean Old Test Results
    [Documentation]    Clean test results older than specified days
    [Arguments]        ${days}=30
    ${threshold_date}=    Subtract Time From Date    ${CURRENT_DATE}    ${days} days    result_format=%Y%m%d
    ${results_dir}=       Set Variable    ${EXECDIR}/results
    
    ${dirs}=           List Directories In Directory    ${results_dir}
    FOR    ${dir}    IN    @{dirs}
        ${dir_date}=   Get Regexp Matches    ${dir}    \\d{8}
        IF    ${dir_date}
            ${dir_date}=    Set Variable    ${dir_date}[0]
            ${is_old}=      Evaluate    ${dir_date} < ${threshold_date}
            IF    ${is_old}
                Remove Directory    ${results_dir}/${dir}    recursive=True
                Log    Removed old results: ${dir}
            END
        END
    END

Get Environment Variable With Default
    [Documentation]    Get environment variable or return default value
    [Arguments]        ${var_name}    ${default_value}
    ${value}=          Get Environment Variable    ${var_name}    ${default_value}
    RETURN             ${value}

File Should Eventually Exist
    [Documentation]    Wait for file to exist
    [Arguments]        ${filepath}    ${timeout}=30
    Wait Until Created    ${filepath}    ${timeout}
    Log                File exists: ${filepath}

Read JSON File
    [Documentation]    Read and parse JSON file
    [Arguments]        ${filepath}
    ${content}=        Get File    ${filepath}
    ${json}=           Evaluate    json.loads('''${content}''')    json
    RETURN             ${json}

Write JSON File
    [Documentation]    Write data to JSON file
    [Arguments]        ${filepath}    ${data}
    ${json_string}=    Evaluate    json.dumps(${data}, indent=2)    json
    Create File        ${filepath}    ${json_string}
    Log                Written JSON to: ${filepath}


