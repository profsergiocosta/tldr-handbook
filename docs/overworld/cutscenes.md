# Cutscenes and camera

!!! info "Before you begin"
    The sanctuary room and its guide are working. Bring Berto as an active follower. Use the planned trigger position and a fresh test flag.

In tlDR Engine, cinematic sequences are not hardcoded timers or complex timeline assets. They are built using an asynchronous **event queue** (`scripts/cutscenes/cutscenes.gml`). You queue up a list of actions — dialogues, actor movements, sound effects, camera pans, variable changes — and the engine starts them in queue order, waiting for events that have a resume condition. Instantaneous events can finish within the same callback.

This chapter covers how the cutscene queue works, then a step-by-step tutorial for your first scripted scene, and then the building blocks for bigger ones. The full lists of functions and arguments are in the [cutscene reference](../reference/cutscene-functions.md).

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
cutscene_actor_move(susie, new actor_movement(240, 180, 30))
```

By default the cutscene waits until the character arrives. A few more arguments can set the facing direction, make the position relative, or make it a jump; you will see `,,, DIR.RIGHT` in the tutorial, which skips two arguments and sets the direction. Every argument and the movement patterns (relative, waypoints, jumps) are in the [cutscene reference](../reference/cutscene-functions.md#actor_movement).

---

## Tutorial: Your first cutscene in 6 steps

Let's build a new scene in Beyond the Door: as Kris enters the sanctuary hall, Berto spots something, breaks formation, walks ahead, speaks, and rejoins the party. The memory flag prevents replay during the session and is preserved when you save the game.

Before testing, ensure Berto is in the active party (use ++tab++ + ++p++ if needed) and use the specific position below. Use a fresh test slot or remove the old scene flag only in a disposable test.

![Storyboard of a trigger locking input, moving a companion ahead of the leader, waiting for dialogue, then restoring the party and player control](../images/overworld/preview/cutscene-storyboard.svg)

### Step 0 — Place the trigger object in your room

1. Open your room in the GameMaker Room Editor (e.g. the sanctuary you built in [The sanctuary](your-first-room.md)).
2. Select your **`Instances`** layer (depth `300`).
3. Drag an instance of **`o_trigger`** to (280, 360).
4. Set scale 2 × 1. It covers (280, 360) to (320, 380); the space 60 pixels east is clear of the guide and altar. Approach it on foot rather than using a warp into the scene.

### Step 1 — Prevent repeat execution with memory

Double-click the `o_trigger` instance to open its **Instance Creation Code**.

Add a check at the very top using the engine's memory system (`scripts/memories/memories.gml`):

```gml
// If this cutscene already triggered in this save file, destroy the trigger immediately
if memory_get("cutscenes", "sanctuary_berto_scene") {
    instance_destroy();
    exit;
}
```

### Step 2 — Define `trigger_code` and lock controls

When Kris walks into the trigger, we record the memory flag and queue actions to lock the player’s movement. Use the same unique key in the check and the write:

```gml
trigger_code = function() {
    var berto = party_get_inst("berto");
    if !instance_exists(berto) {
        triggered = false;
        return;
    }
    // 1. Mark as started in game memory
    memory_set("cutscenes", "sanctuary_berto_scene", true);
    
    // 2. Open the cutscene queue
    cutscene_create();
    cutscene_player_canmove(false); // Lock arrow keys
    cutscene_party_follow(false);   // Detach Berto from automatic following
```

<span id="step-3-move-susie-and-play-an-alert-sound"></span>

### Step 3 — Move Berto and play an alert sound

We already located Berto in the preceding step with `party_get_inst("berto")`. Now play an exclamation sound, and command him to sprint 60 pixels ahead of Kris:

```gml
    var leader = get_leader();
    
    // Play alert sound and move Berto forward
    cutscene_audio_play(snd_exclamation);
    cutscene_actor_move(berto, new actor_movement(leader.x + 60, leader.y, 20,,, DIR.RIGHT));
    cutscene_sleep(10); // Brief pause when he stops
```

### Step 4 — Turn around and deliver dialogue

Once Berto arrives, he turns around to face Kris (`DIR.LEFT`) and delivers a dialogue box with his portrait:

```gml
    // Turn Berto to face left towards Kris
    cutscene_set_variable(berto, "dir", DIR.LEFT);
    
    // Deliver dialogue with portrait 0
    cutscene_dialogue([
        "{char(berto, 0)}* Did you hear that, Kris?",
        "{char(berto, 1)}* The crystals sound like music up here!"
    ]);
```

### Step 5 — Reassemble the party and start playback

Finally, re-enable party following, snap their history trail cleanly, restore movement, and call `cutscene_play()`:

```gml
    // 3. Clean wrap-up
    cutscene_party_follow(true);
    cutscene_party_interpolate();   // Critical: prevents followers from snapping/teleporting
    cutscene_player_canmove(true);  // Restore player movement
    cutscene_play();                // Execute the entire queue!
    
    // Destroy the trigger instance so it won't fire again in this room visit
    instance_destroy();
};
```

### Step 6 — The complete trigger code & test checklist

Here is the entire script inside your `o_trigger` Creation Code:

```gml
// Instance Creation Code of o_trigger in your room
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
    memory_set("cutscenes", "sanctuary_berto_scene", true);
    
    cutscene_create();
    cutscene_player_canmove(false);
    cutscene_party_follow(false);
    
    var leader = get_leader();
    
    cutscene_audio_play(snd_exclamation);
    cutscene_actor_move(berto, new actor_movement(leader.x + 60, leader.y, 20,,, DIR.RIGHT));
    cutscene_sleep(10);
    
    cutscene_set_variable(berto, "dir", DIR.LEFT);
    cutscene_dialogue([
        "{char(berto, 0)}* Did you hear that, Kris?",
        "{char(berto, 1)}* The crystals sound like music up here!"
    ]);
    
    cutscene_party_follow(true);
    cutscene_party_interpolate();
    cutscene_player_canmove(true);
    cutscene_play();
    
    instance_destroy();
};
```

Run your game (`F5`) and test the scene:
- [ ] Walking into the trigger locks player controls immediately.
- [ ] Berto sprints 60px ahead with `snd_exclamation`.
- [ ] Berto turns left and displays his dialogue box with portrait.
- [ ] Dismissing the dialogue returns control smoothly to Kris.
- [ ] Berto steps back into follower formation without glitching or teleporting.
- [ ] Leaving and re-entering the room does **not** replay the cutscene.

---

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

In classic DELTARUNE cutscenes, party members often walk into formation together rather than taking turns one by one. 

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
cutscene_camera_pan(800, 300, 60, true, "sine_out");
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

## Common problems

| Symptom | Cause |
|---|---|
| Cutscene does nothing when triggered | Missing `cutscene_play()` at the end of the script |
| Party members teleport or jitter after the scene | Forgot to call `cutscene_party_interpolate()` when re-enabling `cutscene_party_follow(true)` |
| Player can walk away during dialogue | Missing `cutscene_player_canmove(false)` |
| Actor walks in place forever | The `target_x` or `target_y` in `actor_movement` is inside an `o_block` collision |
| Sprite change is ignored by the character | Did not call `cutscene_actor_override(inst, true)` before setting `sprite_index` |
| Cutscene repeats every time you walk into the room | Did not save memory state with `memory_set("cutscenes", "sanctuary_berto_scene", true)` and check `memory_get(...)` |
| Camera snaps violently instead of panning smoothly | Forgot to set `o_camera.target = noone` before calling `cutscene_camera_pan()` |


!!! success "Checkpoint — Chapter 24"
    Step into the trigger and see Berto walk forward, speak, rejoin and restore player control. Leave and return to confirm the scene is one-shot. If Berto is absent, the trigger must not consume the scene flag.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Light World and Dark World](light-and-dark-world.md): what decides which of the two worlds a room is in, and what changes with it.
