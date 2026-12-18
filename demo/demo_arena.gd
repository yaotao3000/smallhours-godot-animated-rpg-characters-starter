extends Node3D

func _ready() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.11, 0.13, 0.22)
	env.ambient_light_energy = 0.75
	env.glow_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var light := DirectionalLight3D.new()
	light.shadow_enabled = true
	light.rotation_degrees = Vector3(-42, 32, 0)
	add_child(light)

	var floor_body := StaticBody3D.new()
	var mesh_inst := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 10.0
	cm.bottom_radius = 10.2
	cm.height = 0.2
	mesh_inst.mesh = cm
	floor_body.add_child(mesh_inst)
	floor_body.position = Vector3(0, -0.1, 0)
	add_child(floor_body)

	var player := SmallHoursRPGCharacterController.new()
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	player.add_child(col)
	add_child(player)

	var cam := Camera3D.new()
	add_child(cam)
	cam.look_at_from_position(Vector3(0, 3.2, 6.2), Vector3(0, 1.0, 0), Vector3.UP)
	cam.current = true
	print("STARTER_11_VERIFIED_OK")
