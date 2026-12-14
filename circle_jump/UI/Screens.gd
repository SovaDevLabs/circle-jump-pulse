extends Node

signal start_game

const SOUND_ON = preload("res://assets/images/buttons/audioOn.png")
const SOUND_OFF = preload("res://assets/images/buttons/audioOff.png")
const MUSIC_ON = preload("res://assets/images/buttons/musicOn.png")
const MUSIC_OFF = preload("res://assets/images/buttons/musicOff.png")

var current_screen = null
var theme_buttons = {}

onready var title = $TitleScreen/MarginContainer/VBoxContainer
onready var options = $SettingsScreen/MarginContainer/VBoxContainer
onready var results = $GameOverScreen/MarginContainer/VBoxContainer

func _ready():
	for button in get_tree().get_nodes_in_group("buttons"):
		button.connect("pressed", self, "_on_button_pressed", [button])
	update_audio_buttons()
	var theme_row = options.get_node("Themes")
	for theme_id in settings.THEME_NAMES:
		var button = Button.new()
		button.text = tr(settings.THEME_NAMES[theme_id])
		button.rect_min_size.y = 56
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.toggle_mode = true
		button.connect("pressed", settings, "change_theme", [theme_id])
		theme_row.add_child(button)
		theme_buttons[theme_id] = button
	change_screen($TitleScreen)

func update_audio_buttons():
	options.get_node("Buttons/Sound").texture_normal = SOUND_ON if settings.enable_sound else SOUND_OFF
	options.get_node("Buttons/Music").texture_normal = MUSIC_ON if settings.enable_music else MUSIC_OFF

func apply_theme(accent):
	title.get_node("Title/Jump").add_color_override("font_color", accent)
	title.get_node("Best").add_color_override("font_color", accent)
	title.get_node("Play").add_color_override("font_color", accent)
	for theme_id in theme_buttons:
		theme_buttons[theme_id].set_pressed_no_signal(theme_id == settings.selected_theme)

func update_best(score):
	title.get_node("Best").text = tr("BEST  %d") % score

func _on_button_pressed(button):
	if not is_instance_valid(current_screen) or not current_screen.is_a_parent_of(button):
		return
	if settings.enable_sound:
		$Click.play()
	match button.name:
		"About":
			change_screen($AboutScreen)
		"Home":
			change_screen($TitleScreen)
		"Play":
			change_screen(null)
			emit_signal("start_game")
		"Settings":
			change_screen($SettingsScreen)
		"Sound":
			settings.enable_sound = not settings.enable_sound
			update_audio_buttons()
			settings.save_settings()
		"Music":
			settings.enable_music = not settings.enable_music
			update_audio_buttons()
			settings.save_settings()

func change_screen(next_screen):
	if current_screen:
		current_screen.disappear()
	current_screen = next_screen
	if current_screen:
		current_screen.appear()

func game_over(score_index):
	var game = get_parent()
	var score_label = results.get_node("Score")
	var score_box = results.get_node("Scores")
	for child in score_box.get_children():
		score_box.remove_child(child)
		child.queue_free()
	score_label.text = tr("Score: %s    Level: %s") % [game.score, game.level]
	for index in range(game.highscores.size()):
		var entry = game.highscores[index]
		var row = score_label.duplicate()
		var font = row.get_font("font").duplicate()
		font.size = 23
		row.add_font_override("font", font)
		if index == score_index:
			row.add_color_override("font_color", settings.theme.circle_static)
		row.text = "%2d.  %s   ·   %s" % [index + 1, entry.name, entry.score]
		score_box.add_child(row)
	change_screen($GameOverScreen)

func enter_name():
	$EnterNameScreen.reset_name()
	change_screen($EnterNameScreen)
