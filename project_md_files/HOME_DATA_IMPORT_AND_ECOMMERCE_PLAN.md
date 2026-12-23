# Plan: Home Page Data Import Popup & E-Commerce Platform Integration

## 1. Goal & User Flow
**No changes are needed to authentication (`LoginView` / `AuthController`).** The entire check and prompt live on the **Home page (`DashboardView`)**:

1. **Home Page Check (Only When User Has No Data)**:
   - User logs in normally and lands in `MainNavigationShell` → `DashboardView`.
   - On `DashboardView` load, check whether the user has already provided their own data (`has_imported_data == true` or `connected_platforms.isNotEmpty`).
   - **If the user has already provided their data**: **Do not show any popup.**
   - **If the user has NOT provided their own data yet** (and hasn't dismissed it), show a single **"Import Your Data" Popup** on the Home page with a clear notice:
     > *"Importing and processing your data takes approximately 4–5 minutes. Once you upload your file, it is sent to the backend and processed automatically."*
   - Inside the popup, give two options plus **"Skip for now"**:
     - **Path A — Upload Data (CSV / Excel)**: Pick and upload sales/SKU/inventory files directly. Once the upload completes, the file is handed off to the backend.
     - **Path B — Connect E-Commerce Platform (Shopify & Others)**: Connect live stores (Shopify, WooCommerce, Amazon Seller, Flipkart, Myntra, etc.) to automatically sync and track sales data.
2. **4–5 Minute Backend Processing (Non-Blocking)**:
   - Because backend ingestion and initial store sync take ~4–5 minutes, the upload/sync request returns immediately with a `job_id` once the file reaches the backend.
   - The popup closes and the user can keep using `DashboardView` while a **live status banner** (`ImportStatusBanner`) tracks the backend job (`queued` → `processing` → `completed` / `failed`), and automatically refreshes dashboard data once complete.

---

## 2. Current Codebase Touchpoints
- **Home Screen**: [`lib/views/dashboard/dashboard_view.dart`](lib/views/dashboard/dashboard_view.dart) — where the data-presence check and Home popup trigger will live.
- **Navigation Shell & Drawer**: [`lib/views/main_navigation_shell.dart`](lib/views/main_navigation_shell.dart) and [`lib/views/dashboard/widgets/dashboard_drawer.dart`](lib/views/dashboard/widgets/dashboard_drawer.dart).
- **API Endpoints & Client**: [`lib/core/api_endpoints.dart`](lib/core/api_endpoints.dart) and [`lib/core/api_client.dart`](lib/core/api_client.dart).
- **Authentication (Unchanged)**: [`lib/views/auth/login_view.dart`](lib/views/auth/login_view.dart) and [`lib/controllers/auth_controller.dart`](lib/controllers/auth_controller.dart) require **no modifications**.

---

## 3. Backend / API Contract Requirements

### A. Onboarding / Data Source Status
- `GET data-sources/status/`
  - Returns:
    - `has_imported_data` (bool)
    - `connected_platforms` (list of active store connections)
    - `active_job` (optional current running import/sync job)

### B. Asynchronous File Import (CSV / XLSX)
- `POST data-import/upload/` (multipart file upload: `file`, `data_type`: `sales` | `products` | `stock`)
  - Returns `202 Accepted`:
    ```json
    {
      "success": true,
      "job_id": "job_98765",
      "status": "queued",
      "message": "Import started in background"
    }
    ```
- `GET data-import/status/<job_id>/`
  - Returns:
    ```json
    {
      "success": true,
      "job_id": "job_98765",
      "status": "processing",
      "progress_pct": 45,
      "processed_rows": 4500,
      "total_rows": 10000,
      "error_message": null
    }
    ```

### C. E-Commerce Platform Connections (Shopify & Others)
- `GET integrations/platforms/`
  - Returns supported platforms (`shopify`, `woocommerce`, `amazon`, `flipkart`, `myntra`, etc.) and their current connection status (`connected`, `syncing`, `disconnected`, `last_synced_at`, `store_name`).
- `POST integrations/shopify/connect/`
  - Accepts `store_domain` (e.g. `mystore.myshopify.com`) and initiates OAuth flow (`auth_url` returned to open in in-app browser/WebView or external browser with deep-link callback) or API token/app credentials.
- `POST integrations/<platform>/connect/`
  - Generic connector endpoint for other platforms (OAuth URL or API Key/Secret depending on platform).
- `POST integrations/<platform>/sync/`
  - Triggers an asynchronous historical + incremental sales sync and returns a `job_id` tracked via `GET data-import/status/<job_id>/`.
- `DELETE integrations/<platform>/disconnect/`
  - Disconnects a linked store.

---

## 4. Flutter Implementation Plan (File by File)

### Step 1: Endpoints, Models & Services
1. **[`lib/core/api_endpoints.dart`](lib/core/api_endpoints.dart)**
   - Add endpoints for `dataSourceStatus`, `dataImportUpload`, `dataImportJobStatus(jobId)`, `integrationsPlatforms`, `integrationConnect(platform)`, `integrationSync(platform)`, `integrationDisconnect(platform)`.
2. **New Model — `lib/models/data_import_model.dart`**
   - `DataSourceStatusModel`: `hasImportedData`, `connectedPlatforms`, `activeJob`.
   - `ImportJobModel`: `jobId`, `status` (`queued`, `processing`, `completed`, `failed`), `progressPct`, `processedRows`, `totalRows`, `errorMessage`.
   - `EcommercePlatformModel`: `id`, `name`, `logoAsset`, `authType` (`oauth` | `api_key`), `status`, `storeName`, `lastSyncedAt`.
3. **New Service — `lib/services/data_import_service.dart`**
   - `getDataSourceStatus()`
   - `uploadSalesFile(File file, String dataType)` (multipart upload via `ApiClient`)
   - `getJobStatus(String jobId)`
   - `getPlatforms()`
   - `connectPlatform(String platformId, Map<String, dynamic> payload)`
   - `triggerPlatformSync(String platformId)`
   - `disconnectPlatform(String platformId)`

### Step 2: State Management & Background Polling
4. **New Controller — `lib/controllers/data_import_controller.dart`**
   - Manages `DataSourceStatusModel`, `List<EcommercePlatformModel>`, and `ImportJobModel? activeJob`.
   - **Polling / Status Tracker**:
     - When `uploadSalesFile` or `triggerPlatformSync` returns a `jobId`, start a periodic `Timer` (e.g., every 5 seconds) polling `getJobStatus(jobId)`.
     - Stop polling automatically when `status` reaches `completed` or `failed`, or on dispose/logout.
     - On `completed`, trigger `DashboardController.fetchMetrics()` so the Home screen updates with the newly imported/synced sales data.
   - Persist a local `"skip_onboarding"` flag (`SharedPreferences`) if the user taps **"Skip for now"** so they aren't blocked on every login.

### Step 3: Home Page Popup Trigger (No Auth Changes)
5. **[`lib/views/dashboard/dashboard_view.dart`](lib/views/dashboard/dashboard_view.dart)**
   - **No changes to `LoginView` or `AuthController`.**
   - In `DashboardView` (via `initState` / `addPostFrameCallback` once dashboard initializes):
     - Call `dataImportController.checkShouldShowImportPopup()`.
     - **Only** if the user has not provided their own data (`!hasImportedData && connectedPlatforms.isEmpty && !hasSkipped`), show the **Data Import Popup Dialog** (`showDialog` with `DataImportPromptDialog`).
     - If the user already has their own data, skip showing the popup completely.
     - Ensure the popup only triggers once per session (guarded by a `_hasShownImportPopup` flag).

### Step 4: UI Popup, Store Connection & Status Banner
6. **New Popup & Setup Sheet — `lib/views/dashboard/widgets/data_import_prompt_dialog.dart`** (and optional full screen `lib/views/onboarding/data_integrations_view.dart` for Drawer access)
   - **Home Page Popup Dialog (`DataImportPromptDialog`)**:
     - Clear title: `"Import Your Sales Data"` with a highlighted info note: **"Estimated time: 4–5 minutes. Once uploaded, your data is sent to the backend and processed automatically."**
     - **Upload Data Section**:
       - File picker (`file_picker` package) for `.csv` / `.xlsx` + sample template link.
       - Upload button showing file upload progress; once the file is sent to the backend (`202 Accepted` + `job_id`), close the popup and show a confirmation snackbar (`"Data uploaded! Backend processing (~4–5 mins) started."`).
     - **Connect E-Commerce Store Section**:
       - Platform cards/chips for **Shopify** (featured), **WooCommerce**, **Amazon**, **Flipkart**, **Myntra** with connection status badge (`Connected`, `Not Connected`, `Syncing`).
       - Tapping **Connect** opens a platform-specific sheet:
         - **Shopify**: Store URL input (`your-store.myshopify.com`) → OAuth consent flow or Admin API token entry.
         - **Other Platforms**: OAuth redirect or API Key / Seller ID form.
       - Tapping a connected store shows **Last Synced**, **Sync Now**, and **Disconnect**.
     - **Footer Actions**: `"Skip for now"` (sets local skip flag and closes popup).
7. **Background Import Status Banner — `lib/views/dashboard/widgets/import_status_banner.dart`**
   - Embedded at the top of `DashboardView` (`lib/views/dashboard/dashboard_view.dart`) when `activeJob != null`:
     - **Processing**: Progress bar + `"Syncing your sales data (45%)..."`.
     - **Completed**: Green banner + `"Sales data ready! Dashboard updated."` (auto-dismissible).
     - **Failed**: Red banner + error summary + **Retry** button.
8. **Drawer / Settings Entry Point — [`lib/views/dashboard/widgets/dashboard_drawer.dart`](lib/views/dashboard/widgets/dashboard_drawer.dart)**
   - Add a **"Data Import & Stores"** menu item so users can upload new files, connect Shopify/other platforms, or check sync history anytime after skipping onboarding.

---

## 5. Edge Cases & Security Considerations
- **Long-Running Imports**: Never keep an HTTP upload connection open waiting for row processing; backend must process via async worker (e.g., Celery/RQ) and return `job_id` immediately.
- **Large Files**: Enforce client-side file size & extension validation (`.csv`, `.xlsx`) before upload and show upload progress.
- **OAuth Deep-Link / Callback**: For Shopify OAuth, handle app deep-link return (`mirzza://integrations/shopify/callback`) or poll `getPlatforms()` when the user returns to the app.
- **Credentials**: Store only OAuth tokens/API keys on the backend; the Flutter app should never persist raw Shopify/marketplace secrets locally.
- **Multi-Store Support**: Allow connecting multiple platforms simultaneously so `DashboardView` aggregates sales across Shopify + marketplaces.

---

## 6. Verification & Testing Plan
1. **Unit Tests**:
   - `ImportJobModel` and `EcommercePlatformModel` JSON parsing.
   - `DataImportController` polling lifecycle (starts on `queued`/`processing`, stops on `completed`/`failed`, triggers dashboard refresh).
2. **Widget Tests**:
   - Home popup trigger: new user entering `DashboardView` without data sees `DataImportPromptDialog` (with the 4–5 minute notice); user with data or skipped does not see the popup.
   - `ImportStatusBanner` renders `processing`, `completed`, and `failed` states accurately.
   - Shopify connect sheet validates store domain format before submitting.
3. **Manual QA**:
   - Log in as a new user, verify the popup appears on `DashboardView`, upload a sample CSV, verify the popup closes once sent to the backend and `ImportStatusBanner` tracks the ~4–5 minute processing and refreshes the dashboard on completion.
   - Test Shopify & marketplace connection/disconnect flows, skipping the popup, and reopening from the Drawer (`Data Import & Stores`).
