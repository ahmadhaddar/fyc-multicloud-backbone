# Côté AWS du cas pratique 1 : VPC, passerelle VPN, connexion VPN + BGP, instance de test

locals {
  tags = merge(var.tags, { Projet = "HDDX" })
}

# --- Réseau
resource "aws_vpc" "hddx" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags                 = merge(local.tags, { Name = "HDDX-VPC" })
}

# Le groupe de sécurité par défaut est vidé : personne ne doit s'en servir
resource "aws_default_security_group" "hddx" {
  vpc_id = aws_vpc.hddx.id
  tags   = merge(local.tags, { Name = "HDDX-SG-defaut" })
}

resource "aws_subnet" "hddx" {
  vpc_id     = aws_vpc.hddx.id
  cidr_block = var.subnet_cidr
  tags       = merge(local.tags, { Name = "HDDX-Subnet" })
}

resource "aws_route_table" "hddx" {
  vpc_id = aws_vpc.hddx.id
  tags   = merge(local.tags, { Name = "HDDX-RT" })
}

resource "aws_route_table_association" "hddx" {
  subnet_id      = aws_subnet.hddx.id
  route_table_id = aws_route_table.hddx.id
}

# --- Passerelle VPN et propagation des routes apprises en BGP
resource "aws_vpn_gateway" "hddx" {
  vpc_id          = aws_vpc.hddx.id
  amazon_side_asn = var.asn_aws
  tags            = merge(local.tags, { Name = "HDDX-VGW" })
}

resource "aws_vpn_gateway_route_propagation" "hddx" {
  vpn_gateway_id = aws_vpn_gateway.hddx.id
  route_table_id = aws_route_table.hddx.id
}

resource "aws_customer_gateway" "hddx" {
  bgp_asn    = var.asn_siege
  ip_address = var.ip_box
  type       = "ipsec.1"
  tags       = merge(local.tags, { Name = "HDDX-CGW" })
}

# Les adresses internes des tunnels sont fixées : elles restent les mêmes d'un
# déploiement à l'autre. Seules les IP publiques et les clés changent.
resource "aws_vpn_connection" "hddx" {
  vpn_gateway_id      = aws_vpn_gateway.hddx.id
  customer_gateway_id = aws_customer_gateway.hddx.id
  type                = "ipsec.1"
  static_routes_only  = false
  tunnel1_inside_cidr = var.tunnel1_cidr
  tunnel2_inside_cidr = var.tunnel2_cidr
  tags                = merge(local.tags, { Name = "HDDX-VPN" })
}

# --- Instance de test, sans IP publique : on la ping, on ne s'y connecte pas
resource "aws_security_group" "hddx" {
  name        = "HDDX-SG"
  description = "ICMP depuis le reseau du siege"
  vpc_id      = aws_vpc.hddx.id
  tags        = merge(local.tags, { Name = "HDDX-SG" })
}

resource "aws_vpc_security_group_ingress_rule" "icmp" {
  security_group_id = aws_security_group.hddx.id
  description       = "ICMP depuis le siege"
  ip_protocol       = "icmp"
  from_port         = -1
  to_port           = -1
  cidr_ipv4         = var.siege_cidr
}

data "aws_ssm_parameter" "al2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

resource "aws_instance" "hddx" {
  ami                         = data.aws_ssm_parameter.al2023.insecure_value
  instance_type               = var.instance_type
  subnet_id                   = aws_subnet.hddx.id
  vpc_security_group_ids      = [aws_security_group.hddx.id]
  associate_public_ip_address = false

  metadata_options {
    http_tokens = "required"
  }

  root_block_device {
    encrypted = true
  }

  tags = merge(local.tags, { Name = "HDDX-EC2" })

  lifecycle {
    ignore_changes = [ami]
  }
}
