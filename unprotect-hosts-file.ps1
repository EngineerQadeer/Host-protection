# PowerShell Script to Unprotect Windows Hosts File
# This script restores normal permissions so you can edit the hosts file

# Requires Administrator privileges
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "This script requires Administrator privileges. Please run as Administrator."
    exit
}

$hostsPath = "C:\Windows\System32\drivers\etc\hosts"

Write-Host "Unprotecting hosts file at: $hostsPath" -ForegroundColor Cyan
Write-Host ""

# Get the current ACL
$acl = Get-Acl $hostsPath

# Step 1: Remove all existing access rules (including DENY rules)
Write-Host "Step 1: Removing all custom permissions (including DENY rules)..." -ForegroundColor Yellow
$acl.Access | ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }

# Step 2: Re-enable inheritance to restore default Windows permissions
Write-Host "Step 2: Re-enabling inheritance from parent folder..." -ForegroundColor Yellow
$acl.SetAccessRuleProtection($false, $true)

# Step 3: Add Full Control for SYSTEM (Windows default)
Write-Host "Step 3: Ensuring SYSTEM has Full Control..." -ForegroundColor Yellow
$systemRule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM", "FullControl", "Allow")
$acl.AddAccessRule($systemRule)

# Step 4: Add Full Control for Administrators group (Windows default)
Write-Host "Step 4: Ensuring Administrators have Full Control..." -ForegroundColor Yellow
$adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators", "FullControl", "Allow")
$acl.AddAccessRule($adminRule)

# Apply the new ACL
try {
    Set-Acl -Path $hostsPath -AclObject $acl
    Write-Host "SUCCESS: Hosts file is now unprotected and can be edited!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Current permissions:" -ForegroundColor Yellow
    (Get-Acl $hostsPath).Access | Format-Table IdentityReference, FileSystemRights, AccessControlType -AutoSize
    Write-Host ""
    Write-Host "You can now edit the hosts file. Remember to run protect-hosts-file.ps1 again after editing!" -ForegroundColor Cyan
} catch {
    Write-Error "Failed to set permissions: $_"
    exit 1
}
