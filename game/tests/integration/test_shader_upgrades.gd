# ABOUTME: Integration tests for the glsl-studies shader, texture, and smoothness upgrades.
# ABOUTME: Verifies resource loading, node attachments, mouse filters, and state syncing.
extends GdUnitTestSuite

const SHADER_PATHS: Array[String] = [
	"res://shaders/noise.gdshaderinc",
	"res://shaders/paper_grain.gdshader",
	"res://shaders/hand_drawn.gdshader",
	"res://shaders/sleep_haze.gdshader",
	"res://shaders/halftone_print.gdshader",
	"res://shaders/beacon_waves.gdshader",
	"res://shaders/rain_puddle.gdshader",
	"res://shaders/wind_sway.gdshader",
	"res://shaders/dry_brush_trail.gdshader",
	"res://shaders/wake_splash.gdshader",
	"res://shaders/brew_bed.gdshader",
	"res://shaders/foam_boil.gdshader",
	"res://shaders/chalk_flame.gdshader",
]

const TEXTURE_PATHS: Array[String] = [
	"res://assets/art/textures/paper_tooth.png",
	"res://assets/art/textures/coffee_ring.png",
]


func test_all_shaders_and_baked_textures_load_cleanly() -> void:
	for path: String in SHADER_PATHS:
		assert_bool(ResourceLoader.exists(path)).override_failure_message(path).is_true()
		var res := load(path)
		assert_object(res).override_failure_message(path).is_not_null()
	for tex_path: String in TEXTURE_PATHS:
		assert_bool(ResourceLoader.exists(tex_path)).override_failure_message(tex_path).is_true()
		var tex := load(tex_path) as Texture2D
		assert_object(tex).override_failure_message(tex_path).is_not_null()
		assert_int(tex.get_width()).is_greater(0)
		assert_int(tex.get_height()).is_greater(0)


func test_city_look_stage_binds_paper_texture_and_steamtle_puddles() -> void:
	var steamtle_stage: CityLookStage = auto_free(CityLookStage.new())
	var steamtle_look := load("res://resources/art/city_looks/steamtle.tres") as CityLook
	steamtles_setup(steamtle_stage, steamtle_look)
	assert_int(steamtle_stage.puddle_count()).is_greater(0)

	var paper := steamtle_stage.get_node(^"PaperLayer/PaperGrain") as ColorRect
	var paper_mat := paper.material as ShaderMaterial
	assert_float(paper_mat.get_shader_parameter("use_paper_tex") as float).is_equal(1.0)
	assert_object(paper_mat.get_shader_parameter("paper_tex")).is_not_null()

	var san_stage: CityLookStage = auto_free(CityLookStage.new())
	var san_look := load("res://resources/art/city_looks/san_coffesco.tres") as CityLook
	steamtles_setup(san_stage, san_look)
	assert_int(san_stage.puddle_count()).is_equal(0)

	var pour_stage: CityLookStage = auto_free(CityLookStage.new())
	var pour_look := load("res://resources/art/city_looks/pourtland.tres") as CityLook
	steamtles_setup(pour_stage, pour_look)
	assert_int(pour_stage.puddle_count()).is_equal(0)


func steamtles_setup(stage: CityLookStage, look: CityLook) -> void:
	add_child(stage)
	stage.setup(look, Vector2(1800.0, 720.0))


func test_sleeper_figure_binds_paper_tex_and_parent_material_on_sprite() -> void:
	var neighbor := load("res://resources/enemies/neighbor.tres") as EnemyType
	var visual: Polygon2D = auto_free(Polygon2D.new())
	var nightcap := Polygon2D.new()
	visual.add_child(nightcap)
	SleeperFigure.build(visual, nightcap, neighbor)
	var mat := visual.material as ShaderMaterial
	assert_object(mat).is_not_null()
	assert_float(mat.get_shader_parameter("use_paper_tex") as float).is_equal(1.0)
	var sprite := visual.get_node_or_null(^"CastSprite") as Sprite2D
	assert_object(sprite).is_not_null()
	assert_bool(sprite.use_parent_material).is_true()


func test_broadcast_tower_beacon_waves_sync_with_phase() -> void:
	var tower_scene := load("res://scenes/tower/broadcast_tower.tscn") as PackedScene
	var tower: BroadcastTower = auto_free(tower_scene.instantiate() as BroadcastTower)
	add_child(tower)
	await get_tree().process_frame
	var waves := tower.get_node_or_null(^"BeaconWaves") as ColorRect
	assert_object(waves).is_not_null()
	assert_int(waves.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_bool(waves.visible).is_true()
	tower.load_state(BroadcastTower.Phase.BIRDSONG)
	assert_bool(waves.visible).is_false()


func test_wake_burst_uses_splash_quad_and_frees_on_time() -> void:
	var burst := WakeBurst.new()
	add_child(burst)
	var quad := burst.get_node_or_null(^"SplashQuad") as ColorRect
	assert_object(quad).is_not_null()
	assert_int(quad.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	var freed: Array[bool] = [false]
	burst.tree_exited.connect(func() -> void: freed[0] = true)
	var waited := 0.0
	while not freed[0] and waited < WakeBurst.DURATION + 1.0:
		await get_tree().process_frame
		waited += get_process_delta_time()
	assert_bool(freed[0]).is_true()


func test_coffee_cup_attaches_dry_brush_trail() -> void:
	var cup_scene := load("res://scenes/projectiles/coffee_cup.tscn") as PackedScene
	var cup: CoffeeCup = auto_free(cup_scene.instantiate() as CoffeeCup)
	add_child(cup)
	await get_tree().process_frame
	var trail := cup.get_node_or_null(^"CupTrail") as Line2D
	assert_object(trail).is_not_null()
	assert_object(trail.material).is_not_null()


func test_minigame_shader_overlays_ignore_mouse_input() -> void:
	var pour_scene := load("res://scenes/minigames/pour_bloom.tscn") as PackedScene
	var pour_view: PourBloomView = auto_free(pour_scene.instantiate() as PourBloomView)
	add_child(pour_view)
	await get_tree().process_frame
	var bed := pour_view.get_node_or_null(^"BrewBedOverlay") as ColorRect
	assert_object(bed).is_not_null()
	assert_int(bed.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)

	var foam_scene := load("res://scenes/minigames/foam_watch.tscn") as PackedScene
	var foam_view: FoamWatchView = auto_free(foam_scene.instantiate() as FoamWatchView)
	add_child(foam_view)
	await get_tree().process_frame
	var foam_overlay := foam_view.get_node_or_null(^"FoamOverlay") as ColorRect
	var flame_overlay := foam_view.get_node_or_null(^"FlameOverlay") as ColorRect
	assert_object(foam_overlay).is_not_null()
	assert_int(foam_overlay.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
	assert_object(flame_overlay).is_not_null()
	assert_int(flame_overlay.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)
