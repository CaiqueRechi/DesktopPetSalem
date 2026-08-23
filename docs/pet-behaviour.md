# Pet Behaviour

Salem uses a finite state machine with the following MVP states:

```text
idle
walk
sit
sleep
eat
play
stretch
curious
judge
```

The next state is selected by `PetBehaviourConfig.calculate_next_state()`.

Inputs considered:

- current state
- mood
- personality profile
- time period
- weighted randomness

## Needs

Needs are normalized from 0 to 100:

- energy
- hunger
- affection

These values are intentionally non-punitive. Low hunger does not harm Salem; it only makes eating more likely. Low energy makes sleep and sitting more likely.

## Moods

Moods are:

```text
happy
sleepy
playful
curious
hungry
grumpy
neutral
```

Mood calculation is centralized in `PetStats`.

## Special Animation

`judge` is Salem filing his claws while judging a suspiciously red test result. It is currently triggered by `tests_failed` and the `code_review_judgement` random event.

## Personality

`PersonalityProfile` contains:

- playfulness
- sleepiness
- curiosity
- sociability
- chaos

Salem's defaults lean curious, playful, and a bit sleepy.

## Island Work

The autonomous FSM pauses while `IslandWorkController` directs Salem around the
island. Directed walking still uses the normal `walk` state and animations, but
the work controller owns the destination and advances the cut/rest loop. This
prevents the random FSM timer from replacing a work state halfway to a patch.

Salem faces each directed destination. Interactions temporarily suspend island
work and release the current grass reservation so pet actions, object actions,
and short events can take control without overlapping the autonomous loop.
