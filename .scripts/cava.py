import sys
import subprocess
import os

# Karakter bar yang mau dipake (dari kosong sampe penuh)
# Pake karakter Braille (pastikan font lo support, JetBrainsMono support kok)
bar_characters = " ⠀⣀⣤⣶⣿"

# Jalanin CAVA dengan config khusus tadi

config_path = os.path.expanduser("~/.config/cava/config_polybar")

# Panggil CAVA pake path yang udah di-expand
proc = subprocess.Popen(['cava', '-p', config_path], stdout=subprocess.PIPE)

while True:
    line = proc.stdout.readline()
    if not line:
        break
    
    # Baca data raw, ubah jadi list angka
    the_line = line.decode('utf-8').strip()
    if not the_line: continue
    
    bars = the_line.split(";")[:-1] # Split data
    
    # Mapping angka ke karakter visual
    output = ""
    for b in bars:
        try:
            val = int(b)
            if val < len(bar_characters):
                output += bar_characters[val]
            else:
                output += bar_characters[-1]
        except ValueError:
            pass
            
    # Print ke stdout biar dibaca Polybar
    print(output)
    sys.stdout.flush()
