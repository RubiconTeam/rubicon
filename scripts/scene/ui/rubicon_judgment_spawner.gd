@tool
extends Control
class_name RubiconJudgmentSpawner

@export var level_note_controller:RubiconLevelNoteController:
	set(value):
		if value != level_note_controller and level_note_controller != null and level_note_controller.note_changed.is_connected(note_changed):
			level_note_controller.disconnect("note_changed", note_changed)
		
		level_note_controller = value
		update_configuration_warnings()
		
		if level_note_controller != null:
			level_note_controller.connect("note_changed", note_changed)

@export var spawn_limit: int = 3
@export var judgment_scene: PackedScene

@export_group("Enabled Ratings", "rating_")
@export var rating_perfect: bool = true:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_PERFECT] = value

@export var rating_great: bool = true:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_GREAT] = value

@export var rating_good: bool = true:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_GOOD] = value

@export var rating_okay: bool = true:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_OKAY] = value

@export var rating_bad: bool = true:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_BAD] = value

@export var rating_miss: bool = false:
	set(value):
		rating_perfect = value
		_rating_enabled[RubiconLevelNoteHitResult.Judgment.JUDGMENT_MISS] = value

@export_group("Advanced")
@export var default_note_controller_to_unique: bool = true
@export var unique_controller_name: StringName = &"Player"

var active_judgments: Array[Node]: set = _set_active_judgments

var _rating_enabled: Dictionary[RubiconLevelNoteHitResult.Judgment, bool] = {
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_PERFECT: true,
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_GREAT: true,
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_GOOD: true,
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_OKAY: true,
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_BAD: true,
	RubiconLevelNoteHitResult.Judgment.JUDGMENT_MISS: false,
}

var is_tree_root:bool:
	get():
		if !is_inside_tree():
			return false
		
		if get_tree() != null and self == get_tree().edited_scene_root:
			return true
		return false

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_READY, NOTIFICATION_PARENTED:
			if Engine.is_editor_hint() and is_inside_tree():
				_get_default_controller()
		
		NOTIFICATION_EDITOR_PRE_SAVE:
			for judgment: Node in active_judgments:
				judgment.queue_free()
			active_judgments.clear()

func note_changed(result:RubiconLevelNoteHitResult, has_ending_row:bool = false):
	# Prevent judgments from spawning when scrubbing through the song for performance reasons
	if Engine.is_editor_hint():
		var clock_player: AnimationPlayer = level_note_controller._level.clock.animation_player
		if !clock_player.is_playing():
			return
	
	if result == null or result.scoring_rating == result.Judgment.JUDGMENT_NONE:
		return
	
	if !_rating_enabled[result.scoring_rating]:
		return
	
	var is_valid_hit: bool = result.scoring_hit == result.Hit.HIT_COMPLETE and !has_ending_row
	var is_starting_hold: bool = result.scoring_hit == result.Hit.HIT_INCOMPLETE and has_ending_row
	
	if !is_valid_hit and !is_starting_hold:
		return
	
	var judgment: Node = judgment_scene.instantiate()
	add_child(judgment)
	judgment.spawn_judgment(result.scoring_rating)
	
	if active_judgments.size() >= spawn_limit:
		var oldest_judgment: Node = active_judgments[0]
		active_judgments.remove_at(0)
		oldest_judgment.queue_free()
	
	active_judgments.push_back(judgment)

func _set_active_judgments(value: Array[Node]) -> void:
	active_judgments = value

func _get_default_controller() -> void:
	if !level_note_controller and default_note_controller_to_unique:
		
		var root: Node = get_tree().edited_scene_root
		var unique_controller_path: String = "%%%s" % [unique_controller_name]
		if root.has_node(unique_controller_path):
			level_note_controller = root.get_node(unique_controller_path)

func _get_configuration_warnings() -> PackedStringArray:
	var warnings:PackedStringArray
	
	if judgment_scene == null:
		warnings.append(tr("This node requires a judgment scene template to spawn. Make sure to assign one on the inspector"))
	
	if !is_tree_root and level_note_controller == null:
		warnings.append(tr("This node requires a note controller to spawn judgments. Make sure to assign one on the inspector"))
	
	return warnings
