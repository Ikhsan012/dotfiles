#!/bin/bash

# --- VARS ---
theme="$HOME/.config/rofi/sidebar.rasi"

# Ambil Info Sistem
# 1. JAM (Buat Header)
TIME=$(date "+%H:%M")
DATE=$(date "+%a, %d %b")

# 2. STATUS
# Cek Volume
vol=$(pamixer --get-volume)
if [ "$vol" -eq "0" ]; then vol_icon=""; else vol_icon=""; fi

# Cek Musik (Playerctl)
# Kalau gak ada lagu, tampilin "No Music"
if pgrep -x "spotify" > /dev/null || pgrep -x "mpv" > /dev/null; then
    song=$(playerctl metadata --format "{{ artist }} - {{ title }}" | cut -c 1-25)
    status=$(playerctl status)
    if [ "$status" == "Playing" ]; then music_icon=""; else music_icon=""; fi
else
    song="No Music Playing"
    music_icon=""
fi

# Cek Wifi
wifi=$(nmcli -t -f ACTIVE,SSID dev wifi | grep '^yes' | cut -d: -f2)
if [ -z "$wifi" ]; then wifi="Disconnected"; wifi_icon="睊"; else wifi_icon=""; fi

# --- MENU ITEMS ---
# Format: "Icon  Keterangan"
# Kita pake trick "non-breaking space" atau echo biasa

# Item 1: Music Control (Tampilkan Judul Lagu)
item_music="$music_icon  $song"

# Item 2: Volume Control
item_vol="$vol_icon  Volume: $vol%"

# Item 3: WiFi
item_wifi="$wifi_icon  $wifi"

# Item 4: Bluetooth
item_bt="  Bluetooth"

# Item 5: Screenshot
item_shot="  Screenshot"

# Item 6: Power
item_power="  Power Menu"

# --- RENDER ROFI ---
# -p "$TIME" : Menjadikan Jam sebagai Judul Besar di atas
# -mesg : Menampilkan Tanggal di bawah judul
chosen=$(echo -e "$item_music\n$item_vol\n$item_wifi\n$item_bt\n$item_shot\n$item_power" | rofi -dmenu -p "$TIME  |  $DATE" -theme "$theme")

# --- ACTION ---
case "$chosen" in
    "$item_music")
        playerctl play-pause
        ;;
    "$item_vol")
        # Buka Pavucontrol kalau diklik
        pavucontrol
        ;;
    "$item_wifi")
        ~/.config/i3/scripts/rofi_wifi.sh
        ;;
    "$item_bt")
        blueman-manager
        ;;
    "$item_shot")
        i3-scrot
        ;;
    "$item_power")
        /home/ikhsannull/.config/polybar/powermenu.sh
        ;;
esac