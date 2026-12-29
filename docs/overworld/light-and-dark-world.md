# Light World and Dark World

!!! info "Before you begin"
    Use the working bedroom and sanctuary; do not modify the actual story's fall transition. Make a checkpoint before temporarily switching the sanctuary's world.

DELTARUNE has two worlds. The **Light World** is the everyday one: a town, a school, a
house, Kris in a green sweater. The **Dark World** is the strange one under it, where
the fights happen and everyone looks like a hero. The tlDR Engine knows both, and a room
says which one it belongs to.

This chapter is short. It explains what decides the world of a room, what changes when
the world changes, and how sprites and items follow along. It ends with a room you
already have shown in the Light World.

---

## What makes a room a Light World room

To make any room a Light World room:

1. Place **`o_dev_world`** on the `Instances` layer.
2. Open its **Variable Definitions** in the Inspector.
3. Set **`world`** to **`WORLD_TYPE.LIGHT`**.

When the room loads, `o_dev_world` calls `world_switch(WORLD_TYPE.LIGHT)` (`scripts/misc/misc.gml:287`), which sets `global.world` and calls `convert_leader_equipment()` only if the world actually changes. From then on, the rest of the engine reads `global.world`:

- Party sprites switch to their `_light` variants, e.g. `spr_kris_down_light` (`scripts/party_scripts/party_scripts.gml:268`).
- Items with an `lw_counterpart` are converted (`scripts/misc/misc.gml:250`).
- The pause menu opens `o_ui_menu_lw` instead of the Dark World menu.

`world_switch` does **not** remove anyone from the party. Who follows Kris in the Light World is still `global.party_names`; use `party_member_kick` if a scene needs Kris alone.

---

## What changes in the Light World

When you switch between worlds, the engine changes these rules and looks:

| Feature | Dark World (`WORLD_TYPE.DARK`) | Light World (`WORLD_TYPE.LIGHT`) |
|---|---|---|
| **Kris Appearance** | Blue skin, silver armor, cape | Striped green sweater, brown skin |
| **Pause Menu** | Full `o_ui_menu` (ITEMS, EQUIP, POWER, CONFIG) | Minimal `o_ui_menu_lw` (ITEM, STAT, CELL, CONFIG) |
| **Stats Display** | HP, Attack, Defense, Magic, TP Bar | HP, LV, EXP, Next, Guts |
| **Equipment** | Magic Swords, Axes, Scarves, Ribbons | School Pencils, Wristwatches, Bandages |
| **Walking speed** | 2 pixels per frame | 3 pixels per frame (`objects/o_actor/Create_0.gml:15`) |
| **Text box** | Dark World frame (`scripts/misc/misc.gml:91-103`), text with a shadow | White frame around black (`scripts/misc/misc.gml:105-106`), no shadow (`objects/o_text_typer/Create_0.gml:13`) |

---

## How the engine picks the Light World sprite

In a Light World room the engine adds `_light` to the end of every party sprite name it
looks for (`party_m_get_cardinal` in `scripts/party_scripts/party_scripts.gml`). For Kris:

| Dark World | Light World |
|---|---|
| `spr_kris_down` | `spr_kris_down_light` |
| `spr_kris_up` | `spr_kris_up_light` |
| `spr_kris_left` | `spr_kris_left_light` |
| `spr_kris_right` | `spr_kris_right_light` |

![World sprite selection: the room sets global.world, Dark uses the normal sprite and Light first tries the light suffix, falling back to the normal sprite if needed](../images/overworld/preview/world-sprite-lookup.svg)

The engine's other Light World sprites follow the same naming (`spr_noelle_down_light`,
...). Per the comment on `asset_get_index_state` (`scripts/custom/custom.gml`), if the
`_light` sprite **does not exist, the normal sprite is used instead**. So a character of
your own, such as the Berto of [Part 2](../your-game/berto-sprites.md), looks the same in
both worlds until you draw his `_light` versions. If you do, follow the same rules as his
Dark World sprites (4 frames, the same ground anchor at the feet, Fps 4) and add `_light` to each name. Start with **Bottom Centre**, then enter the exact X and Y for your character; see [sprite origins](../getting-started/gamemaker-basics.md#sprite-origins-and-strips).
Light World characters are usually drawn smaller and plainer: the engine's are the
school-day versions of the characters.

---

## Try it: your first room, in the Light World

1. In `room_sanctuary` from [The sanctuary](your-first-room.md), select the
   **`o_dev_world`** instance and, in the **Inspector**, open its *Variable
   Definitions*. Set **`world`** to **`WORLD_TYPE.LIGHT`**.
2. Run, go to the room with ++tab++ + ++r++, and walk.

Kris and Susie switch to their Light World sprites. Ralsei has none in the engine, so
he looks the same: that is the fallback above. The pause menu (++c++) is the small Light
World one. Set `world` back to `WORLD_TYPE.DARK` when you are done.

---

## Equipment in the Light World

When the world changes, `convert_leader_equipment()` reads the **leader's** Dark World weapon and armour and uses their `lw_counterpart` to populate separate Light World equipment slots (`global.lw_weapon` and `global.lw_armor`). It does not delete the Dark World equipped items. An item whose `lw_counterpart` is `undefined` has no conversion defined; an already-populated Light World slot is not necessarily cleared.

This only matters for the leader. When a character of your own leads, give their items a
counterpart, for example the engine's `item_w_lw_pencil`:

```gml
// inside the weapon's constructor, in your own items script
lw_counterpart = item_w_lw_pencil
```

`lw_counterpart` is a **script reference**, not a string: write `item_w_lw_pencil`, not
`"item_w_lw_pencil"`.

The reverse item mapping is `dw_counterpart`, on the Light World item. The engine uses it when converting items in `global.lw_items` on entry into the Dark World. Do not assume that changing the equipped Light World weapon automatically replaces the equipped Dark World weapon: the slots and inventory are separate.

![Two item constructors reference each other through lw_counterpart and dw_counterpart, while the engine uses separate Light World equipment and inventory](../images/overworld/preview/item-counterparts.svg)

The definitions look like this:

```gml
// Dark World Item definition
function item_w_spookysword() : item_weapon() constructor {
    name = ["Spookysword"];
    stats = { attack: 2 };
    
    // Automatically transforms into this item when entering the Light World
    lw_counterpart = item_w_lw_halloween_pencil;
}

// Light World Item definition
function item_w_lw_halloween_pencil() : item_weapon() constructor {
    name = ["Halloween Pencil"];
    stats = { attack: 1 };
    
    // Defines the Dark World counterpart for inventory conversion
    dw_counterpart = item_w_spookysword;
}
```

---

## Common problems

| Symptom | Likely cause |
|---|---|
| A character looks the same in the Light World | The `_light` sprites do not exist or are misspelled (this is the fallback, not an error), or the room's `world` variable is not `WORLD_TYPE.LIGHT` |
| An item does not acquire a Light World version | Its `lw_counterpart` is `undefined` |
| The big Dark World menu opens in a Light World room | The room's `o_dev_world` still has `world` set to `WORLD_TYPE.DARK` |


!!! success "Checkpoint — Chapter 25"
    Compare menu and actor sprites in LIGHT and DARK; restore `WORLD_TYPE.DARK` in the sanctuary immediately. The bedroom must remain LIGHT, the caves DARK, and Berto's existing equipment intact.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

Part 5 starts with [How a fight works](../battle-system/overview.md), then you will build a second enemy for the same game.
