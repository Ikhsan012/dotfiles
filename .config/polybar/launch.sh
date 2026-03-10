#!/usr/bin/env bash

# Kill Polybar yang lagi jalan biar gak bentrok
killall -q polybar

# Tunggu sampe prosesnya bener-bener mati
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done

# Looping buat tiap monitor yang kedetect Xrandr
if type "xrandr"; > /dev/null; then
  for m in $(xrandr --query | grep " connected" | cut -d" " -f1); do
    # Lempar variable MONITOR ke polybar
    MONITOR=$m polybar --reload main -c ~/.config/polybar/config.ini &
  done
else
  # Fallback kalau xrandr gak ada
  polybar --reload main -c ~/.config/polybar/config.ini &
fi

echo "Polybar launched di semua monitor..."