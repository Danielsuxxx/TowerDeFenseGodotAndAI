extends Node

signal session_changed(gold: int, lives: int, wave: int)

const STARTING_GOLD := 100
const STARTING_LIVES := 10

var gold := STARTING_GOLD
var lives := STARTING_LIVES
var wave := 1

func _ready() -> void:
    reset_run()

func reset_run() -> void:
    gold = STARTING_GOLD
    lives = STARTING_LIVES
    wave = 1
    session_changed.emit(gold, lives, wave)

func try_spend(amount: int) -> bool:
    if amount <= 0 or gold < amount:
        return false
    gold -= amount
    session_changed.emit(gold, lives, wave)
    return true

func grant_reward(amount: int) -> void:
    gold += max(amount, 0)
    session_changed.emit(gold, lives, wave)

func damage_core(amount: int) -> void:
    lives = max(lives - max(amount, 0), 0)
    session_changed.emit(gold, lives, wave)

func complete_wave() -> void:
    wave += 1
    session_changed.emit(gold, lives, wave)
