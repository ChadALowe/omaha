# Modern weapon art

[Inspect the modern sheets](http://127.0.0.1:8045/reserve/?q=modern-) after launching the [art browser](README.md). Use the dropdown for individual frames. Shadow Tide loads WebP copies from `art/`. The source PNGs stay outside the offline build.

The [primary sheet](sheets/modern-primaries.png) follows the current Shadow Tide loadout. The [support sheet](sheets/modern-support.png) supplies the playable Kite Bullpup, M12 Pump and Atlas LMG. Keep the WWII trench gun, M60 and mounted weapons separate.

## Anchors

These starting coordinates are absolute pixels in each 1536 × 1024 source PNG. Use the matching manifest rectangle for each pose and subtract its top left before scaling. Several cells differ in width. The hip point locates the visible barrel tip for a flash. The aim point locates the sight picture in the lower row. Confirm alignment against a fixed point in game before shipping.

| Sheet | ID | Hip | Aim | Treatment |
|---|---|---|---|---|
| modern-primaries | l119 | 30, 103 | 262, 655 | Open reflex window. Keep the scene visible through it. |
| modern-primaries | mp5sd | 521, 130 | 764, 654 | Align to the post inside the ring. Preserve suppressed effects. |
| modern-primaries | l129 | 1007, 116 | 1277, 680 | Painted green lens. Keep the existing scoped world render and mask the lens before compositing. |
| modern-support | bullpup | 50, 96 | 259, 634 | Painted amber lens. Mask before use. |
| modern-support | shotgun | 565, 124 | 767, 613 | Align to the red bead. |
| modern-support | lmg | 1082, 113 | 1284, 616 | Center the peep sight. Preserve the belt on the left. |

For example, run these commands from the repository root. The extractor creates new files only.

```sh
node reserve/extract.mjs modern-primaries/l119-hip /tmp/l119-hip.png
node reserve/extract.mjs modern-primaries/l119-ads /tmp/l119-ads.png
```

See `modernView` in [weapons.js](../weapons.js) for the hip and sight poses, muzzle registration, pump movement and reload timing. The first three weapons have separate magazine crops. The support weapons use the hip pose for reloads. Dedicated hand and belt animations would be useful additions. Keep the existing 3D fallback and custom sprite paths intact.

## Separate sight overlays

The [optics sheet](sheets/modern-optics.png) supplies three groups of three. L119 and Kite use reflex sights. L129 uses scope rims over the live zoomed view in `drawScope`. MP5-SD, M12 and Atlas use iron sights. Change the selection with **O** or the Sight card on the loadout screen. Keep the opening clear and check the point of aim against a fixed target when adjusting a crop.

```sh
node reserve/extract.mjs modern-optics/reflex /tmp/reflex.png --trim
```
