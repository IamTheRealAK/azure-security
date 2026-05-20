targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireKeyVaultSoftDelete 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-keyvault-soft-delete'
  properties: {
    displayName: 'Deny — Key Vault without soft-delete enabled'
    description: 'Denies creation of Key Vaults that do not have soft-delete enabled. CIS Microsoft Azure Foundations Benchmark v2 §8.1; MCSB BR-2; NIST CSF v2 PR.DS-11 / RC.RP-03.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Key Vault'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '8.1'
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
                field: 'Microsoft.KeyVault/vaults/enableSoftDelete'
                exists: 'false'
              }
              {
                field: 'Microsoft.KeyVault/vaults/enableSoftDelete'
                equals: false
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

output policyDefinitionId string = requireKeyVaultSoftDelete.id
