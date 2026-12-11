# Demand AI — Project Plan & Timeline (Feature-Wise + Day-Wise)

**Package / App Name:** `demand_ai` (`com.zappkode.demandai`)  
**Platforms:** Android (Google Play Store) & iOS (Apple App Store)  
**Core Product Flow:** After Login, users with imported data see **their own business analytics**; new businessmen / users without data see **2 options on Home: (1) Import Business Data** or **(2) Explore Trending Products**.  
**Total Estimated Duration:** **40 Working Days (~8 Weeks)**

---

## 1. Current Progress (Completed)
- Updated App ID / Bundle ID from `com.zappkode.mirza` → `com.zappkode.demandai` (Android & iOS)
- Updated `AppTheme` (`lib/core/app_theme.dart`) with Demand AI color palette
- Rebuilt **Splash Screen** (`lib/views/splash_view.dart`), **Login Screen** (`lib/views/auth/login_view.dart`), and **5-Tab Navigation Shell** (`lib/views/main_navigation_shell.dart`)
- Restored **Logout** action in Profile (`lib/views/profile/profile_view.dart`)

---

## 2. Feature-Wise Plan & Scope (App + Backend)

| Feature / Module | Flutter App Scope | Backend (`/api/mobile/`) Scope | Est. Days |
|---|---|---|---|
| **Core UI Kit & 5-Tab Shell** | `KpiSummaryCard`, `ChartCardWrapper`, `StatusBadge`, `Empty/Loading/Error` states, 5-tab `NavigationBar` | DRF + JWT auth setup (`SimpleJWT`) | **1 Day** |
| **Onboarding, Auth & Business Setup** | 3-slide Onboarding, Registration, Forgot/Reset Password, Business Setup, Google Sign-In (if approved) | `login/` (with `has_imported_data` flag), `register/`, `auth/google/`, `forgot-password/`, `token/refresh/` | **2 Days** |
| **Dual-Mode Home Dashboard** | 2-Option Welcome Banner (`Import Data` vs. `Explore Trending`), Quick Actions, 2×2 KPI Grid, `fl_chart` Sales Analytics, AI Prediction Card, Product Insights, Stock Alerts | `dashboard/`, `trending-products/`, `trending-products/<id>/` | **4 Days** |
| **Trending Products Explorer & Data Import** | Industry/category trending browser for new businessmen + CSV/Excel Import (`file_picker`, sample CSV, column mapping, switches Home to Business Data mode) | `trending-products/` filters, `import/template/`, `import/upload/` | **3 Days** |
| **Products Management (CRUD)** | `Products` list (`All`, `High Demand`, `Low Demand`), `ProductDetails` (sparkline), `Add/Edit Product` | `products/` (`GET`, `POST`, `PUT`) | **3 Days** |
| **Sales Management** | `SalesManagement` list, `SalesDetails` (receipt share/delete), `AddNewSale` (stepper + stock deduction) | `sales/` (`GET`, `POST`, `DELETE`) | **2 Days** |
| **AI Predictions & Recommendations** | `AiDemandPrediction` (`7D/30D/90D` chart), `ProductDemandAnalysis`, `SeasonalAnalysis`, `AiRecommendations` (`Apply`/`Dismiss`) | `predictions/`, `predictions/run/`, `products/<sku>/analytics/`, `seasonal-analysis/`, `recommendations/` | **4 Days** |
| **Inventory & Stock Management** | `InventoryManagement` (`In Stock`, `Low Stock`, `Out of Stock`), `StockDetails` (`+`/`-` adjust, AI reorder qty) | `inventory/`, `inventory/<id>/adjust/` | **2 Days** |
| **Reports, Notifications, Profile & Settings** | `Reports` (PDF/CSV export), `Notifications`, `UserProfile`, `BusinessProfile`, `Settings`, `Subscription`, `Ask DemandAI` | `reports/`, `notifications/`, `profile/`, `business-profile/`, `settings/`, `subscription/`, `ask-demandai/` | **5 Days** |
| **API Cleanup & End-to-End Integration** | Finalize `api_endpoints.dart`, remove unused Mirza views (`PunchOrder`, `NewLaunch`, `Competitors`), connect all flows | CORS/HTTPS verification, query optimization | **2 Days** |
| **QA Testing & Bug Fixes** | Responsive phone/tablet testing, UI/chart overflow fixes, API edge-case & regression fixes | Fix 400/500 edge cases | **4 Days** |
| **Play Store & App Store Go-Live** | `upload-key.jks`, release signing, icons/splash, `.aab` & `.ipa` builds, store listings, review submission | Production SSL/HTTPS check | **8 Days** |

---

## 3. Day-Wise Development, API & Go-Live Timeline (Days 1–40)

| Day | Flutter App Tasks | Backend (`D:\backend_nodejs\DemandAi`) Tasks |
|---|---|---|
| **Day 1** | Build reusable UI widgets (`KpiSummaryCard`, `ChartCardWrapper`, `StatusBadge`, `Empty/Loading/Error` states) | Set up `/api/mobile/` base router + JWT auth middleware (DRF + SimpleJWT) |
| **Day 2** | Build 3-slide **Onboarding** & **Business Setup** screen (Business Name, Industry, Currency) | Build `POST /api/mobile/login/` (returns JWT + `has_imported_data` + `industry`) & `POST /api/mobile/register/` |
| **Day 3** | Polish **Registration**, **Forgot/Reset Password**, & **Google Sign-In** (if approved) | Build `POST /api/mobile/auth/google/`, `forgot-password/`, & `token/refresh/` |
| **Day 4** | Redesign **Home Dashboard** header (Greeting, Business Name, Date Range pill, Bell, Avatar) + Dual-Mode switch (`My Data` vs `Explore Trending`) | Build `GET /api/mobile/dashboard/` (KPIs, sales summary, AI forecast overview, stock alerts) |
| **Day 5** | Build Home **2-Option Welcome Banner** (`Import Data` + `Explore Trending`) & **Quick Actions Strip** | Build `GET /api/mobile/trending-products/` (curated/AI-ranked trending items by industry & region) |
| **Day 6** | Build Home **2×2 KPI Grid** & **Sales Analytics Card** (`fl_chart`) | Build `GET /api/mobile/trending-products/<id>/` (demand trend & forecast for new businessmen) |
| **Day 7** | Build Home **AI Prediction Overview Card**, **Product Insights**, & **Stock Alerts Card** | Test & finalize Dashboard + Trending Products JSON responses |
| **Day 8** | Build **Trending Products Explorer** screen (industry/category chips, demand growth badges, search) | Add category/region/season filters to `trending-products/` |
| **Day 9** | Build **Import Business Data** screen (Sample CSV download, Excel/CSV picker, column mapping preview) | Build `GET /api/mobile/import/template/` & `POST /api/mobile/import/upload/` (sets `has_imported_data = true`) |
| **Day 10** | Connect Import flow to refresh Dashboard automatically from Trending Mode → Business Data Mode | Validate CSV/Excel row parsing & error reporting in `import/upload/` |
| **Day 11** | Refactor **Products Screen** (`All`, `High Demand`, `Low Demand` chips, search, product cards) | Build `GET /api/mobile/products/` & `GET /api/mobile/products/<sku>/` |
| **Day 12** | Refactor **Product Details** (mini `fl_chart` sparkline, Edit, Analyze Demand, Manage Stock) | Build `POST /api/mobile/products/` & `PUT /api/mobile/products/<sku>/` |
| **Day 13** | Build **Add / Edit Product** screen (image picker, SKU, cost/selling price, stock, threshold) | Finalize Product CRUD validation & image upload support |
| **Day 14** | Refactor **Sales Management** screen (date filter, summary strip, sales list, FAB `+ Add Sale`) | Build `GET /api/mobile/sales/` & `GET /api/mobile/sales/<id>/` |
| **Day 15** | Build **Sales Details** (invoice view, Share Receipt, Delete) & **Add New Sale** (quantity stepper, stock deduction) | Build `POST /api/mobile/sales/` & `DELETE /api/mobile/sales/<id>/` |
| **Day 16** | Refactor **AI Demand Prediction** screen (`7D`, `30D`, `90D` chips, actual vs. predicted `fl_chart`) | Build `GET /api/mobile/predictions/` & `POST /api/mobile/predictions/run/` |
| **Day 17** | Refactor **Product Demand Analysis** screen (demand score gauge, growth/decline drivers) | Build `GET /api/mobile/products/<sku>/analytics/` |
| **Day 18** | Build **Seasonal Analysis** screen (quarter/year selector, multi-season `fl_chart`, peak/off-season) | Build `GET /api/mobile/seasonal-analysis/` |
| **Day 19** | Build **AI Recommendations** screen (`All`, `Restock`, `Pricing`, `Clearance` tabs, Apply/Dismiss) | Build `GET /api/mobile/recommendations/` & `POST /api/mobile/recommendations/<id>/action/` |
| **Day 20** | Refactor **Inventory Management** (`All`, `In Stock`, `Low Stock`, `Out of Stock` chips, stock bars) | Build `GET /api/mobile/inventory/` |
| **Day 21** | Build **Stock Details** screen (reorder point, AI reorder qty badge, `+`/`-` stepper, adjustment history) | Build `PATCH /api/mobile/inventory/<id>/adjust/` |
| **Day 22** | Refactor **Reports & Analytics** (`Sales`, `Inventory`, `AI Accuracy` tabs, `fl_chart`, PDF/CSV export) | Build `GET /api/mobile/reports/` & export endpoints |
| **Day 23** | Build **Notifications** screen (`All`, `Stock Alerts`, `AI Insights`, mark all read, deep links) | Build `GET /api/mobile/notifications/` & `POST /api/mobile/notifications/read/` |
| **Day 24** | Redesign **User Profile** & **Business Profile** screens (edit modals, logo/category/GST) | Build `GET/PUT /api/mobile/profile/` & `GET/PUT /api/mobile/business-profile/` |
| **Day 25** | Build **Settings** (notification toggles, language, currency, clear cache) & **Subscription** screen | Build `GET/PUT /api/mobile/settings/` & `GET/PUT /api/mobile/subscription/` |
| **Day 26** | Update `api_endpoints.dart` for all final Demand AI endpoints; remove unused Mirza views (`PunchOrder`, `NewLaunch`, `Competitors`) | End-to-end API contract check & CORS/HTTPS verification |
| **Day 27** | Wire `Ask DemandAI` chat UI to existing `client-portal/ask-demandai/` (or mobile chat endpoint) | Expose JWT-compatible `/api/mobile/ask-demandai/` |
| **Day 28** | End-to-end integration pass: Login → Onboarding → Trending Mode → CSV Import → Business Mode | Monitor server logs, fix slow queries & payload mismatches |
| **Day 29** | Responsive UI testing on small phones, large phones, and tablets (fix chart/text overflows) | Fix any edge-case 500/400 API responses |
| **Day 30** | Full QA Pass 1: Auth, Dashboard, Products, Sales, CSV Import + bug fixes | — |
| **Day 31** | Full QA Pass 2: AI Predictions, Recommendations, Inventory, Reports, Notifications + bug fixes | — |
| **Day 32** | Performance optimization, offline/error state polish, and regression testing | — |
| **Day 33** | Update `AndroidManifest.xml` & `Info.plist` display name (`Demand AI`), generate app icons & native splash | Production server SSL/HTTPS check (`https://...`) |
| **Day 34** | Generate `upload-key.jks`, configure Android release signing, build `flutter build appbundle --release` | — |
| **Day 35** | Configure iOS Distribution Certificate & Provisioning Profile, build `flutter build ipa --release` | — |
| **Day 36** | Prepare Play Console & App Store Connect listings (screenshots, Privacy Policy, Data Safety, demo account) | — |
| **Day 37** | Submit Android `.aab` to Google Play Internal/Production & iOS `.ipa` to TestFlight / App Store Review | — |
| **Day 38–40** | Store review monitoring (Google Play: ~2–3 days, Apple App Store: ~2–4 days) + fix any reviewer feedback → **Go Live** | — |

---

## 4. Go-Live Checklist (Final Step Only)

1. **Android (Google Play Store)**
   - Generate `upload-key.jks` and configure `android/key.properties` + release `signingConfig`
   - Update `AndroidManifest.xml` app label to `Demand AI` and generate adaptive launcher icons
   - Build signed App Bundle: `flutter build appbundle --release`
   - Complete Play Console listing (screenshots, feature graphic, Privacy Policy, Data Safety)
2. **iOS (Apple App Store)**
   - Update `Info.plist` display name to `Demand AI` and configure `Assets.xcassets` icons + `LaunchScreen`
   - Configure Distribution Certificate & Provisioning Profile in Xcode
   - Build & upload IPA: `flutter build ipa --release`
   - Submit via TestFlight → App Store Review (include demo login credentials in App Review Notes)
