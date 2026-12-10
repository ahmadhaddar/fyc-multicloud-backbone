# Tests sans compte AWS : le provider est simulé
mock_provider "aws" {
  mock_resource "aws_vpn_connection" {
    defaults = {
      tunnel1_address       = "198.51.100.1"
      tunnel2_address       = "198.51.100.2"
      tunnel1_preshared_key = "cle-de-test-1"
      tunnel2_preshared_key = "cle-de-test-2"
    }
  }
}

run "deploiement" {
  variables {
    ip_box = "203.0.113.10"
  }

  assert {
    condition     = strcontains(output.config_asa, "tunnel destination 198.51.100.1")
    error_message = "La configuration du pare-feu ne contient pas l'IP du tunnel 1."
  }

  assert {
    condition     = strcontains(output.config_asa, "neighbor 169.254.101.1 remote-as 64512")
    error_message = "La configuration du pare-feu ne contient pas le voisin BGP du tunnel 1."
  }

  assert {
    condition     = strcontains(output.config_asa, "network 192.168.10.0 mask 255.255.255.0")
    error_message = "Le réseau du siège n'est pas annoncé."
  }
}

run "refuse_une_ipv6" {
  command = plan

  module {
    source = "../../modules/aws"
  }

  variables {
    ip_box = "2001:db8::1"
  }

  expect_failures = [var.ip_box]
}

run "refuse_une_ip_privee" {
  command = plan

  module {
    source = "../../modules/aws"
  }

  variables {
    ip_box = "192.168.1.10"
  }

  expect_failures = [var.ip_box]
}
