# A save point and music of your own

!!! info "Before you begin"
    Finish the first fight and preserve the three existing caves. Import the crystal, wall and the original music from this chapter. Use a disposable slot to test saving.

At the end of the last chapter the character and Berto had won their first fight, but
the game forgot it the moment it closed: run it again and Lumo is back, and Berto is
back in his cave. In this chapter the tunnel behind Lumo opens onto a quiet fourth
cave with a **save point**, a small gold crystal. Examine it to heal the party, then confirm Save in the menu, so a player can stop, come back, and find everything as they left it.

And the game gets **music of its own**: one tune for the house, one for the Dark World
caves, and one for the fight with Lumo, in place of the engine's.

By the end, the tunnel works both ways, the crystal heals and saves with the name of
the cave on the save file, loading that file puts the party back at the cave player marker, with Berto and without Lumo, and each part of the game plays its own song.

Almost all of this is old. The new room and its doors are as in
[The first fight](the-first-fight.md), and the crystal is an interactable like the desk
in [The bedroom](the-bedroom.md). Two things are new: the engine's **save point**, which
does all the saving for you once you place it, and the engine's **music objects**, which
decide what plays in each room.

---

## What we are building

| Piece | Object | Explained in |
|---|---|---|
| The fourth Dark World room | `room_dark_rest`, with `o_dev_world` left on `WORLD_TYPE.DARK` | [The fall, Step 3](the-fall.md#step-3-the-first-dark-world-room) |
| The tunnel, both ways | `o_trigger_warp` and `o_dev_marker_land` in each room | [The first fight, Step 1](the-first-fight.md#step-1-the-third-cave-and-the-way-in) |
| The save point | `o_save_crystal`, a child of the engine's `o_ow_save` | this chapter, Steps 2 and 3 |
| Loading the save | nothing to build: the save select does it | [How the game starts, Step 3](how-the-game-starts.md#step-3-boot-into-the-chapter-select) |
| Your songs | three **Sound** assets: `mus_home`, `mus_caves`, `mus_lumo` | this chapter, Step 5 |
| Music in a room | the engine's `o_dev_music`, one in each room | this chapter, Step 6 |
| Music in the fight | the `bgm` field of the encounter | [Building Sonso, Step 3](../battle-system/your-first-enemy.md#step-3-the-encounter) |

### Example drawings

There are two new pictures: the back wall of the fourth cave and the save crystal. The
wall has the way back on the left (the other side of the tunnel from the mushroom cave)
and a cluster of gold crystals in the rock. There is no way on: for now, this cave is
the end of the game. This is the room with Berto below the tunnel and the save crystal
in the middle, enlarged three times:

![The fourth Dark World room: purple rock with a low dark tunnel on the left, a cluster
of tall gold crystals in the middle of the wall and small glowing cyan mushrooms at its
foot, Berto standing below the tunnel, and a small gold gem floating above its shadow in
the middle of the floor](../images/dark-world/preview/room_dark_rest_x3.png)

And the save crystal, enlarged eight times: its four frames. The gem bobs up a pixel and
back, and a small sparkle goes round it:

![The save crystal four times: a gold gem with a dark outline, lighter on the upper
left, floating above a grey shadow, with a white sparkle at the upper left, the upper
right, the right and the left in turn](../images/save/preview/save_crystal_all_x8.png)

The files, at their real size and ready to **Import** in the sprite editor, are
[`spr_dark_wall_4.png`](../images/dark-world/spr_dark_wall_4.png) (320 × 60) and
[`spr_save_crystal_strip4.png`](../images/save/spr_save_crystal_strip4.png) (four frames
of 20 × 20). They are original drawings for this book, not taken from DELTARUNE.
One zip has both of them and the three songs below:

[Download the wall, the crystal and the three songs (.zip)](../downloads/save-and-music.zip){ .md-button }

!!! tip "No drawings yet? Borrow"
    The wall from [The first fight](the-first-fight.md#example-drawings) works, with the
    warp moved under its cave mouth. For the crystal, skip the child object in Step 2
    and place the engine's own **`o_ow_save`**, with its own picture.

### Example songs

There are also three short songs, made for this book, that loop. You can listen to them
here and download them to import in Step 5:

| Song | For | Length | Listen | File |
|---|---|---|---|---|
| `mus_home` | the house, in the Light World: calm, C major | 19 s | <audio controls preload="none" src="../../audio/mus_home.wav"></audio> | [`mus_home.wav`](../audio/mus_home.wav) |
| `mus_caves` | the Dark World caves: slow, A minor, with an echo | 24 s | <audio controls preload="none" src="../../audio/mus_caves.wav"></audio> | [`mus_caves.wav`](../audio/mus_caves.wav) |
| `mus_lumo` | the fight with Lumo: fast, D minor, with drums | 13 s | <audio controls preload="none" src="../../audio/mus_lumo.wav"></audio> | [`mus_lumo.wav`](../audio/mus_lumo.wav) |

They are deliberately simple: a few square and triangle waves, like an old game
console, written note by note in a small Python program. They are **placeholders** to
learn with. The real prize of this chapter is putting **your own** songs in: anything
you can save as a **WAV**, **OGG** or **MP3** file works the same way, whether you
compose it in a free tracker, record it on a keyboard, or hum it into a phone.

!!! warning "Use music you are allowed to use"
    Songs from DELTARUNE, or from anything else you did not make, are not yours to put in
    a game you show other people. Make your own, ask a friend who makes music, or use
    music whose licence says you may.

---

## How a save point works

The engine's save point is the object **`o_ow_save`**. It does everything by itself; we
only give it a picture, a name and a line of text. This is what happens, from start to
end:

1. **The room opens.** In its Create event, the save point writes its
   **`save_room_name`** into `global.room_name` (`objects/o_ow_save/Create_0.gml:7`).
   That is the name the save file will show. `save_room_name` is a Variable Definition
   of the object (`objects/o_ow_save/o_ow_save.yy:34`), so each save point in the game
   can have its own.
2. **The player presses ++z++ facing it.** It is an `o_ow_interactable`
   (`objects/o_ow_save/o_ow_save.yy:16-19`), so the player's scan finds it and runs its
   User Event 0 (`objects/o_actor/Step_0.gml:103-107`), as for the desk.
3. **It shows its text and plays a sound.** If its `text` is not empty, it opens a text
   box with it; then it plays `snd_heal` (`objects/o_ow_save/Other_10.gml:1-6`). The
   text starts empty (`objects/o_ow_save/Create_0.gml:2`), so with no text the player
   only hears the sound.
4. **When the text box closes, it heals everyone and opens the save menu.** Every party
   member's HP goes back to their maximum, then the menu `o_ui_save` appears
   (`objects/o_ow_save/Step_2.gml:3-11`).
5. **The menu.** In the Dark World it has **Save**, **Return**, **Storage** and
   **Recruits** (`objects/o_ui_save/Create_0.gml:3-24`); in the Light World, **Storage**
   becomes **Return to title** and **Recruits** goes (`:26-33`). The box shows the name
   from the naming screen, the time played, and the room name from step 1
   (`objects/o_ui_save/Draw_64.gml:7-14`).
6. **Save → a slot.** Choosing one of the three slots writes the file to disk
   (`save_export_to_file()`, `objects/o_ui_save/Step_0.gml:56-64`); choosing a slot that
   already has another file asks before writing over it (`:58-59` and `:84-89`).

!!! info "What is in the file"
    The engine decides what to save, in a list of **save entries** made in `o_world`
    (`objects/o_world/Other_2.gml:63-133` and `:153-160`). The ones that matter for our
    game:

    | Entry | What it keeps |
    |---|---|
    | `ROOM` | the **room** you saved in (`:64`). Not your position in it |
    | `ROOM_NAME` | the name from the save point (`:65`) |
    | `MEMORIES` | every `memory_set` flag (`:123-126`), so Lumo stays beaten and the desk remembers |
    | `PARTY_NAMES` | who is in the party (`:157-160`), so Berto is still with you |
    | `PARTY_DATA` | everyone's HP, stats and equipment (`:153-156`) |
    | `ITEMS`, `MONEY`, `TIME` | the inventory, the money and the time played (`:100`, `:70`, `:67`) |

    You never call any of this yourself. The save point and the save select do it.

!!! tip "The 'LV' on the save file is the chapter"
    The save menu writes **LV** followed by `global.chapter`
    (`objects/o_ui_save/Draw_64.gml:10`), not a level. The game in this part is chapter 1
    ([How the game starts, Step 2](how-the-game-starts.md#step-2-register-your-chapter)),
    so every file says **LV 1**.

---

## Step 1 — The fourth cave, and the tunnel

This is [The first fight, Step 1](the-first-fight.md#step-1-the-third-cave-and-the-way-in)
again, with a new name and a new wall.

**The room.**

1. **Create → Room**, name it **`room_dark_rest`**. **Width `320`**, **Height `240`**,
   grid **20 × 20**, with the same four layers in [the same order as the bedroom](the-bedroom.md#step-1-an-empty-light-world-room):
   `collisions`, `Instances`, `walls`, `Background`, from top to bottom.
2. On **`Instances`**: **`o_dev_world`** at `(0, 0)`, left on **`WORLD_TYPE.DARK`**,
   and **`o_dev_playermarker`** at **`(50, 100)`**, below the tunnel on the left.
3. **Create → Sprite**, **`spr_dark_wall_4`**, **Import**
   [`spr_dark_wall_4.png`](../images/dark-world/spr_dark_wall_4.png), origin top-left.
   On **`walls`**, drag it in at **`(0, 0)`**.
4. On **`Background`**, the **Sprite** `spr_dark_floor`, with **Horizontal Tile** and
   **Vertical Tile** ticked.
5. On **`collisions`**, four new `o_block` instances, exactly as in [the bedroom, Step 2](the-bedroom.md#step-2-floor-and-walls) (every room needs its own): back `(0, 0)` 16 × 3, left
   `(0, 0)` 1 × 12, right `(300, 0)` 1 × 12, bottom `(0, 220)` 16 × 1.

The numbers below are for the openings in the example walls. If yours are somewhere
else, place each warp and marker by [the rule in Leaving home](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit),
measured from your own opening: the warp on the row of floor right under it, as wide
as it, and the marker in the next room two tiles below that room's opening.

**From the mushroom cave to the fourth cave.** Open **`room_dark_glowcave`**.

6. On **`Instances`**, place an **`o_trigger_warp`** at **`(250, 60)`**, scale **`2`**
   × **`1`**, under the tunnel on the right: `target_room` **`room_dark_rest`**,
   `target_marker` **`0`**, no sounds, `exit_direction` **`DIR.DOWN`**.
7. In **`room_dark_rest`**, place an **`o_dev_marker_land`** at **`(50, 100)`**, on the
   player marker. Its `m_id` is already `0`.

**And back.**

8. In **`room_dark_rest`**, place an **`o_trigger_warp`** at **`(30, 60)`**, scale
   **`2`** × **`1`**: `target_room` **`room_dark_glowcave`**, `target_marker` **`1`**,
   no sounds, `exit_direction` **`DIR.DOWN`**.
9. In **`room_dark_glowcave`**, place an **`o_dev_marker_land`** at **`(280, 100)`**,
   below the tunnel, and set its **`m_id`** to **`1`**.

The landing spot is 30 pixels to the right of where Lumo stood, at `(250, 130)`, so a
party coming back does not land on top of it.

**Test:** ++tab++ + ++r++ to `room_dark_glowcave` (add Berto with ++tab++ + ++p++ if you
like). Walk past Lumo, or beat it first, and up into the tunnel: Kris and Berto are in
the fourth cave, below the tunnel on the left. Walk up into it: back in the mushroom
cave, below the tunnel.

!!! note "You can sneak past Lumo"
    Lumo does not chase (that was a choice in
    [The first fight, Step 5](the-first-fight.md#step-5-lumo-on-the-map)), so a careful
    player can walk round it to the tunnel. That is fine for a first chapter: Lumo is
    still there on the way back.

---

**Check the updated mushroom cave.** Notice that the new landing marker 1 is at `(280, 100)`, intentionally offset 10 pixels from the centre of the right warp, so the arriving party is clear of Lumo. If you borrowed a wall without a right tunnel, replace it with `spr_dark_wall_3` and match the left warp and markers to this plan.

![Glowcave with left warp (30,60) to meeting marker 1, right warp (250,60) to rest marker 0, and landing marker 1 (280,100).](../images/dark-world/preview/glowcave-two-entrances.svg)

**All eight warps, at a glance.** Use this table to check the map at the end of Chapter 16 in the Room Editor; later chapters add more passages. All eight use scale 2 × 1 and `exit_direction = DIR.DOWN`. Each `target_marker` matches the **destination** landing marker's `m_id`; it does not refer to a marker in the source room.

| Source room | Warp (X, Y) | `target_room` | `target_marker` | Destination landing (X, Y) |
|---|---|---|---:|---|
| `room_bedroom` | (140, 60) | `room_living_room` | 0 | (60, 100) |
| `room_living_room` | (40, 60) | `room_bedroom` | 0 | (160, 100) |
| `room_dark_arrival` | (140, 60) | `room_dark_meeting` | 0 | (60, 100) |
| `room_dark_meeting` | (40, 60) | `room_dark_arrival` | 0 | (160, 100) |
| `room_dark_meeting` | (250, 60) | `room_dark_glowcave` | 0 | (50, 100) |
| `room_dark_glowcave` | (30, 60) | `room_dark_meeting` | 1 | (270, 100) |
| `room_dark_glowcave` | (250, 60) | `room_dark_rest` | 0 | (50, 100) |
| `room_dark_rest` | (30, 60) | `room_dark_glowcave` | 1 | (280, 100) |

The house-to-Dark-World transition is not a ninth warp: the front door changes the room in a cutscene, and the original player marker at (160, 150) triggers [the landing](the-fall.md#step-4-the-landing).

## Step 2 — The save crystal

We make our own save point as a **child** of the engine's: it gets everything
`o_ow_save` does, with our picture. This is the same trick as Lumo on the map, which
is a child of `o_actor_e`
([The first fight, Step 5](the-first-fight.md#step-5-lumo-on-the-map)).

**The sprite.**

1. **Create → Sprite**, name it **`spr_save_crystal`**, and **Import**
   [`spr_save_crystal_strip4.png`](../images/save/spr_save_crystal_strip4.png):
   GameMaker cuts a file whose name ends in `_strip4` into 4 frames, as for Berto's walk
   ([A new character](berto-sprites.md#an-example-berto)).
2. Set the **origin** to **`10, 19`**, the middle of the bottom row (the **Bottom
   Centre** preset, then one pixel up if it shows `20`), and **Fps** to **6**. The
   engine's own save point uses the same origin and speed, `10, 19` and 6 frames per
   second (`sprites/spr_ow_save/spr_ow_save.yy:31`, `:67`, `:88-89`); its sprite is
   20 × 19, one row shorter than the crystal, so there the preset alone gives `10, 19`.
3. Set the **collision mask** to *Manual*, type *Rectangle*, from **left `0`, top `9`**
   to **right `19`, bottom `18`**: the bottom half of the picture. These are the
   numbers of the engine's save point (`sprites/spr_ow_save/spr_ow_save.yy:4-9`). The
   mask is the part that blocks the way and the part the player has to face to use it.

**The object.**

4. **Create → Object**, name it **`o_save_crystal`**, **Sprite** **`spr_save_crystal`**,
   **Parent** **`o_ow_save`**.
5. Add **no events**. An object with no events of its own runs its parent's, so the
   crystal heals, saves and shows the menu exactly like `o_ow_save`.

!!! warning "Do not add a Create event without `event_inherited()`"
    If you ever give `o_save_crystal` a Create event, start it with
    `event_inherited()`. Without it, the parent's Create never runs, `text` is never
    set, and the game stops the first time the player touches the crystal.

---

## Step 3 — Placing it, with a name and a line of text

1. Open **`room_dark_rest`** and place an **`o_save_crystal`** on **`Instances`** at
   **`(160, 120)`**, in the middle of the floor.
2. In its **Variable Definitions**, set **`save_room_name`** to **`Glowing Caves`**
   (you will see it there because the parent defines it, as Lumo's `encounter` was in
   [The first fight, Step 5](the-first-fight.md#step-5-lumo-on-the-map)).
3. In its **Instance Creation Code**:

    ```gml
    // room_dark_rest, o_save_crystal: Instance Creation Code
    text = "* (A warm light hums inside the crystal.){p}{c}* (Everyone feels rested.)"
    ```

Three small things about these two lines:

- **The room name can be plain text.** The menu passes it through `loc()`
  (`objects/o_ui_save/Draw_64.gml:14`), which looks for a translation with that name
  and, when there is none, returns the text as it is (`scripts/loc/loc.gml:68-75`).
  The engine's own save points use translation names such as
  `txt_room_example_forest`, kept in `datafiles/loc/text.json`; plain text is enough
  for a game in one language.
- **`text` must be one string.** The save point checks `text != ""`
  (`objects/o_ow_save/Other_10.gml:1`), so give it one piece of text, not a list in
  square brackets. **`{p}{c}`** in the middle splits it into two boxes: it waits for the
  player and then clears the box. It is what `dialogue_start` puts between the pages
  of a list (`scripts/dialogue_system/dialogue_system.gml:24-26`); the full list of
  tags is in [Dialogue markup](../reference/dialogue-markup.md).
- **The Creation Code runs after the Create event**, so our `text` replaces the empty
  one the parent sets, as Lumo's check did in
  [The first fight, Step 6](the-first-fight.md#step-6-staying-beaten).

**Test:** ++tab++ + ++r++ to `room_dark_rest`. The crystal floats in the middle of the
floor, bobbing, with its sparkle going round. Walk into it: it blocks the way. Face it
from below and press ++z++: the two boxes of text, the heal sound, then the save menu,
with **Glowing Caves** in the middle. Choose **Return** for now.

---

**Check the fourth cave.** Leave the player marker at `(50, 100)` for the layout below. The crystal is separate; loading a saved game creates the party at P, not at the crystal.

![Rest cave full plan, return warp (30,60) targets glowcave marker 1, player and landing marker 0 at (50,100), save crystal (160,120).](../images/dark-world/preview/rest-cave-layout.svg)

## Step 4 — Saving, and coming back

Now the whole point. Play it like a player would.

1. **Start from a fresh test file if Lumo is already defeated.** Play as far as the fight,
   with Berto recruited. Lose some HP first, so you can see the heal: walk into Lumo and let a few
   spores hit you, then win the fight.
2. Walk through the tunnel to the crystal and press ++z++. After the text, the HP of
   everyone in the party is back to full (check it in the menu with ++c++).
3. Choose **Save**, then a slot. You hear the save sound and the slot says the file is
   saved. Press ++z++ to close the menu.
4. **Close the game** and **Run** it again.
5. The chapter select asks to continue; choose **Yes**. Because a save file now exists,
   the title card does not play
   ([How the game starts, Step 4](how-the-game-starts.md#step-4-a-title-card-of-your-own)),
   and the save select shows your file: the name, **LV 1**, the time and **Glowing
   Caves**.
6. Choose the file. The save select stops all music, loads the file and goes to the
   room in it (`objects/o_ui_save_select/Step_0.gml:129-136`).

You are in the fourth cave, with Berto behind you. Walk back through the tunnel:
Lumo is not there.

**Where exactly do you appear?** At the room's **`o_dev_playermarker`**, not in front
of the crystal. The file keeps the room, not the position (the `ROOM` entry, above), and
when a room opens with no door to arrive through, the player marker creates the party
on itself (`objects/o_dev_playermarker/Other_4.gml:1-4`). Step 1 put the marker below
the tunnel, so that is where you appear, a few steps from the crystal. If you want to
appear right in front of the crystal, move the marker to `(160, 140)`.

!!! tip "Starting fresh while you test"
    Old test files may remember a room that has changed. Start in an unused slot instead; [Wipe Save Files](how-the-game-starts.md#starting-a-new-game-without-losing-saves) deletes all saves.

---

## How the engine plays music

![Music slot 0 continues through rooms with identical music, pauses when battle starts, and resumes after victory; slot 1 carries battle music and is then emptied.](../images/save/preview/music-slot-lifecycle.svg)


Before putting our songs in, this is how music works in the engine. It is short.

- **One music player for the whole game.** `o_dev_musiccontrol` is **persistent**
  (`objects/o_dev_musiccontrol/o_dev_musiccontrol.yy:16`): it stays alive from room to
  room. It has **4 slots** (`objects/o_dev_musiccontrol/Create_0.gml:1`), numbered 0 to
  3, and each slot plays one song at a time. **Slot 0 is the room's music.**
- **`o_dev_music` in a room says what to play.** It has five Variable Definitions:
  **`mus`** (the song), **`slot`** (`0`), **`loop`** (on), **`gain`** (the volume, `1`)
  and **`pitch`** (`1`) (`objects/o_dev_music/o_dev_music.yy:30-36`). One frame after
  the room opens, it calls `music_play` with them (`objects/o_dev_music/Create_0.gml:1`,
  `objects/o_dev_music/Alarm_0.gml:1-2`).
- **The same song does not start over.** `music_play` only restarts a slot when the
  song is **different** from the one already playing
  (`objects/o_dev_musiccontrol/Other_10.gml:3`). So two rooms with the same song play
  it on, without a break, when you walk from one to the other.
- **A room with no `o_dev_music` changes nothing.** The music player is still alive,
  so whatever was playing keeps playing. To make a room **silent**, place an
  `o_dev_music` and set `mus = noone` in its Instance Creation Code
  (`objects/o_dev_music/Alarm_0.gml:3-4`).
- **A fight borrows slot 1.** When the battle opens it **pauses** slot 0
  (`objects/o_enc_anim/Alarm_0.gml:1-3`) and plays the encounter's `bgm` on **slot 1**
  (`objects/o_enc_anim/Alarm_3.gml:26-27`). When the fight is won it fades slot 1 out
  (`objects/o_enc/Step_0.gml:476`), lets slot 0 carry on from where it paused
  (`:513-516`) and empties slot 1 (`:523-525`).
- **Loading a file stops everything** (`music_stop_all()`,
  `objects/o_ui_save_select/Step_0.gml:131`), so the room you load into needs its own
  `o_dev_music`, or it is silent.
- **The Music volume in the settings applies.** Every song is played as music, through
  the game's music channel (`objects/o_dev_musiccontrol/Other_10.gml:6`,
  `scripts/custom/custom.gml:163-169`). Any Sound asset can be music; nothing about the
  file itself makes it one.

From this, one simple rule for the game in this part: **put an `o_dev_music` in every room**, even
when the song is the same as next door. It costs nothing, because the same song does
not restart, and the room still has music when a player loads a save there.

---

## Step 5 — Bringing in your songs

Do this once for each song. With the example files, that is three times.

1. **Create → Sound**, name it **`mus_home`**.
2. In the sound editor, load the file
   [`mus_home.wav`](../audio/mus_home.wav) (or your own). GameMaker copies it into the
   project, so you can move or delete the original afterwards.
3. Do the same for **`mus_caves`** with [`mus_caves.wav`](../audio/mus_caves.wav) and
   **`mus_lumo`** with [`mus_lumo.wav`](../audio/mus_lumo.wav).

The `mus_` at the start is not required, but it is how the engine names all its songs
(`mus_battle`, `mus_charjoin`, `mus_ex_forest`...), and it keeps them apart from sound
effects, which start with `snd_`.

!!! info "Settings in the sound editor"
    The engine's songs are set to be **compressed and streamed** while they play,
    instead of loaded whole into memory (`"compression":3` in
    `sounds/mus_battle/mus_battle.yy`, line 10). For long songs, choose the same option
    in the sound editor; I expect it to be called *Compressed – Streamed*, but I have
    not checked its exact name in the editor. For the short example songs either
    setting works.

!!! tip "Making a song loop well"
    The songs loop: when one ends, it starts again at once. A loop sounds smooth when
    the last bar leads back into the first, and when the file has **no silence at the
    start or the end** (most music programs add some when exporting; cut it). The
    example songs end exactly on the last beat of their eighth bar, so the next bar is
    the first one again.

---

## Step 6 — Music in the rooms

**The house.**

1. In **`room_bedroom`**, place an **`o_dev_music`** on **`Instances`**, anywhere (it is
   invisible when the game runs). In its Variable Definitions, set **`mus`** to
   **`mus_home`**. Leave the rest.
2. Do the same in **`room_living_room`**, also with **`mus_home`**.

**The Dark World.**

3. Place an **`o_dev_music`** with **`mus`** = **`mus_caves`** in each of the four
   caves: **`room_dark_arrival`**, **`room_dark_meeting`**, **`room_dark_glowcave`**
   and **`room_dark_rest`**.

**Fade the house music as the character enters the Dark World.** In
[The fall, Step 2](the-fall.md#step-2-the-door-opens-onto-nothing), the front door's
cutscene already fades the screen to black. The first visit includes the discovery
and fall; the shorter branch handles later visits. Fade the music in **both** branches,
using the same duration as the screen fade.

Open **`room_living_room`**, select the front door (`o_living_front_door`) and open its
**Instance Creation Code**. Add `cutscene_func(music_fade, [0, 0, 15])` immediately
after the short branch's `fader_fade` line, and `cutscene_func(music_fade, [0, 0, 30])`
immediately after the first visit's fade. Keep the `landed` check and the rest of
the code. Compare or replace the entire Instance Creation Code with this
[complete Chapter 16 version](../examples/front-door-ch16.gml):

```gml
// room_living_room, o_living_front_door: Instance Creation Code
interaction_code = function() {
    if !memory_get("house", "got_key") {
        dialogue_start("* (Locked. Grandma keeps the key.)")
        return
    }

    cutscene_create()
    cutscene_player_canmove(false)

    // Later visits: this is now a familiar passage.
    if memory_get("dark_world", "landed") {
        cutscene_audio_play(snd_dooropen)
        cutscene_set_variable(o_living_front_door, "sprite_index", spr_living_front_door_open)
        cutscene_actor_move(get_leader(), new actor_movement(280, 62, 12,,, DIR.UP))
        cutscene_func(fader_fade, [0, 1, 15])
        cutscene_func(music_fade, [0, 0, 15])
        cutscene_sleep(15)
        cutscene_func(room_goto, room_dark_arrival)
        cutscene_play()
        return
    }

    // First visit: discover the doorway and fall.
    cutscene_dialogue("* (You unlock the front door with Grandma's key.)")
    cutscene_audio_play(snd_dooropen)
    cutscene_set_variable(o_living_front_door, "sprite_index", spr_living_front_door_open)
    cutscene_sleep(30)

    cutscene_dialogue([
        "* (There is no street outside.)",
        "* (There is nothing outside at all.)"
    ])

    // step into the doorway
    cutscene_actor_move(get_leader(), new actor_movement(280, 62, 20,,, DIR.UP))

    // fall
    cutscene_audio_play(snd_dtrans_lw)
    cutscene_func(fader_fade, [0, 1, 30])
    cutscene_func(music_fade, [0, 0, 30])
    cutscene_sleep(50)
    cutscene_func(room_goto, room_dark_arrival)

    cutscene_play()
}
```

`music_fade(slot, target_gain, time)` turns a slot's volume to `target_gain` over
`time` frames (`scripts/music/music.gml:107-113`). It does not stop the song; the cave
song replaces it when `room_dark_arrival` opens, because it is a different song
(`objects/o_dev_musiccontrol/Other_10.gml:3-6`), and starts at full volume.

**Test:** choose an empty save slot and play from the start. The bedroom plays
the house song; walking into the living room, it carries on without starting over. At
the front door the song fades with the screen, and the first cave starts the cave song,
which then plays on through every cave and door. Talking to Berto, his tune
`mus_charjoin` plays on top of it, as a sound.

---

## Step 7 — Music in the fight

One word. Open the script **`rpg_enc_sets`** and find `rpg_enc_set_lumo`, the
encounter you wrote in
[The first fight, Step 3](the-first-fight.md#step-3-the-encounter-and-staying-beaten).
Change only the `bgm` line, from `mus_battle` to `mus_lumo`. The whole function then
reads:

```gml
// scripts/rpg_enc_sets: rpg_enc_set_lumo (from The first fight, Step 3)
function rpg_enc_set_lumo() : enc_set() constructor {
    enemies     = [ new rpg_enemy_lumo() ]   // the `new` is not optional
    enemies_pos = [ [0, 0, true] ]
    flavor      = "* A shy mushroom is in the way."
    bgm         = mus_lumo                   // <-- changed: was mus_battle

    ev_win = function() {
        memory_set("dark_world", "lumo_met", true)
    }
}
```

`bgm` is the encounter's song (`scripts/enc_sets/enc_sets.gml:19`). Next to it the
encounter has **`bgm_gain`** and **`bgm_pitch`** (`:20-21`), both `1`: set
`bgm_gain = 0.8` if your fight song is louder than the rest.

**Test:** walk into Lumo. The cave song stops, the fight song plays while the battle
lasts, and when you win, the fight song fades and the cave song carries on **from where
it stopped**, not from the beginning.

---

## Testing checklist

- [ ] The tunnel in the mushroom cave leads to the fourth cave, below the tunnel on the left.
- [ ] The tunnel on the left of the fourth cave leads back, below the tunnel, beside where Lumo stood.
- [ ] The crystal floats, bobs and sparkles, and blocks the way.
- [ ] ++z++ on the crystal shows the two boxes of text, plays the heal sound, heals the party and opens the menu with **Glowing Caves**.
- [ ] **Save** writes a file; closing and running the game shows it in the save select.
- [ ] Loading the file puts the party, with Berto, in the fourth cave, and Lumo is still gone.
- [ ] The house song plays in both house rooms without restarting at the door, and fades out with the fall.
- [ ] The cave song plays in every cave, also right after loading a file.
- [ ] The fight with Lumo plays its own song, and the cave song comes back where it stopped.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| ++z++ on the crystal does nothing | Its **Parent** is not `o_ow_save`, or you are not facing its bottom half: check the collision mask (Step 2) |
| The game stops when you touch the crystal | `o_save_crystal` has a Create event without `event_inherited()` (Step 2) |
| Only the heal sound, no text | The Instance Creation Code is missing, or it sets `text` on a different instance (Step 3) |
| The save file says *Undefined Room Name* | `save_room_name` was not set in the instance's Variable Definitions (Step 3); that is the parent's default (`objects/o_ow_save/o_ow_save.yy:34`) |
| Loading puts you in the wrong place in the room | The file keeps only the room; you appear at `o_dev_playermarker` (Step 4) |
| Loading sends you to an engine test room | An old test file; start in an empty slot |
| Lumo is back after loading | The file was saved before the fight, or `ev_win` sets a different flag from the one Lumo checks ([The first fight, Step 6](the-first-fight.md#step-6-staying-beaten)) |
| A room is silent after loading a file | That room has no `o_dev_music` (Step 6); loading stops all music |
| The song restarts at every door | Two rooms use two **different** Sound assets with the same music; use the same asset in both |
| The house song keeps playing in the Dark World | The caves have no `o_dev_music`, or `mus` is still empty (Step 6) |
| The fight still plays the engine's song | `bgm` in `rpg_enc_set_lumo` is still `mus_battle` (Step 7) |
| A click or a gap where the song loops | Silence or a cut note at the start or end of the file; see *Making a song loop well* (Step 5) |

I checked every step against the engine's source, and listened to the example songs
only as files, not inside a game. I have not built this chapter in GameMaker. If
something on screen does not match, treat it as a bug in this chapter and please tell
me.

---

## Left for later

- **Losing.** Now that the game can save, losing a fight can send the player back to
  the last save. That is the game over screen, in
  [Game over, and exporting the game](game-over-and-export.md).
- **A save point in the house.** The same `o_save_crystal` works in the Light World;
  there the menu offers **Return to title** instead of Storage
  (`objects/o_ui_save/Create_0.gml:26-33`), and the engine makes the save point fade
  in as the player comes close (`objects/o_ow_save/Step_2.gml:13-15`).
- **Saving your own values.** Memory flags are saved already. For anything else, such
  as a counter, the engine has a marked place in `o_world` for new save entries
  (`objects/o_world/Other_2.gml:136-138`).
- **Songs that change inside a room.** A cutscene can change the music with
  `cutscene_func(music_play, [mus_caves, 0])`, as in
  [Cutscenes and camera](../overworld/cutscenes.md).
- **Room sounds.** Footsteps and background sounds come from `o_dev_ambiance`, next to
  `o_dev_music` in [Lighting and atmosphere](../overworld/lighting-and-atmosphere.md#step-5-configure-footsteps-and-music-o_dev_ambiance-o_dev_music).


!!! success "Checkpoint — Chapter 16"
    Travel both ways between the three caves and `room_dark_rest`. Heal and save at the crystal, close the game, reload that slot and check HP, Berto, the defeated Lumo flag and room music. The player appears at the room's player marker.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The game now has a beginning, a fight, a place to rest and music of its own. Two things
are left before showing it to friends: **game over**, so that losing sends the player
back to a crystal, and **exporting the game**, so that it runs on a computer without
GameMaker. Both are in [Game over, and exporting the game](game-over-and-export.md).
