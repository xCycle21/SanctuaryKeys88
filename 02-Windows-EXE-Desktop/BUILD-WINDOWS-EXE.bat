@echo off
setlocal enabledelayedexpansion
echo ======================================================
echo   Sanctuary Keys 88 - Building Windows .EXE Package
echo ======================================================

where npm >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js / npm is not installed or not in PATH.
  pause
  exit /b 1
)

echo [1/3] Installing dependencies cleanly...
call npm install --no-fund --no-audit
if errorlevel 1 (
  echo [ERROR] npm install failed.
  pause
  exit /b 1
)

echo [2/3] Auditing production runtime dependencies (shipped in .exe)...
call npm audit --omit=dev --audit-level=moderate
if errorlevel 1 (
  echo [ERROR] Production runtime dependency vulnerability detected! Aborting build.
  pause
  exit /b 1
)
echo [OK] 0 production runtime vulnerabilities.

echo [3/3] Packaging Windows NSIS installer and portable .EXE...
call npm run dist:win
if errorlevel 1 (
  echo [ERROR] Electron build failed.
  pause
  exit /b 1
)

echo.
echo [SUCCESS] Build complete! Check the "dist" folder for your .exe installer and portable .exe.
pause
