@echo off
REM Batch script to unprotect the Windows hosts file using icacls
REM This restores normal permissions so you can edit it

echo ================================================
echo Unprotecting Windows Hosts File
echo ================================================
echo.

REM Check for administrator privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo ERROR: This script requires Administrator privileges.
    echo Please right-click and select "Run as Administrator"
    pause
    exit /b 1
)

set HOSTS_FILE=C:\Windows\System32\drivers\etc\hosts

echo Target file: %HOSTS_FILE%
echo.

REM Step 1: Remove any DENY permissions first (critical!)
echo Step 1: Removing DENY permissions...
icacls "%HOSTS_FILE%" /remove:d "Everyone"

REM Step 2: Remove all custom permissions
echo Step 2: Removing all custom permissions...
icacls "%HOSTS_FILE%" /reset

REM Step 3: Re-enable inheritance from parent folder (restores Windows defaults)
echo Step 3: Restoring inheritance from parent folder...
icacls "%HOSTS_FILE%" /inheritance:e

REM Step 4: Ensure Administrators have Full Control (Windows default)
echo Step 4: Ensuring Administrators have FULL CONTROL...
icacls "%HOSTS_FILE%" /grant "Administrators:(F)"

REM Step 5: Ensure SYSTEM has Full Control (Windows default)
echo Step 5: Ensuring SYSTEM has FULL CONTROL...
icacls "%HOSTS_FILE%" /grant "SYSTEM:(F)"

echo.
echo ================================================
echo SUCCESS: Hosts file is now UNPROTECTED!
echo ================================================
echo.
echo Current permissions:
icacls "%HOSTS_FILE%"
echo.
echo You can now edit the hosts file normally.
echo Remember to run protect-hosts-with-icacls.bat after editing!
echo.
pause
