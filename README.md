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
