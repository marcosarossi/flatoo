class_name Npc
extends CharacterBody2D
## NPC: huele, escucha y mira. Estados: tranquilo → olfatea → busca culpable → acusa.

enum State { CALM, SNIFF, SEARCH, ACCUSE }

const SMELL_GAIN := 12.0

var npc_type: NpcType
var gas: GasField
var player: Player
var waypoints := PackedVector2Array()
var state := State.CALM
var suspicion := 0.0
var facing_angle := 0.0

var _target_angle := 0.0
var _base_angle := 0.0
var _search_base := 0.0
var _state_time := 0.0
var _look_timer := 0.0
var _wp_index := 0
var _wait := 0.0
var _stuck := 0.0
var _t := 0.0
var _cloud_center := Vector2.ZERO
## Si te vio soltar gas durante este episodio de olfateo, no hay misterio.
var _saw_player := false
var _quip := ""
var _quip_time := 0.0

const SNIFF_QUIPS := ["¿Hueles eso?", "Mmm... ¿qué es ese olor?", "¿Se murió algo?", "*sniff sniff*", "¿Alguien destapó algo?"]
const SEARCH_QUIPS := ["¿De dónde viene?", "Habrá sido el aire acondicionado...", "Debe ser la cañería", "Miro bajo el escritorio..."]
const MYSTERY_QUIPS := ["Misterio sin resolver", "Habrá sido mi imaginación", "Ya no sé qué pensar", "Seguro fue el gato del vecino"]


func setup(t: NpcType, g: GasField, p: Player, wps: PackedVector2Array, angle: float) -> void:
	npc_type = t
	gas = g
	player = p
	waypoints = wps
	facing_angle = angle
	_target_angle = angle
	_base_angle = angle


func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 8
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	add_to_group("npcs")
	GameState.noise_emitted.connect(_on_noise)


func _nose_pos() -> Vector2:
	return global_position + Vector2.from_angle(facing_angle) * 20.0


func _physics_process(delta: float) -> void:
	if GameState.ended:
		velocity = Vector2.ZERO
		# Todos te miran.
		_target_angle = (player.global_position - global_position).angle()
		facing_angle = lerp_angle(facing_angle, _target_angle, minf(1.0, 7.0 * delta))
		queue_redraw()
		return
	_t += delta
	_state_time += delta
	_look_timer = maxf(0.0, _look_timer - delta)
	_quip_time = maxf(0.0, _quip_time - delta)
	_update_senses(delta)
	_update_state()
	_update_movement(delta)
	facing_angle = lerp_angle(facing_angle, _target_angle, minf(1.0, 7.0 * delta))
	queue_redraw()


# --- Sentidos -----------------------------------------------------------

func _update_senses(delta: float) -> void:
	var dens := gas.get_density_area(_nose_pos(), npc_type.nose_radius)
	if dens > GasField.MIN_SMELL * 2.0:
		suspicion += dens * npc_type.smell_sensitivity * SMELL_GAIN * delta
	else:
		suspicion -= (4.0 if state == State.CALM else 2.0) * delta
	if _can_see_player():
		var vm := 0.4 if npc_type.distracted else 1.0
		if player.releasing:
			_saw_player = true
			suspicion += 70.0 * delta * vm
		elif player.holding:
			suspicion += 5.0 * delta * vm
	suspicion = clampf(suspicion, 0.0, 100.0)


func _can_see_player() -> bool:
	var to := player.global_position - global_position
	if to.length() > npc_type.view_range:
		return false
	if absf(angle_difference(facing_angle, to.angle())) > deg_to_rad(npc_type.view_angle * 0.5):
		return false
	var q := PhysicsRayQueryParameters2D.create(global_position, player.global_position, 1)
	return get_world_2d().direct_space_state.intersect_ray(q).is_empty()


func _on_noise(pos: Vector2, radius: float, kind: StringName) -> void:
	if GameState.ended:
		return
	var d := global_position.distance_to(pos)
	if kind == &"gas":
		if GameState.is_cover_active():
			return
		if d <= radius * npc_type.hearing_mult:
			_look_at(pos, 2.0)
			suspicion = minf(100.0, suspicion + 6.0)
	elif kind == &"tos" or kind == &"tos_abuso":
		if d <= radius:
			_look_at(pos, 1.0)
			if kind == &"tos_abuso":
				suspicion = minf(100.0, suspicion + 10.0)


func _look_at(pos: Vector2, seconds: float) -> void:
	_look_timer = seconds
	_target_angle = (pos - global_position).angle()


# --- Estados ------------------------------------------------------------

func _enter(s: State) -> void:
	state = s
	_state_time = 0.0
	if s == State.SNIFF:
		_cloud_center = _nose_pos()
		_saw_player = false
		_say(SNIFF_QUIPS)
	elif s == State.SEARCH:
		_search_base = facing_angle
		_say(SEARCH_QUIPS)


func _say(options: Array, seconds := 2.2) -> void:
	_quip = options[randi() % options.size()]
	_quip_time = seconds


## Bonus: el NPC olió gas y nunca supo de dónde salió.
func _mystery(points: int) -> void:
	GameState.register_mystery(points)
	_say(MYSTERY_QUIPS, 2.8)


func _update_state() -> void:
	match state:
		State.CALM:
			if suspicion >= 25.0:
				_enter(State.SNIFF)
		State.SNIFF:
			_cloud_center = gas.find_densest(_nose_pos(), 220.0, _cloud_center)
			_target_angle = (_cloud_center - global_position).angle()
			if suspicion >= npc_type.search_threshold and _state_time > 1.0:
				_enter(State.SEARCH)
			elif suspicion < 12.0:
				if not _saw_player:
					_mystery(50)
				_enter(State.CALM)
		State.SEARCH:
			_target_angle = _search_base + sin(_state_time * 3.0) * 1.2
			if _state_time >= npc_type.search_time:
				_resolve_blame()
		State.ACCUSE:
			if _state_time >= 2.5:
				suspicion = 35.0
				_enter(State.CALM)


## Elige culpable entre quienes están cerca de la nube. El más cercano se lleva la culpa.
func _resolve_blame() -> void:
	var cands: Array = [player]
	for n in get_tree().get_nodes_in_group("npcs"):
		if n != self:
			cands.append(n)
	var best: Node2D = null
	var best_w := 0.0
	for c in cands:
		var n2 := c as Node2D
		var d := n2.global_position.distance_to(_cloud_center)
		if d > 450.0:
			continue
		var w := 1000.0 / (d + 60.0)
		if n2 == player:
			if player.is_guilty_pose():
				w *= 1.6
			elif player.holding:
				w *= 1.2
		elif (n2 as Npc).npc_type.guilty_face:
			w *= 1.3
		if w > best_w:
			best_w = w
			best = n2
	if best == null:
		suspicion = 30.0
		_enter(State.CALM)
		if not _saw_player:
			_mystery(100)
		return
	_enter(State.ACCUSE)
	if best == player:
		GameState.end_level(false, "%s te señaló con el dedo." % npc_type.display_name)
	else:
		GameState.scapegoats += 1
		var other := best as Npc
		other.suspicion = minf(100.0, other.suspicion + 20.0)


# --- Movimiento ---------------------------------------------------------

func _update_movement(delta: float) -> void:
	var stationary := waypoints.is_empty() or npc_type.move_speed <= 0.0
	if state != State.CALM or _look_timer > 0.0:
		velocity = Vector2.ZERO
		return
	if stationary:
		_target_angle = _base_angle + sin(_t * 0.6) * 0.7
		velocity = Vector2.ZERO
		return
	if _wait > 0.0:
		_wait -= delta
		velocity = Vector2.ZERO
		return
	var to := waypoints[_wp_index] - global_position
	if to.length() < 12.0:
		_next_waypoint()
		return
	velocity = to.normalized() * npc_type.move_speed
	_target_angle = to.angle()
	move_and_slide()
	if get_real_velocity().length() < 5.0:
		_stuck += delta
		if _stuck > 2.0:
			_next_waypoint()
	else:
		_stuck = 0.0


func _next_waypoint() -> void:
	_wp_index = (_wp_index + 1) % waypoints.size()
	_wait = randf_range(1.0, 2.5)
	_stuck = 0.0


# --- Dibujo -------------------------------------------------------------

## Sprite según estado y hacia dónde mira. Los estados con cara usan la vista de frente
## (salvo olfatear, que también existe de perfil).
func _sprite() -> Texture2D:
	if npc_type.sprite_id == "":
		return null
	var view: String = Sprites.view_for(Vector2.from_angle(facing_angle))[0]
	var anim := "quieto"
	match state:
		State.SNIFF:
			anim = "olfatea"
			if view == "arriba":
				view = "abajo"
		State.SEARCH:
			anim = "busca"
			view = "abajo"
		State.ACCUSE:
			anim = "acusa"
			view = "abajo"
	return Sprites.get_tex("res://art/npcs/npc_%s_%s_%s_01.svg" % [npc_type.sprite_id, anim, view])


func _draw() -> void:
	var cone_col := Color(1.0, 1.0, 0.4, 0.10)
	var glyph := ""
	match state:
		State.SNIFF:
			cone_col = Color(1.0, 0.8, 0.3, 0.16)
			glyph = "?"
		State.SEARCH:
			cone_col = Color(1.0, 0.55, 0.2, 0.20)
			glyph = "?"
		State.ACCUSE:
			cone_col = Color(1.0, 0.2, 0.2, 0.25)
			glyph = "!"
	var half := deg_to_rad(npc_type.view_angle * 0.5)
	var pts := PackedVector2Array([Vector2.ZERO])
	for i in 13:
		pts.append(Vector2.from_angle(facing_angle - half + 2.0 * half * i / 12.0) * npc_type.view_range)
	draw_colored_polygon(pts, cone_col)
	var nose := Vector2.from_angle(facing_angle) * 20.0
	draw_arc(nose, npc_type.nose_radius, 0.0, TAU, 24, Color(0.4, 0.8, 0.4, 0.3), 2.0)
	var tex := _sprite()
	var top := 38.0  # altura sobre el centro donde empiezan barra y globos
	if tex != null:
		var flip: bool = Sprites.view_for(Vector2.from_angle(facing_angle))[1] and tex.resource_path.contains("costado")
		Sprites.draw_character(self, tex, flip)
		top = -Sprites.head_top() + 6.0
	else:
		draw_circle(Vector2.ZERO, 20.0, npc_type.color)
		draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 24, Color(0.1, 0.1, 0.1), 3.0)
		draw_circle(nose * 0.7, 5.0, Color(0.1, 0.1, 0.1))
	draw_rect(Rect2(-24, -top, 48, 6), Color(0, 0, 0, 0.5))
	draw_rect(Rect2(-24, -top, 48.0 * suspicion / 100.0, 6), Color(0.9, 0.25, 0.25))
	if glyph != "":
		draw_string(ThemeDB.fallback_font, Vector2(-9, -top - 12.0), glyph, HORIZONTAL_ALIGNMENT_LEFT, -1, 36,
			Color(0.9, 0.1, 0.1) if glyph == "!" else Color(0.95, 0.7, 0.1))
	if _quip_time > 0.0:
		var f := ThemeDB.fallback_font
		var w := f.get_string_size(_quip, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x
		var r := Rect2(-w * 0.5 - 8.0, -top - 62.0, w + 16.0, 26.0)
		draw_rect(r, Color(1, 1, 1, 0.92))
		draw_rect(r, Color(0.1, 0.1, 0.1), false, 2.0)
		draw_string(f, Vector2(r.position.x + 8.0, r.position.y + 19.0), _quip,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(0.1, 0.1, 0.1))
