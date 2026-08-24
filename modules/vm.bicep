//===========================================================================
// Module: Windows VM
// Deploys a Windows Server VM with NIC in the given subnet
// No public IP — accessed via Bastion in hub
//===========================================================================

//--------INPUTS-----------------------------------------------------------------
param location string
param vmName string
param subnetId string
param adminUsername string
@secure()
param adminPassword string
param vmSize string = 'Standard_B2s'

//--------VARIABLES-----------------------------------------------------------------
var nicName = 'nic-${vmName}'

//--------NETWORK INTERFACE-----------------------------------------------------------------
resource nic 'Microsoft.Network/networkInterfaces@2023-05-01' = {
  name: nicName
  location: location
  properties: {
    ipConfigurations: [
      {
        name: 'ipconfig1'
        properties: {
          subnet: {
            id: subnetId
          }
          privateIPAllocationMethod: 'Dynamic'
        }
      }
    ]
  }
}

//--------VIRTUAL MACHINE-----------------------------------------------------------------
resource vm 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      adminPassword: adminPassword
    }
    storageProfile: {
      imageReference: {
        publisher: 'MicrosoftWindowsServer'
        offer: 'WindowsServer'
        sku: '2019-Datacenter'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Standard_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
        }
      ]
    }
  }
}

//--------OUTPUTS-----------------------------------------------------------------
output vmName string = vm.name
output vmPrivateIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
