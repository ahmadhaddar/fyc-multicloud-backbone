output "ip_azure" {
  description = "IP publique de la passerelle HDDX-VNG"
  value       = module.azure.ip_azure
}

output "ip_bgp_azure" {
  description = "Adresse BGP de la passerelle"
  value       = module.azure.ip_bgp_azure
}

output "ip_privee_vm" {
  description = "Adresse à pinguer depuis PC-Siege"
  value       = module.azure.ip_privee_vm
}

output "config_asa" {
  description = "Configuration du pare-feu (terraform output -raw config_asa)"
  value       = module.azure.config_asa
  sensitive   = true
}
