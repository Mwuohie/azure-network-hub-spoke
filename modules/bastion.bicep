//===========================================================================
// Module: Azure Bastion
// Deploys Bastion host with static public IP
// Must be deployed to a subnet named exactly "AzureBastionSubnet"
//===========================================================================

//--------INPUTS-----------------------------------------------------------------
param location string
param bastionSubnetId string
param bastionName string = 'bastion-hub'

//--------VARIABLES-----------------------------------------------------------------
var publicIpName = 'pip-${bastionName}'

//--------PUBLIC IP FOR BASTION-----------------------------------------------------------------
resource publicIp 'Microsoft.Network/publicIPAddresses@2023-05-01' = {
  name: publicIpName
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

//--------AZURE BASTION-----------------------------------------------------------------
resource bastion 'Microsoft.Network/bastionHosts@2023-05-01' = {
  name: bastionName
  location: location
  sku: {
    name: 'Basic'
  }
  properties: {
    ipConfigurations: [
      {
        name: 'IpConf'
        properties: {
          subnet: {
            id: bastionSubnetId
          }
          publicIPAddress: {
            id: publicIp.id
          }
        }
      }
    ]
  }
}

//--------OUTPUTS-----------------------------------------------------------------
output bastionName string = bastion.name
output publicIpAddress string = publicIp.properties.ipAddress
