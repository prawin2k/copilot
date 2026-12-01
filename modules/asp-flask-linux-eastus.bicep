@description('Location for all resources.')
param location string = resourceGroup().location

@description('Name of the App Service plan.')
param appServicePlanName string = 'asp-flask-linux-eastus'

@description('SKU name for the App Service plan.')
param skuName string = 'B1'

@description('SKU tier for the App Service plan.')
param skuTier string = 'Basic'

@description('Resource tags.')
param tags object = {}

@description('Dependency: id from rg-flask-app-eastus (declared by caller). This param is echoed to avoid unused-parameter warnings.')
param rgFlaskAppEastusId string

// App Service Plan (Linux)
resource serverFarm 'Microsoft.Web/serverfarms@2021-02-01' = {
  name: appServicePlanName
  location: location
  kind: 'linux'
  sku: {
    name: skuName
    tier: skuTier
  }
  properties: {
    reserved: true
  }
  tags: tags
}

output id string = serverFarm.id
output name string = serverFarm.name
output rgFlaskAppEastusId string = rgFlaskAppEastusId