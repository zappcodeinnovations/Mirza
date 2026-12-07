# Demand AI — Mirza to Demand AI Conversion Guide

This document outlines all changes required to convert the existing **Mirza** Flutter project (`mirzza`) into **Demand AI** (`demand_ai`) based on the 25-screen Demand AI UI/UX & Development Blueprint.

---

## 1. App Identity, Branding & Config

- **`pubspec.yaml`**
  - Update `name: mirzza` → `demand_ai`.
  - Update `description` and `assets/` (replace `assets/logo/mirza_logo.png` and `assets/video/mirzaa_video.mp4` with Demand AI logo and splash assets).
  - Update `flutter_launcher_icons.image_path` to the new Demand AI icon.
- **`lib/main.dart`**
  - Change `MaterialApp.title` from `'Mirza Internationals BI & Inventory'` to `'Demand AI'`.
  - Switch `theme: AppTheme.darkTheme` to the new Material 3 light theme (`AppTheme.lightTheme`).
- **Native Config (Android & iOS) — App ID Updated**
  - Updated App ID / Bundle Identifier from `com.zappkode.mirza` → `com.zappkode.demandai` in `android/app/build.gradle.kts` (`namespace` & `applicationId`), `MainActivity.kt`, and `ios/Runner.xcodeproj/project.pbxproj` (`PRODUCT_BUNDLE_IDENTIFIER`).
  - `android/app/src/main/AndroidManifest.xml`: Update `android:label` to `Demand AI`.
  - `ios/Runner/Info.plist`: Update `CFBundleDisplayName` / `CFBundleName` to `Demand AI`.
  - Note: Do **not** create `upload-key.jks` or release signing configs yet — store signing and go-live setup are deferred to the **Final Step (Section 6)**.

---

## 2. Theme & Design System (`lib/core/app_theme.dart`)

- **Replace Mirza's Olive/Sage Palette** (`#F1F4EF`, `#5F7D4D`, `#6C8756`, `#8EA27B`) with the **Demand AI SaaS Light Palette**:
  - **Primary:** Blue (`#2563EB` / Dark `#1D4ED8`)
  - **Background / Surface:** Soft Slate (`#F8FAFC`) & Pure White (`#FFFFFF`)
  - **Accent (AI):** Purple (`#7C3AED`)
  - **Success:** Green (`#16A34A`)
  - **Warning:** Orange (`#F59E0B`)
  - **Error:** Red (`#DC2626`)
- **Material 3 & Layout Standards:**
  - Enable `useMaterial3: true`, `16px–20px` rounded cards, subtle borders/elevation, and responsive breakpoints (`MediaQuery` / `LayoutBuilder`) for phones and tablets.
- **Reusable Core Widgets (`lib/widgets/`)**:
  - `AppButton` (Primary Blue, Accent Purple, Outlined, Danger + loading state)
  - `AppTextField` (rounded input with prefix/suffix icons & validation)
  - `KpiSummaryCard` (title, value, trend % pill, icon badge)
  - `ChartCardWrapper` (header, timeframe selector, `fl_chart` slot, footer action)
  - `StatusBadge` (`In Stock`, `High Demand`, `Low Stock`, `Out of Stock`)
  - `EmptyStateView`, `LoadingShimmer`, `ErrorStateView` (shared across all 25 screens)

---

## 3. Navigation Shell (`lib/views/main_navigation_shell.dart`)

- **Upgrade 4-Tab `BottomNavigationBar` → 5-Tab Material 3 `NavigationBar`**:
  - **Current (Mirza):** `Dashboard`, `Products`, `Reports`, `Profile`
  - **Target (Demand AI):**
    1. `Home` (`HomeDashboardScreen`)
    2. `Products` (`ProductsScreen`)
    3. `Predictions` (`AiDemandPredictionScreen`)
    4. `Inventory` (`InventoryManagementScreen`)
    5. `Profile` (`UserProfileScreen`)
- Remove or retire `DashboardDrawer` (`lib/views/dashboard/widgets/dashboard_drawer.dart`) since navigation moves into the 5-tab shell, Quick Actions, and Profile links.

---

## 4. Screen-by-Screen Changes

### A. Existing Screens to Refactor / Re-skin (10 Screens)

1. **`SplashView` → `SplashScreen`**
   - Demand AI logo + gradient pulse + tagline; route to Onboarding on first launch, otherwise Login or Home.
2. **`LoginView` & `RegisterView` → `LoginScreen` & `RegistrationScreen`**
   - Demand AI branding, Terms & Conditions checkbox on registration, and route new users to `BusinessSetupScreen`.
3. **`DashboardView` → `HomeDashboardScreen`**
   - **Header:** Circular Business Logo (`40x40`), Greeting + Business Name, Date Range pill (`Today | 7D | 30D | 1Y`), Notification Bell (with unread badge → `NotificationsScreen`), Profile Avatar (→ `UserProfileScreen`).
   - **Quick Actions Strip:** `Add Product`, `Add Sale`, `Import Data`, `Generate Prediction`.
   - **2×2 KPI Grid:** `Total Revenue`, `Total Sales`, `Total Products`, `Inventory Value`.
   - **Sales Analytics Card:** `fl_chart` with `Daily | Weekly | Monthly` toggle + `"View Full Report →"`.
   - **AI Prediction Overview Card:** Purple-tinted accent card with Upcoming Demand, Predicted Revenue, Demand Growth %, summary text, and `"Open AI Forecast →"`.
   - **Product Insights Card:** `Top Selling | High Demand | Low Demand` tabs + `"See All →"`.
   - **Inventory Overview & Alerts Card:** Low Stock / Out of Stock pills + `"Restock"` CTA.
4. **`ProductListView` & `ProductDetailView` → `ProductsScreen` & `ProductDetailsScreen`**
   - Add `All | High Demand | Low Demand` filter chips, mini `fl_chart` demand sparkline in details, and `"Edit"`, `"Analyze Demand"`, and `"Manage Stock"` actions.
5. **`SalesView` → `SalesManagementScreen`**
   - Add summary strip, FAB `+ Add Sale`, top-right Import icon (→ `ImportSalesDataScreen`), and tap row → `SalesDetailsScreen`.
6. **`ForecastingView` → `AiDemandPredictionScreen`**
   - Timeframe chips (`7 Days | 30 Days | 90 Days`), Category filter, actual-vs-predicted `fl_chart`, predicted revenue card, product forecast list, `"Run New Prediction"`, and links to `SeasonalAnalysisScreen` & `AiRecommendationsScreen`.
7. **`ProductAnalyticsView` → `ProductDemandAnalysisScreen`**
   - Product selector, historical vs. predicted `fl_chart`, demand score gauge, growth/decline drivers, and `"Adjust Stock"` CTA.
8. **`StockView` → `InventoryManagementScreen`**
   - Status filter chips (`All | In Stock | Low Stock | Out of Stock`), stock progress bars, and tap item → `StockDetailsScreen`.
9. **`ReportsView` → `ReportsAndAnalyticsScreen`**
   - Date range & report type selector (`Sales | Inventory | AI Accuracy`), `fl_chart` bar/pie charts, data table, and `"Export PDF"` / `"Export CSV"` actions.
10. **`ProfileView` → `UserProfileScreen`**
    - Personal Info card + Edit modal, Business Info card (→ `BusinessProfileScreen`), Account Options (`My Subscription`, `Notifications Settings`, `Language & Currency`, `Change Password`, `Privacy Policy`, `Terms & Conditions`, `Help & Support`), and Danger Zone (`Logout`, `Delete Account`).

### B. New Screens to Add (13 Screens)

1. **`OnboardingScreens`** — 3-slide `PageView` with illustrations, dot indicator, `Skip`, `Next` / `Get Started`.
2. **`BusinessSetupScreen`** — Business Name, Category dropdown (`Grocery`, `Clothing`, `Electronics`, `Wholesale`, `Manufacturing`), Currency selector, Logo picker.
3. **`AddEditProductScreen`** — Image picker, Product Name, SKU, Category, Cost Price, Selling Price, Initial Stock, Low-Stock Threshold.
4. **`SalesDetailsScreen`** — Invoice/Sale ID, date/time, customer/channel, itemized list, total amount, `Share Receipt` / `Delete Sale`.
5. **`AddNewSaleScreen`** — Product selector, quantity stepper, auto unit price, sale date picker, payment/channel chip, `Record Sale` (updates sales & deducts stock).
6. **`ImportSalesDataScreen`** — `Download Sample CSV`, Excel/CSV file picker (`file_picker`, `excel`, `csv`), column mapping preview, `Validate & Import` with progress & summary.
7. **`StockDetailsScreen`** — Current stock vs. reorder point, AI-suggested reorder qty badge, `Add Stock (+)` / `Reduce Stock (-)` stepper, adjustment history.
8. **`AiRecommendationsScreen`** — Priority filter (`All | Restock | Pricing | Clearance`), actionable AI cards, `Apply Action` / `Dismiss` buttons.
9. **`SeasonalAnalysisScreen`** — Year/Quarter selector, multi-season `fl_chart`, Peak Season & Off-Season product cards, festival/holiday demand spikes.
10. **`NotificationsScreen`** — Filter tabs (`All | Stock Alerts | AI Insights`), grouped unread cards, `Mark all as read`, deep links to Product/Prediction/Inventory screens.
11. **`BusinessProfileScreen`** — Editable Business Logo, Business Name, Category, Address, Tax/GST.
12. **`SettingsScreen`** — Notification toggles (`Low Stock`, `AI Forecast Ready`, `Weekly Summary`), Language & Currency pickers, `Clear Cache`, App Version.
13. **`SubscriptionScreen`** — Current plan (`Free` / `Pro AI`), Monthly/Annual toggle, feature comparison, `Upgrade Now`, `Restore Purchase`.

### C. Mirza-Specific Screens to Remove or Consolidate

- `PunchOrderView` (`lib/views/punch_order/`) → Remove or replace with `AddNewSaleScreen`.
- `NewLaunchView` & `NewLaunchDetailView` (`lib/views/new_launch/`) → Remove (Mirza-specific).
- `CompetitorsView` (`lib/views/competitors/`) → Remove or move outside the 25-screen blueprint.
- `MissingProductsView` (`lib/views/missing_products/`) → Merge into `InventoryManagementScreen` (`Out of Stock` filter).
- `WeeklySalesView` & `WeeklyReportView` → Consolidate into `SalesManagementScreen` and `ReportsAndAnalyticsScreen`.
- `ChatView` / `FloatingChatBot` & `SearchView` → Optional (keep only if an AI chat assistant is desired).
- `RegisterAdminView` → Replace with standard `RegistrationScreen` + `BusinessSetupScreen`.

---

## 5. Architecture, API & State Layer

- **API Endpoints & Services (`lib/core/api_endpoints.dart`, `lib/services/`)**
  - Replace Mirza backend endpoints with Demand AI endpoints (or mock/local providers during UI development).
  - Add services & providers for: `BusinessSetup`, `SalesImport`, `AiRecommendations`, `SeasonalAnalysis`, `Notifications`, `Settings`, and `Subscription`.
- **Folder Structure (Optional Feature-First Migration)**
  - Current `lib/` uses layer-first (`controllers/`, `models/`, `services/`, `views/`).
  - Target blueprint uses feature-first (`lib/features/<module>/{model,provider,screen}/` + `lib/widgets/`). You can migrate module-by-module as screens are converted, or keep the current layout and rename `*_controller.dart` → `*_provider.dart`.

---

## 6. Final Step (After Full UI & Features Are Complete): Go-Live Plan (Play Store & App Store)

Only **after** all 25 screens, UI polish, and features are built and tested:

- **Android (Google Play Store)**
  - Generate `upload-key.jks` and configure release signing in `android/app/build.gradle.kts` / `key.properties`.
  - Configure adaptive launcher icons (`flutter_launcher_icons`) and native splash (`flutter_native_splash`).
  - Build signed App Bundle (`flutter build appbundle --release`) and submit to Play Console.
- **iOS (Apple App Store)**
  - Configure App Icons, LaunchScreen, Distribution Certificate, and Provisioning Profile in Xcode.
  - Build & archive IPA (`flutter build ipa --release`) and submit via TestFlight / App Store Connect.
