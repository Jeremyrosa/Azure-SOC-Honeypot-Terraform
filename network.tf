
# 1. Virtual Network (VNet)
# Creates the private network for the SOC honeypot.
resource "azurerm_virtual_network" "soc" {
  name                = local.vnet_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  # VNet address range comes from prod.tfvars.
  address_space = [var.vnet_cidr]
}

# 2. Subnet
# Creates a subnet inside the VNet for the Windows VM.
resource "azurerm_subnet" "honeypot" {
  name                 = local.subnet_name
  resource_group_name  = azurerm_resource_group.soc.name
  virtual_network_name = azurerm_virtual_network.soc.name

  address_prefixes = [var.subnet_cidr]

  # Disable Azure's default outbound access.
  # The VM uses its assigned public IP for internet access.
  default_outbound_access_enabled = false
}

# 3. Network Security Group (NSG)
# Acts as the network-level firewall.
resource "azurerm_network_security_group" "soc" {
  name                = local.nsg_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name
}

# 4. Security Rule
# Allows All traffic on all ports.
# Intended only for an isolated SOC honeypot.
#
# No count or environment conditional:
# This rule is always deployed.
resource "azurerm_network_security_rule" "allow_all_inbound" {
  name      = "allow-any_danger"
  priority  = 100
  direction = "Inbound"
  access    = "Allow"
  protocol  = "*"

  source_port_range          = "*"
  destination_port_range     = "*"
  source_address_prefix      = "*"
  destination_address_prefix = "*"

  resource_group_name         = azurerm_resource_group.soc.name
  network_security_group_name = azurerm_network_security_group.soc.name
}

# 5. NSG Association
# Attaches the NSG and its firewall rules to the subnet.
resource "azurerm_subnet_network_security_group_association" "soc" {
  subnet_id                 = azurerm_subnet.honeypot.id
  network_security_group_id = azurerm_network_security_group.soc.id
}


# 6. Public IP
# Creates a static public IPv4 address for the honeypot.
# The public IP is always created.
resource "azurerm_public_ip" "honeypot" {
  name                = local.pip_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  allocation_method = "Static"
  sku               = "Standard"
}


# 7. Network Interface Card (NIC)
# Connects the Windows VM to the subnet and public IP.
resource "azurerm_network_interface" "honeypot" {
  name                = local.nic_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.honeypot.id
    private_ip_address_allocation = "Dynamic"


    public_ip_address_id = azurerm_public_ip.honeypot.id
  }
}
