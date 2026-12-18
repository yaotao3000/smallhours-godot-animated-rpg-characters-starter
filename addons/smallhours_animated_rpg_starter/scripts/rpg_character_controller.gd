class_name SmallHoursRPGCharacterController
extends CharacterBody3D

@export var walk_speed: float = 3.2
@export var run_speed: float = 6.0
@export var turn_speed: float = 10.0
@export var character_scenes: Array[PackedScene] = []

var _active_index: int = 0
var _model_root: Node3D
var _anim_player: AnimationPlayer
var _locked_timer: float = 0.0
var _current_anim: String = ""

func _ready() -> void:
	_model_root = Node3D.new()
	_model_root.name = "ModelPivot"
	add_child(_model_root)
	if character_scenes.is_empty():
		character_scenes = [
			load("res://addons/smallhours_animated_rpg_starter/models/01_Knight_Vanguard.glb") as PackedScene,
			load("res://addons/smallhours_animated_rpg_starter/models/07_Goblin_Raider.glb") as PackedScene,
		]
	swap_character(0)

func swap_character(idx: int) -> void:
	if character_scenes.is_empty():
		return
	_active_index = idx % character_scenes.size()
	for c in _model_root.get_children():
		c.queue_free()
	var inst := character_scenes[_active_index].instantiate() as Node3D
	_model_root.add_child(inst)
	_anim_player = _find_anim_player(inst)
	_current_anim = ""
	_play_anim("Idle", true)

func play_action(anim_name: String, duration: float = 0.8) -> void:
	_locked_timer = duration
	_play_anim(anim_name, false)

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("ui_accept"):
		play_action("Attack_Melee", 0.80)
	if Input.is_key_pressed(KEY_H) and _locked_timer <= 0.0:
		play_action("Hit_React", 0.45)
	if Input.is_key_pressed(KEY_K) and _locked_timer <= 0.0:
		play_action("Death", 1.00)
	if Input.is_action_just_pressed("ui_focus_next"):
		swap_character(_active_index + 1)

	if _locked_timer > 0.0:
		_locked_timer = maxf(0.0, _locked_timer - delta)
		velocity = Vector3.ZERO
		move_and_slide()
		return

	var ix: float = Input.get_axis("ui_left", "ui_right")
	var iz: float = Input.get_axis("ui_up", "ui_down")
	var dir := Vector3(ix, 0.0, iz)
	if dir.length() > 0.05:
		dir = dir.normalized()
		var sprinting: bool = Input.is_key_pressed(KEY_SHIFT)
		var spd: float = run_speed if sprinting else walk_speed
		velocity.x = dir.x * spd
		velocity.z = dir.z * spd
		var target_yaw: float = atan2(dir.x, dir.z)
		_model_root.rotation.y = lerp_angle(_model_root.rotation.y, target_yaw, turn_speed * delta)
		_play_anim("Run" if sprinting else "Walk", true)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 6.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 6.0 * delta)
		_play_anim("Idle", true)
	move_and_slide()

func _play_anim(anim_name: String, loop: bool) -> void:
	if _anim_player == null or not _anim_player.has_animation(anim_name):
		return
	if _current_anim == anim_name and _anim_player.is_playing():
		return
	var anim: Animation = _anim_player.get_animation(anim_name)
	if anim != null:
		anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE
	_anim_player.play(anim_name, 0.12)
	_current_anim = anim_name

func _find_anim_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c in n.get_children():
		var found := _find_anim_player(c)
		if found != null:
			return found
	return null
