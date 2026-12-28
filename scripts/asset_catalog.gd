class_name AssetCatalog
extends RefCounted

## Catalogo centralizado de modelos 3D (.glb) CC0 para Coroa do Planalto.
## Permite trocar qualquer modelo substituindo o arquivo .glb em res://assets/models/
## e ajustando apenas escala/rotacao/offset aqui, com fallback seguro (retorna null
## se um arquivo estiver ausente).

const ANIM_MAP_1H: Dictionary = {
	"idle": "Idle",
	"walk": "Walking_A",
	"walk_back": "Walking_Backwards",
	"strafe_left": "Running_Strafe_Left",
	"strafe_right": "Running_Strafe_Right",
	"run": "Running_A",
	"attack": "1H_Melee_Attack_Slice_Diagonal",
	"attack_alt": "1H_Melee_Attack_Chop",
	"heavy": "1H_Melee_Attack_Stab",
	"block": "Blocking",
	"block_hit": "Block_Hit",
	"dodge": "Dodge_Forward",
	"dodge_back": "Dodge_Backward",
	"dodge_left": "Dodge_Left",
	"dodge_right": "Dodge_Right",
	"hit": "Hit_A",
	"death": "Death_A",
	"cheer": "Cheer",
	"interact": "Interact",
}

const ANIM_MAP_2H: Dictionary = {
	"idle": "2H_Melee_Idle",
	"walk": "Walking_B",
	"walk_back": "Walking_Backwards",
	"strafe_left": "Running_Strafe_Left",
	"strafe_right": "Running_Strafe_Right",
	"run": "Running_B",
	"attack": "2H_Melee_Attack_Slice",
	"attack_alt": "2H_Melee_Attack_Chop",
	"heavy": "2H_Melee_Attack_Spin",
	"block": "Blocking",
	"block_hit": "Block_Hit",
	"dodge": "Dodge_Forward",
	"dodge_back": "Dodge_Backward",
	"dodge_left": "Dodge_Left",
	"dodge_right": "Dodge_Right",
	"hit": "Hit_B",
	"death": "Death_B",
	"cheer": "Cheer",
	"interact": "Interact",
}

const ANIM_MAP_RANGED: Dictionary = {
	"idle": "Idle",
	"walk": "Walking_A",
	"walk_back": "Walking_Backwards",
	"strafe_left": "Running_Strafe_Left",
	"strafe_right": "Running_Strafe_Right",
	"run": "Running_A",
	"attack": "2H_Ranged_Shoot",
	"attack_alt": "1H_Ranged_Shoot",
	"heavy": "2H_Ranged_Aiming",
	"block": "Blocking",
	"block_hit": "Block_Hit",
	"dodge": "Dodge_Forward",
	"dodge_back": "Dodge_Backward",
	"dodge_left": "Dodge_Left",
	"dodge_right": "Dodge_Right",
	"hit": "Hit_A",
	"death": "Death_A",
	"cheer": "Cheer",
	"interact": "Interact",
}

const ANIM_MAP_ROGUE: Dictionary = {
	"idle": "Idle",
	"walk": "Walking_A",
	"walk_back": "Walking_Backwards",
	"strafe_left": "Running_Strafe_Left",
	"strafe_right": "Running_Strafe_Right",
	"run": "Running_A",
	"attack": "Dualwield_Melee_Attack_Slice",
	"attack_alt": "Dualwield_Melee_Attack_Chop",
	"heavy": "Dualwield_Melee_Attack_Stab",
	"block": "Blocking",
	"block_hit": "Block_Hit",
	"dodge": "Dodge_Forward",
	"dodge_back": "Dodge_Backward",
	"dodge_left": "Dodge_Left",
	"dodge_right": "Dodge_Right",
	"hit": "Hit_A",
	"death": "Death_A",
	"cheer": "Cheer",
	"interact": "Interact",
}

const ANIM_MAP_STRATEGIST: Dictionary = {
	"idle": "Idle",
	"walk": "Walking_A",
	"walk_back": "Walking_Backwards",
	"strafe_left": "Running_Strafe_Left",
	"strafe_right": "Running_Strafe_Right",
	"run": "Running_A",
	"attack": "Spellcast_Shoot",
	"attack_alt": "1H_Melee_Attack_Slice_Horizontal",
	"heavy": "Spellcast_Raise",
	"block": "Blocking",
	"block_hit": "Block_Hit",
	"dodge": "Dodge_Forward",
	"dodge_back": "Dodge_Backward",
	"dodge_left": "Dodge_Left",
	"dodge_right": "Dodge_Right",
	"hit": "Hit_A",
	"death": "Death_B",
	"cheer": "Cheer",
	"interact": "Interact",
}

const MODELS: Dictionary = {
	# --- Personagens Rigged (KayKit Character Pack: Adventures 1.0 - CC0) ---
	# Todos os personagens KayKit encaram +Z nativamente; rot_y_deg = 180.0 alinha com -Z do Godot.
	"char_knight": {
		"path": "res://assets/models/characters/knight.glb",
		"scale": 0.86,
		"rot_y_deg": 180.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": ANIM_MAP_1H,
	},
	"char_barbarian": {
		"path": "res://assets/models/characters/barbarian.glb",
		"scale": 0.88,
		"rot_y_deg": 180.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": ANIM_MAP_2H,
	},
	"char_rogue": {
		"path": "res://assets/models/characters/rogue.glb",
		"scale": 0.85,
		"rot_y_deg": 180.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": ANIM_MAP_ROGUE,
	},
	"char_archer": {
		"path": "res://assets/models/characters/rogue_hooded.glb",
		"scale": 0.85,
		"rot_y_deg": 180.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": ANIM_MAP_RANGED,
	},
	"char_strategist": {
		"path": "res://assets/models/characters/mage.glb",
		"scale": 0.85,
		"rot_y_deg": 180.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": ANIM_MAP_STRATEGIST,
	},
	"mount_horse": {
		"path": "res://assets/models/characters/horse.glb",
		"scale": 1.25,
		"rot_y_deg": 180.0,
		"y_offset": -0.41,
		"source": "Quaternius Ultimate Animated Animals via mintdotgg (CC0)",
		"anim_map": {},
	},

	# --- Armas Medievais (KayKit Character Pack: Adventures 1.0 - CC0) ---
	"weapon_sword": {
		"path": "res://assets/models/weapons/sword.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_shield": {
		"path": "res://assets/models/weapons/shield.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_shield_round": {
		"path": "res://assets/models/weapons/shield_round.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_greatsword": {
		"path": "res://assets/models/weapons/greatsword.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_halberd": {
		"path": "res://assets/models/weapons/halberd.glb",
		"scale": 1.12,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_bow": {
		"path": "res://assets/models/weapons/bow.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},
	"weapon_dagger": {
		"path": "res://assets/models/weapons/dagger.glb",
		"scale": 1.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Character Pack: Adventures 1.0 (CC0)",
		"anim_map": {},
	},

	# --- Ambiente e Fortificacoes (Kenney Nature Kit + KayKit Hex/Dungeon - CC0) ---
	"prop_tree_cerrado": {
		"path": "res://assets/models/environment/tree_cerrado.glb",
		"scale": 3.2,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "Kenney Nature Kit via mintdotgg (CC0)",
		"anim_map": {},
	},
	"prop_tree_autumn": {
		"path": "res://assets/models/environment/tree_autumn.glb",
		"scale": 3.2,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "Kenney Nature Kit via mintdotgg (CC0)",
		"anim_map": {},
	},
	"prop_tree_mata": {
		"path": "res://assets/models/environment/tree_mata.glb",
		"scale": 3.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "Kenney Nature Kit via mintdotgg (CC0)",
		"anim_map": {},
	},
	"prop_tree_pine": {
		"path": "res://assets/models/environment/tree_pine.glb",
		"scale": 3.8,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "Kenney Nature Kit via mintdotgg (CC0)",
		"anim_map": {},
	},
	"prop_rock": {
		"path": "res://assets/models/environment/rock_large.glb",
		"scale": 0.45,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_rock_small": {
		"path": "res://assets/models/environment/rock_small.glb",
		"scale": 4.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_fort_wall": {
		"path": "res://assets/models/environment/fort_wall.glb",
		"scale": 3.2,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_fort_gate": {
		"path": "res://assets/models/environment/fort_gate.glb",
		"scale": 3.2,
		"rot_y_deg": 0.0,
		"y_offset": 0.16,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_fort_tower": {
		"path": "res://assets/models/environment/fort_tower.glb",
		"scale": 3.4,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_palisade": {
		"path": "res://assets/models/environment/palisade.glb",
		"scale": 3.8,
		"rot_y_deg": 0.0,
		"y_offset": 0.19,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},

	# --- Acampamento e Props Medievais (KayKit Hex + Dungeon + Quaternius - CC0) ---
	"prop_tent": {
		"path": "res://assets/models/camp/tent.glb",
		"scale": 5.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_wagon": {
		"path": "res://assets/models/camp/wagon.glb",
		"scale": 5.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_market_stall": {
		"path": "res://assets/models/camp/market_stall.glb",
		"scale": 1.45,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "Quaternius Medieval Village via mintdotgg (CC0)",
		"anim_map": {},
	},
	"prop_campfire": {
		"path": "res://assets/models/camp/campfire_logs.glb",
		"scale": 2.8,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_table": {
		"path": "res://assets/models/camp/table.glb",
		"scale": 0.50,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_barrel": {
		"path": "res://assets/models/camp/barrel.glb",
		"scale": 0.42,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_crate": {
		"path": "res://assets/models/camp/crate.glb",
		"scale": 0.58,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_banner": {
		"path": "res://assets/models/camp/banner.glb",
		"scale": 11.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_banner_enemy": {
		"path": "res://assets/models/camp/banner_enemy.glb",
		"scale": 11.5,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_banner_wall": {
		"path": "res://assets/models/camp/banner_wall.glb",
		"scale": 0.80,
		"rot_y_deg": 0.0,
		"y_offset": -0.42,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_weapon_rack": {
		"path": "res://assets/models/camp/weapon_rack.glb",
		"scale": 7.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_training_target": {
		"path": "res://assets/models/camp/training_target.glb",
		"scale": 6.0,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Medieval Hexagon Pack 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_torch": {
		"path": "res://assets/models/camp/torch.glb",
		"scale": 1.35,
		"rot_y_deg": 0.0,
		"y_offset": 0.54,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
	"prop_chest": {
		"path": "res://assets/models/camp/chest.glb",
		"scale": 0.65,
		"rot_y_deg": 0.0,
		"y_offset": 0.0,
		"source": "KayKit Dungeon Remastered 1.0 (CC0)",
		"anim_map": {},
	},
}

const _BUILTIN_EQUIP_NODES: Array[String] = [
	"1H_Sword",
	"2H_Sword",
	"1H_Sword_Offhand",
	"Badge_Shield",
	"Rectangle_Shield",
	"Round_Shield",
	"Spike_Shield",
	"1H_Axe",
	"2H_Axe",
	"1H_Axe_Offhand",
	"Barbarian_Round_Shield",
	"Mug",
	"Knife",
	"Knife_Offhand",
	"1H_Crossbow",
	"2H_Crossbow",
	"Throwable",
	"1H_Wand",
	"2H_Staff",
	"Spellbook",
	"Spellbook_open",
]

const _LOOPING_STATES: Array[String] = [
	"idle",
	"walk",
	"walk_back",
	"strafe_left",
	"strafe_right",
	"run",
	"block",
]

static var _scene_cache: Dictionary = {}
static var _tinted_mat_cache: Dictionary = {}


static func preload_core_models() -> void:
	for mid: String in [
		"char_knight", "char_barbarian", "char_rogue", "char_archer", "char_strategist", "mount_horse",
		"weapon_sword", "weapon_shield", "weapon_shield_round", "weapon_greatsword", "weapon_halberd", "weapon_bow", "weapon_dagger",
	]:
		if not MODELS.has(mid):
			continue
		var path: String = String(MODELS[mid].get("path", ""))
		if not path.is_empty() and not _scene_cache.has(path) and ResourceLoader.exists(path):
			var loaded: Resource = ResourceLoader.load(path)
			if loaded is PackedScene:
				_scene_cache[path] = loaded as PackedScene


static func has_model(id: String) -> bool:
	if not MODELS.has(id):
		return false
	var entry: Dictionary = MODELS[id]
	var path: String = String(entry.get("path", ""))
	if path.is_empty():
		return false
	return ResourceLoader.exists(path)


static func get_entry(id: String) -> Dictionary:
	if MODELS.has(id):
		return MODELS[id]
	return {}


static func get_anim_map(id: String) -> Dictionary:
	if not MODELS.has(id):
		return {}
	var entry: Dictionary = MODELS[id]
	var amap: Variant = entry.get("anim_map", {})
	if amap is Dictionary:
		return amap
	return {}


static func instantiate(id: String, extra_scale: float = 1.0) -> Node3D:
	if not MODELS.has(id):
		return null
	var entry: Dictionary = MODELS[id]
	var path: String = String(entry.get("path", ""))
	if path.is_empty() or not ResourceLoader.exists(path):
		return null

	var packed: PackedScene = null
	if _scene_cache.has(path):
		packed = _scene_cache[path] as PackedScene
	else:
		var loaded: Resource = ResourceLoader.load(path)
		if loaded is PackedScene:
			packed = loaded as PackedScene
			_scene_cache[path] = packed

	if packed == null:
		return null

	var inst: Node = packed.instantiate()
	if not (inst is Node3D):
		if inst != null:
			inst.queue_free()
		return null

	var model_node: Node3D = inst as Node3D
	model_node.name = "ModelMesh"

	var base_scale: float = float(entry.get("scale", 1.0))
	var final_scale: float = base_scale * extra_scale
	model_node.scale = Vector3.ONE * final_scale
	model_node.rotation_degrees.y = float(entry.get("rot_y_deg", 0.0))
	model_node.position.y = float(entry.get("y_offset", 0.0)) * extra_scale

	# Envolve o GLB num pivot neutro para que o chamador possa mover/rotacionar/escalar
	# livremente sem sobrescrever rot_y_deg, y_offset ou escala-base do catalogo.
	var wrapper := Node3D.new()
	wrapper.name = id
	wrapper.add_child(model_node)
	return wrapper


static func configure_character_loadout(
	root: Node,
	weapon_style: String = "sword_shield",
	is_ally: bool = true,
	keep_cape: bool = true,
	keep_helmet: bool = true
) -> void:
	if root == null:
		return

	var equip_nodes: Dictionary = {}
	_collect_named_nodes(root, equip_nodes)

	for node_name: String in _BUILTIN_EQUIP_NODES:
		if equip_nodes.has(node_name):
			var n3d: Node3D = equip_nodes[node_name] as Node3D
			if n3d != null:
				n3d.visible = false

	# Capas e elmos/chapeus opcionais
	for cape_name: String in ["Knight_Cape", "Barbarian_Cape", "Rogue_Cape", "Mage_Cape"]:
		if equip_nodes.has(cape_name):
			var cn: Node3D = equip_nodes[cape_name] as Node3D
			if cn != null:
				cn.visible = keep_cape
	for helm_name: String in ["Knight_Helmet", "Barbarian_Hat", "Mage_Hat"]:
		if equip_nodes.has(helm_name):
			var hn: Node3D = equip_nodes[helm_name] as Node3D
			if hn != null:
				hn.visible = keep_helmet

	# Remove anexos dinamicos antigos em handslot caso reconfigurado
	for slot_name: String in ["handslot.r", "handslot.l"]:
		if equip_nodes.has(slot_name):
			var slot_node: Node = equip_nodes[slot_name] as Node
			if slot_node != null:
				var prev: Node = slot_node.get_node_or_null("CatalogWeaponAttachment")
				if prev != null:
					prev.queue_free()

	match weapon_style:
		"sword_shield":
			var shown_r := _show_first_existing(equip_nodes, ["1H_Sword", "1H_Axe", "Knife"])
			var shield_order: Array[String] = []
			if is_ally:
				shield_order = ["Badge_Shield", "Rectangle_Shield", "Round_Shield", "Barbarian_Round_Shield"]
			else:
				shield_order = ["Spike_Shield", "Round_Shield", "Barbarian_Round_Shield", "Badge_Shield"]
			var shown_l := _show_first_existing(equip_nodes, shield_order)
			if not shown_r:
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_sword")
			if not shown_l:
				var shield_id := "weapon_shield" if is_ally else "weapon_shield_round"
				_attach_to_handslot(root, equip_nodes, "handslot.l", shield_id)
		"greatsword":
			if not _show_first_existing(equip_nodes, ["2H_Sword", "2H_Axe"]):
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_greatsword")
		"halberd":
			if not _show_first_existing(equip_nodes, ["2H_Axe", "2H_Staff"]):
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_halberd")
		"bow":
			if not _show_first_existing(equip_nodes, ["2H_Crossbow", "1H_Crossbow"]):
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_bow")
		"dagger":
			var has_r := _show_first_existing(equip_nodes, ["Knife", "1H_Sword"])
			_show_first_existing(equip_nodes, ["Knife_Offhand"])
			if not has_r:
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_dagger")
		"staff":
			if not _show_first_existing(equip_nodes, ["2H_Staff", "1H_Wand"]):
				_attach_to_handslot(root, equip_nodes, "handslot.r", "weapon_halberd")
			_show_first_existing(equip_nodes, ["Spellbook"])
		"unarmed":
			pass
		_:
			_show_first_existing(equip_nodes, ["1H_Sword", "1H_Axe", "Knife"])


static func find_animation_player(root: Node) -> AnimationPlayer:
	if root == null:
		return null
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child: Node in root.get_children():
		var found: AnimationPlayer = find_animation_player(child)
		if found != null:
			return found
	return null


static func find_skeleton(root: Node) -> Skeleton3D:
	if root == null:
		return null
	if root is Skeleton3D:
		return root as Skeleton3D
	for child: Node in root.get_children():
		var found: Skeleton3D = find_skeleton(child)
		if found != null:
			return found
	return null


static func apply_heraldic_tint(
	root: Node,
	primary: Color,
	accent: Color,
	strength: float = 0.30
) -> void:
	if root == null:
		return
	var clamped_strength: float = clampf(strength, 0.0, 1.0)
	var meshes: Array[MeshInstance3D] = []
	_collect_mesh_instances(root, meshes)

	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var lname: String = mi.name.to_lower()
		var is_accent: bool = (
			lname.contains("helm")
			or lname.contains("hat")
			or lname.contains("cape")
			or lname.contains("banner")
			or lname.contains("flag")
			or lname.contains("shield")
		)
		var target_col: Color = accent if is_accent else primary
		var blend_w: float = clamped_strength * (1.25 if is_accent else 1.0)
		blend_w = clampf(blend_w, 0.0, 0.72)

		var surf_count: int = mi.mesh.get_surface_count()
		for s_idx: int in range(surf_count):
			var src_mat: Material = mi.get_surface_override_material(s_idx)
			if src_mat == null:
				src_mat = mi.mesh.surface_get_material(s_idx)
			if src_mat is StandardMaterial3D:
				var cache_key := "%d_%s_%d" % [
					src_mat.get_instance_id(),
					target_col.to_html(false),
					int(round(blend_w * 100.0)),
				]
				var tinted: StandardMaterial3D = _tinted_mat_cache.get(cache_key, null) as StandardMaterial3D
				if tinted == null:
					tinted = (src_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
					if tinted != null:
						# Preserva albedo_texture intacta e aplica tingimento heraldico sutil
						tinted.albedo_color = tinted.albedo_color.lerp(target_col, blend_w)
						_tinted_mat_cache[cache_key] = tinted
				if tinted != null:
					mi.set_surface_override_material(s_idx, tinted)


static func play_anim(
	anim_player: AnimationPlayer,
	anim_map: Dictionary,
	logical_state: String,
	blend: float = 0.14
) -> bool:
	if anim_player == null:
		return false

	var clip_name: String = ""
	if anim_map.has(logical_state):
		clip_name = String(anim_map[logical_state])
	elif anim_player.has_animation(logical_state):
		clip_name = logical_state

	if clip_name.is_empty() or not anim_player.has_animation(clip_name):
		return false

	var anim_res: Animation = anim_player.get_animation(clip_name)
	if anim_res != null:
		var should_loop: bool = _LOOPING_STATES.has(logical_state)
		anim_res.loop_mode = Animation.LOOP_LINEAR if should_loop else Animation.LOOP_NONE

	if anim_player.is_playing() and anim_player.current_animation == clip_name and _LOOPING_STATES.has(logical_state):
		return true

	anim_player.play(clip_name, blend)
	return true


static func clear_cache() -> void:
	_scene_cache.clear()
	_tinted_mat_cache.clear()


static func _collect_named_nodes(node: Node, out: Dictionary) -> void:
	out[node.name] = node
	for child: Node in node.get_children():
		_collect_named_nodes(child, out)


static func _collect_mesh_instances(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node as MeshInstance3D)
	for child: Node in node.get_children():
		_collect_mesh_instances(child, out)


static func _show_first_existing(nodes_by_name: Dictionary, candidates: Array[String]) -> bool:
	for nm: String in candidates:
		if nodes_by_name.has(nm):
			var n3d: Node3D = nodes_by_name[nm] as Node3D
			if n3d != null:
				n3d.visible = true
				return true
	return false


static func _attach_to_handslot(
	root: Node,
	nodes_by_name: Dictionary,
	slot_name: String,
	weapon_id: String
) -> void:
	var wpn: Node3D = instantiate(weapon_id, 1.0)
	if wpn == null:
		return
	wpn.name = "CatalogWeaponAttachment"

	if nodes_by_name.has(slot_name):
		var slot_node: Node = nodes_by_name[slot_name] as Node
		if slot_node != null:
			slot_node.add_child(wpn)
			return

	var skel: Skeleton3D = find_skeleton(root)
	if skel != null:
		var bone_idx: int = skel.find_bone(slot_name)
		if bone_idx >= 0:
			var attach := BoneAttachment3D.new()
			attach.name = "CatalogBone_" + slot_name
			attach.bone_name = slot_name
			skel.add_child(attach)
			attach.add_child(wpn)
			return

	wpn.queue_free()
