*** Settings ***
Documentation     ตัวอย่าง API Test Cases สำหรับทดสอบ REST API
Resource          ../resources/api_keywords.robot
Suite Setup       Create API Session
Suite Teardown    Delete All Sessions

*** Variables ***
${USER_ID}        1
${POST_ID}        1

*** Test Cases ***
TC001: ทดสอบ GET Request - ดึงข้อมูล User ทั้งหมด
    [Documentation]    ทดสอบการดึงข้อมูล users ทั้งหมด
    [Tags]    GET    users    smoke
    ${response}=       Get Request And Verify Status    /users    200
    ${json}=           Get Response Json    ${response}
    ${users_count}=    Get Length    ${json}
    Should Be True     ${users_count} > 0
    Log                จำนวน users ทั้งหมด: ${users_count}

TC002: ทดสอบ GET Request - ดึงข้อมูล User เฉพาะ ID
    [Documentation]    ทดสอบการดึงข้อมูล user ตาม ID
    [Tags]    GET    users    smoke
    ${response}=       Get Request And Verify Status    /users/${USER_ID}    200
    Verify Response Contains Key    ${response}    id
    Verify Response Contains Key    ${response}    name
    Verify Response Contains Key    ${response}    email
    ${json}=           Get Response Json    ${response}
    ${actual_id}=      Get From Dictionary    ${json}    id
    Should Be Equal As Numbers    ${actual_id}    ${USER_ID}
    Log                ดึงข้อมูล user ID ${USER_ID} สำเร็จ

TC003: ทดสอบ GET Request - ดึงข้อมูล Posts ทั้งหมด
    [Documentation]    ทดสอบการดึงข้อมูล posts ทั้งหมด
    [Tags]    GET    posts
    ${response}=       Get Request And Verify Status    /posts    200
    ${json}=           Get Response Json    ${response}
    ${posts_count}=    Get Length    ${json}
    Should Be True     ${posts_count} > 0
    Log                จำนวน posts ทั้งหมด: ${posts_count}

TC004: ทดสอบ POST Request - สร้าง Post ใหม่
    [Documentation]    ทดสอบการสร้าง post ใหม่
    [Tags]    POST    posts    smoke
    &{post_data}=      Create Dictionary
    ...                title=Test Post Title
    ...                body=This is test post body
    ...                userId=1
    ${response}=       Post Request And Verify Status    /posts    ${post_data}    201
    Verify Response Contains Key    ${response}    id
    Verify Response Value    ${response}    title    Test Post Title
    Log                สร้าง post ใหม่สำเร็จ

TC005: ทดสอบ PUT Request - แก้ไขข้อมูล Post
    [Documentation]    ทดสอบการแก้ไขข้อมูล post
    [Tags]    PUT    posts
    &{update_data}=    Create Dictionary
    ...                id=${POST_ID}
    ...                title=Updated Post Title
    ...                body=Updated post body
    ...                userId=1
    ${response}=       Put Request And Verify Status    /posts/${POST_ID}    ${update_data}    200
    Verify Response Value    ${response}    title    Updated Post Title
    Log                แก้ไข post ID ${POST_ID} สำเร็จ

TC006: ทดสอบ DELETE Request - ลบ Post
    [Documentation]    ทดสอบการลบ post
    [Tags]    DELETE    posts
    ${response}=       Delete Request And Verify Status    /posts/${POST_ID}    200
    Log                ลบ post ID ${POST_ID} สำเร็จ

TC007: ทดสอบ GET Request - ตรวจสอบ Response Headers
    [Documentation]    ทดสอบการตรวจสอบ headers ของ response
    [Tags]    GET    headers
    ${response}=       Get Request And Verify Status    /users/1    200
    ${headers}=        Set Variable    ${response.headers}
    Dictionary Should Contain Key    ${headers}    Content-Type
    Should Contain     ${headers['Content-Type']}    application/json
    Log                Headers: ${headers}

TC008: ทดสอบ GET Request - Error Handling (404)
    [Documentation]    ทดสอบการจัดการ error เมื่อไม่พบข้อมูล
    [Tags]    GET    error    negative
    ${response}=       Get Request And Verify Status    /users/9999    404
    Log                ทดสอบ 404 Error สำเร็จ

TC009: ทดสอบ GET Request - ดึงข้อมูลด้วย Query Parameters
    [Documentation]    ทดสอบการส่ง query parameters
    [Tags]    GET    query
    ${params}=         Create Dictionary    userId=1
    ${response}=       GET On Session    api_session    /posts    params=${params}
    Should Be Equal As Numbers    ${response.status_code}    200
    ${json}=           Get Response Json    ${response}
    ${posts_count}=    Get Length    ${json}
    Should Be True     ${posts_count} > 0
    Log                พบ posts ของ user ID 1 จำนวน: ${posts_count}

TC010: ทดสอบข้อมูล Nested JSON
    [Documentation]    ทดสอบการอ่านข้อมูล JSON ที่มีโครงสร้างซับซ้อน
    [Tags]    GET    json
    ${response}=       Get Request And Verify Status    /users/1    200
    ${json}=           Get Response Json    ${response}
    Verify Response Contains Key    ${response}    address
    ${address}=        Get From Dictionary    ${json}    address
    Dictionary Should Contain Key    ${address}    city
    ${city}=           Get From Dictionary    ${address}    city
    Log                City: ${city}

