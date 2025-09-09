# Create Network Security Group and rule for the web subnet
resource "azurerm_network_security_group" "web_nsg" {
  name                = "web-nsg"
  location            = azurerm_resource_group.rafirg.location
  resource_group_name = azurerm_resource_group.rafirg.name

  security_rule {
    name                       = "RDP"
    priority                   = 1001
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "HTTP"
    priority                   = 1002
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "HTTPS"
    priority                   = 1003
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "web-nsg"
    }
  )
}

# Associate Network Security Group to the web subnet
resource "azurerm_subnet_network_security_group_association" "web_nsg_association" {
  subnet_id                 = azurerm_subnet.websubnet.id
  network_security_group_id = azurerm_network_security_group.web_nsg.id
}

# Create public IP for the Windows VM
resource "azurerm_public_ip" "winvm_public_ip" {
  name                = "winvm-public-ip"
  location            = azurerm_resource_group.rafirg.location
  resource_group_name = azurerm_resource_group.rafirg.name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = merge(
    var.common_tags,
    {
      Name = "winvm-public-ip"
    }
  )
}

# Create Network Interface for the Windows VM
resource "azurerm_network_interface" "winvm_nic" {
  name                = "winvm-nic"
  location            = azurerm_resource_group.rafirg.location
  resource_group_name = azurerm_resource_group.rafirg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.websubnet.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.winvm_public_ip.id
  }

  tags = merge(
    var.common_tags,
    {
      Name = "winvm-nic"
    }
  )
}

# Create Windows Virtual Machine
resource "azurerm_windows_virtual_machine" "winvm" {
  name                = "winvm-server2022"
  computer_name       = "winvm-srv2022"
  location            = azurerm_resource_group.rafirg.location
  resource_group_name = azurerm_resource_group.rafirg.name
  size                = "Standard_B2ms"
  admin_username      = var.admin_username
  admin_password      = var.admin_password
  patch_mode          = "AutomaticByPlatform"

  network_interface_ids = [
    azurerm_network_interface.winvm_nic.id,
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }

  tags = merge(
    var.common_tags,
    {
      Name = "winvm-server2022"
      OS   = "Windows Server 2022"
    }
  )
}

# Install IIS using Custom Script Extension
resource "azurerm_virtual_machine_extension" "iis_install" {
  name                 = "IIS-Install"
  virtual_machine_id   = azurerm_windows_virtual_machine.winvm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = jsonencode({
    "commandToExecute" = "powershell.exe -Command \"Install-WindowsFeature -name Web-Server -IncludeManagementTools; Add-Content -Path 'C:\\inetpub\\wwwroot\\iisstart.htm' -Value '<h1>Welcome to Windows Server 2022 with IIS!</h1><p>This server was provisioned with Terraform.</p><p>Windows Defender Firewall has been disabled.</p>'; Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled False\""
  })

  tags = merge(
    var.common_tags,
    {
      Name = "IIS-Install-and-Configure"
    }
  )
}

# Output the public IP address
output "winvm_public_ip" {
  value       = azurerm_public_ip.winvm_public_ip.ip_address
  description = "The public IP address of the Windows VM"
}

# Output the admin password (for demo purposes - consider using Key Vault in production)
output "winvm_admin_password" {
  value       = var.admin_password
  description = "The admin password for the Windows VM"
  sensitive   = true
}

# Output RDP connection string
output "winvm_rdp_connection" {
  value       = "mstsc /v:${azurerm_public_ip.winvm_public_ip.ip_address}"
  description = "RDP connection command for the Windows VM"
}
