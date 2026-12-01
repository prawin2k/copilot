@description('Location for all resources')
param location string = resourceGroup().location

@description('Prefix for the Application Insights name. It will be suffixed with a unique string to ensure global uniqueness.')
param namePrefix string = 'appiflask'

@description('Resource ID of the Log Analytics workspace (dependency: law-flask-eastus)')
param lawflaskeastusId string

@description('PrincipalId from the Log Analytics workspace (dependency: law-flask-eastus). Passed through into tags to ensure the param is used for wiring.')
param lawflaskeastusPrincipalId string

var appInsightsName = '${namePrefix}${uniqueString(resourceGroup().id)}'

resource appInsights 'Microsoft.Insights/components@2020-02-02' = {
  name: appInsightsName
  location: location
  kind: 'web'
  properties: {
    Application_Type: 'web'
    IngestionMode: 'LogAnalytics'
    WorkspaceResourceId: lawflaskeastusId
  }
  tags: {
    workspacePrincipal: lawflaskeastusPrincipalId
  }
}

output id string = appInsights.id
output name string = appInsights.name
output instrumentationKey string = appInsights.properties.InstrumentationKey