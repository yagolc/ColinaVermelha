class_name BattleBackdrop
extends Node3D

## Exercitos distantes em Low-Poly estilizado (LOD de escala via MultiMeshInstance3D).
## 300 soldados (150 por lado) + estandartes de ala tremulando para todos os 6 mapas
## da campanha de COROA DO PLANALTO (com visibilidade oculta em emboscadas na mata).

const COUNT_PER_SIDE := 150

var ally_mm: MultiMeshInstance3D
var enemy_mm: MultiMeshInstance3D
var ally_mat: StandardMaterial3D
var enemy_mat: StandardMaterial3D
var enemy_banner_mat: StandardMaterial3D

var ally_banners: Array[Node3D] = []
var enemy_banners: Array[Node3D] = []
var ally_bases: Array[Vector2] = []
var enemy_bases: Array[Vector2] = []
var phases: Array[float] = []

var active_map_id := "1.1"
var front_shift := 0.0
var target_shift := 0.0
var elapsed := 0.0


func _ready() -> void:
	_setup_side(true)
	_setup_side(false)
	_setup_wing_banners()
	set_map_mode("1.1")


func _setup_wing_banners() -> void:
	enemy_banner_mat = StandardMaterial3D.new()
	enemy_banner_mat.albedo_color = Color(0.84, 0.20, 0.14)
	enemy_banner_mat.roughness = 0.7
	enemy_banner_mat.metallic = 0.1
	enemy_banner_mat.emission_enabled = true
	enemy_banner_mat.emission = Color(0.84, 0.20, 0.14)
	enemy_banner_mat.emission_energy_multiplier = 0.25

	for idx in range(4):
		ally_banners.append(_make_banner(Vector2.ZERO, true))
		enemy_banners.append(_make_banner(Vector2.ZERO, false))


func _make_banner(pos2: Vector2, is_ally: bool) -> Node3D:
	var n := Node3D.new()
	var pole := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.08
	pc.bottom_radius = 0.10
	pc.height = 5.6
	pole.mesh = pc
	pole.position.y = 2.8
	pole.material_override = VisualFactory.get_mat("wing_pole", Color(0.26, 0.19, 0.12), 0.9)
	n.add_child(pole)

	var cloth := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(1.7, 2.35, 0.08)
	cloth.mesh = cb
	cloth.position = Vector3(0.90, 4.3, 0.0)
	if is_ally:
		cloth.material_override = VisualFactory.get_mat(
			"wing_banner_ally",
			Color(0.14, 0.42, 0.86),
			0.7,
			0.1,
			0.25
		)
	else:
		cloth.material_override = enemy_banner_mat
	n.add_child(cloth)
	n.set_meta("base_pos", pos2)
	add_child(n)
	return n


func _setup_side(is_ally: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = COUNT_PER_SIDE

	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.24
	mesh.bottom_radius = 0.42
	mesh.height = 1.58
	mesh.radial_segments = 5
	mm.mesh = mesh

	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

	if is_ally:
		ally_mat = VisualFactory.get_mat("lod_backdrop_ally", Color(0.15, 0.40, 0.78), 0.78, 0.1)
		mmi.material_override = ally_mat
		ally_mm = mmi
		for i in range(COUNT_PER_SIDE):
			ally_bases.append(Vector2.ZERO)
			phases.append(randf_range(0.0, TAU))
	else:
		enemy_mat = StandardMaterial3D.new()
		enemy_mat.albedo_color = Color(0.75, 0.20, 0.14)
		enemy_mat.roughness = 0.78
		enemy_mat.metallic = 0.1
		mmi.material_override = enemy_mat
		enemy_mm = mmi
		for i in range(COUNT_PER_SIDE):
			enemy_bases.append(Vector2.ZERO)


func set_morale_ratio(morale_0_to_100: float) -> void:
	target_shift = -(morale_0_to_100 - 50.0) * 0.14


func set_map_mode(map_id: String) -> void:
	active_map_id = map_id
	front_shift = 0.0

	# Mapas 1.2 e 2.2 sao emboscadas na mata fechada: oculta exercitos distantes
	if map_id in ["1.2", "2.2"]:
		visible = false
		return

	visible = true
	var enemy_faction := "sertao_vermelho"
	match map_id:
		"2.1":
			enemy_faction = "serra_negra"
		"2.3":
			enemy_faction = "confederacao_aguas"
		"3.1":
			enemy_faction = "costa_alta"
		_:
			enemy_faction = "sertao_vermelho"

	var cap: Dictionary = StoryData.get_capitania(enemy_faction)
	var enemy_col: Color = cap.get("color", Color(0.84, 0.24, 0.18))
	if enemy_mat != null:
		enemy_mat.albedo_color = enemy_col
	if enemy_banner_mat != null:
		enemy_banner_mat.albedo_color = enemy_col
		enemy_banner_mat.emission = enemy_col

	_layout_troops_for_map(map_id)
	_layout_banners_for_map(map_id)


func _layout_troops_for_map(map_id: String) -> void:
	for i in range(COUNT_PER_SIDE):
		var is_west := (i % 2 == 0)
		var idx := int(i / 2)
		var col_i := idx % 15
		var row_i := int(idx / 15)
		var jitter_x := sin(float(i) * 1.73) * 0.48
		var jitter_z := cos(float(i) * 2.17) * 0.48

		var ax := 0.0
		var az := 0.0
		var ex := 0.0
		var ez := 0.0

		match map_id:
			"1.3":
				# Regimentos flanqueadores subindo as encostas Leste/Oeste da Colina Vermelha
				var base_x := (-36.0 + float(col_i) * 1.25) if is_west else (18.5 + float(col_i) * 1.25)
				ax = base_x + jitter_x
				ex = base_x - jitter_x
				var clash_z := -6.0 - float(col_i % 5) * 2.2
				az = clash_z + 2.8 + float(row_i) * 2.4 + jitter_z
				ez = clash_z - 2.8 - float(row_i) * 2.4 - jitter_z

			"2.1":
				# Combates distantes nas cristas superiores do Desfiladeiro da Neblina
				var ridge_x := (-35.0 + float(col_i) * 1.05) if is_west else (20.0 + float(col_i) * 1.05)
				ax = ridge_x + jitter_x
				ex = ridge_x - jitter_x
				var ridge_z := -4.0 + float(col_i % 4) * 2.0
				az = ridge_z + 3.0 + float(row_i) * 2.2 + jitter_z
				ez = ridge_z - 3.0 - float(row_i) * 2.2 - jitter_z

			"2.3":
				# Margens laterais do Rio Dourado: colunas aliadas ao sul e lanceiros da Confederacao ao norte
				var riv_x := (-47.0 + float(col_i) * 1.65) if is_west else (22.5 + float(col_i) * 1.65)
				ax = riv_x + jitter_x
				ex = riv_x - jitter_x
				var rz23 := sin(riv_x * 0.055) * 3.8 - 1.5
				az = rz23 + 7.5 + float(row_i) * 2.1 + jitter_z
				ez = rz23 - 7.5 - float(row_i) * 2.1 - jitter_z

			"3.1":
				# Alas massivas em guerra aberta diante das muralhas da Cidadela Imperial
				var wing_x := (-49.0 + float(col_i) * 1.85) if is_west else (22.0 + float(col_i) * 1.85)
				ax = wing_x + jitter_x
				ex = wing_x - jitter_x
				var line_z := -4.0 + sin(wing_x * 0.08) * 3.0
				az = line_z + 3.0 + float(row_i) * 2.4 + jitter_z
				ez = line_z - 3.0 - float(row_i) * 2.4 - jitter_z

			_:
				# "1.1": Vau Seco (alas oeste e leste ao longo da margem do rio)
				var vau_x := (-46.0 + float(col_i) * 1.75) if is_west else (20.0 + float(col_i) * 1.75)
				ax = vau_x + jitter_x
				ex = vau_x - jitter_x
				var rz := sin(vau_x * 0.065) * 4.5 - 2.0
				az = rz + 2.8 + float(row_i) * 2.0 + jitter_z
				ez = rz - 2.8 - float(row_i) * 2.0 - jitter_z

		ally_bases[i] = Vector2(ax, az) * VauTerrain.WORLD_SCALE
		enemy_bases[i] = Vector2(ex, ez) * VauTerrain.WORLD_SCALE


func _layout_banners_for_map(map_id: String) -> void:
	var xs: Array[float] = [-35.0, -25.0, 26.0, 36.0]
	var ally_zs: Array[float] = []
	var enemy_zs: Array[float] = []

	match map_id:
		"1.3":
			xs = [-30.0, -22.0, 22.0, 30.0]
			ally_zs = [2.0, 0.0, 0.0, 2.0]
			enemy_zs = [-14.0, -16.0, -16.0, -14.0]
		"2.1":
			xs = [-30.0, -22.0, 22.0, 30.0]
			ally_zs = [6.0, 4.0, 4.0, 6.0]
			enemy_zs = [-12.0, -14.0, -14.0, -12.0]
		"2.3":
			xs = [-38.0, -26.0, 26.0, 38.0]
			ally_zs = [12.0, 10.0, 10.0, 12.0]
			enemy_zs = [-14.0, -15.0, -15.0, -14.0]
		"3.1":
			xs = [-42.0, -28.0, 28.0, 42.0]
			ally_zs = [6.0, 5.0, 5.0, 6.0]
			enemy_zs = [-14.0, -15.0, -15.0, -14.0]
		_:
			for x: float in xs:
				var rz := sin(x * 0.065) * 4.5 - 2.0
				ally_zs.append(rz + 7.5)
				enemy_zs.append(rz - 7.5)

	for bi in range(mini(ally_banners.size(), xs.size())):
		ally_banners[bi].set_meta("base_pos", Vector2(xs[bi], ally_zs[bi]) * VauTerrain.WORLD_SCALE)
		enemy_banners[bi].set_meta("base_pos", Vector2(xs[bi], enemy_zs[bi]) * VauTerrain.WORLD_SCALE)


func _process(delta: float) -> void:
	if not visible:
		return
	elapsed += delta
	front_shift = lerpf(front_shift, target_shift, clampf(delta * 1.6, 0.0, 1.0))

	for i in range(COUNT_PER_SIDE):
		var ph := phases[i]
		var bob := absf(sin(elapsed * 5.0 + ph)) * 0.22
		var lunge := sin(elapsed * 3.9 + ph) * 0.45

		var ab := ally_bases[i]
		var ax := ab.x + sin(elapsed * 1.5 + ph) * 0.35
		var az := ab.y + front_shift - lunge
		var ay := VauTerrain.get_height(ax, az) + 0.78 + bob
		ally_mm.multimesh.set_instance_transform(
			i,
			Transform3D(Basis.IDENTITY.rotated(Vector3.UP, sin(elapsed * 2.8 + ph) * 0.35), Vector3(ax, ay, az))
		)

		var eb := enemy_bases[i]
		var ex := eb.x + cos(elapsed * 1.6 + ph) * 0.35
		var ez := eb.y + front_shift + lunge
		var ey := VauTerrain.get_height(ex, ez) + 0.78 + bob
		enemy_mm.multimesh.set_instance_transform(
			i,
			Transform3D(Basis.IDENTITY.rotated(Vector3.UP, PI + cos(elapsed * 3.0 + ph) * 0.35), Vector3(ex, ey, ez))
		)

	for bi in range(ally_banners.size()):
		var abn := ally_banners[bi]
		var bp: Vector2 = abn.get_meta("base_pos")
		var bz_a := bp.y + front_shift
		abn.position = Vector3(bp.x, VauTerrain.get_height(bp.x, bz_a), bz_a)
		abn.rotation.z = sin(elapsed * 3.4 + float(bi)) * 0.10

		var ebn := enemy_banners[bi]
		var ep: Vector2 = ebn.get_meta("base_pos")
		var bz_e := ep.y + front_shift
		ebn.position = Vector3(ep.x, VauTerrain.get_height(ep.x, bz_e), bz_e)
		ebn.rotation.z = sin(elapsed * 3.6 + float(bi) + 1.2) * 0.10
