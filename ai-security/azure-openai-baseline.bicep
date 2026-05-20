@description('Azure OpenAI account name. Must be globally unique.')
param accountName string

@description('Deployment region. Choose a region that supports the model SKU you intend to deploy.')
param location string = resourceGroup().location

@description('Log Analytics workspace resource ID for diagnostic settings export.')
param logAnalyticsWorkspaceId string

@description('Key Vault resource ID for CMK encryption.')
param keyVaultResourceId string

@description('Key Vault key name used for CMK encryption.')
param keyVaultKeyName string

@description('Subnet resource ID hosting the Private Endpoint.')
param privateEndpointSubnetId string

@description('Private DNS Zone resource ID for privatelink.openai.azure.com.')
param privateDnsZoneId string

resource userAssignedIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2023-01-31' = {
  name: '${accountName}-uami'
  location: location
}

resource keyVaultRef 'Microsoft.KeyVault/vaults@2023-07-01' existing = {
  name: last(split(keyVaultResourceId, '/'))
  scope: resourceGroup(split(keyVaultResourceId, '/')[2], split(keyVaultResourceId, '/')[4])
}

resource aoaiAccount 'Microsoft.CognitiveServices/accounts@2024-10-01' = {
  name: accountName
  location: location
  kind: 'OpenAI'
  sku: {
    name: 'S0'
  }
  identity: {
    type: 'UserAssigned'
    userAssignedIdentities: {
      '${userAssignedIdentity.id}': {}
    }
  }
  properties: {
    customSubDomainName: accountName
    publicNetworkAccess: 'Disabled'
    disableLocalAuth: true
    networkAcls: {
      defaultAction: 'Deny'
      virtualNetworkRules: []
      ipRules: []
    }
    encryption: {
      keySource: 'Microsoft.KeyVault'
      keyVaultProperties: {
        keyName: keyVaultKeyName
        keyVaultUri: keyVaultRef.properties.vaultUri
        identityClientId: userAssignedIdentity.properties.clientId
      }
    }
    restrictOutboundNetworkAccess: true
  }
}

resource privateEndpoint 'Microsoft.Network/privateEndpoints@2023-11-01' = {
  name: '${accountName}-pe'
  location: location
  properties: {
    subnet: {
      id: privateEndpointSubnetId
    }
    privateLinkServiceConnections: [
      {
        name: '${accountName}-plsc'
        properties: {
          privateLinkServiceId: aoaiAccount.id
          groupIds: [
            'account'
          ]
        }
      }
    ]
  }
}

resource peDnsZoneGroup 'Microsoft.Network/privateEndpoints/privateDnsZoneGroups@2023-11-01' = {
  name: 'default'
  parent: privateEndpoint
  properties: {
    privateDnsZoneConfigs: [
      {
        name: 'privatelink-openai-azure-com'
        properties: {
          privateDnsZoneId: privateDnsZoneId
        }
      }
    ]
  }
}

resource diagnosticSettings 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: aoaiAccount
  name: '${accountName}-diag-to-laws'
  properties: {
    workspaceId: logAnalyticsWorkspaceId
    logs: [
      {
        categoryGroup: 'audit'
        enabled: true
      }
      {
        category: 'RequestResponse'
        enabled: true
      }
      {
        category: 'Trace'
        enabled: true
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
      }
    ]
  }
}

output accountId string = aoaiAccount.id
output userAssignedIdentityId string = userAssignedIdentity.id
output privateEndpointId string = privateEndpoint.id
