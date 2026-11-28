# Objects & Asset Packs

Source: PixelLab tutorial "Object Creator" + interior-map style-reference tip.

## A. Single props and packs (`create_1_direction_object`)

```
create_1_direction_object(
  description="rustic tavern props pack",
  size=32,                                  # small sizes → many candidates per call
  view="top-down",                          # or "sidescroller"
  style_images=[{"base64": <anchor png>, "format": "png"}],   # optional
  item_descriptions=["oak barrel", "wooden stool", "candle on plate", "ale mug", ...],
  palette=[...art bible hex...])
→ get_object(object_id)          # status "review": candidate grid inline
→ select_object_frames(object_id, indices=[...])   # each pick becomes its own object
→ dismiss_review(object_id)      # if none are good
```

- Candidates per call depend on size (≤170px gives 4/16/64). Price is per
  call (10 or 15), so small sizes = many items for the same price.
- `item_descriptions` fills the grid in order; empty slots follow the main prompt.
- Max style images: ≤85px → 8, ≤170px → 4, else 1. With style images the size
  comes from the largest style image.
- When no style reference is used, set `view` explicitly (top-down vs
  sidescroller) and keep it consistent with the Art Bible.
- Tag and name every kept object (`update_object_tags`, `rename_asset`).

## B. Style-reference expansion (fast pack growth)

After a few approved items exist (from a map export, a pack, or a UI element):
1. Put 1–4 of them on a canvas (or pass them separately).
2. `create_image_pro_from_style(description="furniture for a cozy house: sofa,
   bookshelf, bed, wardrobe, rug", style_images=[{url: upload:...}, ...],
   no_background=true)`.
3. Review the candidate set, keep the good ones, `import_object` them if they
   need states/animation/map placement.

## C. 8-direction objects
- New: `create_8_direction_object(description, size, view, style_object_id|style_image_base64|reference_image_base64)`.
  Max 168px; 10 gens ≤84px, 15 ≤112px, 25 ≤168px.
- Upgrade an existing 1-direction object (keeps id, tags, animations):
  `expand_object_to_8_directions(object_id, existing_direction="south")` →
  review → `select_object_frames(object_id)` to accept.

## D. Object states
```
create_object_state(object_id, edit_description="dirty, grime and rust stains", state_name="Dirty")
```
Open/closed chest, lit/unlit torch, broken crate, full/empty potion, harvested
crop, damaged door. A *different* item = a new object with the source as style image.

## E. Object animations
```
animate_object(object_id, mode="v3", animation_description="flames flicker gently,
  embers rise, the logs stay perfectly still, seamless loop", frame_count=6)
```
- `v3` default and cheapest; `pixminimax` for long clips; `pro` = different
  style, first call returns the price, then `confirm_cost=true` only with user OK.
- State-change animation: `custom_start_frame_base64` = closed state,
  `end_frame_base64` = open state ("the chest lid opens").
- After generation copy static parts (wood, base, frame) from frame 0 to all
  frames — see cleanup.

## F. Props that must sit inside a map
`create_map_object(description, background_image=<crop of the map>,
inpainting={"type":"oval","fraction":0.6})` — generated *into* the scene so
perspective and lighting match; returned as a normal transparent object.
Keep a character in the crop as a size reference, and add "small" /
"top-down front-facing" to the prompt if the first result is oversized.
