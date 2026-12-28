# The bedroom

DELTARUNE starts in Kris's bedroom, in the ordinary **Light World**, long before anything
strange happens. The game in this part starts the same way: in the main character's
own room, on a normal morning.

This chapter builds that room, one step at a time. It ends with the game going from the
chapter select, through the title card and the naming screen, into a bedroom where the
character wakes up alone, can look at the bed and the desk, and finds the door to the
rest of the house.

Nothing here is new engine knowledge. Every piece was explained in an earlier chapter,
and each step links back to it instead of explaining it again. What is new is putting
the pieces together into the first room of *our* game.

!!! info "How Part 5 works"
    From here on, each chapter adds one piece to the same game, in the order the player
    meets it. The chapter says what to do; the *why* lives in the chapter it links to.
    The plan for the whole part is in the [Introduction](../index.md#part-5-your-own-game).

---

## What we are building

![Room plan showing a 320 by 240 room with 20-pixel grid, collision walls, bed, desk, door, spawn at (100, 140), opening trigger covering (80, 100) to (140, 160).](../images/bedroom/preview/bedroom-layout-plan.svg)


A one-screen room called **`room_bedroom`**:

| Piece | Object | Explained in |
|---|---|---|
| The Light World switch | `o_dev_world` with `world` set to `WORLD_TYPE.LIGHT` | [Light World and Dark World](../overworld/light-and-dark-world.md#what-makes-a-room-a-light-world-room) |
| Where the character stands | `o_dev_playermarker` | [Your first room](../overworld/your-first-room.md#step-1-the-two-essential-objects) |
| Walls | `o_block` | [Rooms and collision](../overworld/rooms-and-collision.md#walls) |
| The bed | `o_bedroom_bed`, a child of `o_ow_sign` | [NPCs and dialogue](../overworld/npcs-and-dialogue.md#a-sign) |
| The desk, with a drawing on it | `o_bedroom_desk`, a child of `o_ow_interactable` | [NPCs and dialogue](../overworld/npcs-and-dialogue.md#the-two-families) |
| The door | `o_bedroom_door`, a child of `o_ow_sign` | the same |
| The opening text | `o_trigger` with a memory flag | [Rooms and collision](../overworld/rooms-and-collision.md#triggers) |

The room has no real art yet. The engine has no Light World tileset (its tilesets are
all for the Dark World examples), and its own Light World example room,
`room_ex_light_world`, is built from coloured placeholder squares:
`spr_default_alt_1` to `spr_default_alt_4`, stretched and tinted
(`rooms/room_ex_light_world/room_ex_light_world.yy:21-23` and `:44-48`). We do the same.
Each of those sprites is a 20 × 20 checkered square with its origin at the top-left
corner: `spr_default_alt_1` is purple, `_2` orange, `_3` blue and `_4` green. Drawing
the real furniture can come later without changing any code.

!!! tip "Who is the character?"
    The leader of a new file is `kris`, the first name in `global.party_names`
    (`objects/o_world/Other_2.gml:141-143`), and the engine already has Kris's Light World
    sprites (`spr_kris_down_light` and the others). So for now the character waking up
    is Kris. A character of your own comes later in this part, in
    [A new character](berto-sprites.md).

---

## Step 1 — An empty Light World room

If you made `room_bedroom` in [How the game starts](how-the-game-starts.md#step-0-an-empty-first-room),
check that it matches items 1 to 6 below and add the two layers of item 4; the rest is
already done.

1. In the **Asset Browser**, right-click your rooms folder → **Create → Room**, and name
   it **`room_bedroom`**.
2. In the room's settings, set **Width `320`** and **Height `240`**. That is one screen,
   the same size as `room_ex_light_world`
   (`rooms/room_ex_light_world/room_ex_light_world.yy:68` and `:71`). A bedroom does
   not need to scroll.
3. Set the grid to **20 × 20**.
4. A new room comes with an **`Instances`** layer and a **`Background`** layer. Add two
   more in the layer panel (an Instances layer named `collisions` and an Asset layer
   named `walls`), and drag them so the list reads, **from top to bottom**:

    ```text
    Layer Name     Type         Contents
    ──────────────────────────────────────────────────────────
    collisions     Instances    o_block (invisible walls)
    Instances      Instances    controller, marker, furniture, trigger
    walls          Asset        the placeholder wall
    Background     Background   the floor colour
    ```

    The order is all you set. Do not type a depth for any of these layers: GameMaker
    numbers them by their place in the list, as in the engine's own example room
    (below, *Why the order is enough*). This is the same order as
    [Your first room](../overworld/your-first-room.md#set-up-the-layer-hierarchy), with
    only the layers a small room needs.

5. On the **`Instances`** layer, place **`o_dev_world`** in a corner, at `(0, 0)`. Open
   its **Variable Definitions** in the Inspector and set **`world`** to
   **`WORLD_TYPE.LIGHT`**. This is the only thing that makes the room a Light World room:
   `o_dev_world`'s whole Create event is `world_switch(world)`
   (`objects/o_dev_world/Create_0.gml:1`), and the engine's example sets the same value
   (`rooms/room_ex_light_world/room_ex_light_world.yy:32`).
6. Place **`o_dev_playermarker`** at **`(100, 140)`**. This is where the character
   stands when the room starts.

**Test:** press **Run**, hold ++tab++ + ++r++, and pick `room_bedroom`. Kris stands in an
empty black room in the striped sweater. If Susie and Ralsei came along from the test
zone, that is expected for now (Step 7 deals with it). The Light World changes the
sprites, the pause menu (++c++), the walking speed and the text box on its own;
[Light World and Dark World](../overworld/light-and-dark-world.md#what-changes-in-the-light-world)
lists each change.

!!! note "Why the order of the layers is enough"
    A layer's **depth** decides what is drawn in front: a smaller number is nearer the
    camera. GameMaker gives each layer a depth from its place in the list, unless you
    tick the layer's override and type one. The engine's own Light World room types a
    depth for only one layer, a foreground at `-4000`
    (`rooms/room_ex_light_world/room_ex_light_world.yy:24`); its `Instances`, `assets`
    and `Background` layers are numbered by GameMaker (`:42`, `:49` and `:50`).

    The characters do not use their layer's depth at all. Every step, the engine sets
    each one's depth to **`-2000 - y`**: the party in `objects/o_actor/Step_2.gml:1`,
    NPCs, signs and other depth-sorted objects in `objects/o_ow_depthobj/Step_2.gml:1`.
    So they are always in front of the walls and the floor, whatever numbers those
    layers have, and the one lower on the screen is in front of the other.

    The only layer that needs a typed number is one that must **cover** the party, such
    as treetops or an awning in the foreground: give it a depth below `-2000`, as the
    engine does with `-4000`. None of the rooms in this part needs one.

!!! note "Why the order of the two objects does not matter"
    `o_dev_world` switches the world in its **Create** event. `o_dev_playermarker` creates
    the party in its **Room Start** event (`objects/o_dev_playermarker/Other_4.gml:1-4`).
    GameMaker runs every Create event in the room before any Room Start event, so the
    world is already Light when Kris appears, wherever the two objects sit.

---

## Step 2 — Floor and walls

1. Select the **`Background`** layer and set its **Colour** to a warm floor colour. I
   used a dark brown, `#4A3B2C`.
2. Select the **`walls`** layer and drag **`spr_default_alt_1`** from the Asset Browser
   into the room. Set its position to **`(0, 0)`**, **scale X `16`** and **scale Y `3`**.
   That makes a purple band 320 pixels wide and 60 tall across the top: the back wall.
3. Select the **`collisions`** layer and place four **`o_block`** instances. Each one is
   20 × 20 before scaling, with its origin at the top-left:

    | Wall | Position | scale X | scale Y | Covers |
    |---|---|---|---|---|
    | Back | `(0, 0)` | 16 | 3 | the purple band |
    | Left | `(0, 0)` | 1 | 12 | the left edge |
    | Right | `(300, 0)` | 1 | 12 | the right edge |
    | Bottom | `(0, 220)` | 16 | 1 | the bottom edge |

The edges need walls too. Nothing in the engine keeps the player inside the room: the
camera stops at the room's edge (`scripts/custom/custom.gml:82`), but the player does not.

**Test:** run and go to the room. Walk into every wall. Kris should stop at the purple
band and at the three edges, and slide along them when you push diagonally.

---

## Step 3 — The bed

A bed you can look at is a sign with a different picture. Making it its own object means
the room editor shows it as a blue rectangle, where you can see and stretch it.

1. **Create → Object**, name it **`o_bedroom_bed`**.
2. Set its **Sprite** to **`spr_default_alt_3`** (the blue square) and its **Parent** to
   **`o_ow_sign`**. It needs no events of its own.
3. On the **`Instances`** layer, place it at **`(40, 80)`** with **scale X `2`** and
   **scale Y `3`**: a bed 40 pixels wide and 60 long, against the back wall.
4. Open its **Instance Creation Code**: in the room, double-click the bed you placed and
   press **Creation Code** in the window that opens
   ([where it lives](../getting-started/gamemaker-basics.md#variable-definitions-and-instance-creation-code)).
   It is not in the object editor. Write:

    ```gml
    // room_bedroom, o_bedroom_bed: Instance Creation Code
    text = [
        "* (Your bed.)",
        "* (The blanket is on the floor again.)"
    ]
    ```

5. On the **`collisions`** layer, place one more **`o_block`** at **`(40, 80)`**, scale
   **`2`** × **`3`**, exactly over the bed. The bed already stops Kris by itself (see
   [Drawing the bedroom](drawing-the-bedroom.md#why-nothing-else-had-to-change)), but this
   block keeps the walkable shape the same when the square becomes a drawing.

Why this works, briefly: `o_ow_sign`'s interaction is `dialogue_start(text)`
(`objects/o_ow_sign/Other_10.gml:1`), and an array of strings becomes one page each
(`scripts/dialogue_system/dialogue_system.gml:18-29`). The `{p}{e}` that the
[sign example](../overworld/npcs-and-dialogue.md#a-sign) ends with is optional: the
dialogue box adds `{p}{e}` at the end by itself (`objects/o_ui_dialogue/Create_0.gml:18`).

The bed is drawn because `o_ow_sign` descends from `o_ow_depthobj`, whose Draw event is
`draw_self()` (`objects/o_ow_depthobj/Draw_0.gml:4`). It also sorts itself by its `y`
(`objects/o_ow_depthobj/Step_2.gml:1`), with the same formula the party uses
(`objects/o_actor/Step_2.gml:1`), so whoever stands lower in the room is drawn in
front.

**Test:** walk to the right side of the bed, face it (hold ++left++), and press ++z++.
Two pages of text appear in the Light World box.

!!! warning "Facing matters, standing next to it does not"
    The player scans 2 to 14 pixels **in front** for something to interact with
    (`objects/o_actor/Step_0.gml:98-110`). If nothing happens, check that Kris is facing
    the bed, not just touching it.

---

## Step 4 — Something to examine: the desk

The desk is a little different: the first time, it tells you what is on it; after that,
it remembers. This is the memory pattern from the guide NPC in
[Your first room](../overworld/your-first-room.md#step-4-a-guide-npc-with-memory-and-portrait),
without the cutscene.

1. **Create → Object**, name it **`o_bedroom_desk`**, **Sprite** `spr_default_alt_2`
   (orange), **Parent** **`o_ow_interactable`**.
2. Place it at **`(220, 60)`**, scale **`3`** × **`1`**: a desk 60 pixels wide, against
   the wall.
3. Place an **`o_block`** on the `collisions` layer at the same spot and scale.
4. In the desk's **Instance Creation Code**:

    ```gml
    // room_bedroom, o_bedroom_desk: Instance Creation Code
    interaction_code = function() {
        if memory_get("bedroom", "saw_drawing") {
            dialogue_start("* (The dragon is still waiting for its tail.)")
        }
        else {
            dialogue_start([
                "* (A drawing you started last night.)",
                "* (It is a dragon. Or a dog. It has no tail yet.)"
            ])
            memory_set("bedroom", "saw_drawing", true)
        }
    }
    ```

`o_ow_interactable` runs `interaction_code` when the player interacts
(`objects/o_ow_interactable/Other_10.gml:1`, its User Event 0; see
[User Events in the engine](../reference/user-events.md#things-you-press-z-on)). `memory_get` returns `undefined` for a
flag that was never set (`scripts/memories/memories.gml:8-13`), and `if` treats that as
false, so the first visit takes the `else`. The engine's own chest tests a memory the
same way (`objects/o_ow_chest/Other_4.gml:1`). Memories are part of the save file
(the `MEMORIES` entry, `objects/o_world/Other_2.gml:123-126`), so once the player saves,
the desk remembers across sessions too.

**Test:** face the desk from below (hold ++up++) and press ++z++ twice. The first time
you get two pages about the drawing; the second time, one line.

---

## Step 5 — The door

The door leads to the living room, which we build in [Leaving home](leaving-home.md). For now it is in the
wall, it says where it goes, and it does not open.

1. **Create → Object**, name it **`o_bedroom_door`**, **Sprite** `spr_default_alt_4`
   (green), **Parent** **`o_ow_sign`**.
2. Place it at **`(140, 20)`**, scale **`2`** × **`2`**: 40 × 40, inside the purple
   band, with its bottom edge on the line where the floor starts. The back wall's
   `o_block` already covers it, so it needs no block of its own.
3. **Instance Creation Code**:

    ```gml
    // room_bedroom, o_bedroom_door: Instance Creation Code
    text = "* (The door to the living room. Grandma is up already.)"
    ```

The door is drawn in front of the wall because it sets its own depth near −2000
(`objects/o_ow_depthobj/Step_2.gml:1`), in front of the `walls` layer, whatever number
GameMaker gave that layer: smaller depth draws on top.

**Test:** walk up to the door until the wall stops you, keep facing up, and press ++z++.
The wall's block stops Kris right at the door's bottom edge, which is within the
2-to-14-pixel scan, so the text shows.

!!! note "Later"
    [Leaving home](leaving-home.md) turns this door into a real exit with `o_trigger_warp`, the same object
    as in [Your first room](../overworld/your-first-room.md#option-b-doorway-with-opening-closing-sound-effects).
    Nothing you write here is thrown away except the door's text.

---

## Step 6 — The opening text

When the game reaches the bedroom for the first time, the character should wake up with
a line of text before the player can move. In this engine, "something happens when the
player is standing here" is an `o_trigger`, and the player starts standing on the
marker. So a trigger over the marker runs as soon as the room begins.

1. On the **`Instances`** layer, place an **`o_trigger`** at **`(80, 100)`**, scale
   **`3`** × **`3`**. It covers the area from `(80, 100)` to `(140, 160)`, with the
   marker at `(100, 140)` inside it.
2. In its **Instance Creation Code**:

    ```gml
    // room_bedroom, o_trigger: Instance Creation Code
    trigger_code = function() {
        if memory_get("bedroom", "woke_up")
            return

        memory_set("bedroom", "woke_up", true)

        cutscene_create()
        cutscene_player_canmove(false)
        cutscene_sleep(30)
        cutscene_dialogue([
            "* (You wake up.)",
            "* (It's Saturday. No school today.)"
        ])
        cutscene_player_canmove(true)
        cutscene_play()
    }
    ```

How it behaves, with the reasons:

- **It waits until the player could move.** A trigger fires only when the leader passes
  `_checkmove()` (`objects/o_trigger/Step_0.gml:4`), and a freshly created actor fails it
  for its first 4 frames (`spawn_buffer = 4`, `objects/o_actor/Create_0.gml:188`). So the
  text never starts before Kris exists.
- **One second of quiet first.** `cutscene_sleep(30)` is 30 frames, which lets the screen
  finish fading in from the naming screen (`fader_fade(1, 0, 15)`,
  `objects/o_ui_naming/Alarm_0.gml:8`). `cutscene_player_canmove(false)` keeps Kris still
  during that second (`scripts/cutscene_events/cutscene_events.gml:184-196`).
- **Only once.** The trigger already fires only once per visit (it sets `triggered` and
  nothing resets it, see [Triggers](../overworld/rooms-and-collision.md#2-o_trigger-fires-once)).
  The memory flag makes it once per playthrough state (and it is preserved when that state is saved): when Kris comes back from the living room
  in [Leaving home](leaving-home.md), the room is created again, the trigger is new, and only the flag
  stops it.
- **I set the flag first,** before queuing the cutscene, so nothing can make it run twice.

**Test:** run, go to `room_bedroom` with ++tab++ + ++r++. After a second, the two lines
appear and Kris cannot move until they close. Walk off the trigger and back on: nothing
happens. Go to another room and come back: still nothing.

!!! tip "Seeing the opening text again"
    The flag lives in `global.memories`, which is replaced with the saved one, or with
    the defaults, when a file is loaded (`scripts/save/save.gml:142-158`). Closing the
    game and running it again resets it, as long as you never saved. So does naming a
    new file, which loads the defaults (`objects/o_ui_naming/Alarm_0.gml:3`).

---

## Step 7 — Wake up alone

Through the menus, a new file starts with the default party, Kris, Susie and Ralsei
(`objects/o_world/Other_2.gml:141-143`). Nobody should be standing in the bedroom with
Kris at seven in the morning.

The fix belongs to the chapter, not to the room. [How the game starts](how-the-game-starts.md#step-2-register-your-chapter)
registered the chapter with `chapter_option`, and its eleventh argument,
`_set_defaults_method`, is a function that runs when the player chooses the chapter, just
before the saves are read (`scripts/chapter_select/chapter_select.gml:14` and `:43`).
Whatever it sets as a default is what a new file gets.

Open **`o_world`** and its **Game Start** event, and find the `global.registered_chapters`
block from How the game starts, just above the last line. Replace that whole block with
this one: it is the same chapter, with three arguments added at the end. Keep only one
block, and leave the last line, `room_goto(room_chapter_select)`, where it is.

```gml
// objects/o_world/Other_2.gml (o_world, Game Start): replaces the block from How the game starts
global.registered_chapters = [
    new chapter_option(
        "Beyond the Door",             // title in the list
        spr_ui_chs_ch1,                // icon
        snd_ui_scary,                  // sound when chosen
        1,                             // chapter number
        room_bedroom,                  // where a new file starts
        o_intro_door,                  // intro on the first run
        o_intro_none,                  // intro while there are saves
        o_intro_none,                  // intro otherwise
        SAVE_SELECT_THEME.GREAT_DOOR,  // save select theme (the default)
        SAVE_SELECT_THEME.FOUNTAIN,    // theme once completed (the default)
        function() {                   // <-- new: defaults for a new file
            save_entry_set_default("PARTY_NAMES", ["kris"])
        }
    ),
    -1,
    -1,
]
```

The two `SAVE_SELECT_THEME` lines only repeat the defaults
(`scripts/chapter_select/chapter_select.gml:14`); they are there because the function is
the argument after them. `save_entry_set_default` changes the default of a save entry by
name (`scripts/save_entries/save_entries.gml:34`). The entry for the party is
`PARTY_NAMES`, and loading it sets `global.party_names` (`objects/o_world/Other_2.gml:157-160`).
When the player confirms a name, the new file is loaded from the defaults
(`objects/o_ui_naming/Alarm_0.gml:3`), and `o_dev_playermarker` then creates the leader
and one follower for each other name in the list (`objects/o_dev_playermarker/Other_4.gml:1-4`).
With only `"kris"` in the list, there are no followers.

This only changes **new** files. The console's room select keeps whatever party you
already have, so testing with ++tab++ + ++r++ still brings Susie and Ralsei along unless
you remove them with ++tab++ + ++p++.

**Test, the whole way:** restart and choose **Yes** in the chapter select, watch the title card if this is a first launch, pick an empty file, type a name and confirm. The screen
fades in on the bedroom, Kris is alone, and after a second: *"(You wake up.)"*.

---

## Testing checklist

- [ ] The game goes from the chapter select to the bedroom, through the title and the name.
- [ ] Kris is alone, in Light World sprites, and ++c++ opens the small Light World menu.
- [ ] The opening text plays once, a second after the room appears, and never again.
- [ ] Kris cannot leave the room or walk through the bed and the desk.
- [ ] The bed shows two pages of text.
- [ ] The desk shows the drawing the first time and the short line after that.
- [ ] The door shows its text and does not open.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| Kris is in the Dark World outfit and ++c++ opens the big menu | `o_dev_world`'s `world` is still `WORLD_TYPE.DARK` (Step 1) |
| Kris walks out of the room | One of the four edge blocks is missing, or it is on a layer other than an instance layer |
| Nothing happens at the bed or the desk | Kris is not facing it, or the object has no sprite (an interactable with no sprite has nothing to collide with) |
| The furniture is there, but ++z++ does nothing | The object's **Parent** is not `o_ow_sign` or `o_ow_interactable`, so the player's scan never looks for it |
| The opening text never shows | The flag was already set in this session (see the tip in Step 6), or the trigger does not cover the marker |
| The opening text shows every time you enter | `memory_set` is missing, or the two `memory_get` / `memory_set` names do not match exactly |
| After naming, Susie and Ralsei are still there | The `function() { ... }` is not the eleventh value inside `chapter_option(...)`, or you loaded an old file instead of naming a new one |

I traced every step above through the engine's source and its Light World example, but I
have not built this exact room in GameMaker. Positions are given in pixels from the
top-left of the room; if your room editor shows them differently, or something on screen
does not match, treat it as a bug in this chapter and please tell me.

---

## Left for later

- **Real furniture.** Replacing the coloured squares with drawn sprites is the
  [next chapter](drawing-the-bedroom.md).
- **Music.** The engine's Light World example places `o_dev_music` and `o_dev_ambiance`
  (`rooms/room_ex_light_world/room_ex_light_world.yy:34-35`); music of our own comes in
  [A save point and music of your own](save-and-music.md).
- **A save point.** The same example room has one, `o_ow_save`
  (`rooms/room_ex_light_world/room_ex_light_world.yy:36-38`). It gets its own chapter,
  [A save point and music of your own](save-and-music.md).
- **Kris in bed.** The opening could start with Kris lying in bed and getting up. That
  needs a sprite of the character lying down, and a cutscene that swaps it, like the
  engine's couch test does with sitting sprites (`objects/o_ow_test_couch/Create_0.gml:86-97`).

## Next

[Drawing the bedroom](drawing-the-bedroom.md): the bed, the desk, the door, the wall and
the floor, drawn by you, in place of the coloured squares. After that, [Leaving home](leaving-home.md)
turns the door into a real exit.
