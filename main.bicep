//===========================================================================
// Main orchestrator: Hub-and-spoke network with Bastion and spoke VMs
//===========================================================================

//--------PARAMETERS-----------------------------------------------------------------
param location string = resourceGroup().location
param adminUsername string = 'azureadminuser'
@secure()
param adminPassword string

//--------HUB NETWORK-----------------------------------------------------------------
module hubNetwork 'modules/hub-network.bicep' = {
  name: 'deploy-hub-network'
  params: {
    location: location
  }
}

//--------AZURE BASTION-----------------------------------------------------------------
module bastion 'modules/bastion.bicep' = {
  name: 'deploy-bastion'
  params: {
    location: location
    bastionSubnetId: hubNetwork.outputs.bastionSubnetId
  }
}

//--------SPOKE 1 NETWORK-----------------------------------------------------------------
module spoke01Network 'modules/spoke-network.bicep' = {
  name: 'deploy-spoke-01-network'
  params: {
    location: location
    spokeName: 'spoke-01'
    vnetAddressPrefix: '10.1.0.0/16'
    subnetAddressPrefix: '10.1.1.0/24'
  }
}

//--------SPOKE 2 NETWORK-----------------------------------------------------------------
module spoke02Network 'modules/spoke-network.bicep' = {
  name: 'deploy-spoke-02-network'
  params: {
    location: location
    spokeName: 'spoke-02'
    vnetAddressPrefix: '10.2.0.0/16'
    subnetAddressPrefix: '10.2.1.0/24'
  }
}

//--------PEER SPOKE 1 <-> HUB-----------------------------------------------------------------
module peeringSpoke01 'modules/peering.bicep' = {
  name: 'deploy-peering-spoke-01'
  params: {
    hubVnetName: hubNetwork.outputs.vnetName
    hubVnetId: hubNetwork.outputs.vnetId
    spokeVnetName: spoke01Network.outputs.vnetName
    spokeVnetId: spoke01Network.outputs.vnetId
  }
}

//--------PEER SPOKE 2 <-> HUB-----------------------------------------------------------------
module peeringSpoke02 'modules/peering.bicep' = {
  name: 'deploy-peering-spoke-02'
  params: {
    hubVnetName: hubNetwork.outputs.vnetName
    hubVnetId: hubNetwork.outputs.vnetId
    spokeVnetName: spoke02Network.outputs.vnetName
    spokeVnetId: spoke02Network.outputs.vnetId
  }
}

//--------VM IN SPOKE 1-----------------------------------------------------------------
module vmSpoke01 'modules/vm.bicep' = {
  name: 'deploy-vm-spoke-01'
  params: {
    location: location
    vmName: 'vm-spoke-01'
    subnetId: spoke01Network.outputs.subnetId
    adminUsername: adminUsername
    adminPassword: adminPassword
  }
}

//--------VM IN SPOKE 2-----------------------------------------------------------------
module vmSpoke02 'modules/vm.bicep' = {
  name: 'deploy-vm-spoke-02'
  params: {
    location: location
    vmName: 'vm-spoke-02'
    subnetId: spoke02Network.outputs.subnetId
    adminUsername: adminUsername
    adminPassword: adminPassword
  }
}

//--------OUTPUTS-----------------------------------------------------------------
output hubVnetName string = hubNetwork.outputs.vnetName
output spoke01VmPrivateIp string = vmSpoke01.outputs.vmPrivateIp
output spoke02VmPrivateIp string = vmSpoke02.outputs.vmPrivateIp
output bastionName string = bastion.outputs.bastionName
output publicIpAddress string = bastion.outputs.publicIpAddress
