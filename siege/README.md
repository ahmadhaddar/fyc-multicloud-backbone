# Le siège, dans EVE-NG

Le réseau de l'entreprise HDDX : deux postes (PC-Siege, un VPCS, et PC-Linux, une petite Debian) derrière un pare-feu Cisco ASAv (SIEGE), qui sort sur Internet par la box.

```
PC-Siege  192.168.10.10 --+
                          +-- SIEGE (ASAv) ---- Cloud9 ---- hôte EVE-NG ---- box ---- Internet
PC-Linux  192.168.10.20 --+   192.168.10.1 / 10.199.199.2   10.199.199.1
```

| Fichier | À quoi il sert |
|---|---|
| `lab-eve-ng.zip` | Le lab à importer dans EVE-NG |
| `config-reseau-cloud9.txt` | Sortie Internet du lab, sur l'hôte EVE-NG |
| `config-pare-feu-siege.txt` | Configuration de départ de SIEGE |
| `config-pc-siege.txt` | Adresse IP de PC-Siege |
| `installer-pc-linux.sh` | Ajoute l'image Debian de PC-Linux à EVE-NG |
| `changer-de-deploiement.md` | Retirer un ancien VPN avant d'en remettre un nouveau |

## Repartir de zéro

À faire si vous n'avez plus le lab du cas pratique 1, ou si SIEGE a été réinitialisé.

1. **Réseau** : sur l'hôte EVE-NG, appliquer `config-reseau-cloud9.txt`. La marche à suivre est en tête du fichier.
2. **Lab** : dans EVE-NG, importer `lab-eve-ng.zip`, l'ouvrir et démarrer les nœuds. Le premier démarrage de l'ASAv prend 2 à 3 minutes.
3. **Pare-feu** : dans la console de SIEGE, taper `enable` (mot de passe vide), puis `conf t`, et coller `config-pare-feu-siege.txt`.
4. **Poste** : dans la console de PC-Siege, coller `config-pc-siege.txt`.
5. **Test** : depuis PC-Siege, `ping 8.8.8.8` doit répondre.

## PC-Linux

PC-Siege ne sait faire que du ping. PC-Linux sert à tester une page web (`curl`) et une connexion SSH vers les machines des clouds.

1. Sur l'hôte EVE-NG, en root : `bash installer-pc-linux.sh`. Le script télécharge l'image Debian 12 officielle, vérifie son empreinte et prépare son fichier de démarrage.
2. Le lab contient déjà le nœud PC-Linux. Le démarrer : le premier démarrage dure environ cinq minutes. La machine prend l'adresse 192.168.10.20, installe `curl` et ouvre la session `hddx` toute seule.
3. Créer la clé SSH : `ssh-keygen -t ed25519 -N "" -f ~/.ssh/id_ed25519`, puis `cat ~/.ssh/id_ed25519.pub`. Cette clé publique se met dans `ssh_public_key` des fichiers `terraform.tfvars`.

Le siège est prêt. Passer à [AWS](../cas-pratique-1-aws).

## L'image du pare-feu

Le lab attend une image nommée `asav-981`. Elle n'est pas fournie ici : c'est un logiciel Cisco sous licence. Si la vôtre porte un autre nom, la choisir dans les réglages du nœud SIEGE.
