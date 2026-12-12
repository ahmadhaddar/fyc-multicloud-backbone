# Côté Google Cloud du cas pratique 3 : VPC, passerelle HA VPN à deux tunnels IKEv2, Cloud Router (BGP), VM de test

resource "random_password" "psk" {
  for_each = local.tunnels
  length   = 32
  special  = false
}

locals {
  # Les adresses internes des tunnels sont fixées : elles restent les mêmes d'un
  # déploiement à l'autre. Seules les IP publiques et les clés changent.
  tunnels = {
    tun1 = { interface = 0, cidr = var.tunnel1_cidr }
    tun2 = { interface = 1, cidr = var.tunnel2_cidr }
  }
}

# --- Réseau
resource "google_compute_network" "hddx" {
  name                    = "hddx-vpc"
  auto_create_subnetworks = false
  routing_mode            = "REGIONAL"
}

resource "google_compute_subnetwork" "hddx" {
  name          = "hddx-subnet"
  region        = var.region
  network       = google_compute_network.hddx.id
  ip_cidr_range = var.subnet_cidr
}

# Par défaut, un VPC refuse tout ce qui entre : on ouvre le ping, SSH et le web depuis le siège
resource "google_compute_firewall" "siege" {
  name          = "hddx-allow-siege"
  network       = google_compute_network.hddx.name
  direction     = "INGRESS"
  source_ranges = [var.siege_cidr]

  allow {
    protocol = "icmp"
  }

  allow {
    protocol = "tcp"
    ports    = ["22", "80"]
  }
}

moved {
  from = google_compute_firewall.icmp
  to   = google_compute_firewall.siege
}

# --- Passerelle VPN et pare-feu du siège
resource "google_compute_ha_vpn_gateway" "hddx" {
  name    = "hddx-ha-vpn"
  region  = var.region
  network = google_compute_network.hddx.id
}

resource "google_compute_external_vpn_gateway" "siege" {
  name            = "hddx-siege-gw"
  redundancy_type = "SINGLE_IP_INTERNALLY_REDUNDANT"

  interface {
    id         = 0
    ip_address = var.ip_box
  }
}

# --- BGP
resource "google_compute_router" "hddx" {
  name    = "hddx-router"
  region  = var.region
  network = google_compute_network.hddx.id

  bgp {
    asn = var.asn_gcp
  }
}

# --- Les deux tunnels, un par interface de la passerelle
resource "google_compute_vpn_tunnel" "hddx" {
  for_each = local.tunnels

  name                            = "hddx-${each.key}"
  region                          = var.region
  vpn_gateway                     = google_compute_ha_vpn_gateway.hddx.id
  vpn_gateway_interface           = each.value.interface
  peer_external_gateway           = google_compute_external_vpn_gateway.siege.id
  peer_external_gateway_interface = 0
  shared_secret                   = random_password.psk[each.key].result
  router                          = google_compute_router.hddx.id
  ike_version                     = 2
}

resource "google_compute_router_interface" "hddx" {
  for_each = local.tunnels

  name       = "hddx-if-${each.key}"
  region     = var.region
  router     = google_compute_router.hddx.name
  ip_range   = "${cidrhost(each.value.cidr, 1)}/30"
  vpn_tunnel = google_compute_vpn_tunnel.hddx[each.key].name
}

resource "google_compute_router_peer" "hddx" {
  for_each = local.tunnels

  name                      = "hddx-bgp-${each.key}"
  region                    = var.region
  router                    = google_compute_router.hddx.name
  interface                 = google_compute_router_interface.hddx[each.key].name
  peer_ip_address           = cidrhost(each.value.cidr, 2)
  peer_asn                  = var.asn_siege
  advertised_route_priority = 100
}

# --- VM de test, sans IP externe : un petit serveur web, et SSH avec la clé de PC-Linux
resource "google_compute_instance" "hddx" {
  name         = "hddx-vm"
  machine_type = var.machine_type
  zone         = "${var.region}-a"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.hddx.id
  }

  metadata = merge(
    {
      block-project-ssh-keys = "true"
      startup-script         = templatefile("${path.module}/serveur-web.sh.tftpl", { nom = "Google Cloud" })
    },
    var.ssh_public_key == "" ? {} : { ssh-keys = "hddx:${var.ssh_public_key}" }
  )

  shielded_instance_config {
    enable_secure_boot          = true
    enable_vtpm                 = true
    enable_integrity_monitoring = true
  }
}
