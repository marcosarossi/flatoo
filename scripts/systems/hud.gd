class_name Hud
extends CanvasLayer
## HUD de nivel: presión, sospecha, aguante, objetivo, ropa, tiempo y avisos.

var player: Player

var _pressure: ProgressBar
var _suspicion: ProgressBar
var _hold: ProgressBar
var _goal: ProgressBar
var _clothes: Label
var _time: Label
var _prompt: Label
var _announce: Label
var _cover: Label
var _announce_left := 0.0


func setup(p: Player) -> void:
	player = p


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var box := VBoxContainer.new()
	box.position = Vector2(84, 72)
	box.add_theme_constant_override("separation", 4)
	root.add_child(box)
	_pressure = _row(box, "Presión", Color(0.9, 0.55, 0.15), GameState.MAX_PRESSURE)
	_suspicion = _row(box, "Sospecha", Color(0.85, 0.2, 0.2), 100.0)
	_hold = _row(box, "Aguante", Color(0.3, 0.6, 0.95), 1.0)
	_goal = _row(box, "Liberado", Color(0.3, 0.75, 0.35), GameState.GOAL_UNITS)
	_clothes = _label(root, Vector2(84, 190), 20, Color.WHITE)

	_time = _label(root, Vector2(1700, 76), 44, Color.WHITE)
	_prompt = _label(root, Vector2(700, 960), 26, Color(1, 1, 0.6))
	_announce = _label(root, Vector2(640, 110), 40, Color(1, 0.85, 0.2))
	_cover = _label(root, Vector2(84, 220), 22, Color(0.5, 1, 0.5))

	var menu := ", ".join(GameState.selected_foods.map(func(f: FoodData) -> String: return f.display_name))
	_label(root, Vector2(84, 1022), 20, Color(1, 1, 1)).text = "Menú: " + menu
	_label(root, Vector2(1100, 1022), 18, Color(0.85, 0.85, 0.85)).text = \
		"WASD mover · Shift correr · Espacio soltar · C aguantar · X toser · E usar · R girar"

	GameState.cover_announced.connect(_on_announce)


func _row(parent: Control, title: String, color: Color, max_value: float) -> ProgressBar:
	var h := HBoxContainer.new()
	var l := Label.new()
	l.text = title
	l.custom_minimum_size = Vector2(110, 0)
	l.add_theme_color_override("font_color", Color.WHITE)
	h.add_child(l)
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(280, 20)
	bar.show_percentage = false
	bar.max_value = max_value
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0, 0, 0, 0.5)
	bar.add_theme_stylebox_override("background", bg)
	h.add_child(bar)
	parent.add_child(h)
	return bar


func _label(parent: Control, pos: Vector2, size: int, color: Color) -> Label:
	var l := Label.new()
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	parent.add_child(l)
	return l


func _on_announce(source: String, lead: float) -> void:
	_announce.text = "¡%s en %d s!" % [source, int(ceil(lead))]
	_announce_left = 2.5


func _process(delta: float) -> void:
	_pressure.value = GameState.pressure
	_suspicion.value = GameState.suspicion
	_hold.value = player.hold_energy if player else 0.0
	_goal.value = GameState.released_total
	_clothes.text = "Ropa: MANCHADA" if GameState.is_dirty else "Ropa: limpia"
	var t := maxf(GameState.time_left, 0.0)
	_time.text = "%d:%02d" % [floori(t / 60.0), int(t) % 60]
	_prompt.text = ("E: " + str(player.nearby.call("prompt"))) if (player and player.nearby) else ""
	_announce_left -= delta
	_announce.visible = _announce_left > 0.0
	_cover.visible = GameState.is_cover_active()
	_cover.text = "COBERTURA: " + GameState.cover_source
