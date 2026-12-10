# Le siège, dans EVE-NG

Le réseau de l'entreprise HDDX : un poste (PC-Siege) derrière un pare-feu Cisco ASAv (SIEGE), qui sort sur Internet par la box.

```
PC-Siege ---- SIEGE (ASAv) ---- Cloud9 ---- hôte EVE-NG ---- box ---- Internet
192.168.10.10   192.168.10.1 / 10.199.199.2   10.199.199.1
```

| Fichier | À quoi il sert |
|---|---|
| `lab-eve-ng.zip` | Le lab à importer dans EVE-NG |
| `config-reseau-cloud9.txt` | Sortie Internet du lab, sur l'hôte EVE-NG |
| `config-pare-feu-siege.txt` | Configuration de départ de SIEGE |
| `config-pc-siege.txt` | Adresse IP de PC-Siege |
| `changer-de-deploiement.md` | Retirer un ancien VPN avant d'en remettre un nouveau |

## Repartir de zéro

À faire si vous n'avez plus le lab du cas pratique 1, ou si SIEGE a été réinitialisé.

1. **Réseau** : sur l'hôte EVE-NG, appliquer `config-reseau-cloud9.txt`. La marche à suivre est en tête du fichier.
2. **Lab** : dans EVE-NG, importer `lab-eve-ng.zip`, l'ouvrir et démarrer les deux nœuds. Le premier démarrage de l'ASAv prend 2 à 3 minutes.
3. **Pare-feu** : dans la console de SIEGE, taper `enable` (mot de passe vide), puis `conf t`, et coller `config-pare-feu-siege.txt`.
4. **Poste** : dans la console de PC-Siege, coller `config-pc-siege.txt`.
5. **Test** : depuis PC-Siege, `ping 8.8.8.8` doit répondre.

Le siège est prêt. Passer à [AWS](../cas-pratique-1-aws).

## L'image du pare-feu

Le lab attend une image nommée `asav-981`. Elle n'est pas fournie ici : c'est un logiciel Cisco sous licence. Si la vôtre porte un autre nom, la choisir dans les réglages du nœud SIEGE.
