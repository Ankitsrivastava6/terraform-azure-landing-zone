# Root level variables for Azure Landing Zone infrastructure

variable "resource_groups" {
  description = "Map of resource groups to create"
  type = map(object({
    location = string
  }))
}

variable "virtual_networks" {
  description = "Map of virtual networks with their configurations"
  type = map(object({
    resource_group_key = string
    address_space      = list(string)
    subnets = map(object({
      address_prefix = string
    }))
  }))
}

variable "network_security_groups" {
  description = "Map of network security groups with rules"
  type = map(object({
    resource_group_key = string
    rules = map(object({
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    }))
  }))
}

variable "nsg_subnet_associations" {
  description = "Map of NSG associations with subnets"
  type = map(object({
    vnet_key    = string
    subnet_key  = string
    nsg_key     = string
  }))
}

variable "virtual_machines" {
  description = "Map of virtual machines to create"
  type = map(object({
    resource_group_key = string
    vnet_key           = string
    subnet_key         = string
    vm_size            = string
    admin_username     = string
    ssh_public_key     = string
    os_disk_size_gb    = number
  }))
  default = {}
}

variable "bastion_hosts" {
  description = "Map of Azure Bastion hosts to create"
  type = map(object({
    resource_group_key = string
    vnet_key           = string
  }))
  default = {}
}

variable "vnet_peerings" {
  description = "Map of VNet peerings to configure"
  type = map(object({
    resource_group_key             = string
    source_vnet_key                = string
    remote_vnet_key                = string
    allow_virtual_network_access   = bool
    allow_forwarded_traffic        = bool
    allow_gateway_transit          = bool
    use_remote_gateways            = bool
  }))
  default = {}
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default = {
    Environment = "Production"
    ManagedBy   = "Terraform"
    Project     = "AzureLandingZone"
  }
}