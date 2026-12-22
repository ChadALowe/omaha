# Modern weapon art

[Inspect the modern sheets](http://127.0.0.1:8045/reserve/?q=modern-) after launching the [art browser](README.md). Use the dropdown for individual frames. No game code loads these assets yet.

The [primary sheet](sheets/modern-primaries.png) follows the current Shadow Tide loadout. The [support sheet](sheets/modern-support.png) is concept art for possible additions. The bullpup, shotgun and light machine gun names below are reserve IDs only. Keep the WWII trench gun, M60 and mounted weapons separate.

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

Match the current pose system in `weapons.js`. Preserve aspect ratio and let the sleeve bases extend below the screen edge. At full aim, stop lateral sway. Avoid scaling the hip pose into the sight pose. Transition with a short lift using both images. Use gameplay timing for recoil and reserve the 3D model for reloads until matching frames exist. Keep custom sprites and the existing scope and mounted paths intact. The sidearms and inventory icons still use their current art.

## Separate sight overlays

[Modern optics](sheets/modern-optics.png) has three reflex housings, three magnified sight rims and three iron sights. These are independent pieces, not baked into the poses. Use an overlay only when replacing the corresponding housing. Preserve its center opening and test the sight against moving scenery. Check the upper edge of the green tube before using it at full size.

```sh
node reserve/extract.mjs modern-optics/reflex /tmp/reflex.png --trim
```
