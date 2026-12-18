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
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.80, 0.92)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(900, 900)
	ground.mesh = ground_mesh
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.14, 0.30, 0.17)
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

func _build_circuit() -> void:
	var road := MeshInstance3D.new()
	var road_mesh := ArrayMesh.new()
	var vertices := PackedVector3Array()
	var indices := PackedInt32Array()
	const SEGMENTS := 180
	for i in range(SEGMENTS + 1):
		var angle := TAU * float(i) / SEGMENTS
		var center := Vector3(cos(angle) * 105.0, 0.02, sin(angle) * 72.0)
		var tangent := Vector3(-sin(angle) * 105.0, 0, cos(angle) * 72.0).normalized()
		var side := Vector3.UP.cross(tangent).normalized()
		vertices.append(center + side * 10.0)
		vertices.append(center - side * 10.0)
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
	asphalt.albedo_color = Color(0.065, 0.075, 0.085)
	asphalt.roughness = 0.95
	road.material_override = asphalt
	add_child(road)

	for i in range(72):
		var angle := TAU * float(i) / 72.0
		var marker := MeshInstance3D.new()
		var marker_mesh := BoxMesh.new()
		marker_mesh.size = Vector3(2.0, 0.65, 1.0)
		marker.mesh = marker_mesh
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.92, 0.88, 0.76) if i % 2 == 0 else Color(0.78, 0.10, 0.07)
		marker.material_override = material
		marker.position = Vector3(cos(angle) * 118.0, 0.32, sin(angle) * 85.0)
		marker.look_at(Vector3.ZERO, Vector3.UP)
		add_child(marker)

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

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.1, 0.65, 4.4)
	body.mesh = body_mesh
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color(0.78, 0.055, 0.025)
	paint.metallic = 0.65
	paint.roughness = 0.25
	body.material_override = paint
	body.position.y = 0.65
	car.add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.65, 0.7, 2.0)
	cabin.mesh = cabin_mesh
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.025, 0.07, 0.10)
	glass.metallic = 0.3
	glass.roughness = 0.15
	cabin.material_override = glass
	cabin.position = Vector3(0, 1.25, -0.15)
	car.add_child(cabin)

	var wheel_material := StandardMaterial3D.new()
	wheel_material.albedo_color = Color(0.012, 0.014, 0.018)
	wheel_material.roughness = 0.82
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.42
			wheel_mesh.bottom_radius = 0.42
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.material_override = wheel_material
			wheel.position = Vector3(x, 0.38, z)
			wheel.rotation_degrees.z = 90
			car.add_child(wheel)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 4.2, 8.8)
	camera.rotation_degrees.x = -15
	camera.current = true
	car.add_child(camera)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(20, 20)
	panel.custom_minimum_size = Vector2(210, 64)
	layer.add_child(panel)
	speed_label = Label.new()
	speed_label.text = "APEX DRIVE  |  000 KM/H"
	speed_label.add_theme_font_size_override("font_size", 19)
	panel.add_child(speed_label)

	var controls := HBoxContainer.new()
	controls.anchor_left = 0.5
	controls.anchor_top = 1.0
	controls.anchor_right = 0.5
	controls.anchor_bottom = 1.0
	controls.position = Vector2(-245, -105)
	controls.add_theme_constant_override("separation", 10)
	layer.add_child(controls)
	_add_button(controls, "◀", "left")
	_add_button(controls, "▶", "right")
	_add_button(controls, "BRAKE", "brake")
	_add_button(controls, "GAS", "gas")

	var note := Label.new()
	note.text = "WASD / ARROWS  •  SPACE: HANDBRAKE"
	note.position = Vector2(20, 94)
	note.add_theme_font_size_override("font_size", 14)
	layer.add_child(note)

func _add_button(parent: Control, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(105, 72)
	button.add_theme_font_size_override("font_size", 18)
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
