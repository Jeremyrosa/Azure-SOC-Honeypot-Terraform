
resource "azurerm_windows_virtual_machine" "honeypot" {
  name                = local.vm_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  # Size in Prod 
  size = var.vm_size

  # Administrator credentials.
  admin_username = var.admin_username
  admin_password = var.admin_password

  # Windows 11 licensing setting from your export.
  license_type = "Windows_Client"

  # Security settings.
  secure_boot_enabled = true
  vtpm_enabled        = true

  # Managed identity for Azure integration.
  identity {
    type = "SystemAssigned"
  }

  # Attach NIC created in network.tf.
  network_interface_ids = [
    azurerm_network_interface.honeypot.id
  ]

  # Operating system disk.
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  # Windows 11 Pro image.
  source_image_reference {
    publisher = var.windows_image.publisher
    offer     = var.windows_image.offer
    sku       = var.windows_image.sku
    version   = var.windows_image.version
  }
}

