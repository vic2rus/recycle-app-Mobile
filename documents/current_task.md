# Customer Address Management APIs

## Customer Endpoints (Authenticated as Customer)

All endpoints require authentication: `auth:sanctum` with `abilities:customer`

Base URL: `/v1/customer`

### 1. List All Addresses
- **Method:** `GET`
- **Endpoint:** `/addresses`
- **Description:** List all addresses for the authenticated customer
- **Response:** Returns addresses ordered by default status (default first) then by ID (newest first)
- **Controller:** `CustomerAddressesController@index`

### 2. Create New Address
- **Method:** `POST`
- **Endpoint:** `/addresses`
- **Description:** Store a new address for the authenticated customer
- **Request Body:**
  - `address_line` (required, string, max:1000): The address line
  - `latitude` (required, numeric, between:-90,90): Latitude coordinate
  - `longitude` (required, numeric, between:-180,180): Longitude coordinate
  - `notes` (optional, string, max:500): Additional notes about the address
  - `is_default` (optional, boolean): Whether this address should be set as default
- **Response:** Returns created address with status 201
- **Controller:** `CustomerAddressesController@store`
- **Validation:** `StoreCustomerAddressRequest`
- **Note:** If `is_default` is true, automatically unsets all other default addresses

### 3. Get Single Address
- **Method:** `GET`
- **Endpoint:** `/addresses/{address}`
- **Description:** Show a single address by ID
- **Parameters:**
  - `address` (required, integer): Address ID
- **Response:** Returns the address if it belongs to the authenticated customer
- **Error:** Returns 404 if address doesn't belong to user
- **Controller:** `CustomerAddressesController@show`

### 4. Update Address
- **Method:** `PUT`
- **Endpoint:** `/addresses/{address}`
- **Description:** Update an existing address
- **Parameters:**
  - `address` (required, integer): Address ID
- **Request Body:**
  - `address_line` (optional, string, max:1000): The address line
  - `latitude` (optional, numeric, between:-90,90): Latitude coordinate
  - `longitude` (optional, numeric, between:-180,180): Longitude coordinate
  - `notes` (optional, string, max:500): Additional notes about the address
  - `is_default` (optional, boolean): Whether this address should be set as default
- **Response:** Returns updated address
- **Error:** Returns 404 if address doesn't belong to user
- **Controller:** `CustomerAddressesController@update`
- **Validation:** `UpdateCustomerAddressRequest`
- **Note:** If `is_default` is updated to true, automatically unsets all other default addresses

### 5. Delete Address
- **Method:** `DELETE`
- **Endpoint:** `/addresses/{address}`
- **Description:** Delete an address
- **Parameters:**
  - `address` (required, integer): Address ID
- **Response:** Returns success message
- **Error:** Returns 404 if address doesn't belong to user
- **Controller:** `CustomerAddressesController@destroy`

### 6. Set Address as Default
- **Method:** `PATCH`
- **Endpoint:** `/addresses/{address}/default`
- **Description:** Set an address as the default address for the customer
- **Parameters:**
  - `address` (required, integer): Address ID
- **Response:** Returns updated address with default status
- **Error:** Returns 404 if address doesn't belong to user
- **Controller:** `CustomerAddressesController@setDefault`
- **Note:** Automatically unsets all other default addresses

---

## Admin Endpoints (Authenticated as Admin)

All endpoints require authentication: `auth:sanctum` with `abilities:admin`

Base URL: `/v1/admin`

### 1. List All Addresses for a Customer
- **Method:** `GET`
- **Endpoint:** `/customers/{customer}/addresses`
- **Description:** List all addresses for a specific customer
- **Parameters:**
  - `customer` (required, integer): Customer ID
- **Response:** Returns addresses ordered by default status (default first) then by ID (newest first)
- **Controller:** `AdminCustomerAddressesController@index`
- **Note:** Validates that customer exists and has user_type 'customer'

### 2. Create Address for a Customer
- **Method:** `POST`
- **Endpoint:** `/customers/{customer}/addresses`
- **Description:** Store a new address for a specific customer
- **Parameters:**
  - `customer` (required, integer): Customer ID
- **Request Body:**
  - `address_line` (required, string, max:1000): The address line
  - `latitude` (required, numeric, between:-90,90): Latitude coordinate
  - `longitude` (required, numeric, between:-180,180): Longitude coordinate
  - `notes` (optional, string, max:500): Additional notes about the address
  - `is_default` (optional, boolean): Whether this address should be set as default
- **Response:** Returns created address with status 201
- **Controller:** `AdminCustomerAddressesController@store`
- **Validation:** `StoreCustomerAddressRequest`
- **Note:** If `is_default` is true, automatically unsets all other default addresses

### 3. Get Single Address for a Customer
- **Method:** `GET`
- **Endpoint:** `/customers/{customer}/addresses/{address}`
- **Description:** Show a single address by ID for a specific customer
- **Parameters:**
  - `customer` (required, integer): Customer ID
  - `address` (required, integer): Address ID
- **Response:** Returns the address if it belongs to the specified customer
- **Error:** Returns 404 if address doesn't belong to customer
- **Controller:** `AdminCustomerAddressesController@show`

### 4. Update Address for a Customer
- **Method:** `PUT`
- **Endpoint:** `/customers/{customer}/addresses/{address}`
- **Description:** Update an existing address for a specific customer
- **Parameters:**
  - `customer` (required, integer): Customer ID
  - `address` (required, integer): Address ID
- **Request Body:**
  - `address_line` (optional, string, max:1000): The address line
  - `latitude` (optional, numeric, between:-90,90): Latitude coordinate
  - `longitude` (optional, numeric, between:-180,180): Longitude coordinate
  - `notes` (optional, string, max:500): Additional notes about the address
  - `is_default` (optional, boolean): Whether this address should be set as default
- **Response:** Returns updated address
- **Error:** Returns 404 if address doesn't belong to customer
- **Controller:** `AdminCustomerAddressesController@update`
- **Validation:** `UpdateCustomerAddressRequest`
- **Note:** If `is_default` is updated to true, automatically unsets all other default addresses

### 5. Delete Address for a Customer
- **Method:** `DELETE`
- **Endpoint:** `/customers/{customer}/addresses/{address}`
- **Description:** Delete an address for a specific customer
- **Parameters:**
  - `customer` (required, integer): Customer ID
  - `address` (required, integer): Address ID
- **Response:** Returns success message
- **Error:** Returns 404 if address doesn't belong to customer
- **Controller:** `AdminCustomerAddressesController@destroy`

---

## Customer Submission Creation API (Address Formats)

### Create Submission
- **Method:** `POST`
- **Endpoint:** `/v1/customer/submissions`
- **Description:** Create a new submission (pickup or dropoff) for the authenticated customer
- **Authentication:** `auth:sanctum` with `abilities:customer`
- **Controller:** `CustomerSubmissionsController@store`
- **Validation:** `StoreCustomerSubmissionRequest`

#### Request Body (Common Fields)
- `type` (required, string, in:pickup,dropoff): Submission type
- `location_id` (required, integer): Agent location ID where submission is made
- `items` (required, array, min:1): Array of material items
  - `items[].material_id` (required, integer): Material ID
  - `items[].quantity` (required, integer, min:1): Quantity of material
  - `items[].image_url` (optional, string, url, max:300): Image URL for the item
  - `items[].image_base64` (optional, string, regex): Base64 encoded image (format: `data:image/{jpeg|jpg|png|gif|webp};base64,{data}`)
- `image` (optional, file, image, max:5120KB): Submission-level image file (legacy, backward compatibility)
- `image_base64` (optional, string, regex): Submission-level base64 encoded image (format: `data:image/{jpeg|jpg|png|gif|webp};base64,{data}`)

#### Address Formats for Pickup Submissions

When `type` is `pickup`, you must provide address information using **one of two formats**:

##### Format 1: Using Saved Customer Address (Recommended)
Reference an existing saved address by ID:
```json
{
  "type": "pickup",
  "location_id": 1,
  "customer_address_id": 5,
  "pickup_notes": "Optional notes override",
  "items": [...]
}
```

**Fields:**
- `customer_address_id` (required if `pickup_address_line` not provided, integer): ID of existing customer address
- `pickup_notes` (optional, string, max:500): Additional notes (overrides saved address notes if provided)

**Behavior:**
- System fetches the saved address and uses its `address_line`, `latitude`, `longitude`
- If `pickup_notes` is provided, it overrides the saved address notes
- Validates that the address belongs to the authenticated customer

##### Format 2: Using Inline Address Fields
Provide address details directly in the request:
```json
{
  "type": "pickup",
  "location_id": 1,
  "pickup_address_line": "123 Main Street, Lagos",
  "pickup_latitude": 6.5244,
  "pickup_longitude": 3.3792,
  "pickup_notes": "Ring doorbell twice",
  "items": [...]
}
```

**Fields:**
- `pickup_address_line` (required if `customer_address_id` not provided, string, max:1000): The pickup address
- `pickup_latitude` (required if `pickup_address_line` provided, numeric, between:-90,90): Latitude coordinate
- `pickup_longitude` (required if `pickup_address_line` provided, numeric, between:-180,180): Longitude coordinate
- `pickup_notes` (optional, string, max:500): Additional notes about the pickup location

**Validation Rules:**
- Either `customer_address_id` OR `pickup_address_line` must be provided (mutually exclusive)
- If `pickup_address_line` is provided, `pickup_latitude` and `pickup_longitude` are required
- If `customer_address_id` is provided, inline address fields are ignored

#### Address Formats for Dropoff Submissions

When `type` is `dropoff`, address fields are **optional**:
```json
{
  "type": "dropoff",
  "location_id": 1,
  "items": [...]
}
```

All pickup address fields (`customer_address_id`, `pickup_address_line`, `pickup_latitude`, `pickup_longitude`, `pickup_notes`) are optional for dropoff submissions.

#### Response
- **Status:** 201 Created
- **Body:** Created submission object with:
  - Submission details (id, dropoff_id, type, status, etc.)
  - Items array with material information
  - Location information
  - User information
  - Pickup address fields (if type is pickup)

#### Side Effects
- Creates submission record in `pending` status
- Creates submission items with computed points
- Generates unique `dropoff_id`
- Uploads images to Cloudinary (if base64) or local storage (if file)
- Creates timeline event (`created`)
- Sends notifications to customer and agents
- Logs audit trail

#### Example Request (Pickup with Saved Address)
```json
{
  "type": "pickup",
  "location_id": 1,
  "customer_address_id": 5,
  "items": [
    {
      "material_id": 1,
      "quantity": 10,
      "image_base64": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
    }
  ],
  "image_base64": "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
}
```

#### Example Request (Pickup with Inline Address)
```json
{
  "type": "pickup",
  "location_id": 1,
  "pickup_address_line": "123 Main Street, Victoria Island, Lagos",
  "pickup_latitude": 6.4281,
  "pickup_longitude": 3.4219,
  "pickup_notes": "Gate code: 1234",
  "items": [
    {
      "material_id": 2,
      "quantity": 5,
      "image_url": "https://example.com/image.jpg"
    }
  ]
}
```

#### Example Request (Dropoff)
```json
{
  "type": "dropoff",
  "location_id": 1,
  "items": [
    {
      "material_id": 3,
      "quantity": 20,
      "image_base64": "data:image/png;base64,iVBORw0KGgo..."
    }
  ]
}
```

---

## Common Features

### Audit Logging
All address operations (create, update, delete, set default) are logged in the audit log system with:
- Action type (e.g., `customer_addresses.create`, `admin.customer_addresses.update`)
- Status (success)
- Resource type (`customer_address`)
- Resource ID
- Before/after state (for updates)
- User context (customer ID for customer endpoints, admin ID + customer ID for admin endpoints)

### Default Address Management
- Only one address can be set as default per customer
- Setting an address as default automatically unsets all other default addresses
- Default addresses are returned first in list endpoints

### Authorization
- Customer endpoints: Users can only access/modify their own addresses
- Admin endpoints: Admins can manage addresses for any customer
- All endpoints validate ownership/belonging before operations

### Response Format
All endpoints return standardized JSON responses:
- Success: `{ "success": true, "message": "...", "data": {...} }`
- Error: `{ "success": false, "message": "...", "data": null }`

