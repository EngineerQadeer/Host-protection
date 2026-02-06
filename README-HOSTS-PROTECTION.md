# Windows Hosts File Protection Scripts

## Overview
These scripts allow you to **lock** your Windows hosts file so that **no one can modify it** - not even administrators or programs like IDM. This is perfect for preventing unwanted changes to your hosts file.

## Files Included

### Batch Scripts (Recommended - Easier to Use)
- **protect-hosts-with-icacls.bat** - Locks the hosts file
- **unprotect-hosts-with-icacls.bat** - Unlocks the hosts file for editing

### PowerShell Scripts (Alternative)
- **protect-hosts-file.ps1** - Locks the hosts file
- **unprotect-hosts-file.ps1** - Unlocks the hosts file for editing

## How to Use

### To PROTECT (Lock) the Hosts File:

1. **Right-click** on `protect-hosts-with-icacls.bat`
2. Select **"Run as Administrator"**
3. The script will set the hosts file to READ-ONLY
4. Press any key to close the window

**Result:** The hosts file is now protected. Nobody can modify it, including:
- Administrator accounts
- Programs like IDM
- Malware or unwanted software

### To UNPROTECT (Unlock) the Hosts File:

When you need to edit the hosts file yourself:

1. **Right-click** on `unprotect-hosts-with-icacls.bat`
2. Select **"Run as Administrator"**
3. The script will restore FULL CONTROL permissions
4. Press any key to close the window
5. **Edit your hosts file** as needed
6. **Run the protect script again** when you're done editing

## What These Scripts Do

### Protection Script:
- Removes all existing permissions from the hosts file
- Grants READ-ONLY access to:
  - SYSTEM
  - Administrators group
  - Users group
- **DENIES** write/delete/modify permissions to **Everyone**

### Unprotection Script:
- Removes all DENY permissions (critical for restoring access)
- Resets the file to remove all custom permissions
- Re-enables inheritance from parent folder (restores Windows defaults)
- Ensures FULL CONTROL for:
  - SYSTEM
  - Administrators group
- This restores the hosts file to its original Windows default state

## Important Notes

⚠️ **You MUST run these scripts as Administrator** - Right-click and select "Run as Administrator"

⚠️ **After editing the hosts file, remember to protect it again** by running the protect script

⚠️ **If you forget to unprotect before editing**, you won't be able to save changes to the hosts file

## Hosts File Location
```
C:\Windows\System32\drivers\etc\hosts
```

## Testing the Protection

To verify the protection is working:

1. Run the protect script
2. Try to edit the hosts file in Notepad (as Administrator)
3. Try to save changes
4. You should get an "Access Denied" error - this means it's working! ✓

## Troubleshooting

**Q: I get "Access Denied" when trying to save the hosts file**
A: This means the protection is working! Run the unprotect script first.

**Q: The scripts don't work**
A: Make sure you're running them as Administrator (right-click → Run as Administrator)

**Q: IDM is still modifying my hosts file**
A: Make sure you ran the protect script as Administrator. Check the permissions using the command:
```
icacls "C:\Windows\System32\drivers\etc\hosts"
```

## Created By
Antigravity AI Assistant
Date: 2025-11-25
