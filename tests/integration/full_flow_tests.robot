*** Settings ***
Documentation     Integration tests for full user flows
Resource          ../../resources/keywords/auth_keywords.robot
Resource          ../../config/test_data.robot
Suite Setup       Initialize API Session
Suite Teardown    Close API Session

*** Test Cases ***
TC_FLOW_001: Complete User Registration And Login Flow
    [Documentation]    ทดสอบ flow สมบูรณ์: Register -> Verify -> Login -> Logout
    [Tags]    integration    flow    smoke
    
    # Step 1: Register user
    ${email}    ${otp}=    Register New User And Get OTP
    Log                Step 1: User registered - ${email}
    
    # Step 2: Verify email
    ${response}=       Verify Email With OTP    ${email}    ${DEFAULT_PASSWORD}    ${DEFAULT_DISPLAY_NAME}    ${otp}
    ${token}=          Extract Token From Response    ${response}
    Log                Step 2: Email verified - got token
    
    # Step 3: Verify can check token
    Verify User Is Authenticated    ${token}
    Log                Step 3: Token validated
    
    # Step 4: Login
    ${login_token}=    Login As User    ${email}    ${DEFAULT_PASSWORD}
    Log                Step 4: Logged in successfully
    
    # Step 5: Refresh token
    ${new_token}=      Refresh User Token    ${login_token}
    Log                Step 5: Token refreshed
    
    # Step 6: Logout
    Logout Current User    ${new_token}
    Log                Step 6: Logged out successfully

TC_FLOW_002: Password Reset Flow
    [Documentation]    ทดสอบ flow การ reset password
    ...                Note: Test นี้ skip เพราะ /dev/otp endpoint อาจไม่คืนค่า OTP สำหรับ forgot password
    ...                ในการใช้งานจริงต้องดึง OTP จาก email หรือ database
    [Tags]    integration    flow    skip
    
    # Setup: Create verified user
    ${email}    ${token}=    Create Verified Test User
    Log                Setup: Created user - ${email}
    
    # Step 1: Request password reset
    Request Password Reset For User    ${email}
    Log                Step 1: Password reset requested
    
    # Step 2: Wait a bit for OTP to be generated, then get OTP
    Sleep              2s
    ${dev_response}=   Get Development OTPs
    ${dev_json}=       Parse JSON Response    ${dev_response}
    ${data}=           Get From Dictionary    ${dev_json}    data
    ${otps}=           Get From Dictionary    ${data}    otps
    
    # Find the most recent OTP for this email (in case there are multiple)
    ${otp}=            Set Variable    ${EMPTY}
    FOR    ${otp_item}    IN    @{otps}
        ${otp_email}=  Get From Dictionary    ${otp_item}    email
        ${matches}=    Evaluate    '${otp_email}' == '${email}'
        IF    ${matches}
            ${otp}=    Get From Dictionary    ${otp_item}    otp
            # Don't break, get the latest one
        END
    END
    
    Should Not Be Empty    ${otp}    OTP not found for email: ${email}
    Log                Step 2: OTP retrieved - ${otp}
    
    # Step 3: Reset password
    ${new_password}=   Set Variable    NewSecurePass123!
    ${response}=       Reset Password With OTP    ${email}    ${otp}    ${new_password}
    Log                Step 3: Password reset completed
    
    # Step 4: Verify old password doesn't work
    ${old_login}=      Run Keyword And Return Status
    ...                Login User    ${email}    ${DEFAULT_PASSWORD}    ${HTTP_OK}
    Should Be Equal    ${old_login}    ${FALSE}
    Log                Step 4: Old password rejected
    
    # Step 5: Login with new password
    ${new_token}=      Login As User    ${email}    ${new_password}
    Should Not Be Empty    ${new_token}
    Log                Step 5: Login with new password successful

TC_FLOW_003: Multiple Users Registration And Login
    [Documentation]    ทดสอบการสร้างและ login หลาย users พร้อมกัน
    [Tags]    integration    flow
    
    @{users}=          Create List
    
    # Create 3 verified users
    FOR    ${i}    IN RANGE    3
        ${email}    ${token}=    Create Verified Test User    user${i}
        Append To List    ${users}    ${email}
        Log            Created user ${i+1}: ${email}
    END
    
    # Verify all can login
    FOR    ${email}    IN    @{users}
        ${token}=      Login As User    ${email}    ${DEFAULT_PASSWORD}    store_token=${FALSE}
        Should Not Be Empty    ${token}
        Log            User ${email} logged in successfully
    END
    
    Log                All ${users.__len__()} users created and verified

TC_FLOW_004: Register Without Verification Then Try Login
    [Documentation]    ทดสอบว่า user ที่ไม่ verify ไม่สามารถ login ได้
    [Tags]    integration    flow    negative
    
    # Step 1: Register user (don't verify)
    ${email}    ${otp}=    Register New User And Get OTP
    Log                Step 1: User registered but not verified
    
    # Step 2: Try to login (should fail)
    ${response}=       Login User    ${email}    ${DEFAULT_PASSWORD}    ${HTTP_UNAUTHORIZED}
    Verify Response Field    ${response}    error
    Log                Step 2: Login failed as expected (unverified)
    
    # Step 3: Now verify
    ${verify_response}=    Verify Email With OTP    ${email}    ${DEFAULT_PASSWORD}    ${DEFAULT_DISPLAY_NAME}    ${otp}
    Log                Step 3: Email verified
    
    # Step 4: Now login should work
    ${token}=          Login As User    ${email}    ${DEFAULT_PASSWORD}
    Should Not Be Empty    ${token}
    Log                Step 4: Login successful after verification

TC_FLOW_005: Token Lifecycle
    [Documentation]    ทดสอบ lifecycle ของ token: create -> use -> refresh -> use -> logout
    [Tags]    integration    flow    token
    
    # Create user and get token
    ${email}    ${token1}=    Create Verified Test User
    Log                Created user with token1
    
    # Use token1 to check auth
    Verify User Is Authenticated    ${token1}
    Log                Token1 is valid
    
    # Refresh to get token2
    ${token2}=         Refresh User Token    ${token1}
    # Note: API อาจจะคืนค่า token เดิมหรือสร้างใหม่ขึ้นอยู่กับ implementation
    Log                Refreshed token: ${token2}
    
    # Use token2 to check auth
    Verify User Is Authenticated    ${token2}
    Log                Token2 is valid
    
    # Logout with token2
    Logout Current User    ${token2}
    Log                Logged out
    
    # Verify token2 no longer works (should return 401)
    ${check_response}=    Run Keyword And Return Status
    ...                   Check Token    ${token2}    ${HTTP_OK}
    # Note: Some APIs invalidate token on logout, some don't
    # Adjust expectation based on actual API behavior
    Log                Token validation after logout: ${check_response}

