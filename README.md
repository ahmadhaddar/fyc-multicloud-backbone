# Multicloud Backbone

Relier un réseau d'entreprise à AWS, Azure et Google Cloud, par des VPN IPsec et BGP.

L'entreprise est simulée dans EVE-NG avec un pare-feu Cisco ASAv. Le côté cloud est en Terraform. Lab du cours FYC (ESGI).

```
                                        +--> AWS     10.10.0.0/16   2 tunnels IKEv1
PC-Siege ---- SIEGE (Cisco ASAv) -------+--> Azure   10.20.0.0/16   1 tunnel IKEv2
192.168.10.0/24      AS 65000           +--> Google  10.30.1.0/24   2 tunnels IKEv2
```

## Par où commencer

| Votre situation | Où aller |
|---|---|
| Je n'ai plus mon lab EVE-NG, ou SIEGE est vide | [siege](siege) |
| Je commence le cas pratique 2 et j'ai supprimé AWS | [cas-pratique-1-aws](cas-pratique-1-aws) |
| Je commence le cas pratique 3, ou je veux recréer Azure | [cas-pratique-2-azure](cas-pratique-2-azure) |
| Je veux recréer Google Cloud | [cas-pratique-3-gcp](cas-pratique-3-gcp) |
| Quelque chose ne marche pas | [depannage.md](depannage.md) |

Chaque dossier a son propre guide, à suivre de haut en bas.

## Ce qu'il y a dans le dépôt

| Dossier | Contenu |
|---|---|
| `siege` | Le lab EVE-NG et les configurations de départ |
| `cas-pratique-1-aws` | Recréer le côté AWS |
| `cas-pratique-2-azure` | Recréer le côté Azure |
| `cas-pratique-3-gcp` | Recréer le côté Google Cloud |
| `modules` | Le code appelé par les cas pratiques, rien à y modifier |
| `scripts` | Installer Terraform dans AWS CloudShell |
| `.github` | Les contrôles lancés à chaque modification |

## À savoir avant de déployer

- **Ça coûte de l'argent.** Les passerelles VPN sont facturées à l'heure, même sans trafic. Faire `terraform destroy` à la fin de chaque séance.
- **Vos clés restent chez vous.** Elles sont générées au déploiement et enregistrées dans `terraform.tfstate`, en clair. Ce fichier et `terraform.tfvars` sont ignorés par git : ne les publiez pas et ne les envoyez à personne.

## Versions

Les versions et leurs changements sont dans [CHANGELOG.md](CHANGELOG.md).
