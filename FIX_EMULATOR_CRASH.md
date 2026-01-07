# Fix Emulator Crash - "The emulator process has terminated"

## Solution 1: Enable Windows Hypervisor Platform (Most Common Fix)

1. **Open Windows Features:**
   - Press `Win + R`
   - Type: `appwiz.cpl`
   - Press Enter
   - Click "Turn Windows features on or off" (left sidebar)

2. **Enable Required Features:**
   - Check ✅ **"Windows Hypervisor Platform"**
   - Check ✅ **"Virtual Machine Platform"** (if available)
   - Click OK
   - Restart your computer when prompted

3. **After restart, try launching the emulator again**

## Solution 2: Use a Different System Image (Android 13/14 instead of 16)

The Pixel 9 emulator is using Android 16 (Baklava) which might be too new/unstable.

1. **In Android Studio Device Manager:**
   - Delete the current "Pixel 9" emulator (right-click → Delete)
   - Click "New Device"
   - Select "Pixel 9" (or any Pixel)
   - Click "Next"
   - **Choose Android 13 (API 33) or Android 14 (API 34)** instead of 16
   - Download if needed
   - Click "Next" → "Finish"

2. **Try launching the new emulator**

## Solution 3: Check Virtualization in BIOS

1. **Restart your computer**
2. **Enter BIOS/UEFI** (usually F2, F10, F12, or Del during boot)
3. **Find Virtualization settings** (might be under "Advanced" or "CPU Configuration")
4. **Enable:**
   - Intel VT-x (Intel processors)
   - AMD-V (AMD processors)
5. **Save and exit BIOS**

## Solution 4: Try a Simpler Emulator

1. **Create a new emulator:**
   - Device Manager → New Device
   - Select **"Medium Phone"** (simpler, more stable)
   - Choose **Android 13 (API 33)**
   - Finish setup
   - Try launching it

## Solution 5: Check System Resources

Make sure you have:
- At least 8GB RAM free
- At least 10GB free disk space
- Close other heavy applications

## Solution 6: Use Command Line to Check Emulator Logs

```bash
# Check emulator logs for errors
cd D:\AndroidSDK\emulator
.\emulator -list-avds
.\emulator -avd Pixel_9 -verbose
```

Look for error messages in the output.
