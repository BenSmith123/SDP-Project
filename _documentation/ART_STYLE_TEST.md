# Art style test (Scenario) - status and next steps

Written 2026-12-04. Style test only: **no generated art is in the project.** Branch at the time: `rework`.

## Where we are

- Scenario MCP is connected (free plan, "Default Project").
- Round 1 (pixel-art look) is done: 4 of 5 pieces generated, 48 CU spent.
- The free plan allows 50 CU. 2 CU are left, so everything below is waiting on credits.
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

## Next steps once credits are back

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
