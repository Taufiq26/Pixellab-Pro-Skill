# UI Kits

Source: PixelLab tutorial "Build a Complete RPG UI Set".

## Workflow
1. **Layout first.** Decide the elements and their sizes from the game's real
   screens (buttons, frames, health bar, day/night bar, avatar frame, tabs).
2. **Generate the template sheet:**
   ```
   create_ui_asset(
     description="deep charcoal slate framed by cool iron, sharp hits of hearth-fire orange",
     elements=["button","button","panel","window","health_bar","avatar","tab"],   # or `pieces` for exact layout
     width=344, height=192,           # aspect pairs set the price (see costs)
     style_image_base64=<game screenshot or hero sprite>,   # strongest way to match the game
     palette=[...], no_background=true, name="RPG UI v1")
   ```
   Use `pieces` (rounded_rect / circle / polygon with x,y,w,h,radius) when the
   layout must be exact — it is the MCP equivalent of dragging boxes on the
   website canvas.
   Describe materials + colours + mood (texture words work well:
   "worn leather", "riveted iron", "gilded trim").
3. **Split:** `get_ui_asset(id)` shows the planned cut boxes →
   `update_ui_asset(id, split=true)` or with corrected `split_boxes`.
   A template splits once; to redo, delete its elements first.
4. **9-slice** every stretchable element (panels, windows, buttons, bars):
   `update_ui_asset(element_id, nine_slice={"left":6,"right":6,"top":6,"bottom":6})`.
   Insets = the border thickness that must stay crisp. Stored in metadata.json.
5. **States:**
   ```
   create_ui_states(element_ids=[...all buttons...],
     states=[{"name":"hover","description":"brighter, soft glow on the rim"},
             {"name":"pressed","description":"pushed in: darker, face 1 px lower"},
             {"name":"disabled","description":"desaturated, low contrast"}])
   ```
   All elements in one call so states match. For bars: custom state "empty
   health bar" (and "full" if needed).
6. **Clean up** stray pixels (`pixelart_workbench` → `save_to_asset`), check
   that the bar fill area is a clean rectangle the engine can mask.
7. **Icons / inventory slots:** use `create_image_pro_from_style` with one
   finished button/slot as the style image:
   "inventory slot icons: sword, shield, bow and arrow, bomb, red potion, green
   potion, key, scroll", `no_background=true`. Better than the UI tool for many
   small items.
8. **Font:** `create_font` for a matching pixel font (.ttf).

## Engine notes
- Export each element as its own PNG + 9-slice insets (Phaser `NineSlice`,
  Godot `NinePatchRect`, Unity sprite borders).
- Keep UI at integer scale; never resample pixel art.
- States trim to what they draw (glow included) — centre them on the element.
