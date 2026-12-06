# PixelLab Pro Skill

A Claude Code skill for producing **production-ready** (and sellable) game
assets with the [PixelLab MCP](https://api.pixellab.ai/mcp).

Built from the 7 official tutorials on the pixellab.ai landing page (Object
Creator, RPG UI Set, Tilesets, Character States, Interior Maps, Animate with
Text V3, Animate with Text + Interpolate). Every tutorial step is mapped to
its equivalent MCP tool, including the cleanup pass the videos do in
Aseprite/Pixelorama.

## Contents
| File | Covers |
|---|---|
| `SKILL.md` | Core rules, tool routing table, animation rules, quality gate, cost discipline |
| `references/characters-and-animation.md` | v3 characters, states, animation modes, interpolation, chaining, mirroring |
| `references/paperdoll-equipment.md` | Paperdoll base + swappable equipment (default for every character), recolour, dressing animations, engine draw order |
| `references/objects-and-packs.md` | Object creator, packs with candidate review, style references, object states |
| `references/ui.md` | UI template → split → 9-slice → states → icons |
| `references/tiles-and-maps.md` | All tileset types, map editor, interiors, inpainting |
| `references/cleanup-and-qa.md` | Aseprite replacement: pixelart_workbench, reduce_colors, save_to_asset |
| `references/prompting.md` | Art Bible template and prompt formulas |
| `references/export-and-selling.md` | Engine export and asset-pack selling checklist |
| `references/costs.md` | Generation cost cheat sheet |

## Installation
```bash
git clone git@github.com:Taufiq26/Pixellab-Pro-Skill.git
cd Pixellab-Pro-Skill
./install.sh            # symlinks into ~/.claude/skills/pixellab-pro
```
Use `CLAUDE_SKILLS_DIR=/other/path ./install.sh` for a different location.

The PixelLab MCP must be configured in your project:
```bash
claude mcp add --transport http pixellab https://api.pixellab.ai/mcp \
  --header "Authorization: Bearer <API_KEY>"
```
Never commit your API key.

## Usage
The skill triggers automatically when you ask for pixel-art assets or when
PixelLab tools are used. You can also invoke it directly with `/pixellab-pro`.
