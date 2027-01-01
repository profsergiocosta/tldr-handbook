# Cutscenes and camera

!!! info "Before you begin"
    Keep your working game, including the meeting cave from Chapter 12. We will upgrade the original recruitment scene using a separate fresh test slot with Berto absent. Keep the sanctuary from Chapter 21B, with Aster added in Chapter 22. After the recruitment exercise, use a save with Berto already in the party for the sanctuary scene.

In tlDR Engine, cinematic sequences are not hardcoded timers or complex timeline assets. They are built using an asynchronous **event queue** (`scripts/cutscenes/cutscenes.gml`). You queue up a list of actions — dialogues, actor movements, sound effects, camera pans, variable changes — and the engine starts them in queue order, waiting for events that have a resume condition. Instantaneous events can finish within the same callback.

This chapter explains the queue, revisits Berto's first meeting to build a more cinematic version, and then explores building blocks for bigger scenes and applies them in the sanctuary. The full lists of functions and arguments are in the [cutscene reference](../reference/cutscene-functions.md).

---

## How the cutscene queue works

GameMaker supplies the struct, methods and time sources used by this system. The queue, `cutscene_create()`, `cutscene_play()` and its event stages are tlDR Engine conventions. The optional **`step`** method of a queued cutscene event is not the native GameMaker **Step** event.

When you call `cutscene_create()`, the engine instantiates a `cutscene` struct (`scripts/cutscenes/cutscenes.gml:3`) and binds it as `global.current_cutscene`. Every subsequent `cutscene_*` helper pushes an event into its internal `queue` array.

When you call `cutscene_play()`, the engine starts a continuous `time_source` loop:

![The cutscene is built before playback; each event calls once, checks its resume condition, steps while waiting, and finishes before the next event starts](../images/overworld/preview/cutscene-queue.svg)

Each event has four optional stages (`scripts/cutscene_events/cutscene_events.gml:6`):
1. **`call`**: Executed immediately when the event begins.
2. **`step`**: Executed on subsequent callbacks while the active event’s resume condition remains false.
3. **`resume_condition`**: A function returning `true` when the event is finished (e.g. when a dialogue window closes or an actor arrives at its destination).
4. **`finish`**: Executed when the event finishes, before the queue moves on.

When no condition is defined (or it is already true), the event finishes immediately. Several such events can run in the same callback. Ending the queue does not automatically restore movement or following; queue those actions explicitly.

---

## The fundamental rule: always open and close cleanly

For a scene that locks player input and moves party members independently, use this structure. A simple dialogue-only scene need not detach the party:

```gml
cutscene_create();
cutscene_player_canmove(false); // 1. Freeze player input
cutscene_party_follow(false);   // 2. Detach followers so they don't fight custom movement

// --- Your scripted events go here ---

cutscene_party_follow(true);    // 3. Reattach party followers
cutscene_party_interpolate();   // 4. Snap follower trail history cleanly to new positions
cutscene_player_canmove(true);  // 5. Restore player input
cutscene_play();                // 6. Launch the queue
```

!!! danger "Never forget `cutscene_play()`"
    Calling `cutscene_create()` and queuing actions does nothing on its own. If you forget `cutscene_play()` at the end of your trigger code, the events will sit in the queue forever and the player will walk away.

---

## Moving characters: `actor_movement`

A character walks in a cutscene with `cutscene_actor_move(who, movement)`. The *movement* says where to go and how long to take, and you build it with `new actor_movement(x, y, frames)`:

```gml
// walk to room position (240, 180) in 30 frames (one second at the engine’s default 30 FPS)
cutscene_actor_move(get_leader(), new actor_movement(240, 180, 30))
```

By default the cutscene waits until the character arrives. A few more arguments can set the facing direction, make the position relative, or make it a jump; you will see `,,, DIR.RIGHT` in the tutorial, which skips two arguments and sets the direction. Every argument and the movement patterns (relative, waypoints, jumps) are in the [cutscene reference](../reference/cutscene-functions.md#actor_movement).

---

## Tutorial — Make Berto's first meeting cinematic { #tutorial-your-first-cutscene-in-6-steps }

In [Chapter 12, Berto joins the party](../your-game/berto-joins.md#step-4-the-talk-and-the-join), the player walks up to a stationary Berto and presses ++z++. That version is deliberately simple. Now we will **replace that interaction with an automatic, staged encounter in the same room**. Berto notices Kris, calls out, walks towards him while Kris moves into position, asks to join, and becomes a party member where he stops. The scene ends by restoring the music, following and controls. No new room or engine edits are required. We will import one extra reaction pose to give Berto a little more personality.

!!! warning "Test before Berto joins"
    An existing save with Berto already in its party will correctly skip this scene. Start a **separate fresh test slot** and reach the meeting cave from the arrival cave, or use Room Select (++tab++ + ++r++) after starting that slot. Do not remove Berto from your main save or reset the entire game memory. Keep the original Chapter 12 version in your project backup.

### Step 1A — Prepare the existing meeting cave { #step-1-prepare-the-existing-meeting-cave }

Open **`room_dark_meeting`**, not the sanctuary. Keep its wall, floor, four outer collision blocks, chest (if placed in Chapter 15), music and both entrances and markers. In particular, keep the NPC `o_dark_berto` at **(240, 130)** on **Instances** and its asset's parent **`o_ow_npc`**. He is not yet an `o_actor` party member.

Add **one existing `o_trigger`** on **Instances**, position **(140, 60)**, scale **1 × 8**. Its 20 × 20 sprite covers the vertical strip x = 140–159, y = 60–219 (below the wall, above the bottom collision). A player walking across from either entrance cannot get past this strip without starting the scene, unless Berto has already joined. The strip is invisible in the running game. This X coordinate leaves a tile of clearance from the chest at (120, 160).

| Instance | Position | Scale | What to do |
|---|---|---|---|
| `o_dark_berto` | (240, 130) | 1 × 1 | Keep; replace its Instance Creation Code below |
| **`o_trigger`** | **(140, 60)** | **1 × 8** | Add; put the scene code in this instance |
| Existing `o_dev_playermarker` and land marker 0 | (60, 100) | 1 × 1 | Keep |
| Existing land marker 1 | (270, 100) | 1 × 1 | Keep |
| Existing chest (if added) | (120, 160) | 1 × 1 | Keep |
| Existing `o_trigger_warp` instances | (40, 60), (250, 60) | 2 × 1 | Keep |

![Meeting cave plan: the purple trigger strip spans the walkable floor, the player moves to (150,130), Berto moves from (240,130) to (180,130), and the existing chest, warps and landing markers stay in place.](../images/overworld/preview/berto-meeting-cutscene.svg)

### Step 1B — Import a reaction pose for Berto

[Download Berto's reaction sprite (ZIP)](../downloads/berto-cutscene.zip){ .md-button .md-button--primary }

Create a new **Sprite** named **`spr_berto_surprised_left`** and import [`spr_berto_surprised_left.png`](../images/berto/spr_berto_surprised_left.png).

| Setting | Value |
|---|---|
| Frame size | 20 × 40 |
| Number of frames | 1 |
| Origin | Custom (9, 39), the same as `spr_berto_left` |
| Animation speed | 0 FPS |

![Berto's neutral standing pose and new surprised pose share the same 20 by 40 canvas and feet origin. The surprised pose opens his mouth and raises one hand.](../images/overworld/preview/berto-reaction-poses.svg)

Keep the NPC's ordinary Sprite as `spr_berto_down`. In the **Object Editor** for `o_dark_berto`, explicitly set **Collision Mask** to `spr_berto_down` (the existing small feet mask), rather than Same as Sprite. The reaction changes what is drawn, not the area that blocks the player. Do not replace any of the four original walking strips.

### Step 2 — Keep the NPC separate from the trigger

Select the **`o_dark_berto` instance** in the room; replace its **Instance Creation Code** (including the old `interaction_code = function() { ... }` from Chapter 12) with just:

```gml
if party_contains("berto", true) {
    instance_destroy();
    exit;
}
```

This removes the stationary NPC on later visits. It also removes the earlier press-Z scene so there is only one way to recruit Berto. The parent still supplies a stationary, four-frame NPC. Do not delete him from the Room Editor.

Now select **the purple `o_trigger` instance**, open its own **Instance Creation Code**, and paste the full code in Step 3. It is **not** the NPC's Creation Code, nor a Create event on either Object asset. Both instances have the same restart check, so they can be created in either order. There is no need to use an editor-generated name such as `inst_...`: it may be different in every student's project.

### Step 3 — The complete automatic encounter

```gml
// room_dark_meeting: Instance Creation Code of o_trigger
if party_contains("berto", true) {
    instance_destroy();
    exit;
}

trigger_code = function() {
    // Look up the actual instances at the moment we enter the trigger.
    if party_contains("berto", true) {
        instance_destroy();
        return;
    }

    var npc = instance_find(o_dark_berto, 0);
    var leader = get_leader();
    if !instance_exists(npc) || !instance_exists(leader) {
        show_debug_message("Berto meeting: missing NPC or leader");
        return;
    }

    var meet_x = 180;
    var meet_y = npc.y;
    var walk_frames = 40;

    // A — Take control, create an original moment of surprise.
    cutscene_create();
    cutscene_player_canmove(false);
    cutscene_party_follow(false);
    cutscene_func(music_fade, [0, 0.35, 20]);
    cutscene_audio_play(snd_exclamation);
    cutscene_sleep(8);

    // B — Berto speaks as he approaches. This box does NOT block the queue.
    cutscene_dialogue(
        "{char(berto, 0)}* Hey! Wait up!",
        "{p}{e}", false, false
    );

    // Berto is an NPC, so animate his x and play his walking frames.
    cutscene_set_variable(npc, "sprite_index", spr_berto_left);
    cutscene_set_variable(npc, "image_index", 0);
    cutscene_set_variable(npc, "talking", true);
    cutscene_animate(npc.x, meet_x, walk_frames, "linear", npc, "x");

    // Kris is a real actor. The two walks overlap in time.
    cutscene_actor_move(leader,
        new actor_movement(150, meet_y, walk_frames,,, DIR.RIGHT));

    // The actor move waits. Allow the NPC's independent tween to settle.
    cutscene_sleep(2);
    cutscene_set_variable(npc, "x", meet_x);
    cutscene_set_variable(npc, "talking", false);
    cutscene_set_variable(npc, "image_speed", 0);
    cutscene_set_variable(npc, "image_index", 0);
    cutscene_set_variable(leader, "dir", DIR.RIGHT);
    cutscene_wait_dialogue_finish();

    // C — Stop and react at a specific dialogue box.
    cutscene_sleep(10);
    cutscene_dialogue([
        "{char(berto, 0)}* Did you fall from up there too?",
        "{char(berto, 0)}* Wait... I'm not the only one!",
        "* I'm Berto. I landed here this morning.",
        "* Every way out of this cave is dark.",
        "{char(berto, 1)}* Can I come with you? Nobody should walk in here alone."
    ], "{p}{e}", false, false);

    // When the player advances from box 1 to box 2, show the reaction.
    cutscene_wait_dialogue_boxes(1);
    cutscene_set_variable(npc, "sprite_index", spr_berto_surprised_left);
    cutscene_set_variable(npc, "image_index", 0);

    // When the player advances from box 2 to box 3, return to neutral.
    cutscene_wait_dialogue_boxes(1);
    cutscene_set_variable(npc, "sprite_index", spr_berto_left);
    cutscene_set_variable(npc, "image_index", 0);
    cutscene_wait_dialogue_finish();

    // D — Replace the NPC with the party actor at his NEW position.
    cutscene_func(instance_destroy, [npc]);
    cutscene_func(party_member_add, ["berto", meet_x, meet_y, false]);
    cutscene_party_follow(true);
    cutscene_party_interpolate();

    cutscene_audio_play(mus_charjoin);
    cutscene_dialogue("* (Berto joined your party.)");
    cutscene_dialogue("{char(berto, 1)}* Let's find a way out of here!");

    // E — Restore the normal room state, then remove this trigger.
    cutscene_func(music_fade, [0, 1, 30]);
    cutscene_player_canmove(true);
    cutscene_func(instance_destroy, [id]);
    cutscene_play();
};
```

### Step 4 — Read the scene in order

![Timeline: lock input and soften music, start the first dialogue and both walks concurrently, wait for the movement and dialogue, then recruit Berto and restore controls.](../images/overworld/preview/berto-meeting-timeline.svg)

| Stage | What the player sees | What the engine does |
|---|---|---|
| A — Notice | A sound, lower cave music, a short pause | Locks input, detaches followers, fades slot 0 |
| B — Approach | Berto calls out and both characters move towards each other | Starts a non-blocking dialogue and NPC tween; waits for Kris's actor movement, then closes the timing gap |
| C — Conversation | They talk; Berto raises his hand in surprise during his second line | Non-blocking dialogue with two box-count waits; swaps the pose, restores the idle pose, and waits for the whole conversation |
| D — Join | Berto joins with the familiar jingle | Destroys the NPC, creates the party actor at (180, 130), rebuilds the following trail |
| E — Return control | The cave music returns and the party can explore | Fades music back up, unlocks input, destroys only the trigger |

There are several details worth understanding:

- **Two kinds of character.** `o_dark_berto` inherits from `o_ow_npc`, not `o_actor`. Its Step event uses `talking` to start its sprite animation, so here we deliberately borrow that switch for the walking frames. `cutscene_animate()` moves its X coordinate; it does not walk around collisions or wait for completion. Kris is an actual actor, so `cutscene_actor_move()` sets his walking animation and waits by default. Neither scripted movement is a pathfinder; keep the paths clear. The planned trigger is away from the chest.
- **Events are queued, not executed as the code is read.** The arguments `npc.x` and `npc.y` are evaluated while the queue is built. The NPC will still be at his old coordinates then, which is why the join uses `meet_x` and `meet_y`, not the old X position. The 40-frame motion is one stage, rather than separate walks. At the engine's 30 FPS, 40 frames is about 1.33 seconds.
- **Dialogue can overlap movement.** The third argument `false` to `cutscene_dialogue()` lets the queue continue while the first box is on screen; the fourth `false` puts the box at the top. `cutscene_wait_dialogue_finish()` ensures the first box is gone before starting the next conversation, even if the player read slowly. If it is already closed, the wait finishes at once.
- **A gesture timed to a line.** In stage C the whole five-box conversation starts with `wait = false`. The first `cutscene_wait_dialogue_boxes(1)` waits for one advance, from the first box to the second. Only then does the sprite change. The next wait counts one more advance, restoring the normal left pose for box 3. Finally `cutscene_wait_dialogue_finish()` prevents recruitment until all five boxes are closed. This follows the reader's pace instead of guessing a fixed number of frames. Berto is still an NPC, so `cutscene_actor_override()` is not needed here: that helper is for real actors.
- **One source of truth.** `party_contains("berto", true)` is our durable completion check: the party list is saved by the engine. The trigger's own `triggered` flag is set when entered, so it cannot start again while the scene is playing. Its destruction is queued at the end, not done immediately after `cutscene_play()`. No separate memory flag is needed for this recruitment, because party membership already records it.
- **Music and controls.** This example assumes the existing cave music uses slot 0 and gain 1, as in Chapter 16. Adjust the final fade target if you selected another gain, or omit both fade calls if you do not want to change the room music. There is no need to pause or restart the song.

### Step 5 — Test the upgrade

1. Start a fresh test slot with **Kris only**. Enter from the arrival cave and walk towards the middle. Both the NPC and trigger should exist before recruitment.
2. Cross the trigger at the top, middle or bottom of the walkable floor (repeat using separate test slots if needed). The player should stop responding to movement; Berto calls out and walks left, and Kris approaches the meeting point.
3. Try reading the first dialogue slowly and quickly. The next lines must never replace it early. Berto stops on frame 0, faces Kris and delivers his introduction. On advancing to his second line ("Wait... I'm not the only one!") his hand rises in the new surprised pose; on advancing to his third line he returns to the normal left pose. Try both slow and quick reading.
4. Confirm all dialogue. Berto joins exactly once, follows Kris, and the sound and movement return to normal. Press ++c++ to confirm the party list.
5. Exit via each arch and return. The purple trigger and standing NPC no longer exist at runtime, and Berto remains in the party. Save at Glowing Caves and reload that slot; the meeting must not replay.
6. If the cave is empty but Berto is already a follower, that is correct — it is not a missing sprite. If neither NPC nor follower exists in a fresh slot, check the Chapter 12 NPC asset and its creation code.

!!! tip "Want to keep the first version?"
    Restore the NPC's original Chapter 12 interaction and remove this new trigger instance. Both variants produce the same party state, so the rest of Beyond the Door needs no changes. Do not install both recruitment scripts at once.

### Step 6 — Why not pan the camera here?

The meeting cave is 320 × 240, exactly the engine's normal world view. A confined camera cannot pan far in a room that is the size of its viewport. Forcing an unconfined camera outside its bounds would reveal empty space. The encounter already uses simultaneous action, dialogue, timed animation and sound. Use the sanctuary built in Chapter 21B for larger camera movements, where there is real space beyond the viewport.

The [camera choreography](#4-camera-choreography) section below explains how to detach, pan and restore the target; try that technique in the sanctuary rather than creating another cave.

## Core building blocks & advanced techniques

Once you understand the basic queue, you can combine these building blocks to craft complex cinematics. The snippets below are independent illustrations. Some use demo party members and their sprites; do not paste them into the Berto scene as a continuation. Adapt the actor, portraits and positions to the party you have.

### 1. Dialogue control in cutscenes

Unlike standard NPC dialogue, cutscenes offer granular timing (`scripts/cutscene_events/cutscene_events.gml:218`).

#### Asynchronous dialogue (Talk while walking)
Pass `wait = false` to spawn the text box while subsequent queue events continue executing simultaneously:

```gml
// Susie delivers a line while walking forward
cutscene_dialogue("{char(susie, 7)}* Outta my way!", "{e}", false);
cutscene_actor_move(party_get_inst("susie"), new actor_movement(320, 240, 30));
cutscene_wait_dialogue_finish(); // Explicitly pause here until the text box closes
```

#### Waiting for specific dialogue boxes
If an array contains multiple text boxes, pause the queue until a specific box is reached:

```gml
cutscene_dialogue([
    "{char(susie, 0)}* Box 1...",
    "{char(susie, 2)}* Box 2...",
    "{char(susie, 7)}* Box 3..."
], "{p}{e}", false);

cutscene_wait_dialogue_boxes(2); // Wait until player confirms past Box 2
cutscene_audio_play(snd_exclamation); // Sound plays on Box 3
cutscene_wait_dialogue_finish();
```

---

### 2. Synchronized multi-actor movement

In a party-based cutscene, characters can walk into formation together rather than taking turns one by one.

Because `cutscene_actor_move(target, movement, wait)` pauses the queue when `wait = true`, queuing multiple actors with default arguments would force them to move sequentially. To make the entire party move **simultaneously**, pass `wait = false` to all members except the last one:

```gml
// Move all party members into a horizontal line concurrently
for (var i = 0; i < party_length(true); i++) {
    var member = party_get_inst(global.party_names[i]);
    var target_x = 110 - (party_length(true) - 1) * 20 + i * 40;
    var target_y = 150;
    var is_last = (i == party_length(true) - 1);
    
    // Only the last member has wait = true; all moves use 30 frames
    cutscene_actor_move(member, new actor_movement(target_x, target_y, 30,,, DIR.DOWN), is_last);
}
```

This pattern (used in `room_test_cutscene`, `rooms/room_test_cutscene/InstanceCreationCode_inst_172DAEE9.gml`) starts the non-waiting moves without pausing the queue, then waits for the final actor’s movement instance to finish. With equal durations and uninterrupted movements, they can arrive together. The last wait does not check all the other actors: if their durations differ, add an explicit wait for the longest movement or a condition that checks all movers.

![Two movement timelines compare waiting for each actor in sequence with starting both concurrently and waiting for actor B](../images/overworld/preview/movement-timelines.svg)

---

### 3. Sprite overrides & custom animations

Actors automatically try to update their sprite based on walk cycles. To display a custom pose (e.g. crossing arms, kneeling, or casting a spell), set `s_override` using `cutscene_actor_override()`:

```gml
// 1. Tell the actor system not to overwrite sprite_index
cutscene_actor_override(party_get_inst("susie"), true);

// 2. Set the custom sprite
cutscene_set_variable(party_get_inst("susie"), "sprite_index", spr_susie_arm_cross);
cutscene_set_variable(party_get_inst("susie"), "image_speed", 0);

// 3. Deliver line
cutscene_dialogue("{char(susie, 26)}* Heh. You might want to sit down for this.");

// 4. Restore normal sprite control
cutscene_actor_override(party_get_inst("susie"), false);
```

---

### 4. Camera choreography

By default, the global camera (`o_camera`) locks onto `get_leader()`. In cutscenes, you can detach the camera and glide it across the room, subject to camera confinement. This changes the visible region, not the positions of actors or scenery.

![Camera follows the leader, detaches to pan toward a landmark, then returns to the leader in the same room](../images/overworld/preview/camera-pan.svg)

```gml
// 1. Detach target so camera doesn't fight the pan
cutscene_set_variable(o_camera, "target", noone);

// 2. Pan to focal point (x_dest, y_dest, time, wait = true, ease_type = "linear")
cutscene_camera_pan(320, 160, 60, true, "sine_out");
cutscene_sleep(40); // Linger on the landmark for 40 frames

// 3. Return camera to party leader and rebind
cutscene_camera_pan(get_leader().x, get_leader().y, 30, true, "sine_in_out");
cutscene_set_variable(o_camera, "target", get_leader());
```

---

### 5. Running arbitrary GML (`cutscene_func`)

You can execute any custom GML function or inline lambda at an exact point in the queue:

```gml
// Play music — music_play(sound, slot) needs a slot; 0 is the main one
cutscene_func(music_play, [mus_ex_church, 0]);

// Spawn a visual effect or particle
cutscene_func(function() {
    instance_create(o_eff_generic_animation, 400, 200, 0, {
        sprite_index: spr_eff_slidedust
    });
});

// Heal party member
cutscene_func(party_heal, ["kris", 50]);
```

---

!!! tip "Keep the story upgrade"
    Retain the Chapter 23 recruitment scene after testing. The earlier Chapter 12 dialogue is replaced, not a second way to recruit Berto. Use a fresh slot to test the initial scene and a later slot to test that it does not repeat.

## Second exercise — Berto’s scene in the sanctuary { #step-8-a-final-cutscene-with-berto }

With the sanctuary connected and Berto already in the party, open **`room_sanctuary`** in the Room Editor. Stay in this room, not `room_dark_rest`. Add a new trigger, separate from the altar trigger in [Chapter 21B, Step 6](your-first-room.md#step-6-the-atmospheric-altar-trigger). If you already completed this scene in the former workshop, resize or retain the existing trigger instead of duplicating it.

| Layer | Object | Position (x, y) | Scale X × Y |
|---|---|---|---:|
| Instances | `o_trigger` | (280, 220) | 4 × 10 |

Resize the Berto trigger to cover the **entire carpet approach below the altar trigger**: x = 280–359 and y = 220–419 (80 × 200 pixels, or 4 × 10 grid cells). The bottom edge aligns with the start of the southern collision wall at y = 420. Keep the Chapter 21B altar trigger at **(250, 180)**, scale **7 × 2**; the two trigger areas are adjacent, not overlapping. If you already placed the cutscene trigger as a narrow strip in an earlier version, move or resize that same instance rather than creating a duplicate.

!!! tip "Why cover the carpet?"
    The scene starts as soon as Kris steps onto the aisle from the east, west or south, rather than only when the party is already close to the altar. The camera therefore has more distance to travel towards the shrine, making the pan much easier to see. The altar remains a separate interaction.

![Sanctuary route: enter at the right-hand landing marker, activate Berto's scene on first entering the carpet, then walk north into the separate prophecy trigger](../images/overworld/preview/sanctuary-cutscene-route.svg)

![Finished sanctuary plan, including Aster and both trigger regions](../images/overworld/preview/sanctuary-plan.svg)

**Suggested play sequence:**

1. Travel from `room_dark_rest` to the sanctuary. The party arrives at the eastern landing marker, **(560, 270)**, facing left. The player marker at (320, 380) is only for starting the room directly during tests; it is inside the enlarged scene area, so a fresh test started there may trigger the scene as soon as control is enabled.
2. Walk west towards the carpet. Talking to Aster near (400, 320) is optional.
3. As soon as Kris enters the carpet around y = 270, the enlarged Berto trigger activates. Stop and watch Berto notice the crystals and the camera pan north to the shrine and back.
4. Once control returns to Kris, turn north and follow the carpet into the separate altar trigger at (250, 180) to reveal the prophecy. Step away to restore normal lighting.
5. Return through the eastern passage to Glowing Caves.

The cutscene is a one-time optional scene, not a lock on the altar: a player who completely avoids the carpet approach can still reach the altar trigger from the side. The scene is independent of the recruitment scene: Berto is already a party member, so do not create another NPC or change the party roster.

Use a memory key to make the scene play once. The room is large enough to pan the camera towards the northern shrine and then return to Kris. Select the new trigger and paste the following into its **Instance Creation Code**. If Berto has been chosen as the leader in a custom project, test with Kris as leader instead; the scene moves Berto independently.

```gml
if memory_get("cutscenes", "sanctuary_berto_scene") {
    instance_destroy();
    exit;
}

trigger_code = function() {
    var berto = party_get_inst("berto");
    if !instance_exists(berto) {
        triggered = false;
        return;
    }

    var leader = get_leader();
    cutscene_create();
    cutscene_player_canmove(false);
    cutscene_party_follow(false);

    cutscene_audio_play(snd_exclamation);
    cutscene_actor_move(berto,
        new actor_movement(leader.x + 60, leader.y, 20,,, DIR.RIGHT));
    cutscene_sleep(10);
    cutscene_set_variable(berto, "dir", DIR.LEFT);
    cutscene_dialogue([
        "{char(berto, 0)}* Did you hear that, Kris?",
        "{char(berto, 1)}* The crystals sound like music up here!"
    ]);

    // Frame the northern shrine, then return to the leader.
    cutscene_set_variable(o_camera, "target", noone);
    cutscene_camera_pan(320, 160, 30, true, "sine_out");
    cutscene_sleep(15);
    cutscene_camera_pan(leader.x, leader.y, 30, true, "sine_in_out");
    cutscene_set_variable(o_camera, "target", leader);

    cutscene_party_follow(true);
    cutscene_party_interpolate();
    cutscene_func(memory_set, ["cutscenes", "sanctuary_berto_scene", true]);
    cutscene_player_canmove(true);
    cutscene_func(instance_destroy, [id]);
    cutscene_play();
};
```

The memory is written **at the end** so a scene that never completes is not permanently marked as finished. Test by entering from Glowing Caves, following the illustrated route, stepping onto the carpet from the eastern entrance, listening to the dialogue, watching the camera look north and return, and continuing into the separate altar trigger. Leave and return to verify the scene does not repeat. Panning alone does not reveal the prophecy mural; its existing altar trigger still controls its lighting. If Berto is absent, the trigger must not consume the flag. This one-time scene demonstrates the contrast between a persistent event flag and the recruitment scene's party membership check.

---

## Common problems

| Symptom | Cause |
|---|---|
| Cutscene does nothing when triggered | Missing `cutscene_play()` at the end of the script |
| Party members teleport or jitter after the scene | Forgot to call `cutscene_party_interpolate()` when re-enabling `cutscene_party_follow(true)` |
| Player can walk away during dialogue | Missing `cutscene_player_canmove(false)` |
| Actor walks in place or crosses scenery | Keep the scripted path clear: `actor_movement` and `cutscene_animate` directly animate coordinates and do not find a route around walls |
| Sprite change is ignored by the character | Did not call `cutscene_actor_override(inst, true)` before setting `sprite_index` |
| Berto is duplicated or the meeting repeats | Replace the old NPC interaction, keep the `party_contains("berto", true)` guard on both instances and remove the NPC before adding the party actor |
| Berto moves but does not animate | Check `spr_berto_left`, `talking = true` while moving and the NPC parent; do not feed an `o_ow_npc` into `cutscene_actor_move` |
| Berto never shows his reaction | Import the new single-frame sprite with its exact asset name. Make sure stage C starts the dialogue with `wait = false` and waits for one box before each pose change. |
| NPC walks but never stops animating | Wait for the tween and restore `talking`, `image_speed` and `image_index` after the move |
| Nothing happens when crossing the strip | Put `trigger_code` in the **o_trigger instance**, not Berto's NPC; first check that Berto is not already recruited |
| Camera snaps violently instead of panning smoothly | Forgot to set `o_camera.target = noone` before calling `cutscene_camera_pan()` |


!!! success "Checkpoint — Chapter 23"
    Start with Kris alone and trigger the meeting automatically. Watch the two characters approach while dialogue is open; advance the introduction to see the surprised pose and then the ordinary pose. Check that Berto joins exactly once, the music and controls return, and the NPC and trigger disappear on later visits. Test a saved game after recruitment.

    With Berto already recruited, enter the sanctuary via Glowing Caves, step onto the carpet and check that the camera pans and returns. Walk north to reveal the compass separately. Leave, return, then save at the Glowing Caves crystal and reload that save: the camera scene must not repeat. Aster and the exit still work.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Light World and Dark World](light-and-dark-world.md): after visiting the sanctuary, return to Glowing Caves, take the unlocked shortcut to Forgotten Gate and open the portal home.
