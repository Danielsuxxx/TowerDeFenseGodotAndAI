class_name CombatRuntimeCoordinator
extends RefCounted

const ENEMY_SCENE = preload("res://scenes/enemies/enemy.tscn")

var routes: Array = []
var runtime_enemies: Node
var on_damaged: Callable
var on_defeated: Callable
var on_reached_anchor: Callable
var spawn_serial: int = 0

var enemy_definitions := {
	"fog_zombie": {"id": "fog_zombie", "max_health": 52.0, "move_speed": 44.0, "reward": 5, "color": Color("#9baeb2"), "traits": ["swarm"]},
	"mirror_wraith": {"id": "mirror_wraith", "max_health": 108.0, "move_speed": 58.0, "reward": 8, "color": Color("#b7a9d4"), "traits": ["fast", "control"]},
	"iron_abomination": {"id": "iron_abomination", "max_health": 240.0, "move_speed": 30.0, "reward": 15, "color": Color("#958a77"), "traits": ["durable"]},
	"corruption_preacher": {"id": "corruption_preacher", "max_health": 180.0, "move_speed": 38.0, "reward": 20, "color": Color("#9f6174"), "traits": ["control"]},
	"ritual_berserker": {"id": "ritual_berserker", "max_health": 620.0, "move_speed": 34.0, "reward": 50, "color": Color("#bc4f4f"), "traits": ["boss", "durable"]}
}

func collect_enemies(runtime_enemies: Node) -> Array[Node]:
	var enemies: Array[Node] = []
	for child in runtime_enemies.get_children():
		enemies.append(child)
	return enemies

func tick_unit_attacks(delta: float, units_by_slot: Dictionary, enemies: Array[Node], focused_enemy: TowerDefenseEnemy) -> void:
	for unit_variant in units_by_slot.values():
		if is_instance_valid(unit_variant):
			var unit: TranscendentUnit = unit_variant
			unit.tick_attack(delta, enemies, focused_enemy)

func spawn_requests(combat_state: CombatState, delta: float, spawn_interval: float) -> Array[Dictionary]:
	return combat_state.tick_spawning(delta, spawn_interval)

func configure_runtime(context_routes: Array, context_runtime_enemies: Node, context_on_damaged: Callable, context_on_defeated: Callable, context_on_reached_anchor: Callable) -> void:
	routes = context_routes
	runtime_enemies = context_runtime_enemies
	on_damaged = context_on_damaged
	on_defeated = context_on_defeated
	on_reached_anchor = context_on_reached_anchor
	spawn_serial = 0

func spawn_enemy(request: Dictionary, target_runtime_enemies: Node = runtime_enemies) -> Dictionary:
	var route_index: int = int(request["route"])
	var enemy: TowerDefenseEnemy = ENEMY_SCENE.instantiate()
	enemy.configure(enemy_definitions[String(request["id"])], routes[route_index], {
		"label": String(request.get("pressure_label", "")),
		"kind": String(request.get("pressure_kind", "")),
		"tint": request.get("pressure_tint", Color.TRANSPARENT),
		"visual_index": spawn_serial,
		"route_index": route_index
	})
	spawn_serial += 1
	enemy.damaged.connect(on_damaged)
	enemy.defeated.connect(on_defeated)
	enemy.reached_anchor.connect(on_reached_anchor)
	target_runtime_enemies.add_child(enemy)
	return {
		"enemy": enemy,
		"route_index": route_index,
		"entry_point": Vector2(routes[route_index][0]),
		"pressure_label": String(request.get("pressure_label", "")),
		"pressure_kind": String(request.get("pressure_kind", ""))
	}

func spawn_madness_enemy(slot_center: Vector2, closest_slot: Vector2, anchor_position: Vector2, unit_data: Dictionary, runtime_enemies: Node, on_damaged: Callable, on_defeated: Callable, on_reached_anchor: Callable) -> TowerDefenseEnemy:
	var target_sequence: int = int(unit_data.get("sequence", 8))
	var definition := {
		"id": "madness_%s" % String(unit_data["id"]).to_lower(),
		"max_health": 120.0 + float(unit_data["invested_spirit"]) * 0.9 + float(9 - target_sequence) * 24.0,
		"move_speed": 60.0 + float(9 - target_sequence) * 3.0,
		"reward": 4,
		"color": Color("#b85f79"),
		"traits": ["madness", "fast"],
		"danger_scale": 1.2,
		"madness_pathway": String(unit_data.get("pathway", "")),
		"madness_sequence_name": String(unit_data.get("name", ""))
	}
	var route_midpoint: Vector2 = closest_slot if closest_slot != Vector2.ZERO else slot_center.lerp(anchor_position, 0.28)
	var direct_route: Array[Vector2] = [
		slot_center,
		route_midpoint,
		slot_center.lerp(anchor_position, 0.45) + Vector2(0, -24),
		anchor_position
	]
	var enemy: TowerDefenseEnemy = ENEMY_SCENE.instantiate()
	enemy.configure(definition, direct_route, {
		"visual_index": spawn_serial,
		"route_index": -1
	})
	spawn_serial += 1
	enemy.damaged.connect(on_damaged)
	enemy.defeated.connect(on_defeated)
	enemy.reached_anchor.connect(on_reached_anchor)
	runtime_enemies.add_child(enemy)
	return enemy

func pick_enemy_at(point: Vector2, runtime_enemies: Node, max_distance: float = 26.0) -> TowerDefenseEnemy:
	var closest: TowerDefenseEnemy = null
	var closest_distance := max_distance
	for child in runtime_enemies.get_children():
		if child is TowerDefenseEnemy:
			var enemy: TowerDefenseEnemy = child
			var distance := enemy.position.distance_to(point)
			if distance <= closest_distance:
				closest = enemy
				closest_distance = distance
	return closest
