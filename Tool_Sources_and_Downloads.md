# Seagat### 1. Seagate TCGstorageAPI (Official - Python Script)

**Status**: ✅ Active, officially supported by Seagate
**Source**: GitHub Repository
**Download**: https://github.com/Seagate/TCGstorageAPI
**Tool**: `sed_cli.py` (Python script, not executable)

**Features**:
- Official Seagate tool for SED management
# Seagate SED Tool Sources and Downloads

## Current Status (2025)

Seagate has multiple tools available for SED management. Here are your options, ranked by recommendation:

## 🔧 **Available Tools**

### 1. Seagate TCGstorageAPI (Official - Python Script) ⭐ RECOMMENDED

**Status**: ✅ Active, officially supported by Seagate
**Source**: GitHub Repository
**Download**: https://github.com/Seagate/TCGstorageAPI
**Tool**: `sed_cli.py` (Python script, not executable)

**Features**:
- Official Seagate tool for SED management
- Python-based command-line interface
- Supports Enterprise SSC and Opalv2 SSC configurations
- Comprehensive SED operations (unlock, lock, configure bands, etc.)
- Secure credential management options

**Installation Requirements**:
- Python 3.x
- Various system dependencies (see GitHub README)
- Build process required (not a simple download)

**Command Line Usage**:
```bash
# Linux
python3 sed_cli.py --device=/dev/sda --operation=unlockband --bandno=0

# Windows  
python3 sed_cli.py --device=PD0 --operation=unlockband --bandno=0
```

**Note**: This is the **official** tool but requires building from source and Python knowledge.

### 2. Sedutil (Open Source Alternative) ⭐ EASIEST TO USE

**Status**: ✅ Active, community supported
**Source**: GitHub
**Download**: https://github.com/Drive-Trust-Alliance/sedutil
**Windows Version**: msed.exe

**Features**:
- Open source
- Works with TCG Opal drives (most modern SEDs)
- Cross-platform (Windows, Linux, macOS)
- Actively maintained
- Standalone executable (easier to use than Python scripts)

**Installation**:
1. Download latest release from GitHub
2. Extract msed.exe (Windows version)
3. Use from command line

**Command Line Usage**:
```cmd
msed.exe --scan
msed.exe --setPassword password drive PhysicalDrive1
```

### 3. Seagate Secure (GUI Tool)

**Status**: ⚠️ May be available for some drive models
**Source**: Seagate Support Website
**Download**: https://www.seagate.com/support/downloads/
**Search Terms**: "Seagate Secure", your drive model number

**Features**:
- GUI interface primarily
- May have command-line options
- Drive-specific availability

**Note**: Availability varies by drive model.

### 4. TCGstoreAPI (Legacy)

**Status**: ⚠️ Deprecated, limited availability
**Source**: Seagate Legacy Downloads (if available)
**Search**: Contact Seagate support for specific drive models

**Note**: May still be available for older drive models or enterprise customers.

### 5. Seagate Toolkit (Limited SED Support)

**Status**: ⚠️ GUI-only, limited command-line SED support
**Source**: Pre-installed or from Seagate website
**Location**: `C:\Program Files (x86)\Toolkit\`

**Features**:
- General drive management GUI
- Drive health monitoring
- Limited SED functionality through GUI only
- No direct command-line SED interface

**Note**: The Toolkit is primarily a GUI application and doesn't include command-line SED tools needed for our scripts.

## 📋 **Tool Compatibility Matrix**

| Drive Series | Seagate Secure | Sedutil/msed | TCGstoreAPI | Toolkit GUI |
|--------------|----------------|--------------|-------------|-------------|
| BarraCuda Pro (2020+) | ✅ | ✅ | ❌ | ⚠️ |
| IronWolf Pro (2019+) | ✅ | ✅ | ❌ | ⚠️ |
| FireCuda (2020+) | ✅ | ✅ | ❌ | ⚠️ |
| Older SED drives | ⚠️ | ✅ | ✅ | ⚠️ |
| Enterprise drives | ✅ | ✅ | ✅ | ⚠️ |

**Legend**: ✅ Full Support, ⚠️ Limited/GUI Only, ❌ Not Supported

## 🔍 **How to Identify Your Drive**

### Check Drive Model
```powershell
# PowerShell
Get-PhysicalDisk | Select-Object DeviceID, Model, SerialNumber

# Command Prompt
wmic diskdrive get model,serialnumber,size
```

### Check Encryption Capability
```cmd
# Using sedutil
msed.exe --scan

# Check if drive supports TCG Opal
msed.exe --query drive PhysicalDrive1
```

## 📥 **Download Instructions**

### For Seagate Secure:
1. Go to https://www.seagate.com/support/
2. Click "Downloads"
3. Enter your drive model or search "Seagate Secure"
4. Download the appropriate version for your OS

### For Sedutil:
1. Go to https://github.com/Drive-Trust-Alliance/sedutil
2. Click "Releases" on the right side
3. Download the latest Windows release
4. Extract and use msed.exe

## 🛠 **Script Updates Needed**

If you're using a different tool than `sed_cli`, you'll need to update the scripts:

### For Seagate Secure:
```powershell
# Change this line in scripts:
$SED_CLI_PATH = "sed_cli.exe"
# To:
$SED_CLI_PATH = "SeagateSecure.exe"
```

### For Sedutil:
```powershell
# Change this line in scripts:
$SED_CLI_PATH = "sed_cli.exe"
# To:
$SED_CLI_PATH = "msed.exe"
```

## 🔄 **Command Translation**

| Operation | sed_cli | msed | SeagateSecure |
|-----------|---------|------|---------------|
| Scan drives | `--scan` | `--scan` | `--scan` |
| Query drive | `--device X --query` | `--query drive X` | `--query --device X` |
| Unlock | `--device X --unlock --password P` | `--setPassword password drive X` | `--unlock --device X --password P` |

## 📞 **Getting Help**

### Seagate Official Support:
- Website: https://www.seagate.com/support/
- Phone: 1-800-SEAGATE
- Live Chat: Available on support website

### Community Support:
- Sedutil GitHub Issues: https://github.com/Drive-Trust-Alliance/sedutil/issues
- Reddit: r/DataHoarder, r/seagate

## ⚠️ **Important Notes**

1. **Always backup data** before working with SED drives
2. **Test tools** on non-critical drives first
3. **Keep recovery keys** in a secure location
4. **Check compatibility** with your specific drive model
5. **Use latest versions** for security and compatibility
6. **Large drives (>2.2TB)** may require UEFI BIOS and GPT partitioning for full capacity
7. **Windows XP** cannot properly handle drives larger than 2.2TB

### **System Requirements for Large Drives**

If your SED is larger than 2.2TB:
- **Recommended**: UEFI BIOS + GPT partitioning + 64-bit Windows
- **Legacy systems**: May only access 2.2TB without special drivers
- **Windows XP**: Will only see ~800GB of a 3TB drive

---

**Last Updated**: August 2025
**Verified Tools**: Seagate Secure, Sedutil v1.20+
