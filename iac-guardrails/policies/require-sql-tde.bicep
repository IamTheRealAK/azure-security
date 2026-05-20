targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource requireSqlTde 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-sql-tde'
  properties: {
    displayName: 'DeployIfNotExists — Transparent Data Encryption (TDE) on Azure SQL Databases'
    description: 'Deploys TDE on any Azure SQL Database where it is not enabled. CIS Microsoft Azure Foundations Benchmark v2 §4.2.1; MCSB DP-3; NIST CSF v2 PR.DS-01 (data-at-rest protection).'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'SQL'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '4.2.1'
      mcsb: 'DP-3'
      nistCsf: 'PR.DS-01'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'DeployIfNotExists'
        allowedValues: ['DeployIfNotExists', 'AuditIfNotExists', 'Disabled']
        metadata: {
          displayName: 'Effect'
        }
      }
    }
    policyRule: {
      if: {
        field: 'type'
        equals: 'Microsoft.Sql/servers/databases'
      }
      then: {
        effect: '[parameters(\'effect\')]'
        details: {
          type: 'Microsoft.Sql/servers/databases/transparentDataEncryption'
          name: 'current'
          roleDefinitionIds: [
            '/providers/Microsoft.Authorization/roleDefinitions/9b7fa17d-e63e-47b0-bb0a-15c516ac86ec'
          ]
          existenceCondition: {
            field: 'Microsoft.Sql/transparentDataEncryption.state'
            equals: 'Enabled'
          }
          deployment: {
            properties: {
              mode: 'incremental'
              template: {
                '$schema': 'https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#'
                contentVersion: '1.0.0.0'
                parameters: {
                  serverName: {
                    type: 'string'
                  }
                  databaseName: {
                    type: 'string'
                  }
                }
                resources: [
                  {
                    type: 'Microsoft.Sql/servers/databases/transparentDataEncryption'
                    apiVersion: '2021-11-01'
                    name: '[concat(parameters(\'serverName\'), \'/\', parameters(\'databaseName\'), \'/current\')]'
                    properties: {
                      state: 'Enabled'
                    }
                  }
                ]
              }
              parameters: {
                serverName: {
                  value: '[first(split(field(\'fullName\'), \'/\'))]'
                }
                databaseName: {
                  value: '[last(split(field(\'fullName\'), \'/\'))]'
                }
              }
            }
          }
        }
      }
    }
  }
}

output policyDefinitionId string = requireSqlTde.id
