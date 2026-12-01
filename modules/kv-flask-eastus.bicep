param location string = resourceGroup().location

// Globally-unique name prefix derived from the plan name 'kv-flask-eastus' (sanitized & truncated)
param namePrefix string = 'kvflask'

@description('Principal IDs that should receive the KeyVaultSecretsUser role on this vault')
param keyVaultSecretsUserPrincipalIds array = []

// Dependency input from the app module (no default - dependency inputs are exceptions)
param appFlaskEastusPrincipalId string

param tags object = {}

var vaultName = '${namePrefix}${uniqueString(resourceGroup().id)}'

// Combine provided principal IDs and the single app principalId, filtering out empty entries
var combinedPrincipalIds = concat(keyVaultSecretsUserPrincipalIds, appFlaskEastusPrincipalId != '' ? [appFlaskEastusPrincipalId] : [])
var principalIds = filter(combinedPrincipalIds, id => id != '')

resource vault 'Microsoft.KeyVault/vaults@2026-02-01' = {
  name: vaultName
  location: location
  tags: tags
  properties: {
    // tenantId must be a GUID; use the current tenant's id
    tenantId: tenant().tenantId
    // SKU is nested under properties per schema
    sku: {
      family: 'A'
      name: 'standard'
    }
    // When using RBAC authorization, accessPolicies can be empty
    accessPolicies: []
    // Configured according to the provided config in the plan
    enabledForDeployment: false
    enabledForTemplateDeployment: false
    enabledForDiskEncryption: false
    enableRbacAuthorization: true
    // Sensible defaults for additional security properties
    enableSoftDelete: true
    enablePurgeProtection: false
    softDeleteRetentionInDays: 90
    publicNetworkAccess: 'Enabled'
  }
}

// Role assignments for KeyVaultSecretsUser role for each principal id
resource kvRoleAssignments 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for pid in principalIds: {
  name: guid(vault.id, pid, '4633458b-17de-408a-b874-0445c86b69e6')
  scope: vault
  properties: {
    principalId: pid
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6')
  }
}]

output id string = vault.id
output name string = vault.name