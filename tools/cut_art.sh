#!/bin/bash
# Snijdt de tekeningen uit art/ op maat voor het spel. Alleen opnieuw draaien als er iets in art/ verandert. Vereist ImageMagick.
set -euo pipefail
cd "$(dirname "$0")/.."
I=Source/images
mkdir -p $I/machine $I/held $I/bg
for t in bos ruimte piraten draak; do cp art/achtergrond-$t.png $I/bg/$t.png; cp art/held-$t.png $I/held/$t.png; done
for s in thema kies typen opname einde kast; do cp art/scherm-$s.png $I/bg/scherm-$s.png; done

# Onderdelenblad: naam breedte x hoogte + x + y
while read -r naam maat; do convert art/machine-onderdelen.png -crop "$maat" +repage $I/machine/$naam.png; done <<'P'
tandwiel-groot 29x29+15+7
tandwiel-klein 19x19+61+12
ogen-open 28x19+15+52
ogen-dicht 28x19+57+52
ogen-blij 28x19+98+52
ogen-knijp 28x19+139+52
mond-lach 20x14+19+94
mond-kauw1 20x14+60+94
mond-kauw2 21x14+101+94
mond-kauw3 15x14+145+94
mond-nies 22x18+19+129
wolkje 21x18+61+129
P
# De zwengel draait in het spel, dus die gaat los van de romp: handvat apart, arm wordt getekend.
# Ook de twee losse pixelgroepjes op de plek van de tandwielen gaan weg, en de wijzer van de meter.
convert art/machine-romp.png -crop 25x12+144+49 +repage $I/machine/handvat.png
convert art/machine-romp.png -alpha on \
  \( +clone -alpha transparent -fill white -draw 'rectangle 84,75 88,80' -draw 'rectangle 91,104 95,108' -draw 'rectangle 68,99 73,104' \) -composite \
  -channel RGBA -region 40x40+133+45 -evaluate set 0 +channel +region \
  -fill black -draw 'rectangle 131,71 132,88' $I/machine/romp.png

mkdir -p Source/launcher
cp art/launcher-kaart.png Source/launcher/card.png
convert art/launcher-icoon.png -crop 136x136+115+10 +repage -colorspace Gray -filter box -resize 32x32! -threshold 62% Source/launcher/icon.png
