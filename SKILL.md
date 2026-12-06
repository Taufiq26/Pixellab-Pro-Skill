---
name: pixellab-pro
description: Production-grade workflow for generating game assets with the PixelLab MCP (api.pixellab.ai/mcp). Use whenever a task calls any PixelLab MCP tool or asks for pixel-art characters (paperdoll / swappable equipment by default), outfits, animations, objects/props, item packs, rarity/tier/level-up variant sets, UI kits, tilesets, maps/interiors, VFX, or sellable asset packs. Encodes the official PixelLab tutorial workflows (states-before-animation, interpolation, chaining, mirroring, style references, UI split/9-slice/states, tileset types, map inpainting) plus a quality gate, cost discipline and export/selling checklist.
---

# PixelLab Pro

Goal: assets that look like the PixelLab landing page, not "first try" output.
The difference is almost never the model — it is the **workflow**: picking the
right tool, giving the model a good starting frame, locking style and palette,
and doing a cleanup pass before calling anything done.

Tool names below are the MCP tool names (in Claude Code they appear as
`mcp__pixellab__<name>`). If a tool's rules are unclear, call
`search_help(tool="<name>")` — it is free and returns the full reference.

## 0. Before generating anything (always)

1. **Write an Art Bible** for the project (once) and save it as
   `art/ART_BIBLE.md` in the game repo. Fields: view (`low top-down` /
   `high top-down` / `side` / isometric), base sprite size, tile size,
   outline, palette (hex list, 16–32 colours), anchor sprite(s), mood words.
   Every later call reuses these values. See `references/prompting.md`.
2. **Pick the anchor.** The first approved hero/prop becomes the style anchor:
   pass it as `style_image` / `style_images` / `style_character_id` /
   `style_object_id` on every later call so the whole cast and pack match.
3. **Check the budget** with `get_balance`. Use `references/costs.md`:
   iterate on cheap tools, then spend Pro generations on the final.
4. **Upload local files with `get_upload_url`** and pass `upload:<id>`.
   Never paste large base64 inline — clients truncate it.
5. **Wait with `wait_for_jobs`**, never sleep-loop polling.
6. **Every character is a paperdoll by default.** After `create_character`
   (or for any existing character that will be used in a game), make the
   paperdoll base with `create_character_state(paperdoll_base=true)`. That
   gives a bare base, with the outfit split into items. All outfits, armour
   and costume variants are then `character_equipment` items (one layer per
   slot), not redrawn characters or states. Opt-out: only when the user says
   "no paperdoll", or when the body cannot wear items (slime, blob,
   mechanical, quadruped outside the bear/cat/dog/horse/lion templates). State
   the skip in the report. Full workflow: `references/paperdoll-equipment.md`.

## 1. Route the request to the right tool

| Need | Tool (primary) | Notes |
|---|---|---|
| Animatable character (humanoid) | `create_character` mode `v3` → `create_character_state(paperdoll_base=true)` | 8 dirs, up to 256px. `pro` when matching a style picture or `style_character_id`, or for palette lock (recommended for paperdolls, so later items share the palette). The paperdoll step is the default (§0.6). |
| Animal / quadruped | `create_character` `body_type="quadruped"` + template, or `create_character_pro_flash(template_id=...)` ≥64px, say "standing on all four legs" | v3 from text is humanoid only. |
| Non-humanoid creature (slime, crab, boss blob) | draw it first (`create_image_pro` / `create_image_pro_flash`) → `create_character(mode="pro", reference_image_url=...)` or `create_object_pro_flash(n_directions=8)` | |
| Sidescroller character | `create_character_pro_flash(n_directions=2)` | Proper platformer east/west. |
| Pose / damaged / seasonal variant | `create_character_state` / `create_object_state` | Same identity, all directions. |
| Outfit, armour, hair, costume, equipment (character) | `character_equipment` on the paperdoll base: `make_item` (slot + description), `wear`/`take_off`, `recolour` (free), `fit_hair`, `dress_animation` | Not a state, not a new character. Each item is its own layer per direction and frame, swappable in the game. Colour/tier variants of an item are `recolour`. See `references/paperdoll-equipment.md`. |
| Animation | `animate_character` / `animate_object` / `animate_image` | See §2 — always start from a matching state. |
| Form change: grow/shrink, evolve, merge result, tier/level-up, power-up, transform, damaged → broken | Form B as `create_character_state` / `create_object_state` → `animate_*` (`pixminimax`/`v3`) with `custom_start_frame_url`=A and `end_frame_url`=B, one direction per call | Never hard-cut between forms. Same canvas for both ends; describe the cause, not the result. Way back = clip played backwards, or B → A swapped if it is a different motion. See `references/characters-and-animation.md` §C "Form transitions". |
| Single prop / item pack | `create_1_direction_object` (`item_descriptions`, `style_images`) → review → `select_object_frames` | Candidates come in a review grid; keep only the good ones. |
| Rotatable prop (throne, cart) | `create_8_direction_object` or `expand_object_to_8_directions` | |
| Prop that must sit in an existing map | `create_map_object(background_image=..., inpainting=...)` | Matches map style + lighting. |
| More items in an existing style | `create_image_pro_from_style` (up to 8 style images at small sizes) | The "style reference" trick from the tutorials. |
| Rarity / tier / level-up variants of existing items or units (common→legendary, level 1→N) | `create_image_pro_from_style` "variant ladder": base items as style refs, ONE call returns the whole grid | **Mandatory route** for ≥2 items × ≥3 tiers — never one `create_object_state` per tier. Splitting into several calls follows the anchor-chain protocol. See `references/objects-and-packs.md` §G–G.1. |
| UI kit | `create_ui_asset` → `update_ui_asset(split)` → `nine_slice` → `create_ui_states` | See `references/ui.md`. |
| Inventory icons / item slots | `create_image_pro_from_style` with a UI element as style | Better than UI tool for many small items. |
| Square top-down terrain transition | `create_topdown_tileset` (`mode="pro"` for final) | Chain terrains with base tile ids. |
| Isometric / oblique / hex / octagon tileset | `create_tiles_pro(tile_feature="tileset", tile_type=...)` | elevation, step_slope, boundary_amplitude. |
| Roads / paths | `create_path_tiles` | 18 autotile configs. |
| Walls, floors, stairs | `create_building_kit` | `layout="materials"` is the cheap one. |
| Platformer tiles | `create_sidescroller_tileset` | |
| A whole map / interior | `create_map` → `edit_map` → `inpaint_map` → `create_map_object` → `place_map_object` → `view_map` | Map ops are free except inpaint. See `references/tiles-and-maps.md`. |
| A furnished room in one go | `create_room` (+ `cut_out_room_furniture`) | Tier 1+. |
| Spell / hit / explosion / aura | `vfx_workbench` | Free for subscribers; exports spritesheet + JSON. |
| Lighting in engine | `create_normal_map` (lite) | Phaser Light2D / Godot CanvasTexture. |
| Portrait + talking | `create_portrait_character`, `set_character_portrait`, `create_vocal_animation`, `get_lip_sync` | |
| Pixel font | `create_font` | .ttf + atlas. |
| Music / SFX | `create_music`, `make_music_loop`, `create_sound_effect` | |

## 2. Animation rules (the biggest quality lever)

Full detail: `references/characters-and-animation.md`.

1. **State first, animate second.** Never animate a walk/attack/cast from the
   neutral idle rotation. Create a state that is already *inside* the action
   (`"mid-walk"`, `"fighting pose"`, `"mid-swing"`, `"laying down"`) with
   `create_character_state`, then animate that state. A start pose that does not
   match the action (a running frame for a walk loop) produces broken loops.
2. **Describe motion, not appearance**, in a short paragraph: phases
   (anticipation → action → follow-through → recover), what moves and what stays
   still, weight, timing, "seamless loop" for loops. One-word prompts
   ("attack") give generic results. Drop anything about fps/frame counts.
3. **Use interpolation for transitions.** Pass `end_frame_url` (characters/objects)
   or `last_frame_url` (`animate_image`): lay down → stand up, idle → cast pose,
   leafy tree → burnt tree, day → night. Same image as start and end = a
   controlled loop (e.g. "holds the spell, subtle loop"). A **form change**
   (grow, evolve, merge result, tier-up) is a transition between two states:
   start frame = form A, end frame = form B
   (`references/characters-and-animation.md` §C "Form transitions").
4. **Chain long sequences.** Take the last frame of clip A as the start frame of
   clip B ("takes hat off" → "hat turns into fireball" → "throws fire spell").
   Trim a bad tail frame before chaining.
5. **Frame budgets:** idle 4–6, walk/run 6–8, attack/cast 8–12, cinematic 16.
   `keep_first_frame=true` stores frame_count + 1 frames.
6. **Give the action room.** Before a sword swing, jump or spell, enlarge the
   canvas (`set_canvas_size`, or `override_width/height` on the state).
7. **Mirror instead of regenerating** for symmetric designs: generate S, SE, E,
   NE, N, then `mirror_animation` east→west, south-east→south-west,
   north-east→north-west (free). Skip mirroring if the design is asymmetric
   (sword on one hip, single pauldron).
8. **Per-direction verdict:** for each direction decide keep / clean up / reroll.
   A good motion with a small defect (mouth flapping, flickering wood) is fixed
   in cleanup, not rerolled.
9. **Paperdolls keep rule 1, and equipment comes from PixelLab, not prompts.**
   Make the bare pose state from the paperdoll base. Animate **on the base**
   with `custom_start_frame_url` = the pose (one direction per call), mirror,
   then `character_equipment(action="dress_animation")`. Every frame,
   including the pose frame, is dressed with the base's items. Items are
   described once; later item prompts are revisions only. Never animate a
   flattened dressed sprite. See `references/paperdoll-equipment.md` §D.
10. **Lock colours across frames:** pass `palette` where supported, and run
    `reduce_colors` on ALL frames/directions of an asset in ONE call.

## 3. Quality gate — nothing is "done" until it passes

Full procedure: `references/cleanup-and-qa.md`.

- [ ] Looked at every output image/frame (render it; do not trust status text).
- [ ] Matches the Art Bible: view, size/scale vs. the hero, outline, palette.
- [ ] No stray pixels, AA fringe, orphan clusters, outline gaps
      (`pixelart_workbench lint` / `score`, then `repair` / `clean-lines`).
- [ ] Animation: static parts truly static (copy them from frame 0), no
      identity drift (face, colours, props), loop closes cleanly, timing even
      between directions.
- [ ] Palette shared across all frames/directions (`reduce_colors` batch).
- [ ] Fixes written back with `save_to_asset` (keep the original with
      `manage_state duplicate` first).
- [ ] Paperdoll characters: every item checked per direction (skin through
      visors, hair holes, edge gaps, off-palette pixels); every animation
      (pose clips included) is dressed by `dress_animation` (`show` lists
      it), with no items re-described; hair hidden or `fit_hair` under headwear;
      draw order (incl. per-direction `back` slot) written down for the engine.
- [ ] Exported in the engine's format (`references/export-and-selling.md`).

Report honestly which items were skipped and which frames still need a
human pass.

## 4. Cost discipline

- Explore on 1-generation tools (`create_image_pixen`, `edit_image_pixen`,
  standard tileset, v3 animation at ≤64px) — commit Pro (10–25) only to finals.
- Batch: one `create_1_direction_object` with `item_descriptions` beats many
  single calls; `edit_animation` costs the same for 2 or 16 frames.
- Tier/rarity/level variants: one `create_image_pro_from_style` grid call
  (objects-and-packs §G) replaces N×T state calls. Example: 4 items × 4
  tiers via states ≈ 12 Pro calls (~120+ gens). The ladder needs 1 call.
- Paperdoll: `character_equipment` `recolour` and `rename` are free. Use
  `estimate=true` before `make_item` / `dress_animation` / `fit_hair` /
  `take_apart` batches. A new outfit is N items, not a new character × every
  animation.
- Free tools: all map ops except inpaint, `mirror_animation`, `set_canvas_size`,
  `import_object`, `export_asset`, `save_to_asset`, `manage_state`,
  `update_ui_asset`, `pixelart_workbench`, `vfx_workbench` (subscribers).
- Before any call ≥15 generations or any batch ≥50 generations, state the
  expected cost to the user. `animate_object(mode="pro")` needs `confirm_cost`
  — never set it true without the user's OK.
- Record which seeds/params worked in the Art Bible.

## 5. Reference files

| File | Read when |
|---|---|
| `references/characters-and-animation.md` | Characters, states, any animation |
| `references/paperdoll-equipment.md` | Every character (paperdoll is the default), outfits, equipment, wardrobe, engine layering |
| `references/objects-and-packs.md` | Props, item packs, object states/animations |
| `references/ui.md` | Any UI work |
| `references/tiles-and-maps.md` | Tilesets, maps, interiors, rooms |
| `references/cleanup-and-qa.md` | Every asset before delivery |
| `references/prompting.md` | Writing descriptions, Art Bible template |
| `references/export-and-selling.md` | Export to engine, selling asset packs |
| `references/costs.md` | Planning spend |
