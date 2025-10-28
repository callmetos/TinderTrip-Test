# คู่มือการใช้งาน Auth Test

## 📋 สรุป

ได้สร้าง API Test Cases สำหรับ **TinderTrip API Authentication Endpoints** ทั้งหมด 18 test cases

## 🎯 Test Cases ที่สร้าง

### 1. Register & Verification (7 tests)
- ✅ Register ผู้ใช้ใหม่
- ✅ ตรวจสอบ duplicate email
- ✅ ตรวจสอบข้อมูลไม่ครบ
- ✅ ดึง OTP จาก dev endpoint
- ✅ Verify email ด้วย OTP
- ✅ ทดสอบ OTP ผิด
- ✅ Resend OTP

### 2. Login & Token Management (7 tests)
- ✅ Login สำเร็จ
- ✅ Login password ผิด
- ✅ Login email ไม่มีในระบบ
- ✅ Check token validity
- ✅ Check token โดยไม่มี token
- ✅ Check token ที่ผิด
- ✅ Refresh token
- ✅ Logout

### 3. Password Reset (2 tests)
- ✅ Forgot password
- ✅ Forgot password email ไม่มี

### 4. OAuth (2 tests)
- ✅ Get Google OAuth URL

## 🚀 การรัน Tests

### รัน test ทั้งหมด
```bash
cd /Users/callmetos/Desktop/E2E
source venv/bin/activate
robot --outputdir results tests/auth_test.robot
```

### รัน test เฉพาะ smoke tests
```bash
robot --outputdir results --include smoke tests/auth_test.robot
```

### รัน test เฉพาะ positive cases
```bash
robot --outputdir results --include positive tests/auth_test.robot
```

### รัน test เฉพาะ negative cases
```bash
robot --outputdir results --include negative tests/auth_test.robot
```

### รัน test แบบละเอียด (debug mode)
```bash
robot --outputdir results --loglevel DEBUG tests/auth_test.robot
```

## ⚙️ Configuration

### API Endpoint
ตั้งค่าใน `resources/api_keywords.robot`:
```robot
${BASE_URL}       https://api.tindertrip.phitik.com/api/v1
```

### Variables ที่ใช้ในการทดสอบ
- `${TEST_EMAIL}` - email สุ่มที่สร้างขึ้นระหว่าง test
- `${TEST_PASSWORD}` - Test1234!
- `${TEST_DISPLAY_NAME}` - Test User
- `${USER_TOKEN}` - JWT token ที่ได้จาก login/register

## 📝 หมายเหตุสำคัญ

### 1. Response Format
Test cases นี้ถูกออกแบบตาม API Spec ที่ให้มา หาก API จริงมี response format ต่างออกไป ต้องปรับแต่งดังนี้:

**ตัวอย่าง: หาก register response ไม่มี token field**
```robot
# แก้ไขใน tests/auth_test.robot
# จาก:
Verify Response Contains Key    ${response}    token

# เป็น:
Verify Response Contains Key    ${response}    user
# หรือเช็คตาม field ที่ API จริงส่งกลับมา
```

### 2. Status Codes
หาก API ใช้ status codes ต่างจาก spec ต้องปรับแก้:
```robot
# แก้ไข expected_status ตาม API จริง
${response}=       Post Request And Verify Status    /auth/register    ${register_data}    200
# เปลี่ยนเป็น status code ที่ถูกต้อง
```

### 3. OTP Verification Flow
Test suite ใช้ `/dev/otp` endpoint เพื่อดึง OTP สำหรับ testing หาก production ไม่มี endpoint นี้:
- ต้องใส่ OTP manual
- หรือ integrate กับระบบ email testing
- หรือใช้ test OTP ที่กำหนดไว้ล่วงหน้า

### 4. Test Data Cleanup
ปัจจุบัน test จะสร้าง test user ใหม่ทุกครั้งด้วย random email หาก database เต็ม ควรเพิ่ม:
- Test teardown เพื่อลบ test data
- ใช้ test database แยก
- Reset database ก่อนรัน test

## 🔧 การปรับแต่ง

### เพิ่ม Test Case ใหม่
```robot
TC_AUTH_XXX: ชื่อ Test Case
    [Documentation]    คำอธิบาย
    [Tags]    auth    tag1    tag2
    
    # เตรียมข้อมูล
    &{data}=          Create Dictionary    key=value
    
    # เรียก API
    ${response}=      Post Request And Verify Status    /auth/endpoint    ${data}    200
    
    # ตรวจสอบผลลัพธ์
    Verify Response Contains Key    ${response}    expected_field
    
    Log               Success
```

### เปลี่ยน Base URL
แก้ไขใน `resources/api_keywords.robot`:
```robot
${BASE_URL}       https://your-api-url.com/api/v1
```

### เพิ่ม Custom Headers
แก้ไขใน `resources/api_keywords.robot`:
```robot
Create API Session
    [Arguments]        ${alias}=api_session    ${base_url}=${BASE_URL}
    ${headers}=        Create Dictionary    
    ...                Content-Type=application/json
    ...                X-Custom-Header=value
    Create Session     ${alias}    ${base_url}    headers=${headers}
```

## 🐛 Troubleshooting

### Test ล้มเหลวด้วย Connection Error
- ตรวจสอบว่า API server ทำงานอยู่
- ตรวจสอบ URL ว่าถูกต้อง
- ตรวจสอบ network/firewall

### Test ล้มเหลวด้วย "Dictionary does not contain key"
- ตรวจสอบ response format จาก API
- ดู log.html เพื่อดู response จริง
- ปรับแต่ง test ให้ตรงกับ response format

### Test ล้มเหลวด้วย Status Code ไม่ตรง
- ตรวจสอบว่า API ส่ง status code อะไรกลับมา
- ดู log.html เพื่อดู status code จริง
- ปรับแต่ง expected_status ให้ตรงกับ API

### ไม่พบ OTP
- ตรวจสอบว่า `/dev/otp` endpoint ทำงานได้
- ตรวจสอบว่า email ที่ใช้ test ถูกต้อง
- ดู response จาก `/dev/otp` ว่ามี format อย่างไร

## 📊 ดูผลการทดสอบ

หลังรัน test เปิดไฟล์:
- `results/report.html` - รายงานสรุป
- `results/log.html` - รายงานละเอียด (แนะนำ)
- `results/output.xml` - สำหรับ CI/CD integration

## 🔍 ตัวอย่างการ Debug

```bash
# รัน test ทีละ test case
robot --outputdir results --test "TC_AUTH_001*" tests/auth_test.robot

# รัน test พร้อมดูรายละเอียด
robot --outputdir results --loglevel DEBUG --test "TC_AUTH_001*" tests/auth_test.robot

# ดู response ใน log.html
# เปิดไฟล์ results/log.html และดูที่ test case ที่ล้มเหลว
```

## ✅ ขั้นตอนต่อไป

1. **ทดสอบกับ API จริง**
   ```bash
   robot --outputdir results --include smoke tests/auth_test.robot
   ```

2. **ตรวจสอบผลลัพธ์**
   - เปิด `results/log.html`
   - ดู response ที่ได้จริง
   - ปรับแต่ง test ตาม response format

3. **ปรับแต่ง Test Cases**
   - แก้ไข expected status codes
   - แก้ไข field names ที่ต้อง verify
   - เพิ่ม/ลด test cases ตามความเหมาะสม

4. **Integration กับ CI/CD** (Optional)
   - เพิ่ม test ใน pipeline
   - ตั้งค่า automated testing
   - รายงานผลอัตโนมัติ

## 📚 Resources

- [Robot Framework User Guide](https://robotframework.org/robotframework/latest/RobotFrameworkUserGuide.html)
- [RequestsLibrary Docs](https://marketsquare.github.io/robotframework-requests/doc/RequestsLibrary.html)
- [API Spec](./API_SPEC.json)

