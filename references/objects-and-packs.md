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

## G. Variant ladder: rarity / tier / level-up sets in ONE call

Source: PixelLab short "This Loot Generation Trick Saves Hours". 4 base items
were passed as style refs, and one call returned 4 rarity tiers of each.

**When:** ≥2 items/units need ≥3 progression tiers (loot rarity, weapon or unit
levels, building upgrades, crafting quality). Do NOT make one
`create_object_state` per tier. That costs items × tiers Pro calls and the
tiers drift apart.

Variables, all decided per project (never hard-code them from an example):
- `I` = number of base items/units
- `T` = number of tiers
- `R_max` = max style refs for the chosen output size
- `C` = cells per call for that size

```
create_image_pro_from_style(
  style_images=[<approved tier-1 sprite of each item>],
  description="Create <T> progression variants for each item: <tier names in order>.
    Keep the same core design, silhouette, proportions and overall style; each tier
    is progressively more detailed, ornate and valuable-looking.
    One row per item in the order <item list>; columns left to right = <tier list>.
    <Tier Table lines>",
  no_background=true)
```

Grid capacity scales with output size, and it is still one call per grid. The
official demo showed 32px → 64 cells, 64px → 16 and 128px → 4. Output size
follows the ref size. The ladder, `R_max` and price can change, so confirm
them with `search_help(tool="create_image_pro_from_style")` once per session
and state the price before calling.

### Rules (mandatory)
1. **Approved base first.** Refs are the cleaned tier-1 sprites at final game
   size. Bad refs mean every cell is bad.
2. **Tier Table before any call.** Write it in the Art Bible: for each tier,
   give its name, accent colour + hex, and what it adds (trim → gems → glow →
   aura…). Paste the same table verbatim into every call of the set.
3. **Spell out the grid.** Give row order (items) and column order (tiers) in
   the description. Verify the result follows it. Don't assume it does.
4. **Identity clause always:** "keep the same core design, silhouette,
   proportions and overall style". Without it, high tiers turn into
   different objects.
5. **Fit check:** if `I × T ≤ C` and `I ≤ R_max`, use one call. Otherwise
   split (§G.1).
6. **Post-process:** slice cells. Run `reduce_colors` on ALL cells of ALL
   batches in ONE call with the game palette. Name files `<item>_<tier>.png`.
   `import_object` only the cells that need states/animation.
7. **QA:** build a contact sheet (items × tiers, every batch together). Check
   that each row reads as one entity, tiers are distinct at game size, steps
   between tiers are even, and no tier changes silhouette.

### G.1 Splitting into several calls without breaking identity

Prefer splitting in this order:

1. **Split by items, not tiers.** Each call carries the FULL ladder for a
   subset of items. Every item's progression then comes from one generation
   and is internally coherent. The other items stay consistent because all
   calls share the same style refs, Tier Table and description text.
2. **Lower the output size** only if the game accepts it (more cells per call).
3. **Split by tiers last.** Do this only when one item's full ladder cannot fit
   in one call, or the tiers blur together. Then use the **anchor-chain
   protocol**:
   - Batch 1 = tiers 1…k. Approve it before starting batch 2.
   - Batch 2 refs = each item's tier-1 sprite (identity) + its approved tier-k
     sprite (progression level). If that exceeds `R_max`, reduce items per
     batch. Never drop the anchors.
   - Batch 2 grid starts again at tier k (overlap column), then k+1…T. Write
     the description as a continuation: "continue the same progression from
     tier k; tier k must look identical to the reference".
   - Same output size, same Tier Table, same description wording and same
     palette in every batch. Change only the tier list.
   - **Gate:** the regenerated tier-k cell must match the approved tier-k
     (same silhouette, layout and colours). If it doesn't, reject batch 2 and
     retry. Don't patch it. Discard the overlap cell and keep batch 1's tier k.
   - After the gate, check the step from k to k+1 on the contact sheet. It
     must look like the earlier steps, not a jump to a new design.
4. **Fixing a single bad cell:** `edit_image_pixen` / `inpaint_image` that cell
   with its row neighbours as reference. Never regenerate the whole set for
   one outlier.

**Colour-only tiers cost 0 gens.** If tiers differ only in colour and the
shape stays the same, recolour in code or with `pixelart_workbench` cluster
recolor instead. Use the ladder when tiers also gain detail.

**Animating tier-ups (merge / level-up moments).** The ladder gives still
sprites. To show the change from tier n to n+1, animate between two adjacent
approved cells: `animate_image(first_frame_url=<tier n>,
last_frame_url=<tier n+1>, ...)` for loose sprites, or, if the tiers are
object or character states, the state-to-state recipe in
`characters-and-animation.md` §C "Form transitions". One clip per adjacent
pair. Same canvas for both ends. Describe the cause of the change.
