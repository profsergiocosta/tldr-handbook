# Leaving home

!!! info "Before you begin"
    The game starts in the bedroom with Kris alone. Keep `room_bedroom` and the bedroom door object; download the living-room art.

The bedroom door has been a sign until now: you can read it, but it does not open.
In this chapter it opens. Behind it is the **living room**, where Grandma sits in her
armchair, knitting, and has a small job for the character before the day can begin.

By the end, the character can walk out of the bedroom, talk to Grandma, try the front
door before and after that talk, and walk back to the bedroom, which still remembers
everything that happened there.

You already know rooms, walls, signs and memory flags from
[The bedroom](the-bedroom.md). Here you will learn two new things: a door that works **both ways**, and a character who
**moves her mouth** while she talks.

---

## What we are building

A second one-screen room, **`room_living_room`**, and a way between it and the bedroom:

| Piece | Object | Explained in |
|---|---|---|
| The Light World switch | `o_dev_world` with `world` set to `WORLD_TYPE.LIGHT` | [The bedroom](the-bedroom.md#step-1-an-empty-light-world-room) |
| Where the party is created | `o_dev_playermarker` | [The sanctuary](../overworld/your-first-room.md#step-1-the-two-essential-objects) |
| Walls | `o_block` | [The bedroom](the-bedroom.md#step-2-floor-and-walls) |
| Bedroom → living room, and back | `o_trigger_warp` in each room | [The sanctuary](../overworld/your-first-room.md#option-b-doorway-with-opening-closing-sound-effects) |
| Where the party arrives | `o_dev_marker_land` in each room | [The sanctuary](../overworld/your-first-room.md#setting-up-the-destination-landing-marker-o_dev_marker_land) |
| The couch | `o_living_couch`, a child of `o_ow_sign` | [The bedroom](the-bedroom.md#step-3-the-bed) |
| Grandma | `o_living_grandma`, a child of `o_ow_npc` | [NPCs and dialogue](../overworld/npcs-and-dialogue.md#an-npc) |
| The front door | `o_living_front_door`, a child of `o_ow_interactable` | [The bedroom](the-bedroom.md#step-4-something-to-examine-the-desk) |

The bedroom from the last two chapters is not rebuilt, only given a real exit (Step 2)
and a place to come back to (Step 3).

### Example drawings

As in [Drawing the bedroom](drawing-the-bedroom.md#example-drawings), I made one
example of each new piece. This is the living room with all of them in place, enlarged
three times:

![The living room: green wallpaper with a family picture and a round clock, the
bedroom door on the left, a blue front door on the right, a red couch in the middle,
and Grandma knitting in a green armchair, over a terracotta tile floor](../images/living-room/preview/room_living_room_x3.png)

The bedroom door on the left is the same `spr_bedroom_door` from the last chapter: it
is the same door, seen from the other side. The new files, at their real size and ready
to **Import** in the sprite editor, are
[`spr_living_wall.png`](../images/living-room/spr_living_wall.png) (320 × 60),
[`spr_living_floor.png`](../images/living-room/spr_living_floor.png) (20 × 20),
[`spr_living_couch.png`](../images/living-room/spr_living_couch.png) (80 × 30),
[`spr_living_front_door.png`](../images/living-room/spr_living_front_door.png) (40 × 40)
and Grandma, two frames, as
[`spr_grandma_strip2.png`](../images/living-room/spr_grandma_strip2.png) (Step 5 says
how to import her). They are original drawings for this book, not taken from DELTARUNE.

[Download the five living-room sprites (.zip)](../downloads/leaving-home.zip){ .md-button }

!!! tip "No drawings yet? Use squares"
    Every step works with the coloured placeholder squares from
    [The bedroom](the-bedroom.md#what-we-are-building), stretched to the same size:
    `spr_default_alt_1` for the wall, `_3` for the couch, `_4` for the front door, and
    `_2` for Grandma. Draw the real ones later, as in
    [Drawing the bedroom](drawing-the-bedroom.md). Grandma is the one exception
    worth drawing early: her talking animation (Step 5) needs a sprite with two frames.

---

## How a door moves the party

Before placing anything, it helps to know what happens in the half second after the
player walks into a door, because it explains why both rooms need the objects they need.

1. **The player touches the `o_trigger_warp`.** It plays its `enter_sound`, fades the
   screen to black in 7 frames, stops the player, and sets an alarm for 8 frames later
   (`objects/o_trigger_warp/Other_10.gml:4-13`).
2. **The room changes.** The alarm calls `room_goto(target_room)` and plays the
   `exit_sound` (`objects/o_trigger_warp/Alarm_0.gml:1-3`).
3. **The new room creates a new party.** The characters are not carried over: actors
   are not persistent objects (`objects/o_actor/o_actor.yy:28`), so they disappear
   with the old room. The new room's **`o_dev_playermarker`** creates them again in its
   Room Start event, where the marker stands
   (`objects/o_dev_playermarker/Other_4.gml:1-4`).
4. **Two frames later, the party moves to the landing marker.** The warp calls
   `party_leader_warp(MARKER_LAND, target_marker, ...)`
   (`objects/o_trigger_warp/Alarm_0.gml:5-6`), which looks for an `o_dev_marker_land`
   whose `m_id` equals `target_marker` (`scripts/markers/markers.gml:5-12`) and moves
   the leader and the followers onto it
   (`scripts/party_scripts/party_scripts.gml:67-88`). Then the screen fades back in
   (`objects/o_trigger_warp/Alarm_0.gml:18-20`).

So every room you can walk **into** needs one **`o_dev_playermarker`**
(or there is nobody to move) and an **`o_dev_marker_land`** for each distinct
arrival point, with a unique `m_id` among its landing markers (or the party stays
wherever the player marker is if the requested marker is missing). A room with
two doors can have two landing markers, such as `0` and `1`; incoming warps choose
between them with `target_marker`. See the
[two-door diagram in The first fight](the-first-fight.md#step-1-the-third-cave-and-the-way-in).
The engine's own `room_test_main` has both: one player marker and two landing markers
(`rooms/room_test_main/room_test_main.yy:51`, `:81` and `:84`).

---

## Step 1 — The living room, empty

This is [The bedroom, Steps 1 and 2](the-bedroom.md#step-1-an-empty-light-world-room)
again, with a new name and new pictures.

!!! tip "A shortcut: duplicate the bedroom"
    Instead of items 1 to 4 and 8 below, you can copy the room: in the **Asset Browser**,
    right-click **`room_bedroom`** → **Duplicate**, and rename the copy
    **`room_living_room`**. The copy has the same size, grid, four layers in the same
    order, `o_dev_world`, player marker and four `o_block` walls. Then check four things
    before you go on:

    1. **Delete what belongs only to the bedroom:** the bed, desk, door and opening-text `o_trigger`. Delete the extra bed and desk collision blocks too, keeping only the four perimeter `o_block` instances. If you duplicate a later version of the bedroom, also remove any copied warp or landing marker. Their **Instance Creation Code** is copied with them.
    2. **Change the pictures:** the wall on `walls` and the floor on `Background`
       (items 6 and 7).
    3. **Move the player marker** to `(60, 100)` (item 4).
    4. **Check `o_dev_world`:** `WORLD_TYPE.LIGHT` is right for the living room. When you
       copy a house room for a Dark World room later, set it back to `WORLD_TYPE.DARK`.

    The rest of the steps are the same either way. The duplicate saves typing, not
    understanding: if something behaves oddly in the copy, it is almost always an
    instance that came along with its old code.

1. **Create → Room**, name it **`room_living_room`**. **Width `320`**, **Height `240`**,
   grid **20 × 20**.
2. Add the same four layers, in [the same order as the bedroom](the-bedroom.md#step-1-an-empty-light-world-room), from top to bottom: `collisions`,
   `Instances`, `walls`, `Background`. Only the order matters; leave their depths as
   GameMaker sets them.
3. On **`Instances`**, place **`o_dev_world`** at `(0, 0)` with **`world`** set to
   **`WORLD_TYPE.LIGHT`**.
4. On **`Instances`**, place **`o_dev_playermarker`** at **`(60, 100)`**.
5. Import the example sprites (or draw your own) as **`spr_living_wall`** and
   **`spr_living_floor`**, origin at the top-left, as in
   [Drawing the bedroom, Step 1](drawing-the-bedroom.md#step-1-draw-the-bed).
6. On **`walls`**, drag in **`spr_living_wall`** at **`(0, 0)`**. Then drag in
   **`spr_bedroom_door`** at **`(40, 20)`**: the door back to the bedroom is only a
   picture here, so it does not need an object.
7. Select **`Background`**, set its **Sprite** to `spr_living_floor`, tick
   **Horizontal Tile** and **Vertical Tile**, and leave its **Colour** white
   ([Drawing the bedroom, Step 4](drawing-the-bedroom.md#the-floor) says why).
8. On **`collisions`**, place four new `o_block` instances, exactly as in
   [the bedroom, Step 2](the-bedroom.md#step-2-floor-and-walls). Each room needs walls of its own: the bedroom's blocks belong to the
   bedroom, and without these Kris walks out through the wall. The same four: back
   `(0, 0)` scaled 16 × 3, left `(0, 0)` 1 × 12, right `(300, 0)` 1 × 12, bottom
   `(0, 220)` 16 × 1.

**Test:** run, ++tab++ + ++r++, pick `room_living_room`. Kris stands below the bedroom
door, in Light World sprites, and cannot leave the room. The room select puts the party
on the player marker; that is why the marker is where the bedroom door leads (Step 2).

---

## Step 2 — The bedroom door becomes an exit

Open **`room_bedroom`**.

1. On its **`Instances`** layer, place an **`o_trigger_warp`** at **`(140, 60)`**,
   scale **`2`** × **`1`**. That is a strip 40 pixels wide and 20 tall, right under the
   door, on the first row of floor.
2. In its **Variables** panel (the object defines these five,
   `objects/o_trigger_warp/o_trigger_warp.yy:34-50`), set:

    | Variable | Value |
    |---|---|
    | `target_room` | `room_living_room` |
    | `target_marker` | `0` |
    | `enter_sound` | `snd_dooropen` |
    | `exit_sound` | `snd_doorclose` |
    | `exit_direction` | `DIR.DOWN` |

3. Open **`room_living_room`** and, on **`Instances`**, place an **`o_dev_marker_land`**
   at **`(60, 100)`**, below the bedroom door picture: the middle of that door (`40 + 20`)
   and two tiles below its bottom edge (`60 + 40`). Its **`m_id`** is already
   `0`, which is what the warp asks for
   (`objects/o_dev_marker/o_dev_marker.yy:30`), so there is nothing to change.

The warp is invisible in the game (`objects/o_trigger_warp/o_trigger_warp.yy:60`);
in the room editor it shows as a square so you can place it.

!!! tip "If your door is not where the book's is"
    The numbers above are for a door at `(140, 20)`, 40 × 40. What matters is where the
    warp and the marker are **next to the door**, so work them out from your own door:

    | | x | y | Scale |
    |---|---|---|---|
    | `o_trigger_warp` | the door's left edge | the door's bottom edge (where the floor starts) | X = door width ÷ 20, Y = `1` |
    | `o_dev_marker_land` (in the other room) | the middle of that room's door | that door's bottom edge + `40` | — |

    So the warp is the row of floor right under the door, exactly as wide as the door and
    one tile tall, and Kris walks into it by walking up into the door. The marker is
    where Kris's feet land: centred under the door and two tiles below its edge, outside
    the warp (the warning in Step 3 says why that matters). For the book's bedroom door,
    the left edge is `140`, the bottom edge `20 + 40 = 60` and the width 40: warp at
    `(140, 60)`, scale 2 × 1; the marker under the living room's door picture, left edge
    `40`, comes out at `(60, 100)`.

    A warp that is too high sits inside the back wall's `o_block`, where Kris can never
    reach it; one that is too low or to the side fires when Kris walks past the door.

    **Coordinates in the Inspector:** a warp uses the Top Left origin of its 20 × 20 sprite; a landing marker uses its centre (10, 10). The player marker uses its character's feet. Set the instance X and Y and scales numerically instead of guessing from the picture. Later cave coordinates such as `250` and `50` are not multiples of the 20-pixel grid; temporarily disable snapping or enter them directly.

![Zoom of the bedroom doorway: warp top-left at (140,60), 40 by 20 pixels ending at y79. The return landing marker is at (160,100), with Kris’s feet mask entirely outside the trigger.](../images/living-room/preview/doorway-warp-coordinates.svg)

This zoom shows the bedroom after both directions are configured (Step 3 adds the return marker). The warp here leaves the bedroom; the marker here is for warps **entering** it.

**Test:** go to `room_bedroom` with ++tab++ + ++r++ and walk up into the door. The door
opens with a sound, the screen goes black, the door closes, and Kris is in the living
room, below the bedroom door, facing down.

!!! note "What about the door's text?"
    `o_bedroom_door` still has the text from [The bedroom, Step 5](the-bedroom.md#step-5-the-door),
    but the player can no longer read it: to face the door closely enough to press
    ++z++, Kris has to stand on the warp, and the warp fires first. You can leave the
    text or delete the line; it changes nothing. The door object stays, because it is
    what draws the door.

---

## Step 3 — The way back

![room_bedroom: warp (140, 60), land (160, 100); room_living_room: warp (40, 60), land (60, 100). Both warps target the opposite room and marker 0.](../images/living-room/preview/bedroom-living-warps.svg)


The same thing, in the other direction.

1. In **`room_living_room`**, on **`Instances`**, place an **`o_trigger_warp`** at
   **`(40, 60)`**, scale **`2`** × **`1`**, under the bedroom door picture (or by
   [the rule in Step 2](#step-2-the-bedroom-door-becomes-an-exit), if your picture is
   elsewhere). Variables:
   `target_room` **`room_bedroom`**, `target_marker` **`0`**, the same two sounds, and
   `exit_direction` **`DIR.DOWN`**.
2. In **`room_bedroom`**, place an **`o_dev_marker_land`** at **`(160, 100)`**, below
   the bedroom door, `m_id` `0`: the middle of the door (`140 + 20`) and two tiles below
   its bottom edge (`60 + 40`).

!!! warning "Do not skip item 2: the bedroom needs its own landing marker"
    `o_dev_marker_land` is an engine object, and it is **not** the `o_dev_playermarker`
    the bedroom already has. The player marker is where the party appears when the room
    starts; the landing marker is where a warp moves it, two frames later
    (`objects/o_trigger_warp/Alarm_0.gml:5-6`). The warp looks for a landing marker with
    its `target_marker` number in the new room, and if it finds none, it moves nobody
    (`scripts/party_scripts/party_scripts.gml:71-78`). So without this marker, Kris comes
    back from the living room standing on the bedroom's player marker, by the bed,
    instead of at the door. The bedroom's instance list should now hold both objects.

Each room has its own marker `0`, and that is fine: `marker_get` only looks in the room
the party has just arrived in, since the other room's objects no longer exist.

!!! warning "Land outside the door, not on it"
    If the landing marker is inside the warp, the party arrives, touches the warp, and
    is sent straight back, forever. Kris's collision box is the **feet only**: 15 pixels
    wide and 8 tall, ending one pixel above the point where Kris stands
    (`sprites/spr_kris_down/spr_kris_down.yy:5-8` and `:92-93`, the mask that
    `o_actor_kris` uses, `objects/o_actor_kris/o_actor_kris.yy:39-41`). Both warps reach
    down to `y` 79, so a marker at `y` 100 keeps the feet, from 92 to 99, clear of them.
    A warp also fires only once the player could move (`objects/o_trigger/Step_0.gml:4`),
    and a new actor waits 4 frames before it can (`objects/o_actor/Create_0.gml:188`), but
    the party is moved to the marker after only 2. Do not count on that gap: keep the
    marker outside.

**Test, both ways:** start in the bedroom, walk out, walk around the living room, walk
back in through the same door. Kris appears below the bedroom door, facing down. If Kris
appears where the bedroom starts (on the player marker, by the bed) and not at the door,
the bedroom has no `o_dev_marker_land`, or its `m_id` is not the warp's `target_marker`
(both `0` here). The opening text from [The bedroom, Step 6](the-bedroom.md#step-6-the-opening-text) does
**not** play again: when the bedroom is created again, its trigger is new, but the
memory flag `bedroom/woke_up` is still set. The desk still remembers the drawing too.

---

**Check the bedroom after Step 3.** The new warp and landing marker are not replacements for the original player marker or opening-text trigger.

![Full bedroom plan with grid, all furniture, original player marker at (100,140), opening trigger, warp (140,60), and landing marker 0 at (160,100).](../images/bedroom/preview/bedroom-warp-layout.svg)

## Step 4 — The couch

The couch is the bed from [The bedroom, Step 3](the-bedroom.md#step-3-the-bed) with
another picture and other words.

1. Import **`spr_living_couch`** (80 × 30, origin top-left).
2. **Create → Object**, **`o_living_couch`**, **Sprite** `spr_living_couch`, **Parent**
   **`o_ow_sign`**.
3. Place it on **`Instances`** at **`(110, 120)`**.
4. **Instance Creation Code**:

    ```gml
    // room_living_room, o_living_couch: Instance Creation Code
    text = [
        "* (The couch.)",
        "* (Someone left a cushion with a sun on it.)"
    ]
    ```

It needs no `o_block` of its own: a sign is already a wall
([Drawing the bedroom](drawing-the-bedroom.md#why-nothing-else-had-to-change) traces
why).

**Test:** face the couch from any side and press ++z++. Walk behind it: Kris is drawn
behind the backrest, and in front of it when lower in the room.

---

## Step 5 — Grandma

Grandma is an **`o_ow_npc`**. It is an `o_ow_interactable`
(`objects/o_ow_npc/o_ow_npc.yy:15-17`), so she works like the desk, with one thing
more: while text is being typed for her, she plays her sprite's frames, and when the text
stops, she goes back to frame 0 (`objects/o_ow_npc/Step_0.gml:1-9`). With a sprite whose
frame 0 has the mouth closed and frame 1 has it open, that is a character talking.

The engine has one example of this, the test NPC: an `o_ow_npc` with a two-frame
sprite, `spr_ow_test_npc`, that says one line (`objects/o_ow_test_npc/Create_0.gml:1-6`).
Grandma follows it.

### Her sprite

1. **Create → Sprite**, name it **`spr_grandma`**, canvas **32 × 40**.
2. **Import** [`spr_grandma_strip2.png`](../images/living-room/spr_grandma_strip2.png).
   The `_strip2` at the end of the file name tells GameMaker the picture is two frames
   side by side, so it cuts it into two 32 × 40 frames. If your version asks instead,
   choose **Import Strip Image** with **2** frames, each 32 × 40. You can also draw the
   two frames yourself; only the mouth needs to change:

    ![Grandma's two frames, enlarged eight times: mouth closed and mouth open](../images/living-room/preview/spr_grandma_x8.png)

3. Set the **Origin** to **`16, 39`**, the middle of the bottom row (the **Bottom Centre** preset, then one pixel up if it shows `40`). A character the
   player walks around needs its origin at the feet, so that sorting by `y` puts it in
   front of or behind the player correctly
   ([A new character](berto-sprites.md), later in this part, explains it for the party). The test
   NPC's origin is near its bottom too (`sprites/spr_ow_test_npc/spr_ow_test_npc.yy:80-81`).
4. Set the **Collision Mask** to **Manual** and draw it over the **lower half** only, the
   armchair's seat and legs (about rows 20 to 39). The test NPC does the same: its mask
   covers only its lower part (`sprites/spr_ow_test_npc/spr_ow_test_npc.yy:4-8`). With the
   whole sprite as the mask, Kris would stop at the top of Grandma's hair when walking
   behind her.
5. Set the sprite's speed to about **6** frames per second, like the test NPC's
   (`sprites/spr_ow_test_npc/spr_ow_test_npc.yy:63`). At the default speed, her mouth
   flaps too fast.

This is how it looks while she talks:

![Grandma talking, the two frames alternating](../images/living-room/preview/spr_grandma_talking_x8.gif)

### Her object

1. **Create → Object**, **`o_living_grandma`**, **Sprite** `spr_grandma`, **Parent**
   **`o_ow_npc`**.
2. Place it on **`Instances`** at **`(240, 190)`**. With the origin at the bottom, that is
   where the armchair touches the floor.
3. **Instance Creation Code**, on the Grandma you just placed: double-click her in the
   room and press **Creation Code**. It does not go in the object's events.

    ```gml
    // room_living_room, o_living_grandma: Instance Creation Code
    link_id = 1

    interaction_code = function() {
        cutscene_create()

        if memory_get("house", "got_key") {
            cutscene_dialogue("{link(1)}* The bakery closes at noon, dear.")
        }
        else {
            cutscene_dialogue([
                "{link(1)}* Good morning, sleepyhead!",
                "* Could you buy bread at the bakery for me?",
                "* Here is the house key. Don't lose it."
            ])
            cutscene_func(memory_set, ["house", "got_key", true])
        }

        cutscene_play()
    }
    ```

!!! danger "Give `o_living_grandma` no Create or Step event of her own"
    Her parent, `o_ow_npc`, creates the variable `talking` in its **Create** event
    (`objects/o_ow_npc/Create_0.gml:2`) and reads it in its **Step** event
    (`objects/o_ow_npc/Step_0.gml:1`). An event that the child has with the same name
    **replaces** the parent's. So if `o_living_grandma` has a Create event of her own,
    even an empty one, `talking` is never created and the game stops with an error that
    says `talking` was not set before reading it. Delete that event, or, if you really
    need one, make **`event_inherited()`** its first line
    ([Parent and `event_inherited()`](../getting-started/gamemaker-basics.md#parent-and-event_inherited)).
    The child's event list also shows the events it inherits; opening one of those opens
    the parent's code, so leave them alone.

How the pieces fit:

- **`link_id = 1` and `{link(1)}`** connect the text to Grandma. The `link` tag looks
  for an `o_ow_npc` whose `link_id` is 1 and adds it to the text's list of talkers
  (`objects/o_text_typer/Other_10.gml:182-198`). While the text is being typed, every
  talker's `talking` is set to `true`, and while it waits for ++z++, to `false`
  (`objects/o_text_typer/Other_15.gml:132` and `:145`, through
  `objects/o_text_typer/Create_0.gml:204-208`). That is the switch her Step event reads.
  `o_ow_npc` starts with `link_id` undefined (`objects/o_ow_npc/Create_0.gml:3`), which
  is why you set it.
- **The tag is needed once**, at the start. The three lines become one text with page
  breaks in between (`scripts/dialogue_system/dialogue_system.gml:18-29`), typed by one
  typer, and clearing the box for the next page does not forget the link
  (`objects/o_text_typer/Other_12.gml:22` only stops the talking).
- **The memory is set after she speaks.** `cutscene_func` puts `memory_set` in the
  cutscene's list, after the dialogue, as in the guide NPC of
  [The sanctuary](../overworld/npcs-and-dialogue.md#step-4-a-guide-npc-with-memory-and-portrait).
  The key is handed over at the end of the talk, so that is when the flag goes up.
  The flag has a new category, `house`, because it belongs to the whole house, not to
  the bedroom.

**Test:** walk up to Grandma, face her, press ++z++. She moves her mouth while each line
types and stops while it waits for you. Talk again: one short line. Walk behind her:
Kris passes behind her head and stops at the armchair.

!!! tip "Two people talking — choosing a link ID"
    `link_id` is a number you choose for a placed NPC. It is **not** the GameMaker
    instance ID, nor does it have to be unique throughout the game. By default,
    the text typer searches the active instances of `o_ow_npc` (including its
    children) for a matching `link_id`. Give each linked NPC in the same room
    a different number; you can reuse those numbers in other rooms. If you
    ever use persistent NPCs, make sure their IDs do not conflict with other
    active NPCs.

    For example, in the living room Grandma could have `link_id = 1` and
    a second NPC could have `link_id = 2`. In another room, a merchant and
    a guard could use 1 and 2 again. The numbers also do not need to be
    consecutive. A stationary NPC that needs no linked talking animation
    can leave `link_id` undefined.

    Suppose you had two NPCs in one room, with IDs 1 and 2. Here is a dialogue
    that alternates between their animations (illustration only; no new NPC
    is needed for Grandma's current exercise):

    ```gml
    cutscene_dialogue([
        "{link(1)}* Good morning!",
        "{unlink(1)}{link(2)}* Hello!",
        "{unlink(2)}{link(1)}* How are you?"
    ])
    ```

    The first box links NPC 1. When the player advances, the second box
    unlinks NPC 1 and links NPC 2; the third switches back. Without the
    `unlink`, both NPCs can animate together. The link persists between boxes
    in this dialogue, but the typer stops the animation while waiting for the
    player (`objects/o_text_typer/Other_10.gml:182-213`).

    The `{char(...)}` tag is different: it selects the portrait and voice of a
    party character, not the NPC on the map. See
    [Making Berto a party member](berto-party-member.md#step-5-a-face-and-a-voice),
    later in this part.

---

## Step 6 — A front door that knows about Grandma

The key is represented by a memory flag here, not by an inventory item. The front door is the first object that changes because of **another** object: it
reads the flag that Grandma sets. Nothing new is needed for that, since memory flags
belong to the save file and not to any one object.

1. Import **`spr_living_front_door`** (40 × 40, origin top-left).
2. **Create → Object**, **`o_living_front_door`**, **Sprite** `spr_living_front_door`,
   **Parent** **`o_ow_interactable`**.
3. Place it on **`Instances`** at **`(260, 20)`**, inside the back wall like the bedroom
   door was. The back wall's `o_block` covers it already.
4. **Instance Creation Code**:

    ```gml
    // room_living_room, o_living_front_door: Instance Creation Code
    interaction_code = function() {
        if memory_get("house", "got_key") {
            dialogue_start("* (You have the key. The bakery is at the end of the street.)")
        }
        else {
            dialogue_start("* (Locked. Grandma keeps the key.)")
        }
    }
    ```

The test for a flag that was never set is the same as the desk's: `memory_get` returns
`undefined` (`scripts/memories/memories.gml:8-9`), and `if` treats it as false.

**Test:** before talking to Grandma, the door is locked. Talk to her, try the door
again: you have the key. Go to the bedroom and back: the door still knows.

!!! note "In the next chapter"
    The front door does not open yet. The next chapter,
    [The fall to the Dark World](the-fall.md), makes it the way out of the house, and
    only once Grandma has given the key.

---

**Check the living room in the Room Editor.** P and L0 are two instances, placed at the same coordinates. The front door at the right is an interactable object, not a warp trigger.

![Living room plan: return warp at (40,60), player and landing marker 0 at (60,100), couch, Grandma, and interactive front door.](../images/living-room/preview/living-room-layout-plan.svg)

## Testing checklist

- [ ] Walking into the bedroom door goes to the living room, with the door sounds and a fade.
- [ ] Walking into the bedroom door from the living room goes back, below the door, facing down.
- [ ] Going back and forth never sends Kris bouncing between the rooms.
- [ ] The opening text does not play again when coming back to the bedroom.
- [ ] Kris cannot leave the living room or walk through the couch or Grandma's armchair.
- [ ] Grandma moves her mouth while her text types, and stops when it waits for ++z++.
- [ ] Grandma gives the key once, then says only the short line.
- [ ] The front door says "Locked" before the talk and "You have the key" after it.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The screen goes black and Kris appears where the room starts (on its player marker), not at the door | The new room's `o_dev_marker_land` is missing (it is a separate object from `o_dev_playermarker`), or its `m_id` is not the warp's `target_marker` |
| The screen goes black and nobody appears | The new room has no `o_dev_playermarker` (see *How a door moves the party*) |
| Kris is sent back and forth between the rooms without stopping | A landing marker is inside a warp; move it down (Step 3) |
| Nothing happens at the door | The warp is not under the door, or not on an instance layer, or it is too thin for Kris's feet to reach |
| The new room is in Dark World sprites | `room_living_room`'s `o_dev_world` is missing or set to `WORLD_TYPE.DARK` |
| The game stops with an error that `talking` was not set before reading it | `o_living_grandma` has a Create event of its own that replaces `o_ow_npc`'s; delete it or start it with `event_inherited()` (Step 5) |
| Grandma talks without moving her mouth | `link_id = 1` is missing, the text has no `{link(1)}`, or `spr_grandma` has only one frame |
| Grandma's mouth keeps moving after the text | Her frame 0 is the open mouth; she stops on frame 0, so put the closed mouth first |
| Kris stops far above Grandma | Her collision mask is the whole sprite; make it manual, lower half only (Step 5) |
| The front door says "Locked" after talking to Grandma | The two calls do not use the same names: `"house"` and `"got_key"` in both |

I checked every step against the engine's source, but I have not built these two rooms in
GameMaker. If something on screen does not match, especially where the sprite editor's
import and mask options are, treat it as a bug in this chapter and please tell me.

---

## Left for later

- **Grandma turning to look at you.** `o_ow_npc` has one sprite and no directions. A
  character who turns and walks is an actor, the family of
  [The two families](../overworld/npcs-and-dialogue.md#the-two-families), and walking
  her around is a cutscene, as in [Cutscenes and camera](../overworld/cutscenes.md).
- **Grandma calling out when you come in.** A trigger at the landing marker with a
  memory flag, like the opening text of the bedroom.
- **Her face in the text box**, with `{char(...)}`: a portrait and a voice, as in
  [Making Berto a party member](berto-party-member.md#step-5-a-face-and-a-voice).
- **The character's name in her lines.** Grandma says "sleepyhead" for now.


!!! success "Checkpoint — Chapter 8"
    Start a new file, walk bedroom → living room → bedroom, speak to Grandma, then verify that the front door remembers her gift. No warp should put Kris on another trigger. The front door does not yet lead to the Dark World.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The front door is waiting, and the player has a key. [The fall to the Dark World](the-fall.md) is
next: the character steps outside, and the ordinary morning stops being ordinary.
