# Si Azure ne renvoie pas l'adresse BGP, on garde le marqueur du guide :
# l'adresse se lit alors dans le portail, HDDX-VNG > Configuration.
locals {
  ip_bgp_azure = try(
    tolist(azurerm_virtual_network_gateway.hddx.bgp_settings[0].peering_addresses[0].default_addresses)[0],
    "<IP_BGP_AZURE>"
  )
}

output "ip_azure" {
  description = "IP publique de la passerelle HDDX-VNG"
  value       = azurerm_public_ip.vng.ip_address
}

output "ip_bgp_azure" {
  description = "Adresse BGP de la passerelle"
  value       = local.ip_bgp_azure
}

output "ip_privee_vm" {
  description = "Adresse à pinguer depuis PC-Siege"
  value       = azurerm_network_interface.vm.private_ip_address
}

output "config_asa" {
  description = "Configuration du pare-feu SIEGE, prête à coller"
  sensitive   = true
  value = templatefile("${path.module}/asa.tftpl", {
    ip_azure          = azurerm_public_ip.vng.ip_address
    ip_bgp_azure      = local.ip_bgp_azure
    cle               = random_password.psk.result
    ip_tunnel_siege   = var.ip_tunnel_siege
    ip_tunnel_distant = var.ip_tunnel_distant
    asn_azure         = var.asn_azure
    asn_siege         = var.asn_siege
    siege_reseau      = cidrhost(var.siege_cidr, 0)
    siege_masque      = cidrnetmask(var.siege_cidr)
  })
}
