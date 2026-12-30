class_name VauTerrain
extends Node3D

## Terrenos artesanais de COROA DO PLANALTO (Atos I, II e III — 6 mapas completos):
## - "1.1": O Choque do Vau Seco (rio raso, lama, vaus firmes, Chapada Vermelha)
## - "1.2": Emboscada na Trilha do Barro (mata fechada, atoleiro, 2 clareiras, chuva 3D)
## - "1.3": A Passagem da Colina Vermelha (subida ingreme de barro vermelho, palicada, torre no cume)
## - "2.1": O Desfiladeiro da Neblina (garganta rochosa da Serra Negra, muralha e portao norte)
## - "2.2": O Cerco da Onca na Mata (bacia florestal sob temporal, 3 trilhas, 3 acampamentos de emboscada)
## - "2.3": A Travessia do Rio Dourado (rio largo turquesa, 2 vaus de pedra, varzeas de lama, docas norte)
## - "3.1": A Batalha da Coroa de Ferro (planicie costeira e grande Cidadela Imperial de Pedra)

const WORLD_SCALE := 1.55
const MAP_HALF_SIZE := 90.0
const GRID_RES := 84
const VALID_MAPS: Array[String] = ["1.1", "1.2", "1.3", "2.1", "2.2", "2.3", "3.1"]

static var active_map := "1.1"
var _decor_scale := 1.0

var terrain_mesh_instance: MeshInstance3D
var terrain_meshes: Dictionary = {}
var water_mesh_instance: MeshInstance3D
var river_2_3_mesh: MeshInstance3D
var coastal_stream_mesh: MeshInstance3D

var decor_root: Node3D
var decor_by_map: Dictionary = {}
var decor_1_1: Node3D
var decor_1_2: Node3D
var decor_1_3: Node3D
var decor_2_1: Node3D
var decor_2_2: Node3D
var decor_2_3: Node3D
var decor_3_1: Node3D

var rain_mm: MultiMeshInstance3D
var rain_positions: Array[Vector3] = []
var terrain_material: StandardMaterial3D
var greybox_terrain_mat: StandardMaterial3D
var greybox_prop_mat: StandardMaterial3D
var is_greybox := false

var animated_flags: Array[Node3D] = []
var torch_flames: Array[Dictionary] = []
var campfire_flame_a: MeshInstance3D
var campfire_flame_b: MeshInstance3D
var campfire_light: OmniLight3D
var ember_nodes: Array[Dictionary] = []
var env_anim_time := 0.0


static func get_river_center_z(x: float) -> float:
	var lx := x / WORLD_SCALE
	return (sin(lx * 0.065) * 4.5 - 2.0) * WORLD_SCALE


static func get_river_2_3_center_z(x: float) -> float:
	var lx := x / WORLD_SCALE
	return (sin(lx * 0.055) * 3.8 - 1.5) * WORLD_SCALE


static func get_trail_center_x(z: float) -> float:
	var lz := z / WORLD_SCALE
	return (sin(lz * 0.085) * 6.5) * WORLD_SCALE


static func _get_map_2_2_trail_dist(lx: float, lz: float) -> float:
	var t_west := -20.0 + sin(lz * 0.075) * 2.4
	var t_mid := sin(lz * 0.065) * 2.8
	var t_east := 20.0 + cos(lz * 0.075) * 2.4
	return minf(absf(lx - t_west), minf(absf(lx - t_mid), absf(lx - t_east)))


static func is_in_woods(wx: float, wz: float) -> bool:
	var x := wx / WORLD_SCALE
	var z := wz / WORLD_SCALE
	if active_map == "1.2":
		# Clareiras das Carrocas (Oeste -24,-4 e Leste +24,-14) e clareira do Capitao (0,-28) abrem a copa
		if Vector2(x + 24.0, z + 4.0).length() < 6.5:
			return false
		if Vector2(x - 24.0, z + 14.0).length() < 6.5:
			return false
		if Vector2(x, z + 28.0).length() < 9.5:
			return false
		var tx := sin(z * 0.085) * 6.5
		return absf(x - tx) > 9.5
	if active_map == "2.2":
		# 3 acampamentos de emboscada clareados + area de reuniao aliada ao sul
		if Vector2(x + 22.0, z + 6.0).length() < 7.5:
			return false
		if Vector2(x - 22.0, z + 8.0).length() < 7.5:
			return false
		if Vector2(x, z + 25.0).length() < 8.5:
			return false
		if z > 20.0 and absf(x) < 16.0:
			return false
		return _get_map_2_2_trail_dist(x, z) > 5.4
	return false


static func is_in_mud(wx: float, wz: float) -> bool:
	var x := wx / WORLD_SCALE
	var z := wz / WORLD_SCALE
	if active_map == "1.2":
		var p1 := Vector2(x - sin(10.0 * 0.085) * 6.5, z - 10.0).length() < 5.6
		var p2 := Vector2(x - sin(-5.0 * 0.085) * 6.5, z + 5.0).length() < 6.2
		var p3 := Vector2(x - sin(-18.0 * 0.085) * 6.5, z + 18.0).length() < 5.2
		return p1 or p2 or p3
	if active_map == "2.2":
		var b1 := Vector2(x + 10.0, z - 10.0).length() < 5.4
		var b2 := Vector2(x - 11.0, z - 3.0).length() < 5.6
		var b3 := Vector2(x - 1.0, z + 10.0).length() < 5.5
		return b1 or b2 or b3
	if active_map == "2.3":
		# Rio Dourado: varzea larga de lama e agua funda fora dos 2 vaus de pedra (lx ~ -17 e lx ~ +17)
		var rz23 := sin(x * 0.055) * 3.8 - 1.5
		var d_riv := absf(z - rz23)
		if d_riv > 9.4:
			return false
		if absf(x + 17.0) < 5.6:
			return false
		if absf(x - 17.0) < 5.6:
			return false
		return true
	if active_map == "3.1":
		# Riacho costeiro raso no extremo leste da planicie
		return x > 28.0 and x < 41.0 and z > -24.0 and z < 34.0
	if active_map != "1.1":
		return false
	var rz := sin(x * 0.065) * 4.5 - 2.0
	var dist_river := absf(z - rz)
	if dist_river > 7.2:
		return false
	# Dois vaus de pedra firme: Vau Central (lx ~ 0) e Vau Oeste (lx ~ -22)
	if absf(x) < 6.8:
		return false
	if absf(x + 22.0) < 5.2:
		return false
	return true


static func get_speed_multiplier(x: float, z: float) -> float:
	if active_map == "1.2":
		if is_in_mud(x, z):
			return 0.64
		if is_in_woods(x, z):
			return 0.88
		return 1.0
	if active_map == "2.2":
		if is_in_mud(x, z):
			return 0.62
		if is_in_woods(x, z):
			return 0.86
		return 1.0
	if active_map == "2.3":
		return 0.58 if is_in_mud(x, z) else 1.0
	if active_map == "3.1":
		return 0.72 if is_in_mud(x, z) else 1.0
	if active_map == "1.1":
		return 0.62 if is_in_mud(x, z) else 1.0
	return 1.0


static func get_height(wx: float, wz: float) -> float:
	var x := wx / WORLD_SCALE
	var z := wz / WORLD_SCALE
	match active_map:
		"1.2":
			var h2 := 0.28 * sin(x * 0.09) * cos(z * 0.08)
			var tx := sin(z * 0.085) * 6.5
			var d_trail := absf(x - tx)
			var trail_dip := -0.75 * exp(-pow(d_trail / 8.2, 2.0) * 1.4)
			var bank_rise := clampf((d_trail - 10.5) * 0.16, 0.0, 3.2)
			var c_west := exp(-pow(Vector2(x + 24.0, z + 4.0).length() / 8.5, 2.0))
			var c_east := exp(-pow(Vector2(x - 24.0, z + 14.0).length() / 8.5, 2.0))
			var c_north := exp(-pow(Vector2(x, z + 28.0).length() / 11.0, 2.0))
			var clearing_flat := clampf(1.0 - maxf(c_west, maxf(c_east, c_north)) * 0.68, 0.25, 1.0)
			var north_slope := clampf((-z - 22.0) * 0.09, 0.0, 2.2)
			var outer := clampf((absf(x) - 41.0) * 0.24, 0.0, 4.2)
			return h2 + trail_dip + bank_rise * clearing_flat + north_slope + outer

		"1.3":
			# A Passagem da Colina Vermelha: subida ingreme de z=10 (y~0.2) ate o plato do cume z=-24..-36 (y~6.8)
			var base_wave := 0.18 * sin(x * 0.09) * cos(z * 0.08)
			var climb_t := clampf((10.0 - z) / 34.0, 0.0, 1.0)
			var climb_smooth := climb_t * climb_t * (3.0 - 2.0 * climb_t)
			var hill_h := 0.20 + climb_smooth * 6.60

			# Rampa sinuosa central (abs(x) < 14) mais suavizada; encostas laterais um pouco mais escarpadas
			var ramp_cx := sin(z * 0.10) * 4.5
			var d_ramp := absf(x - ramp_cx)
			var flank_terrace := clampf((d_ramp - 11.5) * 0.09, 0.0, 1.15) * sin(climb_t * PI)
			# Plato fortificado nivelado no cume (z entre -24 e -36)
			var crest_flat := exp(-pow((z + 30.0) / 7.5, 2.0)) * exp(-pow(x / 20.0, 2.0))
			var back_drop := clampf((-z - 38.0) * 0.14, 0.0, 2.4)
			var cliffs := clampf((absf(x) - 34.0) * 0.34, 0.0, 6.2)
			return base_wave * (1.0 - crest_flat * 0.7) + hill_h + flank_terrace * (1.0 - crest_flat) - back_drop + cliffs

		"2.1":
			# O Desfiladeiro da Neblina (Serra Negra): garganta estreita entre x=-16..+16 e paredoes de 8.5m
			var floor_rough := 0.24 * sin(x * 0.14) * cos(z * 0.11) + 0.12 * cos(x * 0.25 + z * 0.18)
			var canyon_t := clampf((absf(x) - 16.5) / 14.0, 0.0, 1.0)
			var canyon_wall := pow(canyon_t, 1.35) * 8.5 + (0.65 * sin(z * 0.24 + x * 0.19) * canyon_t)
			var north_rise := clampf((-z - 10.0) * 0.085, 0.0, 2.6)
			var gate_plaza := exp(-pow(Vector2(x, z + 24.0).length() / 11.0, 2.0))
			return floor_rough * (1.0 - gate_plaza * 0.6) + canyon_wall + north_rise

		"2.2":
			# O Cerco da Onca na Mata: bacia florestal umida com 3 trilhas e 3 clareiras de emboscada
			var basin := 0.26 * sin(x * 0.08) * cos(z * 0.09)
			var d_tr := _get_map_2_2_trail_dist(x, z)
			var trail_rut := -0.42 * exp(-pow(d_tr / 4.2, 2.0))
			var rim := clampf((Vector2(x, z).length() - 36.0) * 0.18, 0.0, 3.8)
			var bog_dip := 0.0
			if is_in_mud(wx, wz):
				bog_dip = -0.38
			var c1 := exp(-pow(Vector2(x + 22.0, z + 6.0).length() / 7.5, 2.0))
			var c2 := exp(-pow(Vector2(x - 22.0, z + 8.0).length() / 7.5, 2.0))
			var c3 := exp(-pow(Vector2(x, z + 25.0).length() / 8.5, 2.0))
			var flat_c := clampf(1.0 - maxf(c1, maxf(c2, c3)) * 0.72, 0.25, 1.0)
			return (basin + trail_rut) * flat_c + bog_dip + rim

		"2.3":
			# A Travessia do Rio Dourado (Confederacao das Aguas): rio largo turquesa + 2 vaus de pedra firme + cais norte
			var h23 := 0.20 * sin(x * 0.07) * cos(z * 0.065)
			var rz23 := sin(x * 0.055) * 3.8 - 1.5
			var dr23 := absf(z - rz23)
			var riv_dip := -1.45 * exp(-pow(dr23 / 8.8, 2.0) * 1.35)
			var ford_w := 0.82 * exp(-(pow((x + 17.0) / 5.6, 2.0) + pow(dr23 / 9.2, 2.0)) * 1.25)
			var ford_e := 0.82 * exp(-(pow((x - 17.0) / 5.6, 2.0) + pow(dr23 / 9.2, 2.0)) * 1.25)
			var north_pier := 1.85 * clampf((-z - 14.0) / 9.0, 0.0, 1.0)
			var south_bank := clampf((z - 14.0) * 0.09, 0.0, 1.8)
			var edge_bluffs := clampf((absf(x) - 39.0) * 0.26, 0.0, 4.6)
			return h23 + riv_dip + ford_w + ford_e + north_pier + south_bank + edge_bluffs

		"3.1":
			# A Batalha da Coroa de Ferro: planicie costeira aberta + terraco da Cidadela + riacho a leste
			var roll := 0.20 * sin(x * 0.055) * cos(z * 0.06)
			var center_flat := exp(-pow(x / 24.0, 2.0)) * exp(-pow((z - 3.0) / 22.0, 2.0))
			var citadel_terrace := 1.45 * clampf((-z - 22.0) / 8.0, 0.0, 1.0)
			var stream_dip := -1.05 * exp(-pow((x - 34.5) / 6.2, 2.0)) * clampf(1.0 - maxf(0.0, (-z - 22.0) / 10.0), 0.0, 1.0)
			var west_headland := clampf((-x - 36.0) * 0.30, 0.0, 5.4)
			var east_headland := clampf((x - 43.0) * 0.32, 0.0, 5.0)
			return roll * (1.0 - center_flat * 0.6) + 0.18 + citadel_terrace + stream_dip + west_headland + east_headland

		_:
			# "1.1": O Choque do Vau Seco
			var h := 0.22 * sin(x * 0.08) * cos(z * 0.07)
			var rz := sin(x * 0.065) * 4.5 - 2.0
			var dist_river := absf(z - rz)
			var river_dip := -1.35 * exp(-pow(dist_river / 7.5, 2.0) * 1.45)

			var ford_center := 0.55 * exp(-(pow(x / 7.5, 2.0) + pow(dist_river / 7.5, 2.0)) * 1.3)
			var ford_west := 0.45 * exp(-(pow((x + 22.0) / 5.8, 2.0) + pow(dist_river / 7.5, 2.0)) * 1.3)

			var north_rise := 0.0
			if z < -12.0:
				north_rise = clampf((-z - 12.0) * 0.16, 0.0, 4.4)
			var dx_arch := (x - 18.0) / 14.0
			var dz_arch := (z + 27.0) / 12.0
			var archer_ridge := 2.8 * exp(-(dx_arch * dx_arch + dz_arch * dz_arch) * 1.35)

			var south_bank := 0.0
			if z > 14.0:
				south_bank = clampf((z - 14.0) * 0.08, 0.0, 2.2)

			var edge_wall := 0.0
			if absf(x) > 38.0:
				edge_wall = clampf((absf(x) - 38.0) * 0.24, 0.0, 4.5)

			return h + river_dip + ford_center + ford_west + north_rise + archer_ridge + south_bank + edge_wall


static func get_high_ground_bonus(attacker_pos: Vector3, target_pos: Vector3) -> float:
	var diff := attacker_pos.y - target_pos.y
	if diff > 1.1:
		return clampf(1.0 + (diff - 1.1) * 0.12, 1.0, 1.45)
	return 1.0


static func clamp_to_map(pos: Vector3) -> Vector3:
	var margin := MAP_HALF_SIZE - 6.0
	pos.x = clampf(pos.x, -margin, margin)
	pos.z = clampf(pos.z, -margin, margin)
	pos.y = get_height(pos.x, pos.z)
	return pos


static func get_map_atmosphere(map_id: String) -> Dictionary:
	match map_id:
		"1.2":
			# Trilha do Barro: chuva cerrada e ceu nublado
			return {
				"sky_top_color": Color(0.14, 0.20, 0.27),
				"sky_horizon_color": Color(0.36, 0.42, 0.46),
				"ground_bottom_color": Color(0.10, 0.13, 0.10),
				"ground_horizon_color": Color(0.24, 0.30, 0.26),
				"ambient_light_energy": 0.62,
				"fog_light_color": Color(0.34, 0.42, 0.44),
				"fog_density": 0.0085,
				"sun_color": Color(0.76, 0.84, 0.92),
				"sun_energy": 0.82,
				"sun_rotation_deg": Vector3(-44.0, -28.0, 0.0),
				"rain": true,
			}
		"1.3":
			# Colina Vermelha: por do sol carmesim ardente sobre a chapada
			return {
				"sky_top_color": Color(0.26, 0.16, 0.32),
				"sky_horizon_color": Color(0.95, 0.42, 0.22),
				"ground_bottom_color": Color(0.28, 0.12, 0.08),
				"ground_horizon_color": Color(0.76, 0.32, 0.18),
				"ambient_light_energy": 0.74,
				"fog_light_color": Color(0.86, 0.44, 0.26),
				"fog_density": 0.0052,
				"sun_color": Color(1.0, 0.72, 0.46),
				"sun_energy": 1.48,
				"sun_rotation_deg": Vector3(-24.0, -42.0, 0.0),
				"rain": false,
			}
		"2.1":
			# Desfiladeiro da Neblina: neblina serrana espessa azul-prateada
			return {
				"sky_top_color": Color(0.28, 0.36, 0.46),
				"sky_horizon_color": Color(0.66, 0.74, 0.82),
				"ground_bottom_color": Color(0.16, 0.19, 0.22),
				"ground_horizon_color": Color(0.52, 0.58, 0.64),
				"ambient_light_energy": 0.68,
				"fog_light_color": Color(0.68, 0.76, 0.84),
				"fog_density": 0.022,
				"sun_color": Color(0.84, 0.90, 0.98),
				"sun_energy": 0.92,
				"sun_rotation_deg": Vector3(-48.0, -18.0, 0.0),
				"rain": false,
			}
		"2.2":
			# O Cerco da Onca na Mata: tempestade esmeralda escura na floresta fechada
			return {
				"sky_top_color": Color(0.08, 0.15, 0.14),
				"sky_horizon_color": Color(0.22, 0.32, 0.28),
				"ground_bottom_color": Color(0.06, 0.11, 0.08),
				"ground_horizon_color": Color(0.16, 0.24, 0.19),
				"ambient_light_energy": 0.56,
				"fog_light_color": Color(0.22, 0.34, 0.28),
				"fog_density": 0.0135,
				"sun_color": Color(0.68, 0.84, 0.78),
				"sun_energy": 0.72,
				"sun_rotation_deg": Vector3(-52.0, -24.0, 0.0),
				"rain": true,
			}
		"2.3":
			# A Travessia do Rio Dourado: sol dourado sobre nevoa ribeirinha turquesa
			return {
				"sky_top_color": Color(0.14, 0.44, 0.58),
				"sky_horizon_color": Color(0.76, 0.84, 0.76),
				"ground_bottom_color": Color(0.14, 0.22, 0.20),
				"ground_horizon_color": Color(0.46, 0.62, 0.58),
				"ambient_light_energy": 0.76,
				"fog_light_color": Color(0.58, 0.78, 0.76),
				"fog_density": 0.0058,
				"sun_color": Color(1.0, 0.92, 0.72),
				"sun_energy": 1.40,
				"sun_rotation_deg": Vector3(-34.0, -30.0, 0.0),
				"rain": false,
			}
		"3.1":
			# Batalha da Coroa de Ferro: crepusculo epico dourado-violeta diante da Cidadela
			return {
				"sky_top_color": Color(0.20, 0.14, 0.38),
				"sky_horizon_color": Color(0.92, 0.62, 0.38),
				"ground_bottom_color": Color(0.18, 0.15, 0.20),
				"ground_horizon_color": Color(0.66, 0.46, 0.38),
				"ambient_light_energy": 0.76,
				"fog_light_color": Color(0.70, 0.52, 0.56),
				"fog_density": 0.0048,
				"sun_color": Color(1.0, 0.86, 0.66),
				"sun_energy": 1.38,
				"sun_rotation_deg": Vector3(-28.0, -36.0, 0.0),
				"rain": false,
			}
		_:
			# "1.1" Vau Seco / Acampamento: fim de tarde dourado do Planalto e Sertao Vermelho
			return {
				"sky_top_color": Color(0.20, 0.38, 0.66),
				"sky_horizon_color": Color(0.90, 0.64, 0.40),
				"ground_bottom_color": Color(0.24, 0.17, 0.13),
				"ground_horizon_color": Color(0.74, 0.52, 0.34),
				"ambient_light_energy": 0.72,
				"fog_light_color": Color(0.84, 0.64, 0.44),
				"fog_density": 0.0040,
				"sun_color": Color(1.0, 0.89, 0.72),
				"sun_energy": 1.35,
				"sun_rotation_deg": Vector3(-38.0, -34.0, 0.0),
				"rain": false,
			}


func _ready() -> void:
	active_map = "1.1"
	terrain_material = StandardMaterial3D.new()
	terrain_material.vertex_color_use_as_albedo = true
	terrain_material.vertex_color_is_srgb = true
	terrain_material.roughness = 0.94

	greybox_terrain_mat = StandardMaterial3D.new()
	greybox_terrain_mat.albedo_color = Color(0.56, 0.58, 0.60)
	greybox_terrain_mat.roughness = 0.95

	greybox_prop_mat = StandardMaterial3D.new()
	greybox_prop_mat.albedo_color = Color(0.42, 0.43, 0.46)
	greybox_prop_mat.roughness = 0.92

	terrain_mesh_instance = MeshInstance3D.new()
	terrain_mesh_instance.name = "TerrainMesh"
	terrain_mesh_instance.material_override = terrain_material
	terrain_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(terrain_mesh_instance)

	_build_shallow_water()
	_build_river_2_3_water()
	_build_coastal_stream_water()

	decor_root = Node3D.new()
	decor_root.name = "Landmarks"
	add_child(decor_root)

	_ensure_map_built("1.1")
	terrain_mesh_instance.mesh = terrain_meshes["1.1"]

	_build_rain_fx()


func _ensure_map_built(map_id: String) -> void:
	if not terrain_meshes.has(map_id):
		terrain_meshes[map_id] = _generate_terrain_mesh(map_id)

	if decor_by_map.has(map_id):
		return

	var container := Node3D.new()
	container.name = "Decor_" + map_id.replace(".", "_")
	container.visible = (map_id == active_map)
	decor_root.add_child(container)
	decor_by_map[map_id] = container

	var prev_map := active_map
	active_map = map_id
	_decor_scale = WORLD_SCALE
	match map_id:
		"1.1":
			decor_1_1 = container
			_build_map_1_1_decor(container)
			_decor_scale = 1.0
			_build_menu_war_camp(container)
		"1.2":
			decor_1_2 = container
			_build_map_1_2_decor(container)
		"1.3":
			decor_1_3 = container
			_build_map_1_3_decor(container)
		"2.1":
			decor_2_1 = container
			_build_map_2_1_decor(container)
		"2.2":
			decor_2_2 = container
			_build_map_2_2_decor(container)
		"2.3":
			decor_2_3 = container
			_build_map_2_3_decor(container)
		"3.1":
			decor_3_1 = container
			_build_map_3_1_decor(container)
	_decor_scale = 1.0
	active_map = prev_map

	if is_greybox:
		_apply_greybox_recursive(container, true)


func set_active_map(map_id: String) -> void:
	active_map = map_id if VALID_MAPS.has(map_id) else "1.1"
	_ensure_map_built(active_map)

	if terrain_mesh_instance and terrain_meshes.has(active_map):
		terrain_mesh_instance.mesh = terrain_meshes[active_map]
	if water_mesh_instance:
		water_mesh_instance.visible = (active_map == "1.1") and not is_greybox
	if river_2_3_mesh:
		river_2_3_mesh.visible = (active_map == "2.3") and not is_greybox
	if coastal_stream_mesh:
		coastal_stream_mesh.visible = (active_map == "3.1") and not is_greybox

	for mid: String in decor_by_map.keys():
		var dnode: Node3D = decor_by_map[mid] as Node3D
		if dnode != null:
			dnode.visible = (mid == active_map)

	if rain_mm:
		rain_mm.visible = (active_map in ["1.2", "2.2"])


func _process(delta: float) -> void:
	env_anim_time += delta
	if rain_mm and rain_mm.visible:
		_step_rain(delta)

	for i in range(animated_flags.size()):
		var f: Node3D = animated_flags[i]
		if is_instance_valid(f) and f.is_visible_in_tree():
			f.rotation.y = sin(env_anim_time * 3.1 + float(i) * 1.4) * 0.14
			f.rotation.z = sin(env_anim_time * 2.2 + float(i) * 0.9) * 0.045

	for tf in torch_flames:
		var fl_node: Node3D = tf["node"] as Node3D
		if is_instance_valid(fl_node) and fl_node.is_visible_in_tree():
			var ph: float = float(tf["phase"])
			var sc := 1.0 + sin(env_anim_time * 12.0 + ph) * 0.16 + cos(env_anim_time * 17.5 + ph) * 0.08
			fl_node.scale = Vector3(1.0, sc, 1.0)
		var l_node: OmniLight3D = tf.get("light", null) as OmniLight3D
		if l_node != null and is_instance_valid(l_node) and l_node.is_visible_in_tree():
			var ph2: float = float(tf["phase"])
			l_node.light_energy = 1.9 + sin(env_anim_time * 11.0 + ph2) * 0.35

	if active_map == "1.1":
		if campfire_flame_a and is_instance_valid(campfire_flame_a):
			var pulse := 1.0 + sin(env_anim_time * 11.5) * 0.14 + cos(env_anim_time * 17.0) * 0.08
			campfire_flame_a.scale = Vector3(1.0, pulse, 1.0)
		if campfire_flame_b and is_instance_valid(campfire_flame_b):
			var pulse_b := 1.0 + cos(env_anim_time * 13.0) * 0.18
			campfire_flame_b.scale = Vector3(0.95, pulse_b, 0.95)
		if campfire_light and is_instance_valid(campfire_light):
			campfire_light.light_energy = 2.6 + sin(env_anim_time * 10.0) * 0.35 + cos(env_anim_time * 16.5) * 0.20

		for emb in ember_nodes:
			var node: MeshInstance3D = emb["node"] as MeshInstance3D
			if is_instance_valid(node):
				var phase: float = float(emb["phase"])
				var cyc := fmod(env_anim_time * float(emb["speed"]) + phase, 1.0)
				var base_p: Vector3 = emb["base"]
				node.position = base_p + Vector3(
					sin(env_anim_time * 2.4 + phase * 6.0) * 0.32 + cyc * 0.55,
					cyc * 2.6,
					cos(env_anim_time * 2.0 + phase * 4.0) * 0.25
				)
				var s := (1.0 - cyc) * 1.15
				node.scale = Vector3.ONE * maxf(0.05, s)


func _generate_terrain_mesh(map_id: String) -> ArrayMesh:
	var prev_map := active_map
	active_map = map_id
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var step := (MAP_HALF_SIZE * 2.0) / float(GRID_RES)
	var heights: Array[float] = []
	heights.resize((GRID_RES + 1) * (GRID_RES + 1))

	for iz in range(GRID_RES + 1):
		var z := -MAP_HALF_SIZE + float(iz) * step
		for ix in range(GRID_RES + 1):
			var x := -MAP_HALF_SIZE + float(ix) * step
			heights[iz * (GRID_RES + 1) + ix] = get_height(x, z)

	for iz in range(GRID_RES):
		for ix in range(GRID_RES):
			var x0 := -MAP_HALF_SIZE + float(ix) * step
			var x1 := x0 + step
			var z0 := -MAP_HALF_SIZE + float(iz) * step
			var z1 := z0 + step

			var p00 := Vector3(x0, heights[iz * (GRID_RES + 1) + ix], z0)
			var p10 := Vector3(x1, heights[iz * (GRID_RES + 1) + ix + 1], z0)
			var p01 := Vector3(x0, heights[(iz + 1) * (GRID_RES + 1) + ix], z1)
			var p11 := Vector3(x1, heights[(iz + 1) * (GRID_RES + 1) + ix + 1], z1)

			_add_tri(st, p00, p10, p11)
			_add_tri(st, p00, p11, p01)

	st.generate_normals()
	var mesh := st.commit()
	active_map = prev_map
	return mesh


func _add_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for p: Vector3 in [a, b, c]:
		st.set_color(_sample_vertex_color(p))
		st.add_vertex(p)


func _sample_vertex_color(wp: Vector3) -> Color:
	var p := Vector3(wp.x / WORLD_SCALE, wp.y, wp.z / WORLD_SCALE)
	match active_map:
		"1.2":
			var barro_trilha := Color(0.36, 0.24, 0.16)
			var lama_funda := Color(0.16, 0.12, 0.09)
			var mata_musgo := Color(0.16, 0.28, 0.14)
			var mata_escura := Color(0.11, 0.20, 0.10)
			var clareira := Color(0.30, 0.27, 0.17)
			var tx := sin(p.z * 0.085) * 6.5
			var d_t := absf(p.x - tx)
			var t_road := clampf(1.0 - d_t / 10.5, 0.0, 1.0)
			var n2 := 0.5 + 0.5 * sin(p.x * 0.22 + cos(p.z * 0.19) * 1.4)
			var col2 := mata_escura.lerp(mata_musgo, n2)
			col2 = col2.lerp(barro_trilha, t_road * 0.92)
			if is_in_mud(wp.x, wp.z):
				col2 = col2.lerp(lama_funda, 0.85)
			elif Vector2(p.x + 24.0, p.z + 4.0).length() < 6.8 or Vector2(p.x - 24.0, p.z + 14.0).length() < 6.8 or Vector2(p.x, p.z + 28.0).length() < 9.5:
				col2 = col2.lerp(clareira, 0.65)
			return col2

		"1.3":
			# Colina Vermelha: barro carmesim, rampa ocre de assalto, escarpas terracota
			var foot_grass := Color(0.44, 0.40, 0.22)
			var red_clay := Color(0.68, 0.26, 0.15)
			var ochre_ramp := Color(0.74, 0.46, 0.24)
			var cliff_rock := Color(0.42, 0.18, 0.13)
			var crest_stone := Color(0.56, 0.30, 0.20)
			var n3 := 0.5 + 0.5 * sin(p.x * 0.19 + cos(p.z * 0.16) * 1.4)
			var h_t := clampf((p.y - 0.5) / 6.2, 0.0, 1.0)
			var col3 := foot_grass.lerp(red_clay, clampf(h_t * 1.25 + 0.15, 0.0, 1.0))
			var ramp_cx := sin(p.z * 0.10) * 4.5
			var ramp_t := clampf(1.0 - absf(p.x - ramp_cx) / 11.0, 0.0, 1.0)
			col3 = col3.lerp(ochre_ramp, ramp_t * 0.58)
			if p.z < -23.0 and absf(p.x) < 22.0:
				col3 = col3.lerp(crest_stone, 0.45 * n3)
			if absf(p.x) > 33.0:
				col3 = col3.lerp(cliff_rock, clampf((absf(p.x) - 33.0) / 10.0, 0.0, 0.85))
			return col3

		"2.1":
			# Desfiladeiro da Neblina: ardosia escura, musgo frio, estrada de cascalho
			var slate_dark := Color(0.22, 0.24, 0.28)
			var slate_light := Color(0.36, 0.39, 0.42)
			var moss_cold := Color(0.20, 0.30, 0.22)
			var gravel_road := Color(0.32, 0.31, 0.29)
			var n4 := 0.5 + 0.5 * sin(p.x * 0.24 + cos(p.z * 0.20) * 1.6)
			var col4 := slate_dark.lerp(slate_light, n4 * 0.65)
			if absf(p.x) < 12.0:
				col4 = col4.lerp(gravel_road, clampf(1.0 - absf(p.x) / 12.0, 0.0, 0.72))
			elif absf(p.x) > 17.5:
				col4 = col4.lerp(moss_cold, (1.0 - n4) * 0.48)
			return col4

		"2.2":
			# Cerco da Onca na Mata: floresta esmeralda profunda, 3 trilhas, atoleiros e clareiras
			var jungle_dark := Color(0.08, 0.18, 0.10)
			var jungle_moss := Color(0.14, 0.28, 0.14)
			var trail_mud := Color(0.30, 0.21, 0.14)
			var deep_bog := Color(0.13, 0.10, 0.08)
			var camp_dirt := Color(0.34, 0.26, 0.17)
			var n5 := 0.5 + 0.5 * sin(p.x * 0.21 + cos(p.z * 0.23) * 1.5)
			var col5 := jungle_dark.lerp(jungle_moss, n5)
			var d_tr := _get_map_2_2_trail_dist(p.x, p.z)
			col5 = col5.lerp(trail_mud, clampf(1.0 - d_tr / 5.8, 0.0, 0.88))
			if is_in_mud(wp.x, wp.z):
				col5 = col5.lerp(deep_bog, 0.86)
			elif Vector2(p.x + 22.0, p.z + 6.0).length() < 7.5 or Vector2(p.x - 22.0, p.z + 8.0).length() < 7.5 or Vector2(p.x, p.z + 25.0).length() < 8.5:
				col5 = col5.lerp(camp_dirt, 0.70)
			return col5

		"2.3":
			# Travessia do Rio Dourado: margens verde-ouro, lama turva no leito, 2 vaus de pedra clara e cais norte
			var bank_grass := Color(0.24, 0.44, 0.28)
			var sand_gold := Color(0.66, 0.56, 0.34)
			var river_mud := Color(0.18, 0.22, 0.20)
			var stone_ford := Color(0.68, 0.65, 0.54)
			var dock_stone := Color(0.46, 0.45, 0.42)
			var n23 := 0.5 + 0.5 * sin(p.x * 0.16 + cos(p.z * 0.14) * 1.4)
			var col23 := bank_grass.lerp(sand_gold, n23 * 0.42)
			var rz23 := sin(p.x * 0.055) * 3.8 - 1.5
			var dr23 := absf(p.z - rz23)
			if dr23 < 11.5:
				col23 = col23.lerp(sand_gold, clampf(1.0 - dr23 / 11.5, 0.0, 0.62))
			if dr23 < 9.6:
				if absf(p.x + 17.0) < 5.6 or absf(p.x - 17.0) < 5.6:
					col23 = col23.lerp(stone_ford, 0.86)
				else:
					col23 = col23.lerp(river_mud, 0.88)
			if p.z < -17.5 and absf(p.x) < 28.0:
				col23 = col23.lerp(dock_stone, clampf((-p.z - 17.5) / 6.5, 0.0, 0.74))
			return col23

		"3.1":
			# Batalha da Coroa de Ferro: planicie costeira, lajes da Cidadela, riacho arenoso
			var coastal_grass := Color(0.32, 0.42, 0.24)
			var dry_field := Color(0.46, 0.42, 0.28)
			var war_road := Color(0.48, 0.42, 0.34)
			var citadel_stone := Color(0.36, 0.35, 0.39)
			var wet_sand := Color(0.34, 0.30, 0.24)
			var headland := Color(0.28, 0.27, 0.30)
			var n6 := 0.5 + 0.5 * sin(p.x * 0.15 + cos(p.z * 0.14) * 1.4)
			var col6 := coastal_grass.lerp(dry_field, n6 * 0.55)
			if absf(p.x) < 10.0 and p.z > -30.0:
				col6 = col6.lerp(war_road, clampf(1.0 - absf(p.x) / 10.0, 0.0, 0.65))
			if p.z < -23.0 and absf(p.x) < 34.0:
				col6 = col6.lerp(citadel_stone, clampf((-p.z - 23.0) / 6.0, 0.0, 0.88))
			if p.x > 26.0 and p.x < 43.0:
				col6 = col6.lerp(wet_sand, clampf(1.0 - absf(p.x - 34.5) / 8.5, 0.0, 0.85))
			if p.x < -36.0 or p.x > 44.0:
				col6 = col6.lerp(headland, 0.72)
			return col6

		_:
			# "1.1": Vau Seco
			var terra_roxa := Color(0.46, 0.30, 0.22)
			var capim_seco := Color(0.42, 0.44, 0.24)
			var barro_vermelho := Color(0.64, 0.31, 0.18)
			var lama_escura := Color(0.24, 0.19, 0.14)
			var pedra_vau := Color(0.62, 0.56, 0.44)
			var rocha := Color(0.32, 0.28, 0.25)

			var n := 0.5 + 0.5 * sin(p.x * 0.18 + cos(p.z * 0.15) * 1.5)
			var north_t := clampf((-p.z + 8.0) / 28.0, 0.0, 1.0)
			var col := terra_roxa.lerp(barro_vermelho, north_t)
			col = col.lerp(capim_seco, n * (0.45 - north_t * 0.22))

			var rz := sin(p.x * 0.065) * 4.5 - 2.0
			var dist_river := absf(p.z - rz)
			if dist_river < 8.5:
				var t_r := clampf(1.0 - dist_river / 8.5, 0.0, 1.0)
				if is_in_mud(wp.x, wp.z):
					col = col.lerp(lama_escura, t_r * 0.88)
				else:
					col = col.lerp(pedra_vau, t_r * 0.85)

			if absf(p.x) > 40.0 or p.z < -42.0:
				col = col.lerp(rocha, 0.55)

			return col


func _build_shallow_water() -> void:
	water_mesh_instance = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(MAP_HALF_SIZE * 1.9, 17.0 * WORLD_SCALE)
	water_mesh_instance.mesh = plane
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.24, 0.34, 0.36, 0.55)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.22
	wmat.metallic = 0.12
	water_mesh_instance.material_override = wmat
	water_mesh_instance.position = Vector3(0.0, -0.78, -2.0 * WORLD_SCALE)
	water_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water_mesh_instance)


func _build_river_2_3_water() -> void:
	river_2_3_mesh = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(MAP_HALF_SIZE * 2.0, 21.0 * WORLD_SCALE)
	river_2_3_mesh.mesh = plane
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.14, 0.58, 0.62, 0.66)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.16
	wmat.metallic = 0.22
	river_2_3_mesh.material_override = wmat
	river_2_3_mesh.position = Vector3(0.0, -0.60, -1.5 * WORLD_SCALE)
	river_2_3_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	river_2_3_mesh.visible = false
	add_child(river_2_3_mesh)


func _build_coastal_stream_water() -> void:
	coastal_stream_mesh = MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(14.5 * WORLD_SCALE, 62.0 * WORLD_SCALE)
	coastal_stream_mesh.mesh = plane
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.16, 0.34, 0.44, 0.62)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wmat.roughness = 0.18
	wmat.metallic = 0.16
	coastal_stream_mesh.material_override = wmat
	coastal_stream_mesh.position = Vector3(34.5 * WORLD_SCALE, -0.45, 5.0 * WORLD_SCALE)
	coastal_stream_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	coastal_stream_mesh.visible = false
	add_child(coastal_stream_mesh)


# ==============================================================================
# HELPERS DE INSTANCIACAO GLB + FALLBACK PROCEDURAL LIMPO
# ==============================================================================

func _decor_pt(pos2: Vector2) -> Vector2:
	return pos2 * _decor_scale


func _place_prop(
	parent_node: Node3D,
	asset_id: String,
	pos2: Vector2,
	yaw_deg := 0.0,
	extra_scale := 1.0,
	y_bias := 0.0,
	tint_primary: Variant = null,
	tint_accent: Variant = null,
	tint_strength := 0.32
) -> Node3D:
	var wp := _decor_pt(pos2)
	var inst: Node3D = AssetCatalog.instantiate(asset_id, extra_scale)
	if inst == null:
		return null
	inst.position = Vector3(wp.x, get_height(wp.x, wp.y) + y_bias, wp.y)
	inst.rotation_degrees.y = yaw_deg
	if tint_primary is Color and tint_accent is Color:
		AssetCatalog.apply_heraldic_tint(inst, tint_primary as Color, tint_accent as Color, tint_strength)
	parent_node.add_child(inst)
	return inst


func _place_tree(parent_node: Node3D, asset_id: String, pos2: Vector2, yaw_deg: float, extra_scale: float, fallback_leaf: StandardMaterial3D) -> void:
	if _place_prop(parent_node, asset_id, pos2, yaw_deg, extra_scale) != null:
		return
	var wp := _decor_pt(pos2)
	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var tr := Node3D.new()
	tr.position = Vector3(wp.x, get_height(wp.x, wp.y), wp.y)
	var trunk := MeshInstance3D.new()
	var tcyl := CylinderMesh.new()
	tcyl.top_radius = 0.22 * extra_scale
	tcyl.bottom_radius = 0.34 * extra_scale
	tcyl.height = 3.8 * extra_scale
	trunk.mesh = tcyl
	trunk.material_override = wood_mat
	trunk.position.y = tcyl.height * 0.5
	tr.add_child(trunk)
	var crown := MeshInstance3D.new()
	var csph := SphereMesh.new()
	csph.radius = 2.1 * extra_scale
	csph.height = 2.8 * extra_scale
	crown.mesh = csph
	crown.material_override = fallback_leaf
	crown.position.y = tcyl.height + 0.5
	tr.add_child(crown)
	parent_node.add_child(tr)


func _place_rock(parent_node: Node3D, pos2: Vector2, yaw_deg: float, extra_scale: float, small := false, fallback_mat: StandardMaterial3D = null) -> void:
	var aid := "prop_rock_small" if small else "prop_rock"
	if _place_prop(parent_node, aid, pos2, yaw_deg, extra_scale, -0.08) != null:
		return
	var wp := _decor_pt(pos2)
	var rmat := fallback_mat if fallback_mat != null else VisualFactory.get_mat("vau_rock", Color(0.38, 0.32, 0.27), 0.95)
	var rock := MeshInstance3D.new()
	var b := BoxMesh.new()
	var s := (1.4 if small else 2.5) * extra_scale
	b.size = Vector3(s * 1.25, s * 0.72, s)
	rock.mesh = b
	rock.material_override = rmat
	rock.position = Vector3(wp.x, get_height(wp.x, wp.y) + s * 0.22, wp.y)
	rock.rotation_degrees.y = yaw_deg
	parent_node.add_child(rock)


func _place_medic_tent(parent_node: Node3D, pos2: Vector2, yaw_deg := 0.0) -> void:
	var wp := _decor_pt(pos2)
	var red_flag := VisualFactory.get_mat("flag_sertao", Color(0.76, 0.19, 0.14), 0.6)
	var medic_cloth := VisualFactory.get_mat("medic_cloth", Color(0.90, 0.86, 0.78), 0.88)
	var holder := Node3D.new()
	holder.position = Vector3(wp.x, get_height(wp.x, wp.y), wp.y)
	holder.rotation_degrees.y = yaw_deg
	parent_node.add_child(holder)

	var tent_glb: Node3D = AssetCatalog.instantiate("prop_tent", 1.12)
	if tent_glb != null:
		AssetCatalog.apply_heraldic_tint(tent_glb, Color(0.92, 0.89, 0.82), Color(0.84, 0.20, 0.16), 0.45)
		holder.add_child(tent_glb)
	else:
		var t_cone := MeshInstance3D.new()
		var tc := CylinderMesh.new()
		tc.top_radius = 0.3
		tc.bottom_radius = 2.6
		tc.height = 3.1
		tc.radial_segments = 6
		t_cone.mesh = tc
		t_cone.material_override = medic_cloth
		t_cone.position.y = 1.55
		holder.add_child(t_cone)

	# Cruz vermelha de leitura rapida do posto medico
	var cross_h := MeshInstance3D.new()
	var ch := BoxMesh.new()
	ch.size = Vector3(1.05, 0.24, 0.14)
	cross_h.mesh = ch
	cross_h.material_override = red_flag
	cross_h.position = Vector3(0.0, 2.35, -1.75)
	holder.add_child(cross_h)

	var cross_v := MeshInstance3D.new()
	var cv := BoxMesh.new()
	cv.size = Vector3(0.24, 1.05, 0.14)
	cross_v.mesh = cv
	cross_v.material_override = red_flag
	cross_v.position = Vector3(0.0, 2.35, -1.75)
	holder.add_child(cross_v)


func _place_palisade(parent_node: Node3D, pos2: Vector2, yaw_deg: float, extra_scale := 1.0) -> void:
	if _place_prop(parent_node, "prop_palisade", pos2, yaw_deg, extra_scale) != null:
		return
	var wp := _decor_pt(pos2)
	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var holder := Node3D.new()
	holder.position = Vector3(wp.x, get_height(wp.x, wp.y), wp.y)
	holder.rotation_degrees.y = yaw_deg
	parent_node.add_child(holder)
	for sx: float in [-1.2, -0.4, 0.4, 1.2]:
		var stake := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.08
		cyl.bottom_radius = 0.16
		cyl.height = 2.1 * extra_scale
		stake.mesh = cyl
		stake.material_override = wood_mat
		stake.position = Vector3(sx, 0.9, 0.0)
		stake.rotation_degrees.x = 18.0
		holder.add_child(stake)


func _place_fort_piece(parent_node: Node3D, asset_id: String, pos2: Vector2, yaw_deg: float, extra_scale := 1.0) -> void:
	if _place_prop(parent_node, asset_id, pos2, yaw_deg, extra_scale) != null:
		return
	var wp := _decor_pt(pos2)
	var stone_mat := VisualFactory.get_mat("fort_stone_fb", Color(0.36, 0.36, 0.40), 0.92)
	var b := MeshInstance3D.new()
	var bm := BoxMesh.new()
	if asset_id == "prop_fort_tower":
		bm.size = Vector3(4.2, 8.8, 4.2) * extra_scale
	elif asset_id == "prop_fort_gate":
		bm.size = Vector3(7.5, 6.2, 3.2) * extra_scale
	else:
		bm.size = Vector3(6.2, 4.8, 2.2) * extra_scale
	b.mesh = bm
	b.material_override = stone_mat
	b.position = Vector3(wp.x, get_height(wp.x, wp.y) + bm.size.y * 0.5, wp.y)
	b.rotation_degrees.y = yaw_deg
	parent_node.add_child(b)


func _place_torch(parent_node: Node3D, pos2: Vector2, add_light := false) -> void:
	var wp := _decor_pt(pos2)
	var holder := Node3D.new()
	holder.position = Vector3(wp.x, get_height(wp.x, wp.y), wp.y)
	parent_node.add_child(holder)

	var torch_glb: Node3D = AssetCatalog.instantiate("prop_torch", 1.15)
	if torch_glb != null:
		holder.add_child(torch_glb)
	else:
		var post := MeshInstance3D.new()
		var pc := CylinderMesh.new()
		pc.top_radius = 0.07
		pc.bottom_radius = 0.10
		pc.height = 1.9
		post.mesh = pc
		post.material_override = VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
		post.position.y = 0.95
		holder.add_child(post)

	var flame := MeshInstance3D.new()
	var fc := CylinderMesh.new()
	fc.top_radius = 0.02
	fc.bottom_radius = 0.18
	fc.height = 0.48
	fc.radial_segments = 6
	flame.mesh = fc
	flame.material_override = VisualFactory.get_mat("campfire_flame_a", Color(1.0, 0.56, 0.14), 0.2, 0.0, 3.2)
	flame.position.y = 1.98
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	holder.add_child(flame)

	var light: OmniLight3D = null
	if add_light:
		light = OmniLight3D.new()
		light.light_color = Color(1.0, 0.62, 0.24)
		light.light_energy = 1.9
		light.omni_range = 10.5
		light.position.y = 2.25
		holder.add_child(light)

	torch_flames.append({
		"node": flame,
		"light": light,
		"phase": randf_range(0.0, TAU),
	})


func _spawn_banner(
	pos2: Vector2,
	faction_id: String,
	parent_node: Node3D,
	yaw_deg := 0.0,
	extra_scale := 1.0
) -> void:
	var cap: Dictionary = StoryData.get_capitania(faction_id)
	var primary: Color = cap.get("color", Color(0.14, 0.38, 0.78))
	var accent: Color = cap.get("accent", Color(0.94, 0.76, 0.22))
	var is_ally := (faction_id == "coroa_planalto")
	var asset_id := "prop_banner" if is_ally else "prop_banner_enemy"

	var glb: Node3D = _place_prop(parent_node, asset_id, pos2, yaw_deg, extra_scale, 0.0, primary, accent, 0.42)
	if glb != null:
		animated_flags.append(glb)
		return

	# Fallback procedural
	var wp := _decor_pt(pos2)
	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var cloth_mat := VisualFactory.get_mat("flag_" + faction_id, primary, 0.6)
	var trim_mat := VisualFactory.get_mat("trim_" + faction_id, accent, 0.4, 0.4)
	var h := Node3D.new()
	h.position = Vector3(wp.x, get_height(wp.x, wp.y), wp.y)
	h.scale = Vector3.ONE * extra_scale
	var pole := MeshInstance3D.new()
	var pc := CylinderMesh.new()
	pc.top_radius = 0.08
	pc.bottom_radius = 0.11
	pc.height = 6.0
	pole.mesh = pc
	pole.material_override = wood_mat
	pole.position.y = 3.0
	h.add_child(pole)

	var flag := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(1.8, 2.5, 0.08)
	flag.mesh = fb
	flag.material_override = cloth_mat
	flag.position = Vector3(0.95, 4.5, 0.0)
	h.add_child(flag)
	animated_flags.append(flag)

	var crest := MeshInstance3D.new()
	var cb := BoxMesh.new()
	cb.size = Vector3(0.55, 0.55, 0.12)
	crest.mesh = cb
	crest.material_override = trim_mat
	crest.rotation_degrees.z = 45.0
	flag.add_child(crest)
	parent_node.add_child(h)


func _build_distant_mesas(parent_node: Node3D, col: Color) -> void:
	var mesa_mat := VisualFactory.get_mat("mesa_" + col.to_html(false), col, 0.96)
	for i in range(14):
		var ang := (float(i) / 14.0) * TAU
		var dist := (90.0 + float(i % 3) * 10.0) * WORLD_SCALE
		var m := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = (12.0 + float(i % 3) * 4.0) * WORLD_SCALE
		cyl.bottom_radius = (22.0 + float(i % 4) * 5.0) * WORLD_SCALE
		cyl.height = 20.0 + float((i * 5) % 16)
		cyl.radial_segments = 6
		m.mesh = cyl
		m.material_override = mesa_mat
		m.position = Vector3(cos(ang) * dist, cyl.height * 0.35 - 2.0, sin(ang) * dist)
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent_node.add_child(m)


# ==============================================================================
# MAPA 1.1: O CHOQUE DO VAU SECO (+ ACAMPAMENTO DE MENU)
# ==============================================================================

func _build_map_1_1_decor(parent_node: Node3D) -> void:
	var foliage_mat := VisualFactory.get_mat("cerrado_leaf", Color(0.24, 0.38, 0.18), 0.9)

	# Pedras demarcando os vaus firmes e a chapada
	var stones: Array[Vector2] = [
		Vector2(-7.8, -1.5), Vector2(7.8, -2.4), Vector2(-7.5, -5.5), Vector2(7.5, 2.2),
		Vector2(-27.8, -5.0), Vector2(-16.2, -5.5), Vector2(18.0, -22.0), Vector2(24.0, -25.0),
		Vector2(-32.0, 14.0), Vector2(33.0, 10.0), Vector2(-34.0, -24.0), Vector2(34.0, -18.0),
	]
	for idx in range(stones.size()):
		var sp: Vector2 = stones[idx]
		var is_sm := (idx < 6)
		_place_rock(parent_node, sp, float(idx * 43 % 180), 0.95 + float(idx % 3) * 0.25, is_sm)

	# Palicadas defensivas do Sertao na margem norte
	for sx: float in [-11.5, 10.5, 17.5]:
		var sz := -18.5 if sx < 13.0 else -22.5
		_place_palisade(parent_node, Vector2(sx, sz), 10.0 if sx < 0.0 else -12.0, 0.92)

	# Tenda do Medico da Companhia (Margem Sul-Oeste)
	_place_medic_tent(parent_node, Vector2(-16.5, 20.5), 14.0)

	# Arvores de cerrado e outono nas margens
	var trees: Array[Vector2] = [
		Vector2(-26.0, 20.0), Vector2(-19.0, 28.0), Vector2(22.0, 22.0), Vector2(30.0, 16.0),
		Vector2(-29.0, -18.0), Vector2(28.0, -28.0), Vector2(-18.0, -32.0), Vector2(-36.0, 4.0),
		Vector2(36.0, -6.0),
	]
	for ti in range(trees.size()):
		var tid := "prop_tree_cerrado" if (ti % 2 == 0) else "prop_tree_autumn"
		_place_tree(parent_node, tid, trees[ti], float(ti * 57 % 360), 0.92 + float(ti % 3) * 0.14, foliage_mat)

	# Estandartes da Coroa (Sul) e Liga do Sertao Vermelho (Norte)
	for bx: float in [-14.0, 14.0]:
		_spawn_banner(Vector2(bx, 31.0), "coroa_planalto", parent_node, 0.0, 1.0)
		_spawn_banner(Vector2(bx, -31.0), "sertao_vermelho", parent_node, 180.0, 1.0)

	_build_distant_mesas(parent_node, Color(0.46, 0.29, 0.21))


func _build_menu_war_camp(parent_node: Node3D) -> void:
	var camp := Node3D.new()
	camp.name = "WarCampShowcase"
	parent_node.add_child(camp)

	var wood_mat := VisualFactory.get_mat("vau_wood", Color(0.38, 0.24, 0.14), 0.88)
	var dark_wood := VisualFactory.get_mat("camp_dark_wood", Color(0.24, 0.15, 0.09), 0.92)
	var rock_mat := VisualFactory.get_mat("vau_rock", Color(0.38, 0.32, 0.27), 0.95)
	var gold_trim := VisualFactory.get_mat("flag_gold", Color(0.94, 0.76, 0.22), 0.4, 0.4)
	var tent_cloth := VisualFactory.get_mat("camp_tent_blue", Color(0.16, 0.26, 0.46), 0.85)
	var steel_mat := VisualFactory.get_mat("steel", Color(0.84, 0.87, 0.92), 0.22, 0.88)

	# Fogueira acesa a direita do heroi (heroi fica em 12.0, 26.0)
	var fire_pos := Vector3(14.3, get_height(14.3, 24.4), 24.4)
	var fire_root := Node3D.new()
	fire_root.position = fire_pos
	camp.add_child(fire_root)

	var campfire_glb: Node3D = AssetCatalog.instantiate("prop_campfire", 1.15)
	if campfire_glb != null:
		fire_root.add_child(campfire_glb)
	else:
		for i in range(8):
			var ang := float(i) * TAU / 8.0
			var st := MeshInstance3D.new()
			var sb := BoxMesh.new()
			sb.size = Vector3(0.32, 0.20, 0.28)
			st.mesh = sb
			st.material_override = rock_mat
			st.position = Vector3(cos(ang) * 0.62, 0.08, sin(ang) * 0.62)
			st.rotation.y = ang
			fire_root.add_child(st)

		for j in range(3):
			var log_m := MeshInstance3D.new()
			var lc := CylinderMesh.new()
			lc.top_radius = 0.07
			lc.bottom_radius = 0.09
			lc.height = 1.05
			log_m.mesh = lc
			log_m.material_override = dark_wood
			log_m.position = Vector3(0.0, 0.14, 0.0)
			log_m.rotation_degrees = Vector3(74.0, float(j) * 60.0, 0.0)
			fire_root.add_child(log_m)

	var flame_mat_a := VisualFactory.get_mat("campfire_flame_a", Color(1.0, 0.56, 0.14), 0.2, 0.0, 3.0)
	var flame_mat_b := VisualFactory.get_mat("campfire_flame_b", Color(1.0, 0.86, 0.30), 0.2, 0.0, 3.4)

	campfire_flame_a = MeshInstance3D.new()
	var fc1 := CylinderMesh.new()
	fc1.top_radius = 0.03
	fc1.bottom_radius = 0.34
	fc1.height = 0.92
	fc1.radial_segments = 6
	campfire_flame_a.mesh = fc1
	campfire_flame_a.material_override = flame_mat_a
	campfire_flame_a.position = Vector3(0.0, 0.48, 0.0)
	campfire_flame_a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire_root.add_child(campfire_flame_a)

	campfire_flame_b = MeshInstance3D.new()
	var fc2 := CylinderMesh.new()
	fc2.top_radius = 0.02
	fc2.bottom_radius = 0.20
	fc2.height = 0.66
	fc2.radial_segments = 5
	campfire_flame_b.mesh = fc2
	campfire_flame_b.material_override = flame_mat_b
	campfire_flame_b.position = Vector3(0.05, 0.38, -0.04)
	campfire_flame_b.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fire_root.add_child(campfire_flame_b)

	campfire_light = OmniLight3D.new()
	campfire_light.light_color = Color(1.0, 0.64, 0.26)
	campfire_light.light_energy = 2.6
	campfire_light.omni_range = 13.0
	campfire_light.position = Vector3(0.0, 1.35, 0.0)
	fire_root.add_child(campfire_light)

	var ember_mat := VisualFactory.get_mat("campfire_ember", Color(1.0, 0.78, 0.28), 0.1, 0.0, 3.8)
	for k in range(10):
		var em := MeshInstance3D.new()
		var eb := BoxMesh.new()
		eb.size = Vector3(0.06, 0.06, 0.06)
		em.mesh = eb
		em.material_override = ember_mat
		em.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fire_root.add_child(em)
		ember_nodes.append({
			"node": em,
			"base": Vector3(randf_range(-0.22, 0.22), 0.35, randf_range(-0.22, 0.22)),
			"phase": float(k) / 10.0,
			"speed": 0.42 + float(k % 3) * 0.11,
		})

	# Suporte de armas do Arsenal (9.8, 25.0) usando GLB com fallback
	if _place_prop(camp, "prop_weapon_rack", Vector2(9.8, 25.0), 24.0, 1.05) == null:
		var rack := Node3D.new()
		rack.position = Vector3(9.8, get_height(9.8, 25.0), 25.0)
		rack.rotation_degrees.y = 24.0
		camp.add_child(rack)
		for rx: float in [-0.75, 0.75]:
			var post := MeshInstance3D.new()
			var pb := BoxMesh.new()
			pb.size = Vector3(0.12, 1.45, 0.12)
			post.mesh = pb
			post.material_override = wood_mat
			post.position = Vector3(rx, 0.72, 0.0)
			rack.add_child(post)
		for spx: float in [-0.42, 0.0, 0.42]:
			var sp := MeshInstance3D.new()
			var sc := CylinderMesh.new()
			sc.top_radius = 0.03
			sc.bottom_radius = 0.035
			sc.height = 2.1
			sp.mesh = sc
			sp.material_override = dark_wood
			sp.position = Vector3(spx, 1.05, 0.14)
			sp.rotation_degrees.x = -12.0
			rack.add_child(sp)
			var tip := MeshInstance3D.new()
			var tb := BoxMesh.new()
			tb.size = Vector3(0.08, 0.32, 0.06)
			tip.mesh = tb
			tip.material_override = steel_mat
			tip.position = Vector3(0.0, 1.12, 0.0)
			sp.add_child(tip)

	# Barris e caixotes de suprimentos no acampamento
	_place_prop(camp, "prop_barrel", Vector2(11.3, 23.8), 15.0, 1.0)
	_place_prop(camp, "prop_crate", Vector2(16.2, 22.8), -18.0, 1.0)

	# Tenda de comando azul ao fundo direito (18.8, 20.5)
	if _place_prop(camp, "prop_tent", Vector2(18.8, 20.5), -25.0, 1.15, 0.0, Color(0.16, 0.36, 0.76), Color(0.94, 0.78, 0.24), 0.38) == null:
		var cmd_tent := Node3D.new()
		cmd_tent.position = Vector3(18.8, get_height(18.8, 20.5), 20.5)
		cmd_tent.rotation_degrees.y = -25.0
		camp.add_child(cmd_tent)
		var t_body := MeshInstance3D.new()
		var t_cyl := CylinderMesh.new()
		t_cyl.top_radius = 0.25
		t_cyl.bottom_radius = 2.65
		t_cyl.height = 3.1
		t_cyl.radial_segments = 6
		t_body.mesh = t_cyl
		t_body.material_override = tent_cloth
		t_body.position.y = 1.55
		cmd_tent.add_child(t_body)
		var t_finial := MeshInstance3D.new()
		var tf_box := BoxMesh.new()
		tf_box.size = Vector3(0.28, 0.55, 0.28)
		t_finial.mesh = tf_box
		t_finial.material_override = gold_trim
		t_finial.position.y = 3.25
		cmd_tent.add_child(t_finial)

	# Estandarte da Coroa do Planalto atras da fogueira (15.0, 21.8)
	_spawn_banner(Vector2(15.0, 21.8), "coroa_planalto", camp, -15.0, 0.92)


# ==============================================================================
# MAPA 1.2: EMBOSCADA NA TRILHA DO BARRO
# ==============================================================================

func _build_map_1_2_decor(parent_node: Node3D) -> void:
	var dark_leaf := VisualFactory.get_mat("mud_leaf_dark", Color(0.11, 0.24, 0.12), 0.90)
	var mid_leaf := VisualFactory.get_mat("mud_leaf_mid", Color(0.16, 0.32, 0.15), 0.88)
	var rock_mat := VisualFactory.get_mat("mud_rock", Color(0.26, 0.25, 0.24), 0.94)
	var cart_wood := VisualFactory.get_mat("convoy_wood", Color(0.34, 0.22, 0.12), 0.90)
	var canvas_mat := VisualFactory.get_mat("convoy_canvas", Color(0.76, 0.72, 0.62), 0.88)

	# Mata fechada densa usando arvores GLB (mata e pinheiros) respeitando estrada e 3 clareiras
	var tree_idx := 0
	for iz in range(-40, 40, 10):
		for side_raw: float in [-1.0, 1.0]:
			for layer_raw: float in [14.0, 25.5]:
				var z := float(iz) + float((tree_idx * 17) % 5) - 2.0
				var tx := sin(z * 0.085) * 6.5
				var x: float = tx + side_raw * (layer_raw + float((tree_idx * 13) % 5) - 2.0)
				tree_idx += 1
				if absf(x) > 48.0:
					continue
				if Vector2(x + 24.0, z + 4.0).length() < 7.8:
					continue
				if Vector2(x - 24.0, z + 14.0).length() < 7.8:
					continue
				if Vector2(x, z + 28.0).length() < 10.5:
					continue
				if Vector2(x + 4.5, z - 19.0).length() < 10.5:
					continue
				var aid := "prop_tree_mata" if (tree_idx % 3 != 0) else "prop_tree_pine"
				var sc := 0.95 + float(tree_idx % 4) * 0.15
				_place_tree(parent_node, aid, Vector2(x, z), float(tree_idx * 47 % 360), sc, dark_leaf if (tree_idx % 2 == 0) else mid_leaf)

	# Barricada de palicadas no bloqueio norte (z = -21)
	for bx: float in [-8.5, -4.5, 4.5, 8.5]:
		_place_palisade(parent_node, Vector2(bx, -21.0), 12.0 if bx < 0.0 else -12.0, 0.95)

	# Comboio aliado de suprimentos no sul da trilha (z = 26 e z = 32.5)
	for cz: float in [26.0, 32.5]:
		var cx := sin(cz * 0.085) * 6.5 - 2.2
		if _place_prop(parent_node, "prop_wagon", Vector2(cx, cz), 10.0, 1.05, 0.0, Color(0.18, 0.42, 0.78), Color(0.90, 0.78, 0.34), 0.30) == null:
			var wcp := _decor_pt(Vector2(cx, cz))
			var cart := Node3D.new()
			cart.position = Vector3(wcp.x, get_height(wcp.x, wcp.y), wcp.y)
			cart.rotation_degrees.y = 10.0
			var base := MeshInstance3D.new()
			var bb := BoxMesh.new()
			bb.size = Vector3(2.2, 0.75, 3.6)
			base.mesh = bb
			base.material_override = cart_wood
			base.position.y = 0.78
			cart.add_child(base)
			var hood := MeshInstance3D.new()
			var hc := CylinderMesh.new()
			hc.top_radius = 1.05
			hc.bottom_radius = 1.05
			hc.height = 3.4
			hc.radial_segments = 8
			hood.mesh = hc
			hood.material_override = canvas_mat
			hood.position.y = 1.72
			hood.rotation_degrees.x = 90.0
			cart.add_child(hood)
			parent_node.add_child(cart)

	# Tenda medica de campanha atras do comboio (Sul-Oeste)
	_place_medic_tent(parent_node, Vector2(-11.0, 29.0), 18.0)

	# Caixotes, barris e pedras molhadas nas margens da trilha
	_place_prop(parent_node, "prop_crate", Vector2(-8.2, 26.5), 14.0, 1.1)
	_place_prop(parent_node, "prop_barrel", Vector2(-7.1, 27.6), 30.0, 1.1)
	var rocks_12: Array[Vector2] = [
		Vector2(-10.0, 14.0), Vector2(11.0, 6.0), Vector2(-12.0, -9.0),
		Vector2(12.0, -16.0), Vector2(-18.0, -4.0), Vector2(18.0, -14.0),
	]
	for ri in range(rocks_12.size()):
		_place_rock(parent_node, rocks_12[ri], float(ri * 53 % 180), 0.95, ri % 2 == 0, rock_mat)

	# Estandartes da Coroa (sul) e Capitao Valerio (norte)
	_spawn_banner(Vector2(-8.0, 31.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(8.0, 31.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(-7.5, -30.0), "sertao_vermelho", parent_node, 180.0)
	_spawn_banner(Vector2(7.5, -30.0), "sertao_vermelho", parent_node, 180.0)


# ==============================================================================
# MAPA 1.3: A PASSAGEM DA COLINA VERMELHA
# ==============================================================================

func _build_map_1_3_decor(parent_node: Node3D) -> void:
	var dry_leaf := VisualFactory.get_mat("colina_leaf", Color(0.56, 0.34, 0.14), 0.90)
	var red_rock := VisualFactory.get_mat("colina_rock", Color(0.48, 0.22, 0.15), 0.94)

	# Linha defensiva de palicadas em z = -12 com brechas de assalto no centro e flancos
	for px: float in [-24.0, -18.5, -6.5, 6.5, 18.5, 24.0]:
		_place_palisade(parent_node, Vector2(px, -12.0), 0.0, 1.05)

	# Torre de vigia de pedra no cume + estandartes vermelhos da Liga em z = -30
	_place_fort_piece(parent_node, "prop_fort_tower", Vector2(-11.5, -32.0), 12.0, 1.05)
	_place_fort_piece(parent_node, "prop_fort_tower", Vector2(11.5, -32.0), -12.0, 1.05)
	_place_prop(parent_node, "prop_tent", Vector2(-18.5, -30.5), 25.0, 1.05, 0.0, Color(0.84, 0.24, 0.18), Color(0.88, 0.62, 0.24), 0.42)
	_place_prop(parent_node, "prop_tent", Vector2(18.5, -30.5), -25.0, 1.05, 0.0, Color(0.84, 0.24, 0.18), Color(0.88, 0.62, 0.24), 0.42)

	for bx: float in [-15.0, -5.5, 5.5, 15.0]:
		_spawn_banner(Vector2(bx, -30.0), "sertao_vermelho", parent_node, 180.0, 1.08)

	# Tochas no cume emoldurando o altar da Colina Vermelha
	_place_torch(parent_node, Vector2(-7.5, -28.0), true)
	_place_torch(parent_node, Vector2(7.5, -28.0), true)

	# Rochas de cerrado nas encostas e cobertura tatica na subida
	var rocks_13: Array[Vector2] = [
		Vector2(-15.0, 2.0), Vector2(14.5, -1.5), Vector2(-19.5, -16.0), Vector2(20.0, -17.5),
		Vector2(-29.0, 6.0), Vector2(29.5, 4.0), Vector2(-31.0, -22.0), Vector2(31.0, -24.0),
		Vector2(-8.0, 12.0), Vector2(10.0, 11.0), Vector2(-24.0, 18.0), Vector2(25.0, 16.0),
	]
	for ri in range(rocks_13.size()):
		_place_rock(parent_node, rocks_13[ri], float(ri * 37 % 180), 1.05 + float(ri % 3) * 0.25, ri % 3 == 0, red_rock)

	# Arvores secas de cerrado/outono nos flancos e base sul
	var trees_13: Array[Vector2] = [
		Vector2(-25.0, 24.0), Vector2(-32.0, 14.0), Vector2(24.0, 22.0), Vector2(31.0, 12.0),
		Vector2(-28.0, -6.0), Vector2(29.0, -8.0), Vector2(-26.0, -26.0), Vector2(27.0, -27.0),
		Vector2(-19.0, 32.0), Vector2(19.0, 30.0),
	]
	for ti in range(trees_13.size()):
		var aid := "prop_tree_autumn" if (ti % 2 == 0) else "prop_tree_cerrado"
		_place_tree(parent_node, aid, trees_13[ti], float(ti * 61 % 360), 0.96 + float(ti % 3) * 0.14, dry_leaf)

	# Tenda medica aliada ao sul (-14, 24) + estandartes da Coroa
	_place_medic_tent(parent_node, Vector2(-14.0, 24.0), 20.0)
	_spawn_banner(Vector2(-10.0, 29.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(10.0, 29.0), "coroa_planalto", parent_node)

	_build_distant_mesas(parent_node, Color(0.54, 0.24, 0.16))


# ==============================================================================
# MAPA 2.1: O DESFILADEIRO DA NEBLINA (SERRA NEGRA)
# ==============================================================================

func _build_map_2_1_decor(parent_node: Node3D) -> void:
	var pine_leaf := VisualFactory.get_mat("serra_pine_leaf", Color(0.14, 0.25, 0.18), 0.90)
	var slate_rock := VisualFactory.get_mat("serra_rock", Color(0.28, 0.30, 0.34), 0.94)

	# Fortaleza de pedra estrangulando o passo norte em z = -26
	_place_fort_piece(parent_node, "prop_fort_gate", Vector2(0.0, -26.5), 0.0, 1.18)
	_place_fort_piece(parent_node, "prop_fort_wall", Vector2(-8.8, -26.5), 0.0, 1.12)
	_place_fort_piece(parent_node, "prop_fort_wall", Vector2(8.8, -26.5), 0.0, 1.12)
	_place_fort_piece(parent_node, "prop_fort_tower", Vector2(-15.5, -26.5), 0.0, 1.15)
	_place_fort_piece(parent_node, "prop_fort_tower", Vector2(15.5, -26.5), 0.0, 1.15)

	# Tochas no portao da Serra Negra
	_place_torch(parent_node, Vector2(-4.8, -23.5), true)
	_place_torch(parent_node, Vector2(4.8, -23.5), true)

	# Estandartes cinza-ferro & musgo do Bastiao da Serra Negra
	for bx: float in [-12.0, -5.5, 5.5, 12.0]:
		_spawn_banner(Vector2(bx, -23.0), "serra_negra", parent_node, 180.0, 1.02)

	# Pedregulhos enormes criando cobertura tatica no vale do desfiladeiro
	var valley_boulders: Array[Vector2] = [
		Vector2(-11.5, 12.0), Vector2(11.5, 8.0), Vector2(-10.5, -2.0), Vector2(10.8, -6.5),
		Vector2(-12.2, -14.5), Vector2(12.0, -15.5), Vector2(-16.0, 20.0), Vector2(16.0, 19.0),
		Vector2(-21.0, 2.0), Vector2(21.0, -10.0), Vector2(-22.0, -18.0), Vector2(22.0, 12.0),
	]
	for bi in range(valley_boulders.size()):
		_place_rock(parent_node, valley_boulders[bi], float(bi * 49 % 180), 1.15 + float(bi % 3) * 0.30, false, slate_rock)

	# Pinheiros escuros ao longo das cristas rochosas do desfiladeiro
	var p_idx := 0
	for pz in range(-32, 34, 8):
		for side: float in [-1.0, 1.0]:
			for dist: float in [21.5, 30.0]:
				var px := side * (dist + float((p_idx * 7) % 5) - 2.0)
				var z := float(pz) + float((p_idx * 11) % 4) - 2.0
				p_idx += 1
				_place_tree(parent_node, "prop_tree_pine", Vector2(px, z), float(p_idx * 41 % 360), 1.0 + float(p_idx % 3) * 0.18, pine_leaf)

	# Tenda medica aliada ao sul (-8, 28) e estandartes da Coroa
	_place_medic_tent(parent_node, Vector2(-8.0, 28.0), 12.0)
	_spawn_banner(Vector2(-11.5, 31.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(11.5, 31.0), "coroa_planalto", parent_node)


# ==============================================================================
# MAPA 2.2: O CERCO DA ONCA NA MATA (MATA FECHADA)
# ==============================================================================

func _build_map_2_2_decor(parent_node: Node3D) -> void:
	var dark_leaf := VisualFactory.get_mat("mata22_leaf", Color(0.09, 0.22, 0.11), 0.90)
	var rock_mat := VisualFactory.get_mat("mata22_rock", Color(0.22, 0.24, 0.22), 0.94)
	var cap_mata: Dictionary = StoryData.get_capitania("mata_fechada")
	var mata_primary: Color = cap_mata.get("color", Color(0.18, 0.54, 0.30))
	var mata_accent: Color = cap_mata.get("accent", Color(0.14, 0.15, 0.16))

	# Copa densa de floresta (mata + pinheiros) cobrindo a bacia fora das 3 trilhas e 3 clareiras
	var idx := 0
	for iz in range(-36, 34, 10):
		for ix in range(-42, 43, 11):
			var x := float(ix) + float((idx * 13) % 5) - 2.0
			var z := float(iz) + float((idx * 17) % 5) - 2.0
			idx += 1
			if not is_in_woods(x * WORLD_SCALE, z * WORLD_SCALE):
				continue
			if _get_map_2_2_trail_dist(x, z) < 6.4:
				continue
			var aid := "prop_tree_mata" if (idx % 3 != 0) else "prop_tree_pine"
			_place_tree(parent_node, aid, Vector2(x, z), float(idx * 53 % 360), 0.96 + float(idx % 4) * 0.14, dark_leaf)

	# Os 3 acampamentos de emboscada da Irmandade: (-22,-6), (22,-8), (0,-25)
	var camps: Array[Vector2] = [Vector2(-22.0, -6.0), Vector2(22.0, -8.0), Vector2(0.0, -25.0)]
	for ci in range(camps.size()):
		var cp: Vector2 = camps[ci]
		_place_prop(parent_node, "prop_tent", cp + Vector2(-2.6, -2.4), 25.0, 1.0, 0.0, mata_primary, mata_accent, 0.45)
		_place_prop(parent_node, "prop_tent", cp + Vector2(2.8, -2.0), -30.0, 0.92, 0.0, mata_primary, mata_accent, 0.45)
		_place_palisade(parent_node, cp + Vector2(-3.2, 3.2), 18.0, 0.85)
		_place_palisade(parent_node, cp + Vector2(3.2, 3.2), -18.0, 0.85)
		_place_prop(parent_node, "prop_crate", cp + Vector2(-1.4, 1.2), 20.0, 1.05)
		_place_prop(parent_node, "prop_barrel", cp + Vector2(1.6, 1.0), 45.0, 1.05)
		_place_torch(parent_node, cp + Vector2(0.0, -0.5), true)
		_spawn_banner(cp + Vector2(0.0, -4.4), "mata_fechada", parent_node, 180.0, 0.95)

	# Pedras e cobertura nas bordas dos atoleiros
	for rp: Vector2 in [Vector2(-12.0, 12.0), Vector2(12.0, 6.0), Vector2(-6.0, -12.0), Vector2(8.0, -14.0)]:
		_place_rock(parent_node, rp, 35.0, 1.0, true, rock_mat)

	# Clareira aliada ao sul
	_place_medic_tent(parent_node, Vector2(-10.0, 26.0), 16.0)
	_spawn_banner(Vector2(-7.5, 30.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(7.5, 30.0), "coroa_planalto", parent_node)


# ==============================================================================
# MAPA 2.3: A TRAVESSIA DO RIO DOURADO (CONFEDERACAO DAS AGUAS)
# ==============================================================================

func _build_map_2_3_decor(parent_node: Node3D) -> void:
	var river_leaf := VisualFactory.get_mat("aguas23_leaf", Color(0.14, 0.36, 0.22), 0.88)
	var river_rock := VisualFactory.get_mat("aguas23_rock", Color(0.36, 0.38, 0.36), 0.94)
	var cap_aguas: Dictionary = StoryData.get_capitania("confederacao_aguas")
	var ag_primary: Color = cap_aguas.get("color", Color(0.16, 0.68, 0.72))
	var ag_accent: Color = cap_aguas.get("accent", Color(0.92, 0.76, 0.28))

	# Marcos de pedra e tochas guiando os 2 Vaus Firmes (Oeste x=-17 e Leste x=+17 em coords canonicas)
	for fx: float in [-17.0, 17.0]:
		var rz_f := sin(fx * 0.055) * 3.8 - 1.5
		_place_rock(parent_node, Vector2(fx - 5.2, rz_f + 7.5), 18.0, 1.05, true, river_rock)
		_place_rock(parent_node, Vector2(fx + 5.2, rz_f + 7.5), -24.0, 1.05, true, river_rock)
		_place_torch(parent_node, Vector2(fx - 4.8, rz_f - 8.2), true)
		_place_torch(parent_node, Vector2(fx + 4.8, rz_f - 8.2), false)
		_spawn_banner(Vector2(fx, rz_f - 10.5), "confederacao_aguas", parent_node, 180.0, 0.98)

	# Cais fortificado e acampamento naval de Baltazar na margem norte (z = -20..-28)
	_place_palisade(parent_node, Vector2(-10.5, -18.5), 8.0, 0.95)
	_place_palisade(parent_node, Vector2(10.5, -18.5), -8.0, 0.95)
	_place_palisade(parent_node, Vector2(-28.0, -17.0), 22.0, 0.92)
	_place_palisade(parent_node, Vector2(28.0, -17.0), -22.0, 0.92)

	_place_prop(parent_node, "prop_tent", Vector2(-7.5, -26.5), 14.0, 1.15, 0.0, ag_primary, ag_accent, 0.45)
	_place_prop(parent_node, "prop_tent", Vector2(7.5, -26.5), -14.0, 1.15, 0.0, ag_primary, ag_accent, 0.45)
	_place_prop(parent_node, "prop_tent", Vector2(0.0, -29.5), 0.0, 1.32, 0.0, ag_primary, ag_accent, 0.50)
	_place_prop(parent_node, "prop_crate", Vector2(-3.5, -24.0), 22.0, 1.1)
	_place_prop(parent_node, "prop_barrel", Vector2(3.5, -24.0), 40.0, 1.1)
	_place_torch(parent_node, Vector2(-4.5, -25.0), true)
	_place_torch(parent_node, Vector2(4.5, -25.0), true)
	for bx: float in [-22.0, -9.0, 0.0, 9.0, 22.0]:
		_spawn_banner(Vector2(bx, -26.0), "confederacao_aguas", parent_node, 180.0, 1.10)

	# Pedras ribeirinhas e arvores nas margens externas (mantendo os 2 vaus limpos)
	for rp: Vector2 in [
		Vector2(-34.0, -8.0), Vector2(-36.0, 8.0), Vector2(34.0, -8.0), Vector2(36.0, 8.0),
		Vector2(-2.5, -13.0), Vector2(2.5, -13.0), Vector2(-30.0, -24.0), Vector2(30.0, -24.0),
	]:
		_place_rock(parent_node, rp, rp.x * 5.0, 1.18, false, river_rock)

	for tp: Vector2 in [
		Vector2(-37.0, -18.0), Vector2(-39.0, 15.0), Vector2(-32.0, 26.0),
		Vector2(37.0, -18.0), Vector2(39.0, 15.0), Vector2(32.0, 26.0),
		Vector2(-28.0, 18.0), Vector2(28.0, 18.0),
	]:
		_place_tree(parent_node, "prop_tree_mata", tp, tp.x * 9.0, 1.08, river_leaf)

	# Base aliada na margem sul + tenda medica
	_place_medic_tent(parent_node, Vector2(-12.0, 26.0), 14.0)
	_spawn_banner(Vector2(-8.0, 29.0), "coroa_planalto", parent_node)
	_spawn_banner(Vector2(8.0, 29.0), "coroa_planalto", parent_node)


# ==============================================================================
# MAPA 3.1: A BATALHA DA COROA DE FERRO (IMPERIO DA COSTA ALTA)
# ==============================================================================

func _build_map_3_1_decor(parent_node: Node3D) -> void:
	var pine_leaf := VisualFactory.get_mat("costa_pine", Color(0.18, 0.30, 0.20), 0.90)
	var coast_rock := VisualFactory.get_mat("costa_rock", Color(0.32, 0.32, 0.36), 0.94)

	# GRANDE CIDADELA IMPERIAL DE PEDRA cruzando o norte em z = -29
	_place_fort_piece(parent_node, "prop_fort_gate", Vector2(0.0, -29.0), 0.0, 1.35)
	for wx: float in [-21.0, -15.0, 15.0, 21.0]:
		_place_fort_piece(parent_node, "prop_fort_wall", Vector2(wx, -29.0), 0.0, 1.22)
	# 4 torres de ameia imponentes
	for tx: float in [-26.5, -9.5, 9.5, 26.5]:
		_place_fort_piece(parent_node, "prop_fort_tower", Vector2(tx, -29.0), 0.0, 1.32)

	# Estandartes roxo-imperiais & brancos da Costa Alta nas muralhas e flancos
	for bx: float in [-22.0, -12.5, -5.5, 5.5, 12.5, 22.0]:
		_spawn_banner(Vector2(bx, -25.2), "costa_alta", parent_node, 180.0, 1.12)

	# Tochas iluminando o Portao Imperial da Fortaleza
	_place_torch(parent_node, Vector2(-5.2, -25.8), true)
	_place_torch(parent_node, Vector2(5.2, -25.8), true)
	_place_torch(parent_node, Vector2(-13.5, -25.5), false)
	_place_torch(parent_node, Vector2(13.5, -25.5), false)

	# Promontorios rochosos costeiros a oeste e ao longo do riacho leste
	var rocks_31: Array[Vector2] = [
		Vector2(-38.0, -16.0), Vector2(-40.0, -2.0), Vector2(-37.0, 14.0), Vector2(-35.0, 26.0),
		Vector2(28.0, -12.0), Vector2(41.5, -6.0), Vector2(42.0, 10.0), Vector2(29.0, 20.0),
		Vector2(-29.0, -20.0), Vector2(31.0, -22.0),
	]
	for ri in range(rocks_31.size()):
		_place_rock(parent_node, rocks_31[ri], float(ri * 41 % 180), 1.25 + float(ri % 3) * 0.28, ri % 3 == 1, coast_rock)

	# Pinheiros costeiros esparsos nos promontorios (mantendo o centro livre para carga de cavalaria!)
	for tp: Vector2 in [
		Vector2(-41.0, -8.0), Vector2(-39.0, 18.0), Vector2(-34.0, 30.0),
		Vector2(44.0, -14.0), Vector2(45.0, 4.0), Vector2(43.0, 22.0),
	]:
		_place_tree(parent_node, "prop_tree_pine", tp, tp.x * 7.0, 1.08, pine_leaf)

	# Acampamento avancado aliado ao sul (tendas azul-cobalto, tenda medica e estandartes da Coroa)
	_place_medic_tent(parent_node, Vector2(-15.0, 28.0), 16.0)
	_place_prop(parent_node, "prop_tent", Vector2(15.5, 29.0), -20.0, 1.15, 0.0, Color(0.16, 0.42, 0.84), Color(0.95, 0.78, 0.24), 0.40)
	_place_prop(parent_node, "prop_tent", Vector2(21.5, 26.5), -32.0, 1.05, 0.0, Color(0.16, 0.42, 0.84), Color(0.95, 0.78, 0.24), 0.40)
	_place_prop(parent_node, "prop_crate", Vector2(12.2, 29.8), 18.0, 1.1)
	_place_prop(parent_node, "prop_barrel", Vector2(13.4, 28.6), 40.0, 1.1)
	for abx: float in [-18.0, -8.0, 8.0, 18.0]:
		_spawn_banner(Vector2(abx, 31.5), "coroa_planalto", parent_node, 0.0, 1.08)


# ==============================================================================
# CHUVA 3D E MODO GREYBOX (SEGURO PARA MODELOS .GLB E PRIMITIVAS)
# ==============================================================================

func _build_rain_fx() -> void:
	var count := 260
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = count
	var drop := BoxMesh.new()
	drop.size = Vector3(0.035, 1.35, 0.035)
	mm.mesh = drop

	rain_mm = MultiMeshInstance3D.new()
	rain_mm.multimesh = mm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.72, 0.82, 0.92, 0.44)
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_mm.material_override = rmat
	rain_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain_mm.visible = false
	add_child(rain_mm)

	rain_positions.clear()
	for i in range(count):
		rain_positions.append(Vector3(randf_range(-56.0, 56.0), randf_range(1.0, 26.0), randf_range(-56.0, 56.0)))


func _step_rain(delta: float) -> void:
	var tilt := Basis.IDENTITY.rotated(Vector3.FORWARD, -0.14)
	for i in range(rain_positions.size()):
		var p := rain_positions[i]
		p.y -= delta * 25.0
		p.x += delta * 2.8
		if p.y < 0.0:
			p.y = randf_range(20.0, 28.0)
			p.x = randf_range(-56.0, 56.0)
			p.z = randf_range(-56.0, 56.0)
		rain_positions[i] = p
		rain_mm.multimesh.set_instance_transform(i, Transform3D(tilt, p))


func set_greybox_mode(enabled: bool) -> void:
	is_greybox = enabled
	if terrain_mesh_instance:
		terrain_mesh_instance.material_override = greybox_terrain_mat if enabled else terrain_material
	if water_mesh_instance:
		water_mesh_instance.visible = (active_map == "1.1") and not enabled
	if river_2_3_mesh:
		river_2_3_mesh.visible = (active_map == "2.3") and not enabled
	if coastal_stream_mesh:
		coastal_stream_mesh.visible = (active_map == "3.1") and not enabled
	if decor_root:
		for child: Node in decor_root.get_children():
			_apply_greybox_recursive(child, enabled)


func _apply_greybox_recursive(node: Node, enabled: bool) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if enabled:
			if not mi.has_meta("orig_mat_box"):
				mi.set_meta("orig_mat_box", [mi.material_override])
			mi.material_override = greybox_prop_mat
		elif mi.has_meta("orig_mat_box"):
			var boxed: Variant = mi.get_meta("orig_mat_box")
			if boxed is Array and (boxed as Array).size() > 0:
				mi.material_override = (boxed as Array)[0] as Material
			else:
				mi.material_override = null
	for c: Node in node.get_children():
		_apply_greybox_recursive(c, enabled)
