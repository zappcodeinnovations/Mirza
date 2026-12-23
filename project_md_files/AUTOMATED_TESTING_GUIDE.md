# Demand AI — Automated Testing Guide & Strategy

**Project:** Demand AI (`com.zappkode.demandai`)  
**Framework:** Flutter & Dart  
**Purpose:** Ensure high code quality, zero UI bugs, and seamless release readiness for Google Play Store and Apple App Store.

---

## 📁 1. Unified Project Testing Folder Structure

All automated test files (Unit, Widget, and Integration/E2E) are organized inside the `test/` directory:

```text
D:\Flutter_project\Mirza\
  ├── lib/                          # Application source code
  │
  └── test/                         # All Automated Test Suites
      │
      ├── unit/                     # Unit Tests (Models, Controllers & Logic)
      │   ├── user_model_test.dart
      │   ├── dashboard_model_test.dart
      │   ├── auth_controller_test.dart
      │   └── dashboard_controller_test.dart
      │
      ├── widget/                   # Widget Tests (UI Components & Screens)
      │   ├── login_view_test.dart
      │   ├── register_view_test.dart
      │   ├── forgot_password_view_test.dart
      │   ├── dashboard_view_test.dart
      │   └── profile_view_test.dart
      │
      └── integration/              # End-to-End (E2E) Real Device Journeys
          ├── e2e_auth_flow_test.dart
          └── e2e_dashboard_flow_test.dart
```

---

## 🧪 2. Test Types & What to Test in Each Folder

### 🔬 **A. Unit Tests (`test/unit/`)**
Unit tests verify pure business logic, calculations, and JSON parsing without rendering UI.

| File | What is Tested |
|---|---|
| `user_model_test.dart` | Tests `UserModel.fromJson()` & `toJson()` for `email`, `companyName`, `mobileNumber`, `gender`. |
| `dashboard_model_test.dart` | Tests `DashboardResponseModel.fromJson()` for 12 KPIs, `auto_insights`, `top_products`, and chart arrays. |
| `auth_controller_test.dart` | Tests login state, `signInWithGoogle()`, registration, and `checkAuthStatus()` persistence logic. |
| `dashboard_controller_test.dart` | Tests filter updating (`brand`, `city`, `dateRange`) and KPI toggle state (`showMoreKpis`). |

---

### 🖥️ **B. Widget Tests (`test/widget/`)**
Widget tests verify UI layouts, text headings, buttons, and user interaction logic.

| File | What is Tested |
|---|---|
| `login_view_test.dart` | Verifies `Demand AI` branding title, Email field, Password field, **Login** button, and **Continue with Google** button rendering. |
| `register_view_test.dart` | Verifies 3-field signup UI (**Email Address**, **Password**, **Confirm Password**) and dark navy back button. |
| `forgot_password_view_test.dart` | Verifies 3-step OTP recovery stepper (Email ➔ OTP ➔ Reset Password). |
| `dashboard_view_test.dart` | Verifies **Your Business Summary** heading, 12 KPI cards in Rupee (**₹**), auto-insights, and chart titles (*Best Selling Product Styles*, *Popular Product Colors*, *Sales by Material*). |
| `profile_view_test.dart` | Verifies **Email Address / User ID** display, **Company Name**, **Fill Profile Details** action tile, and **Gender Dropdown** (`Male`, `Female`, `Other`). |

---

### 🚀 **C. Integration / E2E Tests (`test/integration/`)**
Integration tests run on a real Android device or emulator to execute full end-to-end user journeys.

| File | What Journey is Tested |
|---|---|
| `e2e_auth_flow_test.dart` | **Launch App** ➔ **Splash Screen (4s max)** ➔ **Login View** ➔ **Google Sign-In Account Picker** ➔ **Home Dashboard**. |
| `e2e_dashboard_flow_test.dart` | **Home Dashboard** ➔ Apply Filters (e.g. *Mumbai*, *Last 30 Days*) ➔ Tap **Fill Profile Details** ➔ Update Profile ➔ Save. |

---

## ⚡ 3. Commands to Run Automated Tests

### **Run All Unit & Widget Tests (Terminal):**
```bash
flutter test
```

### **Run a Specific Test File:**
```bash
flutter test test/widget/login_view_test.dart
```

### **Run E2E Integration Test File (On Device / Emulator):**
```bash
flutter test test/integration/e2e_auth_flow_test.dart
```

---

## 🐶 4. What is Patrol & Why Use It?

### **What is Patrol?**
**Patrol** is a powerful next-generation Flutter UI testing framework developed by *LeanCode*.

### **Why Senior Developers Use Patrol Over Default Tools:**
1. **Native OS Dialog Interaction:** Default Flutter testing cannot tap native Android/iOS popups (e.g. Google Sign-In account selector dialog, camera/gallery permissions, location popups). Patrol can interact with native OS UI natively!
2. **Device Features Control:** Patrol can toggle Wi-Fi/Mobile Data, press Home/Back buttons, and test notifications.
3. **Cleaner Dart API:** Simple syntax for finding and tapping widgets across native layers.

---

## 🛠️ 5. Required Test Packages in `pubspec.yaml`

```yaml
dev_dependencies:
  flutter_test:
    sdk: flutter
  integration_test:
    sdk: flutter
  mocktail: ^1.0.4
  patrol: ^3.0.0
```
