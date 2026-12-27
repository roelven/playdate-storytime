# Scenes and screens

Everything that can be redrawn, with its size and what has to stay free. The Playdate screen is 400 x 240 pixels, pure black and white (grey is a dot pattern).

**Sending art:** PNG at exact pixel size, black and white only, no soft edges. Backgrounds are opaque; the machine and objects need a transparent background. Rough sketches are fine too.

## 1. The machine

About 180 x 150 px, now drawn in code (`UI.machine` in `Source/ui.lua`). The biggest character in the game.

| Pose | When | |
|---|---|---|
| Happy | Title, and after a sneeze | ![](scenes/titel.png) |
| Waiting for the crank | A word hangs above the funnel | ![](scenes/machine-draaien.png) |
| Chewing | After 2.5 turns it runs by itself | ![](scenes/machine-kauw.png) |
| Sneezing | A bad word was typed | ![](scenes/machine-nies.png) |

For animation, separate parts work best: body, funnel, large gear, small gear, eyes (open, blink, squeezed), mouth (smile, 3 chewing steps, sneeze). There is no crank on the drawing yet, which would be a good addition.

## 2. Story backgrounds

400 x 112 px each, at the top of the story screen. The text sits below. Up to six 64 x 64 px characters stand side by side with their feet at y = 106, so they cover most of y = 42 to 106. Keep that band calm and put the detail in the top 40 px.

| Theme | Hero | Empty | In use |
|---|---|---|---|
| Forest | Flap the fox | ![](scenes/achtergrond-bos.png) | ![](scenes/vertel-bos.png) |
| Space | Bliep the robot | ![](scenes/achtergrond-ruimte.png) | ![](scenes/vertel-ruimte.png) |
| Pirate ship | Koko the parrot | ![](scenes/achtergrond-piraten.png) | ![](scenes/vertel-piraten.png) |
| Castle | Smeul the dragon | ![](scenes/achtergrond-draak.png) | ![](scenes/vertel-draak.png) |

## 3. Heroes

64 x 64 px, standing on the ground line. Fox and robot are only heads now; parrot and dragon are full bodies. Four matching full-body heroes would tie the game together.

## 4. Other screens

400 x 240 px. These have no background at all now.

| Screen | Keep free | |
|---|---|---|
| Choose a theme (icons 96 and 64 px) | Reel in the middle, title, button hints | ![](scenes/thema.png) |
| Choose a word | Same reel | ![](scenes/kies.png) |
| Type a word | Right side, for the keyboard | ![](scenes/typen.png) |
| Record a sound | Microphone, level bar | ![](scenes/opname.png) |
| The end, with the parade | Title at the top, buttons at the bottom | ![](scenes/einde.png) |
| Bookshelf | Same reel. No shelf or books in sight yet | ![](scenes/kast.png) |

## 5. Launcher

`Source/launcher/card.png` (350 x 155 px) and `icon.png` (32 x 32 px).
