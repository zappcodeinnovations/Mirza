# Plan: AI Chatbot — Backend API Requirements & App Display Plan

> **Status:** Plan Only (for Backend Developer & App-Side UI Implementation)  
> **Endpoint:** `POST https://mirza.zappcode.in/api/chat/` (`ApiEndpoints.chatbot = "chat/"`)

---

## 1. Current App State
- **`lib/services/chat_service.dart`**: Sends `POST chat/` with `{ "question": ..., "context": ..., "history": [...] }` (`requireAuth: true`) and reads `data['answer'] ?? data['response'] ?? data['reply'] ?? data['message']`.
- **`lib/models/chat_model.dart`**: `ChatMessage` currently supports plain `text` and legacy `StockCardData` (`CARD_START ... CARD_END` string parsing).
- **`lib/controllers/chat_controller.dart`**: Manages `_messages`, `_isTyping`, and sends conversation `history` (`[{ "role": "user" | "assistant", "content": "..." }]`).

---

## 2. Backend API Requirement (`POST /api/chat/`)

### Request Body (`application/json`)
```json
{
  "question": "What is the stock and last 6 month sales of MK070338_05?",
  "context": "screen=dashboard;brand=Mirza;date_range=30d",
  "history": [
    { "role": "user", "content": "Show top returning products" },
    { "role": "assistant", "content": "Here are the top 3..." }
  ]
}
```
- **Auth:** JWT Bearer (`request.user.client` scopes all DB queries to that client's `Product`, `SalesData`, `StockData`, and connected Shopify/marketplace data).

### Recommended Response Format (`200 OK`)
Return a structured JSON response so the app can render clean text **plus** rich visual cards/charts instead of raw text blocks:

```json
{
  "success": true,
  "answer": "Here is the current stock and 6-month sales summary for **MK070338_05**.",
  "response_type": "stock_card",
  "stock_card": {
    "sku_code": "MK070338_05",
    "sku_name": "Mirza Classic Leather Loafer",
    "total_stock": 420,
    "online_stock": 180,
    "warehouse_stock": 200,
    "other_stock": 40,
    "comment": "Healthy stock (~6.5 weeks of cover)."
  },
  "kpis": [
    { "label": "Last 6M Units", "value": "1,240" },
    { "label": "Last 6M Revenue", "value": "₹14,88,000" },
    { "label": "Return Rate", "value": "4.2%" }
  ],
  "chart": {
    "title": "6-Month Sales Trend",
    "type": "bar",
    "labels": ["Jul", "Aug", "Sep", "Oct", "Nov", "Dec"],
    "values": [180, 210, 195, 220, 215, 220]
  },
  "table": {
    "headers": ["Month", "Units", "Revenue"],
    "rows": [
      ["Nov 2026", "215", "₹2,58,000"],
      ["Dec 2026", "220", "₹2,64,000"]
    ]
  },
  "suggestions": [
    "Predict next 6 months for MK070338_05",
    "Show return reasons for this SKU",
    "Compare with top 5 products"
  ]
}
```

### Field Rules (for Backend Developer)
| Field | Required | Description |
|---|---|---|
| `success` | Yes | `true` / `false` |
| `answer` | Yes | Main natural-language reply (Markdown supported) |
| `response_type` | No | `"text"` (default), `"stock_card"`, `"kpi_summary"`, `"chart"`, `"table"` |
| `stock_card` | No | Structured SKU stock breakdown (replaces legacy `CARD_START...CARD_END`) |
| `kpis` | No | Up to 4 quick metric pills (`label`, `value`) |
| `chart` | No | `title`, `type` (`"bar"` \| `"line"`), `labels`, `values` |
| `table` | No | `headers` + `rows` for top-N lists or comparisons |
| `suggestions` | No | 2–4 follow-up prompt chips the user can tap next |

- **Error Response (`4xx` / `5xx`):**
  ```json
  { "success": false, "message": "Unable to process query right now. Please try again." }
  ```

---

## 3. App-Side Display Plan (Flutter)

### Step 1: Extend `ChatModel` (`lib/models/chat_model.dart`)
- Add `ChatResponsePayload` with optional `kpis`, `chart` (`ChatChartData`), `table` (`ChatTableData`), `suggestions` (`List<String>`), and JSON-based `StockCardData.fromJson(...)` (keeping `StockCardData.parse(...)` as a fallback for legacy `CARD_START...CARD_END` replies).

### Step 2: Update `ChatService` & `ChatController`
- **`lib/services/chat_service.dart`**: Return a `ChatApiResponse` object instead of raw `String` so structured `stock_card`, `kpis`, `chart`, `table`, and `suggestions` are preserved.
- **`lib/controllers/chat_controller.dart`**:
  - Store `ChatMessage` with optional `kpis`, `chart`, `table`, and `suggestions`.
  - Pass current screen/filter context (e.g. active brand/date range from `DashboardController`) into `context` so answers match what the user is viewing.
  - Add `sendSuggestion(String prompt)` helper when the user taps a follow-up chip.

### Step 3: Rich Message Rendering in `ChatView` (`lib/views/chat/chat_view.dart`)
Inside each assistant message bubble:
1. **Text Answer**: Render formatted text cleanly (bold headings, bullet points, `₹` currency).
2. **KPI Pills Row** (if `kpis` is present): Horizontal wrap of compact KPI chips (`Last 6M Units`, `Revenue`, `Return %`).
3. **Stock Card** (if `stockCard` is present): Structured card showing `skuCode`, `skuName`, `Total`, `Online`, `Warehouse`, `Other`, and status comment.
4. **Mini Chart** (if `chart` is present): Compact `fl_chart` `BarChart` or `LineChart` inside the bubble with touch tooltips.
5. **Data Table** (if `table` is present): Horizontally scrollable compact `DataTable` for top-N product/month comparisons.
6. **Follow-up Suggestion Chips** (if `suggestions` is present on the latest bot message): Tappable `ActionChip`s right below the bubble so the user can ask the next question in one tap.
7. **Loading & Error States**: Animated typing indicator (`"Demand AI is analyzing..."`) and a `"Retry"` button if a request fails.
