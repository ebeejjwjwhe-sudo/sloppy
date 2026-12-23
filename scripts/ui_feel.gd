class_name UiFeel
extends Node
## Oyundaki her düğmeye kendiliğinden basma sesi ve ezilme efekti takar. AudioManager ekler.
## Yeni düğme için kod gerekmez. Pasif düğmeye basınca kilit sesi çıkar ve düğme başını sallar.


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node)


func _on_node(node: Node) -> void:
	if not node is BaseButton or node.has_meta(&"ui_feel"):
		return
	var button := node as BaseButton
	button.set_meta(&"ui_feel", true)
	button.button_down.connect(_press.bind(button))
	button.button_up.connect(_release.bind(button))
	button.gui_input.connect(_poke.bind(button))


func _tween(item: Control) -> Tween:
	if item.has_meta(&"ui_tween"):
		var previous := item.get_meta(&"ui_tween") as Tween
		if previous != null:
			previous.kill()
	item.pivot_offset = item.size * 0.5
	# Oyun duraklatılmışken de oynar.
	var tween := item.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS).set_ignore_time_scale(true)
	item.set_meta(&"ui_tween", tween)
	return tween


func _press(button: BaseButton) -> void:
	AudioManager.play_ui(&"click")
	if button.is_inside_tree():
		_tween(button).tween_property(button, "scale", Vector2(0.94, 0.88), 0.04)


func _release(button: BaseButton) -> void:
	if button.is_inside_tree():
		_tween(button).tween_property(button, "scale", Vector2.ONE, 0.3).from(Vector2(1.05, 1.08)).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _poke(event: InputEvent, button: BaseButton) -> void:
	if button.disabled and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		AudioManager.play_ui(&"locked")
		var tween := _tween(button)
		for angle: float in [0.03, -0.03, 0.018, 0.0]:
			tween.tween_property(button, "rotation", angle, 0.045)


## Ortadan dışa saçılan ışın çizgileri. Kendi kendine silinir.
static func sparkle(parent: Control, center: Vector2, tint: Color, reach := 34.0) -> void:
	var burst := Control.new()
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.position = center
	burst.z_index = 1
	burst.set_meta(&"t", 0.0)
	burst.draw.connect(func() -> void:
		var t: float = burst.get_meta(&"t")
		for i in 12:
			var ray := Vector2.from_angle(i * TAU / 12 + 0.2)
			var far := reach * (0.75 + 0.25 * (i % 2))
			burst.draw_line(ray * far * (0.35 + 0.55 * t), ray * far * (0.55 + 0.6 * t), Color(tint, 1.0 - t), 3.0)
	)
	parent.add_child(burst)
	var tween := burst.create_tween().set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_method(func(t: float) -> void:
		burst.set_meta(&"t", t)
		burst.queue_redraw()
	, 0.0, 1.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(burst.queue_free)
