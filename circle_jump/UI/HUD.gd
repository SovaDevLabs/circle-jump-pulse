extends CanvasLayer

signal pause_requested
signal resume_requested

var score = 0
var active = false

func _ready():
	$Message.rect_pivot_offset = $Message.rect_size / 2

func show_message(text):
	$Message.show()
	$Message.text = text
	$MessageAnimation.stop()
	$MessageAnimation.play("show_message")

func hide():
	active = false
	$ScoreBox.hide()
	$BonusBox.hide()
	$StartTip.hide()
	$Pause.hide()
	$MessageAnimation.stop()
	$Message.hide()

func show():
	active = true
	$ScoreBox.show()
	$BonusBox.show()
	$StartTip.show()
	$Pause.show()

func reset_score():
	$Tween.remove_all()
	score = 0
	$ScoreBox/HBoxContainer/Score.text = "0"

func update_score(_old_score, value):
	$StartTip.hide()
	$Tween.remove_all()
	$Tween.interpolate_property(self, "score", score, value, 0.18)
	$Tween.start()
	$ScoreAnimation.play("score")

func update_bonus(value):
	$BonusBox/Bonus.text = "%sx" % value
	if value > 1:
		$BonusAnimation.play("bonus")

func set_paused(paused):
	$PausePanel.visible = paused
	$Pause.visible = not paused

func _unhandled_input(event):
	if not active or not event.is_action_pressed("ui_cancel"):
		return
	if get_tree().paused:
		emit_signal("resume_requested")
	else:
		emit_signal("pause_requested")
	get_tree().set_input_as_handled()

func _on_Pause_pressed():
	emit_signal("pause_requested")

func _on_Resume_pressed():
	emit_signal("resume_requested")

func _on_Tween_tween_step(_object, _key, _elapsed, value):
	$ScoreBox/HBoxContainer/Score.text = str(int(round(value)))
