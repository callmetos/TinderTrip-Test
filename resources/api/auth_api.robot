*** Settings ***
Documentation     Authentication API endpoints
Resource          common_api.robot
Resource          ../../config/test_data.robot

*** Keywords ***
Register User
    [Documentation]    Register new user
    [Arguments]        ${email}    ${password}    ${display_name}    ${expected_status}=${HTTP_OK}
    &{data}=           Create Dictionary
    ...                email=${email}
    ...                password=${password}
    ...                display_name=${display_name}
    ${response}=       Send POST Request    /auth/register    ${data}    ${expected_status}
    RETURN             ${response}

Verify Email With OTP
    [Documentation]    Verify email with OTP code
    [Arguments]        ${email}    ${password}    ${display_name}    ${otp}    ${expected_status}=${HTTP_CREATED}
    &{data}=           Create Dictionary
    ...                email=${email}
    ...                password=${password}
    ...                display_name=${display_name}
    ...                otp=${otp}
    ${response}=       Send POST Request    /auth/verify-email    ${data}    ${expected_status}
    RETURN             ${response}

Login User
    [Documentation]    Login with email and password
    [Arguments]        ${email}    ${password}    ${expected_status}=${HTTP_OK}
    &{data}=           Create Dictionary
    ...                email=${email}
    ...                password=${password}
    ${response}=       Send POST Request    /auth/login    ${data}    ${expected_status}
    RETURN             ${response}

Check Token
    [Documentation]    Validate JWT token
    [Arguments]        ${token}    ${expected_status}=${HTTP_OK}
    ${response}=       Send Authenticated GET Request    /auth/check    ${token}    ${expected_status}
    RETURN             ${response}

Refresh Token
    [Documentation]    Refresh JWT token
    [Arguments]        ${token}    ${expected_status}=${HTTP_OK}
    &{empty}=          Create Dictionary
    ${response}=       Send Authenticated POST Request    /auth/refresh    ${empty}    ${token}    ${expected_status}
    RETURN             ${response}

Logout User
    [Documentation]    Logout user
    [Arguments]        ${token}    ${expected_status}=${HTTP_OK}
    &{empty}=          Create Dictionary
    ${response}=       Send Authenticated POST Request    /auth/logout    ${empty}    ${token}    ${expected_status}
    RETURN             ${response}

Request Password Reset
    [Documentation]    Request password reset (forgot password)
    [Arguments]        ${email}    ${expected_status}=${HTTP_OK}
    &{data}=           Create Dictionary    email=${email}
    ${response}=       Send POST Request    /auth/forgot-password    ${data}    ${expected_status}
    RETURN             ${response}

Reset Password With OTP
    [Documentation]    Reset password using OTP
    [Arguments]        ${email}    ${otp}    ${new_password}    ${expected_status}=${HTTP_OK}
    &{data}=           Create Dictionary
    ...                email=${email}
    ...                otp=${otp}
    ...                password=${new_password}
    ${response}=       Send POST Request    /auth/reset-password    ${data}    ${expected_status}
    RETURN             ${response}

Resend Verification OTP
    [Documentation]    Resend verification OTP
    [Arguments]        ${email}    ${expected_status}=${HTTP_OK}
    &{data}=           Create Dictionary    email=${email}
    ${response}=       Send POST Request    /auth/resend-verification    ${data}    ${expected_status}
    RETURN             ${response}

Get Google OAuth URL
    [Documentation]    Get Google OAuth authorization URL
    [Arguments]        ${expected_status}=${HTTP_OK}
    ${response}=       Send GET Request    /auth/google    ${expected_status}
    RETURN             ${response}

Get Development OTPs
    [Documentation]    Get all active OTPs (development only)
    [Arguments]        ${expected_status}=${HTTP_OK}
    ${response}=       Send GET Request    /dev/otp    ${expected_status}
    RETURN             ${response}

Extract Token From Response
    [Documentation]    Extract JWT token from auth response
    [Arguments]        ${response}
    ${json}=           Parse JSON Response    ${response}
    ${token}=          Get From Dictionary    ${json}    token
    RETURN             ${token}

Find OTP For Email
    [Documentation]    Find OTP code for specific email from dev OTP list
    [Arguments]        ${email}    ${max_attempts}=5
    
    # Try multiple times with delay (for timing issues)
    FOR    ${attempt}    IN RANGE    ${max_attempts}
        ${response}=       Get Development OTPs
        ${json}=           Parse JSON Response    ${response}
        ${data}=           Get From Dictionary    ${json}    data
        ${otps}=           Get From Dictionary    ${data}    otps
        
        # Log all available OTPs for debugging
        Log                Found ${data}[count] OTPs in system    DEBUG
        
        FOR    ${otp_item}    IN    @{otps}
            ${otp_email}=  Get From Dictionary    ${otp_item}    email
            Log            Checking OTP for: ${otp_email}    DEBUG
            ${matches}=    Evaluate    '${otp_email}' == '${email}'
            IF    ${matches}
                ${otp}=    Get From Dictionary    ${otp_item}    otp
                Log        Found OTP: ${otp} for ${email}
                RETURN     ${otp}
            END
        END
        
        # If not found and not last attempt, wait and retry
        IF    ${attempt} < ${max_attempts} - 1
            Log            OTP not found for ${email}, retrying (attempt ${attempt + 1}/${max_attempts})...    WARN
            Sleep    3s    Wait for OTP to be generated
        END
    END
    
    Log                Failed to find OTP for: ${email} after ${max_attempts} attempts    ERROR
    Fail               OTP not found for email: ${email}


