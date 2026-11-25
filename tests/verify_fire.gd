extends SceneTree

const OUT: String = "res://tests/shots/"
var passed: int = 0
var failed: int = 0


func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
		print("PASS ", label)
	else:
		failed += 1
		print("FAIL ", label)


func frames(n: int) -> void:
	for i in n:
		await physics_frame


func shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name + ".png")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	change_scene_to_file("res://scenes/levels/arthurs_house.tscn")
	await scene_changed
	await frames(8)

	var forge = current_scene.get_node_or_null("Forge")
	var light = current_scene.get_node_or_null("ForgeLight")
	var fire = forge.get_node_or_null("ForgeFire") if forge != null else null
	check(fire != null, "ForgeFire FireEffect mounted on Forge")
	check(fire.get_flame() != null and (fire.get_flame() is AnimatedSprite2D or fire.get_flame().material is ShaderMaterial),
		"ForgeFire renders animated pixel flame sprite or shader")
	check(fire.get_embers() != null and fire.get_embers().emitting, "ForgeFire emits rising ember particles")
	check(fire.sync_light == light, "ForgeFire synced to ForgeLight")

	# Verify intensity tracks ForgeLight's flicker over time.
	var lo: float = INF
	var hi: float = -INF
	for i in 35:
		await physics_frame
		var v: float = fire.get_intensity()
		lo = minf(lo, v)
		hi = maxf(hi, v)
	check(hi - lo > 0.05, "ForgeFire intensity flickers with ForgeLight (%.3f..%.3f)" % [lo, hi])
	await shot("house_forge_fire")

	print("RESULT %d passed, %d failed" % [passed, failed])
	quit()
