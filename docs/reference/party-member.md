# Reference: party members (`party_m`)

A party member is a constructor that inherits from `party_m` (`scripts/party_init/party_init.gml`), registered with `party_m_initialize(name, constructor)` in `o_world`'s Game Start event. Part 2 builds one, Berto, in [Making Berto a party member](../your-game/berto-party-member.md). Every field you do not set keeps the base value, and some base values are Susie's.

!!! danger "Old saves override your constructor"
    A save file stores the party. After changing a constructor, start in an empty slot before testing ([why](../your-game/berto-stats.md)).

## Identity

| Field | Example | Meaning |
|---|---|---|
| `name` | `"Berto"` | Name shown to the player (a localisation key or plain text) |
| `action_letter` | `"B"` | Letter used in the battle interface |
| `obj` | `o_actor_berto` | The actor object, a child of `o_actor` |
| `s_name` | `"berto"` | The `{name}` in `spr_{name}_down`; overworld sprites are found by this name |
| `desc` | `"A cheerful newcomer…"` | Description line in the menu |
| `lv` | `1` | Level shown in the menu |

## Colours

| Field | Meaning |
|---|---|
| `color`, `darkcolor`, `iconcolor` | Used by the menu, the battle interface and light effects |

## Stats and equipment

| Field | Example | Meaning |
|---|---|---|
| `max_hp`, `hp` | `80`, `max_hp` | Health |
| `attack`, `defense`, `magic` | `10`, `2`, `1` | Base stats; equipment `stats` are added on top |
| `weapon` | `new item_w_berto_staff()` | **Required.** The base is `undefined`, and a fighter without a weapon crashes on his first attack ([details](../your-game/berto-party-member.md#step-2-the-data-struct)) |
| `armor1`, `armor2` | `new item_a_berto_charm()` | Two armour slots |
| `spells` | `[ new item_s_berto_zap() ]` | Spells in his MAGIC menu |
| `power_stats` | `[ new party_power_stat(…), … ]` | The three lines of the POWER page ([details](../your-game/berto-stats.md#step-1-description-and-power-stats)) |

## Battle look

| Field | Meaning |
|---|---|
| `battle_sprites` | Struct of battle poses: `idle`, `hurt`, `defeat`, `attack`, `attack_eff` and more ([Berto's battle sprites](../your-game/berto-battle-sprites.md)). The base holds Susie's |
| `s_battle_intro` | `0` plays `intro`, `1` (default) goes straight to `attack`, `2` uses `introb` |
| `s_icon` | 35 × 24 icon in the battle box; a sprite named `<icon>_hurt` is used when he is hurt |
| `s_icon_ow` | 25 × 20 icon in Party Select and the overworld menu |
| `s_icon_weapon` | 13 × 18 icon in the equipment menu |

## Functions that take the registration name

| Function | What it does |
|---|---|
| `party_member_add(name)` | Appends `name` to `global.party_names`, creates his actor at the leader's position, and repositions the party (`scripts/party_scripts/party_scripts.gml`). [Berto joins the party](../your-game/berto-joins.md#step-4-the-talk-and-the-join) uses the longer form `party_member_add(name, x, y, false)` to create him on a spot of your choice |
| `party_member_kick(name)` | Removes `name` from the list, destroys his actor and repositions the party |
| `party_contains(name, true)` | Whether `name` is in the party; `true` asks about the whole party, not only the members who fit in a battle |
| `party_getdata(name, "field")` / `party_setdata(name, "field", value)` | Read or change a field |
| `party_heal(name, amount)` / `party_hurt(name, amount)` | Change his HP |

`name` is always the **registration name** (`"berto"`). The number of members in the
party right now is `party_length(true)`. These are plain functions, not cutscene events:
inside a cutscene you call them with `cutscene_func`, so that they run at the right
moment in the queue.

Scenes often heal someone or check a stat:

```gml
// Read a character's current HP or Attack
var kris_hp = party_getdata("kris", "hp");
var susie_atk = party_getdata("susie", "attack");

// Heal or hurt a character
party_heal("susie", 50);
party_hurt("kris", 20);

// Heal the entire team
party_heal_all(100);

// Modify a stat directly
party_setdata("kris", "max_hp", 120);
```

!!! warning "The party can be full"
    `party_member_add` does not check the size of the party. How many members are drawn in
    battle is limited by `global.party_limit` (`party_length` in
    `scripts/party_scripts/party_scripts.gml`), and the original game's party is three.
    I have not tested adding a fourth.

## A scene where he leaves

Joining is in [Berto joins the party](../your-game/berto-joins.md). Leaving is the same
kind of cutscene with `party_member_kick`. For example, a stretched `o_trigger` the party
walks over ([Rooms and collision](../overworld/rooms-and-collision.md#triggers)), with
this Instance Creation Code:

```gml
// any room, o_trigger: Instance Creation Code
trigger_code = function() {
    if !party_contains("berto", true) || global.party_names[0] == "berto"
        exit

    cutscene_create()
    cutscene_player_canmove(false)
    cutscene_dialogue("{char(berto, 1)}* I have to go. See you!")
    cutscene_func(party_member_kick, ["berto"])
    cutscene_sleep(15)
    cutscene_player_canmove(true)
    cutscene_play()
}

trigger_exit_code = function() {
    triggered = false      // re-arm when the player leaves
}
```

The guard in the first line also checks that Berto is **not the leader** (the first entry of
`global.party_names`). I did not look at what kicking the leader does, so the scene refuses
to. `cutscene_create` ... `cutscene_play` and the other functions are explained in
[Cutscenes](../overworld/cutscenes.md).

## Starting the game with him in the party

The engine's default party is set in `o_world`'s Game Start event
(`objects/o_world/Other_2.gml`):

```gml
global.party_names = [   // <-- if you wish to change the default team members, change them here
    "kris", "susie", "ralsei"
]
```

Add `"berto"` there to start with him already in the party. A chapter of your own sets
its own default instead, with `save_entry_set_default("PARTY_NAMES", ...)`
([How the game starts, Step 2](../your-game/how-the-game-starts.md#step-2-register-your-chapter)). A saved game
has its own copy of `global.party_names` and overrides both.

!!! danger "Him as the leader"
    The **first** name in that list is the leader, the character you control. Putting
    `"berto"` first should make him the playable character, because the room's player
    marker creates the leader from `global.party_names[0]`
    (`objects/o_dev_playermarker/Other_4.gml`). I trust this part least: his collision
    mask, his Light World sprites and his climbing sprites (which fall back to Kris's)
    all matter much more when he is the one walking into walls. Try it, and expect to
    fix things.

## Checklist: a complete party member

Everything Berto needed, in order:

| | Chapter | What |
|---|---|---|
| ☐ | [A new character: Berto's sprites](../your-game/berto-sprites.md) | 4 directions × 4 frames, origin at the feet, a manual feet mask |
| ☐ | [Making Berto a party member](../your-game/berto-party-member.md) | `o_actor_berto`, `party_m_berto`, two registrations in `o_world`, face and voice |
| ☐ | [Berto joins the party](../your-game/berto-joins.md) | a scene with `party_member_add` |
| ☐ | [Berto's battle sprites](../your-game/berto-battle-sprites.md) | `battle_sprites`, three icons |
| ☐ | [Berto's stats, equipment and spell](../your-game/berto-stats.md) | stats, weapon, armour, a spell |
| ☐ | [Light World and Dark World](../overworld/light-and-dark-world.md#how-the-engine-picks-the-light-world-sprite) | optional `_light` sprites |
