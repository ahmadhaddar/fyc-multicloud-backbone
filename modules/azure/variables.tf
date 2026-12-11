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
  default     = "francecentral"
  description = "Région Azure (avec zones de disponibilité)"
}

variable "vnet_cidr" {
  type        = string
  default     = "10.20.0.0/16"
  description = "Plage du réseau virtuel"
}

variable "subnet_cidr" {
  type        = string
  default     = "10.20.1.0/24"
  description = "Plage du sous-réseau de la VM"
}

variable "gateway_cidr" {
  type        = string
  default     = "10.20.255.0/27"
  description = "Plage du GatewaySubnet"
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

variable "asn_azure" {
  type        = number
  default     = 65515
  description = "AS BGP de la passerelle Azure"
}

variable "ip_tunnel_siege" {
  type        = string
  default     = "192.168.100.1"
  description = "Adresse de l'interface Tunnel3 du pare-feu"
}

variable "ip_tunnel_distant" {
  type        = string
  default     = "192.168.100.2"
  description = "Prochain saut dans le tunnel, pour la route vers l'adresse BGP d'Azure"
}

variable "vm_size" {
  type        = string
  default     = "Standard_B1s"
  description = "Taille de la VM de test (à changer si elle n'est pas disponible dans la région)"
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Étiquettes ajoutées aux ressources"
}

variable "ssh_public_key" {
  type        = string
  default     = ""
  description = "Clé publique SSH de PC-Linux (cat ~/.ssh/id_ed25519.pub). Vide : une clé est générée et jamais affichée"
}
