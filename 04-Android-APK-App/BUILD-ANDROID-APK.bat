@echo off
setlocal
echo ==================================================================
echo   Sanctuary Keys 88 v6.0.9 - Building Android .APK (Windows)
echo ==================================================================

where npm >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js / npm not found. Install Node.js 22+ from https://nodejs.org
  pause
  exit /b 1
)

where java >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Java JDK 21 not found. Install Android Studio or JDK 21, OR push to GitHub Actions to build automatically!
  pause
  exit /b 1
)

echo [1/4] Installing Capacitor Android dependencies...
call npm install --no-fund --no-audit
if errorlevel 1 (
  echo [ERROR] npm install failed.
  pause
  exit /b 1
)

echo [2/4] Generating / syncing Android Studio Gradle project...
if not exist android (
  call npx cap add android
)
call npx cap sync android
if errorlevel 1 (
  echo [ERROR] Capacitor Android sync failed.
  pause
  exit /b 1
)

echo [3/4] Compiling installable Android APK (assembleDebug)...
pushd android
call gradlew.bat assembleDebug
if errorlevel 1 (
  popd
  echo [ERROR] Gradle APK build failed. Ensure Android SDK (ANDROID_HOME) and JDK 21 are installed.
  pause
  exit /b 1
)
popd

echo [4/4] Copying APK to output folder...
if not exist dist mkdir dist
copy /Y "android\app\build\outputs\apk\debug\app-debug.apk" "dist\SanctuaryKeys88-v6.0.9-Android.apk" >nul

echo.
echo [SUCCESS] Built: dist\SanctuaryKeys88-v6.0.9-Android.apk
echo Transfer this .apk file to your Android phone/tablet and tap to install!
pause
