extends CharacterBody2D

signal hp_changed(hp: int)
signal died

const SPEED := 320.0
const JUMP_VELOCITY := -640.0
const WALL_SLIDE_SPEED := 130.0

var hp: int = 100
var facing: int = 1

@onready var sprite: Sprite2D = $Sprite2D
@onready var attack_point: Marker2D = $AttackPoint

const SHURIKEN_SCENE := preload("res://shuriken.tscn")

const SKIN_COLORS := {
	"default": Color(0.10, 0.10, 0.13),
	"qizil":   Color(0.85, 0.20, 0.20),
	"yashil":  Color(0.20, 0.80, 0.35),
	"oq":      Color(0.95, 0.95, 0.95),
}

func _ready() -> void:
	apply_skin(GameState.current_skin)

func apply_skin(skin: String) -> void:
	sprite.modulate = SKIN_COLORS.get(skin, SKIN_COLORS["default"])

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	var dir := Input.get_axis("move_left", "move_right")
	velocity.x = dir * SPEED
	# Devorga yopishib surish (Ninja Arashi uslubi)
	if is_on_wall() and dir != 0 and not is_on_floor() and velocity.y > WALL_SLIDE_SPEED:
		velocity.y = WALL_SLIDE_SPEED
	if dir != 0:
		facing = 1 if dir > 0 else -1
		sprite.flip_h = facing < 0
	move_and_slide()
	_sync_pos.rpc(global_position, sprite.flip_h)
	if Input.is_action_just_pressed("shuriken"):
		_throw.rpc(facing)

@rpc("authority", "call_remote", "unreliable")
func _sync_pos(pos: Vector2, flip: bool) -> void:
	global_position = pos
	sprite.flip_h = flip

@rpc("any_peer", "call_local", "reliable")
func _throw(dir: int) -> void:
	var s := SHURIKEN_SCENE.instantiate()
	s.direction = dir
	s.owner_id = get_multiplayer_authority()
	get_parent().add_child(s)
	s.global_position = attack_point.global_position

@rpc("any_peer", "call_local", "reliable")
func take_damage(amount: int) -> void:
	hp = maxi(hp - amount, 0)
	hp_changed.emit(hp)
	if hp == 0:
		died.emit()
