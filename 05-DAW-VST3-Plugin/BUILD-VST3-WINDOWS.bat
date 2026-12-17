@echo off
setlocal
echo ==================================================================
echo   Sanctuary Keys 88 FX v6.0.7 - Building Native Windows VST3 Plugin
echo ==================================================================

where cmake >nul 2>nul
if errorlevel 1 (
  echo [ERROR] CMake is not installed or not in PATH.
  echo Install CMake (https://cmake.org/download/) and Visual Studio Build Tools (C++ Desktop),
  echo OR push this folder to GitHub to build Sanctuary Keys 88 FX.vst3 in the cloud automatically!
  pause
  exit /b 1
)

echo [1/3] Configuring CMake and fetching JUCE 8.0.18-security...
cmake -B build -A x64 -DCMAKE_BUILD_TYPE=Release
if errorlevel 1 (
  echo [ERROR] CMake configure failed. Ensure Visual Studio C++ Desktop Development workload is installed.
  pause
  exit /b 1
)

echo [2/3] Compiling Sanctuary Keys 88 FX.vst3 (Release x64)...
cmake --build build --config Release --target SanctuaryKeys88FX_VST3 --parallel
if errorlevel 1 (
  echo [ERROR] Build failed.
  pause
  exit /b 1
)

echo [3/3] Installing VST3 to C:\Program Files\Common Files\VST3...
set "SRC=build\SanctuaryKeys88FX_artefacts\Release\VST3\Sanctuary Keys 88 FX.vst3"
set "DST=C:\Program Files\Common Files\VST3\Sanctuary Keys 88 FX.vst3"
if exist "%SRC%" (
  xcopy /E /I /Y "%SRC%" "%DST%" >nul 2>nul
  if errorlevel 1 (
    echo [NOTE] Built cleanly at: %SRC%
    echo Copy "Sanctuary Keys 88 FX.vst3" manually into C:\Program Files\Common Files\VST3\ (Admin required).
  ) else (
    echo [OK] Installed to %DST%
  )
)

echo.
echo [SUCCESS] Open Tracktion Waveform -> Settings -> Plugins -> Scanning & Sorting -> Scan for New Plugins!
pause
