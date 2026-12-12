# Cas pratique 3 : Google Cloud

Le siège est relié à AWS et à Azure, on ajoute Google Cloud avec deux tunnels.

## Vous commencez le cas pratique 3

1. Le siège tourne : voir [le siège](../siege).
2. AWS et Azure fonctionnent. Si vous les avez supprimés, les remonter avec [cas-pratique-1-aws](../cas-pratique-1-aws) puis [cas-pratique-2-azure](../cas-pratique-2-azure). Lancer Azure en premier : sa passerelle met 30 à 45 minutes.
3. Faire ensuite Google Cloud **à la main**, dans la console, en suivant le guide du cours.

Ce dossier ne sert pas à faire le TP à votre place : il permet de le retrouver plus tard.

## Vous l'avez déjà fait et vous voulez le recréer

Il recrée le VPC, la passerelle HA VPN, les deux tunnels IKEv2 avec BGP et la machine hddx-vm, en 5 minutes environ.

Il faut un projet Google Cloud avec la facturation activée. Dans Google Cloud Shell :

```bash
git clone https://github.com/ahmadhaddar/fyc-multicloud-backbone.git
cd fyc-multicloud-backbone/cas-pratique-3-gcp
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
gcloud config set project <ID_DU_PROJET>
export GOOGLE_CLOUD_PROJECT=$(gcloud config get-value project)
gcloud services enable compute.googleapis.com
terraform init
terraform apply
```

Configurer SIEGE avec le texte affiché par :

```bash
terraform output -raw config_asa
```

Il s'ajoute aux configurations AWS et Azure, qui restent en place.

## Vérifier

Sur SIEGE :

```
show crypto ikev2 sa
show bgp summary
show route bgp
```

Il faut deux SA de plus à l'état READY, deux voisins de plus et la route `10.30.1.0/24`. `terraform output ip_privee_vm` donne l'adresse de la VM à tester depuis le siège.

## Supprimer

```bash
terraform destroy
```

Si vous avez fait Google Cloud à la main, utiliser le script de nettoyage fourni avec le cours.
