#!/bin/bash

# --- KONFIGURASI ---
TARGET_SSID="NamaWifiLu"       # Ganti dengan nama WiFi rumah lu
MOUNT_POINT="/mnt/nas_games"   # Folder tujuan di laptop
SERVER_SHARE="//192.168.1.1/Games" # Alamat NAS
# -------------------

INTERFACE=$1
STATUS=$2

# Cek apakah interface wireless yang aktif
if [ "$STATUS" = "up" ]; then
    # Cek kita lagi connect ke WiFi mana
    CURRENT_SSID=$(iwgetid -r)

    if [ "$CURRENT_SSID" == "$TARGET_SSID" ]; then
        echo "WiFi Rumah terdeteksi. Mounting NAS..."
        mount -t cifs -o credentials=/etc/samba/credentials,uid=1000,gid=1000 $SERVER_SHARE $MOUNT_POINT
    fi
fi

if [ "$STATUS" = "down" ] || [ "$STATUS" = "pre-down" ]; then
    # Kalau WiFi putus, unmount biar file manager gak nge-hang
    if mountpoint -q $MOUNT_POINT; then
        umount -l $MOUNT_POINT
    fi
fi