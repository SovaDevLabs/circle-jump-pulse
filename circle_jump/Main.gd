extends Node

const CIRCLE = preload("res://objects/Circle.tscn")
const JUMPER = preload("res://objects/Jumper.tscn")
const SUSPEND_GAP_MS = 750

var player
var score = 0
var highscores = []
var level = 1
var bonus = 1
var num_circles = 0
var active_run = false
var playing_music = false
var last_tick_ms = 0

func _ready():
	set_physics_process(false)
	randomize()
	highscores = settings.load_scores()
	settings.connect("theme_changed", self, "_apply_theme")
	_apply_theme()
	$HUD.hide()
	$Screens.update_best(best_score())

func _apply_theme():
	$Background/ColorRect.material.set_shader_param("base", settings.theme.background)
	$Background/ColorRect.material.set_shader_param("accent", settings.theme.circle_static)
	$Screens.apply_theme(settings.theme.circle_static)

func best_score():
	return highscores[0].score if not highscores.empty() else 0

func new_game():
	if active_run:
		return
	active_run = true
	last_tick_ms = OS.get_ticks_msec()
	set_physics_process(OS.has_feature("FRT") and OS.has_environment("APP_ID"))
	OS.low_processor_usage_mode = false
	score = 0
	bonus = 1
	num_circles = 0
	level = 1
	var start = $StartPosition.position
	$Camera2D.smoothing_enabled = true
	$Camera2D.position = start
	$Camera2D.reset_smoothing()
	player = JUMPER.instance()
	player.position = start + Vector2.UP * 120
	add_child(player)
	player.connect("captured", self, "_on_Jumper_captured")
	player.connect("died", self, "_on_Jumper_died")
	var first = spawn_circle(start)
	player.target = first
	first.capture(player)
	spawn_next_circle()
	$HUD.reset_score()
	$HUD.update_bonus(bonus)
	$HUD.show()
	if settings.enable_music:
		$Music.play()
		playing_music = true

func spawn_circle(at_position):
	var circle = CIRCLE.instance()
	add_child(circle)
	circle.connect("full_orbit", self, "reset_bonus")
	circle.init(at_position, level)
	return circle

func spawn_next_circle():
	if active_run and is_instance_valid(player) and is_instance_valid(player.target):
		var offset = Vector2(rand_range(-150, 150), rand_range(-500, -400))
		spawn_circle(player.target.position + offset)

func _on_Jumper_captured(object):
	if not active_run:
		return
	$Camera2D.position = object.position
	object.capture(player)
	var old_score = score
	score += bonus
	bonus += 1
	num_circles += 1
	$HUD.update_score(old_score, score)
	$HUD.update_bonus(bonus)
	if num_circles % settings.circles_per_level == 0:
		level += 1
		$HUD.show_message(tr("Level %s") % level)
	elif old_score <= best_score() and score > best_score():
		$HUD.show_message(tr("New record!"))
	call_deferred("spawn_next_circle")

func _on_Jumper_died():
	active_run = false
	set_physics_process(false)
	$Camera2D.smoothing_enabled = false
	OS.low_processor_usage_mode = true
	get_tree().call_group("circles", "implode")
	$HUD.hide()
	$Music.stop()
	playing_music = false
	if score > 0 and (highscores.size() < settings.MAX_SCORES or score > highscores[-1].score):
		$Screens.enter_name()
	else:
		$Screens.game_over(-1)

func record_score(player_name):
	var entry = {"name": player_name, "score": score}
	highscores.append(entry)
	settings.sort_scores(highscores)
	settings.save_scores(highscores)
	$Screens.update_best(best_score())
	$Screens.game_over(highscores.find(entry))

func reset_bonus():
	bonus = 1
	$HUD.update_bonus(bonus)

func pause_game():
	if active_run and not get_tree().paused:
		get_tree().paused = true
		OS.low_processor_usage_mode = true
		$HUD.set_paused(true)
		$Music.stream_paused = playing_music

func resume_game():
	last_tick_ms = OS.get_ticks_msec()
	get_tree().paused = false
	OS.low_processor_usage_mode = false
	$HUD.set_paused(false)
	$Music.stream_paused = false

func _physics_process(_delta):
	# Lomiri suspends the process when switching apps. FRT 3.6.2 does
	# not forward SDL focus loss. Pause before the first catch-up tick.
	_check_suspend(OS.get_ticks_msec())

func _check_suspend(now_ms):
	if now_ms - last_tick_ms >= SUSPEND_GAP_MS:
		pause_game()
	last_tick_ms = now_ms

func _notification(what):
	if what == MainLoop.NOTIFICATION_WM_FOCUS_OUT:
		pause_game()
