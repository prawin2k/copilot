param location string = resourceGroup().location

param namePrefix string = 'law-flask-eastus'

param rgflaskappeastusId string

var workspaceName = '${namePrefix}${uniqueString(resourceGroup().id)}'

resource workspace 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  name: workspaceName
  location: location
  identity: {
    type: 'SystemAssigned'
  }
  properties: {
    sku: {
      name: 'PerGB2018'
    }
    retentionInDays: 30
  }
  tags: {
    createdBy: 'bicepModule'
    dependsOnResourceGroupId: rgflaskappeastusId
  }
}

output id string = workspace.id
output name string = workspace.name
output principalId string = workspace.identity.principalId