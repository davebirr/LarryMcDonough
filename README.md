# Seagate SED Unlock Scripts and Documentation

This repository contains scripts and documentation for unlocking Seagate Self-Encrypting Drives (SEDs) using the TCGstoreAPI and sed_cli tools.

## Files Overview

### Scripts
- **`unlock_seagate_drive.ps1`** - PowerShell script for Windows (recommended)
- **`unlock_seagate_drive.sh`** - Bash script for Linux/macOS
- **`unlock_seagate_drive.bat`** - Batch script for Windows (simple alternative)

### Documentation
- **`Tool_Sources_and_Downloads.md`** - Where to find the actual SED management tools
- **`Quick_Setup_Guide.md`** - Simple guide for your client to get started quickly
- **`Seagate_SED_Unlock_Procedures.md`** - Comprehensive documentation with troubleshooting
- **`Auto_Unlock_Service_Examples.md`** - Advanced examples for automatic unlocking

## Quick Start

1. **Install Seagate TCGstoreAPI tools**
2. **Download the appropriate script for your OS**
3. **Run as Administrator/sudo**
4. **Follow the interactive prompts**

### Windows (PowerShell - Recommended)
```powershell
# Run PowerShell as Administrator
.\unlock_seagate_drive.ps1 -Interactive
```

### Windows (Command Prompt)
```cmd
# Run Command Prompt as Administrator
unlock_seagate_drive.bat
```

### Linux/macOS
```bash
# Make executable and run with sudo
chmod +x unlock_seagate_drive.sh
sudo ./unlock_seagate_drive.sh --interactive
```

## Features

- ✅ Interactive mode with drive detection
- ✅ Direct unlock with command-line parameters
- ✅ Drive listing and status checking
- ✅ Comprehensive logging
- ✅ Error handling and troubleshooting guidance
- ✅ Cross-platform support (Windows, Linux, macOS)
- ✅ Secure password input options
- ✅ Help documentation

## Prerequisites

- Seagate Self-Encrypting Drive (SED)
- SED management tools (see `Tool_Sources_and_Downloads.md` for current options):
  - **Seagate Secure** (current official tool)
  - **Sedutil/msed** (open source alternative)  
  - **TCGstoreAPI** (legacy, if available)
- Administrator/root privileges
- Drive unlock password

## Security Notes

⚠️ **Important Security Considerations:**
- Always run scripts with appropriate privileges
- Keep passwords secure - avoid hardcoding
- Use secure input methods for passwords
- Regularly audit access logs
- Backup important data before operations

## Support

For detailed instructions, troubleshooting, and advanced usage, see:
- `Quick_Setup_Guide.md` - For immediate client needs
- `Seagate_SED_Unlock_Procedures.md` - For comprehensive documentation
- `Auto_Unlock_Service_Examples.md` - For automated solutions

## Example Usage

### List Available Drives
```powershell
# PowerShell
.\unlock_seagate_drive.ps1 -ListDrives

# Bash
sudo ./unlock_seagate_drive.sh --list
```

### Interactive Unlock
```powershell
# PowerShell
.\unlock_seagate_drive.ps1 -Interactive

# Bash
sudo ./unlock_seagate_drive.sh --interactive
```

### Direct Unlock
```powershell
# PowerShell
.\unlock_seagate_drive.ps1 -DrivePath "\\.\PhysicalDrive1" -Password "YourPassword"

# Bash
sudo ./unlock_seagate_drive.sh --drive /dev/sdb --password "YourPassword"
```

## License

These scripts are provided as-is for educational and operational purposes. Use at your own risk and always test in a safe environment first.

---

**Created for Larry McDonough's client - Seagate SED management solution**
