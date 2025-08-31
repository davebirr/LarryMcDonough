# Seagate Self-Encrypting Drive (SED) Unlock Procedures

## Overview

This document provides comprehensive procedures for unlocking Seagate Self-Encrypting Drives (SEDs) using the TCGstoreAPI and sed_cli tools. The procedures include automated scripts and manual steps for various operating systems.

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Installation](#installation)
3. [Quick Start Guide](#quick-start-guide)
4. [Script Usage](#script-usage)
5. [Manual Commands](#manual-commands)
6. [Troubleshooting](#troubleshooting)
7. [Security Best Practices](#security-best-practices)
8. [FAQ](#faq)

## Prerequisites

### Software Requirements

- **SED Management Tools** (choose one):
  - **Seagate Secure** (current official tool)
  - **Sedutil/msed** (open source alternative)
  - **TCGstoreAPI** (legacy, if available)
- **Command-line utility**: `SeagateSecure.exe`, `msed.exe`, or `sed_cli.exe`
- **Administrator/Root privileges**: Required for direct drive access

### Hardware Requirements

- Seagate Self-Encrypting Drive (SED)
- SATA or USB connection to the host computer
- Compatible operating system (Windows, Linux, macOS)

### System Requirements for Large Drives (>2.2TB)

**Important**: If your SED is larger than 2.2TB, additional considerations apply:

#### **Modern Systems (2011+)**
- **UEFI BIOS**: Required for booting from drives >2.2TB
- **GPT Partitioning**: Supports drives larger than 2.2TB
- **64-bit Windows**: Windows 10/8/8.1/7/Vista 64-bit support GPT natively

#### **Legacy Systems (Pre-2011)**
- **Legacy BIOS/MBR**: Limited to 2.2TB partitions
- **Workaround**: May require special drivers (like DiscWizard)
- **Multiple Partitions**: Drive capacity above 2.2TB requires separate partition

#### **Operating System Compatibility**
- ✅ **Windows 10/11**: Full GPT support, UEFI boot capable
- ✅ **Windows 8/8.1/7**: GPT support, UEFI boot on compatible systems
- ✅ **Windows Vista 64-bit**: GPT support, UEFI boot on compatible systems
- ⚠️ **Windows XP**: No GPT support, sees 3TB drives as ~800GB
- ✅ **Linux/macOS**: Generally good support for large drives and GPT

### Supported Operating Systems

- Windows 10/11 (PowerShell 5.1 or later)
- Linux (bash shell)
- macOS (bash shell)

## Installation

### Windows Installation

1. **Download SED Management Tools**:

   **Option A - Seagate Secure (Recommended)**:
   ```powershell
   # Go to https://www.seagate.com/support/downloads/
   # Search for "Seagate Secure" or your drive model
   # Download and install
   ```

   **Option B - Sedutil (Open Source)**:
   ```powershell
   # Download from https://github.com/Drive-Trust-Alliance/sedutil
   # Extract msed for Windows to a folder (e.g., C:\msed\)
   ```

   **Option C - Legacy TCGstoreAPI** (if available):
   ```powershell
   # Check Seagate support for legacy downloads
   # Extract to a folder (e.g., C:\SeagateTools\)
   ```

2. **Add to PATH** (Optional):
   ```powershell
   $env:PATH += ";C:\SeagateTools\"
   # or for msed: $env:PATH += ";C:\msed\"
   [Environment]::SetEnvironmentVariable("PATH", $env:PATH, "Machine")
   ```

3. **Verify Installation**:
   ```powershell
   # Test the tool you installed:
   sed_cli.exe --version        # For legacy TCGstoreAPI
   msed.exe --version          # For sedutil
   SeagateSecure.exe --help    # For Seagate Secure
   ```

### Linux Installation

1. **Download and Extract**:
   ```bash
   # Download TCGstoreAPI from Seagate
   tar -xzf tcgstoreapi-linux.tar.gz
   sudo cp sed_cli /usr/local/bin/
   sudo chmod +x /usr/local/bin/sed_cli
   ```

2. **Verify Installation**:
   ```bash
   sed_cli --version
   ```

### macOS Installation

1. **Download and Install**:
   ```bash
   # Download TCGstoreAPI for macOS
   tar -xzf tcgstoreapi-macos.tar.gz
   sudo cp sed_cli /usr/local/bin/
   sudo chmod +x /usr/local/bin/sed_cli
   ```

2. **Verify Installation**:
   ```bash
   sed_cli --version
   ```

## Quick Start Guide

### For Windows Users

1. **Run PowerShell as Administrator**
2. **Navigate to script directory**:
   ```powershell
   cd "C:\path\to\scripts"
   ```
3. **Run the unlock script**:
   ```powershell
   .\unlock_seagate_drive.ps1 -Interactive
   ```

### For Linux/macOS Users

1. **Make script executable**:
   ```bash
   chmod +x unlock_seagate_drive.sh
   ```
2. **Run with sudo**:
   ```bash
   sudo ./unlock_seagate_drive.sh --interactive
   ```

## Script Usage

### PowerShell Script (Windows)

#### Basic Usage
```powershell
# Interactive mode (recommended for beginners)
.\unlock_seagate_drive.ps1 -Interactive

# Direct unlock
.\unlock_seagate_drive.ps1 -DrivePath "\\.\PhysicalDrive1" -Password "YourPassword"

# List available drives
.\unlock_seagate_drive.ps1 -ListDrives

# Show help
.\unlock_seagate_drive.ps1 -Help
```

#### Parameters
- `-DrivePath`: Physical drive identifier (e.g., `\\.\PhysicalDrive1`)
- `-Password`: Drive unlock password
- `-Interactive`: Enable interactive mode with prompts
- `-ListDrives`: Display available Seagate drives
- `-Help`: Show usage information

### Bash Script (Linux/macOS)

#### Basic Usage
```bash
# Interactive mode
sudo ./unlock_seagate_drive.sh --interactive

# Direct unlock
sudo ./unlock_seagate_drive.sh --drive /dev/sdb --password "YourPassword"

# List available drives
sudo ./unlock_seagate_drive.sh --list

# Show help
./unlock_seagate_drive.sh --help
```

#### Options
- `-d, --drive`: Drive device path (e.g., `/dev/sdb`)
- `-p, --password`: Drive unlock password
- `-i, --interactive`: Interactive mode
- `-l, --list`: List available drives
- `-h, --help`: Show help

### Batch Script (Windows)

#### Basic Usage
```cmd
REM Interactive mode
unlock_seagate_drive.bat

REM Direct unlock
unlock_seagate_drive.bat "\\.\PhysicalDrive1" "YourPassword"

REM List drives
unlock_seagate_drive.bat --list

REM Show help
unlock_seagate_drive.bat --help
```

## Manual Commands

### Identifying Drives

#### Scan for Seagate Drives
```bash
# Scan for all Seagate SED drives
sed_cli --scan
```

#### Check Drive Status
```bash
# Query specific drive status
sed_cli --device /dev/sdb --query
# Windows: sed_cli --device \\.\PhysicalDrive1 --query
```

### Unlocking Drives

#### Basic Unlock Command
```bash
# Linux/macOS
sed_cli --device /dev/sdb --unlock --password "YourPassword"

# Windows
sed_cli --device \\.\PhysicalDrive1 --unlock --password "YourPassword"
```

#### Unlock with User Authentication
```bash
# Unlock using user credentials
sed_cli --device /dev/sdb --unlock --user User1 --password "UserPassword"
```

### Additional Operations

#### Lock Drive
```bash
sed_cli --device /dev/sdb --lock
```

#### Change Password
```bash
sed_cli --device /dev/sdb --changepassword --oldpassword "OldPass" --newpassword "NewPass"
```

#### Enable/Disable Locking
```bash
# Enable locking on reboot
sed_cli --device /dev/sdb --enablelocking

# Disable locking
sed_cli --device /dev/sdb --disablelocking
```

## Troubleshooting

### Common Issues

#### Issue: "sed_cli not found"
**Solution**:
1. Verify TCGstoreAPI is installed
2. Check if sed_cli is in PATH
3. Use full path to sed_cli executable

#### Issue: "Access Denied"
**Solution**:
1. Run as Administrator (Windows) or with sudo (Linux/macOS)
2. Check drive connection
3. Verify drive is not in use by another process

#### Issue: "Invalid Password"
**Solution**:
1. Verify password is correct
2. Check for special characters that need escaping
3. Try resetting password if you have master password

#### Issue: "Drive Shows Wrong Capacity"
**Symptoms**: 3TB drive shows as ~800GB or only 2.2TB accessible
**Solutions**:
1. **Check BIOS Type**:
   - Modern systems: Enable UEFI mode in BIOS
   - Legacy systems: May need special drivers
2. **Partition Table**:
   - Use GPT instead of MBR for drives >2.2TB
   - Convert using `diskpart` or Disk Management
3. **Operating System**:
   - Ensure 64-bit Windows for full GPT support
   - Windows XP cannot use drives >2.2TB properly

#### Issue: "Drive Not Detected"
**Solution**:
1. Check physical connection
2. Verify drive power
3. Try different USB port or SATA cable
4. Check if drive appears in disk management

### Error Codes

| Code | Description | Solution |
|------|-------------|----------|
| 1 | Invalid command | Check command syntax |
| 2 | Access denied | Run with elevated privileges |
| 3 | Drive not found | Check drive connection |
| 4 | Authentication failed | Verify password |
| 5 | Drive locked | Unlock required before operation |

### Logging

All scripts generate log files (`seagate_unlock.log`) with detailed information:

```bash
# View recent log entries
tail -f seagate_unlock.log

# Search for errors
grep "ERROR" seagate_unlock.log
```

## Drive Capacity and Partitioning Considerations

### Understanding Drive Capacity Limitations

Modern Seagate SED drives often come in capacities larger than 2.2TB. Your system's ability to use the full capacity depends on several factors:

#### **BIOS Type and Partitioning**

| System Type | Max Single Partition | Boot Support | Full Capacity |
|-------------|---------------------|--------------|---------------|
| Legacy BIOS + MBR | 2.2TB | ✅ | ⚠️ Multiple partitions needed |
| UEFI + GPT | No limit | ✅ | ✅ Single partition possible |
| Legacy BIOS + GPT | No limit | ❌ | ✅ Data drives only |

#### **Operating System Support**

**Full GPT Support (Recommended)**:
- Windows 10/11 (all editions)
- Windows 8/8.1 (64-bit)
- Windows 7 (64-bit)
- Windows Vista (64-bit)
- Linux (most modern distributions)
- macOS (Intel-based Macs)

**Limited Support**:
- Windows 7/Vista (32-bit): GPT data drives only, cannot boot
- Windows XP: No GPT support, maximum ~800GB recognition on 3TB drives

#### **Checking Your System Configuration**

**Identify BIOS Type**:
```powershell
# PowerShell method
if ((Get-ComputerInfo).BiosFirmwareType -eq "Uefi") {
    Write-Host "UEFI BIOS detected"
} else {
    Write-Host "Legacy BIOS detected"
}

# Alternative method
msinfo32.exe  # Look for "BIOS Mode" field
```

**Check Partition Table Type**:
```powershell
# Check specific disk (replace 0 with your disk number)
Get-Disk 0 | Select-Object Number, PartitionStyle, Size

# List all disks
Get-Disk | Select-Object Number, PartitionStyle, Size, Model
```

#### **Converting to GPT (If Needed)**

⚠️ **Warning**: Converting destroys all data. Backup first!

**Using Diskpart**:
```cmd
# Run as Administrator
diskpart
list disk
select disk X  # Replace X with your disk number
clean
convert gpt
```

**Using PowerShell**:
```powershell
# Clear and convert to GPT (DESTRUCTIVE!)
Clear-Disk -Number X -RemoveData -Confirm:$false
Initialize-Disk -Number X -PartitionStyle GPT
```

#### **Best Practices for Large SED Drives**

1. **Use UEFI + GPT** for drives >2.2TB
2. **Enable UEFI** in BIOS settings if available
3. **Use 64-bit Windows** for full GPT support
4. **Backup data** before making partition changes
5. **Unlock drive first**, then handle partitioning

## Security Best Practices

### Password Management

1. **Use Strong Passwords**:
   - Minimum 8 characters
   - Mix of letters, numbers, and symbols
   - Avoid dictionary words

2. **Secure Storage**:
   - Don't hardcode passwords in scripts
   - Use secure password managers
   - Consider environment variables for automation

3. **Access Control**:
   - Limit script access to authorized users
   - Use proper file permissions
   - Audit access logs regularly

### Script Security

```powershell
# Example: Secure password input in PowerShell
$SecurePassword = Read-Host "Enter password" -AsSecureString
$Password = [Runtime.InteropServices.Marshal]::PtrToStringAuto(
    [Runtime.InteropServices.Marshal]::SecureStringToBSTR($SecurePassword)
)
```

```bash
# Example: Secure password input in bash
echo -n "Enter password: "
read -s password
echo
```

## FAQ

### Q: My 3TB drive only shows 2.2TB or 800GB. What's wrong?

**A**: This is a common issue with large drives on older systems:

**If showing 2.2TB**:
- Your system has Legacy BIOS with MBR partitions
- MBR is limited to 2.2TB per partition
- Solutions:
  1. Convert to UEFI + GPT (requires compatible hardware)
  2. Use multiple partitions (one 2.2TB + remaining space)
  3. Use special drivers like DiscWizard

**If showing ~800GB**:
- You're using Windows XP (no GPT support)
- Solutions:
  1. Upgrade to Windows 7+ (64-bit)
  2. Use the drive on a different system
  3. Accept limited capacity (not recommended)

**Best Solution**: Use UEFI BIOS with GPT partitioning on 64-bit Windows.

### Q: Can I automate the unlock process?

**A**: Yes, but consider security implications:

```powershell
# Example automated script
$drives = @("\\.\PhysicalDrive1", "\\.\PhysicalDrive2")
foreach ($drive in $drives) {
    .\unlock_seagate_drive.ps1 -DrivePath $drive -Password $env:SED_PASSWORD
}
```

### Q: How do I handle multiple drives?

**A**: Use the list function first, then iterate:

```bash
# Get all drives and unlock them
for drive in $(sed_cli --scan | grep -o '/dev/sd[a-z]'); do
    sudo ./unlock_seagate_drive.sh --drive "$drive" --password "$PASSWORD"
done
```

### Q: What if I forget my password?

**A**: Options depend on your setup:
1. Use master password if configured
2. Contact Seagate support for assistance
3. May require secure erase (data loss)

### Q: Can I schedule automatic unlocking?

**A**: Yes, using system schedulers:

**Windows Task Scheduler**:
```powershell
# Create scheduled task
$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File C:\Scripts\unlock_seagate_drive.ps1 -DrivePath \\.\PhysicalDrive1 -Password $env:SED_PASSWORD"
$trigger = New-ScheduledTaskTrigger -AtStartup
Register-ScheduledTask -TaskName "UnlockSeagateDrive" -Action $action -Trigger $trigger
```

**Linux Cron**:
```bash
# Add to crontab
@reboot /path/to/unlock_seagate_drive.sh --drive /dev/sdb --password "$SED_PASSWORD"
```

### Q: How do I verify the drive is properly unlocked?

**A**: Check drive accessibility:

```bash
# Linux - check if drive is mounted and accessible
lsblk
df -h

# Windows - check in Disk Management or PowerShell
Get-Disk
```

## Support and Resources

### Official Documentation
- [Seagate TCGstoreAPI Documentation](https://www.seagate.com)
- [Self-Encrypting Drive Technical Guide](https://www.seagate.com)

### Community Resources
- Seagate Community Forums
- Technical Support: 1-800-SEAGATE

### Script Updates
Check for script updates and improvements in the repository.

---

**Note**: Always test scripts in a safe environment before using on production systems. Keep your TCGstoreAPI tools updated to the latest version for security and compatibility.
