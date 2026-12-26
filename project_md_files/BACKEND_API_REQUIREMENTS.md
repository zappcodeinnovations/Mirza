# Backend API Requirements (Django / DRF — `FlutterAppApi`)

This document specifies the backend endpoints required by the Flutter mobile app (`Mirza / Demand AI`) for:
1. **Home Page Data Import & Background Processing (~4–5 min async jobs)**
2. **E-Commerce Platform Connections (Shopify, WooCommerce, Amazon, Flipkart, Myntra)**
3. **Top 10 Product — 6-Month Performance & 6-Month Prediction** *(optional / Phase 2)*

> **Base URL:** `https://mirza.zappcode.in/api/`  
> **Authentication:** All endpoints below require JWT Bearer auth (`IsActiveClientUser`), scoped to `client_org = request.user.client`.

---

## 1. Data Import & Background Job Processing

The Flutter app already calls these endpoints from `lib/services/data_import_service.dart` and `lib/controllers/data_import_controller.dart`.

### 1.1 Check User Data Source Status
- **Endpoint:** `GET data-sources/status/`
- **Purpose:** Called on the Home screen (`DashboardView`) to decide whether to show the **"Import Your Data"** popup.
  - If `has_imported_data == true` OR `connected_platforms` is non-empty, **no popup is shown**.
  - If `active_job` is running, the app immediately resumes polling it and shows the progress banner.
- **Response (`200 OK`):**
```json
{
  "has_imported_data": false,
  "connected_platforms": [
    {
      "id": "shopify",
      "name": "Shopify",
      "description": "Sync orders, SKUs & inventory in real time",
      "auth_type": "oauth",
      "status": "connected",
      "store_name": "mystore.myshopify.com",
      "last_synced_at": "2026-12-23T10:30:00Z"
    }
  ],
  "active_job": {
    "job_id": "job_98765",
    "status": "processing",
    "progress_pct": 45,
    "processed_rows": 4500,
    "total_rows": 10000,
    "error_message": null,
    "data_type": "sales"
  }
}
```
> Note: `active_job` can be `null` if no job is currently running.

---

### 1.2 Upload Sales / Product / Stock File (Async)
- **Endpoint:** `POST data-import/upload/`
- **Content-Type:** `multipart/form-data`
- **Form Fields:**
  - `file`: `.csv`, `.xlsx`, or `.xls` file
  - `data_type`: `"sales"` | `"products"` | `"stock"`
- **Backend Behavior:**
  - Validate file extension and headers.
  - Save file temporarily and dispatch an **asynchronous background task** (Celery / RQ / `threading` worker) to parse with `pandas` / `openpyxl` and insert/upsert into `admin_app.models` (`SalesData`, `Product`, `StockData`) for `client_org = request.user.client`.
  - **Do not block the HTTP request** for the 4–5 minute processing time — return `202 Accepted` immediately with a `job_id`.
- **Response (`202 Accepted`):**
```json
{
  "success": true,
  "job_id": "job_98765",
  "status": "queued",
  "data_type": "sales",
  "message": "Data uploaded! Processing in backend."
}
```
- **Error Response (`400 Bad Request`):**
```json
{
  "success": false,
  "message": "Invalid CSV format: missing required column 'sku_code'."
}
```

---

### 1.3 Poll Background Job Status
- **Endpoint:** `GET data-import/status/<job_id>/`
- **Purpose:** Polled by the Flutter app every **5 seconds** while `status` is `"queued"` or `"processing"`.
- **Valid `status` values:** `"queued"`, `"processing"`, `"completed"`, `"failed"`
- **Response (`200 OK`):**
```json
{
  "job_id": "job_98765",
  "status": "processing",
  "progress_pct": 60,
  "processed_rows": 6000,
  "total_rows": 10000,
  "error_message": null,
  "data_type": "sales"
}
```
- When `status` becomes `"completed"`, the app stops polling and automatically refreshes `GET dashboard/data/`.

---

## 2. E-Commerce Platform Integrations (Shopify & Others)

### 2.1 List Available & Connected Platforms
- **Endpoint:** `GET integrations/platforms/`
- **Response (`200 OK`):**
```json
{
  "platforms": [
    {
      "id": "shopify",
      "name": "Shopify",
      "description": "Sync orders, SKUs & inventory in real time",
      "auth_type": "oauth",
      "status": "disconnected",
      "store_name": null,
      "last_synced_at": null
    },
    {
      "id": "woocommerce",
      "name": "WooCommerce",
      "description": "Connect your WordPress WooCommerce store",
      "auth_type": "api_key",
      "status": "disconnected",
      "store_name": null,
      "last_synced_at": null
    },
    {
      "id": "amazon",
      "name": "Amazon Seller",
      "description": "Track Amazon marketplace sales & returns",
      "auth_type": "oauth",
      "status": "disconnected",
      "store_name": null,
      "last_synced_at": null
    },
    {
      "id": "flipkart",
      "name": "Flipkart",
      "description": "Import Flipkart seller orders & stock",
      "auth_type": "api_key",
      "status": "disconnected",
      "store_name": null,
      "last_synced_at": null
    },
    {
      "id": "myntra",
      "name": "Myntra",
      "description": "Sync Myntra fashion sales & returns",
      "auth_type": "api_key",
      "status": "disconnected",
      "store_name": null,
      "last_synced_at": null
    }
  ]
}
```

---

### 2.2 Connect a Platform
- **Endpoint:** `POST integrations/<platform>/connect/`
- **Request Body (`application/json`):**
  - For **Shopify**:
    ```json
    {
      "store_domain": "mystore.myshopify.com",
      "api_token": "shpat_optional_custom_app_token"
    }
    ```
  - For **Other Platforms** (`woocommerce`, `amazon`, `flipkart`, `myntra`):
    ```json
    {
      "store_name": "My Store",
      "api_token": "consumer_key_or_api_secret"
    }
    ```
- **Backend Behavior:**
  - **Option A — Token / Custom App Flow (`api_token` provided):**
    - Verify credentials against the platform API (e.g. Shopify `GET https://{store_domain}/admin/api/2024-10/shop.json` with `X-Shopify-Access-Token`).
    - Encrypt and save credentials in DB (`StoreConnection` model linked to `client_org`).
    - Enqueue an initial historical sync job (`job_id`) and return `202`:
    ```json
    {
      "success": true,
      "message": "Shopify connected! Syncing sales in background.",
      "job_id": "job_shopify_001",
      "status": "queued"
    }
    ```
  - **Option B — Browser OAuth Flow (`api_token` omitted):**
    - Build the platform OAuth authorize URL and return `auth_url`:
    ```json
    {
      "success": true,
      "message": "Complete authorization in browser.",
      "auth_url": "https://mystore.myshopify.com/admin/oauth/authorize?client_id=..."
    }
    ```
    - Implement `GET integrations/shopify/callback/` to exchange `code` for a permanent `access_token`, save it, and start the initial sync job.

---

### 2.3 Trigger Manual Sync
- **Endpoint:** `POST integrations/<platform>/sync/`
- **Backend Behavior:** Enqueues a background sync job to fetch latest orders, SKUs, returns, and stock from the connected store.
- **Response (`202 Accepted`):**
```json
{
  "success": true,
  "message": "Sync started in background.",
  "job_id": "job_sync_002",
  "status": "queued"
}
```

---

### 2.4 Disconnect a Platform
- **Endpoint:** `DELETE integrations/<platform>/disconnect/`
- **Backend Behavior:** Removes/revokes stored tokens and sets status to `"disconnected"`.
- **Response (`200 OK`):**
```json
{
  "success": true,
  "message": "Store disconnected."
}
```

---

### 2.5 Ongoing Sales Tracking (Webhooks & Cron)
- **Shopify Webhooks:** Register `orders/create`, `orders/updated`, `refunds/create`, and `inventory_levels/update` pointing to `POST /api/integrations/shopify/webhook/` (verify `X-Shopify-Hmac-Sha256` signature) to upsert into `SalesData` / `StockData` in real time.
- **Scheduled Backup Sync:** Run a periodic cron/Celery beat task (every 1–6 hours) for all active `StoreConnection` records.

---

## 3. Suggested Django Models (`admin_app` or `FlutterAppApi`)

1. **`DataImportJob`**:
   - `job_id` (UUID/CharField, primary/unique)
   - `client_org` (ForeignKey to Client)
   - `created_by` (ForeignKey to User)
   - `data_type` (`sales` | `products` | `stock` | `platform_sync`)
   - `status` (`queued` | `processing` | `completed` | `failed`)
   - `progress_pct` (IntegerField, 0–100)
   - `processed_rows` (IntegerField)
   - `total_rows` (IntegerField)
   - `error_message` (TextField, nullable)
   - `created_at`, `updated_at`
2. **`StoreConnection`**:
   - `client_org` (ForeignKey to Client)
   - `platform` (`shopify` | `woocommerce` | `amazon` | `flipkart` | `myntra`)
   - `store_name` (CharField)
   - `encrypted_token` (TextField)
   - `status` (`connected` | `syncing` | `disconnected`)
   - `last_synced_at` (DateTimeField, nullable)
   - `unique_together = ('client_org', 'platform')`

---

## 4. Top 10 Product — 6-Month Performance & 6-Month Future Prediction

The Flutter app already calls this endpoint from `lib/services/product_analytics_service.dart` (`getSixMonthPerformanceAndForecast`) and parses it in `lib/models/product_performance_forecast_model.dart` (`ProductSixMonthReport.fromJson`). **Match these exact keys so zero app-side changes are needed.**

### 4.1 Get Product 6-Month Performance & Forecast
- **Endpoint:** `GET products/<sku_code>/forecast-6m/`
- **Full URL:** `GET https://mirza.zappcode.in/api/products/<sku_code>/forecast-6m/`
- **Headers:**
  - `Authorization: Bearer <access_token>`
  - `Accept: application/json`
- **Request Body:** None (`GET` request)
- **Important:** The Flutter app checks `statusCode == 200` **and** `data["success"] == true`.

#### Full Response (`200 OK`)
```json
{
  "success": true,
  "sku_code": "MK070338_05",
  "sku_name": "Mirza Classic Leather Loafer",
  "brand": "Mirza",
  "colour": "Black",
  "last_6_months": [
    { "label": "Jul 2026", "year": 2026, "month": 7, "units": 105, "revenue": 126000.0, "returns": 5, "return_rate": 4.8 },
    { "label": "Aug 2026", "year": 2026, "month": 8, "units": 112, "revenue": 134400.0, "returns": 5, "return_rate": 4.5 },
    { "label": "Sep 2026", "year": 2026, "month": 9, "units": 118, "revenue": 141600.0, "returns": 6, "return_rate": 5.1 },
    { "label": "Oct 2026", "year": 2026, "month": 10, "units": 125, "revenue": 150000.0, "returns": 5, "return_rate": 4.0 },
    { "label": "Nov 2026", "year": 2026, "month": 11, "units": 130, "revenue": 156000.0, "returns": 6, "return_rate": 4.6 },
    { "label": "Dec 2026", "year": 2026, "month": 12, "units": 136, "revenue": 163200.0, "returns": 6, "return_rate": 4.4 }
  ],
  "next_6_months_prediction": [
    { "label": "Jan 2027", "year": 2027, "month": 1, "predicted_units": 140, "predicted_revenue": 168000.0, "confidence_low": 126, "confidence_high": 154 },
    { "label": "Feb 2027", "year": 2027, "month": 2, "predicted_units": 144, "predicted_revenue": 172800.0, "confidence_low": 130, "confidence_high": 158 },
    { "label": "Mar 2027", "year": 2027, "month": 3, "predicted_units": 148, "predicted_revenue": 177600.0, "confidence_low": 133, "confidence_high": 163 },
    { "label": "Apr 2027", "year": 2027, "month": 4, "predicted_units": 146, "predicted_revenue": 175200.0, "confidence_low": 131, "confidence_high": 161 },
    { "label": "May 2027", "year": 2027, "month": 5, "predicted_units": 152, "predicted_revenue": 182400.0, "confidence_low": 137, "confidence_high": 167 },
    { "label": "Jun 2027", "year": 2027, "month": 6, "predicted_units": 158, "predicted_revenue": 189600.0, "confidence_low": 142, "confidence_high": 174 }
  ],
  "summary": {
    "last_6m_units": 726,
    "last_6m_revenue": 871200.0,
    "next_6m_predicted_units": 888,
    "next_6m_predicted_revenue": 1065600.0,
    "growth_pct": 22.3,
    "current_stock": 420,
    "weeks_of_cover": 6.5,
    "reorder_week": "2027-02-15"
  }
}
```

#### Field Reference
| Key | Type | Notes |
|---|---|---|
| `success` | `bool` | Must be `true` for the app to accept the response |
| `last_6_months[].label` | `string` | Format `"MMM yyyy"` (e.g. `"Jul 2026"`) — app splits on space for chart X-axis |
| `last_6_months[].units` | `int` | Units sold in that month |
| `last_6_months[].revenue` | `float` | Revenue in `₹` for that month |
| `last_6_months[].returns` | `int` | Returned units |
| `last_6_months[].return_rate` | `float` | Return percentage (e.g. `4.8`) |
| `next_6_months_prediction[].label` | `string` | Format `"MMM yyyy"` (e.g. `"Jan 2027"`) |
| `next_6_months_prediction[].predicted_units` | `int` | Forecasted units |
| `next_6_months_prediction[].predicted_revenue` | `float` | Forecasted revenue in `₹` |
| `next_6_months_prediction[].confidence_low` / `confidence_high` | `int \| null` | Optional confidence interval |
| `summary.growth_pct` | `float \| null` | `((next_6m_predicted_units - last_6m_units) / last_6m_units) * 100` |
| `summary.current_stock` | `int` | Current on-hand stock |
| `summary.weeks_of_cover` | `float` | Estimated weeks of stock cover |
| `summary.reorder_week` | `string` | Recommended reorder date (`YYYY-MM-DD`) |
