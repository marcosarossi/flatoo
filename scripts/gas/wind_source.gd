class_name WindSource
extends Node2D
## Fuente de viento en cono hacia +X local (rotá el nodo para apuntar).

@export var enabled := true
## Velocidad máxima del aire (px/s) junto a la fuente.
@export var strength := 220.0
@export var wind_range := 420.0
## Semiángulo del cono en grados.
@export var cone_degrees := 30.0


func _ready() -> void:
	add_to_group("wind_sources")


func wind_at(p: Vector2) -> Vector2:
	var d := p - global_position
	var dist := d.length()
	if dist < 1.0 or dist > wind_range:
		return Vector2.ZERO
	var dir := Vector2.RIGHT.rotated(global_rotation)
	if absf(dir.angle_to(d)) > deg_to_rad(cone_degrees):
		return Vector2.ZERO
	return dir * strength * (1.0 - dist / wind_range)
