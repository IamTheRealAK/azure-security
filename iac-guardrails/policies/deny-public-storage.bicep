targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource denyPublicStorage 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'deny-public-storage'
  properties: {
    displayName: 'Deny — Azure Storage accounts with public network or blob public access'
    description: 'Denies creation or update of Azure Storage accounts that allow public blob access or have public network access enabled. Aligns with MCSB DP-2 and CIS Azure 3.7 / 3.8.'
    policyType: 'Custom'
    mode: 'All'
    metadata: {
      version: '1.0.0'
      category: 'Storage'
      source: 'azure-security/iac-guardrails'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'Deny'
        allowedValues: [
          'Audit'
          'Deny'
          'Disabled'
        ]
        metadata: {
          displayName: 'Effect'
          description: 'Audit logs non-compliance. Deny blocks deployment.'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            equals: 'Microsoft.Storage/storageAccounts'
          }
          {
            anyOf: [
              {
                field: 'Microsoft.Storage/storageAccounts/allowBlobPublicAccess'
                equals: true
              }
              {
                field: 'Microsoft.Storage/storageAccounts/publicNetworkAccess'
                equals: 'Enabled'
              }
            ]
          }
        ]
      }
      then: {
        effect: '[parameters(\'effect\')]'
      }
    }
  }
}

output policyDefinitionId string = denyPublicStorage.id
