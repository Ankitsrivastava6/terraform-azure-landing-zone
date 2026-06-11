# Main Terraform configuration for Azure Landing Zone
# This file orchestrates all modules for the infrastructure deployment

# Deploy Resource Groups
module "resource_groups" {
  source = "./modules/resource-group"

  resource_groups = var.resource_groups
  tags            = var.tags
}

# Deploy Virtual Networks and Subnets
module "network" {
  source = "./modules/network"

  for_each = var.virtual_networks

  resource_group_name = module.resource_groups.resource_group_names[each.value.resource_group_key]
  location            = module.resource_groups.resource_group_locations[each.value.resource_group_key]

  vnet_name           = each.key
  vnet_address_space  = each.value.address_space
  subnets             = each.value.subnets

  tags = var.tags
}

# Deploy Network Security Groups
module "security" {
  source = "./modules/security"

  for_each = var.network_security_groups

  resource_group_name = module.resource_groups.resource_group_names[each.value.resource_group_key]
  location            = module.resource_groups.resource_group_locations[each.value.resource_group_key]

  nsg_name  = each.key
  nsg_rules = each.value.rules

  tags = var.tags
}

# Associate NSGs with Subnets
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  for_each = {
    for assoc_key, assoc in var.nsg_subnet_associations : assoc_key => {
      subnet_id = module.network[assoc.vnet_key].subnet_ids[assoc.subnet_key]
      nsg_id    = module.security[assoc.nsg_key].nsg_id
    }
  }

  subnet_id                 = each.value.subnet_id
  network_security_group_id = each.value.nsg_id
}

# Deploy Linux Virtual Machines
module "compute" {
  source = "./modules/compute"

  for_each = var.virtual_machines

  resource_group_name = module.resource_groups.resource_group_names[each.value.resource_group_key]
  location            = module.resource_groups.resource_group_locations[each.value.resource_group_key]

  vm_name           = each.key
  vm_size           = each.value.vm_size
  subnet_id         = module.network[each.value.vnet_key].subnet_ids[each.value.subnet_key]
  admin_username    = each.value.admin_username
  ssh_public_key    = each.value.ssh_public_key
  os_disk_size_gb   = each.value.os_disk_size_gb

  tags = var.tags
}

# Deploy Azure Bastion Hosts
module "bastion" {
  source = "./modules/bastion"

  for_each = var.bastion_hosts

  resource_group_name = module.resource_groups.resource_group_names[each.value.resource_group_key]
  location            = module.resource_groups.resource_group_locations[each.value.resource_group_key]

  bastion_name           = each.key
  vnet_name              = each.value.vnet_key
  subnet_id              = module.network[each.value.vnet_key].subnet_ids["AzureBastionSubnet"]

  tags = var.tags
}

# Configure VNet Peering
module "peering" {
  source = "./modules/peering"

  for_each = var.vnet_peerings

  resource_group_name          = module.resource_groups.resource_group_names[each.value.resource_group_key]
  vnet_name                    = each.value.source_vnet_key
  remote_vnet_id               = module.network[each.value.remote_vnet_key].vnet_id
  remote_vnet_name             = each.value.remote_vnet_key
  allow_virtual_network_access = each.value.allow_virtual_network_access
  allow_forwarded_traffic      = each.value.allow_forwarded_traffic
  allow_gateway_transit        = each.value.allow_gateway_transit
  use_remote_gateways          = each.value.use_remote_gateways
}