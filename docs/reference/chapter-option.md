# Reference: `chapter_option`

One entry in the chapter select. The constructor is in `scripts/chapter_select/chapter_select.gml:14`; the list it goes into is `global.registered_chapters`, which `o_world` fills in its Create event. [How the game starts](../your-game/how-the-game-starts.md#step-2-register-your-chapter) registers a chapter step by step.

```gml
new chapter_option(
    "Beyond the Door",             // _name
    spr_ui_chs_ch1,                // _icon
    snd_ui_scary,                  // _sound
    1,                             // _target_chapter
    room_bedroom,                  // _default_room
    o_intro_door,                  // _intro_seq_firstrun
    o_intro_none,                  // _intro_seq_midgame
    o_intro_none,                  // _intro_seq_default
    SAVE_SELECT_THEME.GREAT_DOOR,  // save select theme
    SAVE_SELECT_THEME.FOUNTAIN,    // theme once completed
    function() {                   // _set_defaults_method
        save_entry_set_default("PARTY_NAMES", ["kris"])
    }
)
```

## Arguments

| Argument | What it is |
|---|---|
| `_name` | The title shown in the list. It goes through `loc()`, so a plain string works (`scripts/loc/loc.gml:68`) |
| `_icon` | The icon sprite on the right of the list |
| `_sound` | The sound that plays when the chapter is chosen |
| `_target_chapter` | The chapter number. Save files are named after it (`save_ch{chapter}_{slot}`, `scripts/save/save.gml:1`) |
| `_default_room` | **The room a new file starts in.** This is the one we care about |
| `_intro_seq_firstrun` | Intro object to play when no slot has a save for this chapter. `-1` means "use the default" |
| `_intro_seq_midgame` | Intro object to play when there are saves but none of them is a completed chapter |
| `_intro_seq_default` | Intro object for every other case. If you leave it out, it is `o_intro_legend`, the DELTARUNE legend |
| the rest | The save-select themes, a function for chapter defaults, and an icon for completed chapters |

## Rules that are easy to miss

- **The chapter number must match the position in the list.** Chapter 1 goes first ([why](../your-game/how-the-game-starts.md#step-2-register-your-chapter)).
- **Keep two `-1` entries after the last chapter.** The chapter select looks two places past a completed chapter.
- **`_set_defaults_method` runs before the saves are read.** Use `save_entry_set_default` there to give a new file a party, money or items ([How the game starts](../your-game/how-the-game-starts.md#step-2-register-your-chapter)).
