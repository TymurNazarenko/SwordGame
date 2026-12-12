extends Node

const WINDOW_MS := 200 # Max time between presses

# Normal actions mapped to double-tap actions
var double_taps := {
	"swing_left": "dash_swing_left",
	"swing_right": "dash_swing_right",
	"move_right": "dash_right",
	"move_left": "dash_left",
}
var _last_press := {}

func _process(_delta: float) -> void:
	for single in double_taps:
		var double: String = double_taps[single]
		
		if Input.is_action_just_pressed(single):
			var now := Time.get_ticks_msec()
			if _last_press.has(single) and now - _last_press[single] <= WINDOW_MS:
				_pulse(double)
				_last_press.erase(single)  # so a triple tap doesn't fire twice
			else:
				_last_press[single] = now

func _pulse(action: String) -> void:
	_send(action, true)
	# Hold for one full physics tick so _physics_process() can see it
	await get_tree().physics_frame
	_send(action, false)

func _send(action: String, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)
