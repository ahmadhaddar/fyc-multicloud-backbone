# Tests sans compte Google Cloud : le provider est simulé
mock_provider "google" {}

run "deploiement" {
  variables {
    ip_box = "203.0.113.10"
  }

  assert {
    condition     = strcontains(output.config_asa, "neighbor 169.254.10.1 remote-as 64514")
    error_message = "La configuration du pare-feu ne contient pas le voisin BGP du tunnel 1."
  }

  assert {
    condition     = strcontains(output.config_asa, "crypto ikev2 policy 20") && !strcontains(output.config_asa, "crypto ikev2 policy 10")
    error_message = "La policy 10 est celle d'Azure : Google Cloud ne doit pas l'écraser."
  }

  assert {
    condition     = !strcontains(output.config_asa, "security-level")
    error_message = "Les interfaces Tunnel n'acceptent pas security-level sur l'ASA 9.8."
  }
}

run "refuse_une_ipv6" {
  command = plan

  module {
    source = "../modules/gcp"
  }

  variables {
    ip_box = "2001:db8::1"
  }

  expect_failures = [var.ip_box]
}

run "refuse_une_ip_privee" {
  command = plan

  module {
    source = "../modules/gcp"
  }

  variables {
    ip_box = "192.168.1.10"
  }

  expect_failures = [var.ip_box]
}
