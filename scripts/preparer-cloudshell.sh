#!/usr/bin/env bash
# Prépare AWS CloudShell : installe Terraform et place les fichiers lourds dans /tmp.
# À lancer depuis la racine du dépôt, avec : source scripts/preparer-cloudshell.sh
# À relancer à chaque nouvelle session CloudShell, puis refaire terraform init.

TF_VERSION="1.17.3"

hddx_preparer() {
  local dossier archive base
  base="https://releases.hashicorp.com/terraform/${TF_VERSION}"
  archive="terraform_${TF_VERSION}_linux_amd64.zip"

  # CloudShell ne garde que 1 Go dans le dossier personnel : le provider AWS n'y tient pas bien
  export TF_DATA_DIR="/tmp/hddx-terraform"
  mkdir -p "$TF_DATA_DIR" "$HOME/bin"
  export PATH="$HOME/bin:$PATH"

  if command -v terraform >/dev/null 2>&1; then
    echo "Terraform est déjà installé."
    terraform version | head -1
    return 0
  fi

  dossier="$(mktemp -d)" || return 1
  curl -fsSLo "$dossier/$archive" "$base/$archive" || return 1
  curl -fsSLo "$dossier/sommes" "$base/terraform_${TF_VERSION}_SHA256SUMS" || return 1

  if ! (cd "$dossier" && grep " ${archive}\$" sommes | sha256sum -c - >/dev/null); then
    echo "Le fichier téléchargé ne correspond pas à la somme officielle. Arrêt."
    rm -rf "$dossier"
    return 1
  fi

  unzip -qo "$dossier/$archive" terraform -d "$HOME/bin" || return 1
  rm -rf "$dossier"
  terraform version | head -1
}

hddx_preparer
