## Generic Tasks

We currently have multi-line comments, let's change and simplify them just one-line comments showing the intent of the functions in it. The scope is only this file(s).



Analyze the implementation/fix:
Format each of these sections as headers in your response
- [ ] One-sentence problem
- [ ] Analysis of current implementation
- [ ] Minimal change plan
- [ ] Expected Result
- [ ] Estimated diff size (small, medium, large)
- [ ] Reuse list
- [ ] Critical review
- [ ] Alternatives rejected
- [ ] Risks and rollback
- [ ] User confirmation

Let me see your plan in the format above for approval before starting, do not start until approved.

I want to implement login, register, forgot password UI and logic for agents.

1- Use same UI design specs in the app used for customer login, sign up and forgot password
2- Login Flow: Use same login UI, but from the response, check if the user is an agent and navigate to agent home dashboard, this is the login response payload:
{
    "success": true,
    "message": "Login successful",
    "data": {
        "access_token": "172|E3ZJtmvBeXUOiMnSrrEeZlzxoyXEekAFyWhBpqSt76b47190",
        "refresh_token": "173|RlaPmHVX4k4kBaHVENcVfHLEPbasejAV5YKBiL2I6b76031b",
        "token_type": "Bearer",
        "expires_in": 10800,
        "abilities": [
            "agent"
        ],
        "user": {
            "id": 11,
            "first_name": "Christopher",
            "last_name": "Garri",
            "email": "chrisgarri@example.com",
            "phone": "+2348087994555",
            "avatar_url": null,
            "gender": null
        }
    },
    "meta": {
        "request_id": "d1d4e6ae-fc4a-4214-848b-8a7860270319",
        "trace": null
    }
}

3- Forgot password flow - enter email -> OTP is sent -> OTP new password is set
route: /v1/auth/forgot-password-otp
this is the request payload:
{
  "email": "chrisgarri@example.com",
  "type": "agent"
}

response payload:
{
    "success": true,
    "message": "Password reset OTP sent successfully. Please check your email.",
    "data": {
        "expires_at": "2025-11-14T11:14:16.850521Z"
    },
    "meta": {
        "request_id": "0acd7ef1-5a18-474d-a80b-577cb9fe7618",
        "trace": null
    }
}

then the new screen where user enters OTP shows and info is sent to this api
/v1/auth/reset-password-direct-otp
request payload:
{
  "email": "chrisgarri@example.com",
  "otp": "416706",
  "password": "Password12#",
  "password_confirmation": "Password12#"
}

response payload:
{
    "success": true,
    "message": "Password has been reset successfully. Please log in with your new password.",
    "data": null,
    "meta": {
        "request_id": "8d7c6686-f4dd-4139-ac36-3902f5e5acec",
        "trace": null
    }
}

4- Agent sign up
In the current sign up screen, add a new dropdown for customer or agent to know which api to call, if agent is selected, display another dropdown to fetch locations to be used in sign up so the agent can select location (do not display or send location for customer sign up)
route: /v1/agent/auth/register
request payload:
{
  "first_name": "Christopher",
  "last_name": "Garri",
  "email": "chrisgarri@example.com",
  "phone": "+2348087994555",
  "location_id": 1
}

response payload:
{
    "success": true,
    "message": "Registration successful. Your account has been sent to an admin for approval.",
    "data": {
        "user_id": 12,
        "email": "chrisgarrri@example.com"
    },
    "meta": {
        "request_id": "65e7e309-f532-4133-b17f-27f6da32ee39",
        "trace": null
    }
}

locations api - /v1/locations
dropdown should show grouped locations: states -> lgas in each state and should allow user search (use existing implementation for this, it was implemented somewhere else)
response payload:
{
    "success": true,
    "message": "Agent locations fetched successfully",
    "data": {
        "states": [
            {
                "id": 24,
                "name": "Lagos",
                "slug": "lagos",
                "lgas": [
                    {
                        "id": 503,
                        "name": "Lagos Island",
                        "slug": "lagos-island",
                        "locations": [
                            {
                                "id": 1,
                                "name": "Ikoyi RE-1",
                                "address": "123 Main St",
                                "latitude": "6.5244000",
                                "longitude": "3.3792000",
                                "created_at": "2025-10-24T20:38:16.000000Z",
                                "updated_at": "2025-10-24T20:38:16.000000Z"
                            },
                            {
                                "id": 2,
                                "name": "Ikoyi RE-2",
                                "address": "123 Main St",
                                "latitude": "6.5244000",
                                "longitude": "3.3792000",
                                "created_at": "2025-10-24T20:38:20.000000Z",
                                "updated_at": "2025-10-24T20:38:20.000000Z"
                            },
                            {
                                "id": 3,
                                "name": "Victoria Island RE-1",
                                "address": "123 Main St",
                                "latitude": "6.5244000",
                                "longitude": "3.3792000",
                                "created_at": "2025-10-24T20:38:35.000000Z",
                                "updated_at": "2025-10-24T20:38:35.000000Z"
                            }
                        ]
                    }
                ]
            }
        ]
    },
    "meta": {
        "request_id": "bc1852e1-f8e6-47a3-9710-dc01a35a3fc0",
        "trace": null
    }
}

5- Agent, admin and customer phone numbers must not accept letters at any time, ensure that is validated everywhere