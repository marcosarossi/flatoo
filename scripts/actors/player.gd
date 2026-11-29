class_name Player
extends CharacterBody2D
## Protagonista: movimiento 8 direcciones, presión, soltar, aguantar y toser.

const WALK_SPEED := 260.0
const RUN_SPEED := 420.0
const HOLD_DRAIN := 0.25
const HOLD_REGEN := 0.35
const INTERACT_RADIUS := 110.0

var gas: GasField
var hold_energy := 1.0
var holding := false
var releasing := false
var leaking := false
var facing := Vector2.DOWN
var nearby: Node2D = null

var _guilty_until := 0.0
var _hold_exhausted := false
var _hold_time := 0.0
var _noise_timer := 0.0
var _stain_timer := 0.0
var _cough_cd := 0.0
var _cough_times: Array = []
var _release_active := false


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 8
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 18.0
	shape.shape = circle
	add_child(shape)
	add_to_group("player")


func is_guilty_pose() -> bool:
	return releasing or Time.get_ticks_msec() / 1000.0 < _guilty_until


func _physics_process(delta: float) -> void:
	if GameState.ended:
		velocity = Vector2.ZERO
		holding = false
		releasing = false
		queue_redraw()
		return
	var dir := Sprites.screen_to_world(Input.get_vector("move_left", "move_right", "move_up", "move_down"))
	if dir != Vector2.ZERO:
		facing = dir.normalized()
	var running := Input.is_action_pressed("run") and dir != Vector2.ZERO
	_update_hold(delta)
	var speed := RUN_SPEED if running else WALK_SPEED
	if holding:
		speed *= 0.6
	if releasing or leaking:
		speed *= 0.5
	velocity = dir * speed
	move_and_slide()
	_update_pressure(delta, running)
	_update_release(delta)
	_update_cough(delta)
	_update_interaction()
	queue_redraw()


func _update_hold(delta: float) -> void:
	if Input.is_action_pressed("hold") and hold_energy > 0.0 and not _hold_exhausted:
		holding = true
		hold_energy -= HOLD_DRAIN * delta
		if hold_energy <= 0.0:
			hold_energy = 0.0
			_hold_exhausted = true
	else:
		holding = false
		hold_energy = minf(1.0, hold_energy + HOLD_REGEN * delta)
		if hold_energy >= 0.4:
			_hold_exhausted = false


func _update_pressure(delta: float, running: bool) -> void:
	var rate := 1.5 + float(GameState.stats["pressure"]) * 0.8
	rate *= float(GameState.stats["pressure_mult"])
	if running:
		rate *= 1.6
	if holding:
		rate *= 0.25
	GameState.pressure = minf(GameState.MAX_PRESSURE, GameState.pressure + rate * delta)
	if GameState.pressure >= GameState.MAX_PRESSURE and not leaking:
		leaking = true
		var stain := float(GameState.stats["stain"])
		if randf() < minf(0.9, 0.15 + stain * 0.15):
			_stain()


func _update_release(delta: float) -> void:
	var want := (Input.is_action_pressed("release") and GameState.pressure > 0.0) or leaking
	if not want:
		releasing = false
		_release_active = false
		_hold_time = 0.0
		return
	if not _release_active:
		_release_active = true
		_hold_time = 0.0
		_stain_timer = 0.0
		_noise_timer = 0.0
		if GameState.is_cover_active():
			GameState.perfect_covers += 1
	_hold_time += delta
	releasing = true
	_guilty_until = Time.get_ticks_msec() / 1000.0 + 3.0
	var t := clampf(_hold_time / 1.5, 0.0, 1.0)
	var rate := 45.0 if leaking else lerpf(8.0, 40.0, t)
	var amount := minf(rate * delta, GameState.pressure)
	GameState.pressure -= amount
	GameState.register_release(amount)
	var smell := float(GameState.stats["smell"])
	if gas != null:
		gas.emit(global_position - facing * 14.0, amount * (0.15 + smell * 0.1))
	# Ruido: toque corto = poquito y silencioso.
	_noise_timer -= delta
	if _noise_timer <= 0.0:
		_noise_timer = 0.2
		var loud := 1.2 if leaking else lerpf(0.35, 1.0, t)
		var radius := (40.0 + float(GameState.stats["noise"]) * 60.0) * loud
		GameState.emit_noise(global_position, radius, &"gas")
	# Riesgo de mancha: barra muy llena o soltar muy rápido.
	_stain_timer += delta
	if _stain_timer >= 0.5:
		_stain_timer = 0.0
		if (GameState.pressure >= 80.0 or _hold_time > 1.2) \
				and randf() < float(GameState.stats["stain"]) * 0.03:
			_stain()
	if leaking and GameState.pressure <= 50.0:
		leaking = false


func _stain() -> void:
	if GameState.is_dirty:
		return
	GameState.is_dirty = true
	GameState.end_level(false, "¡Te manchaste la ropa!")


func _update_cough(delta: float) -> void:
	_cough_cd = maxf(0.0, _cough_cd - delta)
	if Input.is_action_just_pressed("cough") and _cough_cd <= 0.0:
		_cough_cd = 3.0
		var now := Time.get_ticks_msec() / 1000.0
		_cough_times.append(now)
		_cough_times = _cough_times.filter(func(t: float) -> bool: return now - t < 10.0)
		var abuse := _cough_times.size() > 2
		GameState.start_cover("tos", 1.2)
		GameState.emit_noise(global_position, 220.0, &"tos_abuso" if abuse else &"tos")


func _update_interaction() -> void:
	nearby = null
	var best := INTERACT_RADIUS
	for n in get_tree().get_nodes_in_group("interactables"):
		var n2 := n as Node2D
		var d := global_position.distance_to(n2.global_position)
		if d < best:
			best = d
			nearby = n2
	if nearby == null:
		return
	if Input.is_action_just_pressed("interact"):
		nearby.call("interact", self)
	if Input.is_action_just_pressed("rotate_prop") and nearby.has_method("rotate_step"):
		nearby.call("rotate_step")


## Elige el sprite según estado: pose delatora, aguantando o quieto, y la dirección.
func _sprite() -> Texture2D:
	var view: String = Sprites.view_for(facing)[0]
	var state := "idle"
	if is_guilty_pose():
		state = "culpable"
		view = "abajo"
	elif holding:
		state = "aguantar"
		if view == "arriba":
			view = "abajo"
	return Sprites.get_tex("res://art/characters/pj_protagonista_%s_%s_01.svg" % [state, view])


func _draw() -> void:
	var tex := _sprite()
	if tex != null:
		var v: Array = Sprites.view_for(facing)
		var tint := Color(0.75, 0.55, 0.35) if GameState.is_dirty else Color.WHITE
		Sprites.draw_character(self, tex, v[1] and tex.resource_path.contains("costado"), tint)
	else:
		var body := Color(0.55, 0.38, 0.2) if GameState.is_dirty else Color(0.95, 0.85, 0.65)
		draw_circle(Vector2.ZERO, 20.0, body)
		draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 24, Color(0.15, 0.1, 0.05), 3.0)
		draw_circle(facing * 10.0, 5.0, Color(0.15, 0.1, 0.05))
	if holding:
		draw_arc(Vector2.ZERO, 26.0, 0.0, TAU, 24, Color(0.9, 0.4, 0.4), 3.0)
	if releasing:
		draw_arc(Vector2.ZERO, 32.0, 0.0, TAU, 24, Color(0.9, 0.7, 0.1), 3.0)
