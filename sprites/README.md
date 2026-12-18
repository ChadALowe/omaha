# Custom sprites (Aseprite)

Every graphic in the game is generated in code. If you put a PNG with a matching name in this
folder, the game uses yours instead. Missing files are fine: the built-in art is used for those.

**Get the templates:** run `play.bat`, then press **T** on the title screen. The browser downloads
every built-in graphic as a PNG. Open them in Aseprite, paint over them, and export to this folder
with the same name (File > Export Sprite Sheet, layout **Horizontal strip**, no padding, or
just File > Save As .png for single images).

You can paint at a bigger size (2x, 3x...) as long as the layout and proportions stay the same.

| File | Layout | Notes |
|---|---|---|
| `german.png` | 8 frames, 56x56 each, horizontal strip | idle, walk A, walk B, aim, fire, pain, dying, dead. Facing the player (Doom style). Feet on the bottom row. |
| `ally.png` | 8 frames, 56x56 each | Same order as `german.png`, but seen from behind (the GIs run away from you up the beach). |
| `face.png` | 18 frames, 32x32 each | HUD face. 6 health levels (100%, 80, 60, 40, 20, dead) x 3 looks (left, center, right). A 6-frame strip also works (no looking around). |
| `garand.png`, `thompson.png` | 220x150 | First-person gun from the hip. Keep the muzzle tip near pixel (42,22): the muzzle flash is drawn there. |
| `garand_ads.png`, `thompson_ads.png` | 480x270 | Aiming down the sights. Full screen; the top of the front sight must be at the center (240,135). |
| `tex_concrete.png`, `tex_wood.png`, `tex_sandbag.png`, `tex_metal.png`, `tex_hull.png`, `tex_crate.png`, `tex_burnt.png` | 64x64 | Tiling textures (bunkers, seawall, sandbags, hedgehogs, boats, crates, wrecks). |
| `tex_wire.png` | 64x32, transparent | Barbed wire. |

Transparency: pixels are either fully see-through or solid (alpha cut at 50%), so don't use soft edges.

Reload the page after exporting. The title screen lists which custom sprites it found.
