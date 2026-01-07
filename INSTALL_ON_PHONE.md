# How to Install the Shopping List App on Your Xiaomi Phone

This guide will walk you through installing the app on your physical Android phone (Xiaomi Redmi 14 Pro+ 5G or any Android device). Follow these steps carefully.

## Prerequisites

Before you begin, make sure you have:
1. A Windows computer with Flutter installed
2. A USB cable to connect your phone to your computer
3. Your Xiaomi phone (or any Android phone)

---

## Step 0: Setup on Your Laptop (Windows)

Before connecting your phone, you need to set up ADB (Android Debug Bridge) on your laptop.

### 0.1 Install ADB (if not already installed)

ADB comes with Flutter, but you need to make sure it's accessible:

1. **Check if ADB is installed:**
   - Open Command Prompt or PowerShell
   - Type: `adb version`
   - If you see a version number (like "Android Debug Bridge version 1.0.41"), you're good!
   - If you see "adb is not recognized", continue to step 0.2

2. **If ADB is not found, add it to PATH:**

   **Method A: Quick PowerShell Method (Recommended)**
   - Open PowerShell as Administrator:
     - Press `Win + X`
     - Click **"Windows PowerShell (Admin)"** or **"Terminal (Admin)"**
     - Click **"Yes"** when asked for permission
   - Copy and paste this command:
     ```powershell
     [Environment]::SetEnvironmentVariable("Path", $env:Path + ";D:\AndroidSDK\platform-tools", "User")
     ```
   - Press Enter
   - **Close this PowerShell window completely**
   - Open a **new** PowerShell window (doesn't need admin)
   - Test: `adb version`

   **Method B: Manual GUI Method**
   - Press `Win + X` → **System** → **Advanced system settings**
   - Click **Environment Variables**
   - Under "User variables", find **Path** and click **Edit**
   - Click **New** and add: `D:\AndroidSDK\platform-tools`
   - Click **OK** on all dialogs
   - **Close ALL PowerShell/Command Prompt windows**
   - Open a **new** PowerShell window
   - Test again: `adb version`

   **Note:** If it still doesn't work after adding to PATH, restart your computer.

### 0.2 Install USB Drivers (if needed)

If Windows doesn't recognize your phone:

1. **For Xiaomi phones:**
   - Download Xiaomi USB drivers from: https://www.xiaomi.com/support/download/driver
   - Or install **Mi PC Suite** which includes drivers
   - Install the drivers on your laptop

2. **Alternative - Universal ADB Drivers:**
   - Download from: https://adb.clockworkmod.com/
   - Install on your laptop
   - This works for most Android phones

### 0.3 Verify Setup

1. **Open Command Prompt or PowerShell**
2. **Type:** `adb devices`
3. **You should see:** `List of devices attached` (even if empty, that's OK - you'll connect your phone later)

If you see any errors, make sure:
- Flutter is installed correctly
- Android SDK is installed at `D:\AndroidSDK`
- PATH is set correctly

---

## Step 1: Enable Developer Mode on Your Phone

Developer mode allows you to install apps from your computer and use advanced debugging features.

### 1.1 Open Settings
- Open the **Settings** app on your phone
- Scroll down and find **About phone** (or **About device**)

### 1.2 Find Build Number
- In the "About phone" section, look for **Build number** (or **MIUI version** on Xiaomi)
- You might need to scroll down to find it

### 1.3 Enable Developer Options
- **Tap on "Build number" 7 times** (yes, seven times!)
- You'll see a message like "You are now a developer!" or "Developer mode has been enabled"
- If you see a prompt asking for your PIN/password, enter it

### 1.4 Verify Developer Options
- Go back to the main Settings menu
- You should now see a new option called **Developer options** (or **Additional settings** → **Developer options** on Xiaomi)
- If you don't see it, try restarting your phone

---

## Step 2: Enable USB Debugging

USB debugging allows your computer to communicate with your phone.

### 2.1 Open Developer Options
- In Settings, open **Developer options**

### 2.2 Enable USB Debugging
- Find the option called **USB debugging**
- **Turn it ON** (toggle the switch)
- You might see a warning message - tap **OK** or **Allow**

### 2.3 (Xiaomi Only) Additional Settings
On Xiaomi phones, you may also need to enable:
- **Install via USB** - Turn this ON
- **USB debugging (Security settings)** - Turn this ON (if available)

---

## Step 3: Connect Your Phone to Computer

### 3.1 Connect via USB
- Use a USB cable to connect your phone to your computer
- Make sure it's a data cable (not just a charging cable)

### 3.2 Allow USB Debugging on Phone
- When you connect, your phone will show a popup: **"Allow USB debugging?"**
- Check the box **"Always allow from this computer"** (optional but recommended)
- Tap **Allow** or **OK**

### 3.3 Verify Connection
- Open Command Prompt or PowerShell on your computer
- Type: `adb devices`
- You should see your device listed (something like: `emulator-5554 device` or a long ID)
- If you see "unauthorized", check your phone for the USB debugging popup again

---

## Step 4: Build the Debug APK

An APK is the installation file for Android apps. We'll build a debug version (for testing).

### 4.1 Open Terminal/Command Prompt
- Navigate to your project folder:
  ```bash
  cd D:\CODE\shopping-app
  ```

### 4.2 Check Your Phone is Connected
- Type: `flutter devices`
- You should see your phone listed (not just emulators)
- If you don't see it, go back to Step 3

### 4.3 Build the APK
- Type this command:
  ```bash
  flutter build apk --debug
  ```
- Wait for the build to complete (this takes 2-5 minutes)
- You'll see "Built build\app\outputs\flutter-apk\app-debug.apk" when done

---

## Step 5: Install APK on Your Phone

There are two ways to install the APK:

### Method 1: Install via ADB (Recommended)

#### 5.1 Install Using Command
- While your phone is still connected, type:
  ```bash
  adb install build\app\outputs\flutter-apk\app-debug.apk
  ```
- Wait for "Success" message
- The app should now appear on your phone!

### Method 2: Install Manually

#### 5.1 Copy APK to Phone
- Find the APK file: `D:\CODE\shopping-app\build\app\outputs\flutter-apk\app-debug.apk`
- Copy this file to your phone (via USB, email, or cloud storage)

#### 5.2 Enable Unknown Sources (First Time Only)
- On your phone, go to **Settings** → **Security** (or **Privacy**)
- Find **Install unknown apps** or **Unknown sources**
- Select the app you'll use to install (Files, Email, etc.)
- **Turn ON** "Allow from this source"

#### 5.3 Install the APK
- Open the **Files** app (or wherever you saved the APK)
- Find `app-debug.apk`
- Tap on it
- Tap **Install**
- Wait for installation to complete
- Tap **Open** to launch the app

---

## Step 6: Launch the App

### 6.1 Find the App
- Look for **"Shopping List"** app icon in your app drawer
- Tap to open it

### 6.2 Grant Permissions (First Launch)
- The app may ask for permissions:
  - **Microphone** - For voice input (tap Allow)
  - **Notifications** - For scheduled reminders (tap Allow)
- Grant all requested permissions

---

## Troubleshooting

### Problem: "USB debugging" option is grayed out
**Solution:** Make sure you enabled Developer mode first (Step 1)

### Problem: Computer doesn't recognize phone
**Solution:**
- Try a different USB cable
- Try a different USB port on your computer
- On your phone, change USB connection mode to "File Transfer" or "MTP"

### Problem: "Device unauthorized" in `adb devices`
**Solution:**
- Check your phone for the USB debugging popup
- Tap "Allow" and check "Always allow from this computer"

### Problem: "Install blocked" when installing APK
**Solution:**
- Go to Settings → Security → Install unknown apps
- Enable installation for the app you're using (Files, Chrome, etc.)

### Problem: App crashes on launch
**Solution:**
- Make sure you granted all permissions
- Try uninstalling and reinstalling the app
- Check that your phone's Android version is 5.0 (API 21) or higher

### Problem: Can't find the APK file
**Solution:**
- The file is located at: `D:\CODE\shopping-app\build\app\outputs\flutter-apk\app-debug.apk`
- Make sure the build completed successfully
- Try building again: `flutter build apk --debug`

---

## Updating the App

When you make changes to the app:

1. **Rebuild the APK:**
   ```bash
   flutter build apk --debug
   ```

2. **Reinstall (this will replace the old version):**
   ```bash
   adb install -r build\app\outputs\flutter-apk\app-debug.apk
   ```
   (The `-r` flag means "replace existing app")

---

## Additional Tips

- **Keep USB debugging enabled** - You'll need it every time you want to install updates
- **Use the same computer** - If you checked "Always allow", you won't see the popup again
- **Debug APK vs Release APK** - Debug APK is larger but easier to install. Release APK is optimized but requires signing for distribution
- **Uninstall old version first** - If you have issues, uninstall the app from Settings → Apps before reinstalling

---

## Success!

If you see the Shopping List app running on your phone, congratulations! You've successfully installed it.

You can now:
- Create shopping lists
- Add items with voice input
- Schedule lists for future dates
- View statistics and insights
- Use all the app's features!

Enjoy your new shopping list app! 🛒
