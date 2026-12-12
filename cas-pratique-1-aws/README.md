# Cas pratique 1 : AWS

Recrée tout le côté AWS du TP, en 6 minutes environ : le VPC, la passerelle VPN, les deux tunnels IPsec avec BGP et l'instance HDDX-EC2.

**À utiliser** si vous avez déjà fait le cas pratique 1 et supprimé vos ressources. Si vous le découvrez, faites-le d'abord à la main dans la console AWS : c'est le but du TP.

## Avant de commencer

- Le siège tourne dans EVE-NG et PC-Siege sort sur Internet. Sinon, voir [le siège](../siege).
- Vous avez votre IP publique. Sur l'hôte EVE-NG : `curl -4 ifconfig.me`

## 1. Préparer

Dans AWS CloudShell. Il est déjà connecté à votre compte, il n'y a aucune clé à créer.

```bash
git clone https://github.com/ahmadhaddar/fyc-multicloud-backbone.git
cd fyc-multicloud-backbone
source scripts/preparer-cloudshell.sh
cd cas-pratique-1-aws
```

## 2. Donner votre IP

```bash
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

C'est le seul fichier à modifier : votre IP publique, et, à partir du cas pratique 2, la clé publique de PC-Linux sur la ligne `ssh_public_key`. Git l'ignore, il reste chez vous.

## 3. Déployer

```bash
terraform init
terraform plan
terraform apply
```

## 4. Configurer SIEGE

```bash
terraform output -raw config_asa
```

Copier tout le texte affiché et le coller dans la console de SIEGE, après `enable`. Vos adresses et vos clés sont déjà dedans.

Si SIEGE contient encore un ancien VPN, [le retirer d'abord](../siege/changer-de-deploiement.md).

## 5. Vérifier

Sur SIEGE, après une ou deux minutes :

```
show crypto ikev1 sa
show bgp summary
show route bgp
```

Il faut deux SA à l'état `MM_ACTIVE`, deux voisins BGP avec `1` dans la dernière colonne, et la route `10.10.0.0/16`. Puis, dans CloudShell, `terraform output ip_privee_ec2` donne l'adresse de l'instance : la pinguer depuis PC-Siege, ou, depuis PC-Linux, `curl http://<adresse>` et `ssh ec2-user@<adresse>` si la clé de PC-Linux est dans `ssh_public_key`.

## 6. Supprimer

```bash
terraform destroy
```

Dans le même dossier, sinon Terraform ne retrouve pas vos ressources. Le VPN est facturé à l'heure, même sans trafic.

## Les fichiers

| Fichier | Rôle |
|---|---|
| `terraform.tfvars.example` | Modèle à copier, avec votre IP |
| `main.tf` | Appelle le code du dossier `modules/aws` |
| `variables.tf` | Ce qu'on peut régler |
| `outputs.tf` | Ce que Terraform affiche à la fin |
| `versions.tf` | Versions de Terraform et du provider AWS |
| `lab.tftest.hcl` | Tests automatiques, sans compte AWS |
