# Island and Grass Loop

Salem now lives on a small original floating island inside the desktop window.
The first island loop is intentionally autonomous so it can remain visible
while the user works without demanding constant input.

## Loop

1. The field creates twelve grass patches across the island.
2. Salem reserves the nearest available patch.
3. He walks to it and plays a cutting animation.
4. One unit of grass enters the available stock and lifetime total.
5. The patch regrows after a staggered 15–25 second delay.
6. Salem rests after six cuts, restores stamina, and resumes work.

The island shows Salem's current work state and six stamina markers. The HUD
shows available grass beside Cozy Points. Available grass and lifetime grass
cut are persisted in `user://save.json`.

## Presentation and Feedback

The island uses layered runtime-drawn terrain, soil depth, stones, flowers,
ambient motes, and pond ripples. Grass patches vary in height, sway while
available, pulse when reserved, and release a short burst when cut. Salem faces
his destination while walking, and resource counters pulse when their values
increase.

Disabling animations freezes ambient island motion together with Salem's
animation. User actions, object actions, random events, and developer events
temporarily pause the work loop, release its reserved patch, and resume cleanly
after the interaction.

## Responsibilities

- `IslandController` owns the island presentation and saved grass economy.
- `GrassField` owns patch placement, reservation, and collection.
- `GrassPatch` owns availability, cutting feedback, and regrowth timing.
- `IslandWorkController` coordinates Salem's seek, walk, cut, and rest cycle.
- `GrassEconomy` contains the persisted resource totals.

The artwork is drawn by the project at runtime and does not reuse Ropuka's
assets, names, island layout, or branding.

## Next Capabilities

Grass spending, tool upgrades, decoration placement, collections, and audio are
separate capabilities. They should consume this loop instead of adding purchase
or catalogue rules to `GrassField` or `IslandWorkController`.
