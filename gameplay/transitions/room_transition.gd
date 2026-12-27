extends Area2D

const TRANSITION_OWNER = &"room_transition_owner"

@export_category("Room Transition Configuration")
@export var target_spawn: Marker2D
@export var target_camera: Camera2D
@export var echo_shader_rect: ColorRect
@export var player: Node2D

@export_category("Transition Settings")
@export var transition_duration: float = 0.4
@export var level_start_reveal: bool = true
@export var reveal_duration: float = 0.8

var _shader_material: ShaderMaterial


func _ready() -> void:
	set_process(false)
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	if echo_shader_rect:
		_shader_material = echo_shader_rect.material as ShaderMaterial

	if level_start_reveal and _shader_material and _claim_overlay():
		_reveal_level()


func _claim_overlay() -> bool:
	if echo_shader_rect.has_meta(TRANSITION_OWNER):
		return false
	echo_shader_rect.set_meta(TRANSITION_OWNER, self)
	return true


func _release_overlay() -> void:
	set_process(false)
	echo_shader_rect.remove_meta(TRANSITION_OWNER)


func _reveal_level() -> void:
	_shader_material.set_shader_parameter("transition_size", 0.0)
	await get_tree().process_frame
	await get_tree().process_frame
	if not player:
		player = get_tree().get_first_node_in_group("Player") as Node2D
	if not player:
		player = get_tree().get_first_node_in_group("player") as Node2D
	set_process(true)
	_update_player_position_in_shader()
	await _animate_iris(1.0, reveal_duration)
	_release_overlay()


func _process(_delta: float) -> void:
	_update_player_position_in_shader()


func _update_player_position_in_shader() -> void:
	if player:
		var viewport_size = get_viewport_rect().size
		var screen_position = player.get_global_transform_with_canvas().origin
		_shader_material.set_shader_parameter("player_screen_pos", screen_position / viewport_size)


func _on_body_entered(body: Node2D) -> void:
	if not player and (body.is_in_group("Player") or body.is_in_group("player") or "player" in body.name.to_lower()):
		player = body
	if body != player:
		return

	if not _shader_material:
		_teleport_and_switch_camera.call_deferred()
		return
	if not _claim_overlay():
		return

	set_process(true)
	_update_player_position_in_shader()
	await _animate_iris(0.0, transition_duration)
	_teleport_and_switch_camera()
	_update_player_position_in_shader()
	await _animate_iris(1.0, transition_duration)
	_release_overlay()


func _animate_iris(size: float, duration: float) -> void:
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_shader_material, "shader_parameter/transition_size", size, duration)
	await tween.finished


func _teleport_and_switch_camera() -> void:
	if target_spawn:
		player.global_position = target_spawn.global_position
		if player is CharacterBody2D:
			player.velocity = Vector2.ZERO
		player.reset_physics_interpolation()
	if target_camera:
		target_camera.make_current()
		target_camera.reset_smoothing()
		target_camera.force_update_scroll()
