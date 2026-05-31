// main.bicep — NutriAI infrastructure root
// Deploy with: az deployment group create --resource-group nutriai-rg --template-file infra/main.bicep --parameters @infra/parameters.json

targetScope = 'resourceGroup'

@description('Environment name')
@allowed(['dev', 'staging', 'prod'])
param environment string = 'dev'

@description('Azure region — must match your resource group region')
param location string = resourceGroup().location

@description('Project name prefix used in all resource names')
param projectName string = 'nutriai'

// Tags applied to every resource in this deployment
var tags = {
  project: projectName
  environment: environment
  managedBy: 'bicep'
}

output resourceGroupName string = resourceGroup().name
output location string = location
output tags object = tags
