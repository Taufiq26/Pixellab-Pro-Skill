# Export & Selling

## A. Export for a game
- `export_asset(asset_id, format=...)` — free, no-auth link (`curl -fLo`):
  - `spritesheet`: packed sheet + layout JSON (engine import)
  - `zip`: every rotation/animation frame as PNG (a character ZIP holds every state)
  - `aseprite`: editable .aseprite with tags
  - `gif`: preview of one animation/direction (for store pages, docs)
  It answers 423 + Retry-After while something is still generating.
- Paperdoll characters: export the bare base, then each item with
  `export_asset(..., outfit=<item_id>)`. Every item comes out in the same
  cells as the base sheet, so the engine stacks them. Use `outfit="worn"` for a
  flattened preview only. `export_asset(format="outfit")` gives the dressed
  character plus every item layer in one download. Record slot → item ids
  and the draw order in the `manifest.json`. See `paperdoll-equipment.md` §F.
- Tilesets: `get_topdown_tileset` / `get_tiles_pro` give download links and
  autotile rules (Wang corners / N-E-S-W bitmasks).
- UI: per-element PNG + 9-slice insets in metadata.json.
- VFX: `vfx_workbench ... export --game-pack` → spritesheet + JSON + ZIP.
- Lighting: `create_normal_map(mode="lite")` per sprite/animation (`_n.png`).
- Keep exports in the repo under `assets/<type>/<name>/` with a
  `manifest.json` (asset id, frame size, frame count, fps, directions,
  9-slice, pivot). Never resample — integer scaling only.
- Recommended playback: 8–12 fps for walk/idle, 12–15 for attacks.

## B. Selling asset packs — checklist
1. **Rights (PixelLab ToS, updated 2026-10-30):**
   - "You own the copyrights to your creations, permitting usage for both
     commercial and non-commercial purposes with no need for permission."
   - Outputs may be used, modified and distributed "for any purpose, except
     for training other models without our explicit permission."
   - Reselling **API access/services** needs PixelLab's agreement (Sec 2.2) —
     selling the exported images is not that.
   - ToS references the Open RAIL-M licence — re-read the current ToS before
     each launch; it can change.
2. **Your licence file** in every pack: allowed (commercial games, modify),
   forbidden (resell/redistribute the raw pack, **use for AI/ML training**,
   NFTs if you want), credit optional.
3. **AI disclosure:** itch.io requires tagging AI-generated assets; Unity Asset
   Store, Steam and others have their own AI-content rules — check each store's
   current policy and disclose honestly.
4. **Quality bar for paid packs:** every frame inspected, workbench score
   ≥ 80, one shared palette, consistent size/pivot, loops seamless, no
   duplicated or near-duplicate items, no recognisable copyrighted
   characters/logos in prompts or outputs.
5. **Pack contents:** PNG sprites + spritesheets + JSON, .aseprite sources,
   GIF previews, palette file (.hex/.gpl), README (sizes, fps, directions,
   engine import notes), LICENSE, a preview/cover image and a demo scene
   (a map built with the pack is the best screenshot).
6. **Versioning:** keep the PixelLab ids and prompts per asset in
   `manifest.json` so updates/expansions keep the same style anchors.
