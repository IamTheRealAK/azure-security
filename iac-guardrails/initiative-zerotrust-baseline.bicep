targetScope = 'managementGroup'

@description('Management Group ID where the initiative and member policies are created.')
param managementGroupId string

@description('Resource ID of the Log Analytics workspace receiving Key Vault diagnostic settings.')
param logAnalyticsWorkspaceId string = ''

module denyPublicStorage 'policies/deny-public-storage.bicep' = {
  name: 'deny-public-storage'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireStorageHttpsOnly 'policies/require-storage-https-only.bicep' = {
  name: 'require-storage-https-only'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireStorageMinTls12 'policies/require-storage-min-tls12.bicep' = {
  name: 'require-storage-min-tls12'
  params: {
    managementGroupId: managementGroupId
  }
}

module denyUnencryptedDisks 'policies/deny-unencrypted-disks.bicep' = {
  name: 'deny-unencrypted-disks'
  params: {
    managementGroupId: managementGroupId
  }
}

module auditKeyVaultPublic 'policies/require-private-endpoint-keyvault.bicep' = {
  name: 'audit-keyvault-public'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireKvSoftDelete 'policies/require-keyvault-soft-delete.bicep' = {
  name: 'require-kv-soft-delete'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireKvPurgeProtection 'policies/require-keyvault-purge-protection.bicep' = {
  name: 'require-kv-purge-protection'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireKvDiagnostics 'policies/require-keyvault-diagnostic-settings.bicep' = {
  name: 'require-kv-diagnostics'
  params: {
    managementGroupId: managementGroupId
    logAnalyticsWorkspaceId: logAnalyticsWorkspaceId
  }
}

module denyNsgMgmtPorts 'policies/deny-nsg-internet-mgmt-ports.bicep' = {
  name: 'deny-nsg-mgmt-ports'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireNsgFlowLogs 'policies/require-nsg-flow-logs.bicep' = {
  name: 'require-nsg-flow-logs'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireSqlTde 'policies/require-sql-tde.bicep' = {
  name: 'require-sql-tde'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireSqlAuditing 'policies/require-sql-auditing.bicep' = {
  name: 'require-sql-auditing'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireAppServiceHttpsOnly 'policies/require-appservice-https-only.bicep' = {
  name: 'require-appsvc-https-only'
  params: {
    managementGroupId: managementGroupId
  }
}

module requireAppServiceMinTls 'policies/require-appservice-min-tls12.bicep' = {
  name: 'require-appsvc-min-tls'
  params: {
    managementGroupId: managementGroupId
  }
}

resource initiative 'Microsoft.Authorization/policySetDefinitions@2023-04-01' = {
  name: 'zerotrust-baseline'
  properties: {
    displayName: 'Zero Trust Baseline — CIS Azure v2 + MCSB + NIST CSF v2 mapped preventive controls'
    description: 'Bundles 14 preventive and detective policies covering Storage, Compute disks, Key Vault, Networking (NSG), SQL, and App Service. Each member policy maps to CIS Microsoft Azure Foundations Benchmark v2, Microsoft Cloud Security Benchmark, and NIST CSF v2. Deploy as Audit first; promote Deny effects after 14-day baseline review.'
    policyType: 'Custom'
    metadata: {
      version: '2.0.0'
      category: 'Security Center'
      source: 'azure-security/iac-guardrails'
      standards: 'CIS Azure Foundations Benchmark v2, Microsoft Cloud Security Benchmark v1, NIST CSF v2'
    }
    parameters: {
      logAnalyticsWorkspaceId: {
        type: 'String'
        defaultValue: logAnalyticsWorkspaceId
        metadata: {
          displayName: 'Log Analytics workspace resource ID'
          strongType: 'omsWorkspace'
        }
      }
    }
    policyDefinitions: [
      {
        policyDefinitionReferenceId: 'denyPublicStorage'
        policyDefinitionId: denyPublicStorage.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireStorageHttpsOnly'
        policyDefinitionId: requireStorageHttpsOnly.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireStorageMinTls12'
        policyDefinitionId: requireStorageMinTls12.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'denyUnencryptedDisks'
        policyDefinitionId: denyUnencryptedDisks.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'auditKeyVaultPublic'
        policyDefinitionId: auditKeyVaultPublic.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireKvSoftDelete'
        policyDefinitionId: requireKvSoftDelete.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireKvPurgeProtection'
        policyDefinitionId: requireKvPurgeProtection.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireKvDiagnostics'
        policyDefinitionId: requireKvDiagnostics.outputs.policyDefinitionId
        parameters: {
          logAnalyticsWorkspaceId: {
            value: '[parameters(\'logAnalyticsWorkspaceId\')]'
          }
        }
      }
      {
        policyDefinitionReferenceId: 'denyNsgMgmtPorts'
        policyDefinitionId: denyNsgMgmtPorts.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireNsgFlowLogs'
        policyDefinitionId: requireNsgFlowLogs.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireSqlTde'
        policyDefinitionId: requireSqlTde.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireSqlAuditing'
        policyDefinitionId: requireSqlAuditing.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireAppServiceHttpsOnly'
        policyDefinitionId: requireAppServiceHttpsOnly.outputs.policyDefinitionId
      }
      {
        policyDefinitionReferenceId: 'requireAppServiceMinTls'
        policyDefinitionId: requireAppServiceMinTls.outputs.policyDefinitionId
      }
    ]
  }
}

output initiativeId string = initiative.id
