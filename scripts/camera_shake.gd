extends Camera2D

var _strength := 0.0
var _remaining := 0.0
var _duration := 0.0
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	GameManager.request_screen_shake.connect(shake)
	SettingsManager.changed.connect(_on_setting)


func _on_setting(key: StringName, value: Variant) -> void:
	if key == &"shake" and not value:
		_remaining = 0.0
		_strength = 0.0
		offset = Vector2.ZERO


func shake(intensity: float, duration: float) -> void:
	if not SettingsManager.get_value(&"shake") or duration <= 0.0 or intensity < _strength:
		return
	_strength = intensity
	_duration = duration
	_remaining = duration


func _process(delta: float) -> void:
	if _remaining <= 0.0:
		return
	_remaining = maxf(0.0, _remaining - delta) if GameManager.is_gameplay_active() or GameManager.victory_open else 0.0
	if _remaining == 0.0:
		offset = Vector2.ZERO
		_strength = 0.0
		return
	var radius := _strength * _remaining / _duration
	offset = (Vector2.from_angle(_random.randf_range(0.0, TAU)) * radius).round()
