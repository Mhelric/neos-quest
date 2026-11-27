# Fix preview: Neo's feet stay on the side slopes

These captures come from the real game in Dawnhearth field, at 4× zoom, with the old game on the left and the fix on the right. The GIFs play in a Markdown viewer, and the strips show 5 moments from each clip. In each clip Neo starts as low as he can (on the grass beside the foot of the steps, or at the plateau's front corner), walks the whole flight, and walks back with only **left / right** held.

## What changed

- **His boots stay on the planks.** Before, the lane let Neo walk 13 px below the steps' diagonal, which put his feet out over the green lip and the dirt cliff under the planks. Now, along the flight, his feet stay no more than 5 px below the diagonal.
  - The planks' bottom edge is a sawtooth. With his boots 3 px to each side of his feet, 5 px is as low as he can go before his front boot reaches over the next plank's lip.
- **The top of the slope is the same as before.** On the plateau and the top plank, Neo stands and walks exactly as low as he used to. Walking down, his feet follow the top plank's flat bottom edge onto the flight. Walking back up, they follow it down again, so he's back on the plateau exactly where he started.
- **You still step on from anywhere, as before.** At the foot, if you step on low, he's lifted up onto the planks smoothly as he walks in (over the 6 px apron at the end, no jump). Walking back off at the foot, he stays at the planks' bottom edge.
- **Nothing else changed.** Pressing up or down still moves him within the lane, and a fresh push past the edge mid-flight still hops him off. His height on the steps still doesn't drift.

## West slope (Pine Ridge): from the lowest spot at the foot

![Bottom edge, west](bottom_edge.gif)

![Bottom edge, west, strip](bottom_edge_strip.png)

## East slope (Lookout): from the lowest spot at the foot

![Bottom edge, east](east_bottom_edge.gif)

![Bottom edge, east, strip](east_bottom_edge_strip.png)

## From the plateau's front corner, down and back

At the top, before and after are the same; only the middle of the flight differs.

![From the plateau corner](plateau_corner.gif)

![From the plateau corner, strip](plateau_corner_strip.png)
