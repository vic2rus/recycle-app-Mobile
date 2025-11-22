# Customer Achievements API

## Route
**GET** `/api/v1/customer/achievements`

**Authentication**: Required (Bearer token with `customer` ability)

## Input
No request body or query parameters required.

**Headers:**
- `Authorization: Bearer {customer_token}`

## Output

### Success Response (200 OK)

```json
{
  "success": true,
  "message": "Achievements fetched successfully",
  "data": [
    {
      "id": 1,
      "name": "First Submission",
      "description": "Congrats on making your first recycling submission!",
      "submissions_required": 1,
      "is_unlocked": true,
      "unlocked_at": "2023-10-27T10:00:00.000000Z"
    },
    {
      "id": 2,
      "name": "Recycler Level 5",
      "description": "Five approved submissions milestone.",
      "submissions_required": 5,
      "is_unlocked": false,
      "unlocked_at": null
    },
    {
      "id": 3,
      "name": "Recycler Level 10",
      "description": "Ten approved submissions achieved.",
      "submissions_required": 10,
      "is_unlocked": false,
      "unlocked_at": null
    }
  ],
  "meta": {
    "request_id": "uuid-here",
    "trace": null
  }
}
```

### Response Fields

- **id** (integer): Achievement threshold ID
- **name** (string): Achievement name
- **description** (string): Achievement description
- **submissions_required** (integer): Number of approved submissions needed to unlock
- **is_unlocked** (boolean): Whether the authenticated customer has unlocked this achievement
- **unlocked_at** (string|null): ISO 8601 timestamp when the achievement was unlocked, or `null` if not unlocked

### Notes

- Achievements are ordered by `submissions_required` (ascending)
- The `is_unlocked` field indicates whether the current authenticated customer has unlocked each achievement
- `unlocked_at` is only populated when `is_unlocked` is `true`

