# Resource Group Module
# Creates Azure Resource Groups using for_each for multiple RGs

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

# Create multiple resource groups using for_each
resource "azurerm_resource_group" "this" {
  for_each = var.resource_groups

  # Name format: rg-{key}-{location}
  name     = "rg-${each.key}-${each.value.location}"
  location = each.value.location

  tags = merge(var.tags, {
    Name = "rg-${each.key}-${each.value.location}"
  })
}