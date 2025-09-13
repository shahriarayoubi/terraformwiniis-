variable "subscription_id" {
  type        = string
  description = "The Azure subscription ID"
}

variable "client_id" {
  type        = string
  description = "The Azure client ID"
}

variable "tenant_id" {
  type        = string
  description = "The Azure tenant ID"
}

variable "client_secret" {
  type        = string
  description = "The Azure client secret"
  sensitive   = true
}

variable "location" {
  type        = string
  description = "The Azure location"
}

variable "resource_group_name" {
  type        = string
  description = "The name of the Azure resource group"
}

variable "storage_account_name" {
  type        = string
  description = "The name of the Azure storage account (must be globally unique)"
}

variable "admin_username" {
  type        = string
  description = "The admin username for the Windows VM"
}

variable "admin_password" {
  type        = string
  description = "The admin password for the Windows VM"
  sensitive   = true
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags to be applied to all resources"
  default = {
    environment = "sandbox"
    owner       = "terraform"
  }
}

variable "sql_server_name" {
  type        = string
  description = "The name of the Azure SQL Server (must be globally unique)"
}

variable "sql_database_name" {
  type        = string
  description = "The name of the Azure SQL Database"
  default     = "rafidb"
}

variable "sql_admin_password" {
  type        = string
  description = "The admin password for the SQL Server"
  sensitive   = true
  validation {
    condition     = length(var.sql_admin_password) >= 8
    error_message = "SQL admin password must be at least 8 characters long."
  }
}

variable "my_ip_address" {
  type        = string
  description = "Your IP address for SQL Server firewall rule"
}
