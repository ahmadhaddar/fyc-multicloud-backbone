# Multicloud Backbone

Relier un réseau d'entreprise à AWS et Azure en VPN IPsec et BGP, avec Terraform. Le siège est simulé dans EVE-NG avec un pare-feu Cisco ASAv. Lab du cours FYC (ESGI).

Ce dépôt recrée la partie cloud en quelques commandes. Il sert surtout à une chose : **reprendre un cas pratique là où on s'était arrêté**, après avoir tout supprimé pour ne pas payer.

| Dossier | Cas pratique | Ce qui est créé | Durée |
|---|---|---|---|
| `labs/cp1-aws` | 1 | VPC, passerelle VPN, 2 tunnels IKEv1 + BGP, instance HDDX-EC2 | environ 5 min |
| `labs/cp2-azure` | 2 | Réseau virtuel, passerelle VPN, 1 tunnel IKEv2 + BGP, HDDX-VM | 30 à 45 min |

> Les passerelles VPN sont facturées à l'heure, même sans trafic. Pensez à `terraform destroy` en fin de séance.

## Vous commencez le cas pratique 2 et AWS est supprimé

C'est le cas prévu. On remonte AWS avec Terraform, puis on fait Azure à la main en suivant le guide.

### 1. Ouvrir AWS CloudShell et récupérer le dépôt

CloudShell est déjà connecté à votre compte : aucune clé d'accès à créer ni à copier.

```bash
git clone https://github.com/ahmadhaddar/fyc-multicloud-backbone.git
cd fyc-multicloud-backbone
source scripts/preparer-cloudshell.sh
```

### 2. Renseigner votre adresse IP

Sur l'hôte EVE-NG :

```bash
curl -4 ifconfig.me
```

Puis dans CloudShell :

```bash
cd labs/cp1-aws
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars
```

C'est le seul fichier à modifier. Il est ignoré par git : il reste chez vous.

### 3. Déployer

```bash
terraform init
terraform plan
terraform apply
```

### 4. Configurer le pare-feu

```bash
terraform output -raw config_asa
```

La commande affiche la configuration complète, avec vos adresses et vos clés. La coller dans la console de SIEGE, après `enable`.

Si le pare-feu contient encore les tunnels d'un ancien déploiement, voir d'abord [Remettre le pare-feu à zéro](siege/changer-de-deploiement.md).

### 5. Vérifier

Sur SIEGE :

```
show crypto ikev1 sa
show bgp summary
show route bgp
```

Les deux voisins sont établis et la route `10.10.0.0/16` est présente. Depuis PC-Siege, pinguer l'adresse donnée par `terraform output ip_privee_ec2`.

### 6. Tout supprimer à la fin

```bash
terraform destroy
```

À lancer depuis le même dossier : c'est là que se trouve l'état de votre déploiement.

## Redéployer Azure

Même principe dans Azure Cloud Shell (Bash), dossier `labs/cp2-azure`. Une seule commande en plus, avant `terraform plan` :

```bash
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
```

## Où sont les secrets

- Les clés des tunnels sont générées au déploiement. Elles ne sont jamais écrites dans le code.
- Elles se trouvent dans `terraform.tfstate`, en clair. Ce fichier, comme `terraform.tfvars`, est ignoré par git. **Ne le publiez pas et ne l'envoyez à personne.**
- `terraform output` masque la configuration du pare-feu. Il faut la demander avec `-raw`.

## Organisation

```
modules/    le code de chaque cloud, réutilisable
labs/       ce qu'on lance : un dossier par cas pratique
scripts/    préparation de CloudShell
docs/       pare-feu, dépannage
.github/    contrôles automatiques
```

## Contrôles automatiques

À chaque modification, GitHub Actions vérifie le format, la validité du code, les tests, les règles de sécurité et l'absence de secret. Cette chaîne n'a aucun accès à un compte cloud : elle ne déploie rien.

Pour lancer les mêmes vérifications chez soi :

```bash
terraform fmt -check -recursive
cd labs/cp1-aws && terraform init -backend=false && terraform validate && terraform test
```
