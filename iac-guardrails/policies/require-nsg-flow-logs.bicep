targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireNsgFlowLogs 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'audit-nsg-flow-logs'
  properties: {
    displayName: 'AuditIfNotExists — NSG flow logs must be enabled'
    description: 'Audits Network Security Groups that do not have flow logs enabled. NSG flow logs export connection metadata for Sentinel ingestion and post-incident forensics. CIS Microsoft Azure Foundations Benchmark v2 §6.5; MCSB LT-4; NIST CSF v2 DE.CM-01 / DE.AE-03.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Network'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '6.5'
      mcsb: 'LT-4'
      nistCsf: 'DE.CM-01'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'AuditIfNotExists'
        allowedValues: ['AuditIfNotExists', 'Disabled']
        metadata: {
          displayName: 'Effect'
        }
      }
    }
    policyRule: {
      if: {
        field: 'type'
        equals: 'Microsoft.Network/networkSecurityGroups'
      }
      then: {
        effect: '[parameters(\'effect\')]'
        details: {
          type: 'Microsoft.Network/networkWatchers/flowLogs'
          existenceScope: 'Subscription'
          existenceCondition: {
            allOf: [
              {
                field: 'Microsoft.Network/networkWatchers/flowLogs/enabled'
                equals: true
              }
              {
                field: 'Microsoft.Network/networkWatchers/flowLogs/targetResourceId'
                equals: '[concat(subscription().id, \'/resourceGroups/\', resourceGroup().name, \'/providers/Microsoft.Network/networkSecurityGroups/\', field(\'name\'))]'
              }
            ]
          }
        }
      }
    }
  }
}

output policyDefinitionId string = requireNsgFlowLogs.id
