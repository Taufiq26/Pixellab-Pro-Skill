# Cleanup & QA (replaces the Aseprite / Pixelorama pass)

Every tutorial ends with a manual cleanup pass. With the MCP we do it with
`pixelart_workbench` (free, exact) plus a few cheap AI fixers, then write
the result back with `save_to_asset`.

## 1. Look first
- Render each output and actually inspect it (Read the PNG / inline image).
  For animations, look at every frame and at the GIF
  (`export_asset(format="gif")`).
- Zoom into suspect areas: `pixelart_workbench inspect <id> --region x0,y0,x1,y1 --scale 10`.
- Start a session with `pixelart_workbench(argv=['describe','start'], mode='low')`
  the first time in a conversation to get the current command list.

## 2. Automated checks
- `pixelart_workbench lint <id>` — outline gaps, orphan pixels, etc.
- `pixelart_workbench score <id>` — 0–100 discipline score. Aim ≥ 80 for
  sellable assets; record the score in the delivery notes.
- `pixelart_workbench compare <a> <b>` — before/after.

## 3. Fixes (cheapest first)
| Problem | Fix |
|---|---|
| Stray pixels, fringe, noise | `pixelart_workbench repair <id>` (free) |
| Messy outline | `selout`, `reoutline`, `clean-lines` (free) |
| Wrong colour cluster | `cluster <id> --at x,y --action recolor --color <name>` (free) |
| Blurry / AA / JPEG damage | `correct_pixelart` (0.1 gen) |
| Upscaled art | `unzoom_image` then correct |
| Palette drift between frames/directions | `reduce_colors` with ALL frames in one call, or `palette_image_url` = game palette (0.1 gen) |
| Background left behind | `remove_background` (1 gen) |
| Small content change on one sprite | `edit_image_pixen` (1 gen) |
| Same change on many frames | `edit_animation` (10+ gens, batch up to 16 frames) |
| New outfit on an existing animation | Paperdoll: `character_equipment(action="dress_animation")`. Non-paperdoll character: `transfer_outfit` |
| Body part wrong in one region | `inpaint_image` / `inpaint_image_pro_flash` |
| Asymmetric flip needed | `mirror` in workbench, `mirror_animation` for whole directions |

## 4. Animation-specific cleanup (from the tutorials)
- **Static parts must be static:** copy the unchanged region (logs under a
  fire, a face that should not talk, a chest body) from frame 0 into every
  frame. Workbench `edit` with the region, or rebuild frames with
  `split`/`join`.
- **Identity drift:** compare each frame's face/colours to the rotation; fix
  or reroll the direction.
- **Loop seam:** last frame → first frame must flow; drop a duplicated end frame.
- **Timing between directions:** if one direction is noticeably faster
  (fewer effective poses), regenerate it rather than patch it.
- **Trim:** `save_to_asset` can shorten an animation (drop a bad tail frame).

## 5. Write back safely
1. `manage_state(asset_id, action="duplicate")` to keep the original.
2. `save_to_asset(image="<workbench id>", target="character:<id>:<dir>[:<group>]")`
   (or `object:<id>`, `gallery:<id>`, `tileset:<id>`). Same canvas size; the
   reply contains the call that restores the old frames.

## 6. Delivery report (always)
For each asset: id, what was generated, score, what was cleaned, what still
needs a human eye. Never claim "production ready" for frames you did not
inspect.
