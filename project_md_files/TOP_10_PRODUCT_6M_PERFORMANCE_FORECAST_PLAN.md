# Plan: Top 10 Products — 6-Month Performance & 6-Month Sales Prediction

## 1. Goal & User Flow
Enhance the **Top 10 Products** section on the Home screen (`DashboardView` → `DashboardTopProductsSection`) so that each product card is tappable.

When a user taps any product in the **Top 10 Products** list:
1. A detail bottom sheet (or detail view) opens for that `skuCode`.
2. It displays:
   - **Last 6 Months Performance**: Monthly units sold, revenue (`₹`), returns/return %, and 6-month totals.
   - **Next 6 Months Sales Prediction**: Forecasted monthly units and estimated revenue for the upcoming 6 months, plus projected growth (`%` vs. last 6 months).
   - **Combined 12-Month Trend Chart**: A visual chart (`fl_chart`) showing the **Last 6 Months (Actual)** as a solid series and the **Next 6 Months (Predicted)** as a dashed/tinted series, with a toggle between **Units** and **Revenue**.
   - **Quick Link**: Optional button to open the existing `ProductAnalyticsView` for deeper SKU analytics.

---

## 2. Current Codebase Findings
- **Home Screen**: [`lib/views/dashboard/dashboard_view.dart`](lib/views/dashboard/dashboard_view.dart) renders `DashboardTopProductsSection`.
- **Top 10 Products Widget**: [`lib/views/dashboard/widgets/dashboard_summary_widgets.dart`](lib/views/dashboard/widgets/dashboard_summary_widgets.dart) renders `DashboardTopProductsSection` using `controller.dashboardData?.topProducts` (`List<DashboardTopProductModel>`). Currently, the cards are static `Container` widgets with no `onTap` handler.
- **Top Product Model**: `DashboardTopProductModel` in [`lib/models/dashboard_model.dart`](lib/models/dashboard_model.dart) has `skuCode`, `skuName`, `brand`, `colour`, `units`, `revenue`, `asp`, `returnPct`.
- **Existing Analytics**: `ApiEndpoints.productAnalytics(sku)` (`products/$sku/analytics/`) returns `ProductAnalyticsModel` ([`lib/models/product_analytics_model.dart`](lib/models/product_analytics_model.dart)), which already includes `monthlySummary` (`List<MonthlySummaryData>`) and `monthlySales` (`List<MonthlySalesData>`).
- **Existing Forecasting**: `ApiEndpoints.forecasting` (`forecasting/`) returns `ForecastingDashboardModel` ([`lib/models/forecasting_model.dart`](lib/models/forecasting_model.dart)) with a global `top_20` list (`ForecastingTopProduct`), not a per-SKU 6-month monthly forecast.
- **Charting Library**: `fl_chart` is already integrated in the project (used in `dashboard_chart_widgets.dart` and `product_analytics_view.dart`).

---

## 3. Data & API Strategy

### Option A — Recommended: Backend Endpoint Support
Extend `GET products/<sku_code>/analytics/` (or add `GET products/<sku_code>/forecast-6m/`) to return:
```json
{
  "success": true,
  "sku_code": "SKU123",
  "last_6_months": [
    { "label": "Jul 2026", "year": 2026, "month": 7, "units": 120, "revenue": 144000.0, "returns": 6, "return_rate": 5.0 }
  ],
  "next_6_months_prediction": [
    { "label": "Jan 2027", "year": 2027, "month": 1, "predicted_units": 135, "predicted_revenue": 162000.0, "confidence_low": 120, "confidence_high": 150 }
  ],
  "summary": {
    "last_6m_units": 710,
    "last_6m_revenue": 852000.0,
    "next_6m_predicted_units": 810,
    "next_6m_predicted_revenue": 972000.0,
    "growth_pct": 14.1
  }
}
```

### Option B — Interim Client-Side Fallback (if backend forecast endpoint is not ready yet)
1. Call existing `ProductAnalyticsService.getProductAnalytics(sku, weeks: 'all')`.
2. Extract the most recent 6 entries from `monthlySummary` (or `monthlySales`) for **Last 6 Months Performance**.
3. For **Next 6 Months Prediction**, either:
   - Match `skuCode` against `ForecastingService.getForecastingDashboard()` if present, or
   - Compute a clearly labeled **"Estimated Projection"** from the 6-month moving average / trend until backend ML predictions are wired in.

---

## 4. Implementation Plan (File by File)

### Step 1: API Endpoint & Models
1. **[`lib/core/api_endpoints.dart`](lib/core/api_endpoints.dart)**
   - Add `static String productForecast6M(String sku) => "products/$sku/forecast-6m/";` (or pass query params to `productAnalytics(sku)` if extending the existing endpoint).
2. **New Model — `lib/models/product_performance_forecast_model.dart`** (or extend `product_analytics_model.dart`)
   - `MonthlyPerformancePoint`: `label`, `year`, `month`, `units`, `revenue`, `returns`, `returnRate`.
   - `MonthlyPredictionPoint`: `label`, `year`, `month`, `predictedUnits`, `predictedRevenue`, `confidenceLow`, `confidenceHigh`.
   - `ProductSixMonthReport`: `skuCode`, `last6Months`, `next6MonthsPrediction`, `last6mUnits`, `last6mRevenue`, `next6mPredictedUnits`, `next6mPredictedRevenue`, `growthPct`, `isEstimated` flag.
   - Safe `fromJson` parsing with null-safe defaults.

### Step 2: Service & State Management
3. **[`lib/services/product_analytics_service.dart`](lib/services/product_analytics_service.dart)**
   - Add `Future<ProductSixMonthReport?> getSixMonthPerformanceAndForecast(String skuCode)` using `ApiClient` with `requireAuth: true`.
   - Include fallback logic (Option B) if the dedicated forecast fields are absent.
4. **[`lib/controllers/dashboard_controller.dart`](lib/controllers/dashboard_controller.dart)** (or a dedicated `TopProductPerformanceController`)
   - Add in-memory cache `Map<String, ProductSixMonthReport>` keyed by `skuCode` so tapping the same product again loads immediately.
   - Track per-SKU loading and error states cleanly without disrupting the main dashboard state.

### Step 3: Home Screen Tap Interaction
5. **[`lib/views/dashboard/widgets/dashboard_summary_widgets.dart`](lib/views/dashboard/widgets/dashboard_summary_widgets.dart)**
   - In `DashboardTopProductsSection`, wrap each product card in `Material` + `InkWell(borderRadius: BorderRadius.circular(18), onTap: ...)`.
   - Add a subtle right-side chevron (`Icons.chevron_right_rounded`) or mini label (e.g., `"6M & Forecast"`) to signal that the card is interactive.
   - On tap, open `TopProductPerformanceSheet` via `showModalBottomSheet` (draggable/scrollable, `isScrollControlled: true`).

### Step 4: Detail Sheet UI (`TopProductPerformanceSheet`)
6. **New Widget — `lib/views/dashboard/widgets/top_product_performance_sheet.dart`**
   - **Header**: Rank badge (`#1`–`#10`), `skuName`, `skuCode`, `brand`, `colour`, and close button.
   - **Summary KPI Row (2 cards)**:
     - *Last 6 Months*: Total units + Total revenue (`₹`).
     - *Next 6 Months (Predicted)*: Predicted units + Predicted revenue (`₹`) + growth badge (`+14.1%` green / `-5.2%` red).
   - **Metric Toggle**: Segmented pill to switch chart & breakdown between **Units** and **Revenue**.
   - **12-Month Combined Chart (`fl_chart`)**:
     - X-axis: 12 month labels (e.g., `Jul`..`Dec` actual + `Jan`..`Jun` predicted).
     - Actuals: Solid primary blue line/bars (`AppTheme.primaryBlue`).
     - Predictions: Dashed purple/green line/bars (`AppTheme.aiPurple`) with a clear legend (`Actual (Last 6M)` vs `Predicted (Next 6M)`).
     - Touch tooltip showing exact month, units, and revenue.
   - **Monthly Breakdown Tabs / Lists**:
     - Compact two-tab or two-section list showing each of the 6 past months (units, revenue, return %) and each of the 6 future months (predicted units, predicted revenue).
   - **States**:
     - Loading shimmer/spinner.
     - Error view with **Retry** button.
     - Partial history handling (e.g., product launched < 6 months ago displays available months cleanly).
   - **Footer Action**: `"View Full Product Analytics"` button navigating to `ProductAnalyticsView(skuCode: item.skuCode)`.

---

## 5. Edge Cases to Handle
- **New SKUs (< 6 months of sales)**: Render available months (1–5 months) without crashing or padding fake data; show a note like `"Showing X available months"`.
- **Zero / Missing Predictions**: Show last 6 months actuals and display a clear `"Forecast unavailable for this SKU"` message in the prediction section.
- **Repeated Taps**: Prevent duplicate bottom sheets and serve cached data when reopening the same SKU within the session.
- **Formatting**: Reuse `NumberFormat.currency(symbol: '₹', decimalDigits: 2)` and `NumberFormat.decimalPattern()` consistent with `DashboardView`.

---

## 6. Verification & Testing Plan
1. **Model Unit Tests**: Verify `ProductSixMonthReport.fromJson` with complete data, partial (< 6 months) data, and missing/null prediction arrays.
2. **Service Tests**: Mock `ApiClient` to test success, non-200 status, and fallback behavior.
3. **Widget Tests**:
   - Verify tapping a product in `DashboardTopProductsSection` opens `TopProductPerformanceSheet`.
   - Verify loading, error/retry, and loaded states (chart + last 6M + next 6M sections + metric toggle).
4. **Manual QA**: Test on light/dark theme (if applicable), small screens (overflow checks), and pull-to-refresh on `DashboardView`.
