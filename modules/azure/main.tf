# Côté Azure du cas pratique 2 : réseau virtuel, passerelle VPN, connexion IKEv2 + BGP, VM de test
# La passerelle met 30 à 45 minutes à se créer.

locals {
  tags = merge(var.tags, { Projet = "HDDX" })
}

resource "random_password" "psk" {
  length  = 32
  special = false
}

resource "azurerm_resource_group" "hddx" {
  name     = "HDDX-RG"
  location = var.region
  tags     = local.tags
}

# --- Réseau
resource "azurerm_virtual_network" "hddx" {
  name                = "HDDX-VNet"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  address_space       = [var.vnet_cidr]
  tags                = local.tags
}

resource "azurerm_subnet" "hddx" {
  name                 = "HDDX-Subnet"
  resource_group_name  = azurerm_resource_group.hddx.name
  virtual_network_name = azurerm_virtual_network.hddx.name
  address_prefixes     = [var.subnet_cidr]
}

# Nom imposé par Azure
resource "azurerm_subnet" "gateway" {
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.hddx.name
  virtual_network_name = azurerm_virtual_network.hddx.name
  address_prefixes     = [var.gateway_cidr]
}

# --- Passerelle VPN
resource "azurerm_public_ip" "vng" {
  name                = "HDDX-VNG-IP"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = local.tags
}

resource "azurerm_virtual_network_gateway" "hddx" {
  name                = "HDDX-VNG"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  type                = "Vpn"
  vpn_type            = "RouteBased"
  sku                 = "VpnGw1AZ"
  generation          = "Generation1"
  active_active       = false
  bgp_enabled         = true
  tags                = local.tags

  bgp_settings {
    asn = var.asn_azure
  }

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.vng.id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway.id
  }
}

resource "azurerm_local_network_gateway" "siege" {
  name                = "HDDX-LNG"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  gateway_address     = var.ip_box
  tags                = local.tags

  bgp_settings {
    asn                 = var.asn_siege
    bgp_peering_address = var.ip_tunnel_siege
  }
}

resource "azurerm_virtual_network_gateway_connection" "hddx" {
  name                       = "HDDX-CNX"
  location                   = azurerm_resource_group.hddx.location
  resource_group_name        = azurerm_resource_group.hddx.name
  type                       = "IPsec"
  connection_protocol        = "IKEv2"
  bgp_enabled                = true
  virtual_network_gateway_id = azurerm_virtual_network_gateway.hddx.id
  local_network_gateway_id   = azurerm_local_network_gateway.siege.id
  shared_key                 = random_password.psk.result
  tags                       = local.tags
}

# --- VM de test, sans IP publique : on la joint depuis le siège par le VPN.
# Sans clé fournie, Terraform en génère une qui n'est affichée nulle part.
resource "tls_private_key" "vm" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_network_security_group" "vm" {
  name                = "HDDX-VM-nsg"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  tags                = local.tags
}

resource "azurerm_network_interface" "vm" {
  name                = "HDDX-VM-nic"
  location            = azurerm_resource_group.hddx.location
  resource_group_name = azurerm_resource_group.hddx.name
  tags                = local.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.hddx.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_security_group_association" "vm" {
  network_interface_id      = azurerm_network_interface.vm.id
  network_security_group_id = azurerm_network_security_group.vm.id
}

resource "azurerm_linux_virtual_machine" "hddx" {
  name                  = "HDDX-VM"
  location              = azurerm_resource_group.hddx.location
  resource_group_name   = azurerm_resource_group.hddx.name
  size                  = var.vm_size
  admin_username        = "hddxadmin"
  network_interface_ids = [azurerm_network_interface.vm.id]
  tags                  = local.tags

  admin_ssh_key {
    username   = "hddxadmin"
    public_key = var.ssh_public_key == "" ? tls_private_key.vm.public_key_openssh : var.ssh_public_key
  }

  # Petit serveur web sans installation : le sous-réseau n'a pas d'accès Internet
  custom_data = base64encode(templatefile("${path.module}/serveur-web.sh.tftpl", { nom = "Azure" }))

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}
