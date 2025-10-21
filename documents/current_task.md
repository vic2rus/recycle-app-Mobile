We currently have multi-line comments, let's change and simplify them just one-line comments showing the intent of the functions in it. The scope is only this file(s).

Analyze the implementation/fix and let me see your plan in this format for approval before continuation:
- [ ] One-sentence problem
- [ ] Minimal change plan
- [ ] Reuse list
- [ ] Critical review
- [ ] Alternatives rejected
- [ ] Risks and rollback
- [ ] User confirmation

Task: Implement submission of items
- DONE: Selection of material (Carousel view)
- NEXT: Create submission entry details screen - entering submission details - drop off location (dropdown selection), item photo (camera), quantity, fetching total points based on quantity and material (api call for points preview). This is what the screen will look like, and drop-off location is fetched from api also, here are the details
- NEXT: Save locally so that user can enter another material submission and follow same process above from selection of material
- NEXT: After completion, show summary of submission with necesary details



/v1/customer/submissions
Request
```
{
  "location_id": 1,
  "items": [
    { "material_id": 1, "quantity": 3 },
    { "material_id": 2, "quantity": 1 }
  ]
}
```
Payload
```
{
    "success": true,
    "message": "Submission created",
    "data": {
        "user_id": 3,
        "status": "pending",
        "dropoff_id": "JCJ4B",
        "location_id": 1,
        "image_path": null,
        "updated_at": "2025-10-19T12:15:03.000000Z",
        "created_at": "2025-10-19T12:15:03.000000Z",
        "id": 5,
        "items": [
            {
                "id": 6,
                "submission_id": 5,
                "material_id": 1,
                "quantity": 3,
                "bundle_quantity": 1,
                "points_per_unit": 15000,
                "computed_points": 45000,
                "notes": null,
                "created_at": "2025-10-19T12:15:03.000000Z",
                "updated_at": "2025-10-19T12:15:03.000000Z",
                "material": {
                    "id": 1,
                    "name": "Plastic",
                    "is_active": 1,
                    "current_points_per_unit": 15000,
                    "current_bundle_quantity": 1,
                    "created_at": "2025-10-12T07:01:22.000000Z",
                    "updated_at": "2025-10-12T18:06:48.000000Z"
                }
            },
            {
                "id": 7,
                "submission_id": 5,
                "material_id": 2,
                "quantity": 1,
                "bundle_quantity": 1,
                "points_per_unit": 10000,
                "computed_points": 10000,
                "notes": null,
                "created_at": "2025-10-19T12:15:03.000000Z",
                "updated_at": "2025-10-19T12:15:03.000000Z",
                "material": {
                    "id": 2,
                    "name": "Paper",
                    "is_active": 0,
                    "current_points_per_unit": 10000,
                    "current_bundle_quantity": 1,
                    "created_at": "2025-10-12T07:01:22.000000Z",
                    "updated_at": "2025-10-19T10:58:59.000000Z"
                }
            }
        ],
        "user": {
            "id": 3,
            "first_name": "David",
            "last_name": "Brown",
            "email": "david.brown@outlook.com",
            "phone": "+2348012345678"
        },
        "location": {
            "id": 1,
            "name": "Kosofe",
            "address": "123 Main St",
            "latitude": "6.5244000",
            "longitude": "3.3792000",
            "state_id": 24,
            "lga_id": 502
        }
    },
    "meta": {
        "request_id": "512e0466-8922-4046-9844-5ee5426f6883",
        "trace": null
    }
}
```