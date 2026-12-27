extends Camera2D

@export var look_distance := Vector2(48.0, 28.0)
@export var response := 5.0


func _process(delta: float) -> void:
	if not is_current():
		return

	var bounds := get_viewport().get_visible_rect()
	var pointer := get_viewport().get_mouse_position()
	var target := Vector2.ZERO
	if bounds.has_point(pointer) and get_window().has_focus():
		var relative := (pointer - bounds.position) / bounds.size * 2.0 - Vector2.ONE
		target = relative * look_distance / zoom

	offset = offset.lerp(target, 1.0 - exp(-response * delta))
