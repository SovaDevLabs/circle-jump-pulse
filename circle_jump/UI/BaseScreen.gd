extends CanvasLayer

onready var tween = $Tween
onready var content = $MarginContainer

func _ready():
	content.hide()

func appear():
	offset.x = 28
	content.modulate.a = 0.0
	content.show()
	tween.interpolate_property(self, "offset:x", 28, 0,
			0.19, Tween.TRANS_QUAD, Tween.EASE_OUT)
	tween.interpolate_property(content, "modulate:a", 0.0, 1.0, 0.19)
	tween.start()

func disappear():
	content.hide()

func _on_TextEdit_meta_clicked(meta):
	OS.shell_open(str(meta))
