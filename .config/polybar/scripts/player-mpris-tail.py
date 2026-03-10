#!/usr/bin/env python3
import time
import sys
import subprocess

# --- KONFIGURASI ICON TOMBOL (Sesuai Request) ---
ICON_PREV  = ""
ICON_PLAY  = ""
ICON_PAUSE = ""
ICON_NEXT  = ""

def get_player_status():
    try:
        # 1. Cek semua player yang terdaftar di sistem
        players = subprocess.check_output(["playerctl", "-l"], text=True).splitlines()
        
        active_player = None
        current_status = "Stopped"
        
        # 2. Prioritaskan player yang statusnya 'Playing'
        for player in players:
            status = subprocess.check_output(["playerctl", "-p", player, "status"], text=True).strip()
            if status == "Playing":
                active_player = player
                current_status = "Playing"
                break
            elif status == "Paused":
                # Cadangan kalau gak ada yang play, kita ambil yang pause terakhir
                active_player = player
                current_status = "Paused"

        if not active_player:
            return ""

        # 3. Ambil Metadata (Artist & Title)
        # Pake try-except per item biar gak crash kalau metadata kosong
        try:
            artist = subprocess.check_output(["playerctl", "-p", active_player, "metadata", "artist"], text=True).strip()
        except:
            artist = ""
            
        try:
            title = subprocess.check_output(["playerctl", "-p", active_player, "metadata", "title"], text=True).strip()
        except:
            title = "Unknown"

        # 4. Logic Tombol Klik (Action Tags Polybar)
        # Spasi di dalam string itu penting biar gak nempel banget
        btn_prev = f"%{{A1:playerctl previous:}}{ICON_PREV}%{{A}}"
        btn_next = f"%{{A1:playerctl next:}}{ICON_NEXT}%{{A}}"
        
        if current_status == "Playing":
            btn_play = f"%{{A1:playerctl play-pause:}}{ICON_PAUSE}%{{A}}"
        else:
            btn_play = f"%{{A1:playerctl play-pause:}}{ICON_PLAY}%{{A}}"

        # 5. Format Text (Artist - Title)
        # Kalau artist kosong, cuma tampilkan Title
        if artist:
            text_display = f"{artist} - {title}"
        else:
            text_display = title

        # Truncate kalau kepanjangan (opsional, sesuaikan selera)
        if len(text_display) > 40:
            text_display = text_display[:37] + "..."

        # 6. Final Output: [Prev] [Play/Pause] [Next]   Artist - Title
        # Gw kasih extra spasi di antara tombol biar enak diklik
        return f"{btn_prev} {btn_play} {btn_next}  {text_display}"
        
    except Exception:
        # Return string kosong biar modul hide otomatis kalau error/gak ada player
        return ""

def main():
    while True:
        print(get_player_status(), flush=True)
        time.sleep(1) # Refresh rate

if __name__ == "__main__":
    main()
