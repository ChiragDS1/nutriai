targetScope = 'resourceGroup'

@description('Environment name')
@allowed(['dev', 'staging', 'prod'])
param environment string = 'dev'

@description('Azure region')
param location string = resourceGroup().location

@description('Project name prefix')
param projectName string = 'nutriai'

var tags = {
  project: projectName
  environment: environment
  managedBy: 'bicep'
}

// Cosmos DB
module cosmos 'cosmos.bicep' = {
  name: 'cosmos-deployment'
  params: {
    location: location
    projectName: projectName
    environment: environment
    tags: tags
  }
}

// Event Hubs
module eventHubs 'eventhubs.bicep' = {
  name: 'eventhubs-deployment'
  params: {
    location: location
    projectName: projectName
    environment: environment
    tags: tags
  }
}

output cosmosEndpoint string = cosmos.outputs.cosmosEndpoint
output cosmosAccountName string = cosmos.outputs.cosmosAccountName
output eventHubNamespace string = eventHubs.outputs.namespaceName
output eventHubName string = eventHubs.outputs.hubName
output resourceGroupName string = resourceGroup().name
output location string = location
output tags object = tags
