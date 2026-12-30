# Scenes and screens

Every drawing in the game. The originals are in `art/`; after changing one, run `tools/cut_art.sh` (needs ImageMagick) and `make`.

**Format:** PNG at the exact pixel size, black and white only, no soft edges. Backgrounds are opaque; the machine and heroes need a transparent background.

## The machine

`art/machine-romp.png` (180 x 150 px) and `art/machine-onderdelen.png` (gears, eyes, mouths, puff). The script cuts the parts by position, so keep the layout of the parts sheet or change the coordinates in the script. The crank arm is drawn in code so it can turn.

| Pose | |
|---|---|
| Happy | ![](scenes/titel.png) |
| Waiting for the crank | ![](scenes/machine-draaien.png) |
| Chewing | ![](scenes/machine-kauw.png) |
| Sneezing | ![](scenes/machine-nies.png) |
| Relieved | ![](scenes/machine-opgelucht.png) |

## Story backgrounds and heroes

`art/achtergrond-*.png` (400 x 112 px) and `art/held-*.png` (64 x 64 px). Up to six characters stand side by side with their feet at y = 106, so the detail belongs in the top 40 px.

| Forest, Flap | Space, Bliep |
|---|---|
| ![](scenes/vertel-bos.png) | ![](scenes/vertel-ruimte.png) |

| Pirate ship, Koko | Castle, Smeul |
|---|---|
| ![](scenes/vertel-piraten.png) | ![](scenes/vertel-draak.png) |

## Other screens

`art/scherm-*.png` (400 x 240 px). Text and buttons get a white backing, so drawings may run underneath them.

| Theme | Word |
|---|---|
| ![](scenes/thema.png) | ![](scenes/kies.png) |

| Typing | Recording |
|---|---|
| ![](scenes/typen.png) | ![](scenes/opname.png) |

| The end | Bookshelf |
|---|---|
| ![](scenes/einde.png) | ![](scenes/kast.png) |

The title, grinding and sneezing screens have no background.

## Launcher

`art/launcher-kaart.png` (350 x 155 px) is used as is. `art/launcher-icoon.png` is scaled down to 32 x 32 px.
