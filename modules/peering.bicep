//===========================================================================
// Module: VNet Peering
// Creates bidirectional peering between hub VNet and one spoke VNet
// Must be called once per spoke
//===========================================================================

//--------INPUTS-----------------------------------------------------------------
param hubVnetName string
param hubVnetId string
param spokeVnetName string
param spokeVnetId string

//--------HUB TO SPOKE PEERING-----------------------------------------------------------------
resource hubToSpokePeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  name: '${hubVnetName}/peering-to-${spokeVnetName}'
  properties: {
    remoteVirtualNetwork: {
      id: spokeVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

//--------SPOKE TO HUB PEERING-----------------------------------------------------------------
resource spokeToHubPeering 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2023-05-01' = {
  name: '${spokeVnetName}/peering-to-${hubVnetName}'
  properties: {
    remoteVirtualNetwork: {
      id: hubVnetId
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: false
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

