# Seagate SED Auto-Unlock Service

This example shows how to create a Windows service or startup script that automatically unlocks Seagate drives when they're connected.

## Windows Service Example

### Create Auto-Unlock Service Script

```powershell
# SeagateAutoUnlock.ps1 - Service script
param(
    [Parameter(Mandatory=$false)]
    [string]$Action = "run"
)

# Configuration
$ServiceName = "SeagateAutoUnlock"
$ServicePath = "C:\SeagateService"
$LogFile = "$ServicePath\service.log"
$ConfigFile = "$ServicePath\config.json"

function Write-ServiceLog {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $LogFile -Value "[$timestamp] $Message"
}

function Install-Service {
    Write-Host "Installing Seagate Auto-Unlock Service..."
    
    # Create service directory
    New-Item -Path $ServicePath -ItemType Directory -Force
    
    # Copy script to service directory
    Copy-Item $PSCommandPath "$ServicePath\SeagateAutoUnlock.ps1" -Force
    
    # Create NSSM service (requires NSSM to be installed)
    nssm install $ServiceName powershell.exe
    nssm set $ServiceName Arguments "-ExecutionPolicy Bypass -File `"$ServicePath\SeagateAutoUnlock.ps1`""
    nssm set $ServiceName Description "Automatically unlocks Seagate Self-Encrypting Drives"
    nssm set $ServiceName Start SERVICE_AUTO_START
    
    Write-Host "Service installed. Use 'Start-Service $ServiceName' to start."
}

function Remove-Service {
    Write-Host "Removing Seagate Auto-Unlock Service..."
    Stop-Service $ServiceName -ErrorAction SilentlyContinue
    nssm remove $ServiceName confirm
    Write-Host "Service removed."
}

function Start-AutoUnlockMonitor {
    Write-ServiceLog "Auto-unlock service started"
    
    # Load configuration
    if (Test-Path $ConfigFile) {
        $config = Get-Content $ConfigFile | ConvertFrom-Json
    } else {
        Write-ServiceLog "No configuration file found at $ConfigFile"
        return
    }
    
    while ($true) {
        try {
            # Scan for new Seagate drives
            $drives = & sed_cli --scan 2>$null
            
            foreach ($drive in $drives) {
                # Check if drive is locked
                $status = & sed_cli --device $drive --query 2>$null
                
                if ($status -match "locked") {
                    Write-ServiceLog "Found locked drive: $drive"
                    
                    # Try to unlock with configured password
                    if ($config.drives.$drive) {
                        $password = $config.drives.$drive
                        Write-ServiceLog "Attempting to unlock $drive"
                        
                        $result = & sed_cli --device $drive --unlock --password $password 2>&1
                        
                        if ($LASTEXITCODE -eq 0) {
                            Write-ServiceLog "Successfully unlocked $drive"
                        } else {
                            Write-ServiceLog "Failed to unlock $drive : $result"
                        }
                    } else {
                        Write-ServiceLog "No password configured for $drive"
                    }
                }
            }
        }
        catch {
            Write-ServiceLog "Error in monitoring loop: $_"
        }
        
        # Wait 30 seconds before next check
        Start-Sleep -Seconds 30
    }
}

# Main execution
switch ($Action) {
    "install" { Install-Service }
    "remove" { Remove-Service }
    "run" { Start-AutoUnlockMonitor }
    default { 
        Write-Host "Usage: SeagateAutoUnlock.ps1 -Action [install|remove|run]"
    }
}
```

### Configuration File Example

```json
{
    "drives": {
        "\\\\.\\PhysicalDrive1": "Password123",
        "\\\\.\\PhysicalDrive2": "AnotherPassword"
    },
    "logLevel": "info",
    "checkInterval": 30
}
```

## Startup Script (Simpler Alternative)

### Windows Startup Script

```powershell
# startup_unlock.ps1 - Add to Windows startup folder
# Location: C:\Users\[Username]\AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup

$LogFile = "$env:USERPROFILE\Desktop\seagate_startup.log"

function Write-Log {
    param([string]$Message)
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $LogFile -Value "[$timestamp] $Message"
}

Write-Log "Startup unlock script started"

# Wait for system to fully boot
Start-Sleep -Seconds 30

# Configuration - Update these for your drives
$DriveConfigs = @(
    @{ Path = "\\.\PhysicalDrive1"; Password = "YourPassword1" },
    @{ Path = "\\.\PhysicalDrive2"; Password = "YourPassword2" }
)

foreach ($config in $DriveConfigs) {
    try {
        Write-Log "Checking drive: $($config.Path)"
        
        # Check if drive exists and is locked
        $status = & sed_cli --device $config.Path --query 2>&1
        
        if ($status -match "locked") {
            Write-Log "Drive $($config.Path) is locked, attempting unlock"
            
            $result = & sed_cli --device $config.Path --unlock --password $config.Password 2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Log "Successfully unlocked $($config.Path)"
            } else {
                Write-Log "Failed to unlock $($config.Path): $result"
            }
        } else {
            Write-Log "Drive $($config.Path) is already unlocked or not found"
        }
    }
    catch {
        Write-Log "Error processing $($config.Path): $_"
    }
}

Write-Log "Startup unlock script completed"
```

## Linux Systemd Service

### Service File

```ini
# /etc/systemd/system/seagate-auto-unlock.service
[Unit]
Description=Seagate SED Auto Unlock Service
After=multi-user.target

[Service]
Type=simple
ExecStart=/usr/local/bin/seagate-auto-unlock.sh
Restart=always
RestartSec=30
User=root

[Install]
WantedBy=multi-user.target
```

### Service Script

```bash
#!/bin/bash
# /usr/local/bin/seagate-auto-unlock.sh

LOG_FILE="/var/log/seagate-auto-unlock.log"
CONFIG_FILE="/etc/seagate-unlock.conf"

write_log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

write_log "Seagate auto-unlock service started"

# Load configuration
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    write_log "Configuration file not found: $CONFIG_FILE"
    exit 1
fi

while true; do
    # Scan for drives
    drives=$(sed_cli --scan 2>/dev/null)
    
    for drive in $drives; do
        # Check if drive is in our config
        eval "password=\$PASSWORD_$drive"
        
        if [ -n "$password" ]; then
            # Check if locked
            status=$(sed_cli --device "$drive" --query 2>/dev/null)
            
            if echo "$status" | grep -q "locked"; then
                write_log "Unlocking drive: $drive"
                
                if sed_cli --device "$drive" --unlock --password "$password" 2>/dev/null; then
                    write_log "Successfully unlocked: $drive"
                else
                    write_log "Failed to unlock: $drive"
                fi
            fi
        fi
    done
    
    sleep 30
done
```

### Configuration File

```bash
# /etc/seagate-unlock.conf
PASSWORD_/dev/sdb="Password123"
PASSWORD_/dev/sdc="AnotherPassword"
```

## USB Event-Triggered Unlock (Linux)

### Udev Rule

```bash
# /etc/udev/rules.d/99-seagate-auto-unlock.rules
# Trigger when USB storage device is added
ACTION=="add", SUBSYSTEM=="block", KERNEL=="sd[a-z]", RUN+="/usr/local/bin/check-and-unlock-seagate.sh %k"
```

### Event Handler Script

```bash
#!/bin/bash
# /usr/local/bin/check-and-unlock-seagate.sh

DEVICE="/dev/$1"
LOG_FILE="/var/log/seagate-usb-unlock.log"

write_log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

write_log "USB device detected: $DEVICE"

# Wait for device to be ready
sleep 5

# Check if it's a Seagate SED
if sed_cli --device "$DEVICE" --query 2>/dev/null | grep -q "Seagate"; then
    write_log "Seagate SED detected: $DEVICE"
    
    # Load password (you could use a config file or keyring)
    PASSWORD="YourPassword"
    
    # Try to unlock
    if sed_cli --device "$DEVICE" --unlock --password "$PASSWORD" 2>/dev/null; then
        write_log "Successfully unlocked: $DEVICE"
    else
        write_log "Failed to unlock: $DEVICE"
    fi
else
    write_log "Not a Seagate SED: $DEVICE"
fi
```

## Security Considerations

### Password Storage Options

1. **Environment Variables**:
```powershell
# Store in environment variable
[Environment]::SetEnvironmentVariable("SED_PASSWORD", "YourPassword", "Machine")
```

2. **Windows Credential Manager**:
```powershell
# Store password securely
$cred = Get-Credential
$cred.Password | ConvertFrom-SecureString | Set-Content "C:\secure\password.txt"

# Retrieve password
$securePassword = Get-Content "C:\secure\password.txt" | ConvertTo-SecureString
$password = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($securePassword)
)
```

3. **Linux Keyring**:
```bash
# Store in keyring
echo "YourPassword" | secret-tool store --label="Seagate SED" service seagate username drive1

# Retrieve from keyring
password=$(secret-tool lookup service seagate username drive1)
```

## Installation Instructions

### Windows Service Installation

1. Install NSSM (Non-Sucking Service Manager)
2. Copy scripts to service directory
3. Run: `.\SeagateAutoUnlock.ps1 -Action install`
4. Configure passwords in config.json
5. Start service: `Start-Service SeagateAutoUnlock`

### Linux Service Installation

1. Copy scripts to appropriate locations
2. Set permissions: `chmod +x /usr/local/bin/seagate-auto-unlock.sh`
3. Enable service: `systemctl enable seagate-auto-unlock.service`
4. Start service: `systemctl start seagate-auto-unlock.service`

## Monitoring and Logs

Check service logs regularly:

```bash
# Windows
Get-Content C:\SeagateService\service.log -Tail 20

# Linux
journalctl -u seagate-auto-unlock.service -f
```
