@echo off
REM Seagate Drive Unlock Batch Script
REM This script uses Seagate's sed_cli tool to unlock Self-Encrypting Drives (SEDs)

setlocal enabledelayedexpansion

REM Configuration
set SED_CLI_PATH=sed_cli.exe
set LOG_FILE=seagate_unlock.log

REM Check command line arguments
if "%1"=="--help" goto :show_help
if "%1"=="-h" goto :show_help
if "%1"=="--list" goto :list_drives
if "%1"=="-l" goto :list_drives

REM Check if sed_cli is available
%SED_CLI_PATH% --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: sed_cli.exe not found or not accessible.
    echo Please ensure Seagate's TCGstoreAPI tools are installed and sed_cli.exe is in your PATH.
    exit /b 1
)

REM Get drive path and password
if "%1"=="" (
    echo === Interactive Seagate Drive Unlock ===
    echo.
    echo Scanning for available drives...
    %SED_CLI_PATH% --scan
    echo.
    set /p DRIVE_PATH="Enter the drive path (e.g., \\.\PhysicalDrive1): "
    set /p PASSWORD="Enter the drive password: "
) else (
    set DRIVE_PATH=%1
    set PASSWORD=%2
)

if "!DRIVE_PATH!"=="" (
    echo ERROR: Drive path is required.
    goto :show_help
)

if "!PASSWORD!"=="" (
    echo ERROR: Password is required.
    goto :show_help
)

REM Log the start
call :write_log "=== Seagate Drive Unlock Script Started ==="
call :write_log "Attempting to unlock drive: !DRIVE_PATH!"

REM Check drive status
echo Checking drive status...
%SED_CLI_PATH% --device "!DRIVE_PATH!" --query 2>&1

REM Attempt to unlock
echo Attempting to unlock drive...
%SED_CLI_PATH% --device "!DRIVE_PATH!" --unlock --password "!PASSWORD!" 2>&1

if errorlevel 1 (
    echo FAILED: Could not unlock the drive.
    echo Please check:
    echo 1. The drive path is correct
    echo 2. The password is correct
    echo 3. The drive is properly connected
    echo 4. You have administrator privileges
    call :write_log "ERROR: Failed to unlock drive"
    exit /b 1
) else (
    echo SUCCESS: Drive unlocked successfully!
    echo.
    echo Verifying unlock status...
    timeout /t 2 /nobreak >nul
    %SED_CLI_PATH% --device "!DRIVE_PATH!" --query 2>&1
    echo.
    echo Drive is now accessible. You can use the drive normally.
    call :write_log "SUCCESS: Drive unlocked successfully"
)

call :write_log "=== Script execution completed ==="
goto :eof

:show_help
echo Seagate Drive Unlock Script
echo.
echo Usage:
echo     %0 [drive_path] [password]
echo     %0 --interactive
echo     %0 --list
echo     %0 --help
echo.
echo Examples:
echo     %0 "\\.\PhysicalDrive1" "MyPassword123"
echo     %0 --list
echo     %0 --help
goto :eof

:list_drives
echo Scanning for Seagate Self-Encrypting Drives...
%SED_CLI_PATH% --scan 2>&1
goto :eof

:write_log
set timestamp=%date% %time%
echo [%timestamp%] %~1 >> %LOG_FILE%
goto :eof
