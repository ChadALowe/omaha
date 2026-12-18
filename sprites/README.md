# Custom sprites (Aseprite)

Every graphic in the game is generated in code. If you put a PNG with a matching name in this
folder, the game uses yours instead. Missing files are fine: the built-in art is used for those.

**Get the templates:** run `play.bat`, then press **T** on the title or loadout screen. The browser
downloads every built-in graphic as a PNG (allow multiple downloads if asked). Open them in Aseprite,
paint over them, and export to this folder with the same name (File > Export Sprite Sheet, layout
**Horizontal strip**, no padding, or just File > Save As .png for single images).

You can paint at a bigger size (2x, 3x...) as long as the layout and proportions stay the same.

The whole screen goes through a 48-colour WW2 palette with ordered dithering (press **V** in game
to toggle it), so your colours are snapped to that palette. Painting with it in Aseprite gives
the most predictable result: the hex list is `PALETTE` in `index.html`.

## Characters and effects

| File | Layout | Notes |
|---|---|---|
| `german.png` | 8 frames, 64x64 each, horizontal strip | idle, walk A, walk B, aim, fire, pain, dying, dead. Facing the player (Doom style). Feet on the bottom row. |
| `ally.png` | 8 frames, 64x64 each | Same order, seen from behind. |
| `ally_brit.png`, `ally_fr.png`, `ally_su.png`, `ally_usw.png` | same as `ally.png` | British (Ski Site, Arnhem), French Resistance (Paris), Soviet (Torgau), US winter (Bastogne, Gotterdammerung). |
| `german_w.png`, `german_ss.png` | same as `german.png` | German winter troops (Bastogne, Gotterdammerung) and SS camouflage troops (Arnhem, Torgau). |
| `face.png` | 18 frames, 32x32 each | HUD face. 6 health levels (100%, 80, 60, 40, 20, dead) x 3 looks (left, center, right). A 6-frame strip also works. |
| `explosion.png` | 10 frames, 64x64 | Explosion animation, ground at about 1/4 height. |
| `flash.png` | 3 frames, 32x32 | Muzzle flash variants on your gun. |
| `grass.png` | 32x24, transparent | Grass tuft on the bluff. |
| `foam.png` | 64x16, transparent | Surf line along the shore (tiles horizontally). |

## Textures

| File | Size | Used for |
|---|---|---|
| `tex_concrete`, `tex_wood`, `tex_sandbag`, `tex_metal`, `tex_hull`, `tex_crate`, `tex_burnt` | 64x64 tiling | Bunkers, seawall, sandbags, hedgehogs, boats, crates, wrecks. |
| `tex_hedge`, `tex_stone`, `tex_roof` | 64x64 tiling | Hedgerows and tree crowns, farm and village walls, roof tiles (missions 2 and 3). |
| `tex_wire` | 64x32, transparent | Barbed wire. |
| `tex_gunwood`, `tex_gunwood_dark`, `tex_gunmetal`, `tex_parkerized`, `tex_bakelite`, `tex_olive`, `tex_brass` | 16x16 tiling | Materials of the 3D first-person guns (US wood, German wood, blued steel, parkerized steel, MP40 grip, bazooka tube, MG belt/clip). |
| `tex_skin`, `tex_sleeve` | 16x16 tiling | Your hands and sleeves. |

## Guns (optional 2D replacements)

The guns are low-poly 3D models, rendered at low resolution so they look pixelated. You can replace
any of them with a hand-drawn Doom-style sprite instead:

| File | Size | Notes |
|---|---|---|
| `gun_<id>.png` | 480x270, transparent | Full-screen hip view. If present, the 3D model for that gun is hidden. |
| `gun_<id>_ads.png` | 480x270, transparent | Aim-down-sights view. Put the sight on the screen centre (240,135). |

Gun ids: `garand`, `carbine`, `thompson`, `m3`, `bar`, `springfield`, `trench`, `bazooka`, `colt`,
`kar98k`, `mp40`, `stg44`, `mg42`. Templates for these are renders of the 3D models, so you
can trace over them.

Transparency: pixels are either fully see-through or solid (alpha cut at 50%), so don't use soft edges.

Reload the page after exporting. The title screen lists which custom sprites it found.

## Hand-drawn in Aseprite (included)

`german*.png`, `ally*.png` and `tex_stone/roof/sandbag/concrete/wood/metal/hull.png` were painted in Aseprite by
Lua scripts. The editable `.aseprite` files and the scripts are in `sprites/src/`. To regenerate or tweak:

    aseprite -b --script sprites/src/soldier.lua
    aseprite -b --script sprites/src/textures.lua

(The scripts have an `OUT` path at the top; change it to your folder.) Delete any PNG to fall back to the built-in art.

### Ground and vehicles (Aseprite, `sprites/src/vehicles.lua`)

| File | Size | Used for |
|---|---|---|
| `gd_grass`, `gd_dirt`, `gd_sand`, `gd_rock`, `gd_snow`, `gd_cobble` | 64x64 grayscale, tiling | Ground detail blended into the terrain colour (128 = neutral, lighter/darker shifts the ground shade). |
| `tex_armor`, `tex_alu`, `tex_tarp` | 64x64, light neutral | Tank, aircraft and truck skins, tinted per vehicle in game. |
| `decal_star`, `decal_cross`, `decal_raf` | 16x16, transparent | US star-and-bar, German Balkenkreuz, RAF roundel on vehicles. |

### Effects (Aseprite, `sprites/src/effects.lua`)

| File | Layout | Notes |
|---|---|---|
| `explosion.png` | 10 frames, 64x64 | Flash and shockwave, fireball with soot, smoke cap, debris and dust skirt, dissolving smoke. Ground at 3/4 height. |
| `flash.png` | 3 frames, 32x32 | Muzzle flash. |
| `smoke.png` | 32x32 | White/grey puff, tinted by fog colour in game. Every smoke particle uses it. |
| `glow.png` | 8x8 | Round spark for additive fire and ember particles. |
