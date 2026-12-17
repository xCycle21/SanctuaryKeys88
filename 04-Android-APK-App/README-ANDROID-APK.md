# Sanctuary Keys 88 v7.1.0 — Android `.APK` Builder

Builds an installable Android `.apk` (Capacitor 9.2.0) with full WebMIDI USB-OTG support, low-latency audio, 165 offline English & Tagalog worship songs, Master Mixer, and live DAW FX Input mode.

## Option 1: Build `.APK` in the Cloud via GitHub Actions (No Android Studio Needed)
1. Push the root folder (or this `04-Android-APK-App/` folder) to GitHub.
2. Run **Build Sanctuary Keys 88 Android APK (v7.1.0)** (or **Build All Platforms** at repo root).
3. Download **`SanctuaryKeys88-v7.1.0-Android-APK`** from **Artifacts**, transfer `SanctuaryKeys88-v7.1.0-Android.apk` to your Android phone/tablet, and tap to install.

## Option 2: Build `.APK` Locally on Windows
1. Install **Node.js 22+**, **JDK 21**, and **Android Studio** (with Android SDK configured in `ANDROID_HOME`).
2. Double-click **`BUILD-ANDROID-APK.bat`**.
3. Your installable APK is saved to `dist\SanctuaryKeys88-v7.1.0-Android.apk`.
