# Paperdoll Characters & Swappable Equipment

Source: PixelLab videos "Games Never Redraw a Character for Every Outfit" and
"Swap Any Outfit on Your Pixel Art Character (PixelLab Paperdoll Beginner
Guide)", plus the MCP reference for `create_character_state` and
`character_equipment` (marked **Experimental** by PixelLab).

## Why this is the default

Without a paperdoll, every outfit means drawing the character again: 8
directions × every animation frame, for each outfit. With a paperdoll you have
**one bare base** (bald, plain underwear, barefoot; animals keep their own
coat), and each piece of clothing is **its own transparent layer** per
direction and per frame, aligned pixel for pixel with the base. Changing an
outfit means swapping a layer, in the game as well as in PixelLab.

## A. Is the MCP capable? Yes.

| Website feature | MCP call |
|---|---|
| "Make paperdoll character" (existing character) | `create_character_state(character_id, paperdoll_base=true)`, which makes a bare copy as a new character and takes its outfit apart into items automatically. Leave `edit_description` empty. |
| "Paperdoll base" checkbox on Create | No flag on `create_character`. Create the character, then call `create_character_state(paperdoll_base=true)`. |
| Slot → + → describe item | `character_equipment(action="make_item", slot, description, name)` |
| Put on / take off / delete | `action="wear"` / `"take_off"` / `"remove"` with `item_id` |
| Item card name | `action="rename"` (free, up to 60 chars) |
| Paint icon (new colour) | `action="recolour"`, `item_id`, `colour` (name such as steel, gold, auburn, or `#rrggbb`). **Free.** Adds a new item and keeps the original. |
| Hair poking out under a helmet | `action="fit_hair"` redraws the worn hair under the worn headwear |
| "Add outfit to this animation" | `action="dress_animation"`, `animation_group_id` (the `[group: ...]` id from `get_character`), optional `item_ids` (default: every worn item) |
| Take a clothed character's outfit apart onto a base | `action="take_apart"`, `from_character_id` |
| List items, see what is worn and dressed | `action="show"` (`include_preview=true` returns the dressed rotations) |
| Export | `export_asset(format="outfit")`: the dressed character plus every item as its own layer. `export_asset(format="spritesheet" \| "gif", outfit="worn")` gives the dressed character; `outfit=<item_id>` gives one item alone, in the same cells as the base sheet so it stacks over it |

`estimate=true` on `make_item` / `fit_hair` / `dress_animation` /
`take_apart` returns the cost without spending anything. Use it before any
batch (see `costs.md`).

### Slots (MCP names, not the website labels)
- **Person:** `head`, `hair`, `top` (shirts, dresses), `bottoms` (pants, knee
  guards), `shoes`, `shoulders`, `back`, `arms`, `hands`, `waist`.
- **Four legs** (templates bear, cat, dog, horse, lion): `tack`, `saddle`,
  `barding`, `legwear`.

The website calls these headwear, chest and pants; the MCP names are `head`,
`top` and `bottoms`.

## B. Recipe: a new paperdoll character

```
# 1. The character, wearing its default outfit (style anchor + palette lock)
create_character(description="<identity + default outfit>",
                 mode="pro", palette=<Art Bible hexes>,
                 style_character_id=<anchor>, view=..., size=...)
→ wait_for_jobs → review all rotations (§3 quality gate)

# 2. The paperdoll base: bare copy + default outfit split into items
create_character_state(character_id=<id>, paperdoll_base=true)
→ wait_for_jobs
character_equipment(character_id=<base id>, action="show")   # confirm items

# 3. More outfits, piece by piece
character_equipment(<base id>, action="make_item", slot="head",
                    description="a steel knight helmet with a visor",
                    name="Steel Helm", estimate=true)        # check cost first
character_equipment(<base id>, action="make_item", slot="head", ...)  # then for real

# 4. Colour variants for free
character_equipment(<base id>, action="recolour", item_id=<helm>, colour="gold")
```

Rules:
1. **Generate the identity clothed, then split it.** Describe the character's
   default look normally, then let `paperdoll_base` take it apart. You keep a
   good-looking anchor and get its outfit back as items. To start bare
   instead, describe "simple character, bald, plain underwear, no
   accessories". Plain is fine; the outfit comes later.
2. **Lock the palette on the base** (`mode="pro"` + `palette` from the Art
   Bible) so every item you add later stays in the same colours.
3. **One item per call, one slot per item.** Describe the item alone ("a long
   red cape"), not the character wearing it. Short descriptions work. Always
   pass a short `name`, because lists and exports show the name.
4. **Plan canvas headroom.** The first tall item (helmet, hat, horns) can grow
   the canvas (for example 64 → 96 px) without scaling the body. Decide this
   early: make the tallest headwear first, and record the final canvas size in
   the Art Bible. Engine frames must use the grown size.
5. **Outfits are sets of item ids.** Record each outfit (e.g. "knight" = helm +
   top + bottoms + shoes + shoulders + back + hands) in the Art Bible or game
   data, with each item's exact slot, description and name (needed only for
   revisions, §D.3). Do not bake an outfit into a new state.
6. **Colour or tier variants of an item are `recolour`, not new items.** Use it
   for steel → gold → teal, faction colours and hair colours. It is free and
   already on every dressed animation. Use `make_item` only when the shape
   changes. For shape-changing tier sets with many items, see the variant ladder
   (`objects-and-packs.md` §G) and use its outputs as `make_item` references
   or descriptions.

## C. Existing (non-paperdoll) character

`create_character_state(character_id, paperdoll_base=true)` on it. You get a
bald copy whose old outfit is now items. Check with `show` that every
expected piece (hair, top, bottoms, shoes...) came back. If a piece is
missing, `make_item` it or use `take_apart` with `from_character_id`.

## D. Pose states and animations on a paperdoll (PixelLab-native, no item prompts)

SKILL.md §2.1 ("state first, animate second") is **not** relaxed. Every
action still starts from a pose state that is already inside the action. Rule
for equipment: **items are described once, on the paperdoll base (or come from
`paperdoll_base` / `take_apart`). Every pose and every animation gets them
through PixelLab's own equipment feature (`dress_animation`), never by
describing the items again.** Item prompts after that are only revisions
(§D.3).

Why it works: an animation can start from any pose image
(`custom_start_frame_url`) while it still belongs to the paperdoll base. Base
animations are dressed with the base's items, so every outfit, swap and
`recolour` follows automatically. The bare pose state is only the source of
the start frame and needs no items of its own.

### D.1 Per action
1. **Bare pose state from the paperdoll base.**
   `create_character_state(character_id=<paperdoll base>,
   edit_description="mid-walk, left leg forward", state_name="Mid Walk (bare)",
   use_color_palette_from_reference=true)`. No clothing words: it stays bald
   and in underwear. Fix its rotations (a clean start frame is worth more than
   any prompt).
2. **Animate on the base, starting from the pose.** One direction per call:
   ```
   animate_character(character_id=<paperdoll base>, mode="v3",  # or pixminimax
     custom_start_frame_url=<pose state rotation, direction D>,
     directions=[D], keep_first_frame=true,
     action_description="<motion paragraph, SKILL.md §2.2>",
     frame_count=8, animation_name="walk")
   ```
   Add the remaining directions to the same animation with
   `animation_group_id`. Mirror symmetric designs (`mirror_animation`) before
   dressing. An asymmetric item (one pauldron, a sword on one hip) makes the
   outfit asymmetric, so generate all 8 directions instead.
3. **Dress it with PixelLab:**
   `character_equipment(character_id=<paperdoll base>,
   action="dress_animation", animation_group_id=..., estimate=true)`, then the
   real call. Every frame is dressed, including frame 0, which is the pose
   itself, so the dressed pose comes for free.
4. `show` → every worn item lists the animation. Swaps and recolours now
   appear on it with no further calls.

**A still pose** (stance sprite, portrait pose, "holding the spell") that is
not a moving clip: make it a short hold loop on the base (start = pose,
`end_frame_url` = the same pose, "subtle breathing, holds the pose") and dress
it. That gives the dressed pose in every generated direction.

**A new item later:** `make_item` it once on the base, then
`dress_animation(item_ids=[new])` on every existing animation. Only the new
piece is drawn.

### D.2 Guard
Run `dress_animation(estimate=true)` on the first animation of a project.
If PixelLab refuses an animation that starts from a custom start frame, stop
and tell the user. Do **not** fall back silently to re-describing items on the
pose state, because that is the drift this workflow exists to avoid.

### D.3 Revisions (the only place item prompts appear)
In order of preference:
1. A few wrong pixels on a dressed frame: clean up the item layer
   (`show` with `item_id`, edit, `save_to_asset`).
2. One item dressed badly on an animation: `dress_animation(item_ids=[that
   item])` again.
3. The item itself is wrong everywhere: `make_item` a corrected version on the
   base (the description is a revision of the original: same slot and name,
   plus the fix), `remove` the old one, re-dress the animations it was on.

**Cost:** per animation, one `dress_animation` (estimate first). Never items ×
pose states.

## E. Cleanup (every item, every direction)

Generated items are not perfect. Look at each item's layer per direction
(`show` with `item_id`) and fix:
- skin or base pixels showing through visors, gaps, holes in hair;
- off-palette pixels along hairlines and edges;
- gaps between the item and the body (they appear as see-through holes in-game).

Fix in the editor or with `pixelart_workbench`, then `save_to_asset` the item
layer. Zoom in on edges after `dress_animation` too.

## F. Draw order and engine integration

- The game draws **base first, then one sprite per slot on top in a fixed
  order**. Wearing an item swaps one texture; taking it off clears it.
- Draw order matters: stacked wrong, a coat covers a belt, or hair covers a
  helmet. Use the slot order from the exported paperdoll file when you have it
  (website or REST `GET /characters/{id}/equipment/export` ZIP: each item one
  image per direction and frame, plus a file listing slots and draw order).
  Through the MCP, `export_asset(format="outfit")` gives the dressed
  character plus every item as its own layer. For engine sheets, export the
  base spritesheet, then each item with `outfit=<item_id>`, and define the
  order in the engine. A sensible
  default, inner to outer: base → bottoms → shoes → top → waist → arms →
  hands → shoulders → hair → head, with `back` placed per direction (below).
- **Order can depend on direction.** Back items (capes, backpacks) are drawn
  *before* the base when the character faces the viewer (south, south-east,
  south-west) and *last* when it faces away (north, north-east, north-west):
  the cape then covers the arms, so the far glove sits behind it instead of
  floating on top. Keep this as a per-direction override table, and check east
  and west by eye.
- **Hide hair when headwear is worn**, or run `fit_hair` so hair is redrawn to
  fit under it. Never let both draw full-size.
- Keep the exported frame size identical for the base and every item. The
  layers align only on the shared canvas, so do not trim them individually.

## G. When to skip the paperdoll

Only when the user opts out, or the body cannot wear items: blobs, slimes,
mechanical/abstract creatures, quadrupeds outside the bear/cat/dog/horse/lion
templates, and one-off props. Say so in the report ("no paperdoll: not
dressable") instead of skipping silently.
