# A quick course in pixel art

Part 5 asks you to draw a bedroom, a character, an enemy and a save point. This appendix
is the short course to read before (or while) you do that. It covers only what this kind
of game needs: small sprites seen from above, a few colours, a dark outline, walking in
four frames, and a battle pose. It will not make you an artist, but it will make your
drawings fit the engine and look like they belong in the same game.

Every picture here is an original example made for this book, not taken from DELTARUNE or
any other game. The real-size files are linked in each section, ready to import into
GameMaker, and you can download all of them at once:

[Download the pixel art examples (.zip)](../downloads/pixel-art.zip){ .md-button }

!!! info "How to use this appendix"
    Each section is one idea with one example. Read it in order the first time; after
    that, the [checklist](#checklist) at the end is enough. The sections point to the
    chapters where you use each idea.

---

## 1. How big is a pixel?

The game draws a screen of **320 × 240 pixels** (`GAME_W` and `GAME_H`,
`scripts/game_info/game_info.gml:5-6`) and scales the whole screen up to fit the window.
So **one pixel you draw is one pixel of the game screen**, and you draw everything at the
size it appears, never bigger.

The scaling keeps pixels sharp, because "interpolate colours between pixels" is off
(`options/windows/options_windows.yy:20`). That decides the style for you: hard edges,
flat colours, no soft brushes. A blurred edge turns into a row of muddy in-between
colours.

These are the sizes to plan with, all read from the engine's own sprites:

| What | Size in the engine | Where it comes from |
|---|---|---|
| The screen | 320 × 240 | `scripts/game_info/game_info.gml:5-6` |
| A floor or wall tile | 20 × 20 | `tilesets/tile_ex_ow_city/tile_ex_ow_city.yy:31` and `:34` |
| A character walking (Kris) | 19 × 38 | `sprites/spr_kris_down/spr_kris_down.yy:103` and `:22` |
| A character in battle (Kris standing) | 36 × 38 | `sprites/spr_bkris_idle/spr_bkris_idle.yy:99` and `:24` |
| An enemy (Virovirokun) | 48 × 58 | `sprites/spr_e_virovirokun_idle/spr_e_virovirokun_idle.yy:99` and `:24` |
| A save point | 20 × 19 | `sprites/spr_ow_save/spr_ow_save.yy:99` and `:24` |
| A sign | 20 × 20 | `sprites/spr_ow_sign/spr_ow_sign.yy:89` and `:19` |
| The party icon in battle | 35 × 24 | `sprites/spr_ui_kris_icon/spr_ui_kris_icon.yy:89` and `:19` |

Two things to notice:

- **A character is about two tiles tall and one tile wide.** That is the scale of the
  whole world: a door is two tiles tall, a bed two tiles wide and three long (see
  [Drawing the bedroom](../your-game/drawing-the-bedroom.md#what-we-are-replacing)).
- **Faces in the text box are drawn at the same pixel size.** The interface works on a
  640 × 480 canvas (`scripts/game_info/game_info.gml:7`), twice the screen, but the text
  box draws faces at scale 2 (`objects/o_text_typer/Create_0.gml:17` and `:117`,
  `objects/o_text_face/Draw_64.gml:4-6`). So a face is drawn at 1 × too, with pixels the
  same size as everything else.

!!! tip "Turn the grid on"
    Whatever editor you use, show a pixel grid and zoom to 800 % or more. You should be
    clicking single squares, not painting strokes.

---

## 2. A small palette

A **palette** is the fixed set of colours you allow yourself. Few colours, chosen once and
reused everywhere, is the single thing that makes drawings by different people look like
one game.

This is the palette of the examples in this appendix: **16 colours**.

![The example palette in six rows: outline and white; two skin tones; three yellows; three
teals; three greens; three browns](../images/pixel-art/preview/palette_ramps.png)

It is built from **ramps**: each material gets three shades, light, mid and dark.

- **The mid shade** is the colour of the thing.
- **The dark shade** is the side away from the light, and shadows.
- **The light shade** is the side facing the light, and highlights.
- **The outline** is not pure black but a very dark purple. Pure black looks harsher
  and hides the dark shades next to it.

The one trick that makes a ramp look alive is **hue shifting**. Do not only make the
colour darker: move the dark shade a little towards blue or purple, and the light shade a
little towards yellow. Compare the two yellow ramps below. The top one only gets darker
and goes muddy brown; the bottom one is the palette's ramp, and its dark shade reads as
orange in shadow:

![Two yellow ramps: on top, the same yellow made darker, ending in a dull brown; below,
the palette's ramp, from pale yellow to yellow to a reddish orange](../images/pixel-art/preview/hue_shift.png)

The palette as files: [`handbook_palette.png`](../images/pixel-art/handbook_palette.png)
(one pixel per colour, 16 × 1) and
[`handbook_palette.gpl`](../images/pixel-art/handbook_palette.gpl) (a GIMP palette, which
most pixel editors can load; see [section 11](#11-free-tools)).

!!! tip "Rules of thumb"
    - **Three to five colours per object**, plus the outline.
    - **Reuse ramps across objects.** The brown of the wooden crate can be the hair of a
      character; the green of the grass can be an enemy. That is what ties a scene together.
    - **Add a colour only when you need a new material,** and then add its whole ramp.

---

## 3. Outline, light and shadow

Every object in this kind of game is drawn the same way, in four steps. Here is a crate,
20 × 20 (one tile), eight times bigger:

![A crate drawn in four steps: a flat brown square; the same square with a dark outline
and a line between the top and the front; the top in light brown with a seam, the front
in brown with dark plank lines and a dark bottom; the final crate with pale nail heads in
the corners and a light left edge](../images/pixel-art/preview/crate_steps_x8.png)

1. **The shape,** in one flat colour. If the shape does not read as a crate now, no
   amount of shading will fix it.
2. **The outline,** one pixel wide, in the outline colour. Here it also separates the top
   of the crate from its front.
3. **Light and shadow.** The light comes from the **top left**, always, for every sprite
   in the game. So the top face is the light shade, the front face is the mid shade, and
   the bottom rows and the plank seams are the dark shade.
4. **Details last:** a few highlight pixels (the nails) and a light edge on the side that
   faces the light.

The view matters too. Rooms are seen **from above and a little in front**: you see the top
of a thing and a strip of its front. The top is the lighter face, the front the darker one.
The [bedroom's bed and desk](../your-game/drawing-the-bedroom.md#step-1-draw-the-bed) are
drawn this way.

The crate as a file: [`spr_px_crate.png`](../images/pixel-art/spr_px_crate.png).

!!! warning "Avoid pillow shading"
    Shading every shape darker around its edges and lighter in the middle, whatever the
    light, is called *pillow shading*. It makes things look puffy and flat at the same time.
    Pick the light's direction and shade by it.

---

## 4. Clean lines

At this size a line is a row of single pixels, and small mistakes show. Two lines, eight
times bigger: the same curve, clean on the left and jagged on the right.

![Two curves made of single pixels. The left one steps smoothly: runs of 4, 3, 2, 1
pixels and then down. The right one has corners where two pixels touch in an L shape,
and runs of uneven length](../images/pixel-art/preview/lines_x8.png)

What makes the left one clean:

- **Runs get shorter (or longer) steadily:** 4, 3, 2, 1, 1, then 2, 3, 4 downwards. Jumps
  such as 4, 1, 3 look like steps.
- **Pixels touch at corners, not along sides.** Wherever a run ends, the next one starts
  one pixel diagonally away. An extra pixel tucked into the corner (an **L shape**) makes
  the line look thicker at that point.
- **No lone pixels** sticking out of a shape. A single pixel reads as a mistake, not as
  roundness. Look at the widest row of a circle or an oval: that is where they appear.

---

## 5. A character

A walking character is the hardest thing in Part 5, so it gets three sections. The
example is a character in a yellow raincoat, 20 × 40, the same frame as Kris. Here it is
in three stages, six times bigger:

![The character in three stages: a dark blue silhouette; the same with an outline and
flat colours (brown hair, skin, a yellow raincoat, teal trousers, brown boots); and the
finished one with light and dark shades](../images/pixel-art/preview/walker_stages_x6.png)

1. **Silhouette first.** Fill the shape in one colour and look at it small. A big head,
   about a third of the height, reads as a character from far away and leaves room for a
   face. Arms close to the body are easier to animate.
2. **Outline and flat colours.** One mid colour per part: hair, skin, coat, trousers,
   boots. The eyes are two pixels of the outline colour; at this size that is a face.
3. **Shading.** The light shade on the left of each part, the dark one on the right and
   under the hair and the chin, as in section 3.

Two rules the engine adds:

- **The origin goes at the feet,** horizontally centred on the bottom row: `10, 39` on a
  20 × 40 sprite. Kris's is `10, 37` on 19 × 38
  (`sprites/spr_kris_down/spr_kris_down.yy:92-93`). [A new
  character](../your-game/berto-sprites.md#do-all-characters-need-the-same-size) explains
  why, and how the collision box is set.
- **Leave the top row empty** or keep the hair inside the frame: everything outside the
  canvas is cut.

---

## 6. Making it walk

A walking sprite has **4 frames**, and the engine plays the base game's walks at
**4 frames per second** (Kris: four frames at
`sprites/spr_kris_down/spr_kris_down.yy:15-18`, speed at `:65`). Here are the example's four
sprites, one per row (down, up, right, left), frames 0 to 3:

![The character walking in four directions, four frames each. In the front and back views
one foot is raised in frames 1 and 3 and the arms are of different lengths; in the side
views the legs stride apart in frames 1 and 3 and the arm swings back, then
forward](../images/pixel-art/preview/walker_all_x6.png)

And moving, eight times bigger:

![The character walking towards the camera](../images/pixel-art/preview/walker_down_x8.gif)
![The character walking to the right](../images/pixel-art/preview/walker_right_x8.gif)

Sixteen frames sounds like a lot, but most of them are copies:

- **Frame 0 is standing,** and **frame 2 is a copy of frame 0.** The engine shows frame 0
  when the character stops.
- **The arms swing against the legs.** When one leg steps out, the arm on that side goes
  back and the other comes forward, as people do when they walk. It is a small change,
  one to three pixels, but without it the character looks stiff.
- **Front and back views:** frame 1 raises the left foot two pixels; frame 3 raises the
  right one. The arm on the side of the raised foot gets one pixel longer, and the other
  two pixels shorter: an arm that swings towards the camera looks shorter. Only the
  hands move; the shoulders stay where they are.
- **Up is down with the face covered by hair,** and the coat buttons removed.
- **Right** strides the legs apart in frames 1 and 3. The leg further from the camera is a
  shade darker, and frame 3 swaps the two legs' colours, so the other leg looks in front.
  The near arm swings from the shoulder: each row moves a little more than the one above,
  so the hand ends two pixels back in frame 1 and two pixels forward in frame 3. Where the
  arm was, paint the coat again.
- **Left is right mirrored** (in GameMaker's image editor, *Image* → *Mirror*). Mirroring
  also moves the light to the other side, which almost nobody notices at this size; fix the
  hair highlight by hand if it bothers you. On a 20-pixel-wide sprite the origin moves from
  `x = 10` to `x = 9`.

The files are strips of four frames:
[`spr_px_walker_down_strip4.png`](../images/pixel-art/spr_px_walker_down_strip4.png),
[`spr_px_walker_up_strip4.png`](../images/pixel-art/spr_px_walker_up_strip4.png),
[`spr_px_walker_right_strip4.png`](../images/pixel-art/spr_px_walker_right_strip4.png) and
[`spr_px_walker_left_strip4.png`](../images/pixel-art/spr_px_walker_left_strip4.png).

!!! tip "Check a walk without the engine"
    Most pixel editors have an animation preview. Set it to 4 frames per second and watch
    it small, at real size. If a frame jumps, it is usually because the body moved by
    accident between frames: copy the body from frame 0 and change only the legs and the
    arms.

---

## 7. The battle sprite

In a battle the party stands on the left and faces **right**, so a battle sprite starts
from the right-facing standing pose. The engine's are bigger than the walking ones (Kris:
36 × 38 against 19 × 38) because a battle pose spreads out: a weapon, a wide stance, a
cape. Give your canvas room for that. The example is 24 × 40, with four free columns in
front for a weapon.

The idle animation is **two frames**: the second is the first with the upper body one
pixel lower, so the character seems to breathe. The engine plays Kris's idle at 6 frames
per second (`sprites/spr_bkris_idle/spr_bkris_idle.yy:67`).

![The character's battle idle, two frames side by side: the second has the head and coat
one pixel lower](../images/pixel-art/preview/bwalker_idle_x8.png)
![The character breathing in battle](../images/pixel-art/preview/bwalker_idle_x8.gif)

The file: [`spr_px_bwalker_idle_strip2.png`](../images/pixel-art/spr_px_bwalker_idle_strip2.png),
origin `10, 39`. Hurt, defeat and the attack are built the same way, by moving parts of
this pose; [Berto's battle sprites](../your-game/berto-battle-sprites.md#an-example-set-to-start-from)
walks through all of them.

---

## 8. Floors and walls that repeat

A floor is one 20 × 20 tile repeated across the room, so its edges have to meet: the right
edge must continue into the left edge, and the bottom into the top. Here is a grass tile,
and the same grass repeated 3 × 3, twice. On the left the tile was drawn to wrap; on the
right it was drawn with a darker border and with tufts cut at the edge, and the grid shows:

![Two areas of grass, each nine tiles. The left one looks like one lawn. The right one
shows dark lines between the tiles and tufts cut in half](../images/pixel-art/preview/grass_tiled_x4.png)

How to draw a tile that wraps:

- **Never draw a frame around it.** A floor has no edges; the room's walls do.
- **When a detail crosses an edge, finish it on the opposite edge.** A tuft that leaves the
  right side comes back in on the left, at the same height.
- **Spread the details unevenly** inside the tile. A detail in the same place in every tile
  makes a pattern of rows you notice at once.
- **Test it repeated,** at least 3 × 3, before you use it. Most editors have a tile
  preview mode; if yours does not, paste it nine times on a bigger canvas.

The tile, eight times bigger, and as a file:
[`spr_px_grass.png`](../images/pixel-art/spr_px_grass.png).

![The grass tile, 20 by 20, with light green tufts, dark shadows under them and two white
flowers](../images/pixel-art/preview/grass_x8.png)

Walls are the same idea in one direction only: a wall strip repeats sideways, so only its
left and right edges must meet. The bottom few rows of a wall should be a darker strip
(the skirting board, or the foot of a cave wall), so the eye sees where the floor starts.
[Drawing the bedroom](../your-game/drawing-the-bedroom.md#step-4-the-wall-and-the-floor)
places a floor tile and a wall in a room.

---

## 9. Simple animation

Most of the life in this kind of game comes from tiny loops of two to four frames: a
character breathing, a save point shining, an enemy bobbing. The engine's speeds are a
good guide:

| Sprite | Frames per second | Where |
|---|---|---|
| Walking (Kris) | 4 | `sprites/spr_kris_down/spr_kris_down.yy:65` |
| Battle idle (Kris) | 6 | `sprites/spr_bkris_idle/spr_bkris_idle.yy:67` |
| Enemy idle (Virovirokun) | 6 | `sprites/spr_e_virovirokun_idle/spr_e_virovirokun_idle.yy:67` |
| Save point | 6 | `sprites/spr_ow_save/spr_ow_save.yy:67` |
| Battle attack (Kris) | 10 | `sprites/spr_bkris_attack/spr_bkris_attack.yy:68` |
| A sign (does not move) | 0 | `sprites/spr_ow_sign/spr_ow_sign.yy:62` |

A good first animation for an enemy is **squash and stretch**: four frames of a blob,
32 × 24, at 6 frames per second.

![A green blob in four frames: normal, squashed flat and wide, normal, and stretched tall
and narrow](../images/pixel-art/preview/blob_idle_x8.png)
![The blob bouncing in place](../images/pixel-art/preview/blob_idle_x8.gif)

What makes it work:

- **The bottom stays on the ground.** Every frame touches the same bottom row, so the blob
  bounces in place instead of floating. Put the origin there too: `16, 22`.
- **It keeps its size.** Wider means shorter, taller means narrower. If it only grows, it
  looks like it is inflating.
- **Frames 0 and 2 are the same,** like the walk: the loop goes normal, squash, normal,
  stretch.
- **The face moves with the body** but keeps its shape: the eyes are the same two pixels
  in every frame, just higher or lower.

The file: [`spr_px_blob_idle_strip4.png`](../images/pixel-art/spr_px_blob_idle_strip4.png).
[The first fight](../your-game/the-first-fight.md) shows how an enemy's idle, hurt and
spare sprites are wired in.

!!! tip "Other two-frame loops worth trying"
    A blink (the eyes closed for one frame, shown rarely), a flame or a screen that
    flickers between two shades, a glint that moves across a crystal in four frames.

---

## 10. Exporting and importing

When the drawing is finished, it has to reach GameMaker unchanged.

1. **Save as PNG.** Never JPG: JPG blurs the edges and adds colours that are not in your
   palette.
2. **Keep the background transparent.** A white background becomes a white box around the
   sprite in the game.
3. **Export at real size, 1 ×.** Many editors offer to scale on export; leave it at 100 %.
   A sprite exported at 2 × is twice as big in the game, and scaling it back down in
   GameMaker blurs it.
4. **Animations as a strip.** Put the frames side by side, same size each, and name the
   file with `_strip` and the number of frames, as in `spr_px_walker_down_strip4.png`.
5. **In GameMaker:** create the sprite (**Create → Sprite**), click **Import** and pick the
   file. GameMaker cuts a file whose name ends in `_strip4` into 4 frames; if your version
   does not, use *Image* → *Import Strip Image* in the sprite editor and say 4 frames.
6. **Set the origin and the speed** in the sprite editor: the origin as each chapter says
   (top-left for furniture, the feet for characters), and the frames per second from the
   table in section 9. GameMaker stores the speed in the sprite's file, as
   `playbackSpeed` (`sprites/spr_kris_down/spr_kris_down.yy:65`).

I have not imported these particular files into GameMaker myself; if a step's button is
not where I describe it, look for the same option nearby.

---

## 11. Free tools

GameMaker's own image editor is enough for everything in this book, and it saves straight
into the project. If you prefer a separate program, these are free:

| Tool | Where it runs | Notes |
|---|---|---|
| GameMaker's image editor | inside GameMaker | No exporting at all; layers and a mirror command |
| [Piskel](https://www.piskelapp.com) | in the browser | Nothing to install; good animation preview; exports strips |
| [LibreSprite](https://github.com/LibreSprite/LibreSprite) | Windows, macOS, Linux | Layers, animation timeline, loads `.gpl` palettes |
| [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) | Windows, macOS, Linux, browser | Layers, animation, a tile mode to test repeating tiles |

[Aseprite](https://github.com/aseprite/aseprite) is the most used pixel art editor and is
worth knowing about, but it is paid when you download it ready to run.

Whichever you pick, load the palette from [section 2](#2-a-small-palette) first, so that
the colours you click are the book's colours.

---

## Practice

Short exercises, each about half an hour, in the order of Part 5:

1. **A crate of your own** (section 3): 20 × 20, light from the top left, one material.
   Then the same crate as a metal box, changing only the ramp.
2. **A floor tile** (section 8): stone, carpet or wood. Test it 3 × 3.
3. **A recolour** (section 2): take the example character and give it a coat from
   another ramp. If it still looks right, your palette works.
4. **A character standing** (section 5): your own, 20 × 40, front view, silhouette first.
5. **Its walk** (section 6): the four directions, legs first, then the arms swinging against them.
6. **A blob or a ghost** (section 9): four frames of squash and stretch, or a two-frame
   float of one pixel up and down.

---

## Checklist

- [ ] Drawn at real size, with the grid on; nothing scaled.
- [ ] Colours from one palette; three to five per object plus the outline.
- [ ] Ramps shift hue: dark shades lean blue or purple, light shades lean yellow.
- [ ] A one-pixel outline in a very dark colour, not pure black.
- [ ] Light from the top left on every sprite.
- [ ] Lines without L corners; no lone pixels.
- [ ] Characters about 20 × 40, origin at the feet; furniture origin at the top-left.
- [ ] Walks: 4 frames, frame 2 = frame 0, arms swinging against the legs, 4 frames per second.
- [ ] Floor tiles 20 × 20, tested 3 × 3, without a border.
- [ ] Saved as PNG with a transparent background; strips named `_stripN`.

---

## Common problems

| Symptom | Likely cause |
|---|---|
| The sprite looks blurry in the game | It was exported scaled and shrunk again, or saved as JPG |
| A white box around the sprite | The background was not transparent when it was saved |
| The character slides or sinks while walking | The origin is not on the same feet row in every frame, or the body moved between frames |
| The walk stutters | The strip was cut into the wrong number of frames, or frame 2 is not a copy of frame 0 |
| The floor shows lines between tiles | The tile has a border, or a detail stops at one edge without coming back on the other |
| Everything looks muddy | Too many colours, or dark shades made only darker (no hue shift) |
| Two sprites look like they come from different games | Different palettes, outline colours or light directions |

## Back to the game

The places in the book where you draw:

- [Drawing the bedroom](../your-game/drawing-the-bedroom.md): furniture, a wall and a floor tile.
- [A new character: Berto's sprites](../your-game/berto-sprites.md): walking in four directions.
- [Berto's battle sprites](../your-game/berto-battle-sprites.md): the battle poses and the attack.
- [The first fight](../your-game/the-first-fight.md): an enemy and its animations.
- [A save point and music](../your-game/save-and-music.md): an animated save crystal.
