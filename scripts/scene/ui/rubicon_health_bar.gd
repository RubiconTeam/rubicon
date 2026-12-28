@tool
extends ProgressBar
class_name RubiconHealthBar

@export var health_module:RubiconHealthModule:
	set(value):
		if value != health_module and health_module != null and health_module.health_changed.is_connected(health_changed):
			health_module.disconnect("health_changed", health_changed)
		
		health_module = value
		update_configuration_warnings()
		
		if health_module != null:
			health_module.connect("health_changed", health_changed)

@export var path:Path2D
@export var path_follow:PathFollow2D:
	set(_value):
		path_follow = _value
		_on_value_changed(value)

@export_group("Advanced")
@export var default_health_module_to_unique: bool = true
@export var unique_health_module_name: StringName = &"RubiconHealthModule"

func _ready() -> void:
	_on_value_changed(value)
	
	if health_module != null:
		value = health_module.starting_health
		min_value = health_module.min_health
		max_value = health_module.max_health

func health_changed() -> void:
	value = health_module.health

func _on_value_changed(value: float) -> void:
	if path_follow != null and path_follow.is_inside_tree():
		path_follow.progress_ratio = get_as_ratio()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_READY, NOTIFICATION_PARENTED:
			if is_inside_tree():
				_get_default_health_module()

func _get_default_health_module() -> void:
	if Engine.is_editor_hint() and !health_module and default_health_module_to_unique:
		var root: Node = get_tree().edited_scene_root
		var unique_health_module_path: String = "%%%s" % [unique_health_module_name]
		if root.has_node(unique_health_module_path):
			health_module = root.get_node(unique_health_module_path)
