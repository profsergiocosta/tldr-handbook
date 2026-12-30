# How the game starts

!!! info "Before you begin"
    The furnished bedroom must pass Chapter 5; Chapter 6 is optional. Preserve any real save files. All changes below belong to the existing project and keep `room_init` first.

You have already created and furnished the bedroom. Until now you tested it using
Room Select; pressing **Run** on its own usually starts the engine's demo. Now replace
that startup with the beginning of **Beyond the Door**: chapter select, title card,
file select, name, and Kris waking up alone in your bedroom.

The engine provides these menus; you configure how they lead to your room.
This chapter is about the game's entry point, not about creating another room.

---

## What happens when you press Run, in short

![Boot diagram: room_init initializes the engine; direct test skips menus, but normal startup selects chapter, intro and save slot, then loads defaults for a new file or existing saved data.](../images/getting-started/preview/chapter-start-paths.svg)


1. GameMaker opens the first room of the **Room Order**, `room_init`, which holds the engine's controller, `o_world`.
2. `o_world` sets everything up in its **Game Start** event and then goes to the *next* room on the list, `room_test_main`. That is why the game opens in the test zone.
3. The engine also has a complete DELTARUNE start built in, just not switched on: a **chapter select**, an **intro**, a **file select** and a **naming screen**, which then sends a new file to the chapter's first room.

So the plan is short: make an empty first room, tell the chapter list about our chapter, and make `o_world` go to the chapter select instead of the next room.

??? info "How it works inside, with the engine's code (optional)"
    **What happens when you press Run**

    GameMaker always starts in the **first room of the Room Order**. In this engine that is
    `room_init`, an empty room holding a single instance of `o_world`
    (`rooms/room_init/room_init.yy:14`). `o_world` is persistent, so it survives every room
    change after that (`persistent: true` in `objects/o_world/o_world.yy:21`).

    `o_world` does all of the setting up in its **Game Start** event
    (`objects/o_world/Other_2.gml`): it creates the camera, the window, the fader and the
    console, declares the save entries, registers the party, loads the last save slot, and
    then, on its very last line, leaves:

    ```gml
    // objects/o_world/Other_2.gml (last line)
    room_goto_next()
    ```

    (`objects/o_world/Other_2.gml:173`.) `room_goto_next()` means "the next room in the Room
    Order", and in the project file the room after `room_init` is `room_test_main`
    (`tldr-engine.yyp`, lines 1747 and 1748, in the `RoomOrderNodes` list). That is the
    whole reason the game opens in the test zone: no menu, no logo, just the second room on
    a list.

    !!! note "Leave `room_init` first"
        `o_world` has to exist before anything else runs, and `room_init` is where it
        lives. Whatever you change in this chapter, keep `room_init` at the top of the Room
        Order.


    **The start sequence the engine already has**

    Reading the objects whose names start with `o_intro` and `o_ui_`, I found a complete
    DELTARUNE start, wired together like this:

    ```mermaid
    flowchart TD
        A[room_chapter_select<br/>o_ui_chapter_select] -->|player picks a chapter| B[chapter_option.exec]
        B --> C[room_intro<br/>an intro object]
        C -->|o_intro_legend| D[room_logo<br/>o_intro_logo]
        C -->|o_intro_none or your own| E
        D --> E[room_save_select<br/>o_ui_save_select]
        E -->|file exists| F[the room saved in the file]
        E -->|empty file| G[o_ui_naming]
        G --> H[the chapter's first room]
    ```

    One piece at a time:

    **Chapter select.** `room_chapter_select` holds `o_ui_chapter_select`. Its list of
    chapters is not built into the object: it reads `global.registered_chapters`, an array
    that `o_world` fills in its **Create** event
    (`objects/o_world/Create_0.gml:142-150`). Each entry is a `chapter_option`, and an
    entry of `-1` draws as an empty "- -" slot (`objects/o_ui_chapter_select/Draw_64.gml:109`).

    **`chapter_option`.** The constructor is in `scripts/chapter_select/chapter_select.gml:14`.
    Its arguments, in order:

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

    When the player chooses a chapter, `exec` runs
    (`scripts/chapter_select/chapter_select.gml:30-77`). It plays the sound, and then:

    1. sets `global.chapter` to the chapter number (line 39);
    2. makes `_default_room` the default value of the `ROOM` save entry, so that a **new**
       file starts there (`save_entry_set_default("ROOM", target_room)`, line 41);
    3. picks one of the three intro objects, by looking for save files
       (lines 48-59);
    4. goes to `room_intro`, creates the intro object there, and calls its `__intro_init()`
       (lines 61-73).

    **Intro objects.** Every intro is a child of `o_intro`. `__intro_init()` sets
    `target_room` to `room_save_select` and fires **User Event 0**
    (`objects/o_intro/Create_0.gml:3-11`). User Event 0 is where the intro itself lives,
    and its job is to finish with `room_goto(target_room)`. The smallest intro in the engine,
    `o_intro_none`, does nothing else: its whole User Event 0 is that one line
    (`objects/o_intro_none/Other_10.gml:1`). The DELTARUNE legend, `o_intro_legend`, goes
    to `room_logo` instead and hands its `target_room` to the logo
    (`objects/o_intro_legend/Other_10.gml:497` and `:506-507`), and the logo goes on to the
    save select when it fades out (`objects/o_intro_logo/Step_0.gml:33-34`).

    **Save select.** `room_save_select` holds `o_ui_save_select`. When the player picks a
    slot, it either loads the file and goes to the room saved in it, or, if the slot is
    empty, opens the naming screen (`objects/o_ui_save_select/Step_0.gml:129-145`).

    **Naming.** `o_ui_naming` is the A-to-Z keyboard
    (`objects/o_ui_naming/Create_0.gml:4-8`, up to 12 letters, line 16). When the player
    confirms, it loads a fresh file from the **default** values, writes the name into it and
    goes to the file's room (`objects/o_ui_naming/Alarm_0.gml:3-7`). Because `exec` changed
    the default `ROOM` in step 2, that room is the chapter's `_default_room`.

    So the plan is short: tell the chapter list about our chapter, and make `o_world` go to
    the chapter select instead of the next room.

---

## Step 0 — An empty first room

You already built `room_bedroom` in [The bedroom](the-bedroom.md). Open it and verify
that it is 320 × 240, with `o_dev_world` set to `WORLD_TYPE.LIGHT` and
`o_dev_playermarker` at (100, 140). Do not create another room or remove the
furniture. Check it using ++tab++ + ++r++ before changing the boot code.

If you skipped the earlier room chapter, complete it first: GameMaker cannot
compile a reference to a room asset that does not exist.

---

## Step 1 — The quick way: start in your own room

Before the full sequence, the one-line version, which I still use while building a room.

1. Open **`o_world`**: in the Asset Browser, search `o_world` (it is in `@Engine`) and
   double-click it. In its **Events** panel, double-click **Game Start** (under *Other*).
2. Go to the very last line and change it:

    ```gml
    // objects/o_world/Other_2.gml (last line)
    room_goto(room_bedroom)   // <-- yours: was room_goto_next()
    ```

**Test:** press **Run**. The party appears at the `o_dev_playermarker` of
`room_bedroom`, with no menu in between.

Any room works the same way: the destination must already exist. Use this only for a
quick test, and restore the chapter-select startup before playing the complete game.

!!! warning "Good for testing, not for a game"
    This skips the save select, so the player never picks a file or a name. It also does
    not change where a *new file* starts: the default `ROOM` is still `room_test_main`
    (`objects/o_world/Other_2.gml:64`). If you open the menu and choose to return to the
    title, the engine goes to the save select (`objects/o_ui_menu/Alarm_2.gml:3`), and a
    new file made there drops you in the test zone. Steps 2 and 3 fix both.

---

## Step 2 — Register your chapter

The engine's own list has five DELTARUNE chapters pointing at the example rooms
(`objects/o_world/Create_0.gml:142-150`). We replace it with ours. I do this in the
**Game Start** event rather than editing the engine's list in **Create**, so that the
engine's lines stay untouched and updates merge cleanly. Game Start runs after Create,
so our list simply overwrites theirs.

In `o_world`'s **Game Start**, just above the last line:

```gml
// objects/o_world/Other_2.gml (just above the last line)
global.registered_chapters = [   // <-- yours
    new chapter_option(
        "Beyond the Door",     // title in the list
        spr_ui_chs_ch1,        // icon (the engine's, for now)
        snd_ui_scary,          // sound when chosen
        1,                     // chapter number
        room_bedroom,          // where a new file starts
        o_intro_none,          // intro on the first run
        o_intro_none,          // intro while there are saves
        o_intro_none,           // intro otherwise
        SAVE_SELECT_THEME.GREAT_DOOR,
        SAVE_SELECT_THEME.FOUNTAIN,
        function() {
            save_entry_set_default("PARTY_NAMES", ["kris"])
            save_entry_set_default("MONEY", 0)
        }
    ),
    -1,
    -1,
]
```

Five details matter more than they look:

- **The chapter number must match the position in the list.** Chapter 1 goes first,
  chapter 2 second. The save select finds its theme with
  `global.registered_chapters[global.chapter-1]`
  (`objects/o_ui_save_select/Other_11.gml:5`), and the chapter select starts from
  `incomplete_ch - 1` the same way (`objects/o_ui_chapter_select/Other_10.gml:37`).
- **Keep the two `-1` at the end.** Once a chapter has been completed, the chapter select
  looks two places past it (`global.registered_chapters[complete_ch + 1]`,
  `objects/o_ui_chapter_select/Other_10.gml:51`). With a one-chapter list and no padding,
  that index does not exist and the game stops with an error. The engine's own list ends
  with two `-1` too. (You will not complete a chapter until your game marks one as
  complete, but it is cheap insurance.)
- **`o_intro_none` three times** means no intro at all for now. Step 4 replaces the
  first one with a title card.
- **Start with Kris alone.** The last argument is a function called when the player
  chooses a chapter, before the saves are read. The two theme arguments before it
  are the engine defaults. `save_entry_set_default("PARTY_NAMES", ["kris"])` changes
  the default for new files; the engine's party marker constructs the party using
  that list. Existing saved files keep their own members
  (`scripts/chapter_select/chapter_select.gml:14` and `:43`).
- **Start with 0 Dark Dollars.** The engine seeds its demo with 12,800 D$
  (`objects/o_world/Other_2.gml:70`). Our prices and battle rewards will be much
  smaller, so `save_entry_set_default("MONEY", 0)` overrides the starting balance
  for a new file. It does not alter existing saves or the separate Light World
  balance (`LW_MONEY`). Keep both default lines in the callback when changing
  the title later.

`spr_ui_chs_ch1` and `snd_ui_scary` are the icon and sound of the engine's own
chapter 1 (`objects/o_world/Create_0.gml:143`). Drawing an icon of your own is left for
later; any sprite works in that slot.

---

## Step 3 — Boot into the chapter select

Now change the last line again, from Step 1's room to the chapter select:

```gml
// objects/o_world/Other_2.gml (last line)
room_goto(room_chapter_select)   // <-- yours: was room_goto_next()
```

The end of your Game Start now reads:

```gml
// objects/o_world/Other_2.gml (o_world, Game Start): the end of the event
global.registered_chapters = [ ... ]   // the whole block from Step 2, unchanged
room_goto(room_chapter_select)          // the last line, changed just now
```

**Before you test, choose an unused save slot.** Old test files were made with
the engine's chapter list and remember rooms such as `room_test_main`; loading one sends
you straight back there (`objects/o_ui_save_select/Step_0.gml:133-135`).

**Test:** press **Run**. You should go through:

1. **The chapter select**, opening with a question built from
   `datafiles/loc/chapter_select.json` ("Continue from Chapter 1?") and **Yes** / **No**.
   **No** shows the list, with *Beyond the Door* and two empty slots.
2. Choose **Yes**. The chapter sound plays and the screen shrinks away.
3. **The save select**, with three files (empty on a fresh installation).
4. Choose a file and confirm. **The naming screen** opens: type a name with the arrow
   keys and ++enter++, pick **END**, then **YES**.
5. After a flash, **Kris is alone in `room_bedroom`**. After a moment the opening dialogue should appear. If companions are present, check that you chose an unused slot and kept both lines of the default callback. The Dark World balance is checked when you reach the first cave in [Chapter 9](the-fall.md#testing-checklist); the Light World menu displays a different currency.

!!! info "The file is not on disk yet"
    Naming does not write a save file: it fills `global.save` with the defaults and the
    name (`objects/o_ui_naming/Alarm_0.gml:3-4`). The file appears only when the player
    saves at a save point, which calls `save_export_to_file()`
    (`objects/o_ui_save/Step_0.gml:61`). Until then, the save select keeps showing the
    slot as empty, and every run counts as a **first run** for the intro choice in Step 4.

!!! tip "If the question says 'Would you like to start'"
    I expected "Would you like to start from Chapter 1?" on a fresh game, but the code
    only uses that text when `global.chapter` is `0`, and `o_world` sets it to `1`
    (`objects/o_world/Other_2.gml:55`, `objects/o_ui_chapter_select/Other_10.gml:47-50`).
    So "Continue from Chapter 1?" is what I expect you to see. Tell me if yours differs.

---

## Starting a new game without losing saves

Press ++f2++ to restart, or close the game and run it again. Go through chapter select, choose an **empty save slot**, and name the player. This loads the current chapter defaults rather than an old saved party or room. The in-game menu's return-to-title option also takes you to save select. A new file is only written at a save point.

If you want to reuse one occupied slot, choose **ERASE** in save select and select that file. **Back up any progress you want to keep.** Holding ++tab++ + ++d++ runs *Wipe Save Files*, which removes all save data; use it only for disposable development saves, or when you specifically need to test a first launch. Room Select (++tab++ + ++r++) changes rooms inside the existing session; it does not start a new game or reset chest and encounter memory.

---

## Step 4 — A title card of your own

An intro is any child of `o_intro` whose User Event 0 ends in `room_goto(target_room)`.
The engine's example `o_ex_intro_tldr` is a good model: it is one sprite, a short
cutscene and a fade (`objects/o_ex_intro_tldr/Other_10.gml`). Ours is even simpler: the
game's title fades in, stays, and fades out. No sprite needed.

1. **Create → Object**, name it **`o_intro_door`**, and set its **Parent** to
   **`o_intro`**.
2. **Create** event:

    ```gml
    // objects/o_intro_door/Create_0.gml
    event_inherited()
    title_alpha = 0
    ```

    `event_inherited()` is what defines `__intro_init()` and `target_room`. Without it
    the chapter's `exec` has nothing to call.

3. **Draw** event:

    ```gml
    // objects/o_intro_door/Draw_0.gml
    draw_set_font(loc_font("main"))
    draw_set_halign(fa_center)
    draw_set_color(c_white)
    draw_set_alpha(title_alpha)
    draw_text(160, 110, "BEYOND THE DOOR")
    draw_set_alpha(1)
    draw_set_halign(fa_left)
    ```

    `room_intro` is 320 pixels wide (`rooms/room_intro/room_intro.yy`), so `160` is the
    middle, the same centre `o_ex_intro_tldr` uses. `loc_font("main")` is the font the
    engine's menus use (`scripts/loc/loc.gml:107`; it is `font_main`, see the table in
    [Fonts and accents](../getting-started/fonts-and-accents.md)). The title is plain
    capital letters, so accents are not a problem here. Setting the alpha and alignment back at the end matters:
    GameMaker keeps them for whatever draws next.

4. **User Event 0** (Add Event → Other → User Events → User Event 0). On an intro,
   User Event 0 is *play the intro*; what the User Events mean on other objects is in
   [User Events in the engine](../reference/user-events.md):

    ```gml
    // objects/o_intro_door/Other_10.gml
    cutscene_create()
    cutscene_sleep(20)
    cutscene_animate(0, 1, 30, anime_curve.linear, id, "title_alpha")
    cutscene_sleep(90)
    cutscene_animate(1, 0, 30, anime_curve.linear, id, "title_alpha")
    cutscene_sleep(40)
    cutscene_func(room_goto, target_room)
    cutscene_play()
    ```

    At 30 frames per second that is: two thirds of a second of black, a one-second fade
    in, three seconds on screen, a one-second fade out, then another 40 frames of black
    before the save select. The queued durations add up to 210 frames (about seven seconds).
    `cutscene_func(room_goto, target_room)` is written exactly as the engine's example
    writes it (`objects/o_ex_intro_tldr/Other_10.gml:41`); a single argument that is not
    an array is wrapped into one for you (`scripts/cutscene_events/cutscene_events.gml:116-119`).

5. Go back to the chapter you registered in [Step 2](#step-2-register-your-chapter).
   Open **`o_world`** again, its **Game Start** event, and find the
   `global.registered_chapters` block just above the last line. Change **one line** in
   it: the first `o_intro_none`, the one marked *intro on the first run*, becomes
   **`o_intro_door`**. The whole block then reads:

    ```gml
    // objects/o_world/Other_2.gml (o_world, Game Start): the block from Step 2
    global.registered_chapters = [
        new chapter_option(
            "Beyond the Door",     // title in the list
            spr_ui_chs_ch1,        // icon (the engine's, for now)
            snd_ui_scary,          // sound when chosen
            1,                     // chapter number
            room_bedroom,          // where a new file starts
            o_intro_door,          // intro on the first run   <-- changed: was o_intro_none
            o_intro_none,          // intro while there are saves
            o_intro_none,           // intro otherwise
            SAVE_SELECT_THEME.GREAT_DOOR,
            SAVE_SELECT_THEME.FOUNTAIN,
            function() {
                save_entry_set_default("PARTY_NAMES", ["kris"])
                save_entry_set_default("MONEY", 0)
            }
        ),
        -1,
        -1,
    ]
    room_goto(room_chapter_select)   // the last line, from Step 3
    ```

    Do not paste a second copy of the block: there is only one chapter list, and you are
    editing it. If you have two, the one further down wins, because it runs last.

**Test:** in a fresh test profile with no existing saves, run and choose **Yes** in the
chapter select. The title fades in and out on black, then the save select appears.
If you already have saves, the title will be skipped even when you choose an unused
slot. Keep your real saves; use the intro selector below to test the title separately.
Name a new file and check that the finished bedroom opens with Kris alone.

Naming a file does not save it to disk. The second-launch test (skipping the title
once a save exists) belongs to [A save point and music of your own](save-and-music.md#step-4-saving-and-coming-back).
Do not save in an example room simply to run this test.

!!! tip "Testing the intro without the menus"
    The console's **Open Intro Sequence** (++tab++ + ++n++) lists every object tagged
    `TLDR_Intro` (`objects/o_dev_introselect/Create_0.gml:36`) and plays the one you
    pick, then returns to the room you were in (`objects/o_intro/Create_0.gml:6-8`). If
    you give `o_intro_door` the tag `TLDR_Intro`, it shows up there under
    *Uncategorized* (`objects/o_dev_selector/Create_0.gml:70`). I have not checked where
    the Tags box is in the GameMaker IDE; look for it in the object's asset properties.

---

## Step 5 — Your game's name and version

The bottom corner of the chapter select and the save select shows the engine's name and
version (`objects/o_ui_chapter_select/Create_0.gml:13-14`,
`objects/o_ui_save_select/Create_0.gml:70`). Both come from macros in the `game_info`
script (`scripts/game_info/game_info.gml:1-3`):

```gml
// scripts/game_info/game_info.gml
#macro GAME_VERSION "v0.1.0"
#macro GAME_NAME "Beyond the Door"
#macro GAME_LAST_COMPATIBLE_VERSION "v0.1.0" // last compatible save version
```

!!! danger "Change `GAME_VERSION` and `GAME_LAST_COMPATIBLE_VERSION` together"
    When the game starts, `o_world` compares the version saved in the settings file with
    `GAME_LAST_COMPATIBLE_VERSION`. If the saved one is **older**, it opens a prompt to
    wipe the save data, and the game closes after you answer
    (`objects/o_world/Other_2.gml:12-20`). The settings file stores the current
    `GAME_VERSION` (`objects/o_world/Create_0.gml:113`). So if you set `GAME_VERSION` to
    `"v0.1.0"` and leave `GAME_LAST_COMPATIBLE_VERSION` at the engine's `"v3.1.0"`, the
    game works once, saves `v0.1.0`, and from then on asks to wipe everything on every
    start.

    Keep the leading `v`, too. The comparison removes the first character and reads the
    rest as numbers separated by dots (`scripts/game_info/game_info.gml:11-14`), so
    `"0.1.0"` without the `v` would be read wrongly.

Do not change `GAME_W_GUI` or `GAME_H_GUI` in the same file unless you also resize
`room_init`; the file says so in a comment (`scripts/game_info/game_info.gml:7-8`).

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The game still opens in the test zone | The last line of `o_world`'s Game Start is still `room_goto_next()` |
| After naming, the party is in `room_test_main` | You loaded an old file instead of naming a new one, or the save select was reached without going through the chapter select (Step 1's shortcut). Choose an empty slot from the chapter select |
| The chapter select shows the five DELTARUNE chapters | Your `global.registered_chapters` block is not in Game Start, or it is below `room_goto(...)` and never runs |
| An error about an index out of range in `o_ui_chapter_select` | The two `-1` at the end of the list are missing |
| An error in `o_ui_save_select` about `registered_chapters` | The chapter number does not match its position in the list |
| The title card never appears | A save exists (only the first run plays it; test with no saves in a disposable profile), or `o_intro_door` is not in the first-run slot |
| The title card appears and the game hangs on black | User Event 0 does not end with `room_goto(target_room)`, or the Create event is missing `event_inherited()` |
| Every start asks to wipe the save data, then closes | `GAME_LAST_COMPATIBLE_VERSION` is newer than `GAME_VERSION` (Step 5) |

I traced every step above through the engine's source, but I have not run this exact
chapter list and title card in GameMaker. If something on screen does not match what is
written here, treat it as a bug in this chapter and please tell me.

---

## Left for later chapters

These are real parts of the start sequence, but each one is a chapter's worth of work:

- **A logo like DELTARUNE's.** `o_intro_logo` draws the logo with a wave effect and the
  chapter number from `spr_intro_chapter_number` (`objects/o_intro_logo/Draw_0.gml`).
  Making one with your own art means new sprites of the right sizes.
- **Your own chapter icon** in place of `spr_ui_chs_ch1`, and an icon for a completed
  chapter (`_icon_completed`).
- **Chapter defaults.** `chapter_option`'s `_set_defaults_method` runs just before the
  saves are read (`scripts/chapter_select/chapter_select.gml:43`). It is the place to
  give a new file a different party, money or items per chapter, with
  `save_entry_set_default` (`scripts/save_entries/save_entries.gml:34`). We used it for the starting party and Dark Dollars in
  [Step 2](#step-2-register-your-chapter); use the same mechanism for other defaults.
- **Completing a chapter** (implemented in [Chapter 24](../overworld/light-and-dark-world.md#step-4b-finish-grandmas-errand)) with `save_complete`, which is what makes the "Chapter 1 was
  completed" text, the completed icon and the fountain theme of the save select appear
  (`scripts/save/save.gml:244`).
- **A second chapter**, and carrying a file over from the first one (the save select's
  *Ch 1 Files* button, `objects/o_ui_save_select/Step_0.gml:499-508`).


!!! success "Checkpoint — Chapter 7"
    Run without the console, choose an unused save slot, enter a name and reach the bedroom with Kris alone. In a clean test profile the title appears; with an existing save it is skipped. Verify the final Game Start block is present exactly once, including the two default overrides (Kris alone, 0 D$).

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Leaving home](leaving-home.md): turn the bedroom door into a passage to the living room, meet Grandma and make the game remember what she gives you.
