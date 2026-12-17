@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

REM ============================================================================
REM   EDIT ONLY THE LINE BELOW WITH YOUR GITHUB REPOSITORY URL (.git)
REM   Example: set "GIT_REPO_URL=https://github.com/xCycle21/SanctuaryKeys88.git"
REM ============================================================================
set "GIT_REPO_URL=https://github.com/xCycle21/SanctuaryKeys88.git"
set "RELEASE_TAG=v6.0.7"
REM ============================================================================

echo ============================================================================
echo   Sanctuary Keys 88 %RELEASE_TAG% - Replace Remote GitHub Repo & Push
echo   Target Repo: %GIT_REPO_URL%
echo ============================================================================

where git >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Git is not installed or not in PATH. Install Git for Windows first.
  pause
  exit /b 1
)

echo.
echo [WARNING] This will replace all existing files on the remote branch with
echo           this clean %RELEASE_TAG% workspace and force-push to origin/main.
echo.
set /p "CONFIRM=Type REPLACE and press Enter to continue (or anything else to cancel): "
if /i not "%CONFIRM%"=="REPLACE" (
  echo Cancelled. No changes pushed.
  pause
  exit /b 0
)

echo [1/5] Preparing clean local Git repository...
if exist ".git" (
  rmdir /s /q ".git"
)
git init
git branch -M main

echo [2/5] Staging all %RELEASE_TAG% files...
git add -A

echo [3/5] Creating clean %RELEASE_TAG% commit...
git commit -m "Release Sanctuary Keys 88 %RELEASE_TAG%"
if errorlevel 1 (
  echo [ERROR] git commit failed. Check git user.name and user.email configuration.
  pause
  exit /b 1
)

echo [4/5] Linking remote origin...
git remote add origin "%GIT_REPO_URL%"

echo [5/5] Force-pushing clean %RELEASE_TAG% snapshot to origin/main...
git push --force-with-lease origin main
if errorlevel 1 (
  echo [WARN] --force-with-lease rejected; trying --force origin main...
  git push --force origin main
  if errorlevel 1 (
    echo [ERROR] Git push failed. Check your GitHub login / Personal Access Token.
    pause
    exit /b 1
  )
)

echo.
echo [SUCCESS] Pushed %RELEASE_TAG% cleanly to %GIT_REPO_URL% (main).
echo Open your GitHub repository Actions tab to watch the %RELEASE_TAG% build and auto-release!
pause
