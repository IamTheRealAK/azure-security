targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireSqlAuditing 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-sql-auditing'
  properties: {
    displayName: 'AuditIfNotExists — Azure SQL Server auditing must be enabled'
    description: 'Audits Azure SQL Servers that do not have server-level auditing enabled. CIS Microsoft Azure Foundations Benchmark v2 §4.1.1; MCSB LT-3; NIST CSF v2 DE.CM-01 / DE.CM-06.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'SQL'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '4.1.1'
      mcsb: 'LT-3'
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
        equals: 'Microsoft.Sql/servers'
      }
      then: {
        effect: '[parameters(\'effect\')]'
        details: {
          type: 'Microsoft.Sql/servers/auditingSettings'
          name: 'default'
          existenceCondition: {
            field: 'Microsoft.Sql/servers/auditingSettings/state'
            equals: 'Enabled'
          }
        }
      }
    }
  }
}

output policyDefinitionId string = requireSqlAuditing.id
