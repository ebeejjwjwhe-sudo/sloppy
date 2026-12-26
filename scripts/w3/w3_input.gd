class_name W3Input
extends RefCounted
## World 3'ün tuşları. Proje ayarına dokunmadan çalışma anında eklenir.

const KEYS: Dictionary[StringName, Array] = {
	&"w3_left": [KEY_A, KEY_LEFT], &"w3_right": [KEY_D, KEY_RIGHT], &"w3_up": [KEY_W, KEY_UP], &"w3_down": [KEY_S, KEY_DOWN], &"w3_jump": [KEY_SPACE],
	&"w3_copy": [KEY_C], &"w3_paste": [KEY_V], &"w3_strip": [KEY_X], &"w3_dash": [KEY_SHIFT], &"w3_form": [KEY_R], &"w3_act": [KEY_E], &"w3_out": [KEY_Q], &"w3_fill": [KEY_F],
}


static func install() -> void:
	for action in KEYS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for code: Key in KEYS[action]:
			var event := InputEventKey.new()
			event.physical_keycode = code
			InputMap.action_add_event(action, event)