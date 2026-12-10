# Dépannage

**`terraform apply` refuse `ip_box`** : l'adresse est en IPv6 ou privée. Utiliser `curl -4 ifconfig.me`.

**Le tunnel ne monte pas** : c'est le pare-feu qui lance la connexion. Vérifier d'abord que PC-Siege sort sur Internet, puis que l'IP publique de la box n'a pas changé depuis le déploiement.

**`no space left on device` dans CloudShell** : lancer `source scripts/preparer-cloudshell.sh`, qui place les fichiers lourds de Terraform dans `/tmp`.

**CloudShell s'est fermé** : relancer le script, puis `terraform init`. L'état du déploiement est toujours là, il est dans votre dossier personnel.

**`WARNING: Ignoring duplicate transform sets` en collant la configuration** : sans conséquence. Ce réglage était déjà sur SIEGE.

**`show bgp summary` affiche `Idle`** : attendre une à deux minutes après le collage. Si rien ne change, SIEGE pointe sans doute vers un ancien déploiement : voir [changer-de-deploiement.md](siege/changer-de-deploiement.md).
