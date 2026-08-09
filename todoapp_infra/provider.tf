terraform {
  required_providers {
    azurerm = {
        source = "hashicorp/azurerm"
        version = "~> 4.58.0"
    }
  }

}
provider "azurerm" {
    subscription_id = "0b8588b0-4a2f-4892-a722-9d457579982d"
    features {}
}
