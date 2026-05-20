targetScope = 'managementGroup'

@description('Management Group ID where the initiative and member policies are created.')
param managementGroupId string

module denyPublicStorage 'policies/deny-public-storage.bicep' = {
  name: 'deny-public-storage'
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

resource initiative 'Microsoft.Authorization/policySetDefinitions@2023-04-01' = {
  name: 'zerotrust-baseline'
  properties: {
    displayName: 'Zero Trust Baseline — storage / disk / Key Vault preventive controls'
    description: 'Bundles preventive policies for the highest-frequency Azure data-plane exposure paths. Deploy as Audit first, promote to Deny after 14-day baseline review.'
    policyType: 'Custom'
    metadata: {
      version: '1.0.0'
      category: 'Security Center'
      source: 'azure-security/iac-guardrails'
    }
    parameters: {
      storageEffect: {
        type: 'String'
        defaultValue: 'Deny'
        allowedValues: ['Audit', 'Deny', 'Disabled']
        metadata: {
          displayName: 'Effect — public storage'
        }
      }
      diskEffect: {
        type: 'String'
        defaultValue: 'Deny'
        allowedValues: ['Audit', 'Deny', 'Disabled']
        metadata: {
          displayName: 'Effect — unencrypted disks'
        }
      }
      keyVaultEffect: {
        type: 'String'
        defaultValue: 'Audit'
        allowedValues: ['Audit', 'Deny', 'Disabled']
        metadata: {
          displayName: 'Effect — public Key Vault'
        }
      }
    }
    policyDefinitions: [
      {
        policyDefinitionReferenceId: 'denyPublicStorage'
        policyDefinitionId: denyPublicStorage.outputs.policyDefinitionId
        parameters: {
          effect: {
            value: '[parameters(\'storageEffect\')]'
          }
        }
      }
      {
        policyDefinitionReferenceId: 'denyUnencryptedDisks'
        policyDefinitionId: denyUnencryptedDisks.outputs.policyDefinitionId
        parameters: {
          effect: {
            value: '[parameters(\'diskEffect\')]'
          }
        }
      }
      {
        policyDefinitionReferenceId: 'auditKeyVaultPublic'
        policyDefinitionId: auditKeyVaultPublic.outputs.policyDefinitionId
        parameters: {
          effect: {
            value: '[parameters(\'keyVaultEffect\')]'
          }
        }
      }
    ]
  }
}

output initiativeId string = initiative.id
