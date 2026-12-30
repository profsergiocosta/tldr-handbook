# Making Berto a party member

!!! info "Before you begin"
    All four `spr_berto_*` directional sprites have been imported. Keep the manual down-facing collision mask from Chapter 10 and the existing chapter configuration.

In [the last chapter](berto-sprites.md) you drew Berto and checked him with a plain
test object in the first Dark World room. That object just stands there. This chapter
makes him a real **party member**: the engine will know who he is, he can be added to
and removed from the party, he follows the character around the room with the sprites
you drew, and he has a **face and a voice** for the text box. In the
[next chapter](berto-joins.md) the story puts him in the party; here you only test him
with the console.

A party member is three things that must agree with each other:

| Piece | What it is | Where it lives |
|---|---|---|
| The **actor object** | The thing that appears in the room and walks | `o_actor_berto` |
| The **data struct** | Name, colours, stats, sprite names | `party_m_berto`, a constructor |
| The **registration** | Tells the engine the struct exists, under a name, with starting equipment applied | helper in `rpg_party`, called from `o_world` |

The name `"berto"` ties them together, so keep it exactly the same everywhere.

---

## Step 1 — The actor object

1. **Create → Object**, name it **`o_actor_berto`**.
2. Set its **Parent** to **`o_actor`**. (This is what makes it walk, follow the
   leader and collide.)
3. Set its **Sprite** to `spr_berto_down`, and its **Collision Mask** to
   `spr_berto_down` as well. The object must explicitly select that mask, not *Same as Sprite*: the engine swaps the drawn sprite as Berto turns, while the collision shape should remain the 15 × 8 rectangle from the down sprite. The mask is why Step 1 of [the last chapter](berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask)
   mattered: the engine's own actors do exactly this (for example
   `o_actor_noelle` uses `spr_noelle_down` for both).
4. In the **Create** event, add:

    ```gml
    // objects/o_actor_berto/Create_0.gml
    event_inherited()
    name = "berto"
    is_party = true
    ```

    This is the whole of `o_actor_noelle`'s Create event with the name changed
    (`objects/o_actor_noelle/Create_0.gml`). `name` must be the **registration
    name** from Step 3. The actor uses it to look its data up, which is how it finds
    your sprites.

---

## Step 2 — The data struct

Put your own constructors in your own script instead of the engine's
`party_init`, so that updating the engine does not collide with your work.

1. **Create → Script**, name it **`rpg_party`** (any name you like).
2. Write the constructor:

    ```gml
    // scripts/rpg_party/rpg_party.gml
    function party_m_berto(_initialized_name) : party_m(_initialized_name) constructor {
        name = "Berto"
        action_letter = "B"
        obj = o_actor_berto

        // colours (used by the menu, the battle UI and the light effects)
        color     = #7EC85A
        darkcolor = #25431E
        iconcolor = #A4D86C

        // stats
        max_hp  = 80
        hp      = max_hp
        attack  = 10
        defense = 2
        magic   = 1

        // every fighter needs a weapon (see the warning below)
        weapon = new item_w_wood_blade()

        // sprites: the name the engine uses to build every sprite name
        s_name = "berto"
    }
    ```

What each part does:

- `: party_m(_initialized_name)` makes it a *child* of the base party member. Every
  field you do not write keeps the base value, which is how a constructor can be
  this short.
- `obj` is the actor object from Step 1.
- `s_name` is the `{name}` in `spr_{name}_down` and friends. It has to match the
  names of the sprites you made: `s_name = "berto"` finds `spr_berto_down`.
- `name` is the text shown to the player. For the engine's own characters it holds
  a localisation key (`"party_kris_name"`); `loc()` returns the text unchanged if
  no such key exists (`scripts/loc/loc.gml:68`), so a plain `"Berto"` works until
  you add translations.

!!! danger "A party member **must** have a weapon"
    The base `party_m` sets `weapon = undefined`. A character without a weapon **crashes the
    game the first time he attacks in a fight**, with an error like
    `Variable <unknown_object>.element(...) cannot be resolved` at
    `o_enc_fightstick_Other_11` line 36. The attack code reads the weapon's element
    (`weapon_element`) and does not check that there is a weapon
    (`objects/o_enc_fightstick/Other_11.gml:27-36`). Every character the engine ships has
    one, which is why you never see this error with them. The line `weapon = new
    item_w_wood_blade()` above is a placeholder from the engine's own weapons;
    [Berto's stats, equipment and spell](berto-stats.md) replaces it with a weapon of
    his own.

!!! warning "Berto will fight like Susie, for now"
    Anything the base `party_m` provides and you do not override is **Susie's**:
    the battle sprites (`battle_sprites`), and the placeholder menu icons
    (`spr_ui_default_icon` and `spr_ui_default_head`) that every new character gets.
    So Berto works in a fight, but looks like Susie in it. Giving him his own
    battle sprites and icons is [Berto's battle sprites](berto-battle-sprites.md), after he joins.

---

## Step 3 — Register him

![Registration connects the name berto to a party constructor; the actor and sprite name come from that data. Active party names determine who is created; dialogue needs its own typer registration.](../images/berto/preview/party-character-connections.svg)


The engine only knows about party members that were registered with
`party_m_initialize(name, constructor)`
(`scripts/party_init/party_init.gml:12`). The engine registers its own four there:

```gml
function party_init() {
    party_m_initialize("kris", party_m_kris)
    party_m_initialize("susie", party_m_susie)
    party_m_initialize("ralsei", party_m_ralsei)
    party_m_initialize("noelle", party_m_noelle)

    global.party_names = []
}
```

Do not edit that function. Instead, add your registration in **`o_world`**, in the
**Game Start** event (`objects/o_world/Other_2.gml`).

**How to get there in GameMaker:**

1. In the **Asset Browser**, type `o_world` in the search box. The object is in
   **Objects**, inside the `@Engine` group.
2. Double-click it to open the object editor.
3. In the **Events** panel, double-click the **Game Start** event (under *Other*).
4. Find the call to `party_init()`, about two thirds of the way down.

First, return to your **`rpg_party`** script and append this helper **after** the
closing brace of `party_m_berto`:

```gml
function berto_register_if_missing() {
    if struct_exists(global.party, "berto") return

    party_m_initialize("berto", party_m_berto)

    // Apply his starting equipment once, even before he joins the party.
    item_apply(party_getdata("berto", "weapon"), "berto")
    item_apply(party_getdata("berto", "armor1"), "berto")
    item_apply(party_getdata("berto", "armor2"), "berto")
}
```

The constructor defines **base stats** and the equipped items. The helper applies
each item's bonuses to those stats. An empty armour slot is safe: `item_apply`
ignores `undefined` (`scripts/item/item.gml:568-577`).

Back in **`o_world` → Game Start**, add the helper call immediately after
`party_init()`:

```gml
party_init()
berto_register_if_missing()   // <-- yours
global.party_names = [   // <-- keep the engine's default list here
    "kris", "susie", "ralsei"
]
party_apply_equipment()
```

Keep both Chapter 7 default overrides (`save_entry_set_default("PARTY_NAMES", ["kris"])`
and `save_entry_set_default("MONEY", 0)`) in the chapter configuration; do not put Berto in the active party at startup.

Next, find the existing `save_entry("PARTY_DATA", ...)` further down **in the same
Game Start event**, and replace **only this entry** with:

```gml
save_entry("PARTY_DATA", global.party,
    function(_conv_data) {
        global.party = _conv_data
        berto_register_if_missing()
    },
    function(_conv_data) { return global.party },
)
```

Keep the following `PARTY_NAMES` entry, `save_reload()` and `save_load(global.save_slot)`
unchanged. If you followed an earlier version of this chapter, remove the old direct
`party_m_initialize("berto", party_m_berto)` call and the old re-registration block
after `save_load`.

!!! note "Why initialize here, and why check on every load?"
    `party_apply_equipment()` iterates over the **active** party names, so it would
    not apply Berto's equipment. The helper runs before the default `PARTY_DATA`
    snapshot is taken, without adding him to the active group. The save import
    callback then runs on **every** load, including the file-selection screen and
    Continue, not simply at startup. It creates Berto if an older save predates
    his registration. If Berto already exists in the save, the helper does nothing:
    saved HP, equipment and effective stats are preserved, and item bonuses are
    not applied twice.

    Existing saves which already contain Berto still keep their saved stats.
    After changing his constructor or correcting his equipment initialization,
    test with a new, unused slot (back up any save you wish to keep). This is
    not a migration of saved character stats.

Registering is not the same as being *in the party*. `global.party_names` is the
list of who is in the party right now, and Berto is not in it yet.

!!! tip "Keep your edits to `@Engine` small"
    `o_world` is part of the engine, so every line you change there can conflict
    when you [update the engine](../getting-started/installation.md#updating-the-engine).
    Keep the two helper calls in the Game Start event and the initialization
    logic in your own script.

---

## Step 4 — Test: add Berto to the party

Open `room_dark_arrival`, the first Dark World room from
[The fall](the-fall.md#step-3-the-first-dark-world-room). First **delete the
`o_test_berto` instance** from the room, since the real Berto replaces it.

Run the game, go to the room (++tab++ + ++r++), and use the console's **Party Select**: hold
++tab++ + ++p++. The list is built from every registered party member, so **Berto
appears in it**, after the engine's four. It shows only three icons at a time, so
press the right arrow four times to reach him. Move to him with the arrow keys and press
++enter++: the console prints that he was added to your party, and he appears behind
Kris. Press ++enter++ on him again to remove him.

Walk around. You should see:

- Berto **follows** Kris, a step behind, in the party line;
- he **animates while walking** and **stops on the first frame** when you stop;
- he turns with Kris, using your `up`, `down`, `left` and `right` sprites.

When you are done, open Party Select again and press ++enter++ on Berto to take him out.
In the game he joins by talking to him, which is the next chapter.

---

## Step 5 — A face and a voice

Dialogue text can name a speaking character: `{char(susie, 14)}* Hey, Kris.` The
engine looks `susie` up in a registry of **typer characters**, which supplies the face
portrait and the voice blips. Grandma in [Leaving home](leaving-home.md#step-5-grandma)
had no portrait: her own sprite moved its mouth instead. Berto gets a portrait, so that
`{char(berto, 1)}` shows his face in the box. He needs three things: a face sprite, a
typer character, and its registration.

This is how the engine's own look:

```gml
// scripts/typer_chars/typer_chars.gml
function typer_char_noelle() : typer_char() constructor {
    name = "noelle"

    face_sprite = spr_face_noelle
    voice = snd_text_noelle
}
```

`typer_char` (the base) has more fields you can set: `font`, `voice_pitch_calc`,
`voice_interrupt` and `voice_skip`. The engine's example `ex_typer_gerson`
(`scripts/ex_typer_chars/`) uses a custom voice that plays every third frame at a random pitch.

### The face sprite

Create **`spr_face_berto`**. It is a single sprite whose **frames are expressions**:
frame 0 is the default face, frame 1 the next expression, and so on. The engine's are about
54 × 62 with the origin in the **centre** (Noelle's: 54 × 62, 51 frames, origin 27, 31).
Frame numbers are what you write in `{char(berto, N)}`. The next chapter uses frames 0
and 1, so draw at least two expressions; you can add more later.

If you want to start from a drawing, here is an example face with the two expressions,
enlarged six times: frame 0 calm, frame 1 happy. Like the engine's faces, it is white
lines on black. It is an original drawing for this book.

![The example Berto face in two frames, white lines on black: on the left a calm face
with a small smile, on the right the same face laughing with the eyes shut. He has messy
hair and a high collar](../images/berto/preview/face_x6.png)

The file is a strip of the two frames,
[`spr_face_berto_strip2.png`](../images/berto/spr_face_berto_strip2.png): create
`spr_face_berto`, choose **Import**, and GameMaker cuts it into 2 frames of 54 × 62. Set
the origin to **Middle Centre** (27, 31).

[Download the example face (.zip)](../downloads/berto-face.zip){ .md-button }

### The typer character

In **your own script** `rpg_party`, under `party_m_berto`, add:

```gml
// scripts/rpg_party/rpg_party.gml
function typer_char_berto() : typer_char() constructor {
    name = "berto"                // the name used in {char(berto, 0)}

    face_sprite = spr_face_berto
    voice = snd_text              // the engine's default blip; change it later
}
```

`name` is what you type in the dialogue tag, and it does not have to match the party
registration name, although it is simpler if it does.

A custom voice is a sound asset: import a short blip as a sound, and put it in `voice`
instead of `snd_text`. The engine's voices are `snd_text_susie`, `snd_text_ralsei` and
`snd_text_noelle`.

### Register it

Open **`o_world`**'s **Game Start** event again, as in Step 3. Near the end it
initialises the typer characters; add yours under the engine's example:

```gml
// objects/o_world/Other_2.gml (o_world, Game Start)
typer_chars_init()

new ex_typer_gerson().__initialize()
new typer_char_berto().__initialize()      // <-- yours
// << initialize your typer chars here
```

`__initialize` adds the character to the registry (`global.typer_chars`).

**Test:** the real test is the next chapter, where Berto talks. To see the face now,
place a temporary **`o_ow_sign`** in `room_dark_arrival`, with this Instance Creation Code:

```gml
// room_dark_arrival, the temporary o_ow_sign: Instance Creation Code
text = [
    "{char(berto, 0)}* Hi! I'm Berto.",
    "{char(berto, 1)}* Nice to meet you!"
]
```

Run, walk up to the sign and press ++z++. You should see Berto's face, expression 0 and
then expression 1, with the default blip. Delete the sign afterwards.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| Berto is not in Party Select | He is the fifth entry, so press the right arrow four times. Otherwise: check both calls to `berto_register_if_missing()` (Step 3), including the one in the `PARTY_DATA` import callback |
| Berto is a grey square | The sprite names do not match `s_name`; see [Step 2 of the last chapter](berto-sprites.md#step-2-the-other-directions-and-the-naming-scheme) |
| He walks, but the animation is too fast or too slow | Change the sprite's **Fps** in the sprite editor (the engine's own use 4) |
| He floats above, or sinks into, the ground | The sprite origin is not at the feet |
| Walls stop him at the chest | The object's collision mask is not the manual box from `spr_berto_down` |
| The game crashes when Berto attacks, with `weapon_element` / `element` in the error | He has no weapon; add `weapon = new item_w_wood_blade()` (see the warning in Step 2) and test in a fresh save slot |
| The game stops at startup with an error about `party_m_berto` | The script with the constructor is missing, or the name is misspelled in `o_world` |
| The text shows but there is no face | `face_sprite` is not set, the sprite is missing, or the `{char(...)}` name does not match `name` |
| The game fails when the text starts | The name in `{char(...)}` was never registered with `__initialize()` in `o_world` |
| An expression number shows the wrong face | Frames start at 0: frame 0 is the first drawing |

I have checked each step against the engine's source, but have not run a custom
character through it in GameMaker. If one of the table's causes does not match what
you see, treat it as a bug in this chapter.


!!! success "Checkpoint — Chapter 11"
    Enter a DARK room, add and remove Berto using Party Select, walk near walls, then preview the two face frames. He should follow correctly and appear in the party selector. Use a fresh file when changing party data.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

[Berto joins the party](berto-joins.md): the arch of the first Dark World room opens,
and Berto is waiting on the other side.
