targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireAppServiceHttpsOnly 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-appservice-https-only'
  properties: {
    displayName: 'Deny — App Service without HTTPS-only enforcement'
    description: 'Denies creation of App Service / Function App / Logic App resources where httpsOnly is false. CIS Microsoft Azure Foundations Benchmark v2 §9.1; MCSB DP-3; NIST CSF v2 PR.DS-02.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'App Service'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '9.1'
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
            equals: 'Microsoft.Web/sites'
          }
          {
            field: 'Microsoft.Web/sites/httpsOnly'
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

output policyDefinitionId string = requireAppServiceHttpsOnly.id
