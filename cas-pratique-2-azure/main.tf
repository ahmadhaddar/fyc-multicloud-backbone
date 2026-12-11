# Cas pratique 2 : le côté Azure, tel qu'il est à la fin du TP
module "azure" {
  source  = "../modules/azure"
  ip_box  = var.ip_box
  region  = var.region
  vm_size = var.vm_size

  ssh_public_key = var.ssh_public_key
}
