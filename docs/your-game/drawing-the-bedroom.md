# Drawing the bedroom

!!! info "Before you begin"
    The bedroom must already work, including dialogue and collision. Download the bedroom artwork in this chapter or prepare your own PNGs at the listed native sizes.

At the end of [The bedroom](the-bedroom.md) the room works, but it is made of coloured
squares: a blue bed, an orange desk, a green door and a purple wall. This chapter is
where we draw the real things and put them in place of the squares.

Drawing and placing are two different jobs, and they can be done by two different people.
So the chapter is split the same way: one part about **drawing** a sprite in GameMaker's
own editor, and one part about **swapping** it into the room. No code changes. Everything the furniture *does* (the
text, the memory, the walls) stays exactly as the last chapter left it.

---

## What we are replacing

| Square now | New sprite | Size to draw | Used by |
|---|---|---|---|
| `spr_default_alt_3` × 2 × 3 (blue) | `spr_bedroom_bed` | 40 × 60 | `o_bedroom_bed` |
| `spr_default_alt_2` × 3 × 1 (orange) | `spr_bedroom_desk` | 60 × 20 | `o_bedroom_desk` |
| `spr_default_alt_4` × 2 × 2 (green) | `spr_bedroom_door` | 40 × 40 | `o_bedroom_door` |
| `spr_default_alt_1` × 16 × 3 (purple) | `spr_bedroom_wall` | 320 × 60 | the `walls` layer |
| the `Background` colour | `spr_bedroom_floor` | 20 × 20, repeated | the `Background` layer |

The sizes are the size of each square *after* scaling, so if you draw at exactly that
size, every position from the last chapter stays right. Each placeholder square has its
origin at the top-left corner (`sprites/spr_default_alt_1/spr_default_alt_1.yy:99-100`),
and a new sprite in GameMaker also starts with its origin at the top-left, so you do not
need to touch the origin either.

### Example drawings

To show what "drawn" means at these sizes, I made one example of each piece. This is the
bedroom from the last chapter with them in place, enlarged three times:

![The bedroom with the example sprites: striped wallpaper with a star poster and a
window, a door in the back wall, a bed with a blue blanket on the left, a desk with a
drawing under the window, and a wooden floor](../images/bedroom/preview/room_bedroom_x3.png)

They are examples, not the answer. Use them to see the size and the style, copy their
outline and shading, or start from one and change it. They are original drawings for this
book, not taken from DELTARUNE. The real-size files, ready to import into GameMaker, are
[`spr_bedroom_bed.png`](../images/bedroom/spr_bedroom_bed.png),
[`spr_bedroom_desk.png`](../images/bedroom/spr_bedroom_desk.png),
[`spr_bedroom_door.png`](../images/bedroom/spr_bedroom_door.png),
[`spr_bedroom_wall.png`](../images/bedroom/spr_bedroom_wall.png) and
[`spr_bedroom_floor.png`](../images/bedroom/spr_bedroom_floor.png). Each one is exactly the
size in the table, so the tip *Drawing somewhere else* in Step 1 works for them too:
create the sprite and use **Import** instead of **Edit Image**.

[Download the five bedroom sprites (.zip)](../downloads/drawing-the-bedroom.zip){ .md-button }

!!! warning "Do not draw over the placeholder squares"
    It is tempting to open `spr_default_alt_3` and paint the bed into it. Don't. The
    engine's own example rooms use those squares
    (`rooms/room_ex_light_world/room_ex_light_world.yy:21-23`), and an engine update
    would bring them back. Make new sprites with your own names.

---

## Step 0 — How big is one pixel?

The game draws a screen of **320 × 240 pixels** (`GAME_W` and `GAME_H`,
`scripts/game_info/game_info.gml:5-6`), and the camera shows exactly that much of the
room (`objects/o_camera/Create_0.gml:1-2`). The bedroom is 320 × 240 too, so **one pixel
you draw is one pixel of the game screen**. The window is bigger than that because the
whole screen is scaled up, but every pixel is scaled by the same amount.

Two numbers help to plan a drawing before you start:

- **Kris in the Light World is 19 × 38 pixels** (`spr_kris_down_light`,
  `sprites/spr_kris_down_light/spr_kris_down_light.yy:22` and `:93`). A 40 × 60 bed is a
  bit more than two Kris wide and one and a half Kris long. That is about right for a
  bed seen from above.
- **The room is 320 × 240, and the back wall takes the top 60.** That leaves a floor of
  320 × 180 for everything else.

The engine keeps pixels sharp when it scales the screen up: "interpolate colours between
pixels" is off in the game options (`options/windows/options_windows.yy:20`). So draw
with hard edges and flat colours. Soft brushes and blur turn into blotches.

!!! tip "The DELTARUNE look, in three rules"
    - **A dark outline** around each piece of furniture, one pixel wide.
    - **Seen from above and a little in front.** You see the top of the bed (pillow and
      blanket) and a thin strip of its front side at the bottom.
    - **Few colours.** Two or three shades per object: the colour, a darker one for the
      side and the shadow, and maybe a lighter one for a highlight.

---

## Step 1 — Draw the bed

This is the full walk-through. The other pieces are made the same way, so Step 3 only
gives their names and sizes.

1. In the **Asset Browser**, right-click your sprites folder → **Create → Sprite**, and
   name it **`spr_bedroom_bed`**. The sprite editor opens.
2. Make the canvas **40 × 60**. A new sprite does not start at that size: find the
   sprite's size at the top of the sprite editor, open the resize option there, and
   resize the **canvas** (not the image, since there is nothing to stretch yet) to
   width `40` and height `60`.
3. Leave the **Origin** at **Top Left**. Leave the **Collision Mask** at *Automatic*.
4. Click **Edit Image**. This opens the image editor, a small paint program inside
   GameMaker. Zoom in until each pixel is a big square you can click.
5. Draw. A plan that works at this size:
    - an outline around the whole 40 × 60 rectangle;
    - a pillow in the top 12 rows, lighter than the rest;
    - the blanket over the remaining area, with a fold line or a pattern;
    - the bottom 4 or 5 rows a darker shade: that is the side of the bed, the part
      that faces the camera.

    This is the example bed, eight times bigger so you can count the pixels:

    ![Example bed sprite, 40 by 60 pixels, enlarged eight times](../images/bedroom/preview/spr_bedroom_bed_x8.png)

6. Close the image editor's tab. The drawing is saved with the sprite.

!!! tip "Drawing somewhere else"
    If your artist prefers another program (a tablet app, or a free pixel editor),
    that works too: save a **PNG** at exactly 40 × 60, and in the sprite editor use
    **Import** instead of **Edit Image**. Keep the picture at its real size: a bed drawn
    at 400 × 600 and shrunk loses its outline.

---

## Step 2 — Swap it into the room

![A 20 by 20 placeholder scaled 2 by 3 occupies the same 40 by 60 room footprint as the new sprite at scale 1 by 1. Origin and separate collision block stay fixed.](../images/bedroom/preview/sprite-scale-swap.svg)


1. Open **`o_bedroom_bed`** and set its **Sprite** to **`spr_bedroom_bed`** instead of
   `spr_default_alt_3`. That is all the object needs.
2. Open **`room_bedroom`**, select the bed instance on the **`Instances`** layer, and set
   its **scale X** and **scale Y** back to **`1`**. In the last chapter the blue square
   was stretched 2 × 3; your drawing is already the right size, and stretching it would
   double every pixel sideways and triple it downwards.
3. Leave the bed's **`o_block`** on the **`collisions`** layer as it is.

**Test:** run, ++tab++ + ++r++, `room_bedroom`. The bed is your drawing, in the same
place. Kris stops against it on every side, and facing it and pressing ++z++ still shows
the two pages of text.

### Why nothing else had to change

- **What is drawn.** The bed draws whatever its sprite is: `o_ow_sign` descends from
  `o_ow_depthobj`, whose Draw event is `draw_self()`
  (`objects/o_ow_depthobj/Draw_0.gml:4`).
- **What stops Kris.** The bed is a wall by itself. `o_ow_sign`'s parent is
  `o_ow_interactable`, whose parent is `o_ow_depthobj`, whose parent is `o_block`
  (`objects/o_ow_depthobj/o_ow_depthobj.yy:16`), and `o_block` sets `collide = true`
  (`objects/o_block/Create_0.gml:1`). The player refuses to step into any `o_block`
  child with `collide` set (`objects/o_actor/Step_0.gml:178` and `:182`), using that
  child's collision mask. With an *Automatic* mask, that is the rectangle around the
  pixels you drew. The `o_block` from the last chapter covers the full 40 × 60 whatever
  the drawing's outline is, so the walkable floor stays the same shape even if the
  artist leaves an empty corner.
- **Who is in front.** Every `o_ow_depthobj` sets its depth from its `y`
  (`objects/o_ow_depthobj/Step_2.gml:1`), so whatever is lower on the screen is drawn
  in front. With the origin at the top-left, the bed's `y` is its top edge, and Kris's
  `y` is at the feet. Wherever Kris's feet are below the top of the bed, Kris is drawn in
  front of it. The one place they are not is the thin strip between the wall and the
  head of the bed, and there the bed *should* cover Kris. For furniture the character
  walks all the way around, like a table in the middle of a room, put the origin at the
  bottom instead, as the engine's own sign does: `spr_ow_sign` has its origin at the
  bottom centre (`sprites/spr_ow_sign/spr_ow_sign.yy:78-79`). Then move the instance
  down by the sprite's height, since its position is now its bottom edge.

---

## Step 3 — The desk and the door

Repeat Steps 1 and 2 for the other two pieces of furniture:

| Sprite | Canvas | Object | Instance scale |
|---|---|---|---|
| `spr_bedroom_desk` | 60 × 20 | `o_bedroom_desk` | back to `1` × `1` |
| `spr_bedroom_door` | 40 × 40 | `o_bedroom_door` | back to `1` × `1` |

Ideas for each, at these sizes:

- **The desk** is a thin shape, 60 × 20, seen from above. The drawing from the last
  chapter can sit on it as a small white rectangle with a few coloured pixels.
- **The door** stands in the back wall, so unlike the bed it is seen from the front:
  a tall rectangle with a frame, a handle on one side, and the bottom edge on the
  line where the floor starts.

The examples, eight times bigger:

![Example desk sprite, 60 by 20 pixels, with a drawing, a pencil and a book on it](../images/bedroom/preview/spr_bedroom_desk_x8.png)

![Example door sprite, 40 by 40 pixels, with two panels and a yellow knob](../images/bedroom/preview/spr_bedroom_door_x8.png)

**Test:** both still talk when you face them and press ++z++, and the desk still
remembers that you looked at the drawing.

!!! note "A taller desk"
    If the desk should show more, like a lamp or the back of the chair, draw it taller,
    say 60 × 40, and **move the instance up by the extra height**: from `(220, 60)` to
    `(220, 40)`. The bottom of the drawing then stays where the bottom of the square
    was. The extra part overlaps the back wall, and the desk is drawn over it, since
    the wall layer is at depth 600 and the desk sorts itself near −2000
    (`objects/o_ow_depthobj/Step_2.gml:1`). The desk's `o_block` stays where it is.

---

## Step 4 — The wall and the floor

The wall and the floor are not objects. They are pictures on layers, so they need no
code and no collision: the four `o_block` walls from the last chapter do that job.
Painting a wall does not create a wall
([Tiles and tilesets](../overworld/tiles-and-tilesets.md#building-a-room) explains why
the two are kept apart).

### The wall

1. Make **`spr_bedroom_wall`**, **320 × 60**, origin at the top-left. The bottom few rows
   can be a darker strip, the skirting board, so the line where the wall meets the floor
   is clear. Leave a plain area around `x` 140 to 180: the door covers it.
2. In `room_bedroom`, select the **`walls`** layer, delete the stretched purple square,
   and drag **`spr_bedroom_wall`** in at **`(0, 0)`**, scale **`1`** × **`1`**.

The example wall, three times bigger. The door covers the plain middle, and the window
sits above where the desk goes:

![Example wall sprite, 320 by 60 pixels, with striped wallpaper, a star poster, a window
and a dark skirting board](../images/bedroom/preview/spr_bedroom_wall_x3.png)

### The floor

A floor is the same small pattern over and over, so you draw one tile and let the layer
repeat it.

1. Make **`spr_bedroom_floor`**, **20 × 20**: a piece of wooden floor, or carpet. Check
   that its right edge matches its left edge and its bottom matches its top, so the
   repeats join without a visible seam. In the example, eight times bigger, the planks
   line up at the edges:

    ![Example floor tile, 20 by 20 pixels, wooden planks](../images/bedroom/preview/spr_bedroom_floor_x8.png)
2. Select the **`Background`** layer. Set its **Sprite** to `spr_bedroom_floor` and tick
   **Horizontal Tile** and **Vertical Tile**. The engine's `room_ex_infinity_room` uses
   the same settings for its background
   (`rooms/room_ex_infinity_room/room_ex_infinity_room.yy:82`: `htiled` and `vtiled`
   true).
3. Set the layer's **Colour** back to **white**. In the last chapter it was a brown
   floor colour; with a sprite on the layer, that colour tints the sprite instead of
   filling the background, and a brown tint makes the floor almost black.

**Test:** the whole room is drawn: wall, door, bed, desk, floor. Walk around the edges
once more; nothing about where Kris can go has changed.

!!! tip "One picture instead"
    If your artist would rather paint the floor and the wall as one scene, make a single
    **320 × 240** sprite, put it on the `Background` layer **without** tiling, and delete
    the wall from the `walls` layer. The furniture must stay separate objects, because it
    talks and sorts itself in front of and behind the character.

---

## Step 5 — The character (optional)

The one waking up in the bedroom is still Kris, in Kris's Light World sprites, because
you are testing with Kris alone ([The bedroom, Step 7](the-bedroom.md#step-7-wake-up-alone)). The next startup chapter makes this the default for new files. Drawing your
own main character is a bigger job, and it has its own chapters later in this part:

- [A new character](berto-sprites.md): the four directions, origin at the feet,
  and the collision box;
- [Light World and Dark World](../overworld/light-and-dark-world.md#how-the-engine-picks-the-light-world-sprite):
  the `_light` versions, which is what the bedroom shows;
- [Making Berto a party member](berto-party-member.md): registering the
  character, so that its name can go into that `["kris"]` list.

Unlike the furniture, a character's origin goes at the **feet**, not the top-left
corner. The furniture can keep the top-left because the character never walks all the
way around it (see *Who is in front* in Step 2); a character walks around everything.

---

## Testing checklist

- [ ] The bed, desk, door, wall and floor are your drawings, with sharp pixels.
- [ ] Nothing is stretched: every furniture instance is at scale `1` × `1`.
- [ ] The floor repeats with no visible seams, and it is not tinted brown.
- [ ] Kris stops at the bed, the desk, the wall and the room's edges, exactly as before.
- [ ] Kris is drawn in front of the bed and the desk when standing next to them.
- [ ] The bed, desk and door still show their text, and the desk still remembers.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The drawing is blurry or its pixels are huge and uneven | The instance still has the scale from the last chapter; set it back to `1` × `1` |
| The bed appears higher or further left than where it should be | The sprite's origin is not Top Left, or the canvas is a different size from the table |
| The floor is very dark | The `Background` layer's **Colour** is still the brown from the last chapter |
| The floor shows lines between tiles | The tile's edges do not match, or the sprite is not exactly 20 × 20 |
| Kris stops before reaching a piece of furniture | The drawing is bigger than the square was, and its own mask now blocks earlier (see *What stops Kris* in Step 2) |
| A piece of furniture is a grey 20 × 20 square | The object's **Sprite** points to a sprite that was renamed or deleted |

I checked everything here against the engine's source and its example rooms, but I have
not drawn these sprites in GameMaker. The sprite editor's buttons move between
GameMaker versions, so if the resize option in Step 1 or the background settings in
Step 4 are not where I describe them, look for the same setting nearby, and please tell
me so I can fix the chapter.

---

## Left for later

- **Two frames.** A clock with a blinking colon, or a TV glowing in the corner, is a
  sprite with two frames. Objects play their frames on their own; keep furniture that
  should not move at one frame.
- **Kris in bed.** Still waiting, as in the last chapter: it needs a lying-down sprite of
  the character, which is character work.
- **A Light World tileset.** For bigger rooms, such as the rest of the house, painting
  with a tileset is faster than drawing a whole wall picture per room.
  [Tiles and tilesets](../overworld/tiles-and-tilesets.md) is the starting point.


!!! success "Checkpoint — Chapter 5"
    Re-enter the bedroom. Check each sprite, the wall and floor, and repeat the bed/desk/door interactions. A visual replacement must not change dialogue or collision. Keep the original object names.

    Once this passes, [save a progress checkpoint](../getting-started/installation.md#saving-your-progress).

## Next

The room looks like a bedroom now. If you want accented dialogue, follow [Fonts and accents](../getting-started/fonts-and-accents.md) (optional); otherwise go directly to [How the game starts](how-the-game-starts.md).
