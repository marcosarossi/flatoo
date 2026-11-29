class_name Iso
extends RefCounted
## Proyección isométrica (2:1). La simulación sigue en el plano 2D plano; solo se dibuja proyectada.

## Escala del mundo plano a pantalla.
const C := 0.58
## Escala de los sprites de personaje en modo isométrico.
const SPRITE_SCALE := 0.9
## Altura (px de pantalla) de paredes, muebles y borde bajo.
const WALL_H := 120.0
const RIM_H := 10.0
const DESK_H := 36.0
const PRINTER_H := 40.0


## Parte lineal de la proyección: (x, y) del mundo → offset en pantalla.
static func basis() -> Transform2D:
	return Transform2D(Vector2(C, C * 0.5), Vector2(-C, C * 0.5), Vector2.ZERO)


static func proj(v: Vector2) -> Vector2:
	return Vector2((v.x - v.y) * C, (v.x + v.y) * C * 0.5)


## Transformación de canvas del viewport: centra el mundo de 1920x1080 en pantalla.
static func canvas_transform() -> Transform2D:
	var b := basis()
	b.origin = Vector2(960.0, 590.0) - proj(Vector2(960.0, 540.0))
	return b


## Clave de profundidad para z_index: más grande = más cerca de la cámara.
static func depth_z(p: Vector2) -> int:
	return clampi(int((p.x + p.y) * 0.25), 0, 900)
