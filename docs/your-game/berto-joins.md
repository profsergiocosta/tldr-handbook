# Berto joins the party

!!! info "Before you begin"
    Berto is registered but absent from the starting party. Use the arrival cave and the meeting cave artwork. Do not add him to the defaults: he must join through the story.

At the end of [The fall to the Dark World](the-fall.md) the character stood alone in a
purple cave, with a dark arch in the back wall that did not open. In this chapter it opens. On the other side is
a second cave, and someone is already there: **Berto**, the character you drew and
registered in the last two chapters, who fell into the Dark World before you did. The
character talks to him, he asks to come along, and from then on he walks behind the
character into every room.

By the end, the arch works both ways, Berto stands in the new cave until you talk to
him, and after the talk he is in the party, follows the character through the arch, and
is never standing in the cave twice.

Almost all of this is old. Rooms and walls are as in [The bedroom](the-bedroom.md), the
two-way door is the one from [Leaving home](leaving-home.md), and someone you talk to is
Grandma again. Berto himself, his sprites, his registration and his face, comes from
[A new character](berto-sprites.md) and [Making Berto a party member](berto-party-member.md).
Two things are new: joining the party, and a character who is a **statue** first and a
**party member** afterwards, on the same spot.

---

## What we are building

| Piece | Object | Explained in |
|---|---|---|
| The second Dark World room | `room_dark_meeting`, with `o_dev_world` left on `WORLD_TYPE.DARK` | [The fall, Step 3](the-fall.md#step-3-the-first-dark-world-room) |
| The arch, both ways | `o_trigger_warp` in each room, with no sounds | [Leaving home](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit) and [The sanctuary](../overworld/your-first-room.md#option-a-open-corridor-transition) |
| Where the party arrives | `o_dev_marker_land` in each room | [Leaving home](leaving-home.md#how-a-door-moves-the-party) |
| Berto, standing in the cave | `o_dark_berto`, a child of `o_ow_npc` | [Leaving home, Step 5](leaving-home.md#step-5-grandma) |
| Berto joining | a cutscene with `party_member_add` | Step 4 below, and the [party functions](../reference/party-member.md#functions-that-take-the-registration-name) |

### Example drawings

There is one new picture: the back wall of the second cave. The arch on the left is the
way back to the first room; the cave mouth on the right is the way on, which a later
chapter opens. The floor is the same `spr_dark_floor` as before, and Berto is the
example Berto from [A new character](berto-sprites.md#an-example-berto). This
is the room with him in it, enlarged three times:

![The second Dark World room: the same purple rock with cyan crystals, a dark arch on
the left, a rough cave mouth on the right, and green-haired Berto in his adventurer outfit standing on
the indigo floor, facing down](../images/dark-world/preview/room_dark_meeting_x3.png)

The wall, at its real size and ready to **Import** in the sprite editor, is
[`spr_dark_wall_2.png`](../images/dark-world/spr_dark_wall_2.png) (320 × 60). It is an
original drawing for this book, not taken from DELTARUNE.

[Download the meeting-room wall (.zip)](../downloads/berto-joins.zip){ .md-button }

!!! tip "No drawing yet? Use the first wall"
    `spr_dark_wall` from [The fall](the-fall.md#example-drawings) works too. Its arch is
    in the middle, so put the way back there (Step 2 says where to change it).

---

## How a statue becomes a party member

Before Berto joins, he is not part of the party at all. The party is the list of names
in `global.party_names`, and an actor exists for each name, created by the room's player
marker (`objects/o_dev_playermarker/Other_4.gml:1-4`). After the bedroom, that list is
only `["kris"]` ([How the game starts, Step 2](how-the-game-starts.md#step-2-register-your-chapter)). So the
Berto standing in the cave is a different kind of thing: an **NPC**, like Grandma, that
happens to use Berto's sprite.

The join is a swap, done in one frame:

1. **The NPC is destroyed.**
2. **`party_member_add("berto", x, y, false)`** puts `"berto"` at the end of the list
   and creates his real actor, `o_actor_berto`, at the spot where the NPC stood
   (`scripts/party_scripts/party_scripts.gml:16-24`, which creates him through
   `party_member_create`, `:91-107`). Same picture, same place: the player sees no
   change.
3. **His trail is joined to the character's.** A follower walks by copying the
   leader's recent positions, and a new one has not seen any yet. Step 4 says how this
   is fixed.

The engine's own example does exactly this. In its cutscene test room, Noelle lies on
the floor as a plain actor, and when she joins, the scene adds `"noelle"` to the list,
creates her party actor at the same `x` and `y`, and destroys the one on the floor
(`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:144-152`).
`party_member_add` does the first two of those in one call (`:17` and `:24` of the
party script).

From then on, every room creates Berto too, because his name is in the list. That is
also why the NPC has to check, every time the room is created, whether Berto has
already joined (Step 3).

---

## Step 1 — The second cave

This is [The fall, Step 3](the-fall.md#step-3-the-first-dark-world-room) again, with a
new name and a new wall.

1. **Create → Room**, name it **`room_dark_meeting`**. **Width `320`**, **Height `240`**,
   grid **20 × 20**.
2. Add the same four layers, in [the same order as the bedroom](the-bedroom.md#step-1-an-empty-light-world-room), from top to bottom: `collisions`,
   `Instances`, `walls`, `Background`. Only the order matters; leave their depths as
   GameMaker sets them.
3. On **`Instances`**, place **`o_dev_world`** at `(0, 0)` and leave its **`world`** on
   **`WORLD_TYPE.DARK`**.
4. On **`Instances`**, place **`o_dev_playermarker`** at **`(60, 100)`**, below the
   arch on the left.
5. **Create → Sprite**, **`spr_dark_wall_2`**, **Import**
   [`spr_dark_wall_2.png`](../images/dark-world/spr_dark_wall_2.png), origin top-left.
   On **`walls`**, drag it in at **`(0, 0)`**.
6. On **`Background`**, set the **Sprite** to `spr_dark_floor` and tick **Horizontal
   Tile** and **Vertical Tile**, as in the first cave.
7. On **`collisions`**, four new `o_block` instances, exactly as in [the bedroom, Step 2](the-bedroom.md#step-2-floor-and-walls) (every room needs its own): back `(0, 0)` 16 × 3, left
   `(0, 0)` 1 × 12, right `(300, 0)` 1 × 12, bottom `(0, 220)` 16 × 1. The back wall
   covers the arch and the cave mouth; you walk *into* the arch, not through it (Step 2).

**Test:** run, ++tab++ + ++r++, pick `room_dark_meeting`. Kris stands below the arch on
the left, in the Dark World sprites, and cannot leave the room.

---

## Step 2 — The arch, both ways

![room_dark_arrival: warp (140, 60), land (160, 100); room_dark_meeting: warp (40, 60), land (60, 100). Both warps target the opposite room and marker 0. The right opening of the meeting room stays closed until the next cave is built.](../images/dark-world/preview/arrival-meeting-warps.svg)


The arch is the bedroom door from [Leaving home, Steps 2 and 3](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit),
with one difference: a passage in rock makes no door sounds.

The numbers below are for the openings in the example walls. If yours are somewhere
else, place each warp and marker by [the rule in Leaving home](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit),
measured from your own opening: the warp on the row of floor right under it, as wide
as it, and the marker in the next room two tiles below that room's opening.

**From the first cave to the second.** Open **`room_dark_arrival`**.

1. On **`Instances`**, place an **`o_trigger_warp`** at **`(140, 60)`**, scale **`2`** ×
   **`1`**: a strip 40 pixels wide on the first row of floor, right under the arch.
2. In its **Variables** panel, set:

    | Variable | Value |
    |---|---|
    | `target_room` | `room_dark_meeting` |
    | `target_marker` | `0` |
    | `enter_sound` | leave it empty |
    | `exit_sound` | leave it empty |
    | `exit_direction` | `DIR.DOWN` |

    The two sounds are empty by default (`objects/o_trigger_warp/o_trigger_warp.yy:38-43`),
    and the warp only plays a sound that exists
    (`objects/o_trigger_warp/Other_10.gml:7-8` and `objects/o_trigger_warp/Alarm_0.gml:2-3`).
    That is the **open corridor** kind of exit from
    [The sanctuary](../overworld/your-first-room.md#option-a-open-corridor-transition).

3. Open **`room_dark_meeting`** and place an **`o_dev_marker_land`** at **`(60, 100)`**,
   on the player marker. Its `m_id` is already `0`.

**And back.**

4. In **`room_dark_meeting`**, place an **`o_trigger_warp`** at **`(40, 60)`**, scale
   **`2`** × **`1`**, under the arch on the left: `target_room` **`room_dark_arrival`**,
   `target_marker` **`0`**, no sounds, `exit_direction` **`DIR.DOWN`**.
5. In **`room_dark_arrival`**, place an **`o_dev_marker_land`** at **`(160, 100)`**,
   below the middle arch.

If you used the first wall in **`room_dark_meeting`** (the tip under *Example
drawings*), its opening is in the middle: move the warp in that room to
`(140, 60)`, and its player marker and landing marker to `(160, 100)`.
The warp and marker in `room_dark_arrival` stay where they are.

!!! important "A landing marker is where you arrive, not where you leave"
    Both rooms currently have one entrance, so both landing markers can use
    `m_id = 0`. The warp's `target_marker` refers to the marker in its
    `target_room`. When we open the second cave's right-hand passage, we will add
    a second landing marker there with `m_id = 1`. See the
    [two-door diagram in The first fight](the-first-fight.md#step-1-the-third-cave-and-the-way-in).

!!! note "What about the landing scene?"
    Coming back to the first cave, the party lands at `(160, 100)`, above the trigger
    from [The fall, Step 4](the-fall.md#step-4-the-landing), which starts at `y` 120.
    Kris's feet end at `y` 99, so the trigger is not touched. If the player later walks
    over it, the flag `dark_world/landed` is already set and it only fades the screen
    in, which changes nothing on a screen that is already visible.

**Test:** do the whole way from the bedroom, or ++tab++ + ++r++ to `room_dark_arrival`
after the landing. Walk up into the arch: the screen goes black without a sound and Kris
is in the second cave, below the left arch, facing down. Walk up into that arch: back in
the first cave, below the middle arch. The fall does not play again.

---

**Check the first cave after connecting it.** Keep the landing-scene trigger and the original player marker; add the warp and the landing marker by the arch.

![Arrival cave after connecting: warp (140,60), land marker 0 (160,100), original player marker (160,150), and landing scene trigger (140,120).](../images/dark-world/preview/arrival-connected-layout.svg)

## Step 3 — Berto, standing in the cave

Berto starts as an NPC, like Grandma in [Leaving home, Step 5](leaving-home.md#step-5-grandma),
with his own walking sprite as the picture.

1. **Create → Object**, **`o_dark_berto`**, **Sprite** **`spr_berto_down`**, **Parent**
   **`o_ow_npc`**. Leave the **Collision Mask** on *Same as Sprite*: it is the feet mask
   you drew in [A new character, Step 1](berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask),
   so Kris bumps into his feet and can walk behind his head, as with Grandma.
2. Place it on **`Instances`** at **`(240, 130)`**. His origin is at the feet, so that
   is where he stands.
3. **Instance Creation Code**:

    ```gml
    // room_dark_meeting, o_dark_berto: Instance Creation Code
    if party_contains("berto", true) {
        instance_destroy()
        exit
    }
    ```

Why this is enough to make a statue:

- **He does not walk in place.** `spr_berto_down` has four walking frames, but an
  `o_ow_npc` starts with `image_speed` at 0 (`objects/o_ow_npc/Create_0.gml:5`) and
  only plays its frames while it is talking (`objects/o_ow_npc/Step_0.gml:1-9`). Berto
  has no `link_id`, so nothing ever makes him talk that way, and he stays on frame 0,
  standing. His mouth is not needed: his face in the text box does the talking.
- **He blocks the way**, like every `o_ow_interactable`
  ([Drawing the bedroom](drawing-the-bedroom.md#why-nothing-else-had-to-change) traces
  why).
- **The first lines remove him once he has joined.** After the join, the room's player
  marker creates the real Berto every time the room is created
  (`objects/o_dev_playermarker/Other_4.gml:2-4`). Without this check, coming back
  through the arch would show two Bertos: one following Kris, one still standing by the
  crystals. The engine's Noelle scene starts with the same kind of check: a flag, then
  `instance_destroy()` and `exit`
  (`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:1-5`). The `true`
  asks about the whole party, not only the members who fit in a battle
  ([the party functions](../reference/party-member.md#functions-that-take-the-registration-name)).

**Test:** ++tab++ + ++r++ to `room_dark_meeting`. Berto stands near the crystals, facing
down, without moving. Kris stops at his feet and can walk behind him. Pressing ++z++ in
front of him does nothing yet.

---

**Check the second cave.** The two marker instances share one position on the left. If you borrowed the wall with a middle arch, use the alternative coordinates in Step 2 instead.

![Meeting cave with left warp (40,60), both player marker and land marker 0 (60,100), and Berto (240,130); right passage closed.](../images/dark-world/preview/meeting-initial-layout.svg)

## Step 4 — The talk, and the join

!!! tip "A more cinematic meeting later"
    Keep this simple press-Z version for your first play-through. [Chapter 23 — Cutscenes and camera](../overworld/cutscenes.md#tutorial-your-first-cutscene-in-6-steps) returns to this room and upgrades the same encounter into an automatic cutscene with movement, timed dialogue and sound.

Add the scene under the lines from Step 3, so that the whole Instance Creation Code
reads:

```gml
// room_dark_meeting, o_dark_berto: Instance Creation Code
if party_contains("berto", true) {
    instance_destroy()
    exit
}

interaction_code = function() {
    cutscene_create()
    cutscene_player_canmove(false)

    cutscene_dialogue([
        "{char(berto, 0)}* Whoa! Did you fall from up there too?",
        "* I'm Berto. I landed here this morning.",
        "* Every way out of this cave is dark.",
        "{char(berto, 1)}* Can I come with you? Nobody should walk in here alone."
    ])

    // the statue becomes a party member, on the same spot
    cutscene_func(instance_destroy, [id])
    cutscene_func(party_member_add, ["berto", x, y, false])
    cutscene_party_interpolate()

    cutscene_audio_play(mus_charjoin)
    cutscene_dialogue("* (Berto joined your party.)")
    cutscene_dialogue("{char(berto, 1)}* Let's find a way out of here!")

    cutscene_player_canmove(true)
    cutscene_play()
}
```

It is a talk like Grandma's, with the join at the end. The dialogue and
`cutscene_func` work as in [Cutscenes](../overworld/cutscenes.md). The new lines, one
by one:

- **`cutscene_func(instance_destroy, [id])`** removes the NPC. `id`, `x` and `y` are
  read when the player presses ++z++, the moment `interaction_code` runs, and kept in
  the cutscene's list. So the next line still knows where Berto stood after he is
  gone. The engine destroys an object from its own cutscene the same way
  (`objects/o_eff_revivesong/Create_0.gml:52`). The cutscene keeps running: it is not
  part of the NPC, but a separate timer (`scripts/cutscenes/cutscenes.gml:13-21`).
- **`party_member_add("berto", x, y, false)`** creates the party Berto on the NPC's
  spot. The `false` matters. Without it, the function lines the whole party up again
  starting from that spot (`scripts/party_scripts/party_scripts.gml:25-26`), and that
  starts by moving the **leader** there (`:136-140`): Kris would jump onto Berto's
  feet. With `false`, nobody else moves.
- **`cutscene_party_interpolate()`** joins Berto to Kris's trail. A follower stands on
  an old position of the leader's, `pos` steps back (`objects/o_actor/Step_0.gml:135-140`).
  For Berto, the second in the list, `pos` is 12 (`objects/o_actor/Create_0.gml:28`
  and `scripts/party_scripts/party_scripts.gml:96`), and his trail starts filled with
  his own spot (`objects/o_actor/Other_11.gml:11`). Without the interpolation he would
  stand still for twelve steps and then jump behind Kris. With it, the trail becomes a
  straight line from Kris to Berto (`scripts/party_scripts/party_scripts.gml:118-128`),
  so he walks over smoothly, and he turns to face Kris at once. The engine ends its
  own scenes with it (`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:163`).
- **`mus_charjoin`** is the engine's short "someone joined" tune, with the line in
  brackets after it, as in the Noelle scene
  (`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:141-142`).

!!! tip "Why not `party_member_add` alone?"
    `party_member_add("berto")`, with only the name, also works. That creates Berto on the
    leader's own spot (`scripts/party_scripts/party_scripts.gml:19-22`), which is fine
    when he walks in from nowhere. Here he is already standing in the room, so he has
    to appear where he stands, or the player would see him vanish by the crystals and
    reappear inside Kris.

**Test:** ++tab++ + ++r++ to `room_dark_meeting`, walk up to Berto, face him and press
++z++. His four lines play with his face in the box. Then he turns towards Kris, the
tune plays with the bracketed line, and he says the last line. When it closes, walk
around: Berto walks after Kris, a little behind, through the whole room.

---

## Step 5 — Walking together

Nothing new is needed for the rest. Now that `"berto"` is in `global.party_names`:

- **Every room creates him.** The player marker makes one actor for each name
  (`objects/o_dev_playermarker/Other_4.gml:1-4`).
- **Every warp brings him along.** A warp moves the leader and every follower to the
  landing marker (`scripts/party_scripts/party_scripts.gml:67-88`).
- **The Dark World menu shows him.** Press ++c++: he is in the party, with the stats
  you gave him in [Making Berto a party member](berto-party-member.md#step-2-the-data-struct).

**Test the whole way:** start in the bedroom, get the key from Grandma, open the front
door, fall, walk up into the arch, talk to Berto. Then walk back through the left arch
and into the second cave again: Berto follows both times, and there is only one Berto.

!!! note "Until there is a save point"
    The party list, like the memory flags, lives only while the game runs. Close the
    game and run it again, and a new file starts with Kris alone and Berto back by the
    crystals. Saving it is the job of the save point, in
    [A save point and music of your own](save-and-music.md).

---

## Testing checklist

- [ ] Walking into the middle arch of the first cave goes to the second cave, without a sound.
- [ ] Walking into the left arch of the second cave goes back, below the middle arch, facing down.
- [ ] The fall does not play again when coming back to the first cave.
- [ ] Berto stands still by the crystals, facing down, and Kris cannot walk through his feet.
- [ ] Talking to him plays his lines with his face, then the tune and "(Berto joined your party.)".
- [ ] After the talk, Berto turns to Kris and follows without jumping.
- [ ] Going back and forth through the arch, Berto follows, and he is never also standing by the crystals.
- [ ] ++c++ shows Berto in the party.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| Berto walks in place while standing | His parent is not `o_ow_npc`, or something sets his `image_speed`; an `o_ow_npc` starts at 0 (Step 3) |
| Two Bertos after coming back to the cave | The `party_contains` check is missing at the top of the Instance Creation Code (Step 3) |
| Berto is never in the cave | He is already in the party, for example added with ++tab++ + ++p++ while testing ([The console](../reference/console.md)). Take him out there, or close the game and run it again |
| Kris jumps onto Berto's spot when he joins | `party_member_add` is missing the `false` at the end (Step 4) |
| Berto stands still after joining, then jumps behind Kris | `cutscene_party_interpolate()` is missing (Step 4) |
| Berto appears inside Kris and the statue vanishes | `party_member_add` has only the name; give it `x, y, false` (Step 4) |
| No face in the box, or the game stops at Berto's first line | Berto has no face entry yet; do [Making Berto a party member, Step 5](berto-party-member.md#step-5-a-face-and-a-voice) or remove the `{char(berto, ...)}` tags |
| Nothing stands by the crystals, and Berto is not in the party either | `o_dark_berto` has no **Sprite**; set it to `spr_berto_down` |
| The screen goes black and Kris appears at the player marker | The landing marker is missing in the room you arrive in, or its `m_id` is not `0` (Step 2) |
| Kris is sent back and forth between the caves | A landing marker is inside a warp; keep markers at `y` 100 (Step 2) |

I checked every step against the engine's source, but I have not built these rooms in
GameMaker. If something on screen does not match, treat it as a bug in this chapter and
please tell me.

---

## Left for later

- **The cave mouth.** The way on is drawn on the right but blocked.
  [The first fight](the-first-fight.md) opens it, and something is waiting there to
  fight.
- **Berto turning when you talk to him.** The NPC only has his front picture. Swapping
  `sprite_index` to `spr_berto_left`, `spr_berto_right` or `spr_berto_up` before the
  talk, depending on where Kris stands, would make him face the character, as
  [The fall](the-fall.md#step-2-the-door-opens-onto-nothing) swaps the door's picture.
- **Berto walking up to Kris.** Here Kris walks to Berto. A scene where Berto notices
  Kris and comes over is `cutscene_actor_move`, as in
  [The fall, Step 2](the-fall.md#step-2-the-door-opens-onto-nothing), but on an actor
  that exists from the start, as the engine does with Noelle
  (`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:9-12`).
- **Berto leaving.** [Party members](../reference/party-member.md#a-scene-where-he-leaves)
  has the scene for that, when the story needs it.


!!! success "Checkpoint — Chapter 12"
    From a fresh file, traverse arrival → meeting → arrival → meeting, then speak to Berto. He joins once, follows through both doors and does not leave a duplicate NPC behind. Check the numbered landing markers.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The character is not alone any more, and the cave mouth leads on.
Before the first fight, Berto needs to look like himself in a battle and to have numbers
of his own: [Berto's battle sprites](berto-battle-sprites.md) is next, then
[Berto's stats, equipment and spell](berto-stats.md), and then
[The first fight](the-first-fight.md).
