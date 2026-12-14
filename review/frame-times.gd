extends SceneTree

# Benchmark the exported game, with no change to shipping frame pacing.
# Use real wall time between completed draws, not fixed simulation deltas.
func _init():
	call_deferred("run")

func run():
	Engine.target_fps = 0
	OS.vsync_enabled = false
	var game = load("res://Main.tscn").instance()
	get_root().add_child(game)
	seed(1988)
	game.get_node("Screens").change_screen(null)
	game.new_game()
	var start = OS.get_ticks_usec()
	while OS.get_ticks_usec() - start < 1000000:
		yield(VisualServer, "frame_post_draw")
	var frames = []
	start = OS.get_ticks_usec()
	var last = start
	while last - start < 3000000 or frames.size() < 24:
		yield(VisualServer, "frame_post_draw")
		var now = OS.get_ticks_usec()
		frames.append((now - last) / 1000.0)
		last = now
	frames.sort()
	var count = frames.size()
	print("Orbit: ", VisualServer.get_video_adapter_name(), " ", OS.window_size,
			" frames=", count, " fps=", stepify(count * 1000000.0 / (last - start), 0.01),
			" median_ms=", frames[count / 2], " p95_ms=", frames[int(ceil(0.95 * count)) - 1])
	quit()
