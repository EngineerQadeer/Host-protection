@echo off
REM Batch script to protect the Windows hosts file using icacls
REM This prevents any modifications, even by administrators

echo ================================================
echo Protecting Windows Hosts File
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

REM Remove all existing permissions
echo Step 1: Removing all existing permissions...
icacls "%HOSTS_FILE%" /inheritance:r

REM Add Read-only permissions for SYSTEM
echo Step 2: Adding READ permissions for SYSTEM...
icacls "%HOSTS_FILE%" /grant "SYSTEM:(R)"

REM Add Read-only permissions for Administrators
echo Step 3: Adding READ permissions for Administrators...
icacls "%HOSTS_FILE%" /grant "Administrators:(R)"

REM Add Read-only permissions for Users
echo Step 4: Adding READ permissions for Users...
icacls "%HOSTS_FILE%" /grant "Users:(R)"

REM CRITICAL: Deny write permissions to Everyone
echo Step 5: DENYING WRITE permissions to Everyone...
icacls "%HOSTS_FILE%" /deny "Everyone:(W,D,WDAC,WO)"

echo.
echo ================================================
echo SUCCESS: Hosts file is now PROTECTED!
echo ================================================
echo.
echo Current permissions:
icacls "%HOSTS_FILE%"
echo.
echo The hosts file is now READ-ONLY for everyone.
echo Even administrators cannot modify it.
echo.
echo To edit the file, run: unprotect-hosts-with-icacls.bat
echo.
pause
