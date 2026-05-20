targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireStorageHttpsOnly 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-storage-https-only'
  properties: {
    displayName: 'Deny — Storage accounts without HTTPS-only enforcement'
    description: 'Denies creation of Storage accounts where supportsHttpsTrafficOnly is false. CIS Microsoft Azure Foundations Benchmark v2 §3.1; MCSB DP-3; NIST CSF v2 PR.DS-02 (data-in-transit protection).'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Storage'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '3.1'
      mcsb: 'DP-3'
      nistCsf: 'PR.DS-02'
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
            equals: 'Microsoft.Storage/storageAccounts'
          }
          {
            field: 'Microsoft.Storage/storageAccounts/supportsHttpsTrafficOnly'
            notEquals: true
          }
        ]
      }
      then: {
        effect: '[parameters(\'effect\')]'
      }
    }
  }
}

output policyDefinitionId string = requireStorageHttpsOnly.id
