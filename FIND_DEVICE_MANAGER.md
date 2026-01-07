# How to Find Device Manager in Android Studio

## Method 1: Welcome Screen
1. If you see the Android Studio welcome screen:
   - Look for "More Actions" button (bottom right)
   - Click it → Select "Virtual Device Manager"

## Method 2: Menu Bar
1. Click **Tools** in the top menu
2. Look for **"Device Manager"** or **"Virtual Device Manager"**
3. If not there, try: **View → Tool Windows → Device Manager**

## Method 3: Search
1. Press `Ctrl + Shift + A` (Windows)
2. Type: "Device Manager" or "Virtual Device Manager"
3. Select from results

## Method 4: Tool Window Icon
1. Look at the right sidebar of Android Studio
2. Find a phone/device icon
3. Click it to open Device Manager

## Method 5: If Nothing Works
1. Close Android Studio
2. Open Android Studio again
3. On the welcome screen, look for:
   - "More Actions" → "Virtual Device Manager"
   - OR a "Device Manager" button/tab

## Alternative: Use Command Line
If you can't find it in Android Studio, you can create an emulator via command line:

```bash
# List available system images
flutter emulators --create

# Or use Android SDK's avdmanager
D:\AndroidSDK\cmdline-tools\latest\bin\avdmanager list target
```
