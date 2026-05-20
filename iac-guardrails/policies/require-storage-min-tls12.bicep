targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireStorageMinTls12 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-storage-min-tls12'
  properties: {
    displayName: 'Deny — Storage accounts permitting TLS below 1.2'
    description: 'Denies creation of Storage accounts where minimumTlsVersion is below TLS1_2. CIS Microsoft Azure Foundations Benchmark v2 §3.15; MCSB DP-3; NIST CSF v2 PR.DS-02.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Storage'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '3.15'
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
            anyOf: [
              {
                field: 'Microsoft.Storage/storageAccounts/minimumTlsVersion'
                exists: 'false'
              }
              {
                field: 'Microsoft.Storage/storageAccounts/minimumTlsVersion'
                notIn: [
                  'TLS1_2'
                  'TLS1_3'
                ]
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

output policyDefinitionId string = requireStorageMinTls12.id
