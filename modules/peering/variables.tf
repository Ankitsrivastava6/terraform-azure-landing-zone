# Peering Module Variables

variable "resource_group_name" {
  description = "Name of the resource group containing the source VNet"
  type        = string
}

variable "vnet_name" {
  description = "Name of the source virtual network"
  type        = string
}

variable "remote_vnet_id" {
  description = "ID of the remote virtual network to peer with"
  type        = string
}

variable "remote_vnet_name" {
  description = "Name of the remote virtual network (for naming the peering)"
  type        = string
}

variable "allow_virtual_network_access" {
  description = "Allow access from the remote virtual network"
  type        = bool
  default     = true
}

variable "allow_forwarded_traffic" {
  description = "Allow forwarded traffic from the remote virtual network"
  type        = bool
  default     = false
}

variable "allow_gateway_transit" {
  description = "Allow gateway transit from the remote virtual network"
  type        = bool
  default     = false
}

variable "use_remote_gateways" {
  description = "Use remote gateways from the remote virtual network"
  type        = bool
  default     = false
}