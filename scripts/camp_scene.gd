class_name CampScene
extends Node3D

## Acampamento Evolutivo em 3D vivo da Coroa do Planalto (margem sul-leste).
## Cresce visualmente em 5 Patentes conforme a ascensao do jogador:
## - Soldado Raso: fogueira, alvo de treino GLB, posto medico, Bento, Teodoro e Cronista Helena
## - Cabo (5): Mesa Tatica GLB, estandarte dourado, 2 tendas extras e 3 veteranos do esquadrao
## - Capitao (100): Cavalo de Guerra 3D atrelado, Torre de Vigia de Comando, bau/suprimentos e +2 Guardas
## - Mestre de Campo (1.000) / Grande General: Muralhas de Pedra de Comando, Tochas acesas,
##   Estandartes Dourados Duplos e Guarda de Honra de Elite!

const HERO_POS := Vector3(12.0, 0.0, 26.0)

var camp_root: Node3D
var cabo_upgrade_root: Node3D
var capitao_upgrade_root: Node3D
var coronel_upgrade_root: Node3D
var general_upgrade_root: Node3D

var bento_node: Node3D
var bento_parts: Dictionary = {}
var bento_bandage: MeshInstance3D
var bento_label: Label3D

var teodoro_node: Node3D
var teodoro_parts: Dictionary = {}
var teodoro_label: Label3D
var teodoro_memorial: Node3D

var helena_node: Node3D
var helena_parts: Dictionary = {}
var helena_label: Label3D

var warhorse_node: Node3D
var warhorse_model_pivot: Node3D
var warhorse_label: Label3D

var squad_members: Array[Dictionary] = []
var company_guards: Array[Dictionary] = []
var honor_guards: Array[Dictionary] = []

var dummy_pivot: Node3D
var dummy_hit_timer := 0.0
var medic_glow_mat: StandardMaterial3D
var medic_glow_timer := 0.0
var table_label: Label3D
var waving_banners: Array[Node3D] = []
var camp_torches: Array[Dictionary] = []

var anim_time := 0.0
var rank_order := 0
var is_cabo := false
var bento_wounded := false


func _ready() -> void:
	camp_root = Node3D.new()
	camp_root.name = "CampDynamicRoot"
	add_child(camp_root)

	_build_training_dummy()
	_build_medic_depot()
	_build_officers()
	_build_cabo_upgrades()
	_build_capitao_upgrades()
	_build_coronel_general_upgrades()


func _place_camp_prop(
	parent_node: Node3D,
	asset_id: String,
	pos2: Vector2,
	yaw_deg := 0.0,
	extra_scale := 1.0,
	tint_primary: Variant = null,
	tint_accent: Variant = null,
	tint_strength := 0.34
) -> Node3D:
	var inst: Node3D = AssetCatalog.instantiate(asset_id, extra_scale)
	if inst == null:
		return null
	inst.position = Vector3(pos2.x, VauTerrain.get_height(pos2.x, pos2.y), pos2.y)
	inst.rotation_degrees.y = yaw_deg
	if tint_primary is Color and tint_accent is Color:
		AssetCatalog.apply_heraldic_tint(inst, tint_primary as Color, tint_accent as Color, tint_strength)
	parent_node.add_child(inst)
	return inst


func _build_training_dummy() -> void:
	var base_pos := Vector3(17.2, VauTerrain.get_height(17.2, 27.6), 27.6)
	dummy_pivot = Node3D.new()
	dummy_pivot.position = base_pos
	dummy_pivot.rotation_degrees.y = -46.0
	camp_root.add_child(dummy_pivot)

	var target_glb: Node3D = AssetCatalog.instantiate("prop_training_target", 1.05)
	if target_glb != null:
		dummy_pivot.add_child(target_glb)
		return

	# Fallback procedural caso training_target.glb falte
	var wood_mat := VisualFactory.get_mat("camp_dummy_wood", Color(0.36, 0.23, 0.13), 0.90)
	var straw_mat := VisualFactory.get_mat("camp_straw", Color(0.76, 0.64, 0.34), 0.92)
	var red_paint := VisualFactory.get_mat("camp_target_red", Color(0.72, 0.18, 0.14), 0.78)

	var post := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.08
	pc.bottom_radius = 0.11
	pc.height = 1.85
	post.mesh = pc
	post.material_override = wood_mat
	post.position.y = 0.92
	dummy_pivot.add_child(post)

	var torso := MeshInstance3D.new()
	var tc := CylinderMesh.new()
	tc.top_radius = 0.28
	tc.bottom_radius = 0.32
	tc.height = 0.88
	torso.mesh = tc
	torso.material_override = straw_mat
	torso.position.y = 1.25
	dummy_pivot.add_child(torso)

	var arm := MeshInstance3D.new()
	var ab := BoxMesh.new()
	ab.size = Vector3(1.15, 0.12, 0.12)
	arm.mesh = ab
	arm.material_override = wood_mat
	arm.position.y = 1.38
	dummy_pivot.add_child(arm)

	var head := MeshInstance3D.new()
	var hs := SphereMesh.new()
	hs.radius = 0.21
	hs.height = 0.42
	head.mesh = hs
	head.material_override = straw_mat
	head.position.y = 1.86
	dummy_pivot.add_child(head)

	var target := MeshInstance3D.new()
	var tb := CylinderMesh.new()
	tb.top_radius = 0.16
	tb.bottom_radius = 0.16
	tb.height = 0.05
	target.mesh = tb
	target.material_override = red_paint
	target.rotation_degrees.x = 90.0
	target.position = Vector3(0.0, 1.28, -0.30)
	dummy_pivot.add_child(target)


func _build_medic_depot() -> void:
	var wood_mat := VisualFactory.get_mat("camp_bench_wood", Color(0.38, 0.25, 0.15), 0.88)
	var cloth_mat := VisualFactory.get_mat("camp_medic_white", Color(0.90, 0.88, 0.82), 0.86)
	medic_glow_mat = StandardMaterial3D.new()
	medic_glow_mat.albedo_color = Color(0.24, 0.78, 0.44)
	medic_glow_mat.roughness = 0.55
	medic_glow_mat.emission_enabled = true
	medic_glow_mat.emission = Color(0.24, 0.82, 0.46)
	medic_glow_mat.emission_energy_multiplier = 0.35

	var pos := Vector3(10.5, VauTerrain.get_height(10.5, 23.0), 23.0)
	var bench := Node3D.new()
	bench.position = pos
	bench.rotation_degrees.y = 24.0
	camp_root.add_child(bench)

	var stall_glb: Node3D = AssetCatalog.instantiate("prop_market_stall", 0.82)
	if stall_glb != null:
		AssetCatalog.apply_heraldic_tint(stall_glb, Color(0.90, 0.88, 0.82), Color(0.22, 0.72, 0.42), 0.35)
		bench.add_child(stall_glb)
	else:
		var crate := MeshInstance3D.new()
		var cb := BoxMesh.new()
		cb.size = Vector3(1.15, 0.68, 0.72)
		crate.mesh = cb
		crate.material_override = wood_mat
		crate.position.y = 0.34
		bench.add_child(crate)

	# Caixote + barril de suprimentos ao lado do posto medico
	_place_camp_prop(camp_root, "prop_crate", Vector2(9.2, 23.5), 14.0, 0.95)
	_place_camp_prop(camp_root, "prop_barrel", Vector2(9.4, 22.3), 38.0, 0.95)

	# Bolsa medica + cruz verde luminosa (reage a trigger_medic_glow())
	var satchel := MeshInstance3D.new()
	var sb := BoxMesh.new()
	sb.size = Vector3(0.56, 0.28, 0.42)
	satchel.mesh = sb
	satchel.material_override = cloth_mat
	satchel.position = Vector3(-0.18, 0.92, 0.12)
	bench.add_child(satchel)

	var c1 := MeshInstance3D.new()
	var b1 := BoxMesh.new()
	b1.size = Vector3(0.26, 0.07, 0.09)
	c1.mesh = b1
	c1.material_override = medic_glow_mat
	c1.position = Vector3(-0.18, 1.08, 0.12)
	bench.add_child(c1)

	var c2 := MeshInstance3D.new()
	var b2 := BoxMesh.new()
	b2.size = Vector3(0.09, 0.07, 0.26)
	c2.mesh = b2
	c2.material_override = medic_glow_mat
	c2.position = Vector3(-0.18, 1.08, 0.12)
	bench.add_child(c2)


func _build_officers() -> void:
	# 1. Jovem / Tenente Bento proximo da fogueira (direita)
	bento_node = Node3D.new()
	var bp := Vector3(15.6, VauTerrain.get_height(15.6, 24.4), 24.4)
	bento_node.position = bp
	bento_node.rotation_degrees.y = 58.0
	camp_root.add_child(bento_node)
	bento_parts = VisualFactory.build_warrior_rig("bento", true, "sword_shield", "coroa_planalto")
	bento_node.add_child(bento_parts["root"])

	bento_bandage = MeshInstance3D.new()
	var btor := CylinderMesh.new()
	btor.top_radius = 0.37
	btor.bottom_radius = 0.37
	btor.height = 0.22
	bento_bandage.mesh = btor
	bento_bandage.material_override = VisualFactory.get_mat("camp_bandage", Color(0.95, 0.86, 0.82), 0.85, 0.0, 0.25)
	bento_bandage.position = Vector3(0.0, 1.05, 0.0)
	bento_bandage.visible = false
	bento_node.add_child(bento_bandage)

	bento_label = _make_camp_label("JOVEM BENTO", Color(0.46, 0.92, 0.96))
	bento_label.position = Vector3(0.0, 2.38, 0.0)
	bento_node.add_child(bento_label)

	# 2. Sargento Teodoro (fundo direito)
	teodoro_node = Node3D.new()
	var tp := Vector3(17.5, VauTerrain.get_height(17.5, 22.0), 22.0)
	teodoro_node.position = tp
	teodoro_node.rotation_degrees.y = 42.0
	camp_root.add_child(teodoro_node)
	teodoro_parts = VisualFactory.build_warrior_rig("sergeant", true, "sword_shield", "coroa_planalto")
	teodoro_node.add_child(teodoro_parts["root"])

	teodoro_label = _make_camp_label("SGT. TEODORO", Color(0.96, 0.82, 0.38))
	teodoro_label.position = Vector3(0.0, 2.88, 0.0)
	teodoro_node.add_child(teodoro_label)

	# Memorial de Teodoro (caso caia no Vau Seco)
	teodoro_memorial = Node3D.new()
	teodoro_memorial.position = tp
	teodoro_memorial.visible = false
	camp_root.add_child(teodoro_memorial)

	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var gold_mat := VisualFactory.get_mat("flag_gold", Color(0.94, 0.76, 0.22), 0.4, 0.4)
	var mpole := MeshInstance3D.new()
	var mpc := CylinderMesh.new()
	mpc.top_radius = 0.04
	mpc.bottom_radius = 0.05
	mpc.height = 1.75
	mpole.mesh = mpc
	mpole.material_override = wood_mat
	mpole.position.y = 0.88
	mpole.rotation_degrees.z = 12.0
	teodoro_memorial.add_child(mpole)

	var mshield := MeshInstance3D.new()
	var msb := BoxMesh.new()
	msb.size = Vector3(0.12, 0.82, 0.62)
	mshield.mesh = msb
	mshield.material_override = gold_mat
	mshield.position = Vector3(0.12, 0.45, 0.18)
	mshield.rotation_degrees = Vector3(-16.0, 26.0, 0.0)
	teodoro_memorial.add_child(mshield)

	var mlbl := _make_camp_label("MEMORIAL: SGT. TEODORO", Color(0.86, 0.72, 0.56))
	mlbl.position = Vector3(0.0, 2.15, 0.0)
	teodoro_memorial.add_child(mlbl)

	# 3. Cronista Helena (3o Oficial do Acampamento, proximo da fogueira e mesa tatica)
	helena_node = Node3D.new()
	var hp := Vector3(13.2, VauTerrain.get_height(13.2, 23.4), 23.4)
	helena_node.position = hp
	helena_node.rotation_degrees.y = -22.0
	camp_root.add_child(helena_node)
	helena_parts = VisualFactory.build_warrior_rig("helena", true, "sword_shield", "coroa_planalto")
	helena_node.add_child(helena_parts["root"])

	helena_label = _make_camp_label("CRONISTA HELENA", Color(0.96, 0.86, 0.54))
	helena_label.position = Vector3(0.0, 2.45, 0.0)
	helena_node.add_child(helena_label)


func _build_cabo_upgrades() -> void:
	cabo_upgrade_root = Node3D.new()
	cabo_upgrade_root.name = "CaboUpgrades"
	cabo_upgrade_root.visible = false
	camp_root.add_child(cabo_upgrade_root)

	var wood_mat := VisualFactory.get_mat("cabo_table_wood", Color(0.32, 0.20, 0.12), 0.88)
	var map_mat := VisualFactory.get_mat("cabo_map_paper", Color(0.82, 0.74, 0.56), 0.90)
	var river_mat := VisualFactory.get_mat("cabo_map_river", Color(0.24, 0.46, 0.66), 0.75)
	var gold_mat := VisualFactory.get_mat("flag_gold", Color(0.94, 0.76, 0.22), 0.35, 0.55)
	var blue_mat := VisualFactory.get_mat("flag_planalto", Color(0.14, 0.38, 0.78), 0.60)
	var red_mat := VisualFactory.get_mat("cabo_pin_red", Color(0.84, 0.20, 0.14), 0.5, 0.2, 0.35)
	var tent_mat := VisualFactory.get_mat("cabo_tent", Color(0.20, 0.34, 0.58), 0.85)

	# 1. Mesa Tatica GLB (entre fogueira e boneco)
	var table_pos := Vector3(14.5, VauTerrain.get_height(14.5, 27.1), 27.1)
	var table := Node3D.new()
	table.position = table_pos
	table.rotation_degrees.y = -20.0
	cabo_upgrade_root.add_child(table)

	var table_glb: Node3D = AssetCatalog.instantiate("prop_table", 1.15)
	var top_y := 0.92
	if table_glb != null:
		table.add_child(table_glb)
		top_y = 0.94
	else:
		var top := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(1.65, 0.10, 1.05)
		top.mesh = tb
		top.material_override = wood_mat
		top.position.y = 0.86
		table.add_child(top)

		for lx: float in [-0.68, 0.68]:
			for lz: float in [-0.40, 0.40]:
				var leg := MeshInstance3D.new()
				var lb := BoxMesh.new()
				lb.size = Vector3(0.10, 0.84, 0.10)
				leg.mesh = lb
				leg.material_override = wood_mat
				leg.position = Vector3(lx, 0.42, lz)
				table.add_child(leg)

	var paper := MeshInstance3D.new()
	var pb := BoxMesh.new()
	pb.size = Vector3(1.36, 0.02, 0.82)
	paper.mesh = pb
	paper.material_override = map_mat
	paper.position.y = top_y
	table.add_child(paper)

	var river_strip := MeshInstance3D.new()
	var rb := BoxMesh.new()
	rb.size = Vector3(1.24, 0.025, 0.14)
	river_strip.mesh = rb
	river_strip.material_override = river_mat
	river_strip.position = Vector3(0.0, top_y + 0.015, 0.0)
	table.add_child(river_strip)

	for px: float in [-0.36, 0.0, 0.34]:
		var pin_b := MeshInstance3D.new()
		var pbc := CylinderMesh.new()
		pbc.top_radius = 0.035
		pbc.bottom_radius = 0.06
		pbc.height = 0.14
		pin_b.mesh = pbc
		pin_b.material_override = blue_mat
		pin_b.position = Vector3(px, top_y + 0.08, 0.22)
		table.add_child(pin_b)

		var pin_r := MeshInstance3D.new()
		pin_r.mesh = pbc
		pin_r.material_override = red_mat
		pin_r.position = Vector3(px * 0.9, top_y + 0.08, -0.22)
		table.add_child(pin_r)

	table_label = _make_camp_label("MESA TATICA (5)", Color(0.98, 0.84, 0.42))
	table_label.position = Vector3(0.0, 1.56, 0.0)
	table.add_child(table_label)

	# 2. Estandarte dourado de Cabo (GLB + fallback)
	_spawn_camp_banner(cabo_upgrade_root, Vector2(12.6, 22.2), 0.95, Color(0.95, 0.78, 0.24), Color(0.18, 0.46, 0.88), gold_mat)

	# 3. 2 Tendas extras do Esquadrao de 5 ao fundo (GLB + fallback)
	for tcoord: Vector2 in [Vector2(20.0, 24.8), Vector2(16.8, 17.8)]:
		if _place_camp_prop(cabo_upgrade_root, "prop_tent", tcoord, -24.0, 0.98, Color(0.18, 0.42, 0.80), Color(0.95, 0.78, 0.24), 0.36) == null:
			var tp := Vector3(tcoord.x, VauTerrain.get_height(tcoord.x, tcoord.y), tcoord.y)
			var tent := Node3D.new()
			tent.position = tp
			cabo_upgrade_root.add_child(tent)
			var cone := MeshInstance3D.new()
			var cc := CylinderMesh.new()
			cc.top_radius = 0.18
			cc.bottom_radius = 1.95
			cc.height = 2.35
			cc.radial_segments = 6
			cone.mesh = cc
			cone.material_override = tent_mat
			cone.position.y = 1.18
			tent.add_child(cone)

	# 4. 3 Soldados Veteranos do Esquadrao de 5 (+ Bento = 4 homens sob seu comando)
	var squad_specs: Array[Dictionary] = [
		{"pos": Vector2(17.3, 25.8), "yaw": 105.0, "role": "squad_veteran"},
		{"pos": Vector2(14.6, 21.4), "yaw": 22.0, "role": "squad_veteran"},
		{"pos": Vector2(18.4, 23.8), "yaw": 82.0, "role": "squad_veteran"},
	]
	for spec in squad_specs:
		var p2: Vector2 = spec["pos"]
		var holder := Node3D.new()
		holder.position = Vector3(p2.x, VauTerrain.get_height(p2.x, p2.y), p2.y)
		holder.rotation_degrees.y = float(spec["yaw"])
		cabo_upgrade_root.add_child(holder)
		var rig := VisualFactory.build_warrior_rig(str(spec["role"]), true, "sword_shield", "coroa_planalto")
		holder.add_child(rig["root"])
		squad_members.append({"node": holder, "parts": rig, "phase": randf_range(0.0, TAU)})


func _build_capitao_upgrades() -> void:
	capitao_upgrade_root = Node3D.new()
	capitao_upgrade_root.name = "CapitaoUpgrades"
	capitao_upgrade_root.visible = false
	camp_root.add_child(capitao_upgrade_root)

	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var gold_mat := VisualFactory.get_mat("flag_gold", Color(0.94, 0.76, 0.22), 0.35, 0.55)

	# 1. Cavalo de Guerra 3D atrelado no acampamento (visivel assim que campaign.has_horse())
	var horse_pos := Vector3(9.1, VauTerrain.get_height(9.1, 27.4), 27.4)
	warhorse_node = Node3D.new()
	warhorse_node.name = "CampWarhorse"
	warhorse_node.position = horse_pos
	warhorse_node.rotation_degrees.y = 48.0
	capitao_upgrade_root.add_child(warhorse_node)

	var horse_rig := VisualFactory.build_warhorse(true, "coroa_planalto")
	warhorse_node.add_child(horse_rig)
	warhorse_model_pivot = horse_rig.get_node_or_null("ModelPivot") as Node3D

	warhorse_label = _make_camp_label("CAVALO DE GUERRA", Color(0.98, 0.84, 0.42))
	warhorse_label.position = Vector3(0.0, 2.55, 0.0)
	warhorse_node.add_child(warhorse_label)

	# Mourao de madeira onde o cavalo fica atrelado
	var post_pos := Vector3(8.0, VauTerrain.get_height(8.0, 26.6), 26.6)
	var hitch := MeshInstance3D.new()
	var hc := CylinderMesh.new()
	hc.top_radius = 0.08
	hc.bottom_radius = 0.10
	hc.height = 1.35
	hitch.mesh = hc
	hitch.material_override = wood_mat
	hitch.position = post_pos + Vector3(0.0, 0.67, 0.0)
	capitao_upgrade_root.add_child(hitch)

	# 2. Torre de Vigia / Pavilhao de Comando de Companhia (100)
	if _place_camp_prop(capitao_upgrade_root, "prop_fort_tower", Vector2(21.4, 19.2), -28.0, 0.88) == null:
		var tw := MeshInstance3D.new()
		var tb := BoxMesh.new()
		tb.size = Vector3(3.2, 6.2, 3.2)
		tw.mesh = tb
		tw.material_override = VisualFactory.get_mat("camp_stone_fb", Color(0.38, 0.38, 0.42), 0.92)
		tw.position = Vector3(21.4, VauTerrain.get_height(21.4, 19.2) + 3.1, 19.2)
		capitao_upgrade_root.add_child(tw)

	# 3. Bau de campanha, suprimentos e estandartes extras de Companhia
	_place_camp_prop(capitao_upgrade_root, "prop_chest", Vector2(13.2, 28.0), -14.0, 1.1)
	_place_camp_prop(capitao_upgrade_root, "prop_crate", Vector2(11.4, 21.5), 22.0, 1.05)
	_place_camp_prop(capitao_upgrade_root, "prop_barrel", Vector2(12.2, 21.2), 10.0, 1.05)
	_spawn_camp_banner(capitao_upgrade_root, Vector2(8.4, 24.8), 0.92, Color(0.16, 0.44, 0.86), Color(0.95, 0.78, 0.24), gold_mat)
	_spawn_camp_banner(capitao_upgrade_root, Vector2(19.4, 26.8), 0.92, Color(0.16, 0.44, 0.86), Color(0.95, 0.78, 0.24), gold_mat)

	# 4. +2 Guardas de Companhia
	var guard_specs: Array[Dictionary] = [
		{"pos": Vector2(19.8, 22.0), "yaw": 54.0},
		{"pos": Vector2(10.5, 20.5), "yaw": -28.0},
	]
	for spec in guard_specs:
		var p2: Vector2 = spec["pos"]
		var holder := Node3D.new()
		holder.position = Vector3(p2.x, VauTerrain.get_height(p2.x, p2.y), p2.y)
		holder.rotation_degrees.y = float(spec["yaw"])
		capitao_upgrade_root.add_child(holder)
		var rig := VisualFactory.build_warrior_rig("squad_veteran", true, "sword_shield", "coroa_planalto")
		holder.add_child(rig["root"])
		company_guards.append({"node": holder, "parts": rig, "phase": randf_range(0.0, TAU)})


func _build_coronel_general_upgrades() -> void:
	coronel_upgrade_root = Node3D.new()
	coronel_upgrade_root.name = "CoronelUpgrades"
	coronel_upgrade_root.visible = false
	camp_root.add_child(coronel_upgrade_root)

	general_upgrade_root = Node3D.new()
	general_upgrade_root.name = "GeneralUpgrades"
	general_upgrade_root.visible = false
	coronel_upgrade_root.add_child(general_upgrade_root)

	var gold_mat := VisualFactory.get_mat("flag_gold", Color(0.94, 0.76, 0.22), 0.35, 0.55)
	var stone_mat := VisualFactory.get_mat("camp_stone_fb", Color(0.38, 0.38, 0.42), 0.92)

	# 1. Perimetro fortificado de muralhas de pedra atras do QG de Comando
	var wall_specs: Array[Dictionary] = [
		{"pos": Vector2(9.2, 18.2), "yaw": 18.0},
		{"pos": Vector2(14.0, 16.8), "yaw": 4.0},
		{"pos": Vector2(18.8, 16.4), "yaw": -14.0},
		{"pos": Vector2(23.0, 17.8), "yaw": -42.0},
	]
	for ws in wall_specs:
		var wp: Vector2 = ws["pos"]
		if _place_camp_prop(coronel_upgrade_root, "prop_fort_wall", wp, float(ws["yaw"]), 0.82) == null:
			var w := MeshInstance3D.new()
			var wb := BoxMesh.new()
			wb.size = Vector3(4.8, 3.6, 1.4)
			w.mesh = wb
			w.material_override = stone_mat
			w.position = Vector3(wp.x, VauTerrain.get_height(wp.x, wp.y) + 1.8, wp.y)
			w.rotation_degrees.y = float(ws["yaw"])
			coronel_upgrade_root.add_child(w)

	# 2. Tochas acesas emoldurando o comando
	var torch_coords: Array[Vector2] = [
		Vector2(13.1, 26.6),
		Vector2(15.8, 27.6),
		Vector2(10.0, 26.2),
		Vector2(18.6, 21.0),
	]
	for ti in range(torch_coords.size()):
		_spawn_camp_torch(coronel_upgrade_root, torch_coords[ti], ti < 2)

	# 3. Estandartes Dourados Duplos do Batalhao / Exercito da Coroa
	_spawn_camp_banner(coronel_upgrade_root, Vector2(11.4, 20.2), 1.08, Color(0.98, 0.82, 0.24), Color(0.16, 0.44, 0.88), gold_mat)
	_spawn_camp_banner(coronel_upgrade_root, Vector2(16.2, 19.6), 1.08, Color(0.98, 0.82, 0.24), Color(0.16, 0.44, 0.88), gold_mat)

	# 4. Guarda de Honra (2 Cavaleiros de Elite)
	var honor_specs: Array[Dictionary] = [
		{"pos": Vector2(12.2, 20.0), "yaw": -10.0},
		{"pos": Vector2(15.5, 19.8), "yaw": 12.0},
	]
	for hs in honor_specs:
		var p2: Vector2 = hs["pos"]
		var holder := Node3D.new()
		holder.position = Vector3(p2.x, VauTerrain.get_height(p2.x, p2.y), p2.y)
		holder.rotation_degrees.y = float(hs["yaw"])
		coronel_upgrade_root.add_child(holder)
		var rig := VisualFactory.build_warrior_rig("elite_knight", true, "sword_shield", "coroa_planalto")
		holder.add_child(rig["root"])
		honor_guards.append({"node": holder, "parts": rig, "phase": randf_range(0.0, TAU)})

	# 5. Emblema adicional exclusivo de Grande General (Tier 5)
	_spawn_camp_banner(general_upgrade_root, Vector2(13.8, 19.2), 1.24, Color(1.0, 0.86, 0.30), Color(0.14, 0.46, 0.94), gold_mat)
	var gen_lbl := _make_camp_label("QUARTEL-GENERAL DA COROA", Color(1.0, 0.88, 0.38))
	gen_lbl.position = Vector3(13.8, VauTerrain.get_height(13.8, 19.2) + 5.6, 19.2)
	general_upgrade_root.add_child(gen_lbl)


func _spawn_camp_banner(
	parent_node: Node3D,
	pos2: Vector2,
	extra_scale: float,
	primary: Color,
	accent: Color,
	fallback_mat: StandardMaterial3D
) -> void:
	var glb: Node3D = _place_camp_prop(parent_node, "prop_banner", pos2, 0.0, extra_scale, primary, accent, 0.44)
	if glb != null:
		waving_banners.append(glb)
		return

	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var holder := Node3D.new()
	holder.position = Vector3(pos2.x, VauTerrain.get_height(pos2.x, pos2.y), pos2.y)
	holder.scale = Vector3.ONE * extra_scale
	parent_node.add_child(holder)

	var bpole := MeshInstance3D.new()
	var bpc := CylinderMesh.new()
	bpc.top_radius = 0.05
	bpc.bottom_radius = 0.07
	bpc.height = 4.2
	bpole.mesh = bpc
	bpole.material_override = wood_mat
	bpole.position.y = 2.1
	holder.add_child(bpole)

	var flag := MeshInstance3D.new()
	var cfb := BoxMesh.new()
	cfb.size = Vector3(1.15, 1.65, 0.06)
	flag.mesh = cfb
	flag.material_override = fallback_mat
	flag.position = Vector3(0.62, 3.15, 0.0)
	holder.add_child(flag)
	waving_banners.append(flag)


func _spawn_camp_torch(parent_node: Node3D, pos2: Vector2, with_light: bool) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(pos2.x, VauTerrain.get_height(pos2.x, pos2.y), pos2.y)
	parent_node.add_child(holder)

	var tglb: Node3D = AssetCatalog.instantiate("prop_torch", 1.05)
	if tglb != null:
		holder.add_child(tglb)
	else:
		var post := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.06
		pc.bottom_radius = 0.08
		pc.height = 1.75
		post.mesh = pc
		post.material_override = VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
		post.position.y = 0.88
		holder.add_child(post)

	var flame := MeshInstance3D.new()
	var fc := CylinderMesh.new()
	fc.top_radius = 0.02
	fc.bottom_radius = 0.15
	fc.height = 0.42
	fc.radial_segments = 6
	flame.mesh = fc
	flame.material_override = VisualFactory.get_mat("campfire_flame_a", Color(1.0, 0.56, 0.14), 0.2, 0.0, 3.2)
	flame.position.y = 1.85
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(flame)

	var light: OmniLight3D = null
	if with_light:
		light = OmniLight3D.new()
		light.light_color = Color(1.0, 0.66, 0.28)
		light.light_energy = 1.5
		light.omni_range = 8.5
		light.position.y = 2.1
		holder.add_child(light)

	camp_torches.append({"node": flame, "light": light, "phase": randf_range(0.0, TAU)})


func _make_camp_label(txt: String, col: Color) -> Label3D:
	var lbl := Label3D.new()
	lbl.text = txt
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.font_size = 20
	lbl.outline_size = 5
	lbl.modulate = col
	lbl.outline_modulate = Color(0.04, 0.04, 0.05, 0.92)
	lbl.pixel_size = 0.0080
	return lbl


func set_camp_visible(vis: bool) -> void:
	if camp_root:
		camp_root.visible = vis


func sync_state(campaign: CampaignState) -> void:
	rank_order = campaign.get_rank_order()
	is_cabo = campaign.is_cabo_or_higher()
	var is_capitao := campaign.is_capitao_or_higher()
	var is_coronel := campaign.is_coronel_or_higher()
	var is_general := campaign.is_general()
	bento_wounded = (campaign.bento_status == "ferido")

	if cabo_upgrade_root:
		cabo_upgrade_root.visible = is_cabo
	if capitao_upgrade_root:
		capitao_upgrade_root.visible = is_capitao
	if warhorse_node:
		warhorse_node.visible = campaign.has_horse()
	if coronel_upgrade_root:
		coronel_upgrade_root.visible = is_coronel
	if general_upgrade_root:
		general_upgrade_root.visible = is_general

	if table_label:
		if is_general:
			table_label.text = "MESA DO EXERCITO DA COROA"
		elif is_coronel:
			table_label.text = "MESA DE BATALHAO (1.000)"
		elif is_capitao:
			table_label.text = "MESA DE COMPANHIA (100)"
		else:
			table_label.text = "MESA TATICA (5)"

	if bento_bandage:
		bento_bandage.visible = bento_wounded
	if bento_label:
		if bento_wounded:
			bento_label.text = "BENTO (FERIDO)"
			bento_label.modulate = Color(1.0, 0.44, 0.34)
		elif is_capitao:
			bento_label.text = "TENENTE BENTO"
			bento_label.modulate = Color(0.46, 0.95, 0.98)
		elif is_cabo:
			bento_label.text = "BENTO · SEGUNDO DO ESQUADRAO"
			bento_label.modulate = Color(0.46, 0.95, 0.98)
		else:
			bento_label.text = "JOVEM BENTO"
			bento_label.modulate = Color(0.54, 0.90, 0.96)

	var teodoro_dead := (campaign.sergeant_status == "caido")
	if teodoro_node:
		teodoro_node.visible = not teodoro_dead
	if teodoro_memorial:
		teodoro_memorial.visible = teodoro_dead
	if teodoro_label:
		teodoro_label.text = "SGT. TEODORO (SALVO)" if campaign.sergeant_status == "salvo" else "SGT. TEODORO"


func trigger_dummy_hit() -> void:
	dummy_hit_timer = 0.72


func trigger_medic_glow() -> void:
	medic_glow_timer = 1.25


func _animate_npc_rig(parts: Dictionary, phase: float, slouch_x := 0.0) -> void:
	var uses_glb: bool = bool(parts.get("uses_glb", false))
	var ap: AnimationPlayer = parts.get("anim_player", null) as AnimationPlayer
	var amap: Variant = parts.get("anim_map", {})
	if uses_glb and ap != null and is_instance_valid(ap) and amap is Dictionary:
		AssetCatalog.play_anim(ap, amap as Dictionary, "idle", 0.15)
	if parts.has("body") and is_instance_valid(parts["body"]):
		var body_node: Node3D = parts["body"] as Node3D
		if not uses_glb:
			body_node.scale = Vector3(1.0, 1.0 + sin(anim_time * 2.0 + phase) * 0.015, 1.0)
		body_node.rotation.x = slouch_x


func step_camp(delta: float) -> void:
	if not camp_root or not camp_root.visible:
		return
	anim_time += delta

	# Oficiais do Acampamento (Bento, Teodoro, Cronista Helena)
	_animate_npc_rig(bento_parts, 0.0, 0.14 if bento_wounded else 0.0)
	if teodoro_node and teodoro_node.visible:
		_animate_npc_rig(teodoro_parts, 1.3)
	_animate_npc_rig(helena_parts, 2.6)

	# Tropas de evolucao do acampamento
	if cabo_upgrade_root and cabo_upgrade_root.visible:
		for sm in squad_members:
			_animate_npc_rig(sm["parts"], float(sm["phase"]))
	if capitao_upgrade_root and capitao_upgrade_root.visible:
		for cg in company_guards:
			_animate_npc_rig(cg["parts"], float(cg["phase"]))
	if coronel_upgrade_root and coronel_upgrade_root.visible:
		for hg in honor_guards:
			_animate_npc_rig(hg["parts"], float(hg["phase"]))

	# Movimento suave do Cavalo de Guerra atrelado
	if warhorse_node and warhorse_node.visible and warhorse_model_pivot and is_instance_valid(warhorse_model_pivot):
		warhorse_model_pivot.rotation.y = sin(anim_time * 1.15) * 0.045
		warhorse_model_pivot.rotation.x = sin(anim_time * 1.85) * 0.025
		warhorse_model_pivot.position.y = sin(anim_time * 2.1) * 0.018

	# Boneco/Alvo de treino balanca ao treinar
	if dummy_pivot and is_instance_valid(dummy_pivot):
		if dummy_hit_timer > 0.0:
			dummy_hit_timer = maxf(0.0, dummy_hit_timer - delta)
			dummy_pivot.rotation.z = sin(dummy_hit_timer * 34.0) * 0.24 * (dummy_hit_timer / 0.72)
		else:
			dummy_pivot.rotation.z = lerpf(dummy_pivot.rotation.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	# Brilho suave da bancada medica
	if medic_glow_mat:
		if medic_glow_timer > 0.0:
			medic_glow_timer = maxf(0.0, medic_glow_timer - delta)
			medic_glow_mat.emission_energy_multiplier = 0.35 + (medic_glow_timer / 1.25) * 2.6
		else:
			medic_glow_mat.emission_energy_multiplier = 0.35 + sin(anim_time * 2.5) * 0.12

	# Estandartes tremulando no vento
	for i in range(waving_banners.size()):
		var bn: Node3D = waving_banners[i]
		if is_instance_valid(bn) and bn.is_visible_in_tree():
			bn.rotation.y = sin(anim_time * 3.1 + float(i) * 1.3) * 0.14
			bn.rotation.z = sin(anim_time * 2.3 + float(i) * 0.8) * 0.04

	# Chamas das tochas de Coronel/General
	for tc in camp_torches:
		var fl: Node3D = tc["node"] as Node3D
		if is_instance_valid(fl) and fl.is_visible_in_tree():
			var ph: float = float(tc["phase"])
			fl.scale = Vector3(1.0, 1.0 + sin(anim_time * 12.5 + ph) * 0.16, 1.0)
		var lt: OmniLight3D = tc.get("light", null) as OmniLight3D
		if lt != null and is_instance_valid(lt) and lt.is_visible_in_tree():
			var ph2: float = float(tc["phase"])
			lt.light_energy = 1.5 + sin(anim_time * 10.5 + ph2) * 0.28


func get_camera_pose(view_mode: String, drift_t: float) -> Dictionary:
	var h := VauTerrain.get_height(HERO_POS.x, HERO_POS.z)
	match view_mode:
		"armory":
			return {
				"pos": Vector3(10.0, h + 1.92, 30.8) + Vector3(sin(drift_t * 0.55) * 0.12, sin(drift_t * 0.8) * 0.04, 0.0),
				"look": Vector3(11.15, h + 1.25, 25.9),
				"fov": 45.0,
			}
		"prep":
			return {
				"pos": Vector3(9.4, h + 2.35, 32.2) + Vector3(sin(drift_t * 0.4) * 0.22, 0.0, 0.0),
				"look": Vector3(12.2, h + 1.22, 26.2),
				"fov": 48.0,
			}
		"command":
			# Enquadra Mesa Tatica, Cavalo de Guerra, Heroi, Oficiais e Torre sem obstrucao lateral
			return {
				"pos": Vector3(11.2, h + 3.15, 34.4) + Vector3(sin(drift_t * 0.36) * 0.22, sin(drift_t * 0.5) * 0.05, 0.0),
				"look": Vector3(11.6, h + 1.25, 25.8),
				"fov": 52.0,
			}
		"map":
			return {
				"pos": Vector3(10.6, h + 4.85, 34.6) + Vector3(sin(drift_t * 0.32) * 0.28, 0.0, 0.0),
				"look": Vector3(12.2, h + 1.15, 24.4),
				"fov": 52.0,
			}
		"officers":
			return {
				"pos": Vector3(10.2, h + 2.32, 32.2) + Vector3(sin(drift_t * 0.42) * 0.25, 0.0, 0.0),
				"look": Vector3(14.0, h + 1.32, 24.4),
				"fov": 48.0,
			}
		_:
			# Main menu / Visao geral viva do acampamento
			return {
				"pos": Vector3(9.5, h + 2.48, 33.6) + Vector3(sin(drift_t * 0.35) * 0.55, sin(drift_t * 0.5) * 0.10, cos(drift_t * 0.3) * 0.25),
				"look": Vector3(12.4, h + 1.32, 25.2),
				"fov": 50.0,
			}
