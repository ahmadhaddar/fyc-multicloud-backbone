# Si Google ne renvoie pas une adresse, on garde le marqueur du guide :
# elle se lit alors dans la console, VPN > Passerelles Cloud VPN > hddx-ha-vpn.
locals {
  ip_gcp_tun1 = try(google_compute_ha_vpn_gateway.hddx.vpn_interfaces[0].ip_address, "<IP_GCP_TUN1>")
  ip_gcp_tun2 = try(google_compute_ha_vpn_gateway.hddx.vpn_interfaces[1].ip_address, "<IP_GCP_TUN2>")
}

output "ip_gcp_tun1" {
  description = "IP publique de l'interface 0 de la passerelle"
  value       = local.ip_gcp_tun1
}

output "ip_gcp_tun2" {
  description = "IP publique de l'interface 1 de la passerelle"
  value       = local.ip_gcp_tun2
}

output "ip_privee_vm" {
  description = "Adresse à pinguer depuis PC-Siege"
  value       = google_compute_instance.hddx.network_interface[0].network_ip
}

output "config_asa" {
  description = "Configuration du pare-feu SIEGE, prête à coller"
  sensitive   = true
  value = templatefile("${path.module}/asa.tftpl", {
    ip_gcp_tun1     = local.ip_gcp_tun1
    ip_gcp_tun2     = local.ip_gcp_tun2
    cle_tun1        = random_password.psk["tun1"].result
    cle_tun2        = random_password.psk["tun2"].result
    ip_siege_tun1   = cidrhost(var.tunnel1_cidr, 2)
    ip_siege_tun2   = cidrhost(var.tunnel2_cidr, 2)
    voisin_bgp_tun1 = cidrhost(var.tunnel1_cidr, 1)
    voisin_bgp_tun2 = cidrhost(var.tunnel2_cidr, 1)
    asn_gcp         = var.asn_gcp
    asn_siege       = var.asn_siege
    siege_reseau    = cidrhost(var.siege_cidr, 0)
    siege_masque    = cidrnetmask(var.siege_cidr)
  })
}
