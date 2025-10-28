*** Settings ***
Documentation     High-level authentication business logic keywords
Resource          ../api/auth_api.robot
Resource          ../../config/test_data.robot

*** Variables ***
${CURRENT_USER_EMAIL}     ${EMPTY}
${CURRENT_USER_TOKEN}     ${EMPTY}

*** Keywords ***
Register New User And Get OTP
    [Documentation]    Register new user and retrieve OTP from system
    [Arguments]        ${email}=${EMPTY}    ${password}=${DEFAULT_PASSWORD}    ${display_name}=${DEFAULT_DISPLAY_NAME}
    
    # Generate email if not provided
    ${email}=          Run Keyword If    '${email}' == '${EMPTY}'    
    ...                Generate Test Email
    ...                ELSE    Set Variable    ${email}
    
    # Register user
    ${response}=       Register User    ${email}    ${password}    ${display_name}
    Verify Response Field Contains    ${response}    message    OTP
    
    # Get OTP
    ${otp}=            Find OTP For Email    ${email}
    
    # Store for later use
    Set Suite Variable    ${CURRENT_USER_EMAIL}    ${email}
    
    Log                Registered user: ${email} with OTP: ${otp}
    RETURN             ${email}    ${otp}

Complete User Registration
    [Documentation]    Complete full user registration flow (register + verify)
    [Arguments]        ${email}=${EMPTY}    ${password}=${DEFAULT_PASSWORD}    ${display_name}=${DEFAULT_DISPLAY_NAME}
    
    # Register and get OTP
    ${email}    ${otp}=    Register New User And Get OTP    ${email}    ${password}    ${display_name}
    
    # Verify email with OTP
    ${response}=       Verify Email With OTP    ${email}    ${password}    ${display_name}    ${otp}
    Verify Response Field    ${response}    token
    Verify Response Field    ${response}    user
    
    # Extract and store token
    ${token}=          Extract Token From Response    ${response}
    Set Suite Variable    ${CURRENT_USER_EMAIL}    ${email}
    Set Suite Variable    ${CURRENT_USER_TOKEN}    ${token}
    
    Log                User registered and verified: ${email}
    RETURN             ${email}    ${token}

Login As User
    [Documentation]    Login as specific user
    [Arguments]        ${email}    ${password}    ${store_token}=${TRUE}
    
    ${response}=       Login User    ${email}    ${password}
    Verify Response Field    ${response}    token
    Verify Response Field    ${response}    user
    
    ${token}=          Extract Token From Response    ${response}
    
    IF    ${store_token}
        Set Suite Variable    ${CURRENT_USER_EMAIL}    ${email}
        Set Suite Variable    ${CURRENT_USER_TOKEN}    ${token}
    END
    
    Log                Logged in as: ${email}
    RETURN             ${token}

Verify User Is Authenticated
    [Documentation]    Verify current user has valid token
    [Arguments]        ${token}=${CURRENT_USER_TOKEN}
    
    Should Not Be Empty    ${token}    User token is empty
    ${response}=       Check Token    ${token}
    Verify Response Field    ${response}    email
    Log                User is authenticated

Refresh User Token
    [Documentation]    Refresh current user token
    [Arguments]        ${old_token}=${CURRENT_USER_TOKEN}
    
    ${response}=       Refresh Token    ${old_token}
    ${new_token}=      Extract Token From Response    ${response}
    Set Suite Variable    ${CURRENT_USER_TOKEN}    ${new_token}
    
    Log                Token refreshed
    RETURN             ${new_token}

Logout Current User
    [Documentation]    Logout current user
    [Arguments]        ${token}=${CURRENT_USER_TOKEN}
    
    ${response}=       Logout User    ${token}
    Verify Response Field    ${response}    message
    
    # Clear stored credentials
    Set Suite Variable    ${CURRENT_USER_EMAIL}    ${EMPTY}
    Set Suite Variable    ${CURRENT_USER_TOKEN}    ${EMPTY}
    
    Log                User logged out

Request Password Reset For User
    [Documentation]    Request password reset for user
    [Arguments]        ${email}
    
    ${response}=       Request Password Reset    ${email}
    Verify Response Field    ${response}    message
    Sleep              3s    Wait for OTP to be generated
    Log                Password reset requested for: ${email}

Create Verified Test User
    [Documentation]    Create a fully verified test user ready for use
    [Arguments]        ${email_prefix}=testuser
    
    ${email}=          Generate Test Email    ${email_prefix}
    ${email}    ${token}=    Complete User Registration    ${email}
    
    Log                Created verified test user: ${email}
    RETURN             ${email}    ${token}


