# Quick Setup Guide for Client

This is a simplified guide for your client to quickly set up and use the Seagate drive unlock scripts.

## What You Need

1. **Seagate Self-Encrypting Drive** (the locked drive)
2. **Computer with administrator access**
3. **Seagate TCGstoreAPI tools** (download from Seagate's website)
4. **Drive unlock password**

## Step 1: Install Seagate Tools

1. Download TCGstoreAPI from [Seagate's website](https://www.seagate.com)
2. Extract/install the tools
3. Make sure `sed_cli.exe` is accessible (add to PATH or note the location)

## Step 2: Download Scripts

Download these files to your computer:
- `unlock_seagate_drive.ps1` (for Windows PowerShell)
- `unlock_seagate_drive.bat` (for Windows Command Prompt)
- `unlock_seagate_drive.sh` (for Linux/Mac)

## Step 3: Connect Your Drive

1. Connect your Seagate SED drive to the computer
2. **Do not** try to access it yet (it's locked)
3. Note which drive it is (e.g., Drive D:, or PhysicalDrive1)

## Step 4: Run the Unlock Script

### Option A: PowerShell (Recommended for Windows)

1. **Right-click** on PowerShell and select "Run as Administrator"
2. Navigate to where you saved the script
3. Run: `.\unlock_seagate_drive.ps1 -Interactive`
4. Follow the prompts:
   - It will show available drives
   - Enter the drive path (e.g., `\\.\PhysicalDrive1`)
   - Enter your password

### Option B: Command Prompt (Windows)

1. **Right-click** on Command Prompt and select "Run as Administrator"
2. Navigate to script folder
3. Run: `unlock_seagate_drive.bat`
4. Enter drive path and password when prompted

### Option C: Quick Unlock (if you know the drive path)

```powershell
# PowerShell
.\unlock_seagate_drive.ps1 -DrivePath "\\.\PhysicalDrive1" -Password "YourPassword"
```

```cmd
# Command Prompt
unlock_seagate_drive.bat "\\.\PhysicalDrive1" "YourPassword"
```

## Step 5: Verify Success

After running the script, you should see:
- "Drive unlocked successfully!" message
- The drive should now be accessible in File Explorer
- You can read/write files normally

## Troubleshooting

### "sed_cli not found"
- Make sure TCGstoreAPI is installed
- Try using full path: `C:\SeagateTools\sed_cli.exe`

### "Access Denied"
- Make sure you're running as Administrator
- Close any programs that might be using the drive

### "Invalid Password"
- Double-check your password
- Make sure there are no extra spaces

### "Drive Not Found"
- Check the drive connection
- Try a different USB port
- Look in Disk Management to see the drive number

## Finding Your Drive Path

### Windows:
1. Open **Disk Management** (Right-click "This PC" → "Manage" → "Disk Management")
2. Look for your Seagate drive
3. Note the disk number (e.g., "Disk 1" = `\\.\PhysicalDrive1`)

### Alternative: Use the script to list drives
```powershell
.\unlock_seagate_drive.ps1 -ListDrives
```

## Emergency Contact

If you have issues:
1. Check the log file: `seagate_unlock.log`
2. Contact your IT support
3. Reference the full documentation: `Seagate_SED_Unlock_Procedures.md`

## Safety Notes

- ⚠️ **Always backup important data**
- ⚠️ **Don't interrupt the unlock process**
- ⚠️ **Keep your password secure**
- ⚠️ **Run scripts as Administrator**

---

**Quick Command Reference:**

```powershell
# List drives
.\unlock_seagate_drive.ps1 -ListDrives

# Interactive unlock
.\unlock_seagate_drive.ps1 -Interactive

# Direct unlock
.\unlock_seagate_drive.ps1 -DrivePath "\\.\PhysicalDrive1" -Password "YourPassword"

# Get help
.\unlock_seagate_drive.ps1 -Help
```
