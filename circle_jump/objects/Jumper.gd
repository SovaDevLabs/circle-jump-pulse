extends Area2D

signal captured
signal died

const JUMP_SPEED = 1500.0
const EXIT_MARGIN = 24.0
const TRAIL_LENGTH = 16
const TRAIL_STEP = 6.0

onready var trail = $Trail/Points
var velocity = Vector2.ZERO
var target = null
var dead = false

func _ready():
	$Sprite.material.set_shader_param("color", settings.theme.player_body)
	var trail_color = settings.theme.player_trail
	trail.gradient.set_color(1, trail_color)
	trail_color.a = 0
	trail.gradient.set_color(0, trail_color)

func _unhandled_input(event):
	# XWayland touch IDs need not start at zero. Accept any press that
	# reached the playfield. Detaching synchronously also ignores paired
	# touch/mouse events and further taps while the ship is in flight.
	if dead or not is_instance_valid(target) or get_tree().paused:
		return
	if event is InputEventScreenTouch:
		if not event.pressed:
			return
	elif event is InputEventMouseButton:
		if event.button_index != BUTTON_LEFT or not event.pressed:
			return
	elif not event.is_action_pressed("ui_accept"):
		return
	jump()
	get_tree().set_input_as_handled()

func jump():
	target.implode()
	target = null
	velocity = transform.x * JUMP_SPEED
	update()
	if settings.enable_sound:
		$Jump.play()

func _on_Jumper_area_entered(area):
	if dead or is_instance_valid(target) or area.imploding:
		return
	target = area
	velocity = Vector2.ZERO
	emit_signal("captured", area)
	update()
	if settings.enable_sound:
		$Capture.play()

func _physics_process(delta):
	if is_instance_valid(target):
		global_transform = target.orbit_position.global_transform
	else:
		position += velocity * delta
		# Compare in playfield coordinates, before Window applies the
		# display scale and letterboxing. Allow the whole ship to leave.
		var screen_position = get_global_transform_with_canvas().origin
		if not get_viewport_rect().grow(EXIT_MARGIN).has_point(screen_position):
			die()
			return
	var count = trail.get_point_count()
	if count > 0 and trail.get_point_position(count - 1).distance_squared_to(position) < TRAIL_STEP * TRAIL_STEP:
		return
	if count >= TRAIL_LENGTH:
		trail.remove_point(0)
	trail.add_point(position)

func _draw():
	if is_instance_valid(target):
		var aim_color = settings.theme.player_body
		aim_color.a = 0.6
		draw_line(Vector2(24, 0), Vector2(57, 0), aim_color, 2.0, true)
		draw_circle(Vector2(63, 0), 2.0, aim_color)

func die():
	if dead:
		return
	dead = true
	target = null
	emit_signal("died")
	queue_free()
