# Terraform requirements and providers
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    # Manages Azure infrastructure
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }

    # Manages Azure resources not fully supported by AzureRM
    azapi = {
      source  = "Azure/azapi"
      version = "~> 2.0"
    }

    # Generates the Attack Map workbook's UUID
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }

  # Stores Terraform state locally on your Mac
  backend "local" {}
}

# Azure Resource Manager authentication
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

# Azure API provider for Sentinel watchlist
provider "azapi" {
  subscription_id = var.subscription_id
}