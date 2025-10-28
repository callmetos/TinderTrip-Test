*** Settings ***
Documentation     Test cases for password reset functionality
Resource          ../../resources/keywords/auth_keywords.robot
Resource          ../../config/test_data.robot
Suite Setup       Run Keywords
...               Initialize API Session    AND
...               Create Verified Test User For Suite
Suite Teardown    Close API Session

*** Variables ***
${VERIFIED_EMAIL}     ${EMPTY}

*** Keywords ***
Create Verified Test User For Suite
    [Documentation]    Create verified user for test suite
    ${email}    ${token}=    Create Verified Test User
    Set Suite Variable    ${VERIFIED_EMAIL}    ${email}

*** Test Cases ***
TC_PWD_001: Request Password Reset For Existing User
    [Documentation]    ทดสอบการขอ reset password สำหรับ user ที่มีอยู่
    [Tags]    password    positive    smoke
    
    Request Password Reset For User    ${VERIFIED_EMAIL}
    
    Log                Password reset requested

TC_PWD_002: Request Password Reset For Non-Existent Email
    [Documentation]    ทดสอบการขอ reset password สำหรับ email ที่ไม่มี
    [Tags]    password    negative
    
    # API ส่ง 200 เสมอเพื่อความปลอดภัย (ไม่เปิดเผยว่า email มีหรือไม่)
    ${response}=       Request Password Reset    notexist@example.com
    Verify Response Field    ${response}    message
    
    Log                Password reset request accepted (security pattern)

TC_PWD_003: Reset Password With Valid OTP
    [Documentation]    ทดสอบการ reset password ด้วย OTP ที่ถูกต้อง (SKIP: /dev/otp endpoint ไม่รวม password reset OTP)
    [Tags]    password    positive    skip    manual
    
    # Create new verified user for this test
    ${test_email}    ${test_token}=    Create Verified Test User
    
    # Request password reset
    Request Password Reset For User    ${test_email}
    
    # Get OTP
    ${otp}=            Find OTP For Email    ${test_email}
    
    # Reset password
    ${new_password}=   Set Variable    NewPassword123!
    ${response}=       Reset Password With OTP    ${test_email}    ${otp}    ${new_password}
    Verify Response Field    ${response}    message
    
    # Verify can login with new password
    ${token}=          Login As User    ${test_email}    ${new_password}
    Should Not Be Empty    ${token}
    
    Log                Password reset successful

TC_PWD_004: Reset Password With Invalid OTP
    [Documentation]    ทดสอบการ reset password ด้วย OTP ผิด
    [Tags]    password    negative
    
    Request Password Reset For User    ${VERIFIED_EMAIL}
    
    ${response}=       Reset Password With OTP    ${VERIFIED_EMAIL}    000000    NewPass123!    ${HTTP_BAD_REQUEST}
    
    Log                Invalid OTP rejected

TC_PWD_005: Reset Password With Expired OTP
    [Documentation]    ทดสอบการ reset password ด้วย OTP ที่หมดอายุ
    [Tags]    password    negative    manual    skip
    
    # This test requires waiting for OTP to expire (10 minutes)
    # In real scenario, would need to wait or manipulate time
    Log                Test skipped - requires OTP expiry time manipulation

TC_PWD_006: Request Password Reset Multiple Times
    [Documentation]    ทดสอบการขอ reset password หลายครั้ง (SKIP: /dev/otp endpoint ไม่รวม password reset OTP)
    [Tags]    password    positive    skip    manual
    
    # Create new verified user for this test
    ${test_email}    ${test_token}=    Create Verified Test User
    
    FOR    ${i}    IN RANGE    3
        Request Password Reset For User    ${test_email}
        Log            Password reset request ${i+1} sent
    END
    
    # Latest OTP should work
    ${otp}=            Find OTP For Email    ${test_email}
    Should Not Be Empty    ${otp}


