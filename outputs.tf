# Root level outputs for Azure Landing Zone infrastructure

output "resource_group_names" {
  description = "Map of resource group names"
  value       = module.resource_groups.resource_group_names
}

output "resource_group_ids" {
  description = "Map of resource group IDs"
  value       = module.resource_groups.resource_group_ids
}

output "vnet_ids" {
  description = "Map of VNet IDs"
  value       = { for k, v in module.network : k => v.vnet_id }
}

output "vnet_names" {
  description = "Map of VNet names"
  value       = { for k, v in module.network : k => v.vnet_name }
}

output "subnet_ids" {
  description = "Nested map of subnet IDs by VNet"
  value       = { for k, v in module.network : k => v.subnet_ids }
}

output "nsg_ids" {
  description = "Map of NSG IDs"
  value       = { for k, v in module.security : k => v.nsg_id }
}

output "vm_ids" {
  description = "Map of VM IDs"
  value       = { for k, v in module.compute : k => v.vm_id }
}

output "vm_private_ips" {
  description = "Map of VM private IP addresses"
  value       = { for k, v in module.compute : k => v.private_ip_address }
}

output "bastion_ids" {
  description = "Map of Azure Bastion host IDs"
  value       = { for k, v in module.bastion : k => v.bastion_id }
}