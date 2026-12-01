@description('Location for all resources.')
param location string = resourceGroup().location

@description('Sanitized prefix used to create a globally unique site name. Defaults derived from the requested name "app-flask-eastus".')
param namePrefix string = 'appflaskeastus'

// Dependency inputs (wired from other modules) - no defaults as they are provided by the caller
param aspFlaskLinuxEastusId string
param aspFlaskLinuxEastusName string
param appiFlaskEastusId string
@secure()
param appiFlaskEastusInstrumentationKey string
param kvFlaskEastusId string
param kvFlaskEastusName string
param pgFlexFlaskEastusId string
param pgFlexFlaskEastusFullyQualifiedDomainName string

// Ensure prefix length leaves room for the uniqueString() (13 chars)
var truncatedPrefix = take(namePrefix, 50)
var siteName = '${truncatedPrefix}${uniqueString(resourceGroup().id)}'

// Use environment() suffixes for Key Vault DNS instead of hardcoded 'vault.azure.net'
// Note: property is 'keyvaultDns' (all lower-case 'v') on environment().suffixes
var keyVaultDns = environment().suffixes.keyvaultDns
var keyVaultUri = 'https://${kvFlaskEastusName}.${keyVaultDns}/'
var postgresSecretUri = '@Microsoft.KeyVault(SecretUri=https://${kvFlaskEastusName}.${keyVaultDns}/secrets/postgres-password/)'

resource webApp 'Microsoft.Web/sites@2025-03-01' = {
  name: siteName
  location: location
  kind: 'app,linux'
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    serverFarmId: aspFlaskLinuxEastusId
    httpsOnly: true
    siteConfig: {
      linuxFxVersion: 'PYTHON|3.11'
      alwaysOn: true
      ftpsState: 'Disabled'
      minTlsVersion: '1.2'
      healthCheckPath: '/'
      appSettings: [
        {
          name: 'APPLICATIONINSIGHTS_CONNECTION_STRING'
          value: 'InstrumentationKey=${appiFlaskEastusInstrumentationKey}'
        }
        {
          name: 'APPINSIGHTS_INSTRUMENTATIONKEY'
          value: appiFlaskEastusInstrumentationKey
        }
        {
          name: 'APPINSIGHTS_RESOURCE_ID'
          value: appiFlaskEastusId
        }
        {
          name: 'KEYVAULT_URI'
          value: keyVaultUri
        }
        {
          name: 'KEYVAULT_ID'
          value: kvFlaskEastusId
        }
        {
          name: 'POSTGRES_HOST'
          value: pgFlexFlaskEastusFullyQualifiedDomainName
        }
        {
          name: 'POSTGRES_SERVER_ID'
          value: pgFlexFlaskEastusId
        }
        {
          name: 'POSTGRES_DB'
          value: 'appdb'
        }
        {
          name: 'POSTGRES_USER'
          value: 'appadmin'
        }
        {
          name: 'POSTGRES_PASSWORD'
          value: postgresSecretUri
        }
        {
          name: 'APP_SERVICE_PLAN_NAME'
          value: aspFlaskLinuxEastusName
        }
      ]
    }
  }
  tags: {}
}

output id string = webApp.id
output name string = webApp.name
output principalId string = webApp.identity.principalId