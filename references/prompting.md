# Prompting & Art Bible

## Art Bible template (`art/ART_BIBLE.md` in the game repo)

```markdown
# Art Bible — <game>
- View: low top-down | high top-down | side | isometric 2:1 | oblique
- Base character size: 48x48 (bosses 128x128)
- Tile size: 32
- Outline: selective outline | single color black outline | lineless
- Shading / detail: medium shading, high detail
- Palette (hex): #...., #.... (16–32 colours; name it if it is a known Lospec palette)
- Mood words: cozy, warm lantern light, mossy stone
- Anchors: hero <character id> (south URL), prop <object id>, UI <ui id>, tileset <id>
- Facing rules: e.g. player faces north, enemies face south
- Proven params / seeds: ...
- Things to avoid: slash trails, glow halos, text, background
```

## Description formulas

**Character:** `<archetype>, <2–3 signature features>, <outfit colours>, <prop>`
→ "young blacksmith, soot-smudged face, leather apron over red shirt, holds a hammer"
Avoid environment words; keep 15–30 words.

**State (pose / variant):** describe the delta only:
"mid-walk, left leg forward, arms swinging", "same goblin wearing a christmas
outfit", "on fire", "laying down on its side".

**Animation:** a motion paragraph (see characters-and-animation.md §D).
Describe movement, timing and what stays still — not appearance.

**Object:** `<size word> <view words> <material> <object>, <state>`
→ "small top-down front-facing wooden table, worn edges".
"small" and "top-down / front-facing" fix the two most common failures
(oversized, wrong angle).

**UI:** materials + colour palette + accent + mood:
"deep charcoal slate framed by cool iron, ignited by sharp hits of hearth-fire orange".

**Tileset:** "<terrain A> to <terrain B>" with texture adjectives:
"pretty tall grass to clear shallow water", "dungeon floor to bubbling lava".

## Using an LLM for prompts (the tutorial trick)
The tutorials paste a character image into an LLM and ask for "a short
paragraph describing an <action> animation". Claude does this directly:
look at the sprite, then write the paragraph. Strip fps/frame-count text.
If the first result misses, rewrite the paragraph around what went wrong
(e.g. "she reacts as if really hurt: recoils backward, shoulders hunch,
staggers one step, then recovers").

## Iteration
- Change one thing at a time (prompt OR size OR reference).
- Reroll with a new seed before rewriting a good prompt.
- Record winning prompts/params in the Art Bible.
