# The fall to the Dark World

!!! info "Before you begin"
    Use the house from Chapter 8 and the fall artwork. Make the destination room asset before adding any GML that references it. Test with the solo protagonist and a fresh playthrough.

At the end of the last chapter the character had the house key, and the front door knew
it, but it still did not open. In this chapter it opens. Behind it there is no street,
no bakery, nothing at all: the character steps into the dark, falls, and lands in a
place the player has never seen, in different clothes.

By the end, the game goes from Grandma's living room to the first room of the
**Dark World**, with a short scene in each: the door opening onto nothing in the first,
the character dropping from above and getting up in the second.

Most of the pieces are old. Rooms and walls are as in [The bedroom](the-bedroom.md),
a text that plays once on arrival is the bedroom's opening text, and the queue of steps
that makes a scene is the same one used for the bedroom opening and Grandma.
[Chapter 23 — Cutscenes and camera](../overworld/cutscenes.md) explains it in more depth later.
Two things are new: a scene that **changes room** in the middle, and a character drawn
somewhere other than where it stands, which is how the fall is done.

---

## What we are building

| Piece | Object | Explained in |
|---|---|---|
| The open door | a second sprite for `o_living_front_door`, `spr_living_front_door_open` | [Drawing the bedroom](drawing-the-bedroom.md#step-2-swap-it-into-the-room) |
| The scene at the door | `o_living_front_door`'s `interaction_code`, now a cutscene | [Cutscenes and camera](../overworld/cutscenes.md#how-the-cutscene-queue-works) |
| The Dark World room | `room_dark_arrival`, with `o_dev_world` left on `WORLD_TYPE.DARK` | [Step 3 below](#step-3-the-first-dark-world-room) |
| Where the character lands | `o_dev_playermarker` | the same |
| Walls | `o_block` | [The bedroom](the-bedroom.md#step-2-floor-and-walls) |
| The landing | `o_trigger` over the marker, with a memory flag | [The bedroom](the-bedroom.md#step-6-the-opening-text) |

### Example drawings

As in the last two chapters, I made one example of each new picture. This is the new
room, enlarged three times. The arch in the middle is the way on;
[Berto joins the party](berto-joins.md) opens it.

![The first Dark World room: a cliff of purple rock with cracks and small glowing cyan
crystals, a dark arch in the middle, over a floor of deep indigo stone](../images/dark-world/preview/room_dark_arrival_x3.png)

And the front door, closed and open, enlarged eight times. The open one keeps the frame
and the mat, so the two can swap without anything moving:

![The blue front door with its window, and the same doorway open onto a black space with
a few faint stars](../images/dark-world/preview/spr_living_front_door_both_x8.png)

The files, at their real size and ready to **Import** in the sprite editor, are
[`spr_living_front_door_open.png`](../images/dark-world/spr_living_front_door_open.png) (40 × 40),
[`spr_dark_wall.png`](../images/dark-world/spr_dark_wall.png) (320 × 60) and
[`spr_dark_floor.png`](../images/dark-world/spr_dark_floor.png) (20 × 20). They are
original drawings for this book, not taken from DELTARUNE.

The tutorial still starts with Kris, whose falling and landing sprites the engine
already provides. If you are using Berto as your own protagonist, the ZIP also
contains two original character strips for the optional setup in
[Step 4](#a-custom-protagonist-optional).

[Download the five sprites of this chapter (.zip)](../downloads/the-fall.zip){ .md-button }

!!! tip "No drawings yet? Use squares"
    Every step works with the placeholder squares from
    [The bedroom](the-bedroom.md#what-we-are-building): `spr_default_alt_1` stretched
    for the wall, and a dark **Colour** on the `Background` layer for the floor. For the
    open door, any 40 × 40 sprite filled with black will do.

---

## How the fall works

![The living room cutscene fades to black and changes room; the persistent fader keeps the screen black, then the destination trigger fades in and animates yoff from minus 200 to zero without changing world position.](../images/dark-world/preview/fall-two-room-flow.svg)


The fall is two scenes in two rooms, and it helps to know what carries over between
them and what does not.

1. **The door's scene ends by changing room.** The engine's own intro does the same:
   it fades the screen to black with `fader_fade`, waits, and then calls `room_goto`
   from inside the cutscene (`objects/o_ex_intro_tldr/Other_10.gml:39-41`).
2. **The scene stops there.** A cutscene is *local* unless you ask otherwise: on every
   frame it checks whether it is still in the room where it started, and if not, it
   throws away whatever was left in its queue (`scripts/cutscenes/cutscenes.gml:25-28`).
   So nothing after the `room_goto` would run. It must be the last step.
3. **The black screen stays.** The black is drawn by `o_fader`, which is a persistent
   object (`objects/o_fader/o_fader.yy:17`): it is not destroyed with the room. The new
   room starts black, and it is the new room's job to fade back in.
4. **The new room decides the world.** Its `o_dev_world` calls `world_switch` in its
   Create event (`objects/o_dev_world/Create_0.gml:1`), before the player marker
   creates the character in Room Start, exactly as in the bedroom
   ([why the order does not matter](the-bedroom.md#step-1-an-empty-light-world-room)).
   This time the world is Dark, so the character is created with the Dark World
   sprites: the engine only adds `_light` to the names when the world is Light
   (`scripts/party_scripts/party_scripts.gml:268`). There is no "transform" step; the
   character in the new room is a new actor, drawn the Dark World way from the start.
5. **The landing is a second scene**, started by a trigger over the player marker, like
   the bedroom's opening text. It fades the screen in and plays the fall.

---

## Step 1 — The open door

1. **Create → Sprite**, name it **`spr_living_front_door_open`**, and **Import**
   [`spr_living_front_door_open.png`](../images/dark-world/spr_living_front_door_open.png).
   Origin at the **top-left**, like the closed door, so the two pictures line up.

There is no new object. The door is still `o_living_front_door`; the scene in Step 2
swaps its sprite.

---

## Step 2 — The door opens onto nothing

First create an empty **`room_dark_arrival`** room asset (you will furnish it in Step 3). This makes the destination name available before entering the warp code. Do not enter the room in a test until Step 3 has added its controllers and collision.

Open **`room_living_room`**, select the front door, and replace its **Instance Creation
Code** from [Leaving home, Step 6](leaving-home.md#step-6-a-front-door-that-knows-about-grandma)
with this:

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
    cutscene_sleep(50)
    cutscene_func(room_goto, room_dark_arrival)

    cutscene_play()
}
```

The locked branch is the one from the last chapter. The second branch checks the same `dark_world/landed` flag that Step 4 sets when the first landing begins. It opens the familiar passage without replaying the discovery dialogue or the long falling sound. It sends the party to the same room and the existing landing trigger fades the screen back in. Do not set the flag in the door code: the first landing scene must still play. Everything else is a cutscene, as
in [Cutscenes and camera](../overworld/cutscenes.md#how-the-cutscene-queue-works).
Line by line:

- **`cutscene_player_canmove(false)` first**, so the player cannot walk away while the
  door opens (`scripts/cutscene_events/cutscene_events.gml:184-196`). Nothing gives the
  control back, and nothing needs to: the room is about to change, and the next room
  creates a new character that can move.
- **`cutscene_set_variable(o_living_front_door, "sprite_index", ...)`** swaps the
  picture. Giving an object name instead of one instance is how the engine's own scenes
  do it (`rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml:58`), and
  there is only one front door.
- **`cutscene_actor_move`** walks the character into the doorway: to `x` 280, the
  middle of the door, and `y` 62, just under it, facing up. A scripted walk does not stop
  at walls; it slides `x` and `y` straight to the target
  (`objects/o_actor_mover/Step_0.gml:86-89`), so the back wall's `o_block` does not get
  in the way. The cutscene waits until the walk is done
  (`scripts/cutscene_events/cutscene_events.gml:363-366`). The empty arguments are the
  ones [the reference](../reference/cutscene-functions.md#actor_movement) lists between
  the time and the direction.
- **`snd_dtrans_lw`** is the long sound the engine plays when the naming screen sends
  you into the game (`objects/o_ui_naming/Step_0.gml:86`) and when the game over screen
  fades out (`objects/o_gameover/Step_0.gml:89`). It is about four and a half seconds
  long (`sounds/snd_dtrans_lw/snd_dtrans_lw.yy:13`), so it keeps playing after the room
  changes and into the landing. That is what makes the two scenes feel like one fall.
- **`fader_fade(0, 1, 30)`** turns the screen black over 30 frames
  (`scripts/custom/custom.gml:598-610`), and `cutscene_sleep(50)` waits until well
  after it is black.
- **`room_goto` is last**, for the reason in *How the fall works*.

You can compile now to catch naming mistakes, but do not walk through the door yet: Step 3 makes the empty destination playable. The short return branch will become useful when Chapter 24 reconnects the caves to the house. [Complete front-door Instance Creation Code](../examples/front-door-ch9.gml) is also available if you need to replace an older version.

---

## Step 3 — The first Dark World room

This is [The bedroom, Steps 1 and 2](the-bedroom.md#step-1-an-empty-light-world-room)
once more, with one value different. Follow the steps using the empty room asset created above.

1. Open **`room_dark_arrival`**, created in Step 2. Set **Width `320`**, **Height `240`**,
   grid **20 × 20**.
2. Add the same four layers, in [the same order as the bedroom](the-bedroom.md#step-1-an-empty-light-world-room), from top to bottom: `collisions`,
   `Instances`, `walls`, `Background`. Only the order matters; leave their depths as
   GameMaker sets them.
3. On **`Instances`**, place **`o_dev_world`** at `(0, 0)`. Its **`world`** is already
   **`WORLD_TYPE.DARK`**, the object's default (`objects/o_dev_world/o_dev_world.yy:32`).
   Leave it. This one value is the whole difference between this room and the house.
4. On **`Instances`**, place **`o_dev_playermarker`** at **`(160, 150)`**, in the middle
   of the floor.
5. Import **`spr_dark_wall`** and **`spr_dark_floor`**, origin top-left. On **`walls`**,
   drag in `spr_dark_wall` at **`(0, 0)`**. On **`Background`**, set the **Sprite** to
   `spr_dark_floor` and tick **Horizontal Tile** and **Vertical Tile**, as in
   [Drawing the bedroom](drawing-the-bedroom.md#the-floor).
6. On **`collisions`**, four new `o_block` instances, exactly as in [the bedroom, Step 2](the-bedroom.md#step-2-floor-and-walls) (every room needs its own):
   back `(0, 0)` 16 × 3, left `(0, 0)` 1 × 12, right `(300, 0)` 1 × 12, bottom `(0, 220)` 16 × 1. The
   back wall covers the arch too; it stays closed until
   [Berto joins the party](berto-joins.md).

**Test:** run, ++tab++ + ++r++, pick `room_dark_arrival`. Kris stands in the middle of a
purple cave, in the dark armour with the sword, not the striped sweater. Then do the
whole way: start in the bedroom, get the key from Grandma, and press ++z++ at the front
door. The door opens, the two lines play, Kris steps into the doorway, the screen goes
black with a long sound... and the screen **stays black**. That is expected: nothing in
the new room fades it back in yet. Step 4 does.

### What the Dark World changes on its own

Walk around and open the menu. Compared with the bedroom, without any code of yours,
the sprites have no `_light` (*How the fall works*, point 4), ++c++ opens the big Dark
World menu, the walk is slower, the text box has the Dark World frame, and Light World
items with a Dark World counterpart are swapped for it.
[Light World and Dark World](../overworld/light-and-dark-world.md#what-changes-in-the-light-world)
lists each change.

---

## Step 4 — The landing

![First Dark World room, player marker at (160,150) inside the 40 by 40 trigger at (140,120). Middle arch still closed.](../images/dark-world/preview/arrival-landing-layout.svg)

The purple `o_trigger` is **not** an `o_trigger_warp`. It runs the landing scene inside this room. Add the warp and separate landing marker only in [Berto joins the party](berto-joins.md).

The landing is a scene that plays once, when the character arrives. That is the
bedroom's opening text again: a trigger over the player marker, with a memory flag
([The bedroom, Step 6](the-bedroom.md#step-6-the-opening-text)).

1. On **`Instances`**, place an **`o_trigger`** at **`(140, 120)`**, scale **`2`** ×
   **`2`**. It covers `(140, 120)` to `(180, 160)`, with the marker at `(160, 150)`
   inside.
2. In its **Instance Creation Code**:

    ```gml
    // room_dark_arrival, o_trigger: Instance Creation Code
    trigger_code = function() {
        if memory_get("dark_world", "landed") {
            fader_fade(undefined, 0, 10)
            return
        }
        memory_set("dark_world", "landed", true)

        var lead_actor = get_leader()

        cutscene_create()
        cutscene_player_canmove(false)

        // up in the air, rolled into a ball
        cutscene_actor_override(lead_actor, true)
        cutscene_set_variable(lead_actor, "sprite_index", lead_actor.s_ball)
        cutscene_set_variable(lead_actor, "image_speed", 1)
        cutscene_set_variable(lead_actor, "image_index", 0)
        cutscene_set_variable(lead_actor, "yoff", -200)

        // the room appears, then the fall
        cutscene_func(fader_fade, [1, 0, 20])
        cutscene_sleep(30)
        cutscene_animate(-200, 0, 30, anime_curve.quad_in, lead_actor, "yoff")
        cutscene_sleep(30)

        // the landing
        cutscene_audio_play(snd_noise)
        cutscene_set_variable(lead_actor, "sprite_index", lead_actor.s_landed)
        cutscene_set_variable(lead_actor, "image_speed", 0)
        cutscene_set_variable(lead_actor, "image_index", 0)
        cutscene_animate(4, 0, 15, anime_curve.linear, lead_actor, "shake")
        cutscene_sleep(40)

        // getting up
        cutscene_set_variable(lead_actor, "image_index", 1)
        cutscene_sleep(8)
        cutscene_set_variable(lead_actor, "image_index", 2)
        cutscene_sleep(20)
        cutscene_actor_override(lead_actor, false)
        cutscene_set_variable(lead_actor, "dir", DIR.DOWN)

        cutscene_dialogue([
            "* (You fell for a long time.)",
            "* (This is not the street outside.)",
            "* (Your clothes feel different.)"
        ])
        cutscene_player_canmove(true)
        cutscene_play()
    }
    ```

How the fall is drawn:

- **`yoff` moves the picture, not the character.** An actor is drawn at `y + yoff`
  (`objects/o_actor/Draw_0.gml:17`), and `yoff` starts at 0
  (`objects/o_actor/Create_0.gml:122`). With `yoff` at -200, the leader is still standing on
  the marker, but drawn 200 pixels higher, above the top of the screen. Sliding `yoff`
  back to 0 is the fall. The engine's own jump does the same thing with a smaller number
  (`objects/o_actor_mover/Other_10.gml:45`). The camera follows `x` and `y`, not
  `yoff`, so the screen does not move with the fall.
- **`quad_in`** starts slow and speeds up, like something falling. The curves are listed
  in `scripts/anime_functions/anime_functions.gml:269-289`.
- **`s_ball` and `s_landed`** are the leader's falling and landing sprites. Kris already
  has them: a looping ball and three poses from crouching to standing. For party members
  they are looked up by name (`objects/o_actor/Other_12.gml:12-13`), so a custom leader
  needs its own matching assets. The engine uses the ball for jumps
  (`objects/o_actor_mover/Other_10.gml:50-54`) and the landing at the bottom of a climbing
  wall (`objects/o_dev_climb_catcher/Create_0.gml:12-22`). The landing above is copied
  from that climbing one: the `snd_noise` thud, the landing picture, the shake. Since
  the leader was created in the Dark World, these are the Dark World pictures.
- **`cutscene_actor_override(lead_actor, true)`** tells the actor to leave its picture alone.
  Without it, the actor's Step event would put the standing sprite back on every frame
  (`objects/o_actor/Step_0.gml:288` and `:307`). Turning it off at the end gives the
  picture back to the actor, which shows the leader standing, facing down.
- **`cutscene_animate` does not wait**
  (`scripts/cutscene_events/cutscene_events.gml:156`), which is why each one is
  followed by a `cutscene_sleep` of the same length or more.
- **`var lead_actor = get_leader()`** is read once, when the trigger fires. The trigger only
  fires once the character exists and could move
  (`objects/o_trigger/Step_0.gml:4`), so `lead_actor` is never empty. The screen is black for
  those first frames, so the player never sees the leader standing before the fall.
  The local variable does not select a particular character: `get_leader()` does.

And the first lines:

- **If the flag is already set,** the scene does not play again, but the screen is
  still faded in. This matters only if the character comes through the front door a
  second time, for example when you jump back to the living room with ++tab++ + ++r++
  while testing: without that line, the room would stay black. `fader_fade` with
  `undefined` starts from whatever the black is now
  (`scripts/custom/custom.gml:602-603`).
- **The flag has a new category, `dark_world`**, because it belongs to the place, not to
  the house.

**Test:** start in the bedroom, get the key, open the front door. After the black, the
purple room appears, empty. Then the leader drops in from the top as a spinning ball, lands
with a thud and a shake, crouches, stands up, and the three lines play in the Dark World
text box. When they close, the leader can walk, using the Dark World movement speed.

!!! tip "Testing the landing alone"
    You do not have to go through the house every time. ++tab++ + ++r++ straight to
    `room_dark_arrival` plays the fall too, as long as the flag is not set: the screen
    is not black, so it only flickers before the fade. Closing and running the game
    again clears the flag, as in [The bedroom](the-bedroom.md#step-6-the-opening-text).


### A custom protagonist (optional)

Kris is still the default leader in this part of the book. If you have already created
and registered Berto and chosen him as the protagonist of your own game, he needs
two additional overworld sprites. They do not belong to the battle-sprite struct.

![Berto curled into a ball in four orientations, followed by landing, rising and standing](../images/berto/preview/fall_x6.png)

![Berto's fall animation and his three-step landing](../images/berto/preview/fall_x8.gif)

Import these two strips into GameMaker. The first column is the asset name to use
inside the Asset Browser; the suffix on the PNG tells the sprite importer the number
of frames.

| Asset | File | Frame size | Frames | Fps | Origin |
|---|---|---|---|---|---|
| `spr_berto_ball` | [strip](../images/berto/spr_berto_ball_strip4.png) | 24 × 22 | 4 | 10 | 12, 21 |
| `spr_berto_landed` | [strip](../images/berto/spr_berto_landed_strip3.png) | 29 × 40 | 3 | 0 | 14, 39 |

- **Ball:** four native-size frames of the same tucked pose, rotated by a quarter turn
  per frame. The engine repeats them while the cutscene animates `yoff`.
- **Landed:** frame 0 is the crouch, frame 1 is halfway up, frame 2 is the standing pose.
  The cutscene sets the frame numbers explicitly, so leave playback speed at 0.
  The last frame has the same ground anchor and artwork as Berto's down-facing
  standing pose; the transition back to ordinary walking should not jump.

Choose **Bottom Centre** in the sprite editor and adjust the origin to the exact
coordinates in the table. Use the PNG strips, not the enlarged illustration.

The lookup uses the party member's `s_name`, as explained in
[Making Berto a party member](berto-party-member.md#step-2-the-data-struct).
With `s_name = "berto"`, the engine finds `spr_berto_ball` and `spr_berto_landed`
automatically when the actor is created in the Dark World
(`scripts/party_scripts/party_scripts.gml:278-286`). The landing code above works
unchanged because `get_leader()` returns the current leader. If you reskinned an
existing actor instead, use the asset names that correspond to that actor's own
`s_name`. The absence of the `_light` suffix is intentional: the landing occurs
after the scene has switched to the Dark World.

You do not need these optional assets if you are following the book with Kris as
the protagonist and Berto meeting him in the next cave. If you choose Berto as the
protagonist, also adapt that later story encounter so he is not introduced to himself.

!!! tip "Test the fall again"
    The scene uses the `dark_world/landed` memory flag and normally plays once. Back
    up the save you want to keep and use a fresh test game when checking the new
    animations.

---

## Testing checklist

- [ ] Before talking to Grandma, the front door still says it is locked.
- [ ] After the key, the door opens: the picture changes to the dark doorway, with the door sound.
- [ ] Kris walks into the doorway, facing up, and the screen goes black with the long sound.
- [ ] The Dark World room fades in with nobody in it.
- [ ] Kris falls in as a ball, lands with a thud and a shake, and gets up facing down.
- [ ] The three lines appear in the Dark World text box, and Kris can walk after them.
- [ ] Kris is in the Dark World sprites, ++c++ opens the big menu, and walking is slower.
- [ ] On a genuinely new file started through our chapter select, the Dark World menu shows **0 D$** before the first battle. If it shows 12,800 D$, verify the [Chapter 7 default callback](how-the-game-starts.md#step-2-register-your-chapter), or start a new file instead of loading an old save.
- [ ] Going to `room_dark_arrival` again with ++tab++ + ++r++ does not replay the fall.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The game will not start: "room_dark_arrival" is not found | Create the empty room at the beginning of Step 2; finish furnishing it in Step 3 before testing the warp |
| The screen stays black after the door | The trigger is not over the player marker, or its code has no `fader_fade(1, 0, ...)` (Step 4) |
| Kris appears standing, then jumps away and falls back | The `yoff` and the fade are in the wrong order; Kris must be moved up before the fade starts |
| Kris lands in the Light World sweater | `room_dark_arrival`'s `o_dev_world` is set to `WORLD_TYPE.LIGHT`, or missing |
| The leader stays crouched, or stays a ball, and cannot walk | `cutscene_actor_override(lead_actor, false)` is missing at the end |
| The leader falls, then snaps back to standing in the air | `cutscene_actor_override(lead_actor, true)` is missing at the start |
| Nothing after the door's `room_goto` happens | That is how local cutscenes work; put what comes next in the new room (*How the fall works*) |
| Susie and Ralsei stand on the marker and do not fall | You came with ++tab++ + ++r++ from the test zone; a new file starts with Kris alone ([How the game starts, Step 2](how-the-game-starts.md#step-2-register-your-chapter)) |
| A custom leader shows a placeholder or the wrong character during the fall | Check the actor’s `s_name` and matching `ball` / `landed` asset names; see the optional setup in Step 4 |
| Berto jumps when switching from landing to standing | Use the specified origins and the final standing pose aligned to the same ground anchor |
| The door still says "You have the key" | The old Instance Creation Code is still there; replace all of it (Step 2) |

I checked every step against the engine's source, but I have not built these rooms in
GameMaker. If something on screen does not match, especially the timing of the fall,
treat it as a bug in this chapter and please tell me.

---

## Left for later

- **The arch.** The way out of this room is drawn but blocked.
  [Berto joins the party](berto-joins.md#step-2-the-arch-both-ways) puts someone on the
  other side and opens it, with an `o_trigger_warp` as in
  [Leaving home](leaving-home.md#step-2-the-bedroom-door-becomes-an-exit).
- **Music for the Dark World.** Music has its own chapter later in this part,
  [A save point and music of your own](save-and-music.md).
- **Kris falling in the house too.** Here Kris walks into the doorway and the screen
  goes black. Making the character drop out of sight in the living room is another
  `yoff` or `image_alpha` animation before the fade.
- **Coming back home.** There is no way back to the Light World yet. When there is, it
  is the same trick the other way: a room whose `o_dev_world` is set to
  `WORLD_TYPE.LIGHT`.


!!! success "Checkpoint — Chapter 9"
    From the bedroom, talk to Grandma and leave through the front door. The fall plays once, Kris lands in `room_dark_arrival`, and Dark World sprites/menu appear. Re-enter via Room Select to ensure the landing is not repeated.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The character is alone in a strange place, and the arch leads on. Behind it waits the
first person the character meets in the Dark World, a character of your own. Before he
can be there, he needs a body: **[A new character: Berto's sprites](berto-sprites.md)**
is next.
