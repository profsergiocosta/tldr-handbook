# A quick course in pixel art

Part 2 asks you to draw a bedroom, a character, an enemy and a save point. This appendix
is a practical course to read before (or while) you do that. Start with a small drawing
at the game's real resolution, then build a character, an animation and a room. Along the
way, learn how to give those drawings a shared visual identity.

The pictures are original examples made for this handbook. The simple exercises use a
16-colour practice palette; examples from Part 2 show how these ideas can be developed
into more elaborate game art. Download the real-size exercise files and import those,
not the enlarged illustrations.

[Download the pixel art examples (.zip)](../downloads/pixel-art.zip){ .md-button }

!!! info "How to use this appendix"
    Work through the four parts in order the first time. Draw your own version alongside
    each example, then use the [checklist](#checklist) when making new assets.
    The dimensions and playback speeds are conventions used by this tutorial and the
    engine's example sprites, not universal rules of pixel art.

## Part I — Pixel art fundamentals

### 1. Resolution, scale and the pixel grid { #1-how-big-is-a-pixel }

The game draws a screen of **320 × 240 pixels** (`GAME_W` and `GAME_H`,
`scripts/game_info/game_info.gml:5-6`) and scales the whole screen up to fit the window.
For sprites drawn at scale 1, **one source pixel corresponds to one game-screen pixel**.
Draw the sprite at its intended size for this tutorial.

The scaling keeps the hard edges typical of pixel art because "interpolate colours
between pixels" is off (`options/windows/options_windows.yy:20`). Use a one-pixel
pencil rather than a soft brush. A whole-number zoom (2 ×, 3 ×, 4 × and so on) keeps displayed pixels
even; a fractional scale can make some pixels wider than others even with interpolation off.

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

#### Work at two scales

At high zoom you edit individual pixels; at 1 × you judge whether the sprite reads
clearly. Switch between them often. A detail that looks crude enlarged may be exactly
right at its intended size. If you cannot recognise the object at 1 ×, simplify the
larger shapes rather than adding detail.

A four-frame 20 × 40 character is drawn as an 80 × 40 strip, but each frame is still
20 × 40. Do not import an enlarged preview or one with gaps between frames.

### 2. Shapes, silhouettes and proportions

A subject should be recognisable before you see its colour or detail. Fill its
**silhouette** with one flat colour and view it at 1 ×.

![The raincoat character drawn as a silhouette, then with flat colours and shading](../images/pixel-art/preview/walker_stages_x6.png)

- Begin with the large shapes: the head, torso and legs, or the lid and body of a crate.
- Vary proportions deliberately. A large head makes a tiny character expressive;
  a broad shape may suggest a thick coat or a heavy object.
- Use **negative space** (empty areas between and around shapes) to separate the feet,
  limbs and accessories.
- Remove details that make the silhouette noisy without making the subject clearer.

Try three silhouettes for the same character before choosing one to colour. The goal
is not realism: it is a design the player can quickly recognise while moving through
a room.

### 3. A small palette { #2-a-small-palette }

A **palette** is the set of colours you choose to work with. A small number of colours,
chosen once and reused deliberately, is one way to make drawings by different people
look like they belong to one game.

This is the palette of the introductory examples in this appendix: **16 colours**.

![The example palette in six rows: outline and white; two skin tones; three yellows; three
teals; three greens; three browns](../images/pixel-art/preview/palette_ramps.png)

It is built from **ramps**: most material groups have three shades, light, mid and dark. Skin has two shades,
and the outline and light colour can be shared.

- **The mid shade** is the colour of the thing.
- **The dark shade** is the side away from the light, and shadows.
- **The light shade** is the side facing the light, and highlights.
- **The outline** is not pure black but a very dark purple. Pure black looks harsher
  and hides the dark shades next to it.

One useful technique is **hue shifting**. Instead of changing brightness alone, shift
hue as well. In warm lighting, for example,
shadows can lean towards blue or purple and highlights towards yellow. These are choices,
not universal rules. Compare the two yellow ramps below. The top one only gets darker
and goes muddy brown; the bottom one is the palette's ramp, and its dark shade reads as
orange in shadow:

![Two yellow ramps: on top, the same yellow made darker, ending in a dull brown; below,
the palette's ramp, from pale yellow to yellow to a reddish orange](../images/pixel-art/preview/hue_shift.png)

The palette as files: [`handbook_palette.png`](../images/pixel-art/handbook_palette.png)
(one pixel per colour, 16 × 1) and
[`handbook_palette.gpl`](../images/pixel-art/handbook_palette.gpl) (a GIMP palette, which
most pixel editors can load; see [section 16](#11-free-tools)).

!!! tip "Rules of thumb"
    - **Start with three to five colours per simple object**, plus the outline.
    - **Reuse ramps across objects.** The brown of the wooden crate can be the hair of a
      character; the green of the grass can be an enemy. That is what ties a scene together.
    - **Add a colour only when it has a job.** Reuse a ramp first; extend it when it
      cannot describe the material or lighting you need.

#### Value, saturation and visual hierarchy

**Value** is how light or dark a colour appears; **hue** is its colour family;
**saturation** describes its intensity. Two colours can have different hues but very
similar values, making the boundary between them hard to see. Check the sprite in
grayscale as well as in colour.

Reserve strong contrast and saturated accents for things the player must notice, such
as characters, exits, interactive objects or attack warnings. Backgrounds usually need
less contrast so they do not compete with the gameplay.

#### A practice palette is not a game palette

Sixteen colours are a useful learning constraint, not an engine limit. Keep this
palette for the introductory exercises. For your game, define a shared base palette
with material ramps, skin tones, an outline and accent colours. Add scene-specific
ramps when the art needs them.

Inspect the actual palette of imported assets: nearly identical RGB values can
accumulate until a small sprite contains hundreds of colours. Reduce redundant
colours without introducing dithering, clean up clusters by hand and check the result
at 1 ×. Colour reduction is a starting point, not a replacement for drawing.
The Part 2 illustrations need not use only the exercise colours.

### 4. Outline, light and shadow { #3-outline-light-and-shadow }

A useful workflow for a small outlined object is four steps. Here is a crate,
20 × 20 (one tile), eight times bigger:

![A crate drawn in four steps: a flat brown square; the same square with a dark outline
and a line between the top and the front; the top in light brown with a seam, the front
in brown with dark plank lines and a dark bottom; the final crate with pale nail heads in
the corners and a light left edge](../images/pixel-art/preview/crate_steps_x8.png)

1. **The shape,** in one flat colour. If the shape does not read as a crate now, no
   amount of shading will fix it.
2. **The outline,** one pixel wide, in the outline colour. Here it also separates the top
   of the crate from its front.
3. **Light and shadow.** The light in these exercises comes from the **top left**. So the top face is the light shade, the front face is the mid shade, and
   the bottom rows and the plank seams are the dark shade.
4. **Details last:** a few highlight pixels (the nails) and a light edge on the side that
   faces the light.

The view matters too. Rooms are seen **from above and a little in front**: you see the top
of a thing and a strip of its front. With our chosen light, the top is the lighter face and the front the darker one.
The [bedroom's bed and desk](../your-game/drawing-the-bedroom.md#step-1-draw-the-bed) are
drawn this way.

The crate as a file: [`spr_px_crate.png`](../images/pixel-art/spr_px_crate.png).

!!! warning "Avoid pillow shading"
    Shading every shape darker around its edges and lighter in the middle, whatever the
    light, is called *pillow shading*. It makes things look puffy and flat at the same time.
    Pick the light's direction and shade by it.

#### Selective outlines and materials

A one-pixel dark outline makes small characters and objects readable against the
floor. **Selective outlining** varies the outline colour where the light reaches it;
it can lighten a large object's lit edge while preserving its dark shadow edge.
Background tiles do not necessarily need an outline at all.

Use highlights and shadows to describe material: a few grain lines for wood, broad
irregular shapes for stone, a short sharp highlight for metal. Recolour the crate as
a metal box, then adapt its highlights so it reads as metal, not grey-painted wood.

### 5. Clean lines and pixel clusters { #4-clean-lines }

At this size a line is a row of single pixels, and small mistakes show. Two lines, eight
times bigger: the same curve, clean on the left and jagged on the right.

![Two curves made of single pixels. The left one steps smoothly: runs of 4, 3, 2, 1
pixels and then down. The right one has corners where two pixels touch in an L shape,
and runs of uneven length](../images/pixel-art/preview/lines_x8.png)

What makes the left one clean:

- **Runs get shorter (or longer) steadily:** 4, 3, 2, 1, 1, then 2, 3, 4 downwards. Jumps
  such as 4, 1, 3 look like steps.
- **At a thin diagonal turn, runs meet at a corner.** Wherever a run ends, the next one starts
  one pixel diagonally away. An extra pixel tucked into the corner (an **L shape**) makes
  the line look thicker at that point.
- **Avoid accidental lone pixels** sticking out of a shape. A single pixel can be an
  eye or highlight, but an unplanned dot often makes a contour look noisy.

#### Clusters, banding and dithering

- A **pixel cluster** is a connected group of pixels of the same colour. Build a shadow
  from a few clear clusters instead of scattering dots all over the sprite.
- **Banding** occurs when neighbouring colour boundaries line up in long parallel
  staircase steps, making a curved contour look heavier. Simplify or reposition the
  cluster, rather than adding another line.
- **Dithering** alternates two colours to suggest an intermediate shade or texture.
  It can help on a large cave wall but often looks noisy on a 20 × 40 character.
  Use it only when the texture has a purpose.

Practise on an 8 × 8 canvas: draw and clean a diagonal line, then add a shadow using
one solid cluster. Compare it with a scattered shadow of the same colour and area.

## Part II — Character design and animation

### 6. Designing a character { #5-a-character }

The exercise character wears a yellow raincoat and has a 20 × 40 canvas, roughly the
same scale as the engine's example walkers. The three stages are:

![The character in three stages: a dark blue silhouette; the same with an outline and
flat colours (brown hair, skin, a yellow raincoat, teal trousers, brown boots); and the
finished one with light and dark shades](../images/pixel-art/preview/walker_stages_x6.png)

1. **Silhouette first.** Fill the shape in one colour and look at it small. A big head,
   about a third of the height, reads as a character from far away and leaves room for a
   face. Arms close to the body are easier to animate.
2. **Outline and flat colours.** One mid colour per part: hair, skin, coat, trousers,
   boots. The eyes are two pixels of the outline colour; at this size that is a face.
3. **Shading.** The light shade on the left of each part, the dark one on the right and
   under the hair and the chin, as in [section 4](#3-outline-light-and-shadow).

#### Give the character a visual identity

Make a small character sheet before animating: standing poses from the front, back
and side, a colour strip and a few characteristic details such as a hairstyle,
accessory or distinctive coat. An explorer and a librarian may have similar
proportions but very different silhouettes.

![Berto's four walking directions, four frames each](../images/berto/preview/map_x6.png)

Compare the exercise to [Berto's sprites](../your-game/berto-sprites.md).
Keep the character's recognisable features consistent across directions, even when
some details must be simplified at overworld scale. Leave enough canvas room for
hair and limbs in later poses; everything outside the canvas is cut off.

### 7. Making it walk { #6-making-it-walk }

For the handbook walk, use **4 frames** at **4 frames per second**; this matches the
engine's example walks (Kris: four frames at
`sprites/spr_kris_down/spr_kris_down.yy:15-18`, speed at `:65`). Here are the example's four
sprites, one per row (down, up, right, left), frames 0 to 3:

![The character walking in four directions, four frames each. In the front and back views
one foot is raised in frames 1 and 3 and the arms are of different lengths; in the side
views the legs stride apart in frames 1 and 3 and the arm swings back, then
forward](../images/pixel-art/preview/walker_all_x6.png)

And moving, eight times bigger:

![The character walking towards the camera](../images/pixel-art/preview/walker_down_x8.gif)
![The character walking to the right](../images/pixel-art/preview/walker_right_x8.gif)

For this exercise, use four frames per direction, starting from the standing pose:

- **Frame 0 is standing,** and **frame 2 is a copy of frame 0.** The engine shows frame 0
  when the character stops.
- **The arms swing against the legs.** When one leg steps out, the arm on that side goes
  back and the other comes forward, as people do when they walk. It is a small change,
  one to three pixels, but without it the character looks stiff.
- **Front and back views:** frame 1 raises the left foot two pixels; frame 3 raises the
  right one. Shift or shorten the appropriate arm to suggest its movement in depth. Keep the
  shoulders stable and check that the opposite arm and leg move together.
- **Up** can start from down, but redraw what is seen from the back: hair, coat, seams
  and any accessory such as a backpack.
- **Right** strides the legs apart in frames 1 and 3. The leg further from the camera is a
  shade darker, and frame 3 swaps which leg extends forward.
  The near arm swings from the shoulder: each row moves a little more than the one above,
  so the hand ends two pixels back in frame 1 and two pixels forward in frame 3. Where the
  arm was, paint the coat again.
- **Left can start from right mirrored** (in GameMaker's image editor, *Image* →
  *Mirror*). Mirroring also moves the light to the other side, so correct the highlights where needed, and
  redraw asymmetrical details that belong to a particular side. Check the origin after
  mirroring; see [section 14](#origins-and-collision-masks).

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

#### Plan the motion before cleaning it up

| Frame | Pose in this exercise | What to check |
|---|---|---|
| 0 | Standing / passing | Stable body and ground reference |
| 1 | First step | One leg forward, opposite arm forward |
| 2 | Copy of frame 0 | Smooth return to the reference pose |
| 3 | Opposite step | Weight and limb positions reversed |

At 4 FPS, each frame lasts 0.25 seconds and the four-frame loop takes one second.
Other walk cycles may use distinct passing poses and more frames. Frame 0 must work
as a standing pose here because the engine uses it when the actor stops moving.

The **onion skin** feature in many editors shows previous and next frames faintly
behind the current drawing. Use it to detect a head that jumps sideways or an arm
that swings in the wrong direction. Work on the legs first, then the opposite arms,
then any small secondary motion in hair or clothing.

![Berto walking in the four directions](../images/berto/preview/walk_x8.gif)

Watch the loop at 1 × and while the actor moves across the floor. A loop can look
right by itself but appear to slide when its stride and movement speed do not agree.

### 8. Dialogue portraits and expressions

A dialogue portrait expresses more than the tiny walking sprite. The example in
[Berto as a party member](../your-game/berto-party-member.md#the-face-sprite) uses
54 × 62 pixels per expression with a middle-centre origin at (27, 31).

![Berto's two dialogue expressions, using the same hairstyle and portrait style](../images/berto/preview/face_x6.png)

Start with the normal expression, duplicate it and change a few features while
keeping the position and size of the head, hairstyle and costume consistent.

| Expression | Possible change |
|---|---|
| Neutral | Relaxed brows and mouth |
| Happy | Smiling mouth, raised cheeks or closed eyes |
| Worried | Brows raised towards the centre, small mouth |
| Surprised | Wide eyes and open mouth |

These are possible cues, not universal rules of emotion. At this scale one or two
pixels can change the expression. In a monochrome portrait, shape and negative
space do most of the work. A coloured portrait can use the character's palette.
Choose a shared portrait style for the game.

A portrait strip stores expressions rather than a continuous animation. The dialogue
chooses a frame by number, for example `{char(berto, 1)}`. Keep a neutral expression
at frame 0 and document the numbers of other expressions.

### 9. The battle sprite { #7-the-battle-sprite }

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
origin `10, 39`. Use this pose as a reference for hurt, defeat and attack; [Berto's battle sprites](../your-game/berto-battle-sprites.md#an-example-set-to-start-from)
walks through all of them.

#### Anticipation, action and recovery

An attack should communicate what the character does even without its effects.
Sketch three beats before finishing individual frames:

1. **Anticipation:** body or weapon prepares for the movement.
2. **Action:** the movement is most clearly visible; exaggerate the silhouette if needed.
3. **Recovery:** the character settles back towards the idle pose.

![Berto's idle, hurt, defeat, attack-ready and attack poses, followed by the separate attack effect](../images/berto/preview/battle_x6.png)

The tutorial uses separate sprites for these poses and for the attack effect.
Allow a wider canvas for a weapon or special pose, but preserve the character's
ground anchor when switching poses. A separate effect can have its own centre
origin. Preview the action and effect independently before combining them.

The same design should be recognisable in the walker, portrait, battle sprite and
party icons.

![Berto's normal and hurt battle icons and the small overworld head](../images/berto/preview/icons_x8.png)

### 10. Enemies, effects and simple animation { #9-simple-animation }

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
- **It appears to keep roughly the same volume.** Wider means shorter, taller means
  narrower. If it only grows, it looks like it is inflating.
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

#### Timing gives a pose meaning

The table describes the engine examples, not an ideal speed for every animation.
A quiet idle may hold its resting pose, a glint can move quickly, and an attack
can have a pause before a fast movement. Change one thing at a time: the pose,
the number of frames, or their playback speed. Compare the result at 1 ×.

Do not animate everything in a room at once. A few moving points of interest
stand out more against still surroundings.

## Part III — World and environment design

### 11. Floors and walls that repeat { #8-floors-and-walls-that-repeat }

The tutorial uses a 20 × 20 floor tile repeated across the room, so its edges have to meet: the right
edge must continue into the left edge, and the bottom into the top. Here is a grass tile,
and the same grass repeated 3 × 3, twice. On the left the tile was drawn to wrap; on the
right it was drawn with a darker border and with tufts cut at the edge, and the grid shows:

![Two areas of grass, each nine tiles. The left one looks like one lawn. The right one
shows dark lines between the tiles and tufts cut in half](../images/pixel-art/preview/grass_tiled_x4.png)

How to draw a tile that wraps:

- **Avoid an accidental border around a seamless texture.** Deliberate tile joints,
  brick mortar or parquet seams are fine when they continue cleanly.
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

A modular wall can repeat sideways, in which case its left and right edges must meet.
Part 2 instead places a complete 320 × 60 back-wall sprite once. Chapter 21B demonstrates the tile-based alternative in the larger [sanctuary](../overworld/your-first-room.md#paint-many-tiles-at-once). It can contain doors
and decoration without repeating. A darker base or skirting board helps distinguish
the floor from the wall.
[Drawing the bedroom](../your-game/drawing-the-bedroom.md#step-4-the-wall-and-the-floor)
places a floor tile and a wall in a room.

### 12. Furniture and room composition

Choose the room's scale and viewpoint before drawing the furniture. In Part 2, a
tile is 20 × 20, a door is 40 × 40 and the bed is 40 × 60. At this small scale a top
surface and a narrow front face are sufficient to suggest depth.

![The bedroom assembled from a floor, wall, door, bed and desk](../images/bedroom/preview/room_bedroom_x3.png)

1. Block out a 320 × 240 room. Decide where the exits and paths are before detailing.
2. Place simple silhouettes for furniture. Compare them to the walking character
   and leave enough space for the player to move.
3. Draw the visible faces consistently: top surface, front face, shadows and details.
4. Apply the scene palette. Reserve stronger accents for points of interest.
5. Assemble the room in GameMaker and walk around the objects. Check the visual depth
   as well as the actual collision boxes.

![The living room with its couch, doors and Grandma in her armchair](../images/living-room/preview/room_living_room_x3.png)

Props tell the player what a space is for. A bed signals a bedroom; an armchair and
couch suggest a shared living space. A few personal items can make a room feel
inhabited, but too many high-contrast decorations can make it hard to navigate.
Follow [Drawing the bedroom](../your-game/drawing-the-bedroom.md) and
[Leaving home](../your-game/leaving-home.md) for furniture placement and collisions.

### 13. Visual identity and atmosphere

A single game can present very different places without losing its identity.
Create a short style sheet so that differences are deliberate.

| Keep consistent | Adapt to each environment |
|---|---|
| Pixel size and character proportions | Dominant hues and colour temperature |
| Outline approach and detail level | Materials and background textures |
| Perspective and ground reference | Lighting, accents and landmarks |

![The bedroom in the Light World](../images/bedroom/preview/room_bedroom_x3.png)
![The arrival cave in the Dark World](../images/dark-world/preview/room_dark_arrival_x3.png)

Regular geometry and familiar props establish the ordinary world. Irregular rock
shapes and luminous accents can give a cave a more mysterious mood. Test a character
sprite against both backgrounds at 1 ×: the character must remain readable.

!!! tip "Build a small art guide"
    Keep the base palette, a character sheet, a sample wall and floor, an interactive
    object and one finished room preview together. Refer to them when drawing new
    assets. Update the guide when making a deliberate style change.

## Part IV — Integration with the engine

### 14. Origins and collision masks { #origins-and-collision-masks }

The origin is the reference point in the sprite's coordinate system that corresponds to
the object's position in the room. It is not the collision mask, and changing it
does not change the pixels.

For a 20 × 40 frame, pixel columns run from 0 to 19 and rows from 0 to 39.
In the GameMaker sprite editor, select **Origin → Bottom Centre**, then adjust X
and Y if necessary. In this handbook Berto's down, up and right sprites use
(10, 39). If the preset gives Y = 40, change it to 39, the last row.

When mirroring a horizontal pixel coordinate, use `width - 1 - x`: column 10 on a
20-pixel-wide image corresponds to column 9 on its mirror. Berto's left sprite
therefore uses (9, 39). Verify the origin in the editor after mirroring; the artwork
and origin metadata are separate. Check for a jump when the actor turns.

| Asset | Origin convention in the handbook |
|---|---|
| Berto walking (20 × 40 per frame) | Bottom Centre adjusted to (10, 39); left (9, 39) |
| Berto's battle poses (40 pixels high, varying widths) | Feet, (10, 39) |
| Dialogue portrait (54 × 62) | Middle Centre, (27, 31) |
| Attack effect (32 × 32) | Middle Centre, (16, 16) |
| Furniture, walls and floor | Top Left, (0, 0) |

The **collision mask** is the area used for intersection tests. The engine's example
actors have a small rectangle around their feet rather than covering the whole
body. Consequently the head can overlap a prop or wall while the feet cannot
walk through it. For Berto's down sprite the tutorial uses a 15 × 8 rectangle from
(3, 31) to (17, 38), inclusive. The actor uses its down sprite's mask even when it
displays another direction.

Follow the visual origin-and-mask check in
[A new character: Berto's sprites](../your-game/berto-sprites.md#step-1-the-down-sprite-size-origin-and-collision-mask).
Test turning, walking behind furniture, and walking against walls before creating
other assets.

### 15. Exporting and importing { #10-exporting-and-importing }

When the drawing is finished, it has to reach GameMaker unchanged.

1. **Save as PNG.** Never JPG: JPG blurs the edges and adds colours that are not in your
   palette.
2. **Keep the background transparent where the room must show through.** A white
   background becomes a white box around a character. Opaque tiles or intentional
   portrait backgrounds are different: those filled pixels are part of the art.
3. **Export at real size, 1 ×.** Many editors offer to scale on export; leave it at 100 %.
   A sprite exported at 2 × is twice as big when drawn at scale 1. Rescaling can introduce
   pixel alignment or sampling problems, so import at the intended size.
4. **Animations as a strip.** Put the frames side by side, same size each, and name the
   file with `_strip` and the number of frames, as in `spr_px_walker_down_strip4.png`.
5. **In GameMaker:** create the sprite (**Create → Sprite**), click **Import** and pick the
   file. GameMaker cuts a file whose name ends in `_strip4` into 4 frames; if your version
   does not, use *Image* → *Import Strip Image* in the sprite editor and say 4 frames.
6. **Set the origin and the speed** in the sprite editor: the origin as each chapter says
   (see [section 14](#origins-and-collision-masks)), and the playback speed from the
   table in [section 10](#9-simple-animation). GameMaker stores the speed in the sprite's file, as
   `playbackSpeed` (`sprites/spr_kris_down/spr_kris_down.yy:65`).

I have not imported these particular files into GameMaker myself; if a step's button is
not where I describe it, look for the same option nearby.

#### Replacing an existing sprite

A four-frame 20 × 40 walk strip is 80 × 40; the two-frame 24 × 40 battle idle
strip is 48 × 40. Every frame must have equal dimensions with no padding between
frames. Never import a preview with enlarged pixels and gutters.

When replacing an asset, check the original frame dimensions, number and order of
frames, origin, speed and collision mask. Keep the previous version until you
have tested the replacement in the game. Save editable source files separately
from the PNGs exported for the project.

### 16. Free tools { #11-free-tools }

GameMaker's own image editor is enough for everything in this book, and it saves straight
into the project. If you prefer a separate program, these are free:

| Tool | Where it runs | Notes |
|---|---|---|
| GameMaker's image editor | inside GameMaker | No exporting at all; layers and a mirror command |
| [Piskel](https://www.piskelapp.com) | in the browser | Nothing to install; good animation preview; exports strips |
| [LibreSprite](https://github.com/LibreSprite/LibreSprite) | Windows, macOS, Linux | Layers, animation timeline, loads `.gpl` palettes |
| [Pixelorama](https://github.com/Orama-Interactive/Pixelorama) | Windows, macOS, Linux, browser | Layers, animation, a tile mode to test repeating tiles |

[Aseprite](https://github.com/aseprite/aseprite) is another popular pixel art editor, but its official ready-to-run version is paid.

Whichever you pick, load the practice palette from [section 3](#2-a-small-palette) first.
Once you have created your art guide, load your game palette instead.

## Practice

Work through these exercises to build a small asset set. Use the provided drawings
as references rather than pictures you must reproduce exactly.

| Exercise | Deliverable | Success check |
|---|---|---|
| Crate and metal box | Two 20 × 20 props | Distinct materials, readable shapes at 1 × |
| Character design | Three silhouettes, one finished 20 × 40 pose | Recognisable identity, coherent colours |
| Walk | Four 80 × 40 strips | Opposite arms and legs, stable anchor, smooth loop |
| Portrait | One 108 × 62 strip of two expressions | Same character, clearly different emotion |
| Battle pose | Two-frame idle and a three-beat attack sketch | Stable anchor, readable action |
| Enemy | Four-frame blob or two-frame floating creature | Intentional timing and motion |
| Room | 20 × 20 floor tile, wall and two furniture pieces | Seamless repeat, walkable routes, clear perspective |
| Atmosphere | A second version of the scene | Distinct mood, character still readable |

For the final test, import your room and character into GameMaker and walk around.
Keep your editable files, exported sprites and palette together.

## Checklist

- [ ] Shapes and details read clearly at actual size.
- [ ] Colours follow the practice or game palette; no accidental colours from smoothing.
- [ ] Contrast separates the character from the background.
- [ ] Light, outline and materials fit the visual style.
- [ ] Pixel clusters are clear; isolated pixels and dithering have a purpose.
- [ ] Recognisable character features across views and expressions.
- [ ] Standing frame 0 and a smooth walk loop with arms and legs working in opposition.
- [ ] Origins are aligned to the intended ground reference; the actor mask covers the feet.
- [ ] Floor repeated at least 3 × 3; room routes and collisions tested.
- [ ] Real-size PNGs with intentional transparency, equal frames and `_stripN` names.

## Common problems

| Symptom | Likely cause |
|---|---|
| The sprite looks blurry or uneven in the game | Check export scale, interpolation, fractional scaling and file format |
| A white box around the sprite | The background was not transparent when it was saved |
| The character slides or sinks while walking | The origin is not on the same feet row in every frame, or the body moved between frames |
| The walk stutters | Check frame count, order, playback speed and pose transitions |
| The floor shows unintended seams | The edge colours or details do not wrap |
| Everything looks muddy | Check value contrast and remove redundant colours; use intentional shade ramps |
| Two sprites look like they come from different games | Different palettes, outline colours or light directions |
| The character jumps sideways when turning | The mirrored image and origins do not match |
| The head stops against a wall before the feet reach it | The actor's collision mask may cover the body instead of the feet |
| The player is hard to see in the room | Background and character values are too similar, or there are too many strong accents |
| The portrait looks like a different character | Features or proportions change unintentionally between expressions |
| Imported frames are the wrong size | Check strip dimensions and import the real-size file, not the preview |

## Back to the game

The places in the book where you draw:

- [Drawing the bedroom](../your-game/drawing-the-bedroom.md): furniture, a wall and a floor tile.
- [A new character: Berto's sprites](../your-game/berto-sprites.md): walking in four directions.
- [Berto as a party member](../your-game/berto-party-member.md#the-face-sprite): dialogue portraits.
- [Berto's battle sprites](../your-game/berto-battle-sprites.md): the battle poses and the attack.
- [The first fight](../your-game/the-first-fight.md): an enemy and its animations.
- [A save point and music](../your-game/save-and-music.md): an animated save crystal.
