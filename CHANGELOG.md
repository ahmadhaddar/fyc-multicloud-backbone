# Versions

## v0.4.0

- AWS testé en conditions réelles : déploiement, deux tunnels, BGP, ping, bascule d'un tunnel à l'autre, suppression
- Guide et dépannage précisés
- Pare-feu : plus de `security-level` sur les interfaces tunnel, refusé par l'ASAv 9.8
- Siège : PC-Linux, une petite Debian pour tester en web et en SSH
- Instances AWS, Azure et Google Cloud : petit serveur web et clé SSH de PC-Linux
- Google Cloud testé en conditions réelles : deux tunnels, BGP, bascule, panne de clé, panne de pare-feu
- Google Cloud : la règle de pare-feu s'appelle hddx-allow-siege et ouvre aussi SSH et le web
- Pare-feu : la policy IKEv2 de Google Cloud passe en 5, avant celle d'Azure, pour négocier le groupe 14
- Pare-feu : les route-maps du tunnel 2 sont posées avant l'activation du voisin BGP

## v0.3.0

- Google Cloud ajouté : le cas pratique 3 peut être recréé
- Pare-feu : Google Cloud a sa propre policy IKEv2 et n'écrase plus celle d'Azure

## v0.2.0

- Un dossier par cas pratique, avec son guide
- Le siège est inclus : lab EVE-NG et configurations de départ
- Une page de dépannage

## v0.1.0

- Première version : AWS et Azure en Terraform
- Configuration du pare-feu générée avec les adresses et les clés
- Contrôles automatiques : format, tests, sécurité, secrets
