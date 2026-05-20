targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource auditKeyVaultPublic 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'audit-keyvault-public-network'
  properties: {
    displayName: 'Audit — Key Vault with public network access enabled'
    description: 'Audits Key Vaults that have public network access enabled or do not deny public traffic by default. Production Key Vaults should be reachable via Private Endpoint only. Aligns with MCSB NS-2 / DP-8 and CIS Azure 8.5.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Key Vault'
      source: 'azure-security/iac-guardrails'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'Audit'
        allowedValues: [
          'Audit'
          'Deny'
          'Disabled'
        ]
        metadata: {
          displayName: 'Effect'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            equals: 'Microsoft.KeyVault/vaults'
          }
          {
            anyOf: [
              {
                field: 'Microsoft.KeyVault/vaults/publicNetworkAccess'
                equals: 'Enabled'
              }
              {
                field: 'Microsoft.KeyVault/vaults/networkAcls.defaultAction'
                notEquals: 'Deny'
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

output policyDefinitionId string = auditKeyVaultPublic.id
