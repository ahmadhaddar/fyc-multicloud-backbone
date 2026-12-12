# Cas pratique 2 : Azure

Le siège est relié à AWS, on ajoute Azure.

## Vous commencez le cas pratique 2

1. Le siège tourne : voir [le siège](../siege).
2. AWS fonctionne. Si vous l'avez supprimé après le cas pratique 1, le remonter avec [cas-pratique-1-aws](../cas-pratique-1-aws). C'est le point de départ du TP.
3. Faire ensuite Azure **à la main**, dans le portail, en suivant le guide du cours.

Ce dossier ne sert pas à faire le TP à votre place : il permet de le retrouver plus tard.

## Vous l'avez déjà fait et vous voulez le recréer

Il recrée le réseau virtuel, la passerelle VPN, le tunnel IKEv2 avec BGP et la machine HDDX-VM. **La passerelle met 30 à 45 minutes à se créer.**

Dans Azure Cloud Shell, en Bash. Terraform y est déjà installé.

```bash
git clone https://github.com/ahmadhaddar/fyc-multicloud-backbone.git
cd fyc-multicloud-backbone/cas-pratique-2-azure
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
terraform init
terraform apply
```

Configurer SIEGE avec le texte affiché par :

```bash
terraform output -raw config_asa
```

Il s'ajoute à la configuration AWS, qui reste en place.

## Vérifier

Sur SIEGE :

```
show crypto ikev2 sa
show bgp summary
show route bgp
```

Il faut une SA à l'état READY, un voisin de plus et la route `10.20.0.0/16`. `terraform output ip_privee_vm` donne l'adresse de la VM : depuis PC-Linux, `curl http://<adresse>` et `ssh hddxadmin@<adresse>` si la clé de PC-Linux est dans `ssh_public_key`.

## Supprimer

```bash
terraform destroy
```

Si vous avez fait Azure à la main : `az group delete --name HDDX-RG`.
