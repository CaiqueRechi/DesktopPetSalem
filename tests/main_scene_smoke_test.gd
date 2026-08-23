extends SceneTree

var _failures := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var packedScene := load("res://scenes/main.tscn") as PackedScene
	_expect(packedScene != null, "Main scene should load.")
	if packedScene == null:
		quit(_failures)
		return

	var mainNode := packedScene.instantiate()
	get_root().add_child(mainNode)
	await process_frame

	var gameManager := mainNode.get_node_or_null("GameManager")
	_expect(gameManager != null, "Game manager should start.")
	if gameManager != null:
		_expect(gameManager.islandController != null, "Island controller should start.")
		_expect(gameManager.islandController.grassField.patches.size() == 12, "Island should create twelve grass patches.")
		_expect(gameManager.islandWorkController != null, "Grass work loop should start.")
		gameManager.islandWorkController.pauseForInteraction(0.2)
		_expect(gameManager.islandWorkController.isWaiting(), "Interactions should pause island work.")
		var hasReservedPatch := false
		for patch in gameManager.islandController.grassField.patches:
			hasReservedPatch = hasReservedPatch or patch.isReserved
		_expect(not hasReservedPatch, "Pausing work should release the reserved grass patch.")

	mainNode.free()
	await process_frame
	quit(_failures)

func _expect(condition: bool, message: String) -> void:
	if condition:
		print("[PASS] %s" % message)
	else:
		_failures += 1
		push_error("[FAIL] %s" % message)
