// eventhubs.bicep — Azure Event Hubs for NutriAI real-time streaming

param location string
param projectName string
param environment string
param tags object

var namespaceName = '${projectName}-ehns-${environment}'

resource eventHubNamespace 'Microsoft.EventHub/namespaces@2023-01-01-preview' = {
  name: namespaceName
  location: location
  tags: tags
  sku: {
    name: 'Standard'      // Standard — required for custom consumer groups
    tier: 'Standard'
    capacity: 1           // 1 TU = 1MB/s in, 2MB/s out — enough for MVP
  }
  properties: {
    minimumTlsVersion: '1.2'
    isAutoInflateEnabled: false
  }
}

resource caloireTrackerHub 'Microsoft.EventHub/namespaces/eventhubs@2023-01-01-preview' = {
  parent: eventHubNamespace
  name: 'calorie-tracker-events'
  properties: {
    partitionCount: 4
    messageRetentionInDays: 7   // Standard tier supports up to 7 days
  }
}

// Consumer group for Data Factory
resource adfConsumerGroup 'Microsoft.EventHub/namespaces/eventhubs/consumergroups@2023-01-01-preview' = {
  parent: caloireTrackerHub
  name: 'data-factory-cg'
}

// Consumer group for Stream Analytics
resource streamAnalyticsConsumerGroup 'Microsoft.EventHub/namespaces/eventhubs/consumergroups@2023-01-01-preview' = {
  parent: caloireTrackerHub
  name: 'stream-analytics-cg'
}

resource authRule 'Microsoft.EventHub/namespaces/authorizationRules@2023-01-01-preview' = {
  parent: eventHubNamespace
  name: 'nutriai-app-rule'
  properties: {
    rights: [
      'Send'
      'Listen'
    ]
  }
}

output namespaceName string = eventHubNamespace.name
output hubName string = caloireTrackerHub.name
output namespaceEndpoint string = eventHubNamespace.properties.serviceBusEndpoint
