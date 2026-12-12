# Cas pratique 3 : le côté Google Cloud, tel qu'il est à la fin du TP
module "gcp" {
  source = "../modules/gcp"
  ip_box = var.ip_box
  region = var.region

  ssh_public_key = var.ssh_public_key
}
