targetScope = 'resourceGroup'

param location string = 'eastus'

@secure()
param administratorLoginPassword string = 'P@${uniqueString(resourceGroup().id, 'administratorLoginPassword')}!1a'

// Use the current resource group's id when modules need it
var currentRgId = resourceGroup().id

module aspFlaskLinuxEastus './modules/asp-flask-linux-eastus.bicep' = {
  name: 'asp-flask-linux-eastus'
  params: {
    location: location
    rgFlaskAppEastusId: currentRgId
  }
}

module kvFlaskEastus './modules/kv-flask-eastus.bicep' = {
  name: 'kv-flask-eastus'
  params: {
    location: location
    // Break the circular dependency by not passing the app principal here.
    // Pass an empty string/empty array as a safe sentinel; the module accepts these params.
    appFlaskEastusPrincipalId: ''
    keyVaultSecretsUserPrincipalIds: []
  }
}

module lawFlaskEastus './modules/law-flask-eastus.bicep' = {
  name: 'law-flask-eastus'
  params: {
    location: location
    rgflaskappeastusId: currentRgId
  }
}

module appiFlaskEastus './modules/appi-flask-eastus.bicep' = {
  name: 'appi-flask-eastus'
  params: {
    location: location
    lawflaskeastusId: lawFlaskEastus.outputs.id
    lawflaskeastusPrincipalId: lawFlaskEastus.outputs.principalId
  }
}

module pgFlexFlaskEastus './modules/pg-flex-flask-eastus.bicep' = {
  name: 'pg-flex-flask-eastus'
  params: {
    location: location
    rgflaskappeastusId: currentRgId
    administratorLoginPassword: administratorLoginPassword
  }
}

module appFlaskEastus './modules/app-flask-eastus.bicep' = {
  name: 'app-flask-eastus'
  params: {
    location: location
    aspFlaskLinuxEastusId: aspFlaskLinuxEastus.outputs.id
    aspFlaskLinuxEastusName: aspFlaskLinuxEastus.outputs.name
    appiFlaskEastusId: appiFlaskEastus.outputs.id
    appiFlaskEastusInstrumentationKey: appiFlaskEastus.outputs.instrumentationKey
    kvFlaskEastusId: kvFlaskEastus.outputs.id
    kvFlaskEastusName: kvFlaskEastus.outputs.name
    pgFlexFlaskEastusId: pgFlexFlaskEastus.outputs.id
    pgFlexFlaskEastusFullyQualifiedDomainName: pgFlexFlaskEastus.outputs.fullyQualifiedDomainName
  }
}

module diagAppserviceToLaw './modules/diag-appservice-to-law.bicep' = {
  name: 'diag-appservice-to-law'
  params: {
    appFlaskEastusId: appFlaskEastus.outputs.id
    lawFlaskEastusId: lawFlaskEastus.outputs.id
  }
}

module pgFlexFlaskEastusDb './modules/pg-flex-flask-eastus-db.bicep' = {
  name: 'pg-flex-flask-eastus-db'
  params: {
    pgflexflaskEastusId: pgFlexFlaskEastus.outputs.id
  }
}

// Role Definition ID for "Key Vault Secrets User"
var keyVaultSecretsUserRoleDefId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', '4633458b-17de-408a-b874-0445c86b69e6')

// Pre-compute the Key Vault resourceId using the Key Vault module's output name
// so we don't reference a resource symbol (kvExisting.*) in expressions that must be
// known at the start of deployment.
var kvResourceId = resourceId('Microsoft.KeyVault/vaults', kvFlaskEastus.outputs.name)

// Reference the Key Vault as an existing resource so we can scope the role assignment to it
resource kvExisting 'Microsoft.KeyVault/vaults@2023-02-01' existing = {
  name: kvFlaskEastus.outputs.name
}

// Create the role assignment at the Key Vault scope.
// Name must be a deterministic GUID derived from target id, principal id and roleDefId.
// Deploy the role assignment at the Key Vault scope by setting scope to the existing resource.
// Note: do NOT set properties.scope (read-only).
resource kvAppRoleAssignment 'Microsoft.Authorization/roleAssignments@2020-04-01-preview' = {
  name: guid(kvResourceId, appFlaskEastus.outputs.principalId, keyVaultSecretsUserRoleDefId)
  scope: kvExisting
  properties: {
    roleDefinitionId: keyVaultSecretsUserRoleDefId
    principalId: appFlaskEastus.outputs.principalId
    principalType: 'ServicePrincipal'
  }
}