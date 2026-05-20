targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

@description('Resource ID of the Log Analytics workspace receiving diagnostic settings.')
param logAnalyticsWorkspaceId string = ''

resource requireKvDiagnostics 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'require-keyvault-diagnostic-settings'
  properties: {
    displayName: 'DeployIfNotExists — Diagnostic settings on Key Vault to Log Analytics'
    description: 'Deploys diagnostic settings on Key Vaults exporting AuditEvent + AzurePolicyEvaluationDetails categories to a Log Analytics workspace. Required for Sentinel detection coverage. CIS Microsoft Azure Foundations Benchmark v2 §5.1.5; MCSB LT-4; NIST CSF v2 DE.CM-01 / PR.PT-01.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Key Vault'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '5.1.5'
      mcsb: 'LT-4'
      nistCsf: 'DE.CM-01'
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
      logAnalyticsWorkspaceId: {
        type: 'String'
        defaultValue: logAnalyticsWorkspaceId
        metadata: {
          displayName: 'Log Analytics workspace resource ID'
          strongType: 'omsWorkspace'
        }
      }
    }
    policyRule: {
      if: {
        field: 'type'
        equals: 'Microsoft.KeyVault/vaults'
      }
      then: {
        effect: '[parameters(\'effect\')]'
        details: {
          type: 'Microsoft.Insights/diagnosticSettings'
          name: 'keyvault-diag-to-laws'
          existenceCondition: {
            allOf: [
              {
                field: 'Microsoft.Insights/diagnosticSettings/workspaceId'
                equals: '[parameters(\'logAnalyticsWorkspaceId\')]'
              }
              {
                field: 'Microsoft.Insights/diagnosticSettings/logs.enabled'
                equals: true
              }
            ]
          }
          roleDefinitionIds: [
            '/providers/Microsoft.Authorization/roleDefinitions/749f88d5-cbae-40b8-bcfc-e573ddc772fa'
            '/providers/Microsoft.Authorization/roleDefinitions/92aaf0da-9dab-42b6-94a3-d43ce8d16293'
          ]
          deployment: {
            properties: {
              mode: 'incremental'
              template: {
                '$schema': 'https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#'
                contentVersion: '1.0.0.0'
                parameters: {
                  resourceName: {
                    type: 'string'
                  }
                  logAnalyticsWorkspaceId: {
                    type: 'string'
                  }
                }
                resources: [
                  {
                    type: 'Microsoft.KeyVault/vaults/providers/diagnosticSettings'
                    apiVersion: '2021-05-01-preview'
                    name: '[concat(parameters(\'resourceName\'), \'/Microsoft.Insights/keyvault-diag-to-laws\')]'
                    properties: {
                      workspaceId: '[parameters(\'logAnalyticsWorkspaceId\')]'
                      logs: [
                        {
                          categoryGroup: 'audit'
                          enabled: true
                        }
                        {
                          categoryGroup: 'allLogs'
                          enabled: true
                        }
                      ]
                      metrics: [
                        {
                          category: 'AllMetrics'
                          enabled: true
                        }
                      ]
                    }
                  }
                ]
              }
              parameters: {
                resourceName: {
                  value: '[field(\'name\')]'
                }
                logAnalyticsWorkspaceId: {
                  value: '[parameters(\'logAnalyticsWorkspaceId\')]'
                }
              }
            }
          }
        }
      }
    }
  }
}

output policyDefinitionId string = requireKvDiagnostics.id
