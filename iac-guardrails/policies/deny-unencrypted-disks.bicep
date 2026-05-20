targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource denyUnencryptedDisks 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'deny-unencrypted-disks'
  properties: {
    displayName: 'Deny — Managed disks without encryption at rest'
    description: 'Denies creation of managed disks that do not have a disk encryption set assigned. Platform-managed key (PMK) is the default; customer-managed key (CMK) is required for regulated workloads. Aligns with MCSB DP-3 and CIS Azure 7.3.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Compute'
      source: 'azure-security/iac-guardrails'
    }
    parameters: {
      effect: {
        type: 'String'
        defaultValue: 'Deny'
        allowedValues: [
          'Audit'
          'Deny'
          'Disabled'
        ]
        metadata: {
          displayName: 'Effect'
          description: 'Audit logs non-compliance. Deny blocks deployment.'
        }
      }
      requireCMK: {
        type: 'Boolean'
        defaultValue: false
        metadata: {
          displayName: 'Require customer-managed key (CMK)'
          description: 'When true, require a diskEncryptionSet (CMK). When false, allow either PMK or CMK.'
        }
      }
    }
    policyRule: {
      if: {
        allOf: [
          {
            field: 'type'
            equals: 'Microsoft.Compute/disks'
          }
          {
            anyOf: [
              {
                allOf: [
                  {
                    value: '[parameters(\'requireCMK\')]'
                    equals: true
                  }
                  {
                    field: 'Microsoft.Compute/disks/encryption.diskEncryptionSetId'
                    exists: 'false'
                  }
                ]
              }
              {
                field: 'Microsoft.Compute/disks/encryption.type'
                notIn: [
                  'EncryptionAtRestWithPlatformKey'
                  'EncryptionAtRestWithCustomerKey'
                  'EncryptionAtRestWithPlatformAndCustomerKeys'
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

output policyDefinitionId string = denyUnencryptedDisks.id
