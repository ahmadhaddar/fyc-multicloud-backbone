output "ip_aws_tun1" {
  description = "IP publique AWS du tunnel 1"
  value       = aws_vpn_connection.hddx.tunnel1_address
}

output "ip_aws_tun2" {
  description = "IP publique AWS du tunnel 2"
  value       = aws_vpn_connection.hddx.tunnel2_address
}

output "ip_privee_ec2" {
  description = "Adresse privée de l'instance, à tester depuis le siège"
  value       = aws_instance.hddx.private_ip
}

output "config_asa" {
  description = "Configuration du pare-feu SIEGE, prête à coller"
  sensitive   = true
  value = templatefile("${path.module}/asa.tftpl", {
    ip_aws_tun1     = aws_vpn_connection.hddx.tunnel1_address
    ip_aws_tun2     = aws_vpn_connection.hddx.tunnel2_address
    cle_tun1        = aws_vpn_connection.hddx.tunnel1_preshared_key
    cle_tun2        = aws_vpn_connection.hddx.tunnel2_preshared_key
    ip_siege_tun1   = cidrhost(var.tunnel1_cidr, 2)
    ip_siege_tun2   = cidrhost(var.tunnel2_cidr, 2)
    voisin_bgp_tun1 = cidrhost(var.tunnel1_cidr, 1)
    voisin_bgp_tun2 = cidrhost(var.tunnel2_cidr, 1)
    asn_aws         = var.asn_aws
    asn_siege       = var.asn_siege
    siege_reseau    = cidrhost(var.siege_cidr, 0)
    siege_masque    = cidrnetmask(var.siege_cidr)
  })
}
