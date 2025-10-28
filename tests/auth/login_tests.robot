*** Settings ***
Documentation     Test cases for user login
Resource          ../../resources/keywords/auth_keywords.robot
Resource          ../../config/test_data.robot
Suite Setup       Run Keywords
...               Initialize API Session    AND
...               Create Verified Test User For Suite
Suite Teardown    Close API Session

*** Variables ***
${VERIFIED_EMAIL}     ${EMPTY}
${VERIFIED_TOKEN}     ${EMPTY}

*** Keywords ***
Create Verified Test User For Suite
    [Documentation]    Create verified user for test suite
    ${email}    ${token}=    Create Verified Test User
    Set Suite Variable    ${VERIFIED_EMAIL}    ${email}
    Set Suite Variable    ${VERIFIED_TOKEN}    ${token}

*** Test Cases ***
TC_LOGIN_001: Login With Valid Credentials
    [Documentation]    ทดสอบ login ด้วย email และ password ที่ถูกต้อง
    [Tags]    login    positive    smoke
    
    ${token}=          Login As User    ${VERIFIED_EMAIL}    ${DEFAULT_PASSWORD}
    Should Not Be Empty    ${token}
    
    Log                Login successful

TC_LOGIN_002: Login With Wrong Password
    [Documentation]    ทดสอบ login ด้วย password ผิด
    [Tags]    login    negative
    
    ${response}=       Login User    ${VERIFIED_EMAIL}    WrongPassword123    ${HTTP_UNAUTHORIZED}
    Verify Response Field    ${response}    message
    
    Log                Login failed as expected

TC_LOGIN_003: Login With Non-Existent Email
    [Documentation]    ทดสอบ login ด้วย email ที่ไม่มีในระบบ
    [Tags]    login    negative
    
    ${response}=       Login User    notexist@example.com    ${DEFAULT_PASSWORD}    ${HTTP_UNAUTHORIZED}
    Verify Response Field    ${response}    message
    
    Log                Login failed for non-existent user

TC_LOGIN_004: Login With Unverified User
    [Documentation]    ทดสอบ login ด้วย user ที่ยังไม่ verify email
    [Tags]    login    negative
    
    # Create unverified user
    ${email}    ${otp}=    Register New User And Get OTP
    
    # Try to login without verifying
    ${response}=       Login User    ${email}    ${DEFAULT_PASSWORD}    ${HTTP_UNAUTHORIZED}
    Verify Response Field    ${response}    message
    
    Log                Unverified user cannot login

TC_LOGIN_005: Login With Empty Email
    [Documentation]    ทดสอบ login โดยไม่ส่ง email
    [Tags]    login    negative
    
    ${response}=       Login User    ${EMPTY}    ${DEFAULT_PASSWORD}    ${HTTP_BAD_REQUEST}
    
    Log                Login failed - email required

TC_LOGIN_006: Login With Empty Password  
    [Documentation]    ทดสอบ login โดยไม่ส่ง password
    [Tags]    login    negative
    
    ${response}=       Login User    ${VERIFIED_EMAIL}    ${EMPTY}    ${HTTP_BAD_REQUEST}
    
    Log                Login failed - password required

TC_LOGIN_007: Multiple Successful Logins
    [Documentation]    ทดสอบ login หลายครั้งติดต่อกัน
    [Tags]    login    positive
    
    FOR    ${i}    IN RANGE    3
        ${token}=      Login As User    ${VERIFIED_EMAIL}    ${DEFAULT_PASSWORD}    store_token=${FALSE}
        Should Not Be Empty    ${token}
        Log            Login attempt ${i+1} successful
    END


