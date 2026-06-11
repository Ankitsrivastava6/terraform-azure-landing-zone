# Azure Landing Zone - Terraform Infrastructure

Enterprise-grade Azure infrastructure deployment using Terraform with modular architecture and `for_each` patterns.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                      Azure Landing Zone                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────┐         │
│  │   Hub RG    │    │  Spoke1 RG  │    │  Spoke2 RG  │         │
│  │  (eastus)   │    │  (eastus)   │    │ (westus2)   │         │
│  └──────┬──────┘    └──────┬──────┘    └──────┬──────┘         │
│         │                  │                   │                 │
│  ┌──────▼──────────────────▼───────────────────▼──────┐         │
│  │                   VNet Peering                      │         │
│  │            (Hub-Spoke1, Hub-Spoke2)                 │         │
│  └─────────────────────────────────────────────────────┘         │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                        Hub VNet                          │    │
│  │  ┌─────────────┐  ┌─────────┐  ┌─────────────────┐      │    │
│  │  │ Bastion Sub │  │Gateway  │  │    Shared       │      │    │
│  │  │  (AzureBast)│  │  Sub    │  │     Sub         │      │    │
│  │  └─────────────┘  └─────────┘  └────────┬────────┘      │    │
│  │                                          │               │    │
│  │                                    ┌─────▼─────┐         │    │
│  │                                    │  Jumpbox  │         │    │
│  │                                    │    VM     │         │    │
│  │                                    └───────────┘         │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                      Spoke1 VNet                         │    │
│  │  ┌─────────┐  ┌─────────┐  ┌─────────┐                   │    │
│  │  │  Web    │  │  App    │  │  Data   │                   │    │
│  │  │   Sub   │  │   Sub   │  │   Sub   │                   │    │
│  │  └────┬────┘  └────┬────┘  └────┬────┘                   │    │
│  │       │            │            │                         │    │
│  │  ┌────▼────────────▼────────────▼────┐                   │    │
│  │  │         Web Servers (VMs)          │                   │    │
│  │  └────────────────────────────────────┘                   │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

## Project Structure

```
azure-terraform-landingzone/
├── main.tf                          # Root module orchestration
├── variables.tf                     # Root level variable definitions
├── outputs.tf                       # Root level output definitions
├── providers.tf                     # Provider configurations
├── terraform.tfvars.example         # Sample variable values
│
├── modules/
│   ├── resource-group/
│   │   ├── main.tf                 # Creates RGs using for_each
│   │   ├── variables.tf            # Module variables
│   │   └── outputs.tf              # Module outputs
│   │
│   ├── network/
│   │   ├── main.tf                 # Creates VNets and Subnets
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── security/
│   │   ├── main.tf                 # Creates NSGs with rules
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── compute/
│   │   ├── main.tf                 # Creates Linux VMs
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   ├── bastion/
│   │   ├── main.tf                 # Creates Azure Bastion
│   │   ├── variables.tf
│   │   └── outputs.tf
│   │
│   └── peering/
│       ├── main.tf                 # Creates VNet peerings
│       ├── variables.tf
│       └── outputs.tf
│
└── environments/
    ├── dev/
    └── prod/
```

## Module Explanations

### 1. Resource Group Module
- **Purpose**: Creates Azure Resource Groups
- **for_each Usage**: Iterates over `resource_groups` map to create multiple RGs
- **Naming Convention**: `rg-{key}-{location}`
- **Output**: Maps of names, IDs, and locations keyed by input keys

### 2. Network Module
- **Purpose**: Creates Virtual Networks and Subnets
- **for_each Usage**:
  - Module called with `for_each` for each VNet
  - Subnets created using `for_each` within the module
- **Features**: Support for AzureBastionSubnet, GatewaySubnet, and custom subnets
- **Naming Convention**: `vnet-{name}`, `snet-{subnet_key}`

### 3. Security Module
- **Purpose**: Creates Network Security Groups with rules
- **for_each Usage**:
  - Module called with `for_each` for each NSG
  - Security rules created using `for_each` within NSG
- **Features**: Flexible rule definition with all NSG rule parameters
- **Naming Convention**: `nsg-{name}`

### 4. Compute Module
- **Purpose**: Creates Linux Virtual Machines with NICs
- **for_each Usage**: Module called with `for_each` for each VM
- **Features**:
  - Creates NIC automatically
  - SSH key authentication
  - Premium SSD disks
  - Ubuntu 22.04 LTS images
- **Naming Convention**: `vm-{name}`, `nic-{name}`

### 5. Bastion Module
- **Purpose**: Creates Azure Bastion hosts for secure access
- **for_each Usage**: Module called with `for_each` for each Bastion host
- **Features**:
  - Standard SKU
  - Public IP creation
  - Requires AzureBastionSubnet (minimum /26)
- **Naming Convention**: `bas-{name}`, `pip-bastion-{name}`

### 6. Peering Module
- **Purpose**: Creates VNet peering connections
- **for_each Usage**: Module called with `for_each` for each peering
- **Features**:
  - Configurable peering options (transit, gateway, forwarded traffic)
  - Supports hub-spoke and mesh topologies
- **Naming Convention**: `peer-{source}-to-{remote}`

## How for_each is Used

### Root Module Level
```hcl
# Multiple VNets
module "network" {
  source = "./modules/network"
  for_each = var.virtual_networks  # Creates one module instance per VNet
  ...
}

# Multiple NSGs
module "security" {
  source = "./modules/security"
  for_each = var.network_security_groups  # Creates one NSG per entry
  ...
}
```

### Nested for_each Usage
```hcl
# Subnets within a VNet
resource "azurerm_subnet" "this" {
  for_each = var.subnets  # Subnets from the VNet's subnet map
  ...
}

# NSG Rules within an NSG
resource "azurerm_network_security_rule" "rules" {
  for_each = var.nsg_rules  # Rules from the NSG's rules map
  ...
}
```

### Resource Associations
```hcl
# NSG to Subnet associations
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  for_each = {
    for assoc_key, assoc in var.nsg_subnet_associations : assoc_key => {
      subnet_id = module.network[assoc.vnet_key].subnet_ids[assoc.subnet_key]
      nsg_id    = module.security[assoc.nsg_key].nsg_id
    }
  }
  ...
}
```

## Terraform Commands

```bash
# Initialize Terraform and download providers
terraform init

# Format Terraform code
terraform fmt -recursive

# Validate configuration
terraform validate

# Plan the deployment
terraform plan -var-file="terraform.tfvars.example"

# Apply the configuration
terraform apply -var-file="terraform.tfvars.example"

# Apply with auto-approval
terraform apply -auto-approve -var-file="terraform.tfvars.example"

# Destroy infrastructure
terraform destroy -var-file="terraform.tfvars.example"

# Output specific values
terraform output vnet_ids
terraform output -json subnet_ids
```

## Deployment Workflow

1. **Preparation**
   - Copy `terraform.tfvars.example` to `terraform.tfvars`
   - Update SSH public keys
   - Customize network addressing

2. **Validation**
   ```bash
   terraform fmt -check -recursive
   terraform validate
   ```

3. **Review Changes**
   ```bash
   terraform plan -out=tfplan
   ```

4. **Deploy**
   ```bash
   terraform apply tfplan
   ```

5. **Verification**
   ```bash
   terraform output
   az network vnet list --output table
   ```

## Best Practices Implemented

1. **Modular Design**: Each resource type in separate module
2. **for_each Pattern**: Consistent use throughout for better state management
3. **Naming Conventions**: Consistent prefixes for all resources
4. **Tagging Strategy**: Applied at all levels with inheritance
5. **Output Maps**: Structured outputs for easy consumption
6. **Variable Validation**: Type constraints and defaults
7. **Documentation**: Inline comments and comprehensive README
8. **State Management**: Proper module structure for state isolation

## Production Considerations

1. **State Backend**: Configure remote state (Azure Storage)
2. **Key Vault Integration**: Store secrets and SSH keys
3. **Monitoring**: Add diagnostic settings to resources
4. **RBAC**: Implement Azure RBAC roles
5. **Policy**: Integrate Azure Policy assignments
6. **Private Endpoints**: Add for PaaS services
7. **Backup**: Configure VM backup policies
8. **DR**: Implement cross-region replication

## License

MIT License - Feel free to use and modify for your needs.