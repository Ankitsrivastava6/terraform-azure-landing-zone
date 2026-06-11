# Azure Terraform & Networking - Interview Questions

## Terraform for_each Questions

### Q1: What is the difference between `count` and `for_each` in Terraform?
**Answer:**
- `count`: Creates resources based on a numeric index. Resources are identified by their index position. Adding/removing resources in the middle causes recreation of subsequent resources.
- `for_each`: Creates resources based on a map or set. Resources are identified by their map key or set value. Adding/removing resources doesn't affect other resources. More efficient for state management and allows referencing resources by meaningful keys.

### Q2: Can you use `for_each` with a list? How would you convert a list to use with `for_each`?
**Answer:**
Yes, you can convert a list to a map or set:
```hcl
# Convert list to set (if items are unique)
for_each = toset(var.server_names)

# Convert list to map with index or custom key
for_each = { for idx, name in var.server_names : name => idx }
for_each = { for server in var.servers : server.name => server }
```

### Q3: How does Terraform handle state when using `for_each` vs `count`?
**Answer:**
- `count`: Resources are tracked by index. If you remove item at index 2, all items with higher indices shift, causing resource recreation.
- `for_each`: Resources are tracked by their key. Removing a key only affects that specific resource. State keys include the map key, making them stable and less prone to unintended changes.

### Q4: What are the advantages of using `for_each` for NSG rules?
**Answer:**
1. **Readability**: Rules are identified by meaningful names instead of numbers
2. **Flexibility**: Easy to add/remove/modify specific rules without affecting others
3. **State Stability**: Removing one rule doesn't cause others to be recreated
4. **Maintenance**: Self-documenting code with rule names as keys
5. **No Ordering Issues**: Rules don't depend on numeric priority ordering in the loop

### Q5: How would you iterate over nested maps with `for_each`?
**Answer:**
```hcl
# Nested mapping for NSG associations
resource "azurerm_subnet_network_security_group_association" "this" {
  for_each = {
    for assoc_key, assoc in local.nsg_associations : assoc_key => assoc
    if assoc.enable == true
  }

  subnet_id                 = each.value.subnet_id
  network_security_group_id = each.value.nsg_id
}
```

## Azure VNet Peering Questions

### Q6: What are the requirements for VNet peering?
**Answer:**
1. VNets must exist in the same Azure region (for regional peering) or different regions (for global peering)
2. VNets cannot have overlapping IP address spaces
3. VNets must belong to the same subscription or different subscriptions (with proper permissions)
4. One of the VNets cannot have Azure ExpressRoute or VPN Gateway with "Use remote gateways" enabled unless properly configured

### Q7: Explain the difference between hub-spoke and mesh peering topologies.
**Answer:**
- **Hub-Spoke**: Central hub VNet peers with multiple spoke VNets. Spokes don't peer directly. Traffic between spokes routes through hub. More scalable, cost-effective, easier to manage.
- **Mesh**: Every VNet peers with every other VNet. Direct connectivity between all VNets. Higher costs, more complex management, but lower latency for inter-VNet traffic.

### Q8: What is the purpose of "Allow gateway transit" and "Use remote gateways" options?
**Answer:**
- **Allow gateway transit**: Allows the peered VNet to use this VNet's VPN/ExpressRoute gateway
- **Use remote gateways**: Allows this VNet to use the peered VNet's gateway for cross-premises connectivity
- These cannot both be enabled on the same peering connection
- Essential for hub-spoke architectures where hub has the gateway

### Q9: Can you peer VNets with overlapping IP ranges?
**Answer:** No, VNet peering requires non-overlapping IP address spaces. This is because Azure uses the VNet address space to route traffic between peered VNets. Overlapping spaces would cause routing conflicts.

### Q10: What happens to existing connections when you delete a VNet peering?
**Answer:** All existing connections through the peering are immediately terminated. Resources in the VNets will lose connectivity to each other. The peering deletion is a disruptive operation that should be planned during maintenance windows.

## Azure Bastion Questions

### Q11: What are the network requirements for Azure Bastion?
**Answer:**
1. Requires a dedicated subnet named exactly `AzureBastionSubnet`
2. Minimum subnet size is /26 (64 addresses) for the Standard SKU
3. Subnet must be in the same VNet as the Bastion host
4. Requires a Standard SKU Public IP (not Basic)
5. No NSG rules should target the Bastion subnet (Azure manages security)

### Q12: What are the differences between Basic and Standard SKU for Azure Bastion?
**Answer:**
| Feature | Basic | Standard |
|---------|-------|----------|
| Max sessions | 25 | 50 |
| Scaling | Manual | Auto |
| Private-only access | No | Yes |
| Custom ports | No | Yes |
| Kerberos auth | No | Yes |
| Session recording | No | Yes |
| Price | Lower | Higher |

### Q13: How does Azure Bastion enhance security compared to exposing RDP/SSH ports?
**Answer:**
1. **No Public Exposure**: VMs don't need public IPs or open ports
2. **Hardened Access**: Bastion is a hardened PaaS service
3. **Browser-based**: No RDP/SSH clients needed
4. **Audit Logging**: All sessions logged via Azure Monitor
5. **JIT Access**: Can integrate with JIT VM access
6. **MFA**: Leverages Azure AD authentication
7. **Private Access**: Standard SKU supports private-only access

### Q14: What subnet size would you recommend for AzureBastionSubnet and why?
**Answer:** Recommend /26 (64 addresses) minimum because:
- Azure reserves 5 addresses for platform operations
- Each session uses approximately 2-3 addresses
- Provides room for scaling (Standard SKU can have up to 50 sessions)
- Future-proofs for increased usage without subnet expansion (which requires downtime)

## NSG Rules Questions

### Q15: What is the priority range for NSG rules and what happens with priority conflicts?
**Answer:**
- Priority range: 100-4096 (100 is highest priority)
- Lower priority number = higher priority
- Rules are evaluated in priority order until first match
- If two rules have the same priority, the platform selects which to apply (non-deterministic)
- Always use increments of 10 or 100 for flexibility in inserting rules later

### Q16: Explain the difference between security rules and default rules in NSGs.
**Answer:**
- **Default Rules**: Predefined with priorities 65000-65500, cannot be deleted, only modified. Allow VNet traffic, load balancer probes, deny all inbound/outbound.
- **Custom Rules**: User-defined with priorities 100-4096. Override default rules when priorities are lower. Provide granular control.

### Q17: How do you handle NSG rule ordering to avoid conflicts?
**Answer:**
1. Use priority increments (100, 110, 120) for spacing
2. Group related rules with consecutive priorities
3. Place more specific rules (higher priority) before general ones
4. Document rule dependencies in comments
5. Use separate NSGs for different traffic types (web, app, data)

### Q18: Can NSG rules reference service tags? Give examples.
**Answer:** Yes, service tags simplify rule management:
```hcl
source_address_prefix = "VirtualNetwork"    # All VNets
source_address_prefix = "Internet"           # All internet traffic
source_address_prefix = "AzureLoadBalancer" # Azure LB health probes
source_address_prefix = "AzureCloud"        # Azure services
destination_address_prefix = "Storage"       # Azure Storage
```

## Terraform Modules Questions

### Q19: What are the benefits of using Terraform modules?
**Answer:**
1. **Reusability**: Write once, use many times across projects
2. **Abstraction**: Hide complexity behind simple interfaces
3. **Consistency**: Enforce standards across deployments
4. **Testing**: Modules can be tested in isolation
5. **Versioning**: Pin to specific versions for stability
6. **Collaboration**: Teams can develop modules independently
7. **DRY Principle**: Don't repeat yourself

### Q20: How do you handle module dependencies and ordering?
**Answer:**
1. **Implicit Dependencies**: Created through resource references
2. **Explicit Dependencies**: Use `depends_on` meta-argument
3. **Module Outputs**: Pass outputs as inputs to other modules
4. **Data Sources**: Reference external resources for ordering
5. **Null Resources**: For complex orchestration needs

### Q21: What strategies do you use for module versioning?
**Answer:**
1. Semantic versioning (major.minor.patch)
2. Git tags for releases
3. Terraform Registry for public modules
4. Private module registries for internal modules
5. Pinning versions in terraform configuration
6. Renovate/Dependabot for automated updates

## Terraform State Questions

### Q22: What is Terraform state and why is it important?
**Answer:** Terraform state is a JSON file that maps real-world resources to configuration. It tracks:
- Resource IDs and attributes
- Dependencies between resources
- Metadata for drift detection

Importance:
- Determines what exists vs what should exist
- Enables drift detection
- Maintains resource relationships
- Critical for all Terraform operations

### Q23: How would you handle sensitive data in Terraform state?
**Answer:**
1. **State Encryption**: Enable at-rest encryption (Azure Storage encryption)
2. **Access Controls**: RBAC on state storage
3. **Sensitive Variables**: Mark with `sensitive = true`
4. **Avoid State Storage**: Use data sources for secrets
5. **Separate State**: Isolate sensitive resources
6. **State Removal**: Use `terraform state rm` for sensitive resources

### Q24: Explain state locking and its importance.
**Answer:** State locking prevents concurrent operations that could corrupt state:
- Enabled by default with Azure Storage backend
- Uses Azure Blob leases for locking
- Prevents race conditions during apply/plan
- Automatically released after operation completes
- Critical for team environments

### Q25: How do you migrate resources between Terraform states?
**Answer:**
```bash
# Move resource within state
terraform state mv aws_instance.old aws_instance.new

# Pull state for backup
terraform state pull > backup.tfstate

# Import existing resources
terraform import azurerm_resource_group.example /subscriptions/.../resourceGroups/rg-example

# Remove from state (doesn't delete resource)
terraform state rm azurerm_virtual_network.old
```

## Terraform Lifecycle Questions

### Q26: What are Terraform lifecycle meta-arguments and when would you use them?
**Answer:**
- **create_before_destroy**: Creates replacement before destroying old resource (zero-downtime updates)
- **prevent_destroy**: Prevents accidental resource deletion
- **ignore_changes**: Ignores specific attribute changes (useful for external modifications)
- **replace_triggered_by**: Explicitly triggers replacement based on other resources

### Q27: How does Terraform handle resource drift?
**Answer:**
1. **Detection**: During plan, compares state with actual infrastructure
2. **Reporting**: Shows differences as "+/-" in plan output
3. **Correction**: Apply reconciles drift to match configuration
4. **Ignore**: Can use `ignore_changes` for intentional drift
5. **Monitoring**: Regular plans detect configuration drift

### Q28: What is the purpose of `terraform refresh`?
**Answer:**
- Updates local state file with actual infrastructure values
- Does not modify infrastructure
- Useful when infrastructure changed outside Terraform
- Deprecated in Terraform 0.15.4+ (refresh happens automatically during plan/apply)
- Can still be run explicitly: `terraform apply -refresh-only`

### Q29: Explain the difference between `terraform plan` and `terraform apply`.
**Answer:**
- **plan**: Creates execution plan showing what will change, no modifications made. Use for review and validation.
- **apply**: Executes the plan, making actual infrastructure changes. Can run with auto-approve or after plan review.

## Azure Networking Questions

### Q30: Explain Azure Virtual Network (VNet) and its key features.
**Answer:** VNet is Azure's fundamental building block for private networks:
- **Isolation**: Complete network isolation
- **Segmentation**: Multiple subnets for workload isolation
- **Connectivity**: Internet, on-premises, other VNets
- **Security**: NSGs, ASGs, route tables
- **Services**: Azure services can be VNet-integrated
- **Address Space**: IPv4/IPv6 CIDR blocks

### Q31: What is the difference between Azure Load Balancer and Application Gateway?
**Answer:**
| Feature | Load Balancer | Application Gateway |
|---------|--------------|---------------------|
| Layer | L4 (Transport) | L7 (Application) |
| Protocols | TCP/UDP | HTTP/HTTPS/WebSocket |
| SSL Termination | No | Yes |
| URL Routing | No | Yes |
| WAF | No | Yes |
| Health Checks | Basic | Advanced path-based |

### Q32: How do Azure Service Endpoints differ from Private Endpoints?
**Answer:**
- **Service Endpoints**:
  - Extend VNet identity to Azure services
  - Traffic stays on Azure backbone
  - No private IP for service
  - Service can still be accessed publicly

- **Private Endpoints**:
  - Private IP in your VNet for Azure service
  - Complete private connectivity
  - DNS integration with private zones
  - Service appears as private resource

### Q33: What are User-Defined Routes (UDRs) and when would you use them?
**Answer:** UDRs customize network routing in VNets:
- Override Azure's default system routes
- Enable network virtual appliances (firewalls, NVA)
- Force traffic inspection scenarios
- Implement hub-and-spoke with NVAs
- Control egress to internet

### Q34: Explain Azure DNS and Private DNS Zones.
**Answer:**
- **Azure DNS**: Public DNS hosting with automatic registration
- **Private DNS Zones**: Custom DNS for VNets without external resolution
  - Automatic VM registration
  - Split-horizon DNS
  - VNet peering integration
  - Cross-VNet resolution with linking

### Q35: What strategies would you use for IP address management in large Azure deployments?
**Answer:**
1. **Address Planning**: Reserve blocks for hub, spokes, regions
2. **IPAM Tools**: Use Azure IPAM or third-party solutions
3. **Automation**: Script address allocation
4. **Documentation**: Maintain IP address register
5. **Monitoring**: Track utilization with alerts
6. **Segmentation**: Separate address spaces by environment/function
7. **Peering Considerations**: Non-overlapping ranges for all peered VNets

## Scenario-Based Questions

### Q36: How would you design a multi-region hub-and-spoke network with global VNet peering?
**Answer:**
1. Deploy regional hubs in each region
2. Peer regional hubs using Global VNet Peering
3. Deploy spokes locally to each hub
4. Use Azure Firewall in hubs for traffic control
5. Implement route tables for forced tunneling
6. Consider latency requirements for spoke-to-spoke traffic
7. Plan for address space across all regions

### Q37: You need to add 50 new VMs to existing infrastructure. How would you use `for_each`?
**Answer:**
```hcl
locals {
  new_vms = {
    for i in range(50) : "web-${format("%02d", i + 1)}" => {
      subnet_key = "app"
      size       = "Standard_B2ms"
    }
  }
}

module "vms" {
  source = "./modules/compute"
  for_each = merge(var.existing_vms, local.new_vms)
  ...
}
```

### Q38: How would you implement a blue-green deployment using Terraform?
**Answer:**
1. Use `create_before_destroy` lifecycle
2. Deploy new version alongside old
3. Update load balancer configuration
4. Verify new deployment health
5. Remove old deployment
6. Use feature flags for traffic splitting
7. Maintain separate state for each environment

### Q39: Design NSG rules for a 3-tier web application.
**Answer:**
```hcl
# Web Tier - Allow HTTP/HTTPS from internet
# App Tier - Allow from Web tier only on specific ports
# Data Tier - Allow from App tier only on database ports
# Management - Allow SSH/RDP from bastion/jumpbox subnet
```

### Q40: How would you handle a situation where Terraform state is corrupted?
**Answer:**
1. **Backup First**: Copy state file immediately
2. **Identify Issues**: Review state file for corruption
3. **Selective Refresh**: Use `terraform refresh` for specific resources
4. **Import Resources**: Re-import missing resources
5. **State Surgery**: Manually edit state (last resort)
6. **Rebuild State**: Destroy and recreate from scratch if necessary
7. **Prevention**: Implement state backup and versioning

---

*These questions cover essential concepts for enterprise Azure Landing Zone implementations using Terraform.*