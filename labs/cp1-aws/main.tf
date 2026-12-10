# Cas pratique 1 : le côté AWS, tel qu'il est à la fin du TP
module "aws" {
  source = "../../modules/aws"
  ip_box = var.ip_box
}
