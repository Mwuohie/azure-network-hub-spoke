//=======================================================================
// Module: Hub Network Module
// Deploys hub VNet with AzureBastionSubnet and SharedServicesSubnet
//=======================================================================

//--------INPUTS-----------------------------------------------------------------
param location string
param vnetName string = 'vnet-hub'
param vnetAddressPrefix string = '10.0.0.0/16'
param bastionSubnetPrefix string = '10.0.0.0/26'
param sharedServicesSubnetPrefix string = '10.0.1.0/24'

//--------VIRTUAL NETWORK-----------------------------------------------------------------
resource vnet 'Microsoft.Network/virtualNetworks@2023-05-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: 'AzureBastionSubnet'
        properties: {
          addressPrefix: bastionSubnetPrefix
        }
      }
      {
        name: 'SharedServicesSubnet'
        properties: {
          addressPrefix: sharedServicesSubnetPrefix
        }
      }
    ]
  }
}

//--------OUTPUTS-----------------------------------------------------------------
output vnetId string = vnet.id
output vnetName string = vnet.name
output bastionSubnetId string = '${vnet.id}/subnets/AzureBastionSubnet'
output sharedServicesSubnetId string = '${vnet.id}/subnets/SharedServicesSubnet'

