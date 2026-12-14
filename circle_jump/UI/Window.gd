extends CanvasLayer

# Godot 3's GLES2 direct mode clips its own letterbox bars to the field.
# Keep the entire window attached and cover the margins above the HUD.
var bars = [ColorRect.new(), ColorRect.new()]

func _ready():
	for bar in bars:
		bar.color = Color.black
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bar)
	var root = get_viewport()
	root.render_direct_to_screen = true
	# The opaque background and margins cover the window on every frame.
	root.render_target_clear_mode = Viewport.CLEAR_MODE_NEVER
	get_tree().connect("screen_resized", self, "_fit_window")
	_fit_window()
	if OS.has_feature("FRT"):
		# SDL must receive the fullscreen request after creating its window.
		OS.window_fullscreen = true

func _fit_window():
	var root = get_viewport()
	var window = OS.window_size
	var field = root.size
	if field.x < 1 or field.y < 1:
		return
	var margin = ((window - field) * 0.5).round()
	var ratio = field / root.get_visible_rect().size
	var fit = Transform2D(Vector2(ratio.x, 0), Vector2(0, ratio.y), margin)
	root.size_override_stretch = false
	root.size = window
	root.set_attach_to_screen_rect(Rect2(Vector2.ZERO, window))
	root.global_canvas_transform = fit
	VisualServer.black_bars_set_margins(0, 0, 0, 0)
	# Use physical pixels here. The other layers keep their usual coordinates.
	transform = fit.affine_inverse()
	var size = Vector2(margin.x, window.y) if margin.x > 0 else Vector2(window.x, margin.y)
	for bar in bars:
		bar.rect_size = size
	bars[1].rect_position = window - size
