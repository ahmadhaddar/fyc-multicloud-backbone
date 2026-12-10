# Tests sans compte Azure : le provider est simulé
mock_provider "azurerm" {
  mock_resource "azurerm_subnet" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/virtualNetworks/HDDX-VNet/subnets/GatewaySubnet"
    }
  }

  mock_resource "azurerm_network_interface" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/networkInterfaces/HDDX-VM-nic"
    }
  }

  mock_resource "azurerm_network_security_group" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/networkSecurityGroups/HDDX-VM-nsg"
    }
  }

  mock_resource "azurerm_virtual_network_gateway" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/virtualNetworkGateways/HDDX-VNG"
    }
  }

  mock_resource "azurerm_local_network_gateway" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/localNetworkGateways/HDDX-LNG"
    }
  }

  mock_resource "azurerm_public_ip" {
    defaults = {
      id         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/HDDX-RG/providers/Microsoft.Network/publicIPAddresses/HDDX-VNG-IP"
      ip_address = "198.51.100.20"
    }
  }
}

run "deploiement" {
  variables {
    ip_box = "203.0.113.10"
  }

  assert {
    condition     = strcontains(output.config_asa, "tunnel destination 198.51.100.20")
    error_message = "La configuration du pare-feu ne contient pas l'IP d'Azure."
  }

  assert {
    condition     = strcontains(output.config_asa, "remote-as 65515")
    error_message = "La configuration du pare-feu ne contient pas le voisin BGP d'Azure."
  }
}

run "refuse_une_ipv6" {
  command = plan

  module {
    source = "../../modules/azure"
  }

  variables {
    ip_box = "2001:db8::1"
  }

  expect_failures = [var.ip_box]
}

run "refuse_une_ip_privee" {
  command = plan

  module {
    source = "../../modules/azure"
  }

  variables {
    ip_box = "192.168.1.10"
  }

  expect_failures = [var.ip_box]
}
