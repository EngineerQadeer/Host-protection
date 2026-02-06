# PowerShell Script to Protect Windows Hosts File
# This script sets restrictive permissions on the hosts file to prevent modifications

# Requires Administrator privileges
if (-NOT ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "This script requires Administrator privileges. Please run as Administrator."
    exit
}

$hostsPath = "C:\Windows\System32\drivers\etc\hosts"

Write-Host "Protecting hosts file at: $hostsPath" -ForegroundColor Cyan
Write-Host ""

# Get the current ACL
$acl = Get-Acl $hostsPath

# Disable inheritance and remove inherited permissions
$acl.SetAccessRuleProtection($true, $false)

# Remove all existing access rules
$acl.Access | ForEach-Object { $acl.RemoveAccessRule($_) | Out-Null }

# Add Read permissions for SYSTEM
$systemRule = New-Object System.Security.AccessControl.FileSystemAccessRule("SYSTEM", "Read", "Allow")
$acl.AddAccessRule($systemRule)

# Add Read permissions for Administrators group
$adminRule = New-Object System.Security.AccessControl.FileSystemAccessRule("Administrators", "Read", "Allow")
$acl.AddAccessRule($adminRule)

# Add Read permissions for Users group
$usersRule = New-Object System.Security.AccessControl.FileSystemAccessRule("Users", "Read", "Allow")
$acl.AddAccessRule($usersRule)

# CRITICAL: Add Deny Write permissions for Everyone (this prevents ALL modifications)
$denyRule = New-Object System.Security.AccessControl.FileSystemAccessRule("Everyone", "Write,Delete,ChangePermissions,TakeOwnership", "Deny")
$acl.AddAccessRule($denyRule)

# Apply the new ACL
try {
    Set-Acl -Path $hostsPath -AclObject $acl
    Write-Host "SUCCESS: Hosts file is now protected!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Current permissions:" -ForegroundColor Yellow
    (Get-Acl $hostsPath).Access | Format-Table IdentityReference, FileSystemRights, AccessControlType -AutoSize
    Write-Host ""
    Write-Host "The hosts file is now READ-ONLY for everyone, including Administrators." -ForegroundColor Cyan
    Write-Host "To modify it, you must first run the unprotect-hosts-file.ps1 script." -ForegroundColor Cyan
} catch {
    Write-Error "Failed to set permissions: $_"
    exit 1
}
