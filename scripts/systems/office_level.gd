class_name OfficeLevel
extends Node2D
## Escenario de la oficina (prototipo gris). Se arma por código.

signal finished(won: bool, reason: String)

const FLOOR_RECT := Rect2(64, 64, 1792, 952)
const WINDOW_RECT := Rect2(1400, 0, 240, 64)
const PRINTER_POS := Vector2(1780, 760)

var gas: GasField
var player: Player
var npcs: Array[Npc] = []
var hud: Hud

var _blocks: Array = []  # {rect, color, label}
var _printer_timer := 14.0
var _printer_pending := -1.0


func _projection() -> Transform2D:
	Sprites.sprite_scale = 1.0
	return Transform2D.IDENTITY


func _ready() -> void:
	Sprites.projection = _projection()
	GameState.reset_level_state()
	GameState.level_ended.connect(_on_level_ended)
	gas = GasField.new()
	gas.setup(Vector2i(1920, 1080), int(GameState.stats["duration"]))
	gas.z_index = 5
	add_child(gas)
	_build_blocks()
	_build_props()
	_build_actors()
	hud = Hud.new()
	hud.setup(player)
	add_child(hud)


func _add_block(rect: Rect2, color: Color, layer: int, gas_solid: bool, label := "") -> void:
	var body := StaticBody2D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	body.position = rect.get_center()
	var shape := CollisionShape2D.new()
	var rs := RectangleShape2D.new()
	rs.size = rect.size
	shape.shape = rs
	body.add_child(shape)
	add_child(body)
	if gas_solid:
		gas.set_solid_rect(rect, true)
	_blocks.append({"rect": rect, "color": color, "label": label})


func _build_blocks() -> void:
	var wall := Color(0.25, 0.25, 0.3)
	# Paredes exteriores (la del norte se parte para la ventana).
	_add_block(Rect2(0, 0, 1400, 64), wall, 1, true)
	_add_block(Rect2(1640, 0, 280, 64), wall, 1, true)
	_add_block(WINDOW_RECT, Color(0.7, 0.9, 1.0), 1, false)
	_add_block(Rect2(0, 1016, 1920, 64), wall, 1, true)
	_add_block(Rect2(0, 64, 64, 952), wall, 1, true)
	_add_block(Rect2(1856, 64, 64, 952), wall, 1, true)
	# Tabique de la sala de reuniones (con salida al sur).
	_add_block(Rect2(1120, 64, 40, 560), wall, 1, true)
	# Muebles (bloquean el paso, no el gas).
	var wood := Color(0.6, 0.45, 0.3)
	_add_block(Rect2(160, 280, 200, 90), wood, 8, false, "Escritorio")
	_add_block(Rect2(460, 280, 200, 90), wood, 8, false, "Escritorio")
	_add_block(Rect2(760, 280, 200, 90), wood, 8, false, "Escritorio")
	_add_block(Rect2(1300, 300, 360, 140), Color(0.5, 0.38, 0.25), 8, false, "Mesa de reuniones")
	_add_block(Rect2(PRINTER_POS - Vector2(30, 30), Vector2(60, 60)), Color(0.7, 0.7, 0.75), 8, false, "Impresora")


func _build_props() -> void:
	var win := OfficeWindow.new()
	add_child(win)
	win.setup(gas, WINDOW_RECT, false)
	var fan := Fan.new()
	fan.position = Vector2(560, 640)
	add_child(fan)


func _build_actors() -> void:
	player = Player.new()
	player.gas = gas
	player.position = Vector2(300, 900)
	add_child(player)
	_add_npc(preload("res://data/npc_types/senora.tres"), Vector2(300, 480),
		PackedVector2Array([Vector2(300, 480), Vector2(900, 480), Vector2(900, 760), Vector2(300, 760)]), 0.0)
	_add_npc(preload("res://data/npc_types/jefe.tres"), Vector2(1000, 190),
		PackedVector2Array(), PI / 2.0)
	_add_npc(preload("res://data/npc_types/pasante.tres"), Vector2(1250, 780),
		PackedVector2Array([Vector2(1250, 780), Vector2(1700, 780), Vector2(1700, 900), Vector2(1250, 900)]), 0.0)


func _add_npc(t: NpcType, pos: Vector2, wps: PackedVector2Array, angle: float) -> void:
	var n := Npc.new()
	n.setup(t, gas, player, wps, angle)
	n.position = pos
	add_child(n)
	npcs.append(n)


func _process(delta: float) -> void:
	if GameState.ended:
		return
	GameState.time_left -= delta
	var s := 0.0
	for n in npcs:
		s = maxf(s, n.suspicion)
	GameState.suspicion = s
	_update_printer(delta)
	if GameState.released_total >= GameState.GOAL_UNITS:
		GameState.end_level(true, "¡Disimulo perfecto! Nadie sospechó de vos.")
	elif GameState.time_left <= 0.0:
		GameState.end_level(false, "Se acabó el tiempo y todavía te quedaba presión.")


func _update_printer(delta: float) -> void:
	_printer_timer -= delta
	if _printer_timer <= 0.0:
		_printer_timer = 28.0
		_printer_pending = 1.0
		GameState.announce_cover("Impresora", 1.0)
	if _printer_pending > 0.0:
		_printer_pending -= delta
		if _printer_pending <= 0.0:
			GameState.start_cover("impresora", 3.5)
			GameState.emit_noise(PRINTER_POS, 700.0, &"ambiente")


func _on_level_ended(won: bool, reason: String) -> void:
	await get_tree().create_timer(1.0 if won else 1.8).timeout
	finished.emit(won, reason)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 1920, 1080), Color(0.12, 0.12, 0.15))
	draw_rect(FLOOR_RECT, Color(0.80, 0.80, 0.83))
	var x := FLOOR_RECT.position.x
	while x <= FLOOR_RECT.end.x:
		draw_line(Vector2(x, FLOOR_RECT.position.y), Vector2(x, FLOOR_RECT.end.y), Color(0, 0, 0, 0.06), 1.0)
		x += 128.0
	var y := FLOOR_RECT.position.y
	while y <= FLOOR_RECT.end.y:
		draw_line(Vector2(FLOOR_RECT.position.x, y), Vector2(FLOOR_RECT.end.x, y), Color(0, 0, 0, 0.06), 1.0)
		y += 128.0
	for b in _blocks:
		var r: Rect2 = b["rect"]
		draw_rect(r, b["color"])
		var label: String = b["label"]
		if label != "":
			draw_string(ThemeDB.fallback_font, r.position + Vector2(8, 22), label,
				HORIZONTAL_ALIGNMENT_LEFT, r.size.x - 8.0, 16, Color(0, 0, 0, 0.6))
