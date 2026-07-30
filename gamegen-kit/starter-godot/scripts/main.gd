extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://scenes/enemy.tscn")
const TOWER_SCENE: PackedScene = preload("res://scenes/tower.tscn")
const TOWER_COST := 50
const WAVE_ENEMY_COUNT := 6
const SPAWN_INTERVAL := 1.0

@onready var enemies: Node2D = $Runtime/Enemies
@onready var towers: Node2D = $Runtime/Towers
@onready var projectiles: Node2D = $Runtime/Projectiles
@onready var gold_label: Label = $HUD/GoldLabel
@onready var lives_label: Label = $HUD/LivesLabel
@onready var wave_label: Label = $HUD/WaveLabel
@onready var status_label: Label = $HUD/StatusLabel
@onready var start_wave_button: Button = $HUD/StartWave

var route_points: Array[Vector2] = [
    Vector2(50, 300), Vector2(220, 300), Vector2(420, 180), Vector2(650, 180), Vector2(890, 360)
]
var build_slot := Rect2(290, 220, 84, 84)
var tower_built := false
var wave_active := false
var remaining_to_spawn := 0
var spawn_elapsed := 0.0

func _ready() -> void:
    GameSession.session_changed.connect(_on_session_changed)
    GameSession.reset_run()
    _set_status("Build on the green slot, then start the wave.")
    queue_redraw()

func _process(delta: float) -> void:
    if wave_active and remaining_to_spawn > 0:
        spawn_elapsed += delta
        if spawn_elapsed >= SPAWN_INTERVAL:
            spawn_elapsed = 0.0
            _spawn_enemy()
    for tower in towers.get_children():
        if tower is TdTower:
            (tower as TdTower).update_combat(delta, enemies.get_children())
    if wave_active and remaining_to_spawn == 0 and enemies.get_child_count() == 0:
        wave_active = false
        GameSession.complete_wave()
        start_wave_button.disabled = false
        _set_status("Wave cleared. Restart to play the slice again.")

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
        var world_position := get_global_mouse_position()
        if build_slot.has_point(world_position):
            _try_build_tower()

func _try_build_tower() -> void:
    if tower_built:
        _set_status("This build slot is already occupied.")
        return
    if not GameSession.try_spend(TOWER_COST):
        _set_status("Not enough gold to build a tower.")
        return
    var tower := TOWER_SCENE.instantiate() as TdTower
    towers.add_child(tower)
    tower.global_position = build_slot.get_center()
    tower_built = true
    _set_status("Tower built: 50 gold spent.")
    queue_redraw()

func _on_start_wave_pressed() -> void:
    if wave_active:
        return
    if not tower_built:
        _set_status("Build a tower before starting this wave.")
        return
    wave_active = true
    remaining_to_spawn = WAVE_ENEMY_COUNT
    spawn_elapsed = SPAWN_INTERVAL
    start_wave_button.disabled = true
    _set_status("Wave started: 6 enemies incoming.")

func _spawn_enemy() -> void:
    if remaining_to_spawn <= 0:
        return
    remaining_to_spawn -= 1
    var enemy := ENEMY_SCENE.instantiate() as TdEnemy
    enemies.add_child(enemy)
    enemy.setup(route_points, 30, 80.0, 10, 1)
    enemy.killed.connect(_on_enemy_killed)
    enemy.reached_core.connect(_on_enemy_reached_core)

func _on_enemy_killed(reward: int) -> void:
    GameSession.grant_reward(reward)
    _set_status("Enemy eliminated: +%d gold." % reward)

func _on_enemy_reached_core(damage: int) -> void:
    GameSession.damage_core(damage)
    if GameSession.lives <= 0:
        wave_active = false
        start_wave_button.disabled = true
        _set_status("Core destroyed. Restart to try again.")
    else:
        _set_status("Enemy reached the core: -%d life." % damage)

func _on_restart_pressed() -> void:
    wave_active = false
    remaining_to_spawn = 0
    spawn_elapsed = 0.0
    for container in [enemies, towers, projectiles]:
        for child in container.get_children():
            child.queue_free()
    tower_built = false
    start_wave_button.disabled = false
    GameSession.reset_run()
    _set_status("Run reset. Build on the green slot, then start the wave.")
    queue_redraw()

func _on_session_changed(gold: int, lives: int, wave: int) -> void:
    gold_label.text = "Gold: %d" % gold
    lives_label.text = "Lives: %d" % lives
    wave_label.text = "Wave: %d" % wave

func _set_status(message: String) -> void:
    status_label.text = message

func _draw() -> void:
    draw_rect(Rect2(Vector2.ZERO, Vector2(960, 540)), Color(0.10, 0.13, 0.18))
    draw_polyline(PackedVector2Array(route_points), Color(0.65, 0.52, 0.34), 30.0, true)
    var slot_color := Color(0.22, 0.70, 0.38) if not tower_built else Color(0.22, 0.34, 0.28)
    draw_rect(build_slot, slot_color, true)
    draw_rect(build_slot, Color(0.78, 0.96, 0.80), false, 3.0)
    draw_string(ThemeDB.fallback_font, Vector2(build_slot.position.x, build_slot.position.y - 8.0), "BUILD", HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, Color(0.9, 1.0, 0.9))
    draw_circle(route_points[0], 16.0, Color(0.34, 0.88, 0.56))
    draw_circle(route_points[-1], 22.0, Color(0.90, 0.36, 0.32))
