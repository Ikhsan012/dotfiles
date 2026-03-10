#!/bin/bash

# Opsi Menu
shutdown=" Shutdown"
reboot=" Reboot"
lock=" Lock"
suspend=" Suspend"
logout=" Logout"

# Gabungin opsi dipisah baris baru
options="$shutdown\n$reboot\n$lock\n$suspend\n$logout"

# Tampilkan Menu Rofi
# -p "Power" itu judul menu-nya
selected=$(echo -e "$options" | rofi -dmenu -i -p "Power System" -width 20 -lines 5)

# Eksekusi sesuai pilihan user
case $selected in
    "$shutdown")
        systemctl poweroff
        ;;
    "$reboot")
        systemctl reboot
        ;;
    "$lock")
        # Kalau lu pake blurlock (bawaan manjaro)
        betterlockscreen -l dim
        # Kalau gak ada, pake i3lock biasa:
        # i3lock -c 000000
        ;;
    "$suspend")
        systemctl suspend
        ;;
    "$logout")
        i3-msg exit
        ;;
esac
