# Bastion Module Variables

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
}

variable "bastion_name" {
  description = "Name of the bastion host (used in naming convention)"
  type        = string
}

variable "vnet_name" {
  description = "Name of the virtual network (for reference)"
  type        = string
}

variable "subnet_id" {
  description = "ID of the AzureBastionSubnet"
  type        = string
}

variable "tags" {
  description = "Tags to apply to bastion resources"
  type        = map(string)
  default     = {}
}