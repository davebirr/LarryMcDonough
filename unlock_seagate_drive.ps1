# Seagate Drive Unlock Script
# This script uses Seagate's sed_cli tool to unlock Self-Encrypting Drives (SEDs)

param(
    [Parameter(Mandatory=$false)]
    [string]$DrivePath = "",
    
    [Parameter(Mandatory=$false)]
    [string]$Password = "",
    
    [Parameter(Mandatory=$false)]
    [switch]$Interactive,
    
    [Parameter(Mandatory=$false)]
    [switch]$ListDrives,
    
    [Parameter(Mandatory=$false)]
    [switch]$Help
)

# Configuration
$SED_CLI_PATH = "sed_cli.exe"  # Adjust path if sed_cli is not in PATH
$LOG_FILE = "seagate_unlock.log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logEntry = "[$timestamp] $Message"
    Write-Host $logEntry
    Add-Content -Path $LOG_FILE -Value $logEntry
}

function Show-Help {
    Write-Host @"
Seagate Drive Unlock Script

Usage:
    .\unlock_seagate_drive.ps1 -DrivePath <path> -Password <password>
    .\unlock_seagate_drive.ps1 -Interactive
    .\unlock_seagate_drive.ps1 -ListDrives
    .\unlock_seagate_drive.ps1 -Help

Parameters:
    -DrivePath    : Physical drive path (e.g., \\.\PhysicalDrive1)
    -Password     : Drive unlock password
    -Interactive  : Run in interactive mode with prompts
    -ListDrives   : List available Seagate drives
    -Help         : Show this help message

Examples:
    .\unlock_seagate_drive.ps1 -DrivePath "\\.\PhysicalDrive1" -Password "MyPassword123"
    .\unlock_seagate_drive.ps1 -Interactive
    .\unlock_seagate_drive.ps1 -ListDrives
"@
}

function Test-SEDCLIAvailable {
    try {
        $result = & $SED_CLI_PATH --version 2>$null
        return $true
    }
    catch {
        Write-Host "ERROR: sed_cli.exe not found or not accessible." -ForegroundColor Red
        Write-Host "Please ensure Seagate's TCGstoreAPI tools are installed and sed_cli.exe is in your PATH." -ForegroundColor Yellow
        return $false
    }
}

function Get-SeagateDrives {
    Write-Log "Scanning for Seagate drives..."
    try {
        # List all drives using sed_cli
        $drives = & $SED_CLI_PATH --scan 2>$null
        return $drives
    }
    catch {
        Write-Log "ERROR: Failed to scan for drives"
        return $null
    }
}

function Show-AvailableDrives {
    Write-Host "Scanning for Seagate Self-Encrypting Drives..." -ForegroundColor Cyan
    $drives = Get-SeagateDrives
    
    if ($drives) {
        Write-Host "`nAvailable Seagate drives:" -ForegroundColor Green
        $drives | ForEach-Object { Write-Host "  $_" }
    }
    else {
        Write-Host "No Seagate drives found or unable to scan." -ForegroundColor Yellow
    }
}

function Unlock-Drive {
    param(
        [string]$Drive,
        [string]$Pass
    )
    
    Write-Log "Attempting to unlock drive: $Drive"
    
    try {
        # Unlock the drive using sed_cli
        $result = & $SED_CLI_PATH --device $Drive --unlock --password $Pass 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Log "SUCCESS: Drive $Drive unlocked successfully"
            Write-Host "Drive unlocked successfully!" -ForegroundColor Green
            return $true
        }
        else {
            Write-Log "ERROR: Failed to unlock drive. Exit code: $LASTEXITCODE"
            Write-Log "Output: $result"
            Write-Host "Failed to unlock drive. Check the password and try again." -ForegroundColor Red
            return $false
        }
    }
    catch {
        Write-Log "ERROR: Exception occurred while unlocking drive: $_"
        Write-Host "An error occurred: $_" -ForegroundColor Red
        return $false
    }
}

function Get-DriveStatus {
    param([string]$Drive)
    
    try {
        $status = & $SED_CLI_PATH --device $Drive --query 2>&1
        Write-Log "Drive status for $Drive : $status"
        return $status
    }
    catch {
        Write-Log "ERROR: Could not query drive status for $Drive"
        return $null
    }
}

# Main script execution
if ($Help) {
    Show-Help
    exit 0
}

if (-not (Test-SEDCLIAvailable)) {
    exit 1
}

if ($ListDrives) {
    Show-AvailableDrives
    exit 0
}

Write-Log "=== Seagate Drive Unlock Script Started ==="

if ($Interactive) {
    Write-Host "=== Interactive Seagate Drive Unlock ===" -ForegroundColor Cyan
    
    # Show available drives
    Show-AvailableDrives
    
    # Get drive path from user
    do {
        $DrivePath = Read-Host "`nEnter the drive path (e.g., \\.\PhysicalDrive1)"
    } while ([string]::IsNullOrWhiteSpace($DrivePath))
    
    # Get password from user (secure)
    $SecurePassword = Read-Host "Enter the drive password" -AsSecureString
    $Password = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword))
}

if ([string]::IsNullOrWhiteSpace($DrivePath) -or [string]::IsNullOrWhiteSpace($Password)) {
    Write-Host "ERROR: Drive path and password are required." -ForegroundColor Red
    Show-Help
    exit 1
}

# Check drive status before unlocking
Write-Host "`nChecking drive status..." -ForegroundColor Yellow
$status = Get-DriveStatus -Drive $DrivePath

# Attempt to unlock the drive
$success = Unlock-Drive -Drive $DrivePath -Pass $Password

if ($success) {
    # Verify the unlock was successful
    Write-Host "`nVerifying unlock status..." -ForegroundColor Yellow
    Start-Sleep -Seconds 2
    $newStatus = Get-DriveStatus -Drive $DrivePath
    
    Write-Host "`nDrive is now accessible. You can use the drive normally." -ForegroundColor Green
}
else {
    Write-Host "`nUnlock failed. Please check:" -ForegroundColor Red
    Write-Host "1. The drive path is correct" -ForegroundColor Yellow
    Write-Host "2. The password is correct" -ForegroundColor Yellow
    Write-Host "3. The drive is properly connected" -ForegroundColor Yellow
    Write-Host "4. You have administrator privileges" -ForegroundColor Yellow
}

Write-Log "=== Script execution completed ==="
