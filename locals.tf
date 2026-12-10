
locals {
  # Read the environment from prod.tfvars.
  env = var.environment

  # Actual resource names displayed in Azure.
  rg_name     = "rg-soc-${local.env}"
  vnet_name   = "vnet-soc-${local.env}"
  subnet_name = "snet-honeypot-${local.env}"
  nsg_name    = "nsg-soc-${local.env}"
  nic_name    = "nic-finance-${local.env}"
  vm_name     = "vm-finance-${local.env}"
  pip_name    = "pip-finance-${local.env}"
  law_name    = "law-soc1-${local.env}"
  dcr_name    = "dcr-windows-${local.env}"


}
