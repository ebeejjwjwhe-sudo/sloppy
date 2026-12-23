extends RefCounted

## Kesilen kareler de burada saklanır.
static var _textures: Dictionary[String, Texture2D] = {}
static var _images: Dictionary[String, Image] = {}


static func texture(path: String) -> Texture2D:
	if _textures.has(path):
		return _textures[path]
	var result: Texture2D
	if ResourceLoader.exists(path):
		result = ResourceLoader.load(path) as Texture2D
	if result == null and FileAccess.file_exists(path):
		var source := Image.load_from_file(path)
		if source != null and not source.is_empty():
			result = ImageTexture.create_from_image(source)
	if result != null:
		_textures[path] = result
	else:
		push_error("Piksel görseli yüklenemedi: " + path)
	return result


## Sayfanın bellekteki kopyası; ekran kartından her seferinde geri okunmaz.
static func image(path: String) -> Image:
	if not _images.has(path):
		_images[path] = texture(path).get_image()
	return _images[path]


## Sayfadan kesilmiş kendi başına doku. Imleç shader'ı UV'yi 0-1 beklediği için AtlasTexture yetmez.
static func cut(path: String, region: Rect2i) -> Texture2D:
	var key := "%s@%s" % [path, region]
	if not _textures.has(key):
		_textures[key] = ImageTexture.create_from_image(image(path).get_region(region))
	return _textures[key]


static func burst(parent: Node, origin: Vector2, tint: Color, broken := false, count := 5) -> void:
	var sparks := CPUParticles2D.new()
	sparks.emitting = false
	sparks.one_shot = true
	sparks.amount = 16 if broken else count
	sparks.lifetime = 0.42 if broken else 0.22
	sparks.explosiveness = 1.0
	sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE_SURFACE
	sparks.emission_sphere_radius = 12.0 if broken else 6.0
	sparks.direction = Vector2.UP
	sparks.spread = 160.0 if broken else 75.0
	sparks.gravity = Vector2(0, 340)
	sparks.initial_velocity_min = 75.0
	sparks.initial_velocity_max = 165.0 if broken else 115.0
	sparks.scale_amount_min = 2.0
	sparks.scale_amount_max = 4.0 if broken else 3.0
	sparks.color = tint
	sparks.z_index = 4
	parent.add_child(sparks)
	sparks.global_position = origin
	sparks.finished.connect(sparks.queue_free)
	sparks.emitting = true
	if broken:
		var ring := Line2D.new()
		ring.closed = true
		ring.default_color = Color.WHITE
		ring.width = 2.0
		ring.z_index = 4
		for i in 24:
			ring.add_point(Vector2.from_angle(TAU * i / 24.0) * 24.0)
		parent.add_child(ring)
		ring.global_position = origin
		ring.scale = Vector2.ONE * 0.75
		var pulse := ring.create_tween()
		pulse.tween_property(ring, "scale", Vector2.ONE * 1.85, 0.21)
		pulse.parallel().tween_property(ring, "modulate:a", 0.0, 0.16).set_delay(0.05)
		pulse.tween_callback(ring.queue_free)
