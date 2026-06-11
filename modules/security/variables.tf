# Security Module Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "nsg_name" {
  description = "Name of the network security group (used in naming convention)"
  type        = string
}

variable "nsg_rules" {
  description = "Map of NSG security rules. Key becomes rule name."
  type = map(object({
    priority                   = number
    direction                  = string
    access                     = string
    protocol                   = string
    source_port_range          = string
    destination_port_range     = string
    source_address_prefix      = string
    destination_address_prefix = string
  }))
}

variable "tags" {
  description = "Tags to apply to NSG resources"
  type        = map(string)
  default     = {}
}