*** Settings ***
Documentation     Test Cases สำหรับ TinderTrip API - Authentication Endpoints
Resource          ../resources/api_keywords.robot
Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Variables ***
${TEST_EMAIL}           testuser_${RANDOM_ID}@example.com
${TEST_PASSWORD}        Test1234!
${TEST_DISPLAY_NAME}    Test User
${RANDOM_ID}            ${EMPTY}
${USER_TOKEN}           ${EMPTY}
${VERIFIED_OTP}         ${EMPTY}

*** Test Cases ***
TC_AUTH_001: ทดสอบ Register ผู้ใช้ใหม่ (สำเร็จ)
    [Documentation]    ทดสอบการลงทะเบียนผู้ใช้ใหม่พร้อมส่ง OTP
    [Tags]    auth    register    positive    smoke
    ${random_id}=      Generate Random String    8    [NUMBERS]
    Set Suite Variable    ${RANDOM_ID}    ${random_id}
    Set Suite Variable    ${TEST_EMAIL}    testuser_${random_id}@example.com
    
    &{register_data}=  Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    ...                display_name=${TEST_DISPLAY_NAME}
    
    ${response}=       Post Request And Verify Status    /auth/register    ${register_data}    200
    Verify Response Contains Key    ${response}    message
    
    ${json}=           Get Response Json    ${response}
    ${message}=        Get From Dictionary    ${json}    message
    Should Contain     ${message}    OTP
    
    Log                ลงทะเบียนสำเร็จ: ${TEST_EMAIL} (ได้รับ OTP)

TC_AUTH_002: ทดสอบ Register ด้วย Email ซ้ำ (ก่อน Verify)
    [Documentation]    Register email ซ้ำได้ถ้ายังไม่ verify - เพราะยังไม่ถูกบันทึกใน users table จริงๆ
    ...                ระบบจะเขียนทับ pending user เดิม และส่ง OTP ใหม่
    [Tags]    auth    register    positive
    
    &{register_data}=  Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    ...                display_name=${TEST_DISPLAY_NAME}
    
    ${response}=       Post Request And Verify Status    /auth/register    ${register_data}    200
    ${json}=           Get Response Json    ${response}
    ${message}=        Get From Dictionary    ${json}    message
    Should Contain     ${message}    OTP
    
    Log                Register ซ้ำสำเร็จ (pending user ถูกเขียนทับ + ส่ง OTP ใหม่)

TC_AUTH_003: ทดสอบ Register ด้วยข้อมูลไม่ครบ (ควรล้มเหลว)
    [Documentation]    ทดสอบการลงทะเบียนโดยไม่ส่ง display_name
    [Tags]    auth    register    negative
    
    &{register_data}=  Create Dictionary
    ...                email=test@example.com
    ...                password=${TEST_PASSWORD}
    
    ${response}=       Post Request And Verify Status    /auth/register    ${register_data}    400
    Log                ทดสอบข้อมูลไม่ครบสำเร็จ (คาดหวัง 400 Bad Request)

TC_AUTH_004: ทดสอบ Get OTP จากระบบ (Development Only)
    [Documentation]    ดึง OTP จาก /dev/otp endpoint สำหรับใช้ในการ verify
    [Tags]    auth    dev    otp
    
    ${response}=       Get Request And Verify Status    /dev/otp    200
    ${json}=           Get Response Json    ${response}
    Log                OTP Data: ${json}
    
    # หา OTP สำหรับ email ที่เราใช้ test
    ${data}=           Get From Dictionary    ${json}    data
    ${otps}=           Get From Dictionary    ${data}    otps
    ${otp_found}=      Set Variable    ${FALSE}
    
    FOR    ${otp_item}    IN    @{otps}
        ${email}=      Get From Dictionary    ${otp_item}    email
        ${matches}=    Evaluate    '${email}' == '${TEST_EMAIL}'
        IF    ${matches}
            ${otp}=        Get From Dictionary    ${otp_item}    otp
            Set Suite Variable    ${VERIFIED_OTP}    ${otp}
            ${otp_found}=  Set Variable    ${TRUE}
            Log            พบ OTP: ${otp} สำหรับ ${email}
            BREAK
        END
    END
    
    Should Be True     ${otp_found}    ไม่พบ OTP สำหรับ email ${TEST_EMAIL}

TC_AUTH_005: ทดสอบ Verify Email ด้วย OTP (สำเร็จ)
    [Documentation]    ทดสอบการยืนยัน email ด้วย OTP
    [Tags]    auth    verify    positive    smoke
    [Setup]    Run Keyword If    '${VERIFIED_OTP}' == '${EMPTY}'    Fail    ต้องรัน TC_AUTH_004 ก่อนเพื่อดึง OTP
    
    &{verify_data}=    Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    ...                display_name=${TEST_DISPLAY_NAME}
    ...                otp=${VERIFIED_OTP}
    
    ${response}=       Post Request And Verify Status    /auth/verify-email    ${verify_data}    201
    Verify Response Contains Key    ${response}    token
    Verify Response Contains Key    ${response}    user
    
    ${token}=          Extract Token From Response    ${response}
    Set Suite Variable    ${USER_TOKEN}    ${token}
    Log                ยืนยัน email สำเร็จและได้ token: ${token[:20]}...

TC_AUTH_005B: ทดสอบ Login หลัง Verify Email (สำเร็จ)
    [Documentation]    ทดสอบการ login หลังจาก verify email แล้ว
    [Tags]    auth    login    positive    smoke
    [Setup]    Run Keyword If    '${USER_TOKEN}' == '${EMPTY}'    Fail    ต้องรัน TC_AUTH_005 ก่อน
    
    &{login_data}=     Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    
    ${response}=       Post Request And Verify Status    /auth/login    ${login_data}    200
    Verify Response Contains Key    ${response}    token
    Verify Response Contains Key    ${response}    user
    
    ${token}=          Extract Token From Response    ${response}
    Set Suite Variable    ${USER_TOKEN}    ${token}
    Set Auth Token     ${token}
    
    ${json}=           Get Response Json    ${response}
    ${user}=           Get From Dictionary    ${json}    user
    ${email}=          Get From Dictionary    ${user}    email
    Should Be Equal    ${email}    ${TEST_EMAIL}
    
    Log                Login สำเร็จ: ${TEST_EMAIL}

TC_AUTH_005C: ทดสอบ Register ด้วย Email ซ้ำ (หลัง Verify) - ควรล้มเหลว
    [Documentation]    หลัง verify email แล้ว จะ register ซ้ำไม่ได้ เพราะบันทึกใน users table แล้ว
    ...                API จะส่ง 500 Internal Server Error พร้อม message "user already exists"
    [Tags]    auth    register    negative
    [Setup]    Run Keyword If    '${USER_TOKEN}' == '${EMPTY}'    Fail    ต้องรัน TC_AUTH_005B ก่อน
    
    &{register_data}=  Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    ...                display_name=${TEST_DISPLAY_NAME}
    
    # ควรได้ 500 error เพราะ user มีอยู่ใน database แล้ว
    ${response}=       Post Request And Verify Status    /auth/register    ${register_data}    500
    ${json}=           Get Response Json    ${response}
    
    # ตรวจสอบว่ามี error message "user already exists"
    Verify Response Contains Key    ${response}    error
    Verify Response Contains Key    ${response}    message
    
    ${message}=        Get From Dictionary    ${json}    message
    Should Contain     ${message}    already exists
    
    Log                ทดสอบสำเร็จ: ไม่สามารถ register email ที่ verify แล้วซ้ำได้ (ได้ 500 error)

TC_AUTH_006: ทดสอบ Verify Email ด้วย OTP ผิด (ควรล้มเหลว)
    [Documentation]    ทดสอบการยืนยัน email ด้วย OTP ที่ผิด
    [Tags]    auth    verify    negative
    
    &{verify_data}=    Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=${TEST_PASSWORD}
    ...                display_name=${TEST_DISPLAY_NAME}
    ...                otp=000000
    
    ${response}=       Post Request And Verify Status    /auth/verify-email    ${verify_data}    400
    Log                ทดสอบ OTP ผิดสำเร็จ (คาดหวัง 400 Bad Request)

TC_AUTH_007: ทดสอบ Login ก่อน Verify Email (ควรล้มเหลว)
    [Documentation]    ทดสอบการ login ด้วย user ใหม่ที่ยังไม่ได้ verify email
    [Tags]    auth    login    negative
    
    # สร้าง user ใหม่ที่ยังไม่ verify
    ${random_id}=      Generate Random String    8    [NUMBERS]
    ${unverified_email}=    Set Variable    unverified_${random_id}@example.com
    
    &{register_data}=  Create Dictionary
    ...                email=${unverified_email}
    ...                password=${TEST_PASSWORD}
    ...                display_name=Unverified User
    
    ${reg_response}=   Post Request And Verify Status    /auth/register    ${register_data}    200
    
    # ลอง login ทันที (ยังไม่ verify)
    &{login_data}=     Create Dictionary
    ...                email=${unverified_email}
    ...                password=${TEST_PASSWORD}
    
    ${response}=       Post Request And Verify Status    /auth/login    ${login_data}    401
    Verify Response Contains Key    ${response}    error
    
    Log                Login ล้มเหลวตามที่คาดหวัง (user ยังไม่ verify email)

TC_AUTH_008: ทดสอบ Login ด้วย Password ผิด (ควรล้มเหลว)
    [Documentation]    ทดสอบการ login ด้วย password ที่ผิด
    [Tags]    auth    login    negative
    
    &{login_data}=     Create Dictionary
    ...                email=${TEST_EMAIL}
    ...                password=WrongPassword123
    
    ${response}=       Post Request And Verify Status    /auth/login    ${login_data}    401
    Log                ทดสอบ password ผิดสำเร็จ (คาดหวัง 401 Unauthorized)

TC_AUTH_009: ทดสอบ Login ด้วย Email ที่ไม่มีในระบบ (ควรล้มเหลว)
    [Documentation]    ทดสอบการ login ด้วย email ที่ไม่มีในระบบ
    [Tags]    auth    login    negative
    
    &{login_data}=     Create Dictionary
    ...                email=notexist@example.com
    ...                password=${TEST_PASSWORD}
    
    ${response}=       Post Request And Verify Status    /auth/login    ${login_data}    401
    Log                ทดสอบ email ไม่มีในระบบสำเร็จ (คาดหวัง 401)

TC_AUTH_010: ทดสอบ Check Token (ตรวจสอบ JWT Token)
    [Documentation]    ทดสอบการตรวจสอบความถูกต้องของ JWT token
    [Tags]    auth    check    positive
    [Setup]    Run Keyword If    '${USER_TOKEN}' == '${EMPTY}'    Fail    ต้อง login ก่อนเพื่อได้ token
    
    ${response}=       Get Request With Auth And Verify Status    /auth/check    ${USER_TOKEN}    200
    Verify Response Contains Key    ${response}    email
    
    ${json}=           Get Response Json    ${response}
    ${email}=          Get From Dictionary    ${json}    email
    Should Be Equal    ${email}    ${TEST_EMAIL}
    
    Log                ตรวจสอบ token สำเร็จ

TC_AUTH_011: ทดสอบ Check Token โดยไม่ส่ง Token (ควรล้มเหลว)
    [Documentation]    ทดสอบการเรียก /auth/check โดยไม่มี token
    [Tags]    auth    check    negative
    
    ${response}=       Get Request And Verify Status    /auth/check    401
    Log                ทดสอบไม่มี token สำเร็จ (คาดหวัง 401)

TC_AUTH_012: ทดสอบ Check Token โดยส่ง Token ผิด (ควรล้มเหลว)
    [Documentation]    ทดสอบการเรียก /auth/check ด้วย token ที่ไม่ถูกต้อง
    [Tags]    auth    check    negative
    
    ${fake_token}=     Set Variable    invalid_token_12345
    ${response}=       Get Request With Auth And Verify Status    /auth/check    ${fake_token}    401
    Log                ทดสอบ token ผิดสำเร็จ (คาดหวัง 401)

TC_AUTH_013: ทดสอบ Refresh Token
    [Documentation]    ทดสอบการ refresh JWT token
    [Tags]    auth    refresh    positive
    [Setup]    Run Keyword If    '${USER_TOKEN}' == '${EMPTY}'    Fail    ต้อง login ก่อนเพื่อได้ token
    
    ${response}=       Post Request With Auth And Verify Status    /auth/refresh    ${EMPTY}    ${USER_TOKEN}    200
    Verify Response Contains Key    ${response}    token
    
    ${new_token}=      Extract Token From Response    ${response}
    Set Suite Variable    ${USER_TOKEN}    ${new_token}
    
    Log                Refresh token สำเร็จ: ${new_token[:20]}...

TC_AUTH_014: ทดสอบ Forgot Password (ส่ง OTP reset password)
    [Documentation]    ทดสอบการขอรีเซ็ตรหัสผ่าน
    [Tags]    auth    forgot-password    positive
    
    &{forgot_data}=    Create Dictionary
    ...                email=${TEST_EMAIL}
    
    ${response}=       Post Request And Verify Status    /auth/forgot-password    ${forgot_data}    200
    Verify Response Contains Key    ${response}    message
    
    Log                ส่งคำขอ forgot password สำเร็จ

TC_AUTH_015: ทดสอบ Forgot Password ด้วย Email ที่ไม่มี
    [Documentation]    ทดสอบการขอรีเซ็ตรหัสผ่านด้วย email ที่ไม่มีในระบบ (API ส่ง 200 แทน 400)
    [Tags]    auth    forgot-password    negative
    
    &{forgot_data}=    Create Dictionary
    ...                email=notexist123@example.com
    
    ${response}=       Post Request And Verify Status    /auth/forgot-password    ${forgot_data}    200
    Log                ทดสอบ email ไม่มีในระบบสำเร็จ (API คืนค่า 200 เสมอ เพื่อความปลอดภัย)

TC_AUTH_016: ทดสอบ Resend Verification OTP
    [Documentation]    ทดสอบการส่ง OTP ซ้ำสำหรับยืนยัน email
    [Tags]    auth    resend    positive
    
    # สร้าง user ใหม่ที่ยังไม่ verify
    ${random_id}=      Generate Random String    8    [NUMBERS]
    ${new_email}=      Set Variable    unverified_${random_id}@example.com
    
    &{register_data}=  Create Dictionary
    ...                email=${new_email}
    ...                password=${TEST_PASSWORD}
    ...                display_name=Unverified User
    
    ${reg_response}=   Post Request And Verify Status    /auth/register    ${register_data}    200
    
    # ขอส่ง OTP ซ้ำ
    &{resend_data}=    Create Dictionary
    ...                email=${new_email}
    
    ${response}=       Post Request And Verify Status    /auth/resend-verification    ${resend_data}    200
    Verify Response Contains Key    ${response}    message
    
    Log                ส่ง OTP ซ้ำสำเร็จ

TC_AUTH_017: ทดสอบ Logout
    [Documentation]    ทดสอบการ logout
    [Tags]    auth    logout    positive
    [Setup]    Run Keyword If    '${USER_TOKEN}' == '${EMPTY}'    Fail    ต้อง login ก่อนเพื่อได้ token
    
    ${response}=       Post Request With Auth And Verify Status    /auth/logout    ${EMPTY}    ${USER_TOKEN}    200
    Verify Response Contains Key    ${response}    message
    
    Log                Logout สำเร็จ

TC_AUTH_018: ทดสอบ Google OAuth URL
    [Documentation]    ทดสอบการขอ Google OAuth URL
    [Tags]    auth    oauth    google
    
    ${response}=       Get Request And Verify Status    /auth/google    200
    Verify Response Contains Key    ${response}    auth_url
    Verify Response Contains Key    ${response}    state
    
    ${json}=           Get Response Json    ${response}
    ${auth_url}=       Get From Dictionary    ${json}    auth_url
    Should Contain     ${auth_url}    google
    
    Log                ได้ Google OAuth URL: ${auth_url}

*** Keywords ***
Generate Random String
    [Arguments]    ${length}    ${chars}=[LETTERS]
    ${random_string}=    Evaluate    ''.join(random.choice('0123456789') for _ in range(${length}))    random
    RETURN    ${random_string}

