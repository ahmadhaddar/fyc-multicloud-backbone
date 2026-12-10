output "ip_gcp_tun1" {
  description = "IP publique de l'interface 0 de la passerelle"
  value       = module.gcp.ip_gcp_tun1
}

output "ip_gcp_tun2" {
  description = "IP publique de l'interface 1 de la passerelle"
  value       = module.gcp.ip_gcp_tun2
}

output "ip_privee_vm" {
  description = "Adresse à pinguer depuis PC-Siege"
  value       = module.gcp.ip_privee_vm
}

output "config_asa" {
  description = "Configuration du pare-feu (terraform output -raw config_asa)"
  value       = module.gcp.config_asa
  sensitive   = true
}
