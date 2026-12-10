extends CharacterBody2D

signal hp_changed(hp: int)
signal died

const SPEED := 320.0
const JUMP_VELOCITY := -640.0
const WALL_SLIDE_SPEED := 130.0
const SHURIKEN_SCENE := preload("res://scenes/shuriken.tscn")

const SKIN_COLORS := {
	"default": Color(0.10, 0.10, 0.13),
	"qizil": Color(0.85, 0.20, 0.20),
	"yashil": Color(0.20, 0.80, 0.35),
	"oq": Color(0.95, 0.95, 0.95),
}

var hp := 100
var facing := 1

@onready var visual: ColorRect = $Body
@onready var attack_point: Marker2D = $AttackPoint

func _ready() -> void:
	add_to_group("players")
	visual.color = SKIN_COLORS.get(GameState.current_skin, SKIN_COLORS["default"])

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = dir * SPEED
	if is_on_wall() and dir != 0 and not is_on_floor() and velocity.y > WALL_SLIDE_SPEED:
		velocity.y = WALL_SLIDE_SPEED
	if dir != 0:
		facing = 1 if dir > 0 else -1
		visual.scale.x = facing
	move_and_slide()
	_sync_pos.rpc(global_position, facing)
	if Input.is_action_just_pressed("shuriken"):
		_throw.rpc(global_position, facing, get_multiplayer_authority())

@rpc("authority", "call_remote", "unreliable")
func _sync_pos(pos: Vector2, face: int) -> void:
	global_position = pos
	visual.scale.x = face

@rpc("any_peer", "call_local", "reliable")
func _throw(pos: Vector2, dir: int, owner_id: int) -> void:
	var s := SHURIKEN_SCENE.instantiate()
	s.direction = dir
	s.owner_id = owner_id
	get_parent().add_child(s)
	s.global_position = pos

@rpc("authority", "call_local", "reliable")
func _sync_hp(h: int) -> void:
	hp = h
	hp_changed.emit(h)

func take_damage(amount: int) -> void:
	if not is_multiplayer_authority():
		return
	hp = maxi(hp - amount, 0)
	_sync_hp.rpc(hp)
	if hp == 0:
		died.emit()
