# Azure SQL Server
resource "azurerm_mssql_server" "rafisqlserver" {
  name                         = var.sql_server_name
  resource_group_name          = azurerm_resource_group.rafirg.name
  location                     = azurerm_resource_group.rafirg.location
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = var.sql_admin_password
  
  public_network_access_enabled = true

  tags = var.common_tags
}

# Azure SQL Database with DTU-based pricing
resource "azurerm_mssql_database" "rafisqldb" {
  name         = var.sql_database_name
  server_id    = azurerm_mssql_server.rafisqlserver.id
  collation    = "SQL_Latin1_General_CP1_CI_AS"
  license_type = "LicenseIncluded"
  
  # DTU-based pricing model (Basic tier)
  sku_name = "Basic"
  
  # Locally-redundant backup storage
  storage_account_type = "Local"

  tags = var.common_tags
}

# Firewall rule to allow your IP address
resource "azurerm_mssql_firewall_rule" "allow_my_ip" {
  name         = "AllowMyIP"
  server_id    = azurerm_mssql_server.rafisqlserver.id
  start_ip_address = var.my_ip_address
  end_ip_address   = var.my_ip_address
}

# Firewall rule to allow Azure services
resource "azurerm_mssql_firewall_rule" "allow_azure_services" {
  name         = "AllowAzureServices"
  server_id    = azurerm_mssql_server.rafisqlserver.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

# Outputs
output "sql_server_name" {
  value       = azurerm_mssql_server.rafisqlserver.name
  description = "The name of the SQL Server"
}

output "sql_server_fqdn" {
  value       = azurerm_mssql_server.rafisqlserver.fully_qualified_domain_name
  description = "The fully qualified domain name of the SQL Server"
}

output "sql_database_name" {
  value       = azurerm_mssql_database.rafisqldb.name
  description = "The name of the SQL Database"
}

output "sql_connection_string" {
  value       = "Server=tcp:${azurerm_mssql_server.rafisqlserver.fully_qualified_domain_name},1433;Initial Catalog=${azurerm_mssql_database.rafisqldb.name};Persist Security Info=False;User ID=sqladmin;Password=${var.sql_admin_password};MultipleActiveResultSets=False;Encrypt=True;TrustServerCertificate=False;Connection Timeout=30;"
  description = "SQL Database connection string"
  sensitive   = true
}
