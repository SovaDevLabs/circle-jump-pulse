extends Node

signal start_game
signal a

var sound_buttons = {true: preload("res://assets/images/buttons/audioOn.png"),
					false: preload("res://assets/images/buttons/audioOff.png")}
var music_buttons = {true: preload("res://assets/images/buttons/musicOn.png"),
					false: preload("res://assets/images/buttons/musicOff.png")}
					
var current_screen = null

func _ready():
	register_buttons()
	change_screen($TitleScreen)
	
func register_buttons():
	var buttons = get_tree().get_nodes_in_group("buttons")
	for button in buttons:
		button.connect("pressed", self, "_on_button_pressed", [button])
		match button.name:
			"Ads":
				if not Engine.has_singleton("AdMob"):
					button.hide()
				if settings.enable_ads:
					button.text = "Disable Ads"
				else:
					button.text = "Enable Ads"
			"Sound":
				button.texture_normal = sound_buttons[settings.enable_sound]
			"Music":
				button.texture_normal = music_buttons[settings.enable_music]

func _on_button_pressed(button):
	if settings.enable_sound:
		$Click.play()
	match button.name:
		"About":
			change_screen($AboutScreen)
		"Ads":
			settings.enable_ads = !settings.enable_ads
			if settings.enable_ads:
				button.text = "Disable Ads"
			else:
				button.text = "Enable Ads"
		"Home":
			change_screen($TitleScreen)
		"Play":
			change_screen(null)
			yield(get_tree().create_timer(0.5), "timeout")
			emit_signal("start_game")
		"Settings":
			change_screen($SettingsScreen)
		"Sound":
			settings.enable_sound = !settings.enable_sound
			button.texture_normal = sound_buttons[settings.enable_sound]
			settings.save_settings()
		"Music":
			settings.enable_music = !settings.enable_music
			button.texture_normal = music_buttons[settings.enable_music]
			settings.save_settings()

func change_screen(new_screen):
	if current_screen:
		current_screen.disappear()
		yield(current_screen.tween, "tween_completed")
	current_screen = new_screen
	if new_screen:
		current_screen.appear()
		yield(current_screen.tween, "tween_completed")

func game_over(score, highscores, new_highscore):
	var score_label = $GameOverScreen/MarginContainer/VBoxContainer/Score
	var score_box = $GameOverScreen/MarginContainer/VBoxContainer/Scores
	
	for child in score_box.get_children():
		score_box.remove_child(child)
	
	score_label.text = "Score: %s" % score
	var index = 0
	var highlighted = false
	for highscore in highscores:
		if highscore:
			var highscore_label = score_label.duplicate()
			var font = highscore_label.get_font("font").duplicate()
			
			font.size = 30 - index
			
			highscore_label.add_font_override("font", font)
			
			if new_highscore and not highlighted and score == highscore.score:
				highscore_label.add_color_override("font_color", Color(1,0,0,1))
				highlighted = true
			
			highscore_label.text = str(index+1) + '. ' + str(highscore.name) + ": " + str(highscore.score)
			score_box.add_child(highscore_label)
			
			index += 1

	change_screen($GameOverScreen)

func ButtonPressed(text):
	print('Text:', text)

func enter_name(score, highscores):
	# CAPS and CLEAR and backspace buttons
	# Use same name each time of launch
	var label = $EnterNameScreen/MarginContainer/VBoxContainer/Label
	var row1 = $EnterNameScreen/MarginContainer/VBoxContainer/Keys/row1
	var row2 = $EnterNameScreen/MarginContainer/VBoxContainer/Keys/row2
	var row3 = $EnterNameScreen/MarginContainer/VBoxContainer/Keys/row3
	var row4 = $EnterNameScreen/MarginContainer/VBoxContainer/Keys/row4
	for row in [
			['123456789←', row1],
			['abcdefghijklm', row2],
			['nopqrstuvwxyz', row3],
			[['CAPS', 'CLEAR'], row4]
		]:
		for key in row[0]:
			var button = ToolButton.new()
			
			var font = label.get_font("font").duplicate()
			font.size = 15
			
			button.text = key
			button.add_font_override("font", font)
			button.connect("pressed", self, "ButtonPressed", [button.text])
			
			row[1].add_child(button)
	change_screen($EnterNameScreen)
	
	#$Screens.game_over(score, highscores, true)
