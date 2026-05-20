targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireKeyVaultPurgeProtection 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-keyvault-purge-protection'
  properties: {
    displayName: 'Deny — Key Vault without purge protection enabled'
    description: 'Denies creation of Key Vaults that do not have purge protection enabled. Purge protection prevents permanent deletion during the soft-delete retention window. CIS Microsoft Azure Foundations Benchmark v2 §8.2; MCSB BR-2; NIST CSF v2 PR.DS-11.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Key Vault'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '8.2'
      mcsb: 'BR-2'
      nistCsf: 'PR.DS-11'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'Deny'
        allowedValues: ['Audit', 'Deny', 'Disabled']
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
                field: 'Microsoft.KeyVault/vaults/enablePurgeProtection'
                exists: 'false'
              }
              {
                field: 'Microsoft.KeyVault/vaults/enablePurgeProtection'
                notEquals: true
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

output policyDefinitionId string = requireKeyVaultPurgeProtection.id
