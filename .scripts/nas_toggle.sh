#!/bin/bash

# --- KONFIGURASI ---
# Nama remote harus sama dengan yang ada di 'rclone listremotes'
REMOTE_NAME="mynas"
MOUNT_POINT="/mnt/mynas"

# Rofi setup (biar ganteng)
ROFI_CMD="rofi -dmenu -i -p 'Homelab FTP' -theme-str 'window {width: 300px;}' -lines 2"

# --- CEK DEPENDENSI ---
if ! command -v rclone &>/dev/null; then
  notify-send "Error" "Install 'rclone' dulu bro!" -u critical
  exit 1
fi

# Pastikan folder mount ada
if [ ! -d "$MOUNT_POINT" ]; then
  mkdir -p "$MOUNT_POINT"
fi

# --- LOGIKA UTAMA ---
# Cek apakah folder ter-mount
if mountpoint -q "$MOUNT_POINT"; then
  STATUS="MOUNTED"
  OPTIONS="⏏️ Disconnect (Unmount)"
else
  STATUS="UNMOUNTED"
  OPTIONS="🔗 Connect (Mount Rclone)"
fi

# Tampilkan Rofi & Tangkap Pilihan
CHOSEN=$(echo -e "$OPTIONS" | eval $ROFI_CMD)

case "$CHOSEN" in
*"Connect"*)
  notify-send "NAS Manager" "Mounting via Rclone..."

  # COMMAND SAKTI RCLONE
  # --daemon: Jalan di background
  # --vfs-cache-mode writes: Support write/edit file stabil (penting buat coding/edit foto langsung di NAS)
  # --no-modtime: Biar gak error permission waktu update timestamp file
  rclone mount "$REMOTE_NAME": "$MOUNT_POINT" \
    --daemon \
    --vfs-cache-mode writes \
    --allow-other \
    --no-modtime \
    --transfers 4

  # Kasih napas 2 detik buat mounting process
  sleep 2

  if mountpoint -q "$MOUNT_POINT"; then
    notify-send "NAS Success" "Connected! Folder: $MOUNT_POINT" -u normal
  else
    notify-send "NAS Failed" "Gagal mounting. Cek 'rclone lsd $REMOTE_NAME:' manual." -u critical
  fi
  ;;

*"Disconnect"*)
  notify-send "NAS Manager" "Unmounting..."

  # Unmount clean pake fusermount
  fusermount -u "$MOUNT_POINT"

  # Fallback kalau fusermount gagal (misal file lagi dipake)
  if [ $? -ne 0 ]; then
    umount -l "$MOUNT_POINT"
  fi

  if ! mountpoint -q "$MOUNT_POINT"; then
    notify-send "NAS Manager" "Disconnected safely." -u normal
  else
    notify-send "NAS Error" "Gagal unmount! Tutup dulu file manager/terminal di folder itu." -u critical
  fi
  ;;
esac
