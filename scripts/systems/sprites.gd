class_name Sprites
extends RefCounted
## Carga sprites tentativos (art/) con caché. Devuelve null si el archivo no está importado,
## para que quien dibuja pueda caer en el círculo de placeholder.

## Escala de los cuadros de personaje (256 px) al mundo: el personaje queda de ~70 px de alto.
const CHAR_SCALE := 0.35
## Tope de la cabeza respecto del centro del cuerpo (para ubicar barras y globos).
const HEAD_TOP := -64.0

static var _cache: Dictionary = {}


static func get_tex(path: String) -> Texture2D:
	if not _cache.has(path):
		_cache[path] = (load(path) as Texture2D) if ResourceLoader.exists(path) else null
	return _cache[path]


## Dibuja un cuadro de personaje en el origen de `canvas` (pies sobre el borde inferior de la colisión).
## `flip` espeja horizontalmente (el perfil mira a la derecha).
static func draw_character(canvas: CanvasItem, tex: Texture2D, flip: bool, modulate := Color.WHITE) -> void:
	var s := 256.0 * CHAR_SCALE
	var rect := Rect2(-s * 0.5, 18.0 - 226.0 * CHAR_SCALE, s, s)
	if flip:
		rect = Rect2(rect.position.x + s, rect.position.y, -s, s)
	canvas.draw_texture_rect(tex, rect, false, modulate)


## Vista según el ángulo: "abajo", "costado" o "arriba". `flip` es true si mira a la izquierda.
static func view_for(dir: Vector2) -> Array:
	if absf(dir.x) > absf(dir.y) * 1.2:
		return ["costado", dir.x < 0.0]
	return ["abajo" if dir.y >= 0.0 else "arriba", false]
