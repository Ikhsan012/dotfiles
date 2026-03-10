#!/bin/bash

# --- CONFIG ---
# Kita override config rofi sebentar biar cuma muncul kotak input (tanpa list di bawahnya)
# width: 500px biar agak lebar buat ngetik query panjang
# ROFI_OVERRIDE="window {width: 500px; height: 60px; border-radius: 20px;} listview {lines: 0;} inputbar {children: [prompt,entry];} entry {placeholder: 'Type to search Google...';}"

# --- INPUT ---
# -p " " adalah icon Google (butuh Nerd Font)
query=$(rofi -dmenu -p " " -theme-str "$ROFI_OVERRIDE")

# --- LOGIC ---
if [ -n "$query" ]; then
  # Cek apakah inputnya URL beneran (ada .com/.net/http)
  if [[ "$query" =~ ^(http|https):// ]] || [[ "$query" =~ \.(com|net|org|io|id)$ ]]; then
     brave "$query"
  else
     # Kalau bukan URL, cari di Google
     brave "https://www.google.com/search?q=$query"
  fi
fi