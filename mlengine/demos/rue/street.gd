@tool
extends Node3D
## Builds a city street from the modular façade kit. Change a value in the inspector and the street is built again.

@export_range(4, 20) var modules := 12:
	set(v):
		modules = v
		_later()
@export_range(2, 8) var floors := 5:
	set(v):
		floors = v
		_later()
@export_range(0.0, 1.0) var wetness := 0.75:
	set(v):
		wetness = v
		_later()
@export_range(0.0, 1.0) var lit_windows := 0.38:
	set(v):
		lit_windows = v
		_later()
@export_range(0.0, 1.0) var clutter := 1.0:
	set(v):
		clutter = v
		_later()
@export var number := 7:
	set(v):
		number = v
		_later()

const M := 3.0
const ROAD := 4.2
const FRONT := 7.6
const KIT := "modular_urban_apartments_facade"
const WINDOWS := ["centered_small", "centered_large", "centered_double", "offset_small"]

var _parts := {}
var _place: Node3D
var _rng := RandomNumberGenerator.new()
var _waiting := false
## Colour laid over the plaster of the building being raised.
var _paint := Color.WHITE
var _painted := {}

func _ready() -> void:
	build()

func _later() -> void:
	if is_inside_tree() and not _waiting:
		_waiting = true
		build.call_deferred()

## Meshes of an imported model, by name.
func _load(model: String) -> Dictionary:
	if _parts.has(model):
		return _parts[model]
	var d := {}
	var s: Node = (load("res://assets/%s/%s.gltf" % [model, model]) as PackedScene).instantiate()
	for n: MeshInstance3D in s.find_children("*", "MeshInstance3D", true, false):
		d[String(n.name)] = n.mesh
	s.free()
	_parts[model] = d
	return d

func _put(model: String, part: String, at: Transform3D) -> MeshInstance3D:
	var d := _load(model)
	if not d.has(part):
		return null
	var m := MeshInstance3D.new()
	m.mesh = d[part]
	m.transform = at
	for k in m.mesh.get_surface_count():
		var a := m.mesh.surface_get_material(k)
		if a and a.resource_name.ends_with("_glass"):
			m.set_surface_override_material(k, _glass())
		elif a is StandardMaterial3D and _paint != Color.WHITE and a.resource_name.ends_with("_plaster"):
			if not _painted.has(_paint):
				var p := a.duplicate() as StandardMaterial3D
				p.albedo_color = _paint
				_painted[_paint] = p
			m.set_surface_override_material(k, _painted[_paint])
	_place.add_child(m)
	return m

var _pane: StandardMaterial3D
## Clear window glass: one sees the room, and the street mirrored at a low angle.
func _glass() -> StandardMaterial3D:
	if not _pane:
		_pane = StandardMaterial3D.new()
		_pane.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_pane.albedo_color = Color(0.03, 0.04, 0.045, 0.22)
		_pane.roughness = 0.06
		_pane.metallic_specular = 0.9
	return _pane

func _model(model: String, at: Vector3, turn := 0.0, scale_by := 1.0) -> Node3D:
	var n: Node3D = (load("res://assets/%s/%s.gltf" % [model, model]) as PackedScene).instantiate()
	n.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(turn)).scaled(Vector3.ONE * scale_by), at)
	_place.add_child(n)
	return n

## Keeps the parts whose name holds a word, or the others.
func _only(n: Node3D, word: String, with: bool) -> void:
	for m: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
		m.visible = m.name.contains(word) == with

func build() -> void:
	_waiting = false
	if _place:
		_place.free()
	_place = Node3D.new()
	add_child(_place)
	_rng.seed = number
	_ground()
	_row(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-FRONT, 0.14, M - modules * M)), modules, floors, [Color(0.95, 1.35, 1.6), Color(0.62, 0.86, 1.0), Color.WHITE])
	_row(Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(FRONT, 0.14, M)), modules, floors + 1, [Color.WHITE, Color(1.0, 1.42, 1.62), Color(0.66, 0.72, 0.78)])
	# The far end of the street, across a junction
	_row(Transform3D(Basis(), Vector3(18, 0.14, M - modules * M - 9.0)), 12, floors + 1, [Color(0.8, 1.05, 1.25), Color(0.7, 0.7, 0.7)])
	_lamps()
	_things()

func _row(at: Transform3D, count: int, high: int, colours: Array[Color]) -> void:
	var shop := _rng.randi_range(0, 2)
	for i in count:
		var x := -float(i) * M
		# A new building every four modules
		_paint = colours[(i / 4) % colours.size()]
		var kind: String = WINDOWS[(i / 2 + shop) % WINDOWS.size()]
		var door := i % 4 == shop
		for f in high:
			var y := f * M
			var t := at * Transform3D(Basis(), Vector3(x, y, 0))
			if f == 0 and door:
				_put(KIT, "wall_door_centered_large_01", t)
				_put(KIT, "door_centered_large_01", t)
				_put(KIT, "dado_door_centered_large_01", t)
			else:
				var k := "03" if f == high - 1 else ("01" if f < 2 else "02")
				if kind == "offset_small":
					k = "05" if f == high - 1 else ("01" if f < 2 else "03")
				_put(KIT, "wall_window_%s_%s" % [kind, k], t)
				_put(KIT, "window_%s_%s" % [kind, k], t)
				if f == 0:
					_put(KIT, "dado_standard_standard_01", t)
				_room(t, _rng.randf() < lit_windows)
			if f == 0 or f == high - 2:
				_put(KIT, "cornice_standard_standard_01", t * Transform3D(Basis(), Vector3(0, M - 0.1, 0)))
			if i % 2 == 0 and f > 0 and _rng.randf() < 0.16:
				var a := _put("exterior_aircon_unit", ["exterior_aircon_unit", "exterior_aircon_unit_rusted"][_rng.randi() % 2], t * Transform3D(Basis(), Vector3(0.05, 0.5, 0.24)))
				if a: a.scale = Vector3.ONE * 0.85
		_put(KIT, "crown_standard_standard_01", at * Transform3D(Basis(), Vector3(x, high * M, 0)))
	# Body of the block behind the façade: no light leaks through the walls
	var b := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(count * M, high * M + 0.4, 9.0)
	b.mesh = box
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.16, 0.15, 0.14)
	b.material_override = dark
	b.transform = at * Transform3D(Basis(), Vector3(-count * M / 2.0, high * M / 2.0, -5.6))
	_place.add_child(b)

var _room_mesh := QuadMesh.new()
## What one sees behind a window: a lit room in a warm or cold light, or the dark.
func _room(t: Transform3D, lit: bool) -> void:
	_room_mesh.size = Vector2(2.7, 2.3)
	var q := MeshInstance3D.new()
	q.mesh = _room_mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.02, 0.02, 0.025)
	if lit:
		m.emission_enabled = true
		m.emission = [Color(1.0, 0.62, 0.30), Color(1.0, 0.72, 0.44), Color(1.0, 0.55, 0.24), Color(0.72, 0.84, 1.0)][_rng.randi() % 4]
		m.emission_energy_multiplier = _rng.randf_range(0.6, 1.9)
		m.emission_texture = load("res://room.tres")
	q.material_override = m
	q.transform = t * Transform3D(Basis(), Vector3(-M / 2, 1.3, -0.7))
	_place.add_child(q)

func _ground_part(size: Vector3, at: Vector3, tex: String, tile: float, shade: float, wet: float) -> void:
	var g := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	g.mesh = b
	g.position = at
	var m := ShaderMaterial.new()
	m.shader = load("res://wet_ground.gdshader")
	for k in ["col", "nor", "rough", "ao"]:
		m.set_shader_parameter(k, load("res://assets/tex/%s_%s.jpg" % [tex, k]))
	m.set_shader_parameter("pools", load("res://pools.tres"))
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("shade", shade)
	m.set_shader_parameter("wetness", wet)
	g.material_override = m
	_place.add_child(g)

func _ground() -> void:
	var l := modules * M + 8.0
	_ground_part(Vector3(60, 0.4, l + 40), Vector3(0, -0.2, 0.0 - l / 2 + 10), "asphalt_02", 3.2, 0.8, wetness)
	for s in [-1.0, 1.0]:
		_ground_part(Vector3(FRONT - ROAD, 0.3, l), Vector3(s * (FRONT + ROAD) / 2, 0.0, 7.0 - l / 2), "concrete_pavement", 2.4, 0.85, wetness * 0.8)
		var kerb := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = Vector3(0.16, 0.32, l)
		kerb.mesh = b
		kerb.position = Vector3(s * (ROAD - 0.06), 0.0, 7.0 - l / 2)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.33, 0.32, 0.30)
		m.roughness = 0.45
		kerb.material_override = m
		_place.add_child(kerb)
	# Worn line in the middle of the road
	var z := 5.0
	while z > -l:
		var q := MeshInstance3D.new()
		var p := PlaneMesh.new()
		p.size = Vector2(0.13, 2.0)
		q.mesh = p
		q.position = Vector3(0, 0.004, z)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.55, 0.54, 0.50, 0.55)
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.3
		q.material_override = m
		_place.add_child(q)
		z -= 5.0

func _lamps() -> void:
	var i := 0
	var z := 0.5
	while z > -modules * M + 2.0:
		var s := -1.0 if i % 2 == 0 else 1.0
		var n := _model("street_lamp_01", Vector3(s * (ROAD + 0.45), 0.15, z), 90.0)
		for g: MeshInstance3D in n.find_children("*", "MeshInstance3D", true, false):
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for k in g.mesh.get_surface_count():
				var a := g.mesh.surface_get_material(k)
				if a and a.resource_name.ends_with("_glass"):
					var p := StandardMaterial3D.new()
					p.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
					p.albedo_color = Color(1.0, 0.86, 0.68, 0.3)
					p.emission_enabled = true
					p.emission = Color(1.0, 0.76, 0.48)
					p.emission_energy_multiplier = 1.6
					g.set_surface_override_material(k, p)
				if a and a.resource_name.ends_with("_bulb"):
					var e := StandardMaterial3D.new()
					e.emission_enabled = true
					e.emission = Color(1.0, 0.80, 0.56)
					e.emission_energy_multiplier = 14.0
					g.set_surface_override_material(k, e)
		var l := OmniLight3D.new()
		l.light_color = Color(1.0, 0.78, 0.55)
		l.light_energy = 5.5
		l.omni_range = 13.0
		l.omni_attenuation = 1.3
		l.light_size = 0.12
		l.shadow_enabled = i < 4
		l.light_volumetric_fog_energy = 1.6
		l.position = Vector3(s * (ROAD + 0.45), 3.7, z)
		_place.add_child(l)
		z -= 7.5
		i += 1

func _things() -> void:
	var e := ROAD + 0.5
	_model("covered_car", Vector3(-ROAD + 1.15, 0, -4.6), 1.5)
	_model("covered_car", Vector3(ROAD - 1.15, 0, -14.5), 181.0)
	_model("covered_car", Vector3(-ROAD + 1.15, 0, -21.0), -1.0)
	_model("water_manhole_cover", Vector3(0.9, -0.02, -1.6), 20.0)
	_model("water_manhole_cover", Vector3(-0.6, -0.02, -12.0), 75.0)
	_model("utility_box_01", Vector3(FRONT - 0.45, 0.15, -3.4), -90.0)
	if clutter > 0.0:
		_only(_model("fire_hydrant", Vector3(e + 0.2, 0.15, -2.4), -80.0), "aged", false)
		_model("metal_trash_can", Vector3(-FRONT + 0.7, 0.15, -1.7), 92.0)
		for q: Array in [[-6.75, -0.35, 20.0], [-6.5, -0.85, 140.0], [6.9, -5.2, 60.0], [6.7, -5.7, 200.0], [-6.8, -12.2, 80.0]]:
			_model("trashbag", Vector3(q[0], 0.15, q[1]), q[2], 1.15)
		_model("cardboard_box_01", Vector3(-6.3, 0.15, -2.75), 35.0, 1.2)
		_model("planter_box_01", Vector3(FRONT - 0.5, 0.15, -8.0), 90.0)
		for i in 3:
			_model("concrete_road_barrier", Vector3(-1.9 + i * 1.75, 0, -modules * M + 1.0), 4.0 * i - 3.0)
