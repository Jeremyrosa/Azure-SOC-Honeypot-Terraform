
# Azure subscription ID supplied through prod.tfvars
variable "subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

# Selects prod.
variable "environment" {
  description = "Environment name"
  type        = string

  validation {
    condition     = var.environment == "prod"
    error_message = "Only prod is supported."
  }
}

# Azure region, shared by both environments.
variable "location" {
  type    = string
  default = "eastus"
}

# Network ranges, defined separately in each tfvars.
variable "vnet_cidr" {
  type = string
}

variable "subnet_cidr" {
  type = string
}

# Windows VM size, matching your original VM.
variable "vm_size" {
  type    = string
  default = "Standard_D2s_v4"
}

# Windows VM administrator.
variable "admin_username" {
  type      = string
  sensitive = true

}

# Password is never hardcoded into Terraform files.
# Windows administrator password entered during deployment
variable "admin_password" {
  description = "Windows VM administrator password"
  type        = string
  sensitive   = true
}

# Windows 11 Pro image from your Azure export.
variable "windows_image" {
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })

  default = {
    publisher = "microsoftwindowsdesktop"
    offer     = "windows-11"
    sku       = "win11-25h2-pro"
    version   = "latest"
  }
}

# Log Analytics retention.
variable "log_retention_days" {
  type    = number
  default = 30
}
