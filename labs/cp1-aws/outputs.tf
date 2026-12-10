output "ip_aws_tun1" {
  description = "IP publique AWS du tunnel 1"
  value       = module.aws.ip_aws_tun1
}

output "ip_aws_tun2" {
  description = "IP publique AWS du tunnel 2"
  value       = module.aws.ip_aws_tun2
}

output "ip_privee_ec2" {
  description = "Adresse à pinguer depuis PC-Siege"
  value       = module.aws.ip_privee_ec2
}

output "config_asa" {
  description = "Configuration du pare-feu (terraform output -raw config_asa)"
  value       = module.aws.config_asa
  sensitive   = true
}
