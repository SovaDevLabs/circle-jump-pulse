extends SceneTree

var game
var failed = false

func _init():
	call_deferred("run")

func capture(label):
	var image = get_root().get_texture().get_data()
	if image == null or image.get_width() == 0:
		failed = true
		return
	image.flip_y()
	var path = OS.get_environment("PULSE_FRAMES").plus_file(label + ".png")
	if image.save_png(path) != OK:
		failed = true

func run():
	if OS.get_environment("PULSE_FRAMES").empty():
		quit(1)
		return
	game = load("res://Main.tscn").instance()
	get_root().add_child(game)
	# Only this readback test needs an offscreen color texture.
	get_root().render_direct_to_screen = false
	for _frame in range(45):
		yield(self, "idle_frame")
	capture("menu")

	# Both packs use the same ring layout and fixed 60 Hz simulation.
	seed(1988)
	game.get_node("Screens").change_screen(null)
	game.new_game()
	for _frame in range(60):
		yield(self, "idle_frame")
	capture("orbit")
	game.pause_game()
	for _frame in range(10):
		yield(self, "idle_frame")
	capture("pause")
	game.resume_game()
	for _frame in range(20):
		yield(self, "idle_frame")
	capture("resume")
	game.player.jump()
	for _frame in range(4):
		yield(self, "idle_frame")
	capture("flight")
	quit(1 if failed else 0)
