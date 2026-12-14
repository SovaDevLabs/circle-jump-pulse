extends "res://UI/BaseScreen.gd"

var caps = true
var letter_buttons = []
onready var name_field = $MarginContainer/VBoxContainer/Keys/LineEdit

func reset_name():
	name_field.text = ""
	name_field.caret_position = 0
	$MarginContainer/VBoxContainer/VBoxContainer2/CenterContainer/Next.disabled = false

func key_pressed(key):
	var value = name_field.text
	if key == "DEL":
		name_field.text = value.substr(0, max(0, value.length() - 1))
	elif key == "CAPS":
		caps = not caps
		for button in letter_buttons:
			button.text = button.text.to_upper() if caps else button.text.to_lower()
	elif value.length() < name_field.max_length:
		name_field.text += key.to_upper() if caps else key
	name_field.caret_position = name_field.text.length()

func next(_text = ""):
	var next_button = $MarginContainer/VBoxContainer/VBoxContainer2/CenterContainer/Next
	if next_button.disabled:
		return
	next_button.disabled = true
	var player_name = name_field.text.strip_edges()
	get_parent().get_parent().record_score(player_name if not player_name.empty() else tr("Player"))

func _ready():
	var layout = $MarginContainer/VBoxContainer
	var rows = [
		["1234567890", layout.get_node("Keys/row1")],
		["qwertyuiop", layout.get_node("Keys/row2")],
		["asdfghjkl", layout.get_node("Keys/row3")],
		["zxcvbnm", layout.get_node("Keys/row4")]
	]
	for row in rows:
		for key in row[0]:
			var button = add_key(row[1], key)
			if key.to_upper() != key.to_lower():
				letter_buttons.append(button)
	add_key(rows[0][1], "DEL")
	add_key(rows[3][1], "CAPS")
	$MarginContainer/VBoxContainer/VBoxContainer2/CenterContainer/Next.connect("pressed", self, "next")
	name_field.connect("text_entered", self, "next")

func add_key(row, key):
	var button = Button.new()
	button.text = key.to_upper()
	button.rect_min_size = Vector2(32, 45)
	button.focus_mode = Control.FOCUS_NONE
	button.connect("pressed", self, "key_pressed", [key])
	row.add_child(button)
	return button
