# Fix 2 preview: walking the side slopes

These captures come from the real game (Pine Ridge slope in Dawnhearth field) at 3× zoom. The GIFs play in a Markdown viewer; the strips show 5 moments from each clip. Each clip goes up the slope and then back down with only **left / right** held.

## What changed

- **The whole height of the steps is walkable.** Before, Neo had to line up with a thin strip down the middle of the planks to step on, and the code kept pulling him toward it. Now the steps are a "lane" that covers the planks from their tops down to the grass lip (about 24 px tall). He steps on at either end at any height in that range.
- **Only left and right climb.** Pressing up or down never pulls Neo sideways onto the steps.
  - On the steps, up/down moves him within the lane.
  - The lane's edges are plain walls, so he doesn't slide along them.
  - Mid-flight, a fresh push past an edge still hops him off: down lands in front of the cliff, up lands behind the steps.
- **No drift.** Neo keeps the same height on the steps the whole way. When he walks back, he ends up on the exact pixel he started from, so nothing blocks him on the way back.

## From the ground: at the top of the steps' height

![Top of the lane](lane_top.gif)

![Top of the lane, strip](lane_top_strip.png)

## From the ground: middle

![Middle of the lane](lane_middle.gif)

![Middle of the lane, strip](lane_middle_strip.png)

## From the ground: bottom edge (on the grass lip)

![Bottom of the lane](lane_bottom.gif)

![Bottom of the lane, strip](lane_bottom_strip.png)

## From the plateau: the lowest corner, right at the cliff edge

![From the plateau corner](from_plateau_corner.gif)

![From the plateau corner, strip](from_plateau_corner_strip.png)

## Pressing up at the foot: no sideways pull

Holding **up** below the steps walks Neo straight up to the lowest plank and stops him there, with no sideways nudge. Then **right** climbs the slope.

![Up at the foot, then right](up_at_foot.gif)

![Up at the foot, strip](up_at_foot_strip.png)
