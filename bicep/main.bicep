// Azure Security Lab - secure-by-default baseline environment (resource-group scope).
// Deploy:  az deployment group create -g <rg> -f bicep/main.bicep -p adminObjectId=<your-oid>
targetScope = 'resourceGroup'

@description('Location for all resources.')
param location string = resourceGroup().location

@description('Short name prefix.')
param namePrefix string = 'soclab'

@description('Entra object id of the admin to grant Key Vault Secrets access (optional).')
param adminObjectId string = ''

var suffix = uniqueString(resourceGroup().id)

// ---- Central logging: Log Analytics workspace ------------------------------
resource law 'Microsoft.OperationalInsights/workspaces@2023-09-01' = {
  name: '${namePrefix}-law-${suffix}'
  location: location
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 90
    features: { enableLogAccessUsingOnlyResourcePermissions: true }
  }
}

// ---- Storage account: secure by default ------------------------------------
resource storage 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: take('${namePrefix}st${suffix}', 24)
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true       // no plaintext HTTP
    allowBlobPublicAccess: false         // no anonymous blob access
    allowSharedKeyAccess: false          // force Entra ID auth, not account keys
    publicNetworkAccess: 'Disabled'
    networkAcls: { defaultAction: 'Deny', bypass: 'AzureServices' }
  }
}

// ---- Key Vault: RBAC, soft delete, purge protection, private --------------
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: take('${namePrefix}-kv-${suffix}', 24)
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: { family: 'A', name: 'standard' }
    enableRbacAuthorization: true
    enableSoftDelete: true
    softDeleteRetentionInDays: 90
    enablePurgeProtection: true
    publicNetworkAccess: 'Disabled'
    networkAcls: { defaultAction: 'Deny', bypass: 'AzureServices' }
  }
}

// Grant the admin "Key Vault Secrets User" via RBAC (only if an object id is supplied)
var kvSecretsUser = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6')
resource kvRbac 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(adminObjectId)) {
  name: guid(kv.id, adminObjectId, kvSecretsUser)
  scope: kv
  properties: {
    roleDefinitionId: kvSecretsUser
    principalId: adminObjectId
    principalType: 'User'
  }
}

// ---- Network Security Group: deny-by-default, block RDP/SSH from internet ---
resource nsg 'Microsoft.Network/networkSecurityGroups@2023-11-01' = {
  name: '${namePrefix}-nsg-${suffix}'
  location: location
  properties: {
    securityRules: [
      {
        name: 'Deny-RDP-From-Internet'
        properties: {
          priority: 100, direction: 'Inbound', access: 'Deny', protocol: 'Tcp'
          sourceAddressPrefix: 'Internet', destinationAddressPrefix: '*'
          sourcePortRange: '*', destinationPortRange: '3389'
        }
      }
      {
        name: 'Deny-SSH-From-Internet'
        properties: {
          priority: 110, direction: 'Inbound', access: 'Deny', protocol: 'Tcp'
          sourceAddressPrefix: 'Internet', destinationAddressPrefix: '*'
          sourcePortRange: '*', destinationPortRange: '22'
        }
      }
    ]
  }
}

// ---- Diagnostics: ship resource logs to Log Analytics ----------------------
resource storageDiag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: storage
  name: 'to-law'
  properties: {
    workspaceId: law.id
    metrics: [ { category: 'AllMetrics', enabled: true } ]
  }
}

output workspaceId string = law.id
output storageAccountName string = storage.name
output keyVaultName string = kv.name
output nsgName string = nsg.name
