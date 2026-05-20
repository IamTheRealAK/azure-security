targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireAppServiceMinTls12 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-appservice-min-tls12'
  properties: {
    displayName: 'Audit — App Service permitting TLS below 1.2'
    description: 'Audits App Service / Function App / Logic App configurations where minTlsVersion is below 1.2. CIS Microsoft Azure Foundations Benchmark v2 §9.2; MCSB DP-3; NIST CSF v2 PR.DS-02.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'App Service'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '9.2'
      mcsb: 'DP-3'
      nistCsf: 'PR.DS-02'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'Audit'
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
            equals: 'Microsoft.Web/sites/config'
          }
          {
            field: 'name'
            equals: 'web'
          }
          {
            anyOf: [
              {
                field: 'Microsoft.Web/sites/config/web.minTlsVersion'
                exists: 'false'
              }
              {
                field: 'Microsoft.Web/sites/config/web.minTlsVersion'
                less: '1.2'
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

output policyDefinitionId string = requireAppServiceMinTls12.id
