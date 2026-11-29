class_name MenuScreen
extends Control
## Menú previo: elegí hasta 3 comidas antes del nivel.

signal start_requested
signal start_iso_requested

const FOOD_PATHS := [
	"res://data/foods/gaseosa.tres",
	"res://data/foods/porotos.tres",
	"res://data/foods/huevo.tres",
	"res://data/foods/agua.tres",
]

var _foods: Array[FoodData] = []
var _buttons: Array[Button] = []
var _summary: Label
var _play: Button
var _play_iso: Button


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.13, 0.15, 0.2)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)

	box.add_child(_title("Gas Sigiloso", 64))
	box.add_child(_title("Oficina · soltá %d unidades de presión sin que te descubran" % int(GameState.GOAL_UNITS), 24))
	box.add_child(_title("Elegí hasta %d comidas para el menú:" % GameState.MAX_FOODS, 28))

	for p in FOOD_PATHS:
		var f := load(p) as FoodData
		_foods.append(f)
		var b := Button.new()
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(1000, 72)
		var ico := Sprites.get_tex("res://art/ui/ico_%s.svg" % f.id)
		if ico != null:
			b.icon = ico
			b.expand_icon = true
			b.add_theme_constant_override("icon_max_width", 56)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 22)
		b.text = "%s   —   Ruido %d · Olor %d · Duración %d · Presión %d · Mancha %d\n%s" % [
			f.display_name, f.noise, f.smell, f.duration, f.pressure, f.stain, f.note]
		b.set_pressed_no_signal(GameState.selected_foods.has(f))
		b.toggled.connect(_on_toggled)
		box.add_child(b)
		_buttons.append(b)

	_summary = _title("", 24)
	box.add_child(_summary)
	_play = Button.new()
	_play.text = "Jugar"
	_play.custom_minimum_size = Vector2(300, 64)
	_play.add_theme_font_size_override("font_size", 32)
	_play.pressed.connect(func() -> void: start_requested.emit())
	box.add_child(_play)
	_play_iso = Button.new()
	_play_iso.text = "Jugar (isométrico)"
	_play_iso.custom_minimum_size = Vector2(300, 64)
	_play_iso.add_theme_font_size_override("font_size", 32)
	_play_iso.pressed.connect(func() -> void: start_iso_requested.emit())
	box.add_child(_play_iso)
	box.add_child(_title("WASD mover · Shift correr · Espacio soltar (mantené = más) · C aguantar · X toser · E usar · R girar", 18))
	_refresh()


func _title(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	return l


func _on_toggled(_pressed: bool) -> void:
	var count := 0
	for b in _buttons:
		if b.button_pressed:
			count += 1
	if count > GameState.MAX_FOODS:
		# Deshace el último toque.
		for b in _buttons:
			if b.has_focus() and b.button_pressed:
				b.set_pressed_no_signal(false)
	_refresh()


func _refresh() -> void:
	var chosen: Array = []
	for i in _buttons.size():
		if _buttons[i].button_pressed:
			chosen.append(_foods[i])
	GameState.set_menu(chosen)
	var s: Dictionary = GameState.stats
	_summary.text = "Total → Ruido %d · Olor %d · Duración %d · Presión %d · Mancha %d%s" % [
		s["noise"], s["smell"], s["duration"], s["pressure"], s["stain"],
		"   ¡TURBO! (presión ×2)" if s["turbo"] else ""]
	_play.disabled = chosen.is_empty()
	_play_iso.disabled = chosen.is_empty()
