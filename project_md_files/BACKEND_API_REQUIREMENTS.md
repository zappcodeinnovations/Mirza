# Demand AI — Mobile Backend API Requirement Document

**Target Backend:** `D:\backend_nodejs\DemandAi` (Django)  
**Mobile Client:** Demand AI Flutter App (`com.zappkode.demandai`)  
**Base Prefix:** `/api/`  
**Purpose:** Expose JSON REST APIs with JWT authentication so the Demand AI Flutter mobile app (Android & iOS) can connect to the existing DemandAI platform.

---

## 1. Current Gap Summary
- Currently, `D:\backend_nodejs\DemandAi` serves **HTML template views** using browser session cookies and CSRF tokens (`login/`, `client-portal/`, etc.).
- Only 3 AJAX `JsonResponse` endpoints exist (`client-portal/ask-demandai/`, `client-portal/profile/complete-setup/`, `admin-panel/ask-demandai/`).
- **Requirement:** Add a **`/api/`** REST API layer using **Django REST Framework (DRF)** + **JWT (`SimpleJWT`)** that returns pure JSON without CSRF cookie requirements.

---

## 2. Authentication & Global Standards
- **Auth Method:** Bearer JWT (`Authorization: Bearer <access_token>`)
- **Token Lifecycle:** `POST /api/token/refresh/` to refresh expired access tokens
- **Standard Error Format:**
  ```json
  {
    "success": false,
    "message": "Human-readable error message",
    "errors": {}
  }
  ```
- **HTTPS:** Production server must support `https://` for Android/iOS store compliance.

---

## 3. Required Backend Endpoints

### A. Authentication & Account
| Method | Endpoint | Purpose & Key Payload / Response |
|---|---|---|
| `POST` | `/api/login/` | Accepts `username`/`email` & `password`. Returns `tokens` (`access`, `refresh`), `user`, **`has_imported_data` (bool)**, and `industry`. |
| `POST` | `/api/register/` | Registers a new user / business account and returns JWT tokens or verification status. |
| `POST` | `/api/auth/google/` | *(If Google SSO is enabled)* Accepts Google `id_token`, verifies with Google, returns JWT tokens + `has_imported_data`. |
| `POST` | `/api/token/refresh/` | Accepts `refresh` token, returns new `access` token. |
| `POST` | `/api/logout/` | Blacklists refresh token / ends mobile session. |
| `POST` | `/api/forgot-password/` | Sends password reset OTP/link to email. |
| `POST` | `/api/verify-otp/` | Verifies OTP and returns temporary reset token. |
| `POST` | `/api/reset-password/` | Resets password using verified token. |
| `DELETE` | `/api/delete-account/` | Deletes/deactivates user account (App Store & Play Store requirement). |

---

### B. Dual-Mode Home (Business Data vs. Trending Products)
After login, the app operates in two modes based on `has_imported_data`:

1. **If `has_imported_data == false` (New Businessman / No Data Yet):**
   - User sees **Import Business Data** and **Explore Trending Products** on Home.
2. **If `has_imported_data == true` (Existing Business):**
   - User sees **their own imported business analytics** across the app.

| Method | Endpoint | Purpose & Key Payload / Response |
|---|---|---|
| `GET` | `/api/dashboard/?range=30d` | Returns 2×2 KPIs (`total_revenue`, `total_sales`, `total_products`, `inventory_value` + growth %), `sales_chart` (`daily`/`weekly`/`monthly`), `ai_prediction_overview`, `product_insights` (`top_selling`, `high_demand`, `low_demand`), and `stock_alerts` (`low_stock_count`, `out_of_stock_count`, `items`). |
| `GET` | `/api/trending-products/` | For new businessmen. Supports `?industry=&category=&region=&search=`. Returns trending products with `name`, `category`, `avg_price`, `demand_growth_pct`, `demand_score`, and `image_url`. |
| `GET` | `/api/trending-products/<id>/` | Returns detailed demand trend chart data and AI market insight for a trending product. |

---

### C. Business Data Import (CSV / Excel)
| Method | Endpoint | Purpose & Key Payload / Response |
|---|---|---|
| `GET` | `/api/import/template/` | Downloads sample CSV/Excel template matching required columns. |
| `POST` | `/api/import/upload/` | Accepts multipart `file` (`.csv` / `.xlsx`). Validates & imports products/sales/stock for the user, flips **`has_imported_data = true`**, and returns `{ imported_rows, failed_rows, errors }`. |

---

### D. Products Management
| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/products/` | List/search products with filter `?demand=all\|high\|low&category=`. |
| `POST` | `/api/products/` | Create a new product (name, SKU, category, cost price, selling price, initial stock, low-stock threshold, optional image). |
| `GET` | `/api/products/<sku>/` | Product details + mini demand sparkline series. |
| `PUT` | `/api/products/<sku>/` | Update product details. |
| `DELETE` | `/api/products/<sku>/` | Delete/archive a product. |
| `GET` | `/api/products/<sku>/analytics/` | Product-level historical vs. predicted demand, demand score, and growth/decline drivers. |

---

### E. Sales Management
| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/sales/` | List sales transactions with date range & search filters + summary totals. |
| `POST` | `/api/sales/` | Record a new sale (product, qty, unit price, date, channel) and auto-deduct stock. |
| `GET` | `/api/sales/<id>/` | Sale/invoice details with itemized lines. |
| `DELETE` | `/api/sales/<id>/` | Delete/void a sale record. |

---

### F. AI Demand Predictions, Seasonal Analysis & Recommendations
| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/predictions/?horizon=30d&category=` | Returns actual vs. predicted chart series (`7d`, `30d`, `90d`), predicted revenue, confidence %, and product-level forecast list. |
| `POST` | `/api/predictions/run/` | Triggers a fresh forecast run for the user's latest data. |
| `GET` | `/api/seasonal-analysis/?year=&quarter=` | Multi-season comparison chart, peak/off-season products, and festival/holiday spikes. |
| `GET` | `/api/recommendations/?priority=all\|restock\|pricing\|clearance` | Actionable AI recommendations list with expected impact. |
| `POST` | `/api/recommendations/<id>/action/` | Body `{ "action": "apply" \| "dismiss" }` to mark recommendation handled. |
| `POST` | `/api/ask-demandai/` | JWT-authenticated mobile version of existing `client-portal/ask-demandai/` chat endpoint. |

---

### G. Inventory & Stock Management
| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/inventory/?status=all\|in_stock\|low_stock\|out_of_stock&search=` | Inventory list with current stock, reorder point, stock %, and status. |
| `GET` | `/api/inventory/<id>/` | Stock details, AI-suggested reorder quantity, and adjustment history. |
| `PATCH` | `/api/inventory/<id>/adjust/` | Add/reduce stock (`delta`, `reason`) and log history. |

---

### H. Reports, Notifications, Profile, Settings & Subscription
| Method | Endpoint | Purpose |
|---|---|---|
| `GET` | `/api/reports/?type=sales\|inventory\|ai_accuracy&range=` | Report KPIs, chart data, and table rows. |
| `GET` | `/api/reports/export/?format=pdf\|csv` | Returns downloadable PDF/CSV report. |
| `GET` | `/api/notifications/?type=all\|stock\|ai` | Grouped notifications with `is_read` and deep-link target (`screen`, `entity_id`). |
| `POST` | `/api/notifications/read/` | Marks one or all notifications as read. |
| `GET/PUT` | `/api/profile/` | Fetch / update user profile (`name`, `email`, `phone`, `avatar`). |
| `GET/PUT` | `/api/business-profile/` | Fetch / update business profile (`business_name`, `industry`, `address`, `gst`, `currency`, `logo`). |
| `POST` | `/api/change-password/` | Change password for authenticated user. |
| `GET/PUT` | `/api/settings/` | Notification toggles, language, and currency preferences. |
| `GET` | `/api/subscription/` | Current plan (`Free` / `Pro AI`), limits, and available plans. |
