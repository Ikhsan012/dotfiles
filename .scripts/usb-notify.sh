#!/bin/bash

# --- CONFIGURATION ---
# Ganti dengan username lu (wajib, biar dunst tau mau kirim ke siapa)
X_USER="ikhsannull" 
# Export display ID (biasanya :0 kalau single user)
export DISPLAY=:0

# --- LOGIC ---
ACTION=$1
DEVICE=$2

# Dapetin DBus Session user biar root bisa ngirim notif ke user
# Ini hack paling ampuh buat kasus udev -> user session
DBUS_ADDR="unix:path=/run/user/$(id -u $X_USER)/bus"
export DBUS_SESSION_BUS_ADDRESS="$DBUS_ADDR"

# Ambil info device (Nama produk) kalau ada
if [ "$ACTION" == "add" ]; then
    # Tunggu bentar biar sysfs populate datanya
    sleep 1
    # Coba cari nama produk dari sysfs
    if [ -f "/sys$DEVICE/product" ]; then
        DEV_NAME=$(cat "/sys$DEVICE/product")
    else
        DEV_NAME="Unknown Device"
    fi
    
    TITLE="USB Connected"
    ICON="drive-removable-media"
    MSG="Device: <b>$DEV_NAME</b> connected."
    
elif [ "$ACTION" == "remove" ]; then
    TITLE="USB Disconnected"
    ICON="drive-removable-media"
    MSG="A device has been unplugged."
fi

# Kirim ke Dunst via user
if [ ! -z "$X_USER" ]; then
    su $X_USER -c "/usr/bin/notify-send -u normal -i '$ICON' '$TITLE' '$MSG'"
fi
