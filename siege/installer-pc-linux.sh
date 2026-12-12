#!/bin/bash
# Cas pratique HDDX - ajoute l'image PC-Linux (Debian 12) à EVE-NG
# A lancer en root sur l'hôte EVE-NG : bash installer-pc-linux.sh
set -e
DOSSIER=/opt/unetlab/addons/qemu/linux-debian12-siege
URL=https://cloud.debian.org/images/cloud/bookworm/latest

mkdir -p "$DOSSIER" /tmp/seed-pc-linux
cd "$DOSSIER"

echo "1. Téléchargement de l'image Debian 12 officielle (environ 350 Mo)"
curl -4 -fL -o virtioa.qcow2 "$URL/debian-12-genericcloud-amd64.qcow2"
curl -4 -fsL "$URL/SHA512SUMS" | grep ' debian-12-genericcloud-amd64.qcow2$' \
  | awk '{print $1"  virtioa.qcow2"}' | sha512sum -c -

echo "2. Fichier de démarrage : adresse 192.168.10.20, curl, session hddx ouverte"
cd /tmp/seed-pc-linux
cat > meta-data <<'EOF'
instance-id: pc-linux-1
local-hostname: pc-linux
EOF
cat > network-config <<'EOF'
version: 2
ethernets:
  lan:
    match:
      name: "e*"
    addresses: [192.168.10.20/24]
    routes:
      - to: 0.0.0.0/0
        via: 192.168.10.1
    nameservers:
      addresses: [8.8.8.8]
EOF
cat > user-data <<'EOF'
#cloud-config
hostname: pc-linux
users:
  - name: hddx
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
    lock_passwd: false
chpasswd:
  expire: false
  users:
    - {name: hddx, password: hddx, type: text}
ssh_pwauth: false
apt:
  conf: |
    Acquire::ForceIPv4 "true";
packages: [curl]
write_files:
  - path: /etc/systemd/system/serial-getty@ttyS0.service.d/autologin.conf
    content: |
      [Service]
      ExecStart=
      ExecStart=-/sbin/agetty --autologin hddx --noclear %I 115200 linux
runcmd:
  - systemctl daemon-reload
  - systemctl restart serial-getty@ttyS0.service
EOF
genisoimage -quiet -output "$DOSSIER/cdrom.iso" -volid cidata -joliet -rock user-data meta-data network-config

echo "3. Droits EVE-NG"
/opt/unetlab/wrappers/unl_wrapper -a fixpermissions
echo "Terminé : image linux-debian12-siege prête dans $DOSSIER"
