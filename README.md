# Shopping List App

A simple, offline shopping list app built with Flutter for Android.

## Project Structure

```
shopping-app/
├── android/                 # Android-specific configuration
├── lib/                     # Main application code
│   ├── main.dart           # App entry point
│   ├── models/             # Data models
│   │   └── shopping_item.dart
│   ├── providers/          # State management
│   │   └── shopping_provider.dart
│   ├── screens/            # App screens
│   │   └── home_screen.dart
│   ├── services/           # Business logic & database
│   │   └── database_service.dart
│   └── widgets/            # Reusable UI components
│       ├── item_card.dart
│       └── add_item_dialog.dart
├── pubspec.yaml            # Dependencies & configuration
└── README.md              # This file
```

## Features

- ✅ Add shopping items with quantity
- ✅ Mark items as completed
- ✅ Update item quantities
- ✅ Delete items
- ✅ Offline storage (SQLite)
- ✅ Material Design 3 UI

## Getting Started

### Prerequisites

- Flutter SDK (stable channel)
- Android Studio / VS Code / Cursor with Flutter extension
- Android device or emulator

### Installation

1. **Install Flutter dependencies:**
   ```bash
   flutter pub get
   ```

2. **Run the app:**
   ```bash
   flutter run
   ```

### Running in Android Studio

1. Open the project in Android Studio
2. Wait for Flutter to sync dependencies
3. Select an Android device/emulator
4. Click the Run button (▶️)

### Running in VS Code / Cursor

1. Open the project folder
2. Press `F5` or use Command Palette: "Flutter: Run Flutter"
3. Select an Android device when prompted

## Tech Stack

- **Flutter** - UI framework
- **Provider** - State management
- **sqflite** - Local SQLite database
- **Material Design 3** - UI design system

## App Architecture

- **Models**: Data structures (ShoppingItem)
- **Services**: Database operations (DatabaseService)
- **Providers**: State management (ShoppingProvider)
- **Screens**: Full-page views (HomeScreen)
- **Widgets**: Reusable components (ItemCard, AddItemDialog)

## Notes

- App works completely offline
- Data persists between app restarts
- Android-only (iOS configuration not included)
