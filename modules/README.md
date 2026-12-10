# Le code partagé

**Rien à modifier ici pour faire les TP.** Ce dossier contient le code appelé par les dossiers `cas-pratique-...`.

| Dossier | Contenu |
|---|---|
| `aws` | VPC, passerelle VPN, deux tunnels, instance de test |
| `azure` | Réseau virtuel, passerelle VPN, un tunnel, machine de test |
| `gcp` | VPC, passerelle HA VPN, deux tunnels, machine de test |

Dans chaque dossier :

| Fichier | Rôle |
|---|---|
| `main.tf` | Les ressources créées dans le cloud |
| `variables.tf` | Les réglages, avec leurs valeurs par défaut |
| `outputs.tf` | Les valeurs renvoyées |
| `asa.tftpl` | Le modèle de configuration du pare-feu, que Terraform remplit avec les adresses et les clés |
| `versions.tf` | Les versions nécessaires |
