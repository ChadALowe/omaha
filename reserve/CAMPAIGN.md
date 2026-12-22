# Campaign art assignments

Shadow Tide now uses the last three eastern briefing cards, modern squad and contractor art, environmental props and [six weapon sets](MODERN.md). The table also lists ideas for future passes. The reserve is opt-in and never unlocks missions or alters objectives. Mission IDs match the entries in `MISSIONS` in [index.html](../index.html). Look up each asset in [manifest.json](manifest.json) before use. The cards are paintings, not playable geometry or screenshots. Use `briefings-west/<id>` for missions 1–9 and `briefings-east/<id>` for 10–18. For the separate operation use [the existing Belfry image](../previews/belfry.jpg).

| Mission | Establishing view | Dressing and interactions |
|---|---|---|
| drop | Night sky over reeds and wet mud | Hang the parachute crate near the path. Put the field telephone inside a sheltered position. Keep the signal visible across the water. |
| hour | Landing craft and destroyer silhouettes | Sand, foam, wire, ramps and hedgehogs. Preserve a path to the seawall. Treat painted wire as decoration unless collision agrees. |
| point | Cliff silhouette and observation post | Rocks, rope, plank piles and pillboxes at the crest. Keep climb anchors unobstructed. |
| bocage | Farmhouse behind tree line | Hedge, orchard oak, cart and Sherman. Preserve firing gaps and let moving armor keep its 3D model. |
| cobra | Bombed town with broken masonry | Collapsed houses, splinter decals, tank wrecks and scattered civilian luggage. |
| flak | Day sky with bomber formation | Use aircraft art in briefings or at the horizon. Preserve the mounted view, moving enemies and existing aim math. |
| ski | Moonlit woods and steel structures | Airborne figures, cables, fuel drums and control equipment. Keep objective markings distinct from inactive machinery. |
| paris | Balcony fronts and café street | French Resistance, bicycle, lamp, bench, shutters, fruit stand and awning. Use street clutter to frame the barricade. |
| water | Night sky and low bomber | Distant Lancaster, hull panels and spray. Keep the dam and flight path dimensional. |
| arnhem | Damaged urban frontage | British airborne and camouflage troops. Broken brick walls, sandbag corners, cables and oil marks. |
| forest | Pine floor and autumn tree line | Logs, stumps, fern clusters and splintered branches. Reserve open silhouettes for the squad. |
| bastogne | Snowy evergreens and Ardennes homes | Winter soldiers, snowbanks, field cot and stove-side supplies. Avoid pure white fog against white uniforms. |
| bridge | Railway station and industrial district | Cracked concrete, riveted metal, generator and floodlights. Retain the working bridge geometry. |
| gotter | Snowy chalet below alpine slopes | Winter infantry, icy ground, dispatch case, desk, fireplace and safe. |
| torgau | River crossing and open daylight | Soviet troops, battered trucks, map table and crates. Check affiliation and facing before reusing figures. |
| dead-channel | Dark coastal industrial compound | Modern squads, CCTV, service van, security gate, reader and intercom. Match each usable object's state to the mission script. |
| glass-quarter | Clinic street with tram and shelter | Modern façades, ambulance, gurneys, terminals and staff. Preserve cover lanes and doors. |
| last-light | First light over radar facility | Aerials, server racks, electrical cabinets, communications equipment and helicopter silhouette. |
| The Belfry | Church tower and sunset | Café interiors, altar and pews, field phone, medics and ambulance. Keep the landmark visible down the opening street. |

## Reuse and gaps

- `units-airborne` corresponds to `ally_brit` and `german_ss`. `units-liberation` corresponds to `ally_fr` and `ally_su`. Several walk and aim poses are profile or three-quarter views. Check facing visually. Use the old rear frame when it fits better.
- `units-support` is a visual pool for the medic and radio operator. It does not give them new behavior. Treat story and loot props the same way. Prompt, line of sight, pickup and checkpoint state belong to game logic.
- For additional characters use role portraits as dialogue candidates. Assign identities once per campaign and reuse the same crop on repeat appearances. Check period and wardrobe. Never infer a voice line or identity solely from a filename.
- The [modern sheets](MODERN.md) include the L119, MP5SD and L129 plus three support concepts. The earlier first-person sheet covers the M1 Carbine, M3 and Springfield. Existing production art covers the Garand, Thompson, trench gun, BAR, M1911 variants and knife. Keep current models for other IDs, including the Hi-Power, P226 variants, Compact, Kar98k, MP40, StG44, MG42, M60 and bazooka. There are no new dedicated hip-and-sight pairs for those IDs. Reuse existing models and scope code where required.
- The atlas is a collection of sources, not a complete animation set for every angle. New scene-specific cinematics, authentic unit details, night variants, destroyed states and additional reload poses may need further art. Do not stretch or relabel an unrelated item to fill a gap.
