class_name FxParticleBurst
extends RefCounted

## GPU 粒子爆发工厂（对标 juice 研究：one_shot + explosiveness=1 + 颜色渐隐到 0）。
## 纯视觉：击杀爆裂、升序列仪式、卖出回收、锚点受击。用完自动释放。

static var _dot_texture: Texture2D = null

static func dot_texture() -> Texture2D:
	if _dot_texture != null:
		return _dot_texture
	var img := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	for y in range(16):
		for x in range(16):
			var d := Vector2(x - 7.5, y - 7.5).length() / 7.5
			var a := clampf(1.0 - d, 0.0, 1.0)
			img.set_pixel(x, y, Color(1, 1, 1, a * a))
	_dot_texture = ImageTexture.create_from_image(img)
	return _dot_texture

static func _ramp(colors: Array[Color]) -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array()
	gradient.colors = PackedColorArray()
	for i in range(colors.size()):
		gradient.add_point(float(i) / float(colors.size() - 1), colors[i])
	var tex := GradientTexture1D.new()
	tex.gradient = gradient
	return tex

static func _spawn(parent: Node2D, pos: Vector2, config: Dictionary) -> void:
	var particles := GPUParticles2D.new()
	particles.amount = int(config.get("amount", 16))
	particles.lifetime = float(config.get("lifetime", 0.5))
	particles.one_shot = true
	particles.explosiveness = 1.0
	particles.texture = dot_texture()
	var material := ParticleProcessMaterial.new()
	material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	material.emission_sphere_radius = float(config.get("radius", 6.0))
	material.direction = config.get("direction", Vector3(0, -1, 0))
	material.spread = float(config.get("spread", 180.0))
	material.initial_velocity_min = float(config.get("vel_min", 40.0))
	material.initial_velocity_max = float(config.get("vel_max", 90.0))
	material.gravity = config.get("gravity", Vector3(0, 60, 0))
	material.damping_min = float(config.get("damping", 30.0))
	material.damping_max = float(config.get("damping", 30.0)) + 20.0
	material.scale_min = float(config.get("scale_min", 2.0))
	material.scale_max = float(config.get("scale_max", 4.0))
	material.color_ramp = _ramp(config.get("colors", [Color.WHITE, Color.TRANSPARENT]))
	particles.process_material = material
	particles.position = pos
	particles.finished.connect(particles.queue_free)
	parent.add_child(particles)
	particles.emitting = true

## 击杀爆裂：碎屑四溅 + 短暂余光
static func kill(parent: Node2D, pos: Vector2, color: Color) -> void:
	_spawn(parent, pos, {
		"amount": 20, "lifetime": 0.55, "radius": 5.0,
		"vel_min": 50.0, "vel_max": 130.0, "gravity": Vector3(0, 90, 0),
		"colors": [Color.WHITE, color, Color(color.r, color.g, color.b, 0.0)]
	})

## 升序列仪式：魔药消化——金青色灵光升腾
static func promote(parent: Node2D, pos: Vector2, color: Color) -> void:
	_spawn(parent, pos, {
		"amount": 30, "lifetime": 1.0, "radius": 14.0,
		"direction": Vector3(0, -1, 0), "spread": 26.0,
		"vel_min": 36.0, "vel_max": 78.0, "gravity": Vector3(0, -40, 0),
		"colors": [Color.WHITE, color, Color("#69d9dc", 0.0)],
		"scale_min": 2.4, "scale_max": 5.0
	})

## 失控异变：暗紫爆裂 + 下坠残片
static func madness(parent: Node2D, pos: Vector2) -> void:
	_spawn(parent, pos, {
		"amount": 26, "lifetime": 0.7, "radius": 10.0,
		"vel_min": 40.0, "vel_max": 110.0, "gravity": Vector3(0, 120, 0),
		"colors": [Color("#e6b3ff"), Color("#7a3d99"), Color(0.2, 0.05, 0.3, 0.0)],
		"scale_min": 2.0, "scale_max": 4.6
	})

## 卖出回收：灰蓝灵丝上升散去
static func sell(parent: Node2D, pos: Vector2) -> void:
	_spawn(parent, pos, {
		"amount": 14, "lifetime": 0.8, "radius": 10.0,
		"direction": Vector3(0, -1, 0), "spread": 40.0,
		"vel_min": 24.0, "vel_max": 52.0, "gravity": Vector3(0, -26, 0),
		"colors": [Color("#cfe3e0"), Color("#7fa8b0", 0.6), Color(0.4, 0.6, 0.65, 0.0)],
		"scale_min": 1.8, "scale_max": 3.4
	})

## 锚点受击：红色冲击碎屑
static func anchor_hit(parent: Node2D, pos: Vector2) -> void:
	_spawn(parent, pos, {
		"amount": 24, "lifetime": 0.6, "radius": 12.0,
		"vel_min": 70.0, "vel_max": 150.0, "gravity": Vector3(0, 40, 0),
		"colors": [Color.WHITE, Color("#d45b66"), Color(0.83, 0.36, 0.4, 0.0)]
	})
