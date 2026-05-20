targetScope = 'managementGroup'

@description('Management Group ID where the policy definition is created.')
param managementGroupId string

resource denyNsgInternetMgmtPorts 'Microsoft.Authorization/policyDefinitions@2023-04-01' = {
  name: 'deny-nsg-internet-mgmt-ports'
  properties: {
    displayName: 'Deny — NSG inbound rule allowing the Internet to SSH (22) or RDP (3389)'
    description: 'Denies creation of NSG security rules that allow inbound traffic from any source (0.0.0.0/0, *, Internet, or AzureCloud) to management ports SSH/22 or RDP/3389. Bastion-host or just-in-time access only. CIS Microsoft Azure Foundations Benchmark v2 §6.1 and §6.2; MCSB NS-1 / PA-2; NIST CSF v2 PR.AC-05 / PR.IR-01.'
    policyType: 'Custom'
    mode: 'Indexed'
    metadata: {
      version: '1.0.0'
      category: 'Network'
      source: 'azure-security/iac-guardrails'
      cisAzureFoundationsBenchmark: '6.1, 6.2'
      mcsb: 'NS-1, PA-2'
      nistCsf: 'PR.AC-05, PR.IR-01'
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
            equals: 'Microsoft.Network/networkSecurityGroups/securityRules'
          }
          {
            field: 'Microsoft.Network/networkSecurityGroups/securityRules/access'
            equals: 'Allow'
          }
          {
            field: 'Microsoft.Network/networkSecurityGroups/securityRules/direction'
            equals: 'Inbound'
          }
          {
            anyOf: [
              {
                field: 'Microsoft.Network/networkSecurityGroups/securityRules/sourceAddressPrefix'
                in: [
                  '*'
                  '0.0.0.0/0'
                  'Internet'
                  'Any'
                  '<nw>/0'
                  '/0'
                ]
              }
              {
                field: 'Microsoft.Network/networkSecurityGroups/securityRules/sourceAddressPrefixes[*]'
                in: [
                  '*'
                  '0.0.0.0/0'
                  'Internet'
                  'Any'
                  '/0'
                ]
              }
            ]
          }
          {
            anyOf: [
              {
                field: 'Microsoft.Network/networkSecurityGroups/securityRules/destinationPortRange'
                in: [
                  '22'
                  '3389'
                  '*'
                  '0-65535'
                ]
              }
              {
                field: 'Microsoft.Network/networkSecurityGroups/securityRules/destinationPortRanges[*]'
                in: [
                  '22'
                  '3389'
                  '*'
                  '0-65535'
                ]
              }
            ]
          }
          {
            field: 'Microsoft.Network/networkSecurityGroups/securityRules/protocol'
            in: [
              'Tcp'
              '*'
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

output policyDefinitionId string = denyNsgInternetMgmtPorts.id
