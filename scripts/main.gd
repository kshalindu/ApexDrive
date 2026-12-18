extends Node3D

const CAR_SCRIPT = preload("res://scripts/car.gd")
var car: CharacterBody3D
var speed_label: Label
var pressed := {"left": false, "right": false, "brake": false, "gas": false}

func _ready() -> void:
	_build_world()
	_build_car()
	_build_hud()

func _build_world() -> void:
	var env_node := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.22, 0.42)
	sky_mat.sky_horizon_color = Color(0.68, 0.78, 0.88)
	sky_mat.ground_bottom_color = Color(0.10, 0.14, 0.12)
	sky_mat.ground_horizon_color = Color(0.38, 0.45, 0.40)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.72, 0.88)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.08
	env.ssao_enabled = true
	env.ssao_radius = 1.4
	env.ssao_intensity = 1.6
	env.volumetric_fog_enabled = true
	env.volumetric_fog_density = 0.012
	env.volumetric_fog_albedo = Color(0.72, 0.79, 0.88)
	env.volumetric_fog_length = 160.0
	env_node.environment = env
	add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 180.0
	add_child(sun)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(900, 900)
	ground.mesh = ground_mesh
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.12, 0.25, 0.13)
	grass.roughness = 1.0
	ground.material_override = grass
	ground.position.y = -0.12
	add_child(ground)

	var ground_body := StaticBody3D.new()
	ground_body.position.y = -0.22
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(900, 0.2, 900)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)
	add_child(ground_body)

	_build_circuit()
	_build_landscape()

func _build_circuit() -> void:
	var road := MeshInstance3D.new()
	var road_mesh := ArrayMesh.new()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	const SEGMENTS := 220
	for i in range(SEGMENTS + 1):
		var angle := TAU * float(i) / SEGMENTS
		var center := Vector3(cos(angle) * 105.0, 0.025, sin(angle) * 72.0)
		var tangent := Vector3(-sin(angle) * 105.0, 0, cos(angle) * 72.0).normalized()
		var side := Vector3.UP.cross(tangent).normalized()
		vertices.append(center + side * 11.0)
		vertices.append(center - side * 11.0)
		if i < SEGMENTS:
			var n := i * 2
			indices.append_array(PackedInt32Array([n, n + 2, n + 1, n + 1, n + 2, n + 3]))
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_INDEX] = indices
	road_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	road.mesh = road_mesh
	var asphalt := StandardMaterial3D.new()
	asphalt.albedo_color = Color(0.045, 0.052, 0.061)
	asphalt.roughness = 0.92
	road.material_override = asphalt
	add_child(road)

	for i in range(88):
		var angle := TAU * float(i) / 88.0
		var marker := MeshInstance3D.new()
		var marker_mesh := BoxMesh.new()
		marker_mesh.size = Vector3(2.0, 0.35, 0.75)
		marker.mesh = marker_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.92, 0.88, 0.76) if i % 2 == 0 else Color(0.78, 0.10, 0.07)
		marker.material_override = material
		marker.position = Vector3(cos(angle) * 118.0, 0.20, sin(angle) * 85.0)
		marker.look_at(Vector3.ZERO, Vector3.UP)
		add_child(marker)

func _build_landscape() -> void:
	for i in range(54):
		var angle := TAU * float(i) / 54.0
		var distance := 145.0 + float((i * 17) % 35)
		var x := cos(angle) * distance
		var z := sin(angle) * distance * 0.78
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.28
		trunk_mesh.bottom_radius = 0.42
		trunk_mesh.height = 3.2
		trunk.mesh = trunk_mesh
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color(0.20, 0.12, 0.075)
		trunk.material_override = bark
		trunk.position = Vector3(x, 1.5, z)
		add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 2.2
		crown_mesh.height = 4.4
		crown.mesh = crown_mesh
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color(0.055 + float(i % 3) * 0.012, 0.19 + float(i % 4) * 0.018, 0.075)
		leaves.roughness = 1.0
		crown.material_override = leaves
		crown.position = Vector3(x, 4.0, z)
		add_child(crown)

	for i in range(18):
		var hill := MeshInstance3D.new()
		var hill_mesh := SphereMesh.new()
		hill_mesh.radius = 1.0
		hill_mesh.height = 2.0
		hill.mesh = hill_mesh
		var hill_mat := StandardMaterial3D.new()
		hill_mat.albedo_color = Color(0.16, 0.23, 0.18)
		hill_mat.roughness = 1.0
		hill.material_override = hill_mat
		var angle := TAU * float(i) / 18.0
		hill.scale = Vector3(22.0, 7.0 + float(i % 4) * 2.0, 18.0)
		hill.position = Vector3(cos(angle) * 270.0, 1.0, sin(angle) * 220.0)
		add_child(hill)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(0, 1.0, -72.0)
	add_child(car)

	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(2.0, 0.9, 4.1)
	car_collision.shape = car_shape
	car_collision.position.y = 0.65
	car.add_child(car_collision)

	_add_car_part(car, Vector3(2.05, 0.52, 4.35), Vector3(0, 0.62, 0), Color(0.72, 0.025, 0.018), 0.82, 0.19)
	_add_car_part(car, Vector3(1.72, 0.68, 1.95), Vector3(0, 1.18, -0.20), Color(0.018, 0.045, 0.065), 0.48, 0.12)
	_add_car_part(car, Vector3(1.96, 0.18, 1.05), Vector3(0, 0.43, -1.62), Color(0.82, 0.035, 0.018), 0.75, 0.22)
	_add_car_part(car, Vector3(1.92, 0.16, 0.72), Vector3(0, 0.90, 2.02), Color(0.08, 0.08, 0.09), 0.65, 0.3)

	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.025, 0.075, 0.10, 0.82)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.metallic = 0.35
	glass.roughness = 0.12
	_add_car_part_material(car, Vector3(1.58, 0.48, 1.52), Vector3(0, 1.30, -0.18), glass)

	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.012, 0.014, 0.018)
	rubber.roughness = 0.9
	var rim := StandardMaterial3D.new()
	rim.albedo_color = Color(0.42, 0.46, 0.50)
	rim.metallic = 0.9
	rim.roughness = 0.22
	for x in [-1.04, 1.04]:
		for z in [-1.38, 1.38]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.43
			wheel_mesh.bottom_radius = 0.43
			wheel_mesh.height = 0.30
			wheel.mesh = wheel_mesh
			wheel.material_override = rubber
			wheel.position = Vector3(x, 0.39, z)
			wheel.rotation_degrees.z = 90
			car.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.23
			hub_mesh.bottom_radius = 0.23
			hub_mesh.height = 0.315
			hub.mesh = hub_mesh
			hub.material_override = rim
			hub.position = Vector3(x * 1.01, 0.39, z)
			hub.rotation_degrees.z = 90
			car.add_child(hub)

	var headlight_mat := StandardMaterial3D.new()
	headlight_mat.albedo_color = Color(0.8, 0.92, 1.0)
	headlight_mat.emission_enabled = true
	headlight_mat.emission = Color(0.7, 0.85, 1.0)
	headlight_mat.emission_energy_multiplier = 1.5
	for x in [-0.68, 0.68]:
		_add_car_part_material(car, Vector3(0.42, 0.12, 0.08), Vector3(x, 0.73, -2.20), headlight_mat)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 4.6, 10.5)
	camera.rotation_degrees.x = -17
	camera.current = true
	camera.fov = 72
	car.add_child(camera)

func _add_car_part(parent: Node3D, size: Vector3, pos: Vector3, color: Color, metallic: float, roughness: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	mat.clearcoat_enabled = true
	mat.clearcoat = 0.7
	_add_car_part_material(parent, size, pos, mat)

func _add_car_part_material(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.material_override = mat
	part.position = pos
	parent.add_child(part)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(250, 68)
	layer.add_child(panel)
	speed_label = Label.new()
	speed_label.text = "APEX DRIVE  |  000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 22)
	panel.add_child(speed_label)

	var controls := HBoxContainer.new()
	controls.anchor_left = 0.5
	controls.anchor_top = 1.0
	controls.anchor_right = 0.5
	controls.anchor_bottom = 1.0
	controls.position = Vector2(-300, -104)
	controls.add_theme_constant_override("separation", 12)
	layer.add_child(controls)
	_add_button(controls, "◀", "left")
	_add_button(controls, "▶", "right")
	_add_button(controls, "BRAKE", "brake")
	_add_button(controls, "GAS", "gas")

func _add_button(parent: Control, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(130, 76)
	button.add_theme_font_size_override("font_size", 20)
	button.button_down.connect(func(): pressed[action] = true)
	button.button_up.connect(func(): pressed[action] = false)
	parent.add_child(button)

func _process(_delta: float) -> void:
	if car == null:
		return
	var gas: bool = pressed["gas"] or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var brake: bool = pressed["brake"] or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	var steer := float(pressed["right"] or Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(pressed["left"] or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	car.set_drive_input(gas, brake, steer, Input.is_key_pressed(KEY_SPACE))
	speed_label.text = "APEX DRIVE  |  %03d KM/H" % int(absf(car.current_speed) * 3.6)
