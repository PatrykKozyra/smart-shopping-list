# Android Setup Instructions

## Install Command Line Tools

1. **Download Command Line Tools:**
   - Go to: https://developer.android.com/studio#command-line-tools-only
   - Download "Command line tools only" for Windows
   - Extract the zip file

2. **Install cmdline-tools:**
   - Create folder: `D:\AndroidSDK\cmdline-tools`
   - Inside that, create: `D:\AndroidSDK\cmdline-tools\latest`
   - Extract the downloaded tools into `D:\AndroidSDK\cmdline-tools\latest`

3. **Accept Android Licenses:**
   ```bash
   flutter doctor --android-licenses
   ```
   (Press 'y' for each license)

## Create Android Emulator

1. **Open Android Studio:**
   - Launch Android Studio from `D:\Android\Android Studio`

2. **Open Device Manager:**
   - Tools → Device Manager
   - Or: More Actions → Virtual Device Manager

3. **Create Virtual Device:**
   - Click "Create Device"
   - Select a phone (e.g., Pixel 5)
   - Click "Next"

4. **Download System Image:**
   - Select a system image (e.g., Android 13 - API 33)
   - Click "Download" if needed
   - Wait for download to complete
   - Click "Next"

5. **Finish Setup:**
   - Click "Finish"
   - Your emulator will appear in the list

6. **Start Emulator:**
   - Click the Play button (▶️) next to your emulator
   - Wait for it to boot (first time takes a few minutes)

## Run Your App

Once emulator is running:

```bash
flutter devices
```

You should see your Android emulator listed. Then:

```bash
flutter run
```
