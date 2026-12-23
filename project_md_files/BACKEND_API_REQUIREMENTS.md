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
