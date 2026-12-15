@tool
extends Control
class_name RubiconJudgmentDisplay

@export var animation_player: AnimationPlayer:
	set(value):
		animation_player = value
		notify_property_list_changed()
		update_configuration_warnings()

@export_group("Animations", "animation_")
@export var animation_perfect: StringName = &"judgment_perfect"
@export var animation_great: StringName = &"judgment_great"
@export var animation_good: StringName = &"judgment_good"
@export var animation_okay: StringName = &"judgment_okay"
@export var animation_bad: StringName = &"judgment_bad"
@export var animation_miss: StringName = &"judgment_miss"

func _validate_property(property: Dictionary) -> void:
	if property.name.begins_with("animation_") and property.name != &"animation_player":
		property.usage = PROPERTY_USAGE_DEFAULT if animation_player else PROPERTY_USAGE_STORAGE
		if !animation_player:
			return
		
		property.hint = PROPERTY_HINT_ENUM
		property.hint_string = ",".join(PackedStringArray([""])+animation_player.get_animation_list())

func spawn_judgment(result: RubiconLevelNoteHitResult.Judgment) -> void:
	var anim: StringName
	
	match result:
		RubiconLevelNoteHitResult.Judgment.JUDGMENT_PERFECT:
			anim = animation_perfect
		RubiconLevelNoteHitResult.Judgment.JUDGMENT_GREAT:
			anim = animation_great
		RubiconLevelNoteHitResult.Judgment.JUDGMENT_GOOD:
			anim = animation_good
		RubiconLevelNoteHitResult.Judgment.JUDGMENT_OKAY:
			anim = animation_okay
		RubiconLevelNoteHitResult.Judgment.JUDGMENT_BAD:
			anim = animation_bad
	
	if !animation_player.has_animation(anim):
		return
	
	animation_player.play(anim)
	animation_player.seek(0.0)

func kill_judgment() -> void:
	queue_free()

func _get_configuration_warnings() -> PackedStringArray:
	var warnings:PackedStringArray
	
	if animation_player == null:
		warnings.append(tr("This node requires an animation player to display. Make sure to assign one on the inspector"))
	
	return warnings
