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

variable "region" {
  type        = string
  default     = "europe-west9"
  description = "Région Google Cloud (Paris)"
}

variable "subnet_cidr" {
  type        = string
  default     = "10.30.1.0/24"
  description = "Plage du sous-réseau de la VM"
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

variable "asn_gcp" {
  type        = number
  default     = 64514
  description = "AS BGP du Cloud Router"
}

variable "tunnel1_cidr" {
  type        = string
  default     = "169.254.10.0/30"
  description = "Réseau interne du tunnel 1"
}

variable "tunnel2_cidr" {
  type        = string
  default     = "169.254.11.0/30"
  description = "Réseau interne du tunnel 2"
}

variable "machine_type" {
  type        = string
  default     = "e2-micro"
  description = "Type de la VM de test"
}

variable "ssh_public_key" {
  type        = string
  default     = ""
  description = "Clé publique SSH de PC-Linux (cat ~/.ssh/id_ed25519.pub), pour l'utilisateur hddx. Vide : pas de connexion SSH possible"
}
