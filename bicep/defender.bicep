// Enable Microsoft Defender for Cloud plans (subscription scope).
// Deploy:  az deployment sub create -l <location> -f bicep/defender.bicep
targetScope = 'subscription'

@allowed([ 'Free', 'Standard' ])
@description('Defender plan tier. Standard = paid protection; Free = posture only.')
param tier string = 'Standard'

var plans = [
  'VirtualMachines'
  'StorageAccounts'
  'KeyVaults'
  'Arm'
  'Containers'
]

resource pricing 'Microsoft.Security/pricings@2024-01-01' = [for plan in plans: {
  name: plan
  properties: {
    pricingTier: tier
  }
}]
