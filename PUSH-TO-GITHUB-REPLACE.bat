@echo off
setlocal enableextensions enabledelayedexpansion
cd /d "%~dp0"

REM ============================================================================
REM   EDIT ONLY THE LINE BELOW WITH YOUR GITHUB REPOSITORY URL (.git)
REM   Example: set "GIT_REPO_URL=https://github.com/xCycle21/SanctuaryKeys88.git"
REM ============================================================================
set "GIT_REPO_URL=https://github.com/xCycle21/SanctuaryKeys88.git"
REM ============================================================================

set "DRY_RUN=0"
set "AUTO_YES=0"
set "FORCE_REPLACE=0"

:parse_args
if "%~1"=="" goto :args_done
if /i "%~1"=="--dry-run" set "DRY_RUN=1"
if /i "%~1"=="--yes" set "AUTO_YES=1"
if /i "%~1"=="/y" set "AUTO_YES=1"
if /i "%~1"=="--force-replace" set "FORCE_REPLACE=1"
shift
goto :parse_args
:args_done

echo ============================================================================
echo   Sanctuary Keys 88 - Auto-Versioned GitHub Publish and Release
echo   Target Repo: %GIT_REPO_URL%
echo ============================================================================

where git >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Git is not installed or not in PATH. Install Git for Windows first.
  if "%DRY_RUN%"=="0" if "%AUTO_YES%"=="0" pause
  exit /b 1
)

where node >nul 2>nul
if errorlevel 1 (
  echo [ERROR] Node.js is not installed or not in PATH. Install Node.js LTS first.
  if "%DRY_RUN%"=="0" if "%AUTO_YES%"=="0" pause
  exit /b 1
)

echo.
echo [1/6] Checking Git repository, branch [main], and remote origin...
if not exist ".git" (
  git init
  git branch -M main
  git remote add origin "%GIT_REPO_URL%"
) else (
  set "CUR_BRANCH="
  for /f "usebackq delims=" %%b in (`git rev-parse --abbrev-ref HEAD 2^>nul`) do set "CUR_BRANCH=%%b"
  if "!CUR_BRANCH!"=="HEAD" (
    git checkout -B main
  ) else if /i not "!CUR_BRANCH!"=="main" (
    git branch -M main
  )
  git remote get-url origin >nul 2>nul
  if errorlevel 1 (
    git remote add origin "%GIT_REPO_URL%"
  ) else (
    git remote set-url origin "%GIT_REPO_URL%"
  )
)

git fetch origin --tags --prune >nul 2>nul
if errorlevel 1 (
  echo [INFO] Remote tag fetch skipped or repository not yet populated; continuing with local metadata.
)

set "HAS_CHANGES=0"
for /f "usebackq delims=" %%s in (`git status --porcelain`) do set "HAS_CHANGES=1"

set "CUR_TAG="
set "CUR_BUILD="
for /f "usebackq delims=" %%i in (`node tools/bump-version.mjs --print`) do set "CUR_TAG=%%i"
for /f "usebackq delims=" %%i in (`node tools/bump-version.mjs --print-build`) do set "CUR_BUILD=%%i"
if "!CUR_TAG!"=="" goto :preflight_fail
if "!CUR_BUILD!"=="" goto :preflight_fail

echo.
echo [2/6] Confirming publish action before bumping build revision...
if "%DRY_RUN%"=="1" goto :resolve_version
if "%AUTO_YES%"=="1" goto :resolve_version

if "!HAS_CHANGES!"=="1" (
  echo       Pending changes detected. Publishing will auto-bump from !CUR_TAG! [build !CUR_BUILD!] to the next revision.
) else (
  echo       Working tree clean at !CUR_TAG! [build !CUR_BUILD!].
)
set "CONFIRM="
set /p "CONFIRM=Type Y and press Enter to publish to origin/main [or anything else to cancel]: "
if /i "!CONFIRM!"=="Y" goto :resolve_version
if /i "!CONFIRM!"=="YES" goto :resolve_version
if /i "!CONFIRM!"=="REPLACE" goto :resolve_version
echo Cancelled. No files changed, committed, or pushed.
pause
exit /b 0

:resolve_version
echo.
echo [3/6] Syncing and verifying build revision across all platforms...
if "%DRY_RUN%"=="1" (
  node tools/bump-version.mjs --sync
  if errorlevel 1 goto :preflight_fail
) else if "!HAS_CHANGES!"=="1" (
  echo       Incrementing revision and syncing all targets...
  node tools/bump-version.mjs --bump
  if errorlevel 1 goto :preflight_fail
) else (
  echo       Working tree clean - verifying synced version...
  node tools/bump-version.mjs --sync
  if errorlevel 1 goto :preflight_fail
)

set "RELEASE_TAG="
set "BUILD_NUM="
for /f "usebackq delims=" %%i in (`node tools/bump-version.mjs --print`) do set "RELEASE_TAG=%%i"
for /f "usebackq delims=" %%i in (`node tools/bump-version.mjs --print-build`) do set "BUILD_NUM=%%i"
if "!RELEASE_TAG!"=="" goto :preflight_fail
if "!BUILD_NUM!"=="" goto :preflight_fail
echo       Build version: !RELEASE_TAG! [build !BUILD_NUM!]

node tools/check-syntax.mjs 01-PWA-Web-App/index.html
if errorlevel 1 goto :preflight_fail

node tools/validate-workflows.mjs
if errorlevel 1 goto :preflight_fail

node tools/bump-version.mjs --check
if errorlevel 1 goto :preflight_fail

if "%DRY_RUN%"=="1" (
  echo.
  echo [DRY-RUN OK] All pre-flight checks passed for !RELEASE_TAG! [build !BUILD_NUM!].
  exit /b 0
)

echo.
echo [4/6] Staging and committing !RELEASE_TAG! [build !BUILD_NUM!]...
git add -A
git diff --cached --quiet
if errorlevel 1 (
  git commit -m "Release Sanctuary Keys 88 !RELEASE_TAG! [build !BUILD_NUM!]"
  if errorlevel 1 (
    echo [ERROR] git commit failed. Check git user.name and user.email configuration.
    if "%AUTO_YES%"=="0" pause
    exit /b 1
  )
) else (
  echo       No new diff to commit; pushing current HEAD cleanly.
)

echo.
echo [5/6] Pushing to %GIT_REPO_URL% [main]...
if "%FORCE_REPLACE%"=="1" goto :do_force_push

git push -u origin main
if not errorlevel 1 goto :push_ok

echo.
echo [WARN] Standard push was rejected because remote history differs.
if "%AUTO_YES%"=="1" (
  echo [ERROR] Re-run with --force-replace if you intend to replace remote history.
  exit /b 1
)
set "FORCE_CONFIRM="
set /p "FORCE_CONFIRM=Type REBASE to pull --rebase and push, FORCE to replace remote history, or Enter to abort: "
if /i "!FORCE_CONFIRM!"=="REBASE" goto :do_rebase_push
if /i "!FORCE_CONFIRM!"=="FORCE" goto :do_force_push
echo Aborted push. Your local commit is saved.
pause
exit /b 1

:do_rebase_push
git pull --rebase origin main
if errorlevel 1 (
  echo [ERROR] Rebase failed cleanly. Resolve conflicts or run: git rebase --abort
  pause
  exit /b 1
)
git push -u origin main
if errorlevel 1 (
  echo [ERROR] Push after rebase failed. Check your GitHub authentication.
  pause
  exit /b 1
)
goto :push_ok

:do_force_push
git push --force-with-lease -u origin main
if errorlevel 1 (
  git push --force -u origin main
  if errorlevel 1 (
    echo [ERROR] Git push failed. Check your GitHub authentication or Personal Access Token.
    if "%AUTO_YES%"=="0" pause
    exit /b 1
  )
)

:push_ok
echo.
echo [6/6] [SUCCESS] Published !RELEASE_TAG! [build !BUILD_NUM!] cleanly to %GIT_REPO_URL% [main].
echo       Actions:  https://github.com/xCycle21/SanctuaryKeys88/actions
echo       Releases: https://github.com/xCycle21/SanctuaryKeys88/releases
if "%AUTO_YES%"=="0" pause
exit /b 0

:preflight_fail
echo.
echo [ERROR] Pre-flight check failed. Nothing was pushed to GitHub.
if "%DRY_RUN%"=="0" if "%AUTO_YES%"=="0" pause
exit /b 1
