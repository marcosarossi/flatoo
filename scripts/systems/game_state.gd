extends Node
## Autoload: estado global del nivel, menú elegido, ruido, cobertura y puntaje.

signal noise_emitted(position: Vector2, radius: float, kind: StringName)
signal cover_announced(source: String, lead: float)
signal level_ended(won: bool, reason: String)

const MAX_PRESSURE := 100.0
## Unidades de presión que hay que soltar para ganar.
const GOAL_UNITS := 150.0
const LEVEL_TIME := 180.0
const MAX_FOODS := 3

var selected_foods: Array[FoodData] = []
var stats: Dictionary = _zero_stats()

var pressure := 0.0
var suspicion := 0.0
var score := 0
var is_dirty := false
var released_total := 0.0
var clean_released := 0.0
var covered_released := 0.0
var perfect_covers := 0
var scapegoats := 0
var mysteries := 0
var mystery_points := 0
var time_left := LEVEL_TIME
var ended := false
var cover_source := ""
var _cover_until := 0.0


func _ready() -> void:
	_setup_input()


static func _zero_stats() -> Dictionary:
	return {"noise": 0, "smell": 0, "duration": 0, "pressure": 0, "stain": 0,
		"pressure_mult": 1.0, "turbo": false}


func reset_level_state() -> void:
	pressure = 0.0
	suspicion = 0.0
	score = 0
	is_dirty = false
	released_total = 0.0
	clean_released = 0.0
	covered_released = 0.0
	perfect_covers = 0
	scapegoats = 0
	mysteries = 0
	mystery_points = 0
	time_left = LEVEL_TIME
	ended = false
	cover_source = ""
	_cover_until = 0.0


func set_menu(foods: Array) -> void:
	selected_foods.assign(foods)
	stats = compute_stats(selected_foods)


## Suma los valores del menú y los recorta a 0–5. Aplica combinaciones especiales.
func compute_stats(foods: Array) -> Dictionary:
	var s := _zero_stats()
	var ids: Array = []
	for f in foods:
		var food := f as FoodData
		s["noise"] += food.noise
		s["smell"] += food.smell
		s["duration"] += food.duration
		s["pressure"] += food.pressure
		s["stain"] += food.stain
		ids.append(food.id)
	for k in ["noise", "smell", "duration", "pressure", "stain"]:
		s[k] = clampi(s[k], 0, 5)
	if ids.has(&"gaseosa") and ids.has(&"porotos"):
		s["pressure_mult"] = 2.0
		s["turbo"] = true
	return s


# --- Tiempo / cobertura -------------------------------------------------

func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


func start_cover(source: String, duration: float) -> void:
	_cover_until = _now() + duration
	cover_source = source


func is_cover_active() -> bool:
	return _now() < _cover_until


func announce_cover(source: String, lead: float) -> void:
	cover_announced.emit(source, lead)


func emit_noise(pos: Vector2, radius: float, kind: StringName) -> void:
	noise_emitted.emit(pos, radius, kind)


# --- Puntaje ------------------------------------------------------------

func register_release(amount: float) -> void:
	released_total += amount
	if suspicion < 50.0:
		clean_released += amount
	if is_cover_active():
		covered_released += amount


## Un NPC olió gas y nunca supo de dónde salió.
func register_mystery(points: int) -> void:
	mysteries += 1
	mystery_points += points


func end_level(won: bool, reason: String) -> void:
	if ended:
		return
	ended = true
	level_ended.emit(won, reason)


## Devuelve {won, score, stars, lines: Array[[label, texto]]}.
func compute_result(won: bool) -> Dictionary:
	var lines: Array = []
	var base := clean_released * 10.0
	lines.append(["Gas liberado sin ser detectado (%d u.)" % int(clean_released), int(base)])
	var mult := minf(1.0 + 0.25 * perfect_covers, 2.5)
	lines.append(["Cobertura perfecta ×%d (multiplicador ×%.2f)" % [perfect_covers, mult], 0])
	var total := base * mult
	lines[1][1] = int(total - base)
	if scapegoats > 0:
		var b := 150 * scapegoats
		lines.append(["Chivo expiatorio ×%d" % scapegoats, b])
		total += b
	if mysteries > 0:
		lines.append(["Misterio olfativo ×%d (¿quién fue?)" % mysteries, mystery_points])
		total += mystery_points
	if won:
		if int(stats["smell"]) >= 4:
			lines.append(["Silencioso pero letal", 200])
			total += 200
		var calm := int(200.0 * (1.0 - suspicion / 100.0))
		lines.append(["Cara de nada", calm])
		total += calm
		var tb := int(time_left * 2.0)
		lines.append(["Tiempo restante", tb])
		total += tb
	score = int(total)
	var stars := 0
	if won:
		stars = 1
		if score >= 1500:
			stars += 1
		if score >= 2500:
			stars += 1
	return {"won": won, "score": score, "stars": stars, "lines": lines}


# --- Input --------------------------------------------------------------

func _setup_input() -> void:
	_bind(&"move_left", [KEY_A, KEY_LEFT])
	_bind(&"move_right", [KEY_D, KEY_RIGHT])
	_bind(&"move_up", [KEY_W, KEY_UP])
	_bind(&"move_down", [KEY_S, KEY_DOWN])
	_bind(&"run", [KEY_SHIFT])
	_bind(&"release", [KEY_SPACE])
	_bind(&"hold", [KEY_C])
	_bind(&"cough", [KEY_X])
	_bind(&"interact", [KEY_E])
	_bind(&"rotate_prop", [KEY_R])


func _bind(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)
