# Plan: Top 10 Products — Full-Screen 6-Month Performance & Future Prediction

## 1. Goal & User Flow
Enhance the **Top 10 Products** section on the Home screen (`DashboardView` → `DashboardTopProductsSection`) so that tapping any product card opens a **new full screen (`TopProductPerformanceView`)** via `Navigator.push`.

On this new screen, the user sees complete product performance & future prediction details:
1. **Product Overview Header**: Rank (`#1`–`#10`), `skuName`, `skuCode`, `brand`, `colour`, ASP (`₹`), and current return %.
2. **Last 6 Months Performance**: Monthly units sold, revenue (`₹`), returns & return rate, and 6-month totals.
3. **Future / Next 6 Months Sales Prediction**: Forecasted monthly units and estimated revenue for the next 6 months, projected growth (`%` vs. last 6 months), and stock/reorder status (`current_stock`, `weeks_of_cover`, `reorder_week`).
4. **Combined 12-Month Trend Chart (`fl_chart`)**: Solid series for **Last 6 Months (Actual)** and dashed/tinted series for **Next 6 Months (Predicted)** with a toggle between **Units** and **Revenue**.
5. **Deep-Dive Link**: Button to open `ProductAnalyticsView(skuCode: ...)` for full weekly/city/channel analytics.

---

## 2. Backend API Requirement (Send to Backend Developer)

> **Base URL:** `https://mirza.zappcode.in/api/`  
> **Auth:** JWT Bearer (`IsActiveClientUser`), scoped to `client_org = request.user.client`.

### Endpoint: `GET products/<sku_code>/forecast-6m/`
*(Alternatively, these fields can be added to `GET products/<sku_code>/analytics/`.)*

#### Optional Query Params
- `months=6` (default: `6`)
- `forecast_months=6` (default: `6`)

#### Response (`200 OK`)
```json
{
  "success": true,
  "sku_code": "MK070338_05",
  "sku_name": "Mirza Classic Leather Loafer",
  "brand": "Mirza",
  "colour": "Black",
  "last_6_months": [
    {
      "label": "Jul 2026",
      "year": 2026,
      "month": 7,
      "units": 120,
      "revenue": 144000.0,
      "returns": 6,
      "return_rate": 5.0
    }
  ],
  "next_6_months_prediction": [
    {
      "label": "Jan 2027",
      "year": 2027,
      "month": 1,
      "predicted_units": 135,
      "predicted_revenue": 162000.0,
      "confidence_low": 120,
      "confidence_high": 150
    }
  ],
  "summary": {
    "last_6m_units": 710,
    "last_6m_revenue": 852000.0,
    "next_6m_predicted_units": 810,
    "next_6m_predicted_revenue": 972000.0,
    "growth_pct": 14.1,
    "current_stock": 420,
    "weeks_of_cover": 6.5,
    "reorder_week": "2027-02-15"
  }
}
```

#### Backend Rules
- Return months in chronological order (oldest → newest).
- If a product was launched `< 6` months ago, return only available months in `last_6_months` (1–5 items) without padding fake zeros.
- If ML forecast is unavailable for a SKU, return `"next_6_months_prediction": []` and `growth_pct: null`.

---

## 3. App-Side Implementation Plan (Flutter)

### Step 1: Endpoint & Models
1. **[`lib/core/api_endpoints.dart`](../lib/core/api_endpoints.dart)**
   - Add `static String productForecast6M(String sku) => "products/$sku/forecast-6m/";`.
2. **New Model — `lib/models/product_performance_forecast_model.dart`**
   - `MonthlyPerformancePoint`: `label`, `year`, `month`, `units`, `revenue`, `returns`, `returnRate`.
   - `MonthlyPredictionPoint`: `label`, `year`, `month`, `predictedUnits`, `predictedRevenue`, `confidenceLow`, `confidenceHigh`.
   - `ProductSixMonthReport`: `skuCode`, `skuName`, `brand`, `colour`, `last6Months`, `next6MonthsPrediction`, `last6mUnits`, `last6mRevenue`, `next6mPredictedUnits`, `next6mPredictedRevenue`, `growthPct`, `currentStock`, `weeksOfCover`, `reorderWeek`, `isEstimated`.
   - Safe `fromJson` parsing with null-safe defaults.

### Step 2: Service & Fallback
3. **[`lib/services/product_analytics_service.dart`](../lib/services/product_analytics_service.dart)**
   - Add `Future<ProductSixMonthReport?> getSixMonthPerformanceAndForecast(String skuCode)` calling `ApiEndpoints.productForecast6M(skuCode)`.
   - **Interim Fallback:** If `forecast-6m/` is not deployed yet (`404`), fall back to `getProductAnalytics(skuCode, weeks: 'all')` to extract the last 6 entries of `monthlySummary` and compute a clearly labeled estimated baseline projection until the backend endpoint is live.

### Step 3: Caching & Controller
4. **[`lib/controllers/dashboard_controller.dart`](../lib/controllers/dashboard_controller.dart)** (or a dedicated `TopProductPerformanceController`)
   - Maintain an in-memory cache `Map<String, ProductSixMonthReport>` keyed by `skuCode` so reopening the same product is instant.
   - Manage loading, error, and retry states cleanly.

### Step 4: Home Screen Tap Navigation
5. **[`lib/views/dashboard/widgets/dashboard_summary_widgets.dart`](../lib/views/dashboard/widgets/dashboard_summary_widgets.dart)**
   - In `DashboardTopProductsSection`, wrap each product card in `Material` + `InkWell(borderRadius: BorderRadius.circular(18), onTap: ...)`.
   - Add a subtle right-side chevron (`Icons.chevron_right_rounded`) / `"6M & Forecast"` pill to show the card is tappable.
   - On tap, push the new full screen:
     ```dart
     Navigator.push(
       context,
       MaterialPageRoute(
         builder: (_) => TopProductPerformanceView(product: item, rank: index + 1),
       ),
     );
     ```

### Step 5: New Full Screen — `lib/views/products/top_product_performance_view.dart`
6. **Build `TopProductPerformanceView` (`Scaffold` + `AppBar`):**
   - **AppBar**: Product title (`skuName`) + subtitle (`skuCode`) + back button.
   - **Hero Product Summary Card**: Rank badge (`#1`–`#10`), `brand`, `colour`, ASP (`₹`), current return %, and stock cover badge (`currentStock` units / `weeksOfCover` wks / `reorderWeek`).
   - **2-Card Comparison Strip**:
     - *Last 6 Months*: Total units + Total revenue (`₹`).
     - *Next 6 Months (Predicted)*: Predicted units + Predicted revenue (`₹`) + growth badge (`+14.1%` green / `-5.2%` red).
   - **Metric Toggle**: Segmented pill to switch chart & tables between **Units** and **Revenue**.
   - **12-Month Combined Chart (`fl_chart`)**:
     - Solid `AppTheme.primaryBlue` line/bars for **Last 6 Months (Actual)**.
     - Dashed `AppTheme.aiPurple` line/bars for **Next 6 Months (Predicted)** with clear legend and touch tooltips.
   - **Detailed Monthly Breakdown Sections**:
     - **Last 6 Months Table/Cards**: Month, Units, Revenue (`₹`), Returns & Return %.
     - **Next 6 Months Forecast Table/Cards**: Month, Predicted Units, Predicted Revenue (`₹`), Confidence range.
   - **States**: Loading indicator, Error view with **Retry** button, and partial-history notice if `< 6` months exist.
   - **Footer CTA**: `"View Full Product Analytics"` button navigating to `ProductAnalyticsView(skuCode: product.skuCode)`.

---

## 4. Verification & Testing Plan
1. **Model Unit Tests**: Verify `ProductSixMonthReport.fromJson` with full 6M+6M data, partial (`< 6` months) data, and empty predictions.
2. **Service Tests**: Mock `ApiClient` to test `forecast-6m/` success, non-200 error, and fallback behavior.
3. **Widget Tests**:
   - Tapping a product card in `DashboardTopProductsSection` pushes `TopProductPerformanceView`.
   - `TopProductPerformanceView` renders loading, error/retry, chart, metric toggle, and both 6-month sections cleanly.
