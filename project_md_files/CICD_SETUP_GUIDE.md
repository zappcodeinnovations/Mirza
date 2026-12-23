# Demand AI — CI/CD Setup & Automation Guide

**Project:** Demand AI (`com.zappkode.demandai`)  
**CI/CD Tools:** GitHub Actions & Codemagic  
**Goal:** Automatically run unit/widget tests on every code commit, and auto-build release `.aab` / `.apk` binaries for Google Play Store.

---

## 🔄 1. What is CI/CD?

* **Continuous Integration (CI):** Every time a developer pushes code to GitHub, an automated server builds the project, runs `flutter test`, and verifies there are zero code or layout errors.
* **Continuous Deployment (CD):** Automatically signs the release build with your `upload-keystore.jks` and deploys the release `.aab` to Google Play Console.

---

## 🐙 2. Setting Up GitHub Actions (`.github/workflows/flutter_ci.yml`)

Create a file named `.github/workflows/flutter_ci.yml` in your project root:

```yaml
name: Demand AI Flutter CI/CD Pipeline

on:
  push:
    branches: [ main, master, develop ]
  pull_request:
    branches: [ main, master ]

jobs:
  analyze_and_test:
    name: Run Linter & Automated Tests
    runs-on: ubuntu-latest

    steps:
      # 1. Checkout repository code
      - name: Checkout Repository
        uses: actions/checkout@v4

      # 2. Setup Java 17 for Android Gradle builds
      - name: Setup Java SDK
        uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '17'

      # 3. Setup Flutter SDK
      - name: Setup Flutter SDK
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.x'
          channel: 'stable'
          cache: true

      # 4. Install dependencies
      - name: Install Dependencies
        run: flutter pub get

      # 5. Run static code analyzer
      - name: Analyze Code
        run: flutter analyze

      # 6. Run all automated unit and widget tests
      - name: Run Automated Tests
        run: flutter test

  build_android:
    name: Build Android Release Bundle (.aab)
    needs: analyze_and_test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main'

    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v3
        with:
          distribution: 'zulu'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.35.x'
          channel: 'stable'

      - name: Install Dependencies
        run: flutter pub get

      # Decode Keystore & key.properties from GitHub Secrets
      - name: Decode Android Keystore
        run: |
          echo "${{ secrets.KEYSTORE_BASE64 }}" | base64 --decode > android/app/upload-keystore.jks
          echo "storePassword=${{ secrets.KEYSTORE_PASSWORD }}" > android/key.properties
          echo "keyPassword=${{ secrets.KEYSTORE_PASSWORD }}" >> android/key.properties
          echo "keyAlias=upload" >> android/key.properties
          echo "storeFile=upload-keystore.jks" >> android/key.properties

      # Build Signed Android App Bundle
      - name: Build Android App Bundle (.aab)
        run: flutter build appbundle --release

      # Upload Artifact to GitHub Releases
      - name: Upload App Bundle Artifact
        uses: actions/upload-artifact@v3
        with:
          name: app-release-bundle
          path: build/app/outputs/bundle/release/app-release.aab
```

---

## 🧙‍♂️ 3. Codemagic Setup (Alternative Cloud CI/CD)

**Codemagic** is a dedicated cloud CI/CD platform designed specifically for Flutter apps.

### **Steps to Connect Codemagic:**
1. Sign up at [Codemagic.io](https://codemagic.io/) with your GitHub account.
2. Select your repository (`DemandAi` / `Mirza`).
3. Add **Environment Variables**:
   * `ANDROID_KEYSTORE`: Upload `upload-keystore.jks`.
   * `KEYSTORE_PASSWORD`: `demandai@123`
4. Enable **Google Play Store Publishing**:
   * Link your Google Play Developer Service Account JSON key.
5. Click **Start New Build** ➔ Codemagic will test, build, and publish automatically to Play Store Internal Testing!

---

## 🐶 4. Integrating Patrol for Native E2E Testing in CI/CD

To run **Patrol** native tests in GitHub Actions:

```yaml
- name: Run Patrol Native Tests
  run: |
    flutter pub global activate patrol_cli
    patrol test -t test/integration/e2e_auth_flow_test.dart
```

---

## ✅ Summary Checklist for CI/CD Readiness

- [x] All test files placed under `test/` (`test/unit/`, `test/widget/`, `test/integration/`).
- [x] All unit & widget tests pass cleanly (`flutter test`).
- [x] Android release signing configured with `upload-keystore.jks` and `key.properties`.
- [x] GitHub Actions workflow `.github/workflows/flutter_ci.yml` added.
