# Cost Cheat Sheet (generations)

Prices as documented by the MCP tools in Nov 2026. Always trust the tool's
receipt; `search_help(tool=...)` has the full ladders.

## Free
All map ops except `inpaint_map` (create/edit/view/place/move), `mirror_animation`,
`set_canvas_size`, `manage_state`, `import_object`, `import_tiles`,
`export_asset`, `save_to_asset`, `update_ui_asset` (split / 9-slice),
`rename_asset`, tags, `pixelart_workbench`, `vfx_workbench` (subscribers),
`get_lip_sync`, `create_talking_gif`, `search_help`, `wait_for_jobs`.

## Cheap (≤1)
| Tool | Cost |
|---|---|
| `create_image_pixen`, `edit_image_pixen`, `remove_background` | 1 |
| `create_topdown_tileset` standard | 1 |
| `create_character` standard | 1 at any size |
| `animate_*` v3 | ceil(w·h·frames/65536) per direction (64px·8f = 1) |
| `animate_character` template | 1 per direction ≤92px |
| pixminimax 4/8 frames | 1 per direction |
| `rotate_image` | ceil(w·h·8/65536) (64px = 1) |
| `correct_pixelart`, `reduce_colors` | 0.1 |
| `create_normal_map` | lite 0.1, pro 0.5 |

## Mid
| Tool | Cost |
|---|---|
| `create_character` v3 from text | 2 (16–90px), 3 (91–128), up to 9 (256) |
| `inpaint_map` / pro-flash inpaint | 5 / 6 / 9 by area side |
| `create_image_pro_flash` | 5–9 |

## Pro (10 / 15 / 25 per call)
`create_character_state` (10 ≤84px art cell), `create_object_state`,
`create_1_direction_object` (10 or 15, many candidates), `create_8_direction_object`
(10 ≤84, 15 ≤112, 25 ≤168), `create_image_pro` / `_from_style` (candidate sets),
`create_ui_asset` (10 ≤256², 344x192 = 10), `create_ui_states`, `edit_image`,
`edit_animation`, `create_tiles_pro`, `create_path_tiles`, `create_building_kit`
(`materials` = 10), `create_topdown_tileset` pro (15 ≤32px, 25 above),
`create_character` pro (10/15/25), `animate_object` pro (10–25 per direction —
needs `confirm_cost`), `create_room` (20–25), `cut_out_room_furniture` (10).

## Budget plan for one character (48px, 8 dirs)
- Base v3: 2
- 3 states (walk, attack, hurt): 30
- 4 animations × 5 directions × v3 8f: ~20, mirror the rest: 0
- Cleanup (reduce_colors / correct): <1
≈ 52 generations. State the estimate before starting a batch.
