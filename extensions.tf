
# Runs PowerShell automatically after the Windows VM is created.
resource "azurerm_virtual_machine_extension" "honeypot_setup" {
  name                       = "HoneypotSetup"
  virtual_machine_id         = azurerm_windows_virtual_machine.honeypot.id
  publisher                  = "Microsoft.Compute"
  type                       = "CustomScriptExtension"
  type_handler_version       = "1.10"
  auto_upgrade_minor_version = true

  # Encodes the PowerShell script for execution inside Windows.
  settings = jsonencode({
    commandToExecute = "powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ${textencodebase64(file("${path.module}/scripts/setup.ps1"), "UTF-16LE")}"
  })
}
