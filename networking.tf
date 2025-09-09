# Create a network with CIDR 10.0.0.0/16
resource "azurerm_virtual_network" "network" {
  name                = "network"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rafirg.location
  resource_group_name = azurerm_resource_group.rafirg.name

  tags = merge(
    var.common_tags,
    {
      Department = "IT"
    }
  )
}

# Create a subnet with CIDR
resource "azurerm_subnet" "websubnet" {
  name                 = "web-subnet"
  resource_group_name  = azurerm_resource_group.rafirg.name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.0.0.0/24"]
}

# Create a private subnet with CIDR
resource "azurerm_subnet" "dbsubnet" {
  name                 = "db-subnet"
  resource_group_name  = azurerm_resource_group.rafirg.name
  virtual_network_name = azurerm_virtual_network.network.name
  address_prefixes     = ["10.0.1.0/24"]
}