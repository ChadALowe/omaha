# Omaha art reserve

This folder is source material for future game work. Shadow Tide uses optimized copies of the weapons, optics, units, scenery and mission cards in `art/` and `previews/`. The game never loads the reserve originals directly. Run `python -m http.server 8045 --bind 127.0.0.1` from the repository root and open [the art browser](http://127.0.0.1:8045/reserve/). Search by name, select a sheet and inspect the frames in the dropdown. The inspector displays actual PNG pixels and their source rectangles.

There are 36 new sheets with 443 named regions, plus 15 earlier PNG originals with 67 regions. See [campaign assignments and missing artwork](CAMPAIGN.md) for the 18 campaign missions and The Belfry. The numbers include variants, reference art and animation poses. They are not counts of distinct in-game objects.

| Start with | Content | Suggested use |
|---|---|---|
| [First-person views](sheets/fps-allies.png) | Carbine, M3 and Springfield | Hip and sight pairs |
| [Modern weapons](MODERN.md) | Six weapons and nine optics | Hip and sight pairs, sight overlays |
| [West](sheets/briefings-west.png) and [east](sheets/briefings-east.png) | Mission illustrations | Chapter cards and briefings |
| [Winter](sheets/units-winter.png), [modern](sheets/units-modern.png), [airborne](sheets/units-airborne.png), [liberation](sheets/units-liberation.png), [support](sheets/units-support.png), [civilians](sheets/units-civilians.png) | People and poses | Actor strips |
| [Street](sheets/props-street.png), [interiors](sheets/props-interiors.png), [city](sheets/props-city.png), [nature](sheets/props-nature.png) | Environmental details | Scene dressing |
| [Battle](sheets/props-battle.png), [field](sheets/props-field.png), [story](sheets/props-story.png), [loot](sheets/props-loot.png) | Obstacles, supplies and objectives | Interactive props |
| [Armor](sheets/vehicles-armor.png), [air and sea](sheets/vehicles-air-sea.png), [modern transport](sheets/vehicles-modern.png) | Vehicle cutouts | Backgrounds and briefings |
| [Terrain](sheets/tiles-terrain.png), [walls](sheets/tiles-walls.png), [rooms](sheets/tiles-rooms.png), [façades](sheets/tiles-facades.png), [vehicle panels](sheets/tiles-vehicles.png) | Color materials | Textures for meshes |
| [West buildings](sheets/structures-west.png), [east buildings](sheets/structures-east.png), [skies](sheets/sky.png) | Elevations and horizon strips | Distant scenery |
| [FX](sheets/fx.png), [decals](sheets/decals.png), [handling](sheets/handling.png), [portraits](sheets/portraits.png), [icons](sheets/ui.png) | Effects, references and interface art | Animation, dialogue and HUD |

## For the next developer or coding agent

Use the generated artwork. Keep the painterly pixel edges, visible hands, brass and wood, muted uniforms and warm highlights. Avoid drawing replacements in code. Use code for compositing, sprite animation, projection, occlusion, lighting and collisions. Reuse animation timings from the game. Preserve user sprite overrides and existing saves.

1. Read [manifest.json](manifest.json). Its `sheets` keys are IDs, each with a relative PNG path, dimensions, transparency flag, checksum and named frames. `rect` and `ink` are absolute **[left, top, width, height]** in pixels from the top left, excluding the far edge. Use `rect` for the full cell. `ink` is the bounding box of alpha ≥ 90 within it. It only trims margins, it does not remove other objects. Keep the source offsets for animation. The optional `exclude` rectangle (also absolute) removes part of a neighboring object. Both the viewer and extractor apply it. The cutout flag means some pixels have alpha below 10/255. Opaque pictures include studies and materials.
2. `originals/` holds full-resolution ImageGen sources from previous Omaha work, including unused variants. The matching compressed production sheets live in `../art/`. Prefer the existing runtime art when it already meets the need. `sheets/` holds new reserve PNGs. **Only the manifest lists available files**. The layout file may include plans for missing assets.
3. Use Node 18+ and ImageMagick 6 with the commands below from the repo root. Output paths must be new. Without an output path the script lists matching IDs. Omit `--trim` to preserve the margins. For a frame without exclusions a coding agent can also copy a rectangle directly using `ctx.drawImage(image, ...frame.rect, dx, dy, dw, dh)` with uniform scaling.
4. Inspect the exact crop over light and dark backgrounds. Atlas spacing, silhouettes, hands, insignia and poses vary. The names describe intended roles, not historically certified models. Check neighboring pixels before shipping. Correct the layout instead of painting over an error. Never assume a lens is transparent or a tile repeats seamlessly.
5. Promote **only** selected crops or repacked animation strips to `art/` or `sprites/`. Keep the reserve out of the package. The packager embeds every PNG, JPEG and WebP immediately inside those production folders and `previews/` even if unused. Use `loadImage` in [assets.js](../assets.js) so a packaged game also works offline. New JS modules need registration in [tools/package.py](../tools/package.py).

```sh
node reserve/extract.mjs carbine
node reserve/extract.mjs fps-allies/carbine-hip /tmp/carbine.png
node reserve/extract.mjs units-winter/ally_usw-ready /tmp/winter.png --trim
node reserve/build.mjs --check
```

## Integration order

**First-person equipment.** Start with `fps-allies` for `carbine`, `m3` and `springfield`. Use [weapons.js](../weapons.js) and the working `arsenal` mapping as a reference. Mark muzzle and post in source coordinates. Subtract the crop origin before using local coordinates. At full aim pin the post to the camera ray. Measure the aperture and use the live world behind the scope, keeping the existing scope magnification. Do not overlay an opaque painted field of view. Register only IDs that have passed both hip and aim tests in `spriteGun` in [index.html](../index.html). Keep the 3D fallback for unsupported weapons and mounted guns. Check the Aseprite override path before hiding models. Avoid enabling a gun through the renderer alone. Check ammo, recoil, reload cancel, checkpoints and the correct loadout. The Belfry has separate weapon definitions, HUD, sound and player state in [belfry.html](../belfry.html).

**Hands and reloads.** `rifle-cycle`, `hand-poses`, `long-arms` and `supplies` are independent sources. Align thumb, grip and magazine well to each other, then register the muzzle. `reload-study` is a magenta-backed reference, not a ready overlay. Test idle → recoil → recovery and raise → aim → lower. Check short phone landscape, 16:9 and ultrawide at intermediate times. A sleeve that ends above the bezel is a defect.

**Characters.** Resolve `MS.usArt` and `MS.deArt` at spawn. `units-winter` maps to `ally_usw` and `german_w`. `units-modern` maps to `ally_sas` and `contractor`. Use [soldiers.js](../soldiers.js) for the campaign. Its ten-pose atlas and the eight-frame [custom strips](../sprites/README.md) have different orders. Map by action, never by cell number. Use ready when stationary, alternate the two strides on distance, aim before fire, choose reload while loading and kneel while ducking. Use down after a fall. Preserve the existing facing fallback if a view or transition is missing. Align standing feet at a shared baseline, keep crouch height and use a wider footprint for bodies. Do not stretch individual frames to fill cells. Keep custom strips ahead of stock replacements. The Belfry owns a separate actor renderer.

**Scenery.** Use [environment.js](../environment.js) for campaign material changes. Make separate textures before mipmapping, inset edges to avoid a neighboring tile and test a 3×3 repeat before replacing ground. Color artwork needs sRGB and neutral tint. Existing grayscale terrain masks are not color textures. Put doors, shutters and signs on wall planes. Ground movable props by bottom center and use restrained camera-facing cutouts for distant clutter. Keep collision, line of sight, player clearance, objectives and walkable routes explicit. A painted sandbag alone is not cover. Use vehicle illustrations at a distance or in briefings and retain volumetric models for nearby vehicles. A single three-quarter view cannot supply all angles.

**Release checks.** Run `python tools/package.py`, `python tests/campaign.py` and `python tests/package.py` after promotion. Verify the package on a fresh save, touch controls in landscape and a checkpoint retry. Record what shipped and where. Keep the original PNGs here for the next pass.

## Known limitations

- The `handling` sheet has a pale matte and is reference material until separated. The `units-airborne` and `vehicles-air-sea` sheets retain faint background alpha. Test them against the sky and use an appropriate alpha test. `rifle-cycle` is a study with touching panels. Keep the existing Garand reload until the study has been cleaned up.
- The two adjacent hip views on `fps-allies` and the ramp on `props-battle` interlock. Use the extractor, including its exclusion regions, rather than cutting the atlas into equal thirds.
- The three optics need alignment in game. The Springfield glass is painted. Keep the current scoped scene visible. Several infantry series repeat similar strides or face sideways. The source art should be reviewed in motion before it replaces an existing strip.
- New objects do not create gameplay automatically. Add collisions, animation states, mission scripting and accessibility text as separate work. The owner wants finished changes integrated into `main`. Verify the remote commit after each completed change and do not overwrite other contributors' work.

## Maintaining the catalog

Edit [layouts.json](layouts.json) and run `node reserve/build.mjs`. Each row is a column count, space-separated names in reading order and optional overrides. Set `x` or `y` to internal pixel boundaries only, `row0` etc. for per-row x boundaries, or a frame name to an absolute rectangle. Use `exclude` as an object mapping individual names to absolute regions to clear in that frame. The builder looks for low-alpha gutters near nominal divisions. Opaque sheets use regular cells unless overridden. Inspect every new sheet, correct mismatches and commit the regenerated manifest. Run the check again after a clean checkout.
