# Art style test (Scenario) - status and next steps

Written 2026-12-04. Style test only. Exception (2026-12-05): the blob is in game as `obj_mob_blob_teal`
/ `spr_mob_blob_teal` (round 4 smooth redraw, 55x37, made by `_local/art_test/blob_r1_sprite.py`), two placed in `room_test_mobs`. Branch at the time: `rework`.

## Where we are

- Scenario MCP is connected (free plan, "Default Project").
- Round 1 (pixel-art look) is done: 4 of 5 pieces generated, 48 CU spent.
- The free plan allows 50 CU a day (reset 00:00 UTC). Round 2 (vector blob + player) is done, see below.
- **Style decision:** the pixel-art look is the wrong direction. Next round is **flat vector style**
  (flat colour, 2-3 shade steps, bold dark outline, smooth edges, no pixel grid). SVG output is
  preferred because `_local/new_sprite_win.py` already builds sprites from SVG.

## Why vector, not pixel art

- The camera view is about 960x640, stretched to the screen, and "interpolate pixels" is on for every
  platform. Sprites are always scaled and smoothed, so true 1 px MapleStory-style edges cannot survive.
- The current art is mixed: the blob is smooth anti-aliased art, the player and items are pixel art.
- Of the round 1 results, only the blob looked good. It has big simple shapes. The player's face went
  flat at 48x68.
- "1 px outline" in vector terms: a line about 1 screen pixel wide, roughly 2 px at sprite size.

## Current sprites (sizes and facing)

Sprites face **right** at `image_xscale = 1`.

| Piece | Current sprite | Size | Origin |
|---|---|---|---|
| Blob mob | `spr_mob_blob_purple` | 78x50 | 39,50 |
| Ground tile | `spr_block_ground` (7 frames) | 24x24 | 12,12 |
| Sword | `spr_item_basic_sword` | 31x29 | 15,14 |
| Player | `spr_player_stand` (4 frames) | 47x67 | 23,33 |
| Parallax | `spr_scen_mountain_1` | 955x395 | 477,197 |
| Parallax | `spr_bg_trees_1` | 2304x1507 | 1152,753 |

4x of `spr_bg_trees_1` is over the image model's 3840 px limit, so the parallax layer is sized from the
mountain sprite (3824x1584).

## Round 1 results (pixel-art look, GPT Image 2.5 Sunburst, 12 CU each)

| Piece | Scenario asset | Raw size | Verdict |
|---|---|---|---|
| Blob | `asset_3wMUbsv6AyBfbebV4ifn2FPz` | 320x208 | Good. Keep the design as a reference for the vector version. |
| Ground tiles | `asset_F5aedwEwpS99mEMKh3WAbbqK` | 384x192 | Grass and fill look right. Seam between the two rows. Tiling not tested. |
| Sword | `asset_27sMUBNZuBbj58cR4N2emRkn` | 128x128 | Shape holds. Colours dull after clean-up. |
| Player | `asset_APVMHxGXBxARAysyqXvp9UfY` | 192x272 | 3.5-heads proportions worked, faces right. Face too small to read at game size. |
| Parallax | not generated | - | Refused: plan limit (18 CU needed). |

Style reference upload (the screenshot of current sprites): `asset_VAh1YxtXyN9pPU1VRFL6Z8Ta`.

Findings:

- The model returns the exact pixel size requested, even small ones like 128x128.
- Raw output is soft: thousands of colours, near-opaque alpha (around 253, not 255), no real pixel grid.
- A local clean-up pass (shrink 4x, hard alpha, reduce colours, redraw a 1 px outline) gives an exact
  1 px outline, but inner detail is averaged and small faces go flat.
- Semi-transparent highlights inside a body turn into holes unless the clean-up fills them.

## Round 2 results (flat vector, Recraft V4.1 SVG, 16 CU each) - 2026-12-05

Credits had reset: 0 CU used at 00:00 UTC on 2026-12-05, so the reset is daily. 32 CU spent.
`consumption_limit_get` now reports `unlimited: true` with no cap, so the real remaining balance is
unknown. Assume 18 CU left today.

| Piece | Scenario asset | Paths / colours | Verdict |
|---|---|---|---|
| Blob | `asset_riQwffZdWE2MpfsRfYf8oEzo` | 19 paths, 5 colours | Good. Clean shapes, reads well at 78x50. |
| Player | `asset_sst96TsRqmJEDcfqdG4TB8ap` | 46 paths, 13 colours | Fail. The face and skin are white, with no skin tone, no neck and a blank face. |

Findings:

- The SVG is clean: plain filled paths, no strokes, no gradients. The first path is a full-canvas
  white background rect, which the script removes.
- **The prompt's outline and shading words were ignored.** Each colour has one flat fill. The
  outline is a hairline, or missing.
- **A local outline pass fixes the outline** and keeps it the same weight on every sprite. The pass
  renders at 4x, thresholds the alpha, dilates 8 px (2 px at 1x) in ink `#141828` and downsamples.
  The blob with this outline is the best result so far.
- Recraft has no reference-image input, so a character's design cannot be steered beyond the prompt.

Scripts: `_local/art_test/compare.py` (strips the background rect, renders at game size and 2x/4x,
builds a comparison sheet next to the current sprites) and `_local/art_test/outline.py`. Both need
`resvg-py` and `pillow`, installed in a venv on the Mac.

## Round 3 result (player retry, GPT Image 2.5 Sunburst + blob reference, 12 CU) - 2026-12-05

- Asset `asset_Q4ut22KGASWpG3GtPZTYtU4n`, 384x544, transparent PNG. The only reference image was the
  round 1 blob (`asset_3wMUbsv6AyBfbebV4ifn2FPz`). The prompt said to use it for style only.
- **Verdict: good.** It matches the blob's style: chunky outline, cel shading, highlights. The face
  reads at game size (37x67 after `blob_r1_sprite.py`, narrower than the current 47x67).
- **Lesson:** use the reference-image model, with an approved piece as the reference. Recraft's flat
  SVG output loses what makes this style work. The next pieces (sword, tiles, more mobs) use the same
  recipe, with the blob and this player as references.
- 44 CU used today, about 6 left.

## Round 4 result (smooth blob redraw, GPT Image 2.5 Sunburst, medium quality, 4 CU) - 2026-12-05

- Asset `asset_qEkKFmy6aSVufhNsGaA1sF6W`, 640x416. The round 1 blob was the reference. The prompt
  kept the design and changed only the rendering: "no pixel grid", smooth anti-aliased curves, a thin
  dark-teal outline (not black), soft cel shading.
- **Verdict: good.** Same design, no pixel grid, closer to the MapleStory look. It is now the in-game
  `spr_mob_blob_teal` (55x37).
- **Medium quality costs 4 CU** at 640x416, against 12 CU for auto. That is enough for redraws that
  have a reference.
- **Why rounds 1 and 3 looked like pixel art:** round 1 was prompted as pixel art, and round 3 copied
  its style. The reference image passes on its rendering unless the prompt overrides it.
- The 2x render (110 px drawn at half scale) is visibly sharper than 55 px. That needs a draw-scale
  change in `ai_parent` Draw (not done).
- 48 CU used today.

## Round 5 plan (queued: the plan limit was hit at 48/50 CU on 2026-12-05)

The goal is to find out whether the tool can make every asset. Animation is the deciding test.
References: smooth blob `asset_qEkKFmy6aSVufhNsGaA1sF6W`, drone commander upscaled 4x
`asset_Awi3oSCNTAKrDZRmVnxRrKz5`, round 3 player for design only `asset_Q4ut22KGASWpG3GtPZTYtU4n`.
Model: GPT Image 2.5 Sunburst, medium quality (4 CU). Prompt pattern: number the references and label
each STYLE or DESIGN. Say "no pixel grid, smooth anti-aliased curves, thin outline tinted to each
colour (not black)".

1. Player smooth redraw, 384x544, 4 CU. It was refused with `PlanLimitReachedError` (a 4 CU job
   was refused at 48/50 CU).
2. Player walk cycle, 6 frames, with the smooth player as the reference. Dry-run first: a
   sprite-sheet image, or GPT Image 2.6 GIF mode. Pass = same face and clothes in every frame,
   the feet line up, no flicker.
3. Ground tiles, about 4 CU. Tile the result locally to check for seams.
4. A batch of 3 swords, to check the style holds across a set.

## Next steps (after round 2)

1. Player retry. Recraft has failed on the player, so try a model that takes a reference image:
   GPT Image 2.6 Flare, PNG in vector style at 4x, 11 CU. Pass the round 2 blob as the style
   reference, then run the local outline pass.
2. Parallax layer, as planned below (18 CU).
3. Shading: none of the models gave 2-3 shade steps. Decide whether flat colour plus outline is
   enough, or add one shadow tone by hand or locally.

## Next steps once credits are back (written before round 2)

Total needed: 50 CU (one full free allowance), or 32 CU for the vector test alone.

1. **Confirm credits:** run one dry run, then one real piece. The reset time is not confirmed. The
   usage period seen was one day (ending 2026-12-05 00:00 UTC), which suggests a daily reset.
2. **Vector test, blob + player - 32 CU.** Model `model_recraft-v4-1-svg`, 16 CU each. It writes SVG
   directly. It has no size or reference-image input, so the prompt carries the whole style.
   - Blob: same design as round 1 (teal, two horns, one big eye, fangs), facing right.
   - Player: about 3.5 heads tall, slightly large head, facing right, standing. Keep the face simple
     and large enough to read at 47x67.
   - Prompt words to use: flat vector, flat colour fills, 2-3 shade steps, bold uniform dark outline,
     smooth edges, no gradients, no blur, plain background.
   - Prompt words to avoid: "pixel", "hand-pixelled", "1 pixel".
3. **Check the SVGs:** render at game size and at 2x with resvg, put them beside the current sprites
   and the round 1 blob, check outline weight and path cleanliness.
4. **Parallax layer - 18 CU.** GPT Image 2.5 Sunburst, 3824x1584, transparent. Soft, no outlines, pale
   and blue, one depth plane only. A 1920x800 layer costs 13 CU.
5. **If vector works:** redo the sword and ground tiles in the same style, then decide on a locked
   style (reference images or a trained style model) before any batch work.

## Other priced options (dry runs)

| Option | Per piece |
|---|---|
| GPT Image 2.6 Sunburst or Flare, SVG mode, high quality | 20 CU |
| GPT Image 2.6 Flare, SVG mode, low quality | 15 CU |
| GPT Image 2.6 Flare, PNG in vector style at 4x | 11 CU |
| Retro Diffusion Plus, native-size pixel art (pixel route, parked) | 5 CU |

## Scenario account notes

- Free plan: 50 CU limit, 2 jobs in parallel. Launch in waves of two.
- The tools do not report a remaining balance. `consumption_limit_get` shows CU used and the period.
- Always dry-run first and compare the total against what is left of the 50 CU.
- Team `team_z9cku1T145QptV7h7zYVpEPj`, project `proj_6Spcmi1dydcHZHYVbtytJRY1`.

## Files

The local outputs were in a session scratchpad, which is temporary. The Scenario assets above are the
durable copies and can be downloaded again. The clean-up scripts (`sheet.py`, `outline.py`) existed
only in the scratchpad. They belong to the parked pixel route and are not needed for the vector test.
