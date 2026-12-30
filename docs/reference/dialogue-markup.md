# Reference: dialogue markup

Dialogue text is read by `o_text_typer` as it types. Tags are written in braces; the full list is in `objects/o_text_typer/Other_10.gml`. [NPCs and dialogue](../overworld/npcs-and-dialogue.md#dialogue-markup) introduces the tags through Grandma’s branching conversation.


## Flow

| Tag | Effect |
|---|---|
| `{p}` | pause and wait for the player to press confirm |
| `{c}` | clear the box and continue |
| `{e}` | end the dialogue |
| `{stop}` | stop typing, leave the text up |
| `{s(frames)}` | sleep for N frames |
| `{br}` | line break |
| `{resetx}` | reset the horizontal position |
| `{instant}` | print the rest without typing animation |
| `{can_skip(bool)}`, `{can_superskip(bool)}` | allow or forbid skipping the typing |
| `{auto_pauses(bool)}`, `{auto_breaks(bool)}` | turn automatic pauses / line breaks on or off |

`{br}{resetx}` is the pair the engine uses everywhere to start a new line at the left margin. `{p}{e}` is the standard ending for a single box.

## Appearance

| Tag | Effect |
|---|---|
| `{col(c)}` / `{color(c)}` | text colour — see the table below |
| `{reset_col}` | back to the previous colour |
| `{font(name)}` | switch font |
| `{shadow(bool)}` | drop shadow on/off |
| `{scale(n)}`, `{xscale(n)}`, `{yscale(n)}` | size |
| `{xspace(n)}`, `{yspace(n)}` | letter and line spacing |
| `{spr(sprite)}` | draw a sprite inline with the text |
| `{eff(name, …)}` | apply a per-character effect until `{eff_reset}` |

## Characters and voices

| Tag | Effect |
|---|---|
| `{char(name, expression)}` | set the speaking character's portrait and expression |
| `{face(name, expression)}` | portrait only |
| `{f_ex(expression)}` | change the expression mid-line |
| `{voice(sound)}` | the blip sound while typing |
| `{pitch(min, max)}` | voice pitch; with no arguments it resets |
| `{sound(snd)}` / `{snd(snd)}` | play a sound effect at this point in the text |
| `{speed(n)}` | typing interval in frames per character (use positive integers; larger is slower) |
| `{mini(text, …)}` | a small secondary box |

## Structure

| Tag | Effect |
|---|---|
| `{choice(a, b, …)}` | present a choice box (up to four options); the selected zero-based index is written to `global.temp_choice` when the chooser closes |
| `{preset(name)}` | apply a whole style preset: `enemy_text`, `god_text`, `light_world` |
| `{box_pos(bool)}` | move the box to the top or bottom of the screen |
| `{link(id)}` | link an NPC with matching `link_id` to the talking animation while the text types |
| `{unlink(id)}` | remove that NPC from the text's list of talkers |

The ID is a number assigned to the NPC (for example, `link_id = 1` in its
Instance Creation Code). It must be unique among active linked NPCs in the
same room, not across the game: non-persistent NPCs in different rooms may
reuse it. To change speakers between dialogue boxes, use
`{unlink(1)}{link(2)}` before the second speaker's text. See
[Leaving home — Grandma's object](../your-game/leaving-home.md#her-object)
for the complete example. This is an animation link, not a portrait selector
or a GameMaker instance ID.

## Text colours

`{col(...)}` accepts these names (`string_to_color`, `scripts/misc/misc.gml`), plus `tired_aqua`, which the typer handles separately (`objects/o_text_typer/Other_10.gml:131`):

| Name | Short | Colour |
|---|---|---|
| `c_red` / `red` | `r` | red |
| `c_orange` / `orange` | — | orange |
| `c_yellow` / `yellow` | `y` | yellow |
| `c_lime` / `lime` | `g` | lime green |
| `tired_aqua` | — | `#00C1F2` |
| `c_blue` / `blue` | `b` | blue |
| `c_black`, `c_dkgray`, `c_gray`, `c_silver` (and without `c_`) | — | black, dark gray, gray, silver |

!!! warning "Unknown names silently become white"
    Any name not in the table — including a typo, and `w` — falls through to white without an error. `{col(w)}` works only because of that. To add your own colours, extend `string_to_color`.

## Commas inside arguments

Arguments are split on commas, so an argument that contains a comma must be wrapped in backticks: `` {mini(`Hello, world`)} ``. Everything between the backticks is one argument. Arguments are always read as text, whatever you type.

