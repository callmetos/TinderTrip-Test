*** Settings ***
Documentation     Test data and constants

*** Variables ***
# Default Test User Data
${DEFAULT_PASSWORD}       Test1234!
${DEFAULT_DISPLAY_NAME}   Test User

# Test User Credentials (for reusable test accounts)
&{TEST_ACCOUNTS}
...    verified_user=verified@test.com
...    admin_user=admin@test.com

# OTP Settings
${OTP_LENGTH}             6
${OTP_EXPIRY_MINUTES}     10

# Response Messages (for verification)
${MSG_OTP_SENT}           Verification OTP sent to your email
${MSG_USER_EXISTS}        user already exists
${MSG_INVALID_CREDS}      Invalid credentials

# Status Codes
${HTTP_OK}                200
${HTTP_CREATED}           201
${HTTP_BAD_REQUEST}       400
${HTTP_UNAUTHORIZED}      401
${HTTP_FORBIDDEN}         403
${HTTP_NOT_FOUND}         404
${HTTP_CONFLICT}          409
${HTTP_SERVER_ERROR}      500

*** Keywords ***
Generate Test Email
    [Documentation]    Generate unique test email
    [Arguments]        ${prefix}=testuser
    ${timestamp}=      Get Time    epoch
    ${random}=         Evaluate    random.randint(1000, 9999)    random
    ${email}=          Set Variable    ${prefix}_${timestamp}_${random}@example.com
    RETURN             ${email}

Generate Random String
    [Documentation]    Generate random string with specified length and character set
    [Arguments]        ${length}    ${chars}=LETTERS
    IF    '${chars}' == 'NUMBERS'
        ${result}=     Evaluate    ''.join(random.choice('0123456789') for _ in range(${length}))    random
    ELSE IF    '${chars}' == 'LETTERS'
        ${result}=     Evaluate    ''.join(random.choice('abcdefghijklmnopqrstuvwxyz') for _ in range(${length}))    random
    ELSE
        ${result}=     Evaluate    ''.join(random.choice('${chars}') for _ in range(${length}))    random
    END
    RETURN             ${result}

Create Test User Data
    [Documentation]    Create dictionary with test user data
    [Arguments]        ${email}=${EMPTY}    ${password}=${DEFAULT_PASSWORD}    ${display_name}=${DEFAULT_DISPLAY_NAME}
    ${email}=          Run Keyword If    '${email}' == '${EMPTY}'    Generate Test Email    ELSE    Set Variable    ${email}
    &{user_data}=      Create Dictionary
    ...                email=${email}
    ...                password=${password}
    ...                display_name=${display_name}
    RETURN             ${user_data}


