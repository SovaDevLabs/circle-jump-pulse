extends Node

signal theme_changed

const MAX_SCORES = 10
const SCORE_FILE = "user://highscores.save"
const SETTINGS_FILE = "user://settings.save"
const THEME_NAMES = {
	"NEON1": "Neon",
	"NEON2": "Midnight",
	"NEON3": "Sunset",
	"PULSE": "Pulse"
}

var enable_sound = false
var enable_music = false
var selected_theme = "NEON1"
var theme
var circles_per_level = 5

var color_schemes = {
	"NEON1": {
		"background": Color8(18, 19, 38),
		"player_body": Color8(203, 255, 0),
		"player_trail": Color8(204, 100, 255),
		"circle_fill": Color8(255, 50, 130),
		"circle_static": Color8(0, 255, 145),
		"circle_limited": Color8(210, 105, 255)
	},
	"NEON2": {
		"background": Color8(9, 12, 19),
		"player_body": Color8(246, 255, 0),
		"player_trail": Color8(255, 255, 255),
		"circle_fill": Color8(255, 0, 110),
		"circle_static": Color8(151, 255, 48),
		"circle_limited": Color8(171, 120, 255)
	},
	"NEON3": {
		"background": Color8(38, 22, 42),
		"player_body": Color8(255, 85, 200),
		"player_trail": Color8(255, 148, 0),
		"circle_fill": Color8(255, 148, 0),
		"circle_static": Color8(255, 199, 110),
		"circle_limited": Color8(237, 135, 255)
	},
	"PULSE": {
		"background": Color8(9, 25, 42),
		"player_body": Color8(252, 236, 160),
		"player_trail": Color8(117, 176, 255),
		"circle_fill": Color8(255, 153, 165),
		"circle_static": Color8(94, 237, 243),
		"circle_limited": Color8(255, 145, 172)
	}
}

func _ready():
	var file = File.new()
	if open_saved_file(file, SETTINGS_FILE):
		enable_sound = file.get_var() == true
		enable_music = file.get_var() == true
		var preferred_theme = file.get_var()
		if preferred_theme is String and color_schemes.has(preferred_theme):
			selected_theme = preferred_theme
		file.close()
	theme = color_schemes[selected_theme]

func open_saved_file(file, path):
	if file.open(path, File.READ) == OK:
		return true
	# Standalone installations used Godot's default project data directory.
	if OS.has_environment("APP_ID"):
		return false
	var data_dir = OS.get_user_data_dir().get_base_dir()
	for legacy_dir in ["godot", "Godot"]:
		var old_dir = data_dir.plus_file(legacy_dir).plus_file("app_userdata/circle_jump")
		if file.open(old_dir.plus_file(path.get_file()), File.READ) == OK:
			return true
	return false

func change_theme(theme_id):
	selected_theme = theme_id
	theme = color_schemes[theme_id]
	save_settings()
	emit_signal("theme_changed")

func save_settings():
	var file = File.new()
	if file.open(SETTINGS_FILE + ".tmp", File.WRITE) != OK:
		return
	file.store_var(enable_sound)
	file.store_var(enable_music)
	file.store_var(selected_theme)
	file.close()
	Directory.new().rename(SETTINGS_FILE + ".tmp", SETTINGS_FILE)

func load_scores():
	var file = File.new()
	var scores = []
	if not open_saved_file(file, SCORE_FILE):
		return scores
	var data = file.get_var()
	file.close()
	if data is Array:
		for entry in data:
			if entry is Dictionary and entry.get("name") is String and entry.get("score") is int and entry.score > 0:
				scores.append({"name": entry.name.substr(0, 18), "score": entry.score})
	sort_scores(scores)
	return scores

func score_is_higher(first, second):
	return first.score > second.score

func sort_scores(scores):
	scores.sort_custom(self, "score_is_higher")
	if scores.size() > MAX_SCORES:
		scores.resize(MAX_SCORES)

func save_scores(scores):
	var file = File.new()
	if file.open(SCORE_FILE + ".tmp", File.WRITE) != OK:
		return
	file.store_var(scores)
	file.close()
	Directory.new().rename(SCORE_FILE + ".tmp", SCORE_FILE)
