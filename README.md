![PocketTrack App Showcase](assets/pockettrack_showcase.png)

# PocketTrack

PocketTrack is a personal finance app built with Flutter and Dart. It brings transactions, a running balance and monthly spending progress together in a simple dashboard. The interface is in Turkish and amounts are displayed in Turkish lira (₺).

## How it works

- Tap the balance card to set your opening balance.
- Tap the monthly budget card to set a spending limit.
- Use **+** to add income or an expense. Enter a name and amount, then keep today's date or choose an earlier date.
- Open **İşlemler** to see all transactions, filter by income or expenses, or swipe left to delete an entry.

The dashboard shows the three most recently added transactions. A previous month's expense reduces the running balance but leaves this month's budget unchanged. Income increases the balance without changing the spending limit.

## Screenshots

<p align="center">
  <img src="screenshots/dashboard.jpeg" width="23%" alt="Dashboard">
  <img src="screenshots/transactions.jpeg" width="23%" alt="Transactions">
  <img src="screenshots/add_income.jpeg" width="23%" alt="Add Income">
  <img src="screenshots/add_expense.jpeg" width="23%" alt="Add Expense">
</p>

## Data storage

PocketTrack saves transactions as JSON strings and stores the opening balance and monthly limit locally using `shared_preferences`. It recalculates totals from saved transactions on startup. There is no cloud backup or account sync. Clearing app data can erase your records.

## Run locally

With Flutter installed and an Android device or emulator connected, run:

```sh
git clone https://github.com/aybekkorkmaz/PocketTrack.git
cd PocketTrack
flutter pub get
flutter run
```

To check the code and build an Android release APK:

```sh
flutter analyze
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`.

## Platform status

Tested manually on an Android emulator and a physical Android phone. The repository includes an iOS project, but iOS has not been tested.

## Development

I built PocketTrack to practice Flutter state management with `setState`, passing data between screens with `Navigator`, and saving data locally. I used AI assistance for parts of the layout, monthly spending calculations, debugging, and the app icon.

## Project Case Study

### 1. The Problem

Tracking personal income and expenses alongside a monthly budget can make it difficult to see both the available balance and current spending in one place. PocketTrack addresses the need for a simple app that brings these views together.

### 2. The Solution

PocketTrack provides:

- Income and expense tracking
- Running balance management
- Monthly budget tracking
- Transaction history and filtering
- Local data persistence

### 3. Technical Challenges

I separated the running balance from monthly spending: income and expenses affect the balance, while monthly spending counts expenses for the current month. An expense dated in an earlier month still reduces the balance without changing the current month's budget progress.

I used the selected transaction date in the monthly calculation, so a backdated expense is counted only when its date falls in the month being calculated. I serialized transactions as JSON strings and stored them locally using SharedPreferences. When the app reopens, it loads the saved data and recalculates totals.

### 4. What I Learned

This project gave me practical experience with:

- Flutter UI development
- Dart data modeling
- Stateful widgets and setState
- Navigation with Navigator
- JSON serialization
- SharedPreferences
- Date-based calculations
- Debugging and problem solving
