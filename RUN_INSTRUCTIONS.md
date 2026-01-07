# How to Run the Shopping App in Cursor

## Quick Start (After Flutter is Installed)

### 1. Open Terminal in Cursor
- Press `Ctrl + `` (backtick key) to open terminal
- Or: View → Terminal

### 2. Navigate to Project (if needed)
```bash
cd D:\CODE\shopping-app
```

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Check for Android Device/Emulator
```bash
flutter devices
```

**If no device is found:**
- Connect an Android phone via USB (with USB debugging enabled)
- OR start an Android emulator from Android Studio

### 5. Run the App
```bash
flutter run
```

## Alternative: Using Cursor's Run Button

1. Open `lib/main.dart`
2. Look for the "Run" button (▶️) at the top right
3. Click it and select "Run 'main.dart'"
4. Select your Android device when prompted

## Troubleshooting

### Flutter not found?
- Make sure Flutter is added to your Windows PATH
- Restart Cursor after adding Flutter to PATH
- Verify with: `flutter --version`

### No devices found?
- Start Android Studio → Tools → Device Manager → Start an emulator
- OR connect a physical Android device with USB debugging enabled

### Build errors?
- Run: `flutter clean`
- Then: `flutter pub get`
- Then: `flutter run`
