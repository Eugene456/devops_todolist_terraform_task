terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}

resource "azurerm_resource_group" "example" {
  name     = var.resource_group_name
  location = var.location
}

resource "random_integer" "dns_suffix" {
  min = 1000
  max = 9999
}

module "network" {
  source = "./modules/network"

  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  dns_label           = "${var.dns_label}${random_integer.dns_suffix.result}"
}

module "compute" {
  source = "./modules/compute"

  location            = azurerm_resource_group.example.location
  resource_group_name = azurerm_resource_group.example.name
  vm_name             = var.vm_name
  vm_size             = var.vm_size
  admin_username      = var.admin_username
  ssh_key_public      = var.ssh_key_public
  subnet_id           = module.network.subnet_id
  public_ip_id        = module.network.public_ip_id
}

module "storage" {
  source = "./modules/storage"

  location             = azurerm_resource_group.example.location
  resource_group_name  = azurerm_resource_group.example.name
  storage_account_name = var.storage_account_name
}