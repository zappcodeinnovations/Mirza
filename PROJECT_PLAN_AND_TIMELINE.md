# Demand AI — Project Planning & Delivery Timeline

**Package / App Name:** `demand_ai` (`com.zappkode.demandai`)  
**Platforms:** Android (Google Play Store) & iOS (Apple App Store)  
**Estimated Team:** 1 Flutter Developer  
**Total Estimated Duration:** **~38–42 Working Days (~7.5–8.5 Weeks)**

---

## 1. Current Progress (Completed)
- Updated App ID / Bundle Identifier from `com.zappkode.mirza` → `com.zappkode.demandai` (Android & iOS)
- Updated `AppTheme` (`lib/core/app_theme.dart`) with Demand AI Web + Mobile color palette
- Rebuilt **Splash Screen** (`lib/views/splash_view.dart`)
- Rebuilt **Login Screen** (`lib/views/auth/login_view.dart`)
- Restored **Logout** action in Profile (`lib/views/profile/profile_view.dart`)
- Created conversion & manager question docs (`DEMAND_AI_CONVERSION_GUIDE.md`, `MANAGER_QUESTIONS_AND_APIS.md`, `IMAGE_PROMPTS.md`)

---

## 2. Phase-by-Phase Plan & Timeline

| Phase | Scope (UI, Features, APIs & Release) | Est. Days | Dependencies | Key Deliverables |
|---|---|---|---|---|
| **Phase 1: Core Widgets & 5-Tab Shell** | Reusable UI widgets (`KpiSummaryCard`, `ChartCardWrapper`, `StatusBadge`, `EmptyStateView`, `LoadingShimmer`, `ErrorStateView`) + 5-tab Material 3 `NavigationBar` (`Home`, `Products`, `Predictions`, `Inventory`, `Profile`) | **2 Days** | None | Unified 5-tab shell & shared UI kit |
| **Phase 2: Onboarding, Auth & Business Setup** | 3-slide Onboarding, Registration polish, Forgot/Reset Password theme update, **Business Setup** screen, Google Sign-In (if approved), Auth API updates | **3 Days** | Phase 1 | Complete onboarding & auth flow |
| **Phase 3: Home Dashboard** | Redesign `DashboardView` (Header, Date Range pill, Quick Actions strip, 2×2 KPI Grid, `fl_chart` Sales Analytics, AI Prediction Overview card, Product Insights, Stock Alerts) + Dashboard API mapping | **4 Days** | Phase 1, 2 | Interactive Demand AI Home Dashboard |
| **Phase 4: Products Module** | Refactor `Products` & `ProductDetails` (demand chips, mini sparkline) + new `Add/Edit Product` screen + Product CRUD APIs | **3 Days** | Phase 1, 3 | Full product catalog & CRUD |
| **Phase 5: Sales & Data Import** | Refactor `Sales` + new `SalesDetails`, `AddNewSale`, and `ImportSalesData` (CSV/Excel picker + column mapping preview) + Sales/Import APIs | **4 Days** | Phase 4 | Sales tracking + CSV/Excel import |
| **Phase 6: AI Predictions & Recommendations** | Evolve `Forecasting` → `AiDemandPrediction`, `ProductAnalytics` → `ProductDemandAnalysis`, plus new `SeasonalAnalysis` & `AiRecommendations` + AI APIs | **5 Days** | Phase 3, 4 | Complete AI forecasting & recommendations |
| **Phase 7: Inventory & Stock Management** | Evolve `Stock` → `InventoryManagement` + new `StockDetails` (`+`/`-` stock adjustment, AI reorder qty) + Inventory APIs | **3 Days** | Phase 4 | End-to-end inventory & restock flow |
| **Phase 8: Reports, Notifications & Profile** | Reports (`Sales`, `Inventory`, `AI Accuracy`, PDF/CSV export), `Notifications` center, `UserProfile`, `BusinessProfile`, `Settings`, `Subscription` + APIs | **4 Days** | Phase 2, 5, 6, 7 | Complete reporting, alerts & account module |
| **Phase 9: API Sync & Legacy Cleanup** | Finalize `api_endpoints.dart`, remove unused Mirza modules (`PunchOrder`, `NewLaunch`, `Competitors`), token refresh & API error handling | **3 Days** | Phase 2–8 | Clean, production-ready API layer |
| **Phase 10: QA Testing & Bug Fixes** | End-to-end testing on Android & iOS (small/large phones), responsive layout & chart overflow fixes, API edge-case & regression bug fixes | **4–5 Days** | Phase 9 | Stable, tested release candidate |
| **Phase 11: Play Store & App Store Setup** | Generate `upload-key.jks`, release signing, app icons & native splash, store screenshots, Privacy Policy, Data Safety, build `.aab` & `.ipa` | **3 Days** | Phase 10 | Signed builds uploaded to Play Console & TestFlight |
| **Phase 12: Store Review & Go-Live** | Google Play review (2–3 days) & Apple App Store review (2–4 days) + handling any store review feedback | **3–5 Days** | Phase 11 | **App Live on Google Play & App Store** |

---

## 3. Effort Summary

- **UI, Features & API Integration (Phases 1–9):** ~31 Working Days (~6 Weeks)
- **QA Testing & Bug Fixes (Phase 10):** ~4–5 Working Days (~1 Week)
- **Store Submission, Review & Go-Live (Phases 11–12):** ~6–8 Working Days (~1–1.5 Weeks)
- **Total Estimated Timeline:** **~38–42 Working Days (~7.5–8.5 Weeks)**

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
