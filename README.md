# Robot Framework API Testing

โปรเจกต์นี้เป็นตัวอย่างการทำ API Testing ด้วย Robot Framework พร้อมติดตั้ง library ที่จำเป็นทั้งหมด

## โครงสร้างโปรเจกต์

```
E2E/
├── tests/                      # โฟลเดอร์เก็บ test cases
│   └── api_test_example.robot  # ตัวอย่าง API test cases
├── resources/                  # โฟลเดอร์เก็บ keywords และ variables ที่ใช้ร่วมกัน
│   └── api_keywords.robot      # Custom keywords สำหรับ API testing
├── results/                    # โฟลเดอร์เก็บผลการทดสอบ
├── requirements.txt            # รายการ Python packages ที่ต้องใช้
└── README.md                   # ไฟล์นี้
```

## Libraries ที่ใช้

- **robotframework** - Framework หลักสำหรับเขียน test
- **robotframework-requests** - Library สำหรับส่ง HTTP requests
- **robotframework-jsonlibrary** - Library สำหรับจัดการ JSON
- **requests** - Python library สำหรับ HTTP

## การติดตั้ง

### 1. สร้าง Virtual Environment (แนะนำ)

```bash
python3 -m venv venv
source venv/bin/activate  # บน macOS/Linux
# หรือ
venv\Scripts\activate  # บน Windows
```

### 2. ติดตั้ง Dependencies

```bash
pip install -r requirements.txt
```

## การรัน Tests

### รัน Test ทั้งหมด

```bash
# รัน Auth tests (TinderTrip API)
robot --outputdir results tests/auth_test.robot

# รัน ตัวอย่าง API tests
robot --outputdir results tests/api_test_example.robot

# รัน test ทั้งหมดในโฟลเดอร์ tests
robot --outputdir results tests/
```

### รัน Test เฉพาะที่มี Tag ที่ระบุ

```bash
# รัน test ที่มี tag "smoke" (auth tests ที่สำคัญ)
robot --outputdir results --include smoke tests/auth_test.robot

# รัน test ที่มี tag "login"
robot --outputdir results --include login tests/auth_test.robot

# รัน test ที่มี tag "positive" (test cases ที่คาดว่าจะสำเร็จ)
robot --outputdir results --include positive tests/auth_test.robot

# รัน test ที่มี tag "negative" (test cases ที่คาดว่าจะล้มเหลว)
robot --outputdir results --include negative tests/auth_test.robot

# รัน test หลายๆ tags
robot --outputdir results --include loginORregister tests/auth_test.robot
```

### รัน Test โดยกำหนด Log Level

```bash
robot --loglevel DEBUG tests/api_test_example.robot
```

## Test Cases ที่มีอยู่

### 🔐 TinderTrip API - Authentication Tests (`tests/auth_test.robot`)
18 test cases สำหรับทดสอบ Authentication endpoints:

**Register & Verification:**
- TC_AUTH_001: Register ผู้ใช้ใหม่ (สำเร็จ)
- TC_AUTH_002: Register ด้วย Email ซ้ำ (ควรล้มเหลว)
- TC_AUTH_003: Register ด้วยข้อมูลไม่ครบ (ควรล้มเหลว)
- TC_AUTH_004: Get OTP จากระบบ (Development Only)
- TC_AUTH_005: Verify Email ด้วย OTP (สำเร็จ)
- TC_AUTH_006: Verify Email ด้วย OTP ผิด (ควรล้มเหลว)
- TC_AUTH_016: Resend Verification OTP

**Login & Token Management:**
- TC_AUTH_007: Login ด้วย Email และ Password (สำเร็จ)
- TC_AUTH_008: Login ด้วย Password ผิด (ควรล้มเหลว)
- TC_AUTH_009: Login ด้วย Email ที่ไม่มีในระบบ (ควรล้มเหลว)
- TC_AUTH_010: Check Token (ตรวจสอบ JWT Token)
- TC_AUTH_011: Check Token โดยไม่ส่ง Token (ควรล้มเหลว)
- TC_AUTH_012: Check Token โดยส่ง Token ผิด (ควรล้มเหลว)
- TC_AUTH_013: Refresh Token
- TC_AUTH_017: Logout

**Password Reset:**
- TC_AUTH_014: Forgot Password (ส่ง OTP reset password)
- TC_AUTH_015: Forgot Password ด้วย Email ที่ไม่มี (ควรล้มเหลว)

**OAuth:**
- TC_AUTH_018: Google OAuth URL

### 📝 ตัวอย่าง API Tests (`tests/api_test_example.robot`)
10 test cases ตัวอย่างการทดสอบ REST API:

1. **TC001** - ทดสอบ GET Request (ดึงข้อมูล Users ทั้งหมด)
2. **TC002** - ทดสอบ GET Request (ดึงข้อมูล User เฉพาะ ID)
3. **TC003** - ทดสอบ GET Request (ดึงข้อมูล Posts ทั้งหมด)
4. **TC004** - ทดสอบ POST Request (สร้าง Post ใหม่)
5. **TC005** - ทดสอบ PUT Request (แก้ไขข้อมูล Post)
6. **TC006** - ทดสอบ DELETE Request (ลบ Post)
7. **TC007** - ทดสอบการตรวจสอบ Response Headers
8. **TC008** - ทดสอบ Error Handling (404)
9. **TC009** - ทดสอบการใช้ Query Parameters
10. **TC010** - ทดสอบข้อมูล Nested JSON

## Custom Keywords ที่มีให้ใช้

ใน `resources/api_keywords.robot` มี keywords ที่สร้างไว้ให้ใช้งาน:

- `Create API Session` - สร้าง session สำหรับเรียก API
- `Get Request And Verify Status` - ส่ง GET request และตรวจสอบ status code
- `Post Request And Verify Status` - ส่ง POST request และตรวจสอบ status code
- `Put Request And Verify Status` - ส่ง PUT request และตรวจสอบ status code
- `Delete Request And Verify Status` - ส่ง DELETE request และตรวจสอบ status code
- `Verify Response Contains Key` - ตรวจสอบว่า response มี key ที่ระบุ
- `Verify Response Value` - ตรวจสอบค่าใน response
- `Get Response Json` - แปลง response เป็น JSON

## การดูผลการทดสอบ

หลังจากรัน test เสร็จ จะได้ไฟล์ผลลัพธ์ 3 ไฟล์:

- **report.html** - รายงานผลการทดสอบแบบย่อ
- **log.html** - รายงานผลการทดสอบแบบละเอียด
- **output.xml** - ผลการทดสอบในรูปแบบ XML

เปิดไฟล์ `report.html` หรือ `log.html` ด้วย web browser เพื่อดูผลการทดสอบ

## ตัวอย่างการเขียน Test Case ใหม่

```robot
*** Test Cases ***
TC_Custom: ทดสอบ API ของเรา
    [Documentation]    อธิบายว่า test case นี้ทำอะไร
    [Tags]    custom
    ${response}=       Get Request And Verify Status    /api/endpoint    200
    Verify Response Contains Key    ${response}    data
    Log                Test passed!
```

## API ที่ใช้ในการทดสอบ

โปรเจกต์นี้ใช้ **JSONPlaceholder** (https://jsonplaceholder.typicode.com) เป็น mock API สำหรับทดสอบ

คุณสามารถเปลี่ยน BASE_URL ใน `resources/api_keywords.robot` เพื่อทดสอบกับ API ของคุณเอง

## Tips

1. ใช้ Tags เพื่อจัดกลุ่ม test cases ให้ง่ายต่อการรัน
2. เขียน Documentation ให้ละเอียดเพื่อให้เข้าใจ test case
3. ใช้ Custom Keywords เพื่อลดการเขียนโค้ดซ้ำ
4. ตรวจสอบผลการทดสอบใน log.html เพื่อดู details ของแต่ละ step

## การปรับแต่ง

### เปลี่ยน Base URL

แก้ไขตัวแปร `${BASE_URL}` ใน `resources/api_keywords.robot`:

```robot
${BASE_URL}       https://your-api-url.com
```

### เพิ่ม Headers หรือ Authentication

แก้ไข keyword `Create API Session` เพื่อเพิ่ม headers:

```robot
Create API Session
    ${headers}=        Create Dictionary    Authorization=Bearer ${TOKEN}
    Create Session     api_session    ${BASE_URL}    headers=${headers}
```

## การช่วยเหลือและเอกสาร

- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
- [RequestsLibrary Documentation](https://marketsquare.github.io/robotframework-requests/doc/RequestsLibrary.html)
- [JSONLibrary Documentation](https://github.com/robotframework-thailand/robotframework-jsonlibrary)

## License

MIT License

