terraform {
  required_version = ">= 1.7"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.0" }
    random = { source = "hashicorp/random", version = "~> 3.6" }
  }
}

variable "project_name" { type = string
  default = "agentic-support-command-center" }
variable "location" { type = string
  default = "eastus" }
provider "azurerm" { features {} }
resource "random_string" "suffix" { length = 6
  special = false
  upper = false }
resource "azurerm_resource_group" "app" { name = "rg-${var.project_name}"
  location = var.location }
resource "azurerm_log_analytics_workspace" "app" { name = "log-${var.project_name}"
  location = var.location
  resource_group_name = azurerm_resource_group.app.name
  sku = "PerGB2018"
  retention_in_days = 30 }
resource "azurerm_container_app_environment" "app" { name = "cae-${var.project_name}"
  location = var.location
  resource_group_name = azurerm_resource_group.app.name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.app.id }
resource "azurerm_container_registry" "app" { name = substr(replace("${var.project_name}${random_string.suffix.result}", "-", ""), 0, 50)
  resource_group_name = azurerm_resource_group.app.name
  location = var.location
  sku = "Premium"
  admin_enabled = false }
resource "azurerm_storage_account" "data" {
  name = substr(replace("${var.project_name}${random_string.suffix.result}", "-", ""), 0, 24)
  resource_group_name = azurerm_resource_group.app.name
  location = var.location
  account_tier = "Standard"
  account_replication_type = "ZRS"
  min_tls_version = "TLS1_2"
  public_network_access_enabled = false
  shared_access_key_enabled = false
  blob_properties { versioning_enabled = true
  delete_retention_policy { days = 30 }
  container_delete_retention_policy { days = 30 } }
}
resource "azurerm_servicebus_namespace" "app" { name = "sb-${var.project_name}-${random_string.suffix.result}"
  location = var.location
  resource_group_name = azurerm_resource_group.app.name
  sku = "Premium"
  capacity = 1 }
resource "azurerm_servicebus_queue" "work" { name = "work"
  namespace_id = azurerm_servicebus_namespace.app.id
  lock_duration = "PT3M"
  max_delivery_count = 5
  dead_lettering_on_message_expiration = true }
resource "azurerm_key_vault" "app" { name = substr("kv-${var.project_name}-${random_string.suffix.result}", 0, 24)
  location = var.location
  resource_group_name = azurerm_resource_group.app.name
  tenant_id = data.azurerm_client_config.current.tenant_id
  sku_name = "standard"
  enable_rbac_authorization = true
  purge_protection_enabled = true
  public_network_access_enabled = false }
data "azurerm_client_config" "current" {}

output "resource_group" { value = azurerm_resource_group.app.name }
output "registry" { value = azurerm_container_registry.app.login_server }
