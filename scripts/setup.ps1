# Enable Remote Desktop (RDP).
Set-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server" -Name fDenyTSConnections -Value 0

# Allow RDP through Windows Firewall.
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"

# Enable failed-login auditing (Event ID 4625).
auditpol /set /subcategory:"Logon" /failure:enable

# Disable Windows Firewall across all three profiles.
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled False

# Verify all firewall profiles are disabled.
Get-NetFirewallProfile | Select-Object Name, Enabled