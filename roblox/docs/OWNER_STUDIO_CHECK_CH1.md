# Owner Studio check — Ch1 acceptance (903-part bake)

Use **one** Studio window. Open locally (do not publish):

`roblox/release/PunkMeAngel_Ep1_acceptance.rbxlx`

After any in-session script edits: **File → Save to File** (same path). Never Publish.

## Play once (Client tab)

1. Press **Play** (F5). Wait **~40s** on step `ms_cold_open` (`PunkMeStreetStillSec` on Workspace).
2. Switch to the **Client** play-test tab if needed.
3. In **Output**, confirm:
   - `[PunkMeServer] WorldBuilder: pre-baked world present, skip rebuild` (or `prebuilt= true`)
   - `[PunkMeClient] World parts visible:` **≥ 400** (ideal **~900** when bake intact)
   - `[PunkMeClient] Street camera` **0, roadY+5, -76** → **0, roadY+11, ~50**

## First frame must match `ch1_street_reference_owner.jpg`

Eye-level down wet asphalt; **vertical** lit window grids on **facades** (not flat on rooftops).

| Element | Check |
|---------|--------|
| Camera | Eye ~**roadY+5**, looking toward vanishing point (not above rooftops) |
| Windows | Yellow/orange **vertical** grids on building faces |
| House 13 | Far end: facade + magenta **13** + **violet beacon** beam skyward |
| Graffiti | Magenta/cyan neon shapes on walls |
| Lamps | Orange **pools** on wet road |
| Road | Dark wet asphalt + sidewalks |

## Record (optional)

Uncut **~130s** Ch1 on Client tab after the still matches. Compare to reference before claiming PASS.

## If something fails

- **`WorldBuilder.build`** log (full rebuild) → reopen the acceptance `.rbxlx` from disk or pull latest `cursor/roblox-m1-ch1-8af2`.
- **Void/black Client** → check part count in Output; see `docs/M1_STATUS.md`.