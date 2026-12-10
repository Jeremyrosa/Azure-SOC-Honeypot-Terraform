
# Enable Microsoft Sentinel
resource "azurerm_sentinel_log_analytics_workspace_onboarding" "soc" {
  workspace_id = azurerm_log_analytics_workspace.soc.id
}

# GeoIP watchlist
resource "azapi_resource" "geoip" {
  type      = "Microsoft.SecurityInsights/watchlists@2025-09-01"
  name      = "geoip"
  parent_id = azurerm_log_analytics_workspace.soc.id

  body = {
    properties = {
      displayName         = "GeoIP Database"
      provider            = "Microsoft"
      description         = "IP ranges and geographic coordinates"
      watchlistAlias      = "geoip"
      sourceType          = "Local"
      source              = "geoip-summarized.csv"
      contentType         = "text/csv"
      numberOfLinesToSkip = 0
      itemsSearchKey      = "network"

      rawContent = file(
        "${path.module}/data/geoip-summarized.csv"
      )
    }
  }

  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.soc
  ]
}

# Generate workbook UUID
resource "random_uuid" "attack_map" {}

# Sentinel Attack Map
resource "azurerm_application_insights_workbook" "attack_map" {
  name                = random_uuid.attack_map.result
  resource_group_name = azurerm_resource_group.soc.name
  location            = azurerm_resource_group.soc.location

  display_name = "Windows VM Attack Map - ${var.environment}"
  category     = "sentinel"

  source_id = lower(azurerm_log_analytics_workspace.soc.id)

  data_json = templatefile(
    "${path.module}/attack-map.json.tftpl",
    {
      workspace_id = azurerm_log_analytics_workspace.soc.id
    }
  )

  depends_on = [
    azapi_resource.geoip
  ]
}
