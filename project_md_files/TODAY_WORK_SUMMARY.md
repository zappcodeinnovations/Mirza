# Demand AI — Mobile App & Backend Development Roadmap & Work Summary

**Project:** Demand AI (Flutter App & Django Mobile REST API)  
**App Package Name:** `com.zappkode.demandai`

---

## 📅 DECEMBER 23, 2026 — COMPLETED WORK LOG

### 📱 1. Home Page Data Import & E-Commerce Integrations (Flutter)
- **Models & Service:** Created `lib/models/data_import_model.dart` (`DataSourceStatusModel`, `ImportJobModel`, `EcommercePlatformModel`) and `lib/services/data_import_service.dart`.
- **API Endpoints & Multipart Support:** Added `data-sources/status/`, `data-import/upload/`, `data-import/status/<job_id>/`, `integrations/platforms/`, and `integrations/<platform>/(connect|sync|disconnect)/` to `lib/core/api_endpoints.dart`, plus optional form `fields` in `ApiClient.postMultipart`.
- **Controller & Polling:** Created `lib/controllers/data_import_controller.dart` (registered in `lib/main.dart`) with 5-second background job polling (`queued` → `processing` → `completed`/`failed`) and automatic `DashboardController.fetchMetrics()` refresh on completion.
- **UI & Home Popup:**
  - Built `DataImportPromptDialog` (`lib/views/dashboard/widgets/data_import_prompt_dialog.dart`) with **Upload File** (`.csv`/`.xlsx`/`.xls` via `file_picker` v11) and **Connect Store** (Shopify, WooCommerce, Amazon Seller, Flipkart, Myntra) + 4–5 minute backend processing notice + **"Skip for now"**.
  - Built `ImportStatusBanner` (`lib/views/dashboard/widgets/import_status_banner.dart`) on `DashboardView`.
  - Wired conditional popup trigger in `lib/views/dashboard/dashboard_view.dart` (only shown if user has not provided their own data yet; no auth changes) and added **Data Import & Stores** in `DashboardDrawer`.
- **Tests:** Added unit & widget tests in `test/unit/data_import_test.dart` and `test/widget/data_import_popup_test.dart`.

### 🎨 2. App Branding & Launcher Icon
- Saved full brand logo to `assets/logo/zappcode_ai_logo.png`.
- Generated a sharp, opaque `1024x1024` RGB PNG icon (`assets/logo/zappcode_app_icon.png`, no transparency), updated `pubspec.yaml` `flutter_launcher_icons` config (`adaptive_icon_background: "#FFFFFF"`), and regenerated Android/iOS launcher icons.

### 📄 3. API Base URL & Planning Documentation (`project_md_files/`)
- Updated `ApiEndpoints.baseUrl` in `lib/core/api_endpoints.dart` to `https://mirza.zappcode.in/api/` (removed `/mobile/`).
- Organized all project `.md` files into `project_md_files/`.
- Created `HOME_DATA_IMPORT_AND_ECOMMERCE_PLAN.md`, `TOP_10_PRODUCT_6M_PERFORMANCE_FORECAST_PLAN.md`, `BACKEND_API_REQUIREMENTS.md`, and `AI_CHATBOT_API_AND_APP_PLAN.md`.

### 📌 4. Next / Pending Tasks
- [x] **AI Chatbot UI Upgrade:** Updated `ChatModel`, `ChatService`, `ChatController`, `ChatView`, `FloatingChatBot`, and added `ChatMessageBubble` to render structured KPIs, stock cards, mini `fl_chart` graphs, tables, retry button, and follow-up suggestion chips (`AI_CHATBOT_API_AND_APP_PLAN.md`).
- [x] **Top 10 Products (6M Performance & Forecast):** Created `ProductSixMonthReport` (with API + fallback dummy data), `ProductAnalyticsService.getSixMonthPerformanceAndForecast`, `DashboardController.getProductSixMonthReport` cache, `TopProductPerformanceView` full screen, and wired tap navigation in `DashboardTopProductsSection` (`TOP_10_PRODUCT_6M_PERFORMANCE_FORECAST_PLAN.md`).
- [ ] **Backend API Implementation:** Implement data import, Shopify/marketplace integrations, and `/api/chat/` in `D:\backend_nodejs\DemandAi\FlutterAppApi` (`BACKEND_API_REQUIREMENTS.md`).

---

## 📅 DECEMBER 11, 2026 — COMPLETED WORK LOG

### 📱 1. Flutter Mobile App (`Mirza`)

#### A. Android Release Keystore & Firebase SHA Config
- **Keystore Created:** `android/app/upload-keystore.jks` (`upload` alias).
- **Gradle Config:** Updated `android/app/build.gradle.kts` to load `key.properties` relative to `rootProject` (`storeFile = rootProject.file(...)`).
- **Package Path Fix:** Refactored `MainActivity.kt` folder path to `com/zappkode/demandai/MainActivity.kt`.
- **Firebase Fingerprints Extracted:**
  - **Debug SHA-1:** `E4:89:49:8E:01:08:A5:51:C2:6D:8A:82:0F:76:25:9A:D0:AD:35:62`
  - **Release SHA-1:** `B5:BC:AD:DC:1B:6B:F0:42:FE:62:8A:92:A3:FA:F8:CC:94:28:22:3A`

#### B. Google Sign-In & Authentication
- **Package:** Integrated `google_sign_in: ^6.2.2`.
- **Force Account Selector:** Added `_googleSignIn.signOut()` prior to `signIn()` so the email picker opens every time.
- **Independent Loading Indicator:** Created a separate `_isGoogleLoading` state for the Google button so the main Login button spinner is unaffected.
- **Payload:** Configured Google Sign-In to send `email`, `fcm_token`, and `device_id` to `/api/auth/google/`.
- **Debug Logs:** Added `debugPrint` for API request body and response.

#### C. Simplified Registration & Login
- **3-Field Signup:** Updated `RegisterView` and `AuthService` to accept **Email Address**, **Password**, and **Confirm Password**.
- **UI Fixes:**
  - Changed registration first field label from "Username" to **Email Address** with validation.
  - Fixed invisible back button in `RegisterView` and `ForgotPasswordView` (changed icon color to deep navy).
- **Login Payload:** Updated `login` to pass `username`, `password`, `fcm_token`, and `device_id`.

#### D. Splash Screen & Session Persistence
- **Splash Timeout Fix:** Removed hardcoded 2s timeout causing accidental logouts. Added 4s max safety fallback.
- **Persistent Login:** Optimized `checkAuthStatus()` to check saved local JWT tokens first so app restarts keep the user logged in.

#### E. Dashboard & Global Currency Standard
- **Currency Standard:** Replaced all Euro (`€`) and Pound (`£`) symbols across all views (`Dashboard`, `Sales`, `Weekly Sales`, `Products`, `New Launch`, `Trends`, `Reports`) with **`₹` (Rupee)**.
- **Branding Header:** Updated Dashboard AppBar title to **Demand AI**.
- **Dashboard API Connection:** Connected `GET /api/dashboard/filters/` and `GET /api/dashboard/data/`.

#### F. Profile Module Enhancements
- **Clean Default UI:** Removed fake hardcoded data (`operator@mirza.com`, `+91 76660 48941`). Shows Email Address / User ID by default.
- **Company Name Field:** Added `companyName` to `UserModel`, profile views, and profile update payload.
- **Action Button:** Added "Fill Profile Details" / "Edit Profile Details" button.
- **Form Structure:**
  1. First Name
  2. Last Name
  3. Company Name
  4. Mobile Number
  5. **Gender Dropdown** (`['Male', 'Female', 'Other']`) at the bottom.

---

### ⚙️ 2. Django Backend API (`DemandAi`)

#### A. Authentication APIs (`FlutterAppApi/views/auth.py` & `serializers/auth.py`)
- **`POST /api/auth/google/`**:
  - Accepts `email`, `fcm_token`, `device_id`.
  - Auto-provisions user/workspace if first-time login.
  - Returns JWT `tokens`, `user` object, and `has_imported_data`.
- **`POST /api/register/`**:
  - Simplified `MobileRegisterSerializer` for 3 fields (`email`, `password`, `confirm_password`).
  - Auto-generates user display name from email prefix to prevent `KeyError`.
- **`POST /api/login/`**:
  - Accepts `username`/`email`, `password`, `device_id`, `fcm_token`.
  - Records user session and audit logs.

#### B. Dashboard APIs (`FlutterAppApi/views/dashboard.py` & `urls.py`)
- **`GET /api/dashboard/filters/`**:
  - Returns dropdown data for `brands`, `genders`, `platforms`, `footwear_types`, `product_types`, `materials`, `cities`, `seasons`, `date_ranges`.
- **`GET /api/dashboard/data/`**:
  - Accepts query filters (`?brand=`, `?city=`, `?date_range=`, etc.).
  - Returns 12 KPIs, AI Auto-Insights list, Top Selling Products, and 6 Chart breakdowns.

---

## 📅 DECEMBER 12, 2026 — TASKS & ROADMAP

### 📱 1. Flutter Mobile App & Backend Tasks Planned

- [ ] **Products Management API Integration:**
  - Connect `GET /api/products/` with pagination and search.
  - Connect `GET /api/products/<sku>/analytics/` for SKU demand sparklines.
- [ ] **Sales & Orders Module API Integration:**
  - Connect `GET /api/sales/` and `POST /api/sales/` for recording sales.
- [ ] **Inventory & Stock Management API Integration:**
  - Connect `GET /api/stock/` and `GET /api/stock/filters/`.
- [ ] **CSV / Excel Data Upload Integration:**
  - Connect `POST /api/import/upload/` for importing business data files.
- [ ] **Firebase Cloud Messaging (FCM) Live Push Notifications:**
  - Replace placeholder FCM tokens with live device FCM tokens.
- [ ] **AI Forecasting & Recommendations API Integration:**
  - Connect `GET /api/forecasting/` and `POST /api/ask-demandai/` AI chat endpoint.
