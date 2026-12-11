variable "ip_box" {
  type        = string
  description = "IPv4 publique de la box du siège (curl -4 ifconfig.me depuis l'hôte EVE-NG)"

  validation {
    condition     = can(regex("^(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])(\\.(25[0-5]|2[0-4][0-9]|1?[0-9]?[0-9])){3}$", var.ip_box))
    error_message = "ip_box doit être une adresse IPv4, par exemple 203.0.113.10. Si curl renvoie une adresse avec des « : », relancer avec curl -4."
  }

  validation {
    condition     = !can(regex("^(10\\.|127\\.|192\\.168\\.|172\\.(1[6-9]|2[0-9]|3[01])\\.)", var.ip_box))
    error_message = "ip_box est une adresse privée. Il faut l'adresse publique de la box."
  }
}

variable "vpc_cidr" {
  type        = string
  default     = "10.10.0.0/16"
  description = "Plage du VPC"
}

variable "subnet_cidr" {
  type        = string
  default     = "10.10.1.0/24"
  description = "Plage du sous-réseau de l'instance"
}

variable "siege_cidr" {
  type        = string
  default     = "192.168.10.0/24"
  description = "Réseau du siège"
}

variable "asn_siege" {
  type        = number
  default     = 65000
  description = "AS BGP du pare-feu du siège"
}

variable "asn_aws" {
  type        = number
  default     = 64512
  description = "AS BGP de la passerelle AWS"
}

variable "tunnel1_cidr" {
  type        = string
  default     = "169.254.101.0/30"
  description = "Réseau interne du tunnel 1"
}

variable "tunnel2_cidr" {
  type        = string
  default     = "169.254.102.0/30"
  description = "Réseau interne du tunnel 2"
}

variable "instance_type" {
  type        = string
  default     = "t3.micro"
  description = "Type de l'instance de test"
}

variable "ssh_public_key" {
  type        = string
  default     = ""
  description = "Clé publique SSH de PC-Linux (cat ~/.ssh/id_ed25519.pub). Vide : pas de connexion SSH possible"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Étiquettes ajoutées à toutes les ressources"
}
