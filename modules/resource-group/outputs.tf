# Resource Group Module Outputs

output "resource_group_names" {
  description = "Map of resource group names keyed by input key"
  value       = { for k, v in azurerm_resource_group.this : k => v.name }
}

output "resource_group_ids" {
  description = "Map of resource group IDs keyed by input key"
  value       = { for k, v in azurerm_resource_group.this : k => v.id }
}

output "resource_group_locations" {
  description = "Map of resource group locations keyed by input key"
  value       = { for k, v in azurerm_resource_group.this : k => v.location }
}