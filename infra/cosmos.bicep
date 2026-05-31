// cosmos.bicep — Cosmos DB for NutriAI food logs + workout logs
// Called from main.bicep as a module

param location string
param projectName string
param environment string
param tags object

// Account name must be globally unique + lowercase
var cosmosAccountName = '${projectName}-cosmos-${environment}'

// Cosmos DB Account
resource cosmosAccount 'Microsoft.DocumentDB/databaseAccounts@2023-04-15' = {
  name: cosmosAccountName
  location: location
  tags: tags
  kind: 'GlobalDocumentDB'
  properties: {
    // Serverless = pay per RU consumed, no provisioned capacity
    // Right choice for MVP — zero cost when no traffic
    capabilities: [
      { name: 'EnableServerless' }
    ]
    consistencyPolicy: {
      // Session consistency = user always reads their own writes
      // Strong consistency costs 2x RUs — not needed here
      defaultConsistencyLevel: 'Session'
    }
    locations: [
      {
        locationName: location
        failoverPriority: 0
        isZoneRedundant: false
      }
    ]
    databaseAccountOfferType: 'Standard'
    enableAutomaticFailover: false
    enableMultipleWriteLocations: false
  }
}

// Database
resource nutriaiDatabase 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases@2023-04-15' = {
  parent: cosmosAccount
  name: 'nutriai-db'
  properties: {
    resource: {
      id: 'nutriai-db'
    }
  }
}

// food_logs container — partition key = /userId
resource foodLogsContainer 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2023-04-15' = {
  parent: nutriaiDatabase
  name: 'food_logs'
  properties: {
    resource: {
      id: 'food_logs'
      partitionKey: {
        paths: ['/userId']     // all logs grouped by user
        kind: 'Hash'           // Hash = even distribution
        version: 2             // version 2 supports large partition keys
      }
      indexingPolicy: {
        indexingMode: 'consistent'
        includedPaths: [
          { path: '/userId/?' }    // always index — used in every query
          { path: '/date/?' }      // always index — filter by date
          { path: '/meal/?' }      // always index — filter by meal type
        ]
        excludedPaths: [
          { path: '/*' }           // exclude everything else — saves RUs on writes
        ]
      }
      // TTL -1 = respect per-document TTL if set, else keep forever
      defaultTtl: -1
    }
  }
}

// workout_logs container — partition key = /userId
resource workoutLogsContainer 'Microsoft.DocumentDB/databaseAccounts/sqlDatabases/containers@2023-04-15' = {
  parent: nutriaiDatabase
  name: 'workout_logs'
  properties: {
    resource: {
      id: 'workout_logs'
      partitionKey: {
        paths: ['/userId']
        kind: 'Hash'
        version: 2
      }
      indexingPolicy: {
        indexingMode: 'consistent'
        includedPaths: [
          { path: '/userId/?' }
          { path: '/date/?' }
          { path: '/completed/?' }
        ]
        excludedPaths: [
          { path: '/*' }
        ]
      }
    }
  }
}

// Outputs — other Bicep modules read these
output cosmosAccountName string = cosmosAccount.name
output cosmosEndpoint string = cosmosAccount.properties.documentEndpoint
output databaseName string = nutriaiDatabase.name
