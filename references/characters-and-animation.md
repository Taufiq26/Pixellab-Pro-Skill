# Characters & Animation

Source: PixelLab tutorials "Character States", "Animate with Text V3",
"Animate with Text + Interpolate", plus the MCP tool references.

## A. Create the base character

```
create_character(
  description="adventurer, black hood, white inner clothing, red japanese oni mask",
  mode="v3",                # default; best detail, 8 directions, up to 256px
  view="high top-down",     # match the Art Bible
  size=48,                  # multiples of 4 for v3 from text
  name="Masked Adventurer")
→ wait_for_jobs → get_character(character_id)
```

- **Size:** pick the smallest size that reads at game zoom. Tutorial tip: a
  narrow, tall custom frame (e.g. 32x44) helps the model fill the figure
  instead of empty space. Bosses can go 128–256.
- **Matching an existing cast:** `mode="pro"` + `style_character_id` (or
  `style_image_url`), or `create_character_pro_flash(style_image=<hero south URL>)`
  on every call. `create_character` v3 takes no seed — consistency comes from
  references, not seeds.
- **From your own sprite:** `create_character(mode="v3", reference_image_url=upload:...)`
  — it must face the viewer straight on (south).
- **Palette lock:** only `mode="pro"` takes `palette` / `max_colors`.
- Review all 8 rotations. If one direction is off, fix it in cleanup or redraw
  that rotation and `save_to_asset(target="character:<id>:<dir>")`.
- **Then make it a paperdoll (default):**
  `create_character_state(character_id, paperdoll_base=true)`. The outfit comes
  back as swappable items. See `paperdoll-equipment.md`.

## B. States (do this before animating)

```
create_character_state(character_id, edit_description="mid-walk, left leg forward",
                       state_name="Mid Walk", use_color_palette_from_reference=true)
create_character_state(character_id, edit_description="fighting pose, fists up",
                       state_name="Fight")
```

Uses:
- **Animation start poses:** mid-walk, mid-run, fighting stance, mid-swing,
  crouch, laying down, sitting, eating from the floor, mid-grab.
- **Variants:** damaged, powered-up,
  on fire, boss phases. Outfits, armour and costumes (red outfit, christmas
  outfit, NPC/enemy armour) are paperdoll items (`character_equipment`), not
  states. Use a state for an outfit only on a character that opted out of the
  paperdoll.
- Keeps the same identity — for a *different* character in the same style use
  `create_character` with style references instead.
- Adds big props/effects? Give room: `override_width` / `override_height`
  (multiples of 4; raises cost if the frame grows past 84/112px).
- `use_color_palette_from_reference=true` unless the edit introduces colours.
- Fix a state's rotations before animating it — a clean start frame is worth
  more than any prompt.

## C. Animate

### Mode choice (`animate_character`)
| Mode | When |
|---|---|
| `v3` (default) | Custom motion from `action_description`. Best general choice. 4–16 even frames. |
| `template` | Standard clips (`walking`, `breathing-idle`, `taking-punch`...) on all directions; 1 gen/direction ≤92px. Good cheap baseline. |
| `template_action` | Website walk/run/sprint/idle and strike set (punch, high kick, uppercut...). |
| `pixminimax` | Long clips (up to 40 frames), cheap at big sizes. |
| `skeleton-v3` | Template on the character's own skeleton, colours hold closer; or custom poses/`move` library. |

The website's "Animation Pro" for characters is not in the MCP; v3/pixminimax
replace it. Objects still have `animate_object(mode="pro")` (needs `confirm_cost`).

### Recipe: state → animation
```
animate_character(character_id=<Mid Walk state id>,
  mode="v3",
  action_description="<paragraph, see below>",
  frame_count=8,
  directions=["south","south-east","east","north-east","north"],
  keep_first_frame=true,
  animation_name="walk")
```
Then `mirror_animation` for east→west, south-east→south-west,
north-east→north-west (symmetric designs only). Use `direction_prompts` (all
8 keys) when the motion reads differently per side.

To add missing directions later: same call with `animation_group_id` +
`animation_name` + the same `mode`.

### Interpolation (start → end)
```
animate_character(character_id=<Laying Down state>, mode="v3",
  end_frame_url=<Idle south rotation URL>,   # one direction per call
  directions=["south"],
  action_description="the cow slowly gets up: front legs first, then hind legs, settles into standing idle",
  frame_count=8)
```
Uses: stand up / sit down, idle → attack pose, attack → recover, transform A → B,
object state change (leafy → burnt tree), day → night scenes.
Same image as start and end = a controlled loop ("idle breathing while holding
the shields, very subtle").

### Form transitions (state A → state B)
Source: PixelLab video "Is this the worst puzzle design ever?". Skinny
character → `create_character_state` "fatter" → custom PixMiniMax animation
with skinny as the start frame, big as the end frame and "drinking" as the
action. Swapping the two frames gives the way back ("burp").

Use it whenever a unit changes **form**, not just pose: grow/shrink, evolve,
merge result, level-up or tier-up, power-up/down, transform, damaged →
broken, disguise on/off. Do not hard-cut between the two sprites; play an
in-between clip.

```
# 1. Both forms as states of ONE character (same identity, same canvas)
create_character_state(character_id, edit_description="<form B>",
                       state_name="Form B", use_color_palette_from_reference=true,
                       override_width=W, override_height=H)   # see rule 2
# 2. Transition A → B, one direction per call
animate_character(character_id=<Form A state>, mode="pixminimax",   # or v3
  custom_start_frame_url=<Form A rotation, dir D>,
  end_frame_url=<Form B rotation, dir D>,
  directions=[D],
  action_description="<the cause of the change, phase by phase>",
  frame_count=8, animation_name="a_to_b")
# 3. Way back B → A only if the reverse is a DIFFERENT motion
animate_character(character_id=<Form B state>, mode="pixminimax",
  custom_start_frame_url=<Form B rotation, dir D>,
  end_frame_url=<Form A rotation, dir D>, directions=[D],
  action_description="<the reverse cause>", animation_name="b_to_a")
```

Rules:
1. **Both ends are real states first.** Make and clean form B with
   `create_character_state` before animating. Both ends are then reusable
   sprites (idle, walk... per form), and the transition only has to bridge
   them.
2. **Same canvas for both ends.** `end_frame_*` must be the same size as the
   start. If form B is bigger (grown, merged, armoured), give the room up
   front: create B with `override_width/height`, and set A's canvas to the
   same size (`set_canvas_size`). Both forms stay anchored at the same feet
   position.
3. **Describe the cause, not the result.** The end frame already shows the
   result. The prompt says *why and how* it changes ("drinks the bottle in
   big gulps, belly swells, staggers, settles into the new stance"; "the two
   halves are pulled together in a flash of light, fuse, the larger form
   steps out"). Follow §D: phases and what stays still.
4. **One direction per call.** Generate the directions the game shows. For
   symmetric designs generate one side and use `mirror_animation`. For a
   game that shows a single facing (board or card games, sidescrollers),
   one direction is enough.
5. **The end frame is a target, not a stored frame.** The last generated frame
   only approaches B. Compare it with B's rotation. If it does not match, trim
   the tail and let the engine cut to B's real idle on the last frame, or
   replace the last frame with B (`save_to_asset`), so the switch to B's
   loops never pops.
6. **Way back:** if the reverse is the same motion played backwards (shrink =
   grow reversed), play the clip backwards in the engine for free. Generate
   B → A (start and end swapped) only when the way back is a different action
   (drink vs. burp, power-up vs. exhausted collapse).
7. **Tiers and chains:** for a ladder of forms (tier 1 → 2 → 3 …), make one
   state per tier and one transition per adjacent pair. Never one clip that
   skips tiers. Tier appearance comes from the variant ladder or states
   (`objects-and-packs.md` §G, §B here); this section only animates between
   them.
8. **Merges and multi-unit effects:** the generated clip covers one unit
   changing form. Moving the source units together, hiding the absorbed
   ones and flashes are engine work or `vfx_workbench` overlays, timed to
   the transition clip.
9. **Paperdolls:** both forms are bare states of the paperdoll base. Animate
   the transition **on the base** (`custom_start_frame_url` = bare form A,
   `end_frame_url` = bare form B), then dress it with `dress_animation`
   (estimate first). No item prompts (`paperdoll-equipment.md` §D). If items cannot follow a
   body change (an outfit that should stretch), dress with the items of
   **both** forms only if the result reads cleanly. Otherwise hide the item
   layers during the clip and cover the switch with a VFX flash. Report which
   route you used.
10. **Objects and pieces too:** the same recipe works on objects
    (`create_object_state` for form B, then `animate_object(mode="v3" or
    "pixminimax", custom_start_frame_*, end_frame_*)`, same size, one direction
    per call). `animate_image(first_frame_url, last_frame_url)` covers loose
    sprites.

### Loose images (`animate_image`)
For sprites that are not PixelLab characters/objects, scenes up to 256x256,
non-square canvases (e.g. 196x130), portraits:
```
animate_image(first_frame_url=upload:..., action="...", frame_count=8,
              last_frame_url=<optional>, no_background=<unset follows input>)
```
Limit: width × height × frames ≤ 524,288 (256² → 8 frames, 64² → 16).
Turn `no_background` off for full scenes.

### Chaining
1. Generate clip A. Review; delete a bad tail frame.
2. Use A's last frame as the start (`custom_start_frame_url` /
   `first_frame_url`) of clip B with the next action.
3. Repeat. Join with `pixelart_workbench join ... --as animation`.
If the extension "drifts", rewrite the prompt to start from *this* frame
("from this pose, instantly releases the fire attack forward").

## D. Writing the action description

Bad: `attack`. Good:
> The cute mage plants her feet, pulls the staff back over her shoulder
> (anticipation), then swings it forward in a fast arc; a small fireball
> leaves the staff tip on the swing and the robe flares with the motion. She
> recovers back to her starting stance. Hat and face stay consistent.

Checklist:
- Phases: anticipation → action → follow-through → recovery (or "seamless loop").
- What moves vs. what must stay still ("only the flames move, the logs stay still").
- Weight and energy (subtle, heavy, snappy, dramatic).
- No fps, frame counts, camera moves, or scene/location text.
- For idle: "subtle breathing, blinking, seamless loop".
- If an LLM-generated paragraph mentions frames/fps, keep only the motion parts.

## E. Defaults that worked in past projects
- Board / tactics games (pieces on a grid): 64x64, `low top-down`, selective
  outline, detailed shading; player pieces face north, enemies south.
- Character drift or swoosh trails: simplify the action, describe "no slash
  trail, no swoosh effects", start from a matching state.
