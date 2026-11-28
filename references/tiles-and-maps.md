# Tilesets, Maps & Interiors

Source: PixelLab tutorials "Tilesets" and "Interior Maps (Map Workshop)".

## A. Choose the tileset tool
| Need | Tool |
|---|---|
| Square top-down terrain A→B (grass→water) | `create_topdown_tileset` (`mode="pro"` for finals, 16/32/64px; standard for drafts) |
| Isometric, oblique, hex flat/pointy, octagon terrain transition | `create_tiles_pro(tile_feature="tileset", tile_type=...)` |
| Up to 16 independent tiles of one shape | `create_tiles_pro` (shape mode, number each tile) |
| Roads/paths with junctions | `create_path_tiles` |
| Walls, floors, doorways, stairs, roofs | `create_building_kit` |
| Platformer ground | `create_sidescroller_tileset` |
| Your own tiles | `import_tiles` (free) |

### Tileset settings (from the tutorial, mapped to params)
- Description: two terrains, "pretty tall grass to water", "snow to ice",
  "sand to water", "dungeon floor to lava".
- Tile type: `tile_type` isometric / oblique / hex / hex_pointy / square_topdown.
- Tile size: 32, 48, 64, 96 (`tile_size`). 32 is the recommended default.
- View angle / thickness: `tile_view_angle`, `tile_depth_ratio`
  (isometric 30° = 2:1). Oblique wall tilt: `oblique_lean` (0.5 cabinet, 1 = 45°,
  closer to classic old-school RPG perspective).
- Uneven boundaries: `boundary_amplitude` (0–0.3) + `boundary_seed` (Reshuffle).
- Terrain height: `elevation` px (≤12) + edge steepness `step_slope` (0 cliff → 2 gentle).
- Outline: `outline_mode="outline"` vs `"segmentation"` (no dark rim).
- Topdown pro: `transition_size` (0 / 0.25 / 0.5 / 1.0 walls), `raggedness`,
  `roundness`, `step_slope`, `view` (match the characters!), `style_image_url`
  (paint in your game's style), `palette`.
- **3+ terrains:** chain — pass the shared terrain's base tile id
  (`lower_base_tile_id`/`upper_base_tile_id`, or `keep_terrain_from` +
  `keep_terrain` in tiles_pro) so seams match pixel-for-pixel.
- Standard topdown sometimes swaps terrains (esp. grass as lower): put grass
  as upper on flat sets and check the all-lower tile.
- Mark walkability (`lower_walkable` / `upper_walkable`) — it feeds collision export.

## B. Build a map
```
create_map(name, tileset_id=...)                    # free
edit_map(map_id, ops=[{rect...},{path...}])         # free; tileset auto-picks corners
place_map_tiles(...)                                 # tile-group maps: stack layers / brush height
view_map(map_id)                                     # ALWAYS look at the render
```
- Auto-tile does the corners; you paint regions, not tiles.
- Height: stack layers / brush height on tile-group (iso) maps via `place_map_tiles`.
- Unpaired terrain pairs render hard seams — `view_map` names the
  `create_topdown_tileset` call that joins them.

## C. Interiors (Map Workshop recipe)
1. Floor: paint a wooden-floor tileset into the room shape.
2. **Place a character for scale first** (`place_map_object(character_id=...)`).
   Without it furniture comes out too big or too small.
3. Walls/doors with `inpaint_map(map_id, x,y,width,height, description="brick wall with nice windows")`.
   For the next wall segment, **overlap part of the previous wall** inside the
   area so the model continues the same style ("brick wall with a door").
   Keep 1–2 cells of existing map on every side of the area.
4. Furniture with `create_map_object(background_image=<crop incl. character>)`.
   Prompt pattern: "top-down front-facing green sofa", "small top-down wooden
   table", "leather single sofa rotated towards the table, facing east".
   Too big → add "small"; wrong angle → add "top-down" / "front-facing".
5. Place, duplicate, move with `place_map_object` / `move_map_object`.
6. Gameplay layers: `edit_map_areas` for what blocks movement.
7. Grow the set: export the created props, use them as style images in
   `create_image_pro_from_style` ("furniture for a house"), then place them.
8. Alternative one-shot: `create_room(theme, doors, view)` (20 gens, Tier 1+);
   `cut_out_room_furniture` if furniture must be movable.

## D. Map inpainting tips
- Area = what you want, centred, plus margin. Things running into the edge
  (stream, wall) can end in a visible step.
- `no_background=true` keeps only the new subject over the existing terrain.
- Cost: 5 gens ≤96px, 6 ≤208px, 9 ≤256px. Not on sidescroller or tile-layer maps.
- Clean seams afterwards (workbench → save) — the tutorial always does a
  quick pixel cleanup pass after inpainting stairs.
