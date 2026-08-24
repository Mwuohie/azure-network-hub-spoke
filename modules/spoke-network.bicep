//===========================================================================
// Module: Spoke Network Module
// Deploys a spoke VNet with one workload subnet and NSG
// - called once per spoke with different name/CIDR parameters-
//===========================================================================

//--------INPUTS-----------------------------------------------------------------
param location string
param spokeName string
param vnetAddressPrefix string
param subnetAddressPrefix string

//--------VARIABLES-----------------------------------------------------------------
var vnetName = 'vnet-${spokeName}'
var subnetName = 'subnet-workload'
var nsgName = 'nsg-${spokeName}'

//--------NSG-----------------------------------------------------------------
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-05-01' = {
  name: nsgName
  location: location
  properties: {
    securityRules: [
      {
        name: 'AllowBastionRDP'
        properties: {
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: '10.0.0.0/26' // AzureBastionSubnet's exact CIDR
          sourcePortRange: '*'  
          destinationPortRange: '3389' // RDP port
          destinationAddressPrefix: '*'
        }
      } 
    ]
  }
  
}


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
        name: subnetName
        properties: {
          addressPrefix: subnetAddressPrefix
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

//--------OUTPUTS-----------------------------------------------------------------
output vnetId string = vnet.id
output vnetName string = vnet.name
output subnetId string = '${vnet.id}/subnets/${subnetName}'

