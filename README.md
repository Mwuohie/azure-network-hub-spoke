# Azure Hub-and-Spoke Network with Bicep

Enterprise hub-and-spoke network topology deployed to Azure using modular Bicep templates. Demonstrates VNet peering, Azure Bastion for secure remote access, and network isolation between spokes.

## Architecture
                ┌────────────────────────┐
                │      HUB VNet          │
                │    10.0.0.0/16         │
                │                        │
                │  ┌──────────────────┐  │
                │  │ AzureBastionSubnet│  │
                │  │   10.0.0.0/26    │  │
                │  │    (Bastion)     │  │
                │  └──────────────────┘  │
                │  ┌──────────────────┐  │
                │  │SharedServicesSubnet│  │
                │  │   10.0.1.0/24    │  │
                │  └──────────────────┘  │
                └──────────┬─────────────┘
                           │ VNet Peering (bidirectional)
          ┌────────────────┼────────────────┐
          │                                 │
┌─────────▼──────────┐              ┌───────▼──────────┐
│  SPOKE 01 VNet      │              │  SPOKE 02 VNet   │
│  10.1.0.0/16        │              │  10.2.0.0/16     │
│                     │              │                  │
│  subnet-workload    │              │  subnet-workload │
│  10.1.1.0/24        │              │  10.2.1.0/24    │
│  + NSG (RDP from    │              │  + NSG (RDP from │
│    Bastion only)    │              │    Bastion only) │
│                     │              │                  │
│  vm-spoke-01        │              │  vm-spoke-02     │
│  Windows Server     │              │  Windows Server  │
│  (private IP only)  │              │  (private IP only)│
└─────────────────────┘              └──────────────────┘


## Components

- **Hub VNet** (`10.0.0.0/16`): Contains Azure Bastion for centralised secure access to spoke VMs
- **Azure Bastion**: Basic SKU, provides browser-based RDP/SSH without exposing VMs to the internet
- **Spoke VNets**: Independent networks (`10.1.0.0/16`, `10.2.0.0/16`) with workload subnets and NSGs
- **VNet Peering**: Bidirectional peerings between hub and each spoke enable hub↔spoke connectivity
- **NSGs on spokes**: Restrict inbound RDP to traffic sourced from the Bastion subnet only
- **Windows Server 2019 VMs**: One per spoke, no public IPs — accessible only via Bastion

## Design Decisions

**Hub-and-spoke over full mesh**
- Simpler routing and easier to reason about at scale
- Each spoke only needs one peering (to the hub) rather than N-1 peerings
- Standard enterprise pattern for centralised security services

**Spoke isolation**
- Spokes cannot communicate directly with each other by design
- Verified via `Test-NetConnection` from spoke-01 to spoke-02 — correctly fails
- Cross-spoke communication would require either full mesh peering or hub-based routing through a firewall/NVA

**No public IPs on workloads**
- All spoke VMs are private-IP only
- Access exclusively via Azure Bastion in the hub
- Eliminates public attack surface on workloads

**Modular Bicep design**
- Reusable modules: `hub-network`, `spoke-network`, `peering`, `bastion`, `vm`
- Adding a third spoke = three additional module calls in `main.bicep`, no changes to modules

## Module Structure


## IP Address Plan

| Resource            | CIDR              | Notes                              |
|---------------------|-------------------|------------------------------------|
| Hub VNet            | `10.0.0.0/16`     | Reserved for shared services       |
| AzureBastionSubnet  | `10.0.0.0/26`     | Bastion minimum size, name required by Azure |
| SharedServicesSubnet| `10.0.1.0/24`     | For future shared services         |
| Spoke 01 VNet       | `10.1.0.0/16`     | Isolated from other spokes         |
| Spoke 01 workload   | `10.1.1.0/24`     |                                    |
| Spoke 02 VNet       | `10.2.0.0/16`     | Isolated from other spokes         |
| Spoke 02 workload   | `10.2.1.0/24`     |                                    |

Address space reserves `10.x.0.0/16` per environment allowing scaling to 99 spokes without CIDR overlap.

## Deployment

**Prerequisites:**
- Azure CLI with Bicep extension
- Contributor role on target subscription or resource group
- Resource group created

**Deploy:**
```powershell
$rg = "rg-hub-spoke-lab"
az group create --name $rg --location australiaeast

az deployment group validate --resource-group $rg --template-file main.bicep --parameters adminPassword='YourStrongPassword'

az deployment group what-if --resource-group $rg --template-file main.bicep --parameters adminPassword='YourStrongPassword'

az deployment group create --resource-group $rg --template-file main.bicep --parameters adminPassword='YourStrongPassword'
```

**Verify:**
```powershell
# Check all resources deployed
az resource list --resource-group $rg -o table

# Verify peering connected on both sides
az network vnet peering list --resource-group $rg --vnet-name vnet-hub -o table

# Confirm VMs running
az vm list --resource-group $rg --show-details -o table
```

**Connect to spoke VMs:**
- Azure Portal → search for `vm-spoke-01` → Connect → Bastion
- Credentials: `azureadminuser` / your admin password

**Tear down:**
```powershell
az group delete --name $rg --yes --no-wait
```

## Cost

Approximate hourly cost while running:
- Bastion (Basic): ~$0.19/hour
- 2x Standard_B2s Windows VMs: ~$0.20/hour combined
- Networking (VNets, peering, NSGs): negligible
- **Total: ~$0.40/hour**

Tear down when not in use — Bastion is the expensive component and adds up quickly if left running.

## Production Considerations

This lab implements a single-region, non-zone-redundant hub-and-spoke topology for learning purposes. Production deployments would extend it with:

**Availability**
- Standard SKU Bastion for zone redundancy
- Standard SKU public IPs (zone-redundant)
- Distribute spoke VMs across availability zones using the `zones` property
- Consider Azure Firewall Premium in hub for centralised security with zone redundancy

**Disaster Recovery**
- Deploy identical infrastructure to secondary region via the same Bicep templates
- Implement Azure Site Recovery for VM replication
- Configure Traffic Manager or Front Door for regional failover
- Test DR failover procedures regularly

**Monitoring & Observability**
- Enable diagnostic settings on all resources → Log Analytics workspace
- Configure alerts on connectivity, availability, and cost thresholds
- Deploy Network Watcher for topology visualisation and connection monitoring

**Security Enhancements**
- Add Azure Firewall or NVA in hub for centralised egress control and inter-spoke inspection
- Enable DDoS Protection Standard on hub VNet
- Use Private Endpoints for PaaS services accessed from spokes
- Implement Just-In-Time VM access via Defender for Cloud
- Store VM admin credentials in Key Vault, not deployment parameters
- Consider Azure Bastion Standard for session recording and IP-based restrictions

**Automation**
- GitHub Actions or Azure DevOps pipeline for automated deployment
- OIDC federation instead of stored service principal credentials
- Environment approval gates for production deployments
- What-if analysis in pull request checks

## Tested Behaviour

- ✅ Bastion in hub → spoke-01 VM (RDP successful)
- ✅ Bastion in hub → spoke-02 VM (RDP successful)
- ✅ Spoke-01 → Spoke-02 direct traffic (fails as designed — no direct peering)
- ✅ Peering state `Connected` and `FullyInSync` on both sides
- ✅ NSG rules correctly restrict RDP to Bastion subnet source

## References

- [Azure hub-spoke network architecture](https://learn.microsoft.com/en-us/azure/architecture/networking/architecture/hub-spoke)
- [Azure Bastion documentation](https://learn.microsoft.com/en-us/azure/bastion/)
- [VNet peering](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview)
- [Bicep documentation](https://learn.microsoft.com/en-us/azure/azure-resource-manager/bicep/)