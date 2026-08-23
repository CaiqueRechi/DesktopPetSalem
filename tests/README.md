# Tests

The MVP includes a small headless smoke test for domain rules.

Run it with Godot installed:

```text
godot --headless --path . --script res://tests/domain_cli_test.gd
```

The test covers:

- mood calculation
- weighted state selection
- random event conditions
- time period mapping
- save default merge behaviour
- grass collection and save restoration
- grass patch reservation and release
- Salem's directed movement facing

Run the scene bootstrap smoke test with:

```bash
godot --headless --path . --script res://tests/main_scene_smoke_test.gd
```

It verifies that the main scene starts the game manager, island, twelve grass
patches, and autonomous work controller. It also verifies that interactions
pause island work and release the reserved grass patch.
