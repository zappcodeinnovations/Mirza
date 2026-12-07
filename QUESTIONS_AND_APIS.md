# Questions for Manager — Demand AI App Conversion

---

## Q1. Authentication Flow (Login, Register & Google Sign-In)
On the **Demand AI** Login screen, we currently have **Email/Username + Password Login**, **Register Business**, and a **Continue with Google** UI button.

- Should we keep **both** **Continue with Google** and **Register Business + Email/Password Login**?
- Or should we only use **Email/Password Login + Register** (or **Google Sign-In only**)?
- Please confirm which option is best for our users and whether backend support for **Google OAuth** will be provided.

---

## Q2. API Endpoints & Response Data
If a user logs into **Demand AI**, will the **API base URL, endpoints, and response data structure** remain the **same** as the current app, or will there be **new/updated Demand AI endpoints**?

Below is the complete list of all current API endpoints in the app (`lib/core/api_endpoints.dart`) and their uses for your review:

**Current Base URL:** `https://mirza.zappcode.in/api/mobile/`

### 1. Authentication & Account Status
| Endpoint | Purpose / Use |
|---|---|
| `registration-status/` | Checks if user registration is enabled on the server |
| `is-enabled/` | Checks if account/feature access is enabled |
| `register/` | Registers a new standard user account |
| `register-admin/` | Registers a new admin user account |
| `login/` | Authenticates user and returns access/refresh tokens |
| `logout/` | Logs out the current user session |
| `token/refresh/` | Refreshes expired JWT/access token |
| `admin/delete-account/` | Deletes the admin/user account |

### 2. Profile & Password Management
| Endpoint | Purpose / Use |
|---|---|
| `profile/` | Fetches logged-in user's profile details |
| `profile/update/` | Updates user profile information |
| `profile/forgot-password/` | Sends OTP / reset request for forgotten password |
| `profile/verify-otp/` | Verifies the password reset OTP |
| `profile/reset-password/` | Sets a new password after OTP verification |
| `profile/change-password/` | Changes password for a logged-in user |

### 3. Dashboard
| Endpoint | Purpose / Use |
|---|---|
| `dashboard/filters/` | Fetches available filter options for the dashboard |
| `dashboard/data/` | Fetches dashboard KPIs, summaries, and chart data |

### 4. Products & Analytics
| Endpoint | Purpose / Use |
|---|---|
| `products/` | Lists and searches products |
| `products/<skuCode>/` | Fetches detailed info for a specific product by SKU |
| `products/<sku>/analytics/` | Fetches product-level demand & performance analytics |
| `missing-products/` | Lists missing / out-of-stock products |
| `missing-products/download/` | Exports missing products report |

### 5. AI Forecasting & Chatbot
| Endpoint | Purpose / Use |
|---|---|
| `forecasting/` | Fetches AI demand forecasting data |
| `chat/` | Sends/receives messages with the AI Chatbot assistant |

### 6. Sales & Weekly Sales
| Endpoint | Purpose / Use |
|---|---|
| `sales/` | Fetches sales records and metrics |
| `sales/filters/` | Fetches filter options for sales |
| `weekly-sales/` | Fetches weekly sales breakdown |
| `weekly-sales/filters/` | Fetches filter options for weekly sales |
| `returns/` | Fetches product returns data |

### 7. Inventory & Stock
| Endpoint | Purpose / Use |
|---|---|
| `stock/` | Fetches inventory and stock status levels |
| `stock/filters/` | Fetches filter options for stock/inventory |
| `stock/download/` | Exports stock/inventory report |

### 8. Reports
| Endpoint | Purpose / Use |
|---|---|
| `reports/overall/` | Fetches overall business report data |
| `reports/overall/download/` | Downloads overall report |
| `reports/forecast/` | Fetches forecast report data |
| `reports/forecast/download/` | Downloads forecast report |
| `reports/overstock/` | Fetches overstock report data |
| `reports/overstock/download/` | Downloads overstock report |
| `weekly-report/` | Fetches weekly summary report |
| `weekly-report/download/` | Downloads weekly summary report |

### 9. Trends, New Launches, Competitors & Punch Order
| Endpoint | Purpose / Use |
|---|---|
| `trend/search/` | Searches regional/market keyword trends |
| `trend/popular/` | Fetches popular market trends |
| `trend/suggest/` | Fetches suggested trend keywords |
| `new-launch/` | Lists new product launches |
| `new-launch/<skuCode>/` | Fetches details of a specific new launch |
| `competitors/` | Fetches competitor tracking data |
| `competitors/upload/` | Uploads competitor data |
| `punch-order/create/` | Creates a new punch order |
| `punch-order/history/` | Fetches punch order history |
| `punch-order/export/` | Exports punch orders |
| `punch-order/delete/` | Deletes a punch order |
| `punch-order/options/` | Fetches dropdown/form options for punch orders |
| `punch-order/search/` | Searches punch orders |
