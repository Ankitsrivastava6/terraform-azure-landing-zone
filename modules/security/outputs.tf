# Security Module Outputs

output "nsg_id" {
  description = "ID of the network security group"
  value       = azurerm_network_security_group.this.id
}

output "nsg_name" {
  description = "Name of the network security group"
  value       = azurerm_network_security_group.this.name
}

output "security_rule_ids" {
  description = "Map of security rule IDs keyed by rule name"
  value       = { for k, v in azurerm_network_security_rule.rules : k => v.id }
}