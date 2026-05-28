# My Wallet ("محفظتي") - Personal Finance Mobile App

A complete, premium Flutter mobile app for personal expense and income tracking. The app features a dark mode, full Arabic localization (RTL), dynamic balance calculations, and local persistence.

---

## Features

- **Multi-Source Balances (Wallets)**:
  - Exact support for 3 wallets: Cash (كاش), Bank Account (بنك), and Electronic Wallet (محفظة إلكترونية).
  - Customizable wallet names and initial balances.
  - Current balance is read-only and automatically computed as:
    $$\text{Current Balance} = \text{Initial Balance} + \text{Incomes} - \text{Expenses}$$

- **Transactions Management**:
  - Add, edit, and delete transactions with full validations.
  - Set Amount, Description, Category, Date, and Source Wallet.
  - Default categories: Food, Transport, Bills, Salary, Freelance, Shopping, and Other.
  - Dynamically add custom categories directly from the transaction form.

- **Dynamic Statistics & Reports**:
  - Home dashboard showing the combined net balance and monthly totals.
  - Monthly Summary tab with month-over-month navigation and category-wise spending progress bars.
  - Advanced transaction ledger screen with filters for wallet, transaction type, category, and date range.

- **Design & UI**:
  - Modern dark theme styled with custom gradients and micro-interactions.
  - Forced Arabic RTL layout.
  - Responsive layout for both iOS and Android.

- **Data Persistence**:
  - Completely local data storage utilizing `SharedPreferences`.
  - JSON serialization for all records.

---

## Code Architecture

- **State Management**: Using `Provider` in `lib/providers/wallet_provider.dart`.
- **Data Models**:
  - `lib/models/wallet.dart`
  - `lib/models/transaction.dart`
- **UI Components**:
  - `lib/theme/app_theme.dart` (Visual design tokens)
  - `lib/screens/main_shell.dart` (Shell scaffolding and BottomNavBar navigation)
  - `lib/screens/home_screen.dart` (Balance summaries and recent logs)
  - `lib/screens/transactions_screen.dart` (Search & Filter ledger)
  - `lib/screens/summary_screen.dart` (Monthly analytics)
  - `lib/screens/settings_screen.dart` (Wallet configurations)
  - `lib/widgets/` (Reusable widget cards, progress bars, and forms)

---

## Installation & Running the App

### Prerequisites

Ensure you have the following installed on your machine:
- Flutter SDK (latest stable version)
- Dart SDK
- Java Development Kit (JDK 8 or JDK 17 for Android)
- Android Studio (for Android emulator/builds) or Xcode (for iOS builds, macOS only)

### Execution Steps

1. Open a terminal and navigate to the project directory:
   ```bash
   cd C:\Users\mohna\.gemini\antigravity-ide\scratch\my_wallet
   ```

2. Fetch Flutter packages and dependencies:
   ```bash
   flutter pub get
   ```

3. Connect a physical device or start an emulator/simulator.

4. Run the application:
   ```bash
   flutter run
   ```

5. Build final release bundles:
   - For Android (APK):
     ```bash
     flutter build apk
     ```
   - For iOS (IPAs):
     ```bash
     flutter build ipa
     ```
