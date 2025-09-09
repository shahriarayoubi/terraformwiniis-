resource "azurerm_resource_group" "rafirg" {
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_storage_account" "rafistorage" {
  name                     = var.storage_account_name
  resource_group_name      = azurerm_resource_group.rafirg.name
  location                 = azurerm_resource_group.rafirg.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "raficontainers" {
  for_each = toset([ "data", "scripts", "logs" ])
  name                  = "raficontainer-${each.key}"
  storage_account_id    = azurerm_storage_account.rafistorage.id
  container_access_type = "private"
}

resource "azurerm_storage_blob" "rafiblobs" {
  for_each = tomap({
    "script1" = "script01.ps1",
    "script2" = "script02.ps1",
    "script3" = "script03.ps1"
  })
  name                   = "${each.key}.ps1"
  storage_account_name   = azurerm_storage_account.rafistorage.name
  storage_container_name = azurerm_storage_container.raficontainers["scripts"].name
  type                   = "Block"
  source                 = each.value
}

output "storage_account_name" {
  value = azurerm_storage_account.rafistorage.name
}

output "storage_account_containers" {
  value = azurerm_storage_container.raficontainers[*]
}