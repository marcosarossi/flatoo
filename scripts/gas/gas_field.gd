class_name GasField
extends Node2D
## Grilla de densidad de gas con advección (viento) y difusión.
## Asume que el nodo está en el origen (0,0) del mundo.

const CELL := 16
const STEP := 1.0 / 20.0
const DIFFUSION := 0.12
const MIN_VISIBLE := 0.02
const MIN_SMELL := 0.03

var w := 0
var h := 0
var dens := PackedFloat32Array()
var solid := PackedByteArray()
## Factor de conservación por paso (1.0 = sin sumidero). Ventanas abiertas lo bajan.
var sink := PackedFloat32Array()
var wind := PackedVector2Array()
var decay_per_sec := 0.1
var base_wind := Vector2.ZERO
var total_mass := 0.0

var _tmp := PackedFloat32Array()
var _base_target := Vector2.ZERO
var _wind_timer := 0.0
var _acc := 0.0
var _image: Image
var _texture: ImageTexture
var _has_gas := false
var _bbox := Rect2i()
var _img_rect := Rect2i()


func setup(size_px: Vector2i, duration_stat: int) -> void:
	w = ceili(size_px.x / float(CELL))
	h = ceili(size_px.y / float(CELL))
	var n := w * h
	dens.resize(n)
	dens.fill(0.0)
	_tmp.resize(n)
	_tmp.fill(0.0)
	solid.resize(n)
	solid.fill(0)
	sink.resize(n)
	sink.fill(1.0)
	wind.resize(n)
	decay_per_sec = maxf(0.04, 0.22 - duration_stat * 0.035)
	_image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_to_group("gas_field")


# --- API pública --------------------------------------------------------

func set_solid_rect(rect: Rect2, is_solid: bool) -> void:
	for i in _cells_in_rect(rect):
		solid[i] = 1 if is_solid else 0
		if is_solid:
			dens[i] = 0.0


## rate > 0: sumidero (ventana abierta); 0 lo quita.
func set_sink_rect(rect: Rect2, rate: float) -> void:
	var keep := exp(-rate * STEP) if rate > 0.0 else 1.0
	for i in _cells_in_rect(rect):
		sink[i] = keep


func emit(pos: Vector2, mass: float) -> void:
	var cx := clampi(int(pos.x / CELL), 0, w - 1)
	var cy := clampi(int(pos.y / CELL), 0, h - 1)
	var cells: Array[int] = []
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if dx * dx + dy * dy > 5:
				continue
			var x := cx + dx
			var y := cy + dy
			if x < 0 or y < 0 or x >= w or y >= h:
				continue
			var i := y * w + x
			if solid[i] == 0:
				cells.append(i)
	if cells.is_empty():
		return
	var per := mass / cells.size()
	for i in cells:
		dens[i] += per
	var r := Rect2i(cx - 3, cy - 3, 7, 7)
	_bbox = _bbox.merge(r) if _has_gas else r
	_has_gas = true


## Densidad máxima en un área alrededor de pos (el «olfato» de un NPC).
func get_density_area(pos: Vector2, radius_px: float) -> float:
	var r := clampi(int(radius_px / CELL), 0, 6)
	var cx := clampi(int(pos.x / CELL), 0, w - 1)
	var cy := clampi(int(pos.y / CELL), 0, h - 1)
	var best := 0.0
	for y in range(maxi(cy - r, 0), mini(cy + r, h - 1) + 1):
		for x in range(maxi(cx - r, 0), mini(cx + r, w - 1) + 1):
			best = maxf(best, dens[y * w + x])
	return best


func find_densest(pos: Vector2, radius_px: float, fallback: Vector2) -> Vector2:
	var r := int(radius_px / CELL)
	var cx := clampi(int(pos.x / CELL), 0, w - 1)
	var cy := clampi(int(pos.y / CELL), 0, h - 1)
	var best := MIN_SMELL
	var best_pos := fallback
	for y in range(maxi(cy - r, 0), mini(cy + r, h - 1) + 1):
		for x in range(maxi(cx - r, 0), mini(cx + r, w - 1) + 1):
			var d := dens[y * w + x]
			if d > best:
				best = d
				best_pos = Vector2((x + 0.5) * CELL, (y + 0.5) * CELL)
	return best_pos


# --- Simulación ---------------------------------------------------------

func _process(delta: float) -> void:
	_acc += delta
	if _acc > STEP * 3.0:
		_acc = STEP
	var stepped := false
	while _acc >= STEP:
		_step(STEP)
		_acc -= STEP
		stepped = true
	if stepped:
		_update_image()
		queue_redraw()


func _step(dt: float) -> void:
	_wind_timer -= dt
	if _wind_timer <= 0.0:
		_wind_timer = randf_range(5.0, 10.0)
		_base_target = Vector2.from_angle(randf() * TAU) * randf_range(0.0, 18.0)
	base_wind = base_wind.move_toward(_base_target, 6.0 * dt)
	if not _has_gas:
		return
	wind.fill(base_wind)
	for s in get_tree().get_nodes_in_group("wind_sources"):
		_apply_source(s as WindSource)

	var x0 := maxi(_bbox.position.x - 3, 0)
	var x1 := mini(_bbox.end.x + 3, w - 1)
	var y0 := maxi(_bbox.position.y - 3, 0)
	var y1 := mini(_bbox.end.y + 3, h - 1)

	# Advección (hacia atrás, bilineal).
	_tmp = dens.duplicate()
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var i := y * w + x
			if solid[i] == 1:
				continue
			var u := wind[i] * (dt / CELL)
			if u.x * u.x + u.y * u.y < 0.000001:
				continue
			var d := dens[i]
			var fx := clampf(x - u.x, 0.0, w - 1.001)
			var fy := clampf(y - u.y, 0.0, h - 1.001)
			var ix := int(fx)
			var iy := int(fy)
			var tx := fx - ix
			var ty := fy - iy
			var j := iy * w + ix
			var a := d if solid[j] == 1 else dens[j]
			var b := d if solid[j + 1] == 1 else dens[j + 1]
			var c := d if solid[j + w] == 1 else dens[j + w]
			var e := d if solid[j + w + 1] == 1 else dens[j + w + 1]
			_tmp[i] = lerpf(lerpf(a, b, tx), lerpf(c, e, tx), ty)

	# Difusión + disipación + sumideros.
	var keep := exp(-decay_per_sec * dt)
	var mass := 0.0
	var minx := w
	var maxx := -1
	var miny := h
	var maxy := -1
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			var i := y * w + x
			if solid[i] == 1:
				dens[i] = 0.0
				continue
			var d := _tmp[i]
			var l := d if x == 0 or solid[i - 1] == 1 else _tmp[i - 1]
			var r := d if x == w - 1 or solid[i + 1] == 1 else _tmp[i + 1]
			var up := d if y == 0 or solid[i - w] == 1 else _tmp[i - w]
			var dn := d if y == h - 1 or solid[i + w] == 1 else _tmp[i + w]
			d += DIFFUSION * (l + r + up + dn - 4.0 * d)
			d *= keep * sink[i]
			if d < 0.0005:
				d = 0.0
			dens[i] = d
			if d > 0.0:
				mass += d
				minx = mini(minx, x)
				maxx = maxi(maxx, x)
				miny = mini(miny, y)
				maxy = maxi(maxy, y)
	total_mass = mass
	_has_gas = maxx >= 0
	if _has_gas:
		_bbox = Rect2i(minx, miny, maxx - minx + 1, maxy - miny + 1)


func _apply_source(src: WindSource) -> void:
	if src == null or not src.enabled:
		return
	var p := src.global_position
	var rr := src.wind_range
	var cx0 := clampi(int((p.x - rr) / CELL), 0, w - 1)
	var cx1 := clampi(int((p.x + rr) / CELL), 0, w - 1)
	var cy0 := clampi(int((p.y - rr) / CELL), 0, h - 1)
	var cy1 := clampi(int((p.y + rr) / CELL), 0, h - 1)
	for y in range(cy0, cy1 + 1):
		for x in range(cx0, cx1 + 1):
			wind[y * w + x] += src.wind_at(Vector2((x + 0.5) * CELL, (y + 0.5) * CELL))


func _cells_in_rect(rect: Rect2) -> Array[int]:
	var out: Array[int] = []
	var x0 := clampi(int(rect.position.x / CELL), 0, w - 1)
	var x1 := clampi(ceili(rect.end.x / CELL) - 1, 0, w - 1)
	var y0 := clampi(int(rect.position.y / CELL), 0, h - 1)
	var y1 := clampi(ceili(rect.end.y / CELL) - 1, 0, h - 1)
	for y in range(y0, y1 + 1):
		for x in range(x0, x1 + 1):
			out.append(y * w + x)
	return out


# --- Dibujo -------------------------------------------------------------

func _color_for(d: float) -> Color:
	if d < MIN_VISIBLE:
		return Color(0, 0, 0, 0)
	var t := clampf(d / 1.2, 0.0, 1.0)
	var c := Color(0.55, 0.85, 0.30).lerp(Color(0.38, 0.27, 0.06), t)
	c.a = clampf(0.15 + d * 0.7, 0.0, 0.8)
	return c


func _update_image() -> void:
	var cur := Rect2i()
	if _has_gas:
		cur = _bbox.grow(1)
	var r := cur
	if _img_rect.has_area():
		r = cur.merge(_img_rect) if cur.has_area() else _img_rect
	if not r.has_area():
		return
	var x0 := maxi(r.position.x, 0)
	var x1 := mini(r.end.x, w)
	var y0 := maxi(r.position.y, 0)
	var y1 := mini(r.end.y, h)
	for y in range(y0, y1):
		for x in range(x0, x1):
			_image.set_pixel(x, y, _color_for(dens[y * w + x]))
	_texture.update(_image)
	_img_rect = cur


func _draw() -> void:
	if _texture != null:
		draw_texture_rect(_texture, Rect2(0, 0, w * CELL, h * CELL), false)
