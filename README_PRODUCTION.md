># 🏗️ E2E API Testing Framework - Production Structure

## 📁 Project Structure

```
E2E/
├── config/                         # Configuration files
│   ├── environments.robot          # Environment configs (dev/staging/prod)
│   └── test_data.robot            # Test data and constants
│
├── resources/                      # Reusable resources
│   ├── api/                       # API layer (endpoints)
│   │   ├── common_api.robot      # Common HTTP operations
│   │   └── auth_api.robot        # Authentication endpoints
│   │
│   ├── keywords/                  # Business logic keywords
│   │   ├── auth_keywords.robot   # High-level auth operations
│   │   └── common_keywords.robot # Common utilities
│   │
│   └── utils/                     # Utility functions
│       └── helpers.robot         # Helper functions
│
├── tests/                         # Test suites (organized by feature)
│   ├── auth/                     # Authentication tests
│   │   ├── register_tests.robot  # Registration tests
│   │   ├── login_tests.robot     # Login tests
│   │   └── password_tests.robot  # Password management tests
│   │
│   └── integration/              # Integration tests
│       └── full_flow_tests.robot # End-to-end flow tests
│
├── results/                       # Test results (gitignored)
├── venv/                         # Python virtual environment
├── requirements.txt              # Python dependencies
└── README_PRODUCTION.md          # This file
```

## 🎯 Architecture Layers

### Layer 1: Configuration (`config/`)
- **Purpose**: Centralize all configurations
- **Files**:
  - `environments.robot`: Environment-specific settings (URLs, timeouts)
  - `test_data.robot`: Test data, constants, and data generators

### Layer 2: API Layer (`resources/api/`)
- **Purpose**: Direct API endpoint interactions
- **Responsibilities**:
  - HTTP request/response handling
  - Endpoint definitions
  - Low-level API operations
- **Files**:
  - `common_api.robot`: Generic HTTP methods (GET, POST, PUT, DELETE)
  - `auth_api.robot`: Authentication-specific endpoints

### Layer 3: Keywords Layer (`resources/keywords/`)
- **Purpose**: Business logic and workflows
- **Responsibilities**:
  - Combine API calls into meaningful operations
  - Handle complex workflows
  - State management
- **Files**:
  - `auth_keywords.robot`: High-level auth operations
  - `common_keywords.robot`: Reusable utilities

### Layer 4: Utils Layer (`resources/utils/`)
- **Purpose**: Utility functions
- **Responsibilities**:
  - File operations
  - Data manipulation
  - Helper functions

### Layer 5: Test Layer (`tests/`)
- **Purpose**: Actual test cases
- **Organization**: By feature/module
- **Focus**: Test scenarios, not implementation details

## 🚀 Quick Start

### 1. Setup
```bash
cd /Users/callmetos/Desktop/E2E
source venv/bin/activate
pip install -r requirements.txt
```

### 2. Run Tests

#### Run all tests
```bash
robot --outputdir results tests/
```

#### Run specific test suite
```bash
robot --outputdir results tests/auth/register_tests.robot
robot --outputdir results tests/auth/login_tests.robot
robot --outputdir results tests/auth/password_tests.robot
```

#### Run by tags
```bash
# Run smoke tests
robot --outputdir results --include smoke tests/

# Run positive tests only
robot --outputdir results --include positive tests/

# Run negative tests only
robot --outputdir results --include negative tests/

# Run integration tests
robot --outputdir results --include integration tests/
```

#### Run by test case
```bash
robot --outputdir results --test "TC_LOGIN_001*" tests/
```

### 3. Switch Environment
Edit `config/environments.robot`:
```robot
${ENV}    dev      # or staging, prod
```

Or pass as variable:
```bash
robot --variable ENV:staging --outputdir results tests/
```

## 📊 Test Organization

### Test Naming Convention
```
TC_<FEATURE>_<NUMBER>: <Description>

Examples:
- TC_REG_001: Register New User Successfully
- TC_LOGIN_001: Login With Valid Credentials
- TC_PWD_001: Request Password Reset For Existing User
- TC_FLOW_001: Complete User Registration And Login Flow
```

### Test Tags
- `smoke`: Critical tests that must pass
- `positive`: Happy path tests
- `negative`: Error/validation tests
- `integration`: End-to-end flow tests
- `<feature>`: register, login, password, etc.

## 🏭 Production Best Practices

### 1. Environment Management
```robot
# Good: Use environment-specific configs
${base_url}=    Get Base URL

# Bad: Hardcode URLs
${base_url}=    https://api.example.com
```

### 2. Test Data Management
```robot
# Good: Use test data generators
${email}=    Generate Test Email

# Bad: Use static test data
${email}=    test@example.com
```

### 3. Layer Separation
```robot
# Good: Test calls keywords, keywords call APIs
# Test Layer
TC_LOGIN_001: Login Successfully
    ${token}=    Login As User    ${email}    ${password}

# Keywords Layer
Login As User
    ${response}=    Login User    ${email}    ${password}
    ${token}=       Extract Token From Response    ${response}
    RETURN          ${token}

# API Layer
Login User
    &{data}=        Create Dictionary    email=${email}    password=${password}
    ${response}=    Send POST Request    /auth/login    ${data}
    RETURN          ${response}
```

### 4. Error Handling
```robot
# Good: Expect and verify errors
${response}=    Login User    ${email}    wrong_password    ${HTTP_UNAUTHORIZED}
Verify Response Field    ${response}    error

# Bad: Let test fail unexpectedly
${response}=    Login User    ${email}    wrong_password
```

### 5. State Management
```robot
# Good: Use Suite Setup/Teardown
Suite Setup       Initialize API Session
Suite Teardown    Close API Session

# Good: Store state in suite variables
Set Suite Variable    ${CURRENT_USER_TOKEN}    ${token}
```

## 🔧 Customization

### Adding New API Endpoints

1. **Add to API layer** (`resources/api/`)
```robot
# resources/api/user_api.robot
Get User Profile
    [Arguments]        ${user_id}    ${token}    ${expected_status}=${HTTP_OK}
    ${response}=       Send Authenticated GET Request    /users/${user_id}    ${token}    ${expected_status}
    RETURN             ${response}
```

2. **Add keywords** (`resources/keywords/`)
```robot
# resources/keywords/user_keywords.robot
View My Profile
    [Arguments]        ${token}=${CURRENT_USER_TOKEN}
    ${response}=       Get User Profile    me    ${token}
    ${profile}=        Parse JSON Response    ${response}
    RETURN             ${profile}
```

3. **Add tests** (`tests/`)
```robot
# tests/user/profile_tests.robot
TC_PROFILE_001: View Own Profile
    ${profile}=    View My Profile
    Log            Profile: ${profile}
```

### Adding New Test Suite

1. Create directory: `tests/<feature>/`
2. Create test file: `<feature>_tests.robot`
3. Import required resources
4. Write test cases

## 📈 CI/CD Integration

### Example GitLab CI
```yaml
test:
  stage: test
  script:
    - python3 -m venv venv
    - source venv/bin/activate
    - pip install -r requirements.txt
    - robot --outputdir results --variable ENV:${CI_ENV} tests/
  artifacts:
    when: always
    paths:
      - results/
```

### Example GitHub Actions
```yaml
- name: Run Robot Framework Tests
  run: |
    python -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    robot --outputdir results --variable ENV:${{ secrets.TEST_ENV }} tests/
```

## 🐛 Debugging

### Run with debug logging
```bash
robot --loglevel DEBUG --outputdir results tests/
```

### Run single test for debugging
```bash
robot --outputdir results --test "TC_LOGIN_001*" tests/auth/login_tests.robot
```

### Check specific layer
```bash
# Test API layer directly
robot --outputdir results resources/api/auth_api.robot
```

## 📚 Additional Resources

- [Robot Framework User Guide](https://robotframework.org/robotframework/)
- [RequestsLibrary Docs](https://marketsquare.github.io/robotframework-requests/)
- [Best Practices](https://github.com/robotframework/HowToWriteGoodTestCases)

## 🎯 Key Advantages of This Structure

1. **Maintainability**: Changes in one layer don't affect others
2. **Reusability**: Keywords can be used across multiple tests
3. **Scalability**: Easy to add new features/tests
4. **Readability**: Clear separation of concerns
5. **Testability**: Each layer can be tested independently
6. **Environment Management**: Easy to switch between environments
7. **Team Collaboration**: Clear structure for multiple team members

## 📞 Support

For issues or questions:
1. Check test logs in `results/log.html`
2. Review API responses in `results/output.xml`
3. Verify environment configuration
4. Check API endpoint documentation


