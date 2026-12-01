param pgflexflaskEastusId string

@minLength(1)
@maxLength(63)
param dbName string = 'pg-flex-flask-eastus-db'

param charset string = 'UTF8'
param collation string = 'en_US.utf8'

var parentServerName = last(split(pgflexflaskEastusId, '/'))

resource parentServer 'Microsoft.DBforPostgreSQL/flexibleServers@2025-08-01' existing = {
  name: parentServerName
}

resource db 'Microsoft.DBforPostgreSQL/flexibleServers/databases@2025-08-01' = {
  parent: parentServer
  name: dbName
  properties: {
    charset: charset
    collation: collation
  }
}

output id string = db.id
output name string = db.name