variable "ip_box" {
  type        = string
  description = "IPv4 publique de votre box (curl -4 ifconfig.me depuis l'hôte EVE-NG)"
}

variable "region" {
  type        = string
  default     = "francecentral"
  description = "Région Azure"
}

variable "vm_size" {
  type        = string
  default     = "Standard_B1s"
  description = "Taille de la VM de test"
}

variable "ssh_public_key" {
  type        = string
  default     = ""
  description = "Clé publique SSH de PC-Linux (cat ~/.ssh/id_ed25519.pub), facultative"
}
