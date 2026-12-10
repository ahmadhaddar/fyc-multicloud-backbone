# Retirer un ancien déploiement du pare-feu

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

## Retirer Google Cloud

```
conf t
router bgp 65000
 address-family ipv4 unicast
  no neighbor <ANCIEN_VOISIN_TUN1>
  no neighbor <ANCIEN_VOISIN_TUN2>
 exit-address-family
no interface Tunnel4
no interface Tunnel5
clear configure access-list GCP-TUN1-IN
clear configure access-list GCP-TUN2-IN
clear configure tunnel-group <ANCIENNE_IP_GCP_TUN1>
clear configure tunnel-group <ANCIENNE_IP_GCP_TUN2>
end
```

## Ensuite

Coller ensuite la sortie de `terraform output -raw config_asa`.
