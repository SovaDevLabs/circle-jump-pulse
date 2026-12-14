extends Area2D

signal full_orbit

enum Modes {STATIC, LIMITED}

const ORBIT_SPEED = 4.0
const MAX_ORBITS = 3

onready var orbit_position = $Pivot/OrbitPosition
onready var move_tween = $MoveTween

var radius = 120.0
var rotation_speed = ORBIT_SPEED
var mode = Modes.STATIC
var move_range = 0.0
var move_speed = 2.0
var current_orbits = 0
var orbit_start = 0.0
var jumper = null
var imploding = false

func init(at_position, level = 1):
	position = at_position
	mode = Modes.LIMITED if randf() < (level - 1.0) / (level + 9.0) else Modes.STATIC
	var move_chance = clamp(level - 10, 0, 9) / 10.0
	if randf() < move_chance:
		move_range = max(25.0, 100.0 * rand_range(0.75, 1.25) * move_chance)
		move_range *= -1.0 if randi() % 2 == 0 else 1.0
		move_speed = max(2.5 - ceil(level / 5.0) * 0.25, 0.75)
	var small_chance = clamp((level - 10) / 20.0, 0.0, 0.9)
	if randf() < small_chance:
		radius = max(50.0, radius - level * rand_range(0.75, 1.25))
	$Sprite.material = $Sprite.material.duplicate()
	$SpriteEffect.material = $Sprite.material
	$CollisionShape2D.shape = $CollisionShape2D.shape.duplicate()
	$CollisionShape2D.shape.radius = radius - 25.0
	$Sprite.scale = Vector2.ONE * (radius * 2.0 / $Sprite.texture.get_width())
	orbit_position.position.x = radius
	rotation_speed = ORBIT_SPEED if randi() % 2 == 0 else -ORBIT_SPEED
	var limited = mode == Modes.LIMITED
	$Sprite.material.set_shader_param("color", settings.theme.circle_limited if limited else settings.theme.circle_static)
	$Label.visible = limited
	$Label.text = str(MAX_ORBITS)
	set_physics_process(false)
	set_tween()

func _physics_process(delta):
	$Pivot.rotation += rotation_speed * delta
	var arc = $Pivot.rotation - orbit_start
	if abs(arc) >= TAU:
		current_orbits += 1
		orbit_start += sign(arc) * TAU
		emit_signal("full_orbit")
		if mode == Modes.LIMITED:
			$Label.text = str(MAX_ORBITS - current_orbits)
			if current_orbits >= MAX_ORBITS:
				jumper.die()
				return
			if settings.enable_sound:
				$Beep.play()
	if mode == Modes.LIMITED:
		update()

func implode():
	if imploding:
		return
	imploding = true
	jumper = null
	set_physics_process(false)
	set_deferred("monitorable", false)
	move_tween.stop_all()
	update()
	$AnimationPlayer.play("implode")
	yield($AnimationPlayer, "animation_finished")
	queue_free()

func capture(target):
	current_orbits = 0
	jumper = target
	$AnimationPlayer.play("capture")
	$Pivot.rotation = (jumper.position - position).angle()
	orbit_start = $Pivot.rotation
	# Input can arrive before the first physics tick, including on replay.
	jumper.global_transform = orbit_position.global_transform
	set_physics_process(true)

func _draw():
	if mode != Modes.LIMITED or not is_instance_valid(jumper):
		return
	var angle = $Pivot.rotation - orbit_start
	if abs(angle) < 0.01:
		return
	var fill_radius = radius * 0.5 * (current_orbits + 1.0) / MAX_ORBITS
	var steps = max(2, int(ceil(abs(angle) / TAU * 24)))
	var points = PoolVector2Array([Vector2.ZERO])
	for step in range(steps + 1):
		var direction = orbit_start + angle * step / steps
		points.append(Vector2(cos(direction), sin(direction)) * fill_radius)
	draw_colored_polygon(points, settings.theme.circle_fill)

func set_tween(_object = null, _key = null):
	if move_range == 0.0 or imploding:
		return
	move_range *= -1.0
	move_tween.interpolate_property(self, "position:x", position.x, position.x + move_range,
			move_speed, Tween.TRANS_QUAD, Tween.EASE_IN_OUT)
	move_tween.start()
