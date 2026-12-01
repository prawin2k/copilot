param appFlaskEastusId string
param lawFlaskEastusId string

param diagnosticSettingName string = 'diag-appservice-to-law'

resource targetApp 'Microsoft.Web/sites@2025-03-01' existing = {
  name: last(split(appFlaskEastusId, '/'))
}

resource diag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: diagnosticSettingName
  scope: targetApp
  properties: {
    workspaceId: lawFlaskEastusId
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
        retentionPolicy: {
          days: 0
          enabled: false
        }
      }
    ]
    metrics: [
      {
        category: 'AllMetrics'
        enabled: true
        retentionPolicy: {
          days: 0
          enabled: false
        }
      }
    ]
  }
}

output id string = diag.id
output name string = diag.name