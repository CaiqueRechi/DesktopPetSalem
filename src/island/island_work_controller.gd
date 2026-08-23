extends Node
class_name IslandWorkController

enum WorkState {
	SEEKING,
	WALKING,
	CUTTING,
	RESTING,
	WAITING
}

const CUT_DURATION := 1.15
const REST_DURATION := 5.0
const RETRY_DURATION := 1.4
const CUTS_BEFORE_REST := 6

var workState := WorkState.WAITING
var cutsSinceRest := 0

var _petController: PetController
var _grassField: GrassField
var _currentPatch: GrassPatch
var _actionTimer := Timer.new()
var _scheduledAction := Callable()

func setup(petController: PetController, grassField: GrassField) -> void:
	_petController = petController
	_grassField = grassField
	_petController.setAutonomyEnabled(false)
	_actionTimer.one_shot = true
	_actionTimer.timeout.connect(_runScheduledAction)
	add_child(_actionTimer)
	EventBus.islandStaminaChanged.emit(CUTS_BEFORE_REST, CUTS_BEFORE_REST)
	call_deferred("_seekGrass")

func pauseForInteraction(duration: float) -> void:
	_actionTimer.stop()
	if _currentPatch != null and is_instance_valid(_currentPatch):
		_currentPatch.release()
	_currentPatch = null
	_petController.setCuttingGrass(false)
	_petController.cancelDirectedMovement()
	_setWorkState(WorkState.WAITING)
	_schedule(_seekGrass, maxf(duration, 0.2))

func isWaiting() -> bool:
	return workState == WorkState.WAITING

func _seekGrass() -> void:
	_setWorkState(WorkState.SEEKING)
	_currentPatch = _grassField.reserveNearestPatch(_petController.position)
	if _currentPatch == null:
		_petController.force_state("sit")
		_setWorkState(WorkState.WAITING)
		_schedule(_seekGrass, RETRY_DURATION)
		return

	_setWorkState(WorkState.WALKING)
	var targetPosition := _currentPatch.global_position + Vector2(0.0, -21.0)
	var travelDuration := clampf(_petController.position.distance_to(targetPosition) / 78.0, 0.45, 1.8)
	_petController.walkTo(targetPosition, travelDuration, _startCutting)

func _startCutting() -> void:
	if _currentPatch == null or not is_instance_valid(_currentPatch):
		_petController.setCuttingGrass(false)
		_schedule(_seekGrass, RETRY_DURATION)
		return
	_setWorkState(WorkState.CUTTING)
	_petController.setCuttingGrass(true)
	_petController.force_state("judge")
	_schedule(_finishCutting, CUT_DURATION)

func _finishCutting() -> void:
	_petController.setCuttingGrass(false)
	if _grassField.cutPatch(_currentPatch):
		cutsSinceRest += 1
		EventBus.islandStaminaChanged.emit(CUTS_BEFORE_REST - cutsSinceRest, CUTS_BEFORE_REST)
	_currentPatch = null
	if cutsSinceRest >= CUTS_BEFORE_REST:
		_startResting()
		return
	_schedule(_seekGrass, 0.25)

func _startResting() -> void:
	_setWorkState(WorkState.RESTING)
	_petController.setCuttingGrass(false)
	_petController.force_state("sleep")
	_schedule(_finishResting, REST_DURATION)

func _finishResting() -> void:
	cutsSinceRest = 0
	EventBus.islandStaminaChanged.emit(CUTS_BEFORE_REST, CUTS_BEFORE_REST)
	_petController.stats.rest(8.0, _petController.personality)
	_seekGrass()

func _schedule(action: Callable, delay: float) -> void:
	_scheduledAction = action
	_actionTimer.start(delay)

func _runScheduledAction() -> void:
	if not _scheduledAction.is_valid():
		return
	var action := _scheduledAction
	_scheduledAction = Callable()
	action.call()

func _setWorkState(nextState: WorkState) -> void:
	if workState == nextState:
		return
	workState = nextState
	EventBus.islandWorkStateChanged.emit(WorkState.keys()[workState].to_lower())
