extends Control

var direction := Vector2.ZERO
var touch_index: int = -1
var knob_position := Vector2.ZERO
var radius: float = 62.0


func _ready() -> void:
	custom_minimum_size = Vector2(170, 170)
	mouse_filter = Control.MOUSE_FILTER_STOP
	queue_redraw()


func _draw() -> void:
	var center := size / 2.0
	draw_circle(center, radius + 7, Color(0.04, 0.075, 0.095, 0.47))
	draw_arc(center, radius, 0, TAU, 64, Color(0.79, 0.68, 0.46, 0.78), 2.0, true)
	draw_circle(center + knob_position, 24, Color(0.24, 0.69, 0.68, 0.70))
	draw_arc(center + knob_position, 24, 0, TAU, 40, Color(0.83, 0.95, 0.92, 0.90), 1.5, true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and touch_index == -1:
			touch_index = event.index
			_update_knob(event.position)
		elif not event.pressed and event.index == touch_index:
			_release()
	elif event is InputEventScreenDrag and event.index == touch_index:
		_update_knob(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			touch_index = 99
			_update_knob(event.position)
		else:
			_release()
	elif event is InputEventMouseMotion and touch_index == 99:
		_update_knob(event.position)


func _update_knob(position_value: Vector2) -> void:
	knob_position = (position_value - size / 2.0).limit_length(radius)
	direction = knob_position / radius
	queue_redraw()


func _release() -> void:
	touch_index = -1
	knob_position = Vector2.ZERO
	direction = Vector2.ZERO
	queue_redraw()
