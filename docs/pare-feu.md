# Remettre le pare-feu à zéro

À chaque déploiement, les IP publiques des passerelles et les clés changent. Si SIEGE contient encore un ancien déploiement, on retire l'ancienne configuration avant de coller la nouvelle.

## Repérer les anciennes valeurs

```
show run tunnel-group
show run interface Tunnel1
show run router bgp
```

## Retirer AWS

Remplacer les valeurs entre `< >` par celles affichées au-dessus. Si vous avez fait le cas pratique 1 dans la console AWS, les voisins BGP n'ont pas les mêmes adresses que ceux de Terraform : il faut bien les retirer aussi.

```
conf t
router bgp 65000
 address-family ipv4 unicast
  no neighbor <ANCIEN_VOISIN_TUN1>
  no neighbor <ANCIEN_VOISIN_TUN2>
 exit-address-family
no interface Tunnel1
no interface Tunnel2
clear configure tunnel-group <ANCIENNE_IP_AWS_TUN1>
clear configure tunnel-group <ANCIENNE_IP_AWS_TUN2>
end
```

## Retirer Azure

```
conf t
router bgp 65000
 address-family ipv4 unicast
  no neighbor <ANCIENNE_IP_BGP_AZURE>
 exit-address-family
no route AZURE <ANCIENNE_IP_BGP_AZURE> 255.255.255.255 192.168.100.2 1
no interface Tunnel3
clear configure access-list AZURE-IN
clear configure tunnel-group <ANCIENNE_IP_AZURE>
end
```

Coller ensuite la sortie de `terraform output -raw config_asa`.

# Dépannage

**`terraform apply` refuse `ip_box`** : l'adresse est en IPv6 ou privée. Utiliser `curl -4 ifconfig.me`.

**Le tunnel ne monte pas** : c'est le pare-feu qui lance la connexion. Vérifier d'abord que PC-Siege sort sur Internet, puis que l'IP publique de la box n'a pas changé depuis le déploiement.

**`no space left on device` dans CloudShell** : lancer `source scripts/preparer-cloudshell.sh`, qui place les fichiers lourds de Terraform dans `/tmp`.

**CloudShell s'est fermé** : relancer le script, puis `terraform init`. L'état du déploiement est toujours là, il est dans votre dossier personnel.
