*** Settings ***
Documentation     Environment configurations for different environments

*** Variables ***
# Current Environment (change this to switch environments)
${ENV}            dev

# API Base URLs
${DEV_BASE_URL}           https://api.tindertrip.phitik.com/api/v1
${STAGING_BASE_URL}       https://staging-api.tindertrip.phitik.com/api/v1
${PROD_BASE_URL}          https://prod-api.tindertrip.phitik.com/api/v1

# Timeouts
${DEFAULT_TIMEOUT}        30
${LONG_TIMEOUT}           60
${SHORT_TIMEOUT}          10

# Retry Settings
${MAX_RETRIES}            3
${RETRY_DELAY}            2

*** Keywords ***
Get Base URL
    [Documentation]    Get base URL based on current environment
    IF    '${ENV}' == 'dev'
        RETURN    ${DEV_BASE_URL}
    ELSE IF    '${ENV}' == 'staging'
        RETURN    ${STAGING_BASE_URL}
    ELSE IF    '${ENV}' == 'prod'
        RETURN    ${PROD_BASE_URL}
    ELSE
        Fail    Unknown environment: ${ENV}
    END

Get Timeout
    [Documentation]    Get timeout value based on type
    [Arguments]        ${timeout_type}=default
    IF    '${timeout_type}' == 'long'
        RETURN    ${LONG_TIMEOUT}
    ELSE IF    '${timeout_type}' == 'short'
        RETURN    ${SHORT_TIMEOUT}
    ELSE
        RETURN    ${DEFAULT_TIMEOUT}
    END

Switch Environment
    [Documentation]    Switch to different environment
    [Arguments]        ${new_env}
    Set Global Variable    ${ENV}    ${new_env}
    Log    Switched to ${new_env} environment


