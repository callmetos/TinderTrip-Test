*** Settings ***
Documentation     Test cases for user registration
Resource          ../../resources/keywords/auth_keywords.robot
Resource          ../../config/test_data.robot
Suite Setup       Initialize API Session
Suite Teardown    Close API Session

*** Variables ***
${TEST_EMAIL}         ${EMPTY}
${TEST_OTP}           ${EMPTY}

*** Test Cases ***
TC_REG_001: Register New User Successfully
    [Documentation]    ทดสอบการลงทะเบียนผู้ใช้ใหม่สำเร็จ
    [Tags]    register    positive    smoke
    
    ${email}    ${otp}=    Register New User And Get OTP
    Set Suite Variable     ${TEST_EMAIL}    ${email}
    Set Suite Variable     ${TEST_OTP}      ${otp}
    
    Log                User registered: ${email}

TC_REG_002: Register With Duplicate Email Before Verification
    [Documentation]    Register email ซ้ำได้ถ้ายังไม่ verify (pending user)
    [Tags]    register    positive
    
    ${response}=       Register User    ${TEST_EMAIL}    ${DEFAULT_PASSWORD}    ${DEFAULT_DISPLAY_NAME}
    Verify Response Field Contains    ${response}    message    OTP
    
    Log                Duplicate registration allowed for pending user

TC_REG_003: Register Without Required Fields
    [Documentation]    ทดสอบ register โดยไม่ส่ง display_name
    [Tags]    register    negative
    
    ${email}=          Generate Test Email
    &{data}=           Create Dictionary    email=${email}    password=${DEFAULT_PASSWORD}
    ${response}=       Send POST Request    /auth/register    ${data}    ${HTTP_BAD_REQUEST}
    
    Log                Validation error as expected

TC_REG_004: Register With Invalid Email Format
    [Documentation]    ทดสอบ register ด้วย email format ไม่ถูกต้อง
    [Tags]    register    negative
    
    ${response}=       Register User    invalid-email    ${DEFAULT_PASSWORD}    Test User    ${HTTP_BAD_REQUEST}
    
    Log                Invalid email format rejected

TC_REG_005: Register With Weak Password
    [Documentation]    ทดสอบ register ด้วย password ที่อ่อนแอ
    [Tags]    register    negative
    
    ${email}=          Generate Test Email
    ${response}=       Register User    ${email}    123    Test User    ${HTTP_BAD_REQUEST}
    
    Log                Weak password rejected

TC_REG_006: Resend Verification OTP
    [Documentation]    ทดสอบการส่ง OTP ซ้ำ
    [Tags]    register    positive
    
    ${email}=          Generate Test Email
    ${reg_response}=   Register User    ${email}    ${DEFAULT_PASSWORD}    Test User
    
    ${response}=       Resend Verification OTP    ${email}
    Verify Response Field    ${response}    message
    
    Log                OTP resent successfully

