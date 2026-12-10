# Creates a Log Analytics Workspace to store Windows logs.
resource "azurerm_log_analytics_workspace" "soc" {
  name                = local.law_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  sku               = "PerGB2018"            # Pay per GB ingested
  retention_in_days = var.log_retention_days # Log retention period
}

# Installs Azure Monitor Agent (AMA) on the Windows VM.
resource "azurerm_virtual_machine_extension" "ama" {
  name               = "AzureMonitorWindowsAgent"
  virtual_machine_id = azurerm_windows_virtual_machine.honeypot.id

  publisher                  = "Microsoft.Azure.Monitor"
  type                       = "AzureMonitorWindowsAgent"
  type_handler_version       = "1.0"
  auto_upgrade_minor_version = true
}

# Creates a Data Collection Rule (DCR) for Windows events.
resource "azurerm_monitor_data_collection_rule" "windows" {
  name                = local.dcr_name
  location            = var.location
  resource_group_name = azurerm_resource_group.soc.name

  kind = "Windows"

  # Sends collected events to Log Analytics.
  destinations {
    log_analytics {
      name                  = "soc-workspace"
      workspace_resource_id = azurerm_log_analytics_workspace.soc.id
    }
  }

  data_sources {
    # Collects ALL Windows Security events.
    windows_event_log {
      name    = "windows-security-events"
      streams = ["Microsoft-SecurityEvent"]

      x_path_queries = [
        "Security!*"
      ]
    }

    # Collects ALL Windows System and Application events.
    windows_event_log {
      name    = "windows-system-app-events"
      streams = ["Microsoft-Event"]

      x_path_queries = [
        "System!*",
        "Application!*"
      ]
    }
  }

  # Routes Security logs into the SecurityEvent table.
  data_flow {
    streams      = ["Microsoft-SecurityEvent"]
    destinations = ["soc-workspace"]
  }

  # Routes System and Application logs into the Event table.
  data_flow {
    streams      = ["Microsoft-Event"]
    destinations = ["soc-workspace"]
  }

  # Waits until Sentinel is enabled before creating the DCR.
  depends_on = [
    azurerm_sentinel_log_analytics_workspace_onboarding.soc
  ]
}

# Associates the DCR with the Windows honeypot VM.
resource "azurerm_monitor_data_collection_rule_association" "windows" {
  name = "windows-security-association"

  # VM receiving the collection rule.
  target_resource_id = azurerm_windows_virtual_machine.honeypot.id

  # DCR to apply to the VM.
  data_collection_rule_id = azurerm_monitor_data_collection_rule.windows.id

  # Waits until AMA is installed.
  depends_on = [
    azurerm_virtual_machine_extension.ama
  ]
}