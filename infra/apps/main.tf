data "azurerm_resource_group" "rg"{
  name = var.resource_group_name
}

data "azurerm_container_registry" "acr"{
  name = var.acr_name
  resource_group_name = var.resource_group_name
}

resource "azurerm_log_analytics_workspace" "logwspace" {
  name = "atp2025-log-workspace"
  location = data.azurerm_resource_group.rg.location
  resource_group_name = data.azurerm_resource_group.rg.name
  sku = "PerGB2018"
  retention_in_days = "30"
}

resource "azurerm_container_app_environment" "cae" {
  name = "atp2025-enviroment"
  resource_group_name = data.azurerm_resource_group.rg.name
  location = data.azurerm_resource_group.rg.location
}

resource "azurerm_user_assigned_identity" "uai" {
  location = data.azurerm_resource_group.rg.location
  name = "atp-user-identity"
  resource_group_name = data.azurerm_resource_group.rg.name
}

resource "azurerm_role_assignment" "rassign" {
  scope = data.azurerm_container_registry.acr.id
  role_definition_name = "AcrPull"
  principal_id = azurerm_user_assigned_identity.uai.principal_id
}

resource "azurerm_container_app" "contapp" {
  name = "atpapp"
  container_app_environment_id = azurerm_container_app_environment.cae.id
  resource_group_name = data.azurerm_resource_group.rg.name
  revision_mode = "Single"

  template {
    container {
        name = "atpcontapp"
        image = "${azurerm_container_registry.acr.login_server}/serve-stream:${var.image_tag}"
        cpu = "1"
        memory = "2Gi"
  }
  }
  identity {
    type = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.uai]
  }
  ingress {
    target_port = 8000
    external_enabled = true

    traffic_weight {
        percentage = 100
        latest_revision = true
    }
  }
}


