
# Display the active Terraform environment.
output "environment" {
  value = var.environment
}

# Display the Azure Resource Group.
output "resource_group_name" {
  value = azurerm_resource_group.soc.name
}

# Display the Windows honeypot VM name.
output "vm_name" {
  value = azurerm_windows_virtual_machine.honeypot.name
}

# Display the VM's private IP address.
output "private_ip" {
  value = azurerm_network_interface.honeypot.private_ip_address
}

# Display the VM's public IP address.
# No conditional or [0] reference is needed.
output "public_ip" {
  value = azurerm_public_ip.honeypot.ip_address
}

# Display the Log Analytics workspace.
output "log_analytics_workspace" {
  value = azurerm_log_analytics_workspace.soc.name
}

# Display the Sentinel Attack Map workbook ID.
output "attack_map_id" {
  value = azurerm_application_insights_workbook.attack_map.id
}
