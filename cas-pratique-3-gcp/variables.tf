variable "ip_box" {
  type        = string
  description = "IPv4 publique de votre box (curl -4 ifconfig.me depuis l'hôte EVE-NG)"
}

variable "region" {
  type        = string
  default     = "europe-west9"
  description = "Région Google Cloud"
}
