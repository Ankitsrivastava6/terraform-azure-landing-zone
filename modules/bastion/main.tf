# Bastion Module
# Creates Azure Bastion hosts for secure RDP/SSH access

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# Create Public IP for Bastion
resource "azurerm_public_ip" "bastion" {
  name                = "pip-bastion-${var.bastion_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = merge(var.tags, {
    Name = "pip-bastion-${var.bastion_name}"
  })
}

# Create Azure Bastion Host
resource "azurerm_bastion_host" "this" {
  name                = "bas-${var.bastion_name}"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                 = "configuration"
    subnet_id            = var.subnet_id
    public_ip_address_id = azurerm_public_ip.bastion.id
  }

  sku = "Standard"

  tags = merge(var.tags, {
    Name = "bas-${var.bastion_name}"
  })
}