
# Safety check
resource "terraform_data" "environment_check" {
  input = var.environment

  lifecycle {
    precondition {
      # Terraform workspace must match the environment ("prod").

      condition = terraform.workspace == var.environment

      # Stops deployment if they don't match.
      error_message = "Workspace must match environment."
    }
  }
}

# Create a resource group for each environment.
resource "azurerm_resource_group" "soc" {
  name     = local.rg_name
  location = var.location

  depends_on = [terraform_data.environment_check]
}
