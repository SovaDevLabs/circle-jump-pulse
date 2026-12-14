extends Area2D

signal captured
signal died

const JUMP_SPEED = 1500.0
const TRAIL_LENGTH = 16
const TRAIL_STEP = 6.0
# Godot 3.x InputEvent::DEVICE_ID_TOUCH_MOUSE is not exposed to GDScript.
const TOUCH_MOUSE_DEVICE = -1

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
	# The GUI gets the emulated mouse event first. Only the original
	# touch retains its finger index, so use that for gameplay.
	if dead or not is_instance_valid(target) or get_tree().paused:
		return
	if event is InputEventScreenTouch:
		if event.index != 0 or not event.pressed:
			return
	elif event is InputEventMouseButton:
		if event.device == TOUCH_MOUSE_DEVICE or event.button_index != BUTTON_LEFT or not event.pressed:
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

func _on_VisibilityNotifier2D_screen_exited():
	if not is_instance_valid(target):
		die()
