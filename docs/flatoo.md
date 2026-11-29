# Flatoo — Juego de gases sigilosos

_Título provisorio · 29 de noviembre de 2026 · @Indepi_

> **Documento fuente:** [flatoo.docx](./flatoo.docx). Se conserva sin modificar.

## Visión y pitch

Un juego de sigilo 2D donde el arma es tu propio gas: comé, aguantá y soltá sin que nadie se dé cuenta ni te manches la ropa.

| Campo               | Definición                                                                                                        |
| ------------------- | ----------------------------------------------------------------------------------------------------------------- |
| Género              | Sigilo cómico / puzzle de situación                                                                               |
| Motor               | Godot 4 (2D)                                                                                                      |
| Vista               | A definir: cenital 3/4 o isométrica (ver [Dirección de arte](#dirección-de-arte-y-pipeline-de-dibujo-a-mano))     |
| Plataforma inicial  | PC (Windows/Linux/Mac); móvil como posibilidad posterior                                                          |
| Jugadores           | 1                                                                                                                 |
| Duración de partida | 2–5 minutos por escenario                                                                                         |
| Tono                | Humor absurdo y escatológico «apto todo público»: nada asqueroso explícito, la gracia está en la vergüenza social |
| Arte                | 100 % dibujado a mano, escaneado y digitalizado                                                                   |

**Fantasía del jugador:** ser el maestro del disimulo. El jugador gana cuando logra algo que todos vivimos alguna vez: zafar de una situación incómoda en público con cara de nada.

**Referencias de sensación:** el sigilo de _Untitled Goose Game_, la física cómica de _Overcooked_ y la lectura de conos de visión de _Commandos_ o _Mark of the Ninja_.

## Pilares y bucle de juego

Cinco pilares deciden qué entra al juego y qué no:

1. **El gas es un objeto físico visible.** Se ve, se mueve, se dispersa y reacciona al entorno. Es el centro de todo.
2. **Planificar y luego improvisar.** El menú define tus herramientas; el escenario te obliga a adaptarte.
3. **Riesgo social, no violencia.** Perdés por vergüenza (te descubren o te manchás), nunca por daño.
4. **Lectura clara a primera vista.** Conos de olfato, barras de presión y sospecha legibles aunque el arte sea a mano y «sucio».
5. **El misterio olfativo es la mejor jugada.** Que un NPC huela el gas y no sepa de dónde salió es lo más gracioso y lo que más puntos da: el juego premia la confusión ajena, no solo el no ser visto.

### Bucle principal

El jugador elige qué come antes del nivel; durante el nivel la presión sube sola y cada liberación es una apuesta que suma disimulo o sospecha.

## Sistema de alimentación y combustión

Lo que comés antes del nivel define cómo van a ser tus gases durante el nivel. Es la fase de planificación: el jugador arma un menú (por ejemplo, 1 plato + 1 bebida + 1 extra) según el escenario que le toca.

### Variables de combustión

Las tres primeras vienen de la idea original; las dos últimas son propuestas para conectar con la presión y con el riesgo de ensuciar la ropa.

| Variable                     | Qué controla en el juego                                                 | Escala |
| ---------------------------- | ------------------------------------------------------------------------ | -----: |
| Ruido                        | Radio de sonido al soltar; si un NPC está dentro, gira a mirar           |    0–5 |
| Olor                         | Intensidad de la nube: cuánto sube la sospecha de quien la respira       |    0–5 |
| Duración                     | Cuánto tarda la nube en disiparse                                        |    0–5 |
| Presión (propuesta)          | Velocidad a la que se llena la barra de presión                          |    0–5 |
| Riesgo de mancha (propuesta) | Chance de ensuciar la ropa si soltás con la barra muy llena o muy rápido |    0–5 |

### Ejemplos de menú

Valores iniciales para balancear:

| Alimento            | Ruido | Olor | Duración | Presión | Mancha | Nota de diseño                                          |
| ------------------- | ----: | ---: | -------: | ------: | -----: | ------------------------------------------------------- |
| Gaseosa             |     5 |    1 |        1 |       4 |      0 | Mucho ruido, casi sin olor: ideal si hay ruido ambiente |
| Porotos / guiso     |     2 |    4 |        5 |       3 |      2 | Silencioso pero letal; la nube queda mucho tiempo       |
| Huevo duro          |     1 |    5 |        3 |       2 |      1 | El clásico «SBD»: máximo olor, mínimo ruido             |
| Brócoli / repollo   |     2 |    4 |        4 |       2 |      1 | Alternativa vegetal al huevo                            |
| Leche (intolerante) |     3 |    3 |        2 |       5 |      4 | Presión altísima, mucho riesgo de mancha                |
| Picante             |     3 |    3 |        2 |       3 |      5 | Riesgo de mancha máximo; puntos extra si zafás          |
| Agua                |     0 |    0 |        0 |      -1 |      0 | Baja la presión; «comida segura»                        |
| Yogur / probiótico  |    -1 |   -1 |        0 |      -1 |     -2 | Atenuante: baja todo un poco                            |

### Reglas de combinación

- Los valores del menú se suman y se recortan al rango 0–5.
- Algunas combinaciones tienen efectos especiales (ejemplo: gaseosa + porotos = «turbo», la presión sube al doble).
- Cada escenario puede limitar el menú disponible (en la playa: choripán, helado, cerveza sin alcohol; en la oficina: café, medialunas).
- Durante el nivel puede haber comida extra en el escenario (un kiosco, una máquina expendedora) que cambia los valores sobre la marcha.

## Sistema de gas

El gas es una nube visible que se expande, deriva con el aire y se disipa; todo NPC que la toca la huele. Es la mecánica estrella, así que tiene que verse bien y leerse fácil.

### Comportamiento base

- **Emisión:** al soltar, nace una nube en la posición del personaje. Su tamaño inicial depende de cuánta presión acumulada se liberó.
- **Expansión:** crece rápido los primeros segundos y después se estabiliza.
- **Deriva:** se mueve con el campo de viento del escenario (ventiladores, ventanas, aire acondicionado, brisa).
- **Disipación:** pierde opacidad e intensidad con el tiempo según la variable Duración.
- **Colisión:** las paredes la frenan y la acumulan; en espacios chicos (ascensor) se concentra.

El color e intensidad de la nube muestran el nivel de olor (verde claro = leve, verde-marrón oscuro = crítico). Si se suelta «a medias» (soltar de a poco manteniendo un botón) sale una nube más chica y menos ruidosa, a cambio de tardar más.

### Factores ambientales

| Elemento                   | Efecto sobre el gas                                                   | ¿Lo puede usar el jugador? |
| -------------------------- | --------------------------------------------------------------------- | -------------------------- |
| Ventilador                 | Empuja la nube en un cono hacia adelante                              | Sí: prender, apagar, girar |
| Ventana abierta            | Corriente hacia afuera; la nube sale del mapa                         | Sí: abrir o cerrar         |
| Aire acondicionado         | Circula y mezcla: diluye rápido pero reparte el olor por toda la sala | A veces (control remoto)   |
| Puerta                     | Al abrirse genera una ráfaga corta                                    | Sí                         |
| Brisa de mar / viento      | Corriente constante que cambia de dirección cada tanto                | No                         |
| Parrilla, humo, perfume    | Enmascara el olor dentro de su radio                                  | Sí: pararse cerca          |
| Perro / bebé               | Chivo expiatorio: si la nube pasa cerca, la culpa se reparte          | Sí: acercarse              |
| Ascensor / espacio cerrado | Sin salida de aire; la nube no se disipa                              | No                         |

### Propuesta técnica

Grilla de densidad sobre el escenario (por ejemplo celdas de 16 px) con difusión y advección simple: cada celda guarda la concentración de gas y cada frame se mezcla con sus vecinas y se desplaza según el vector de viento de esa celda. Encima se dibujan partículas dibujadas a mano (sprites de nubecitas) cuya cantidad y opacidad siguen la densidad. Así el gameplay usa números simples y el arte conserva el estilo a mano.

## Personaje, NPCs y cobertura

Un solo protagonista recorre el escenario libremente; los NPCs huelen, escuchan y sospechan.

### El protagonista

| Elemento         | Detalle                                                                                                      |
| ---------------- | ------------------------------------------------------------------------------------------------------------ |
| Movimiento       | 8 direcciones, caminar normal y caminar rápido (correr apurado sube la presión)                              |
| Barra de presión | Sube con el tiempo según el menú. Si llega al máximo, el gas sale solo, ruidoso y con riesgo de mancha       |
| Soltar           | Botón mantenido: cuanto más lo mantenés, más suelta. Toque corto = poquito y silencioso                      |
| Aguantar         | Botón de «apretar»: frena la presión un rato pero el personaje camina raro (sube un poco la sospecha visual) |
| Ropa             | Indicador de limpieza. Una mancha = derrota o penalización fuerte, según dificultad                          |
| Interactuar      | Hablar con NPCs, usar objetos (ventiladores, ventanas, puertas, kioscos)                                     |

### NPCs y detección

- **Olfato:** cada NPC tiene un área alrededor de la nariz. Si entra gas, su medidor de sospecha sube según la concentración y el Olor.
- **Oído:** el ruido de la emisión genera un círculo. Los NPCs dentro giran a mirar al origen.
- **Vista:** cono de visión. Si te ven soltando (pose delatora) o justo al lado de la nube, la culpa va a vos.
- **Culpa:** cuando alguien huele, busca un culpable entre los que están cerca. El más cercano a la nube o el que tiene «cara de culpable» se lleva la sospecha. Acá nace el juego: alejarse a tiempo, o pararse al lado de otro.
- **Estados del NPC:** tranquilo → olfatea (signo de pregunta) → busca culpable (mira alrededor) → acusa (signo de exclamación).
- **Misterio olfativo:** si un NPC olfatea y nunca te vio soltar el gas, cuenta como misterio: se rinde sin culpable (+100) o la sospecha se le pasa sola (+50). Lo expresa con globitos cómicos («¿Se murió algo?», «Seguro fue el gato del vecino»). Si te vio, o le echa la culpa a otro NPC, no cuenta.
- **Tipos sugeridos:** señora con olfato sensible, nene que acusa en voz alta, jefe distraído con el celular, perro (huele todo, pero también sirve de chivo expiatorio).

### Ruidos de cobertura

El jugador puede tapar el ruido de la emisión si coincide con otro ruido, propio o del entorno.

| Fuente                    | Tipo    | Cómo funciona                                                       |
| ------------------------- | ------- | ------------------------------------------------------------------- |
| Toser                     | Propia  | Botón de tos sincronizado con la emisión; tiene un tiempo de espera |
| Arrastrar una silla       | Objeto  | Interacción con muebles                                             |
| Abrir un paquete de papas | Objeto  | Ruido largo, ideal para gases largos                                |
| Bocina, colectivo, obra   | Entorno | Eventos con timing: el escenario los anuncia un segundo antes       |
| Música del shopping       | Entorno | Ruido de fondo que baja el radio de oído de todos                   |
| Ola rompiendo (playa)     | Entorno | Ruido periódico y predecible                                        |

Timingear bien la cobertura da bonus de «disimulo perfecto». Usarla de más (toser cada 3 segundos) también sube la sospecha.

## Victoria, derrota y progresión

Ganás si vaciás la presión antes de que termine el tiempo del escenario; perdés si te descubren o te manchás.

- **Victoria:** liberar toda la presión acumulada (o una cantidad objetivo) antes de que termine la situación: se cierra el ascensor, termina la reunión, llega el colectivo.
- **Derrota por vergüenza:** la sospecha general llega al 100 % y alguien te señala. Animación cómica de todos mirándote.
- **Derrota por mancha:** la presión llegó al máximo o soltaste mal con alto riesgo de mancha.

### Puntaje

| Concepto                                | Efecto                                 |
| --------------------------------------- | -------------------------------------- |
| Gas liberado sin ser detectado          | Puntos base por cada unidad de presión |
| Cobertura perfecta (ruido sincronizado) | Multiplicador                          |
| Culpa transferida a otro NPC o al perro | Bonus «chivo expiatorio»               |
| Olor alto sin detección                 | Bonus «silencioso pero letal»          |
| NPC que huele y nunca sabe de dónde salió | Bonus «misterio olfativo» (+100 si busca y se rinde, +50 si se le pasa) |
| Sospecha final baja                     | Bonus «cara de nada»                   |
| Tiempo restante                         | Bonus menor                            |

Resultado final con 1 a 3 estrellas (o «caritas de inocente») por escenario.

### Progresión

- Los escenarios se desbloquean en orden de dificultad (ver [Escenarios](#escenarios)).
- Las estrellas desbloquean comidas nuevas y accesorios cosméticos (gorros, anteojos, ropa con estampados que disimulan manchas).
- Desafíos por escenario: «solo con gaseosa», «sin toser», «culpá al perro 3 veces».

## Escenarios

Cada escenario cambia una regla del gas, así que no es solo un fondo distinto. Orden propuesto de menor a mayor dificultad:

|   # | Escenario | Situación y tiempo                            | Regla especial del aire                                            | Cobertura típica                                     | Elementos clave                                      |
| --: | --------- | --------------------------------------------- | ------------------------------------------------------------------ | ---------------------------------------------------- | ---------------------------------------------------- |
|   1 | Plaza     | Esperás a alguien en un banco (3 min)         | Aire libre: el gas se disipa rápido; viento suave variable         | Palomas, bocinas, chicos jugando                     | Bancos, árboles, carrito de panchos, perro paseado   |
|   2 | Playa     | Tarde de sol con la familia (4 min)           | Brisa de mar constante que cambia de lado                          | Olas, vendedor ambulante gritando                    | Sombrillas, reposeras, parrilla, carpa               |
|   3 | Shopping  | Paseo por pasillos y patio de comidas (4 min) | Aire acondicionado mezcla todo; zonas con perfumería               | Música, anuncios por parlante                        | Escalera mecánica, locales, fuente, patio de comidas |
|   4 | Oficina   | Reunión y escritorios (5 min)                 | Ambiente cerrado con ventanas y ventiladores controlables          | Impresora, sillas, tipeo, cafetera                   | Sala de reuniones, baño ocupado, jefe, ventana       |
|   5 | Ascensor  | Viaje de 12 pisos (90 s)                      | Sin salida de aire: todo se acumula; la puerta abre en cada parada | Ding del piso, apertura de puertas, música funcional | Botonera, gente que entra y sale, espejo             |

**Ideas para más adelante:** colectivo, cine, biblioteca (silencio absoluto), casamiento, consultorio médico, primera cita, misa o velorio como nivel «imposible».

El ascensor funciona como «jefe final»: espacio mínimo, cero ventilación, y la única salida del gas es que alguien abra la puerta en el momento justo.

## Dirección de arte y pipeline de dibujo a mano

Recomendación: vista cenital 3/4 (estilo Zelda / Stardew), dibujada en papel a 4× del tamaño final y coloreada digital. La 3/4 pide menos dibujos por personaje que la isométrica, se ordena fácil en Godot (Y-sort) y su grilla coincide con la grilla del gas. Igual se incluyen plantillas isométricas por si eligen esa vista.

### Estilo

- Personajes cabezones (unas 2,5 cabezas de alto) para que las caras y expresiones se lean en pantalla.
- Contorno de tinta grueso y algo irregular; colores planos con una sola sombra.
- El gas es el único elemento con color «fuera de paleta» (verdes y marrones saturados) para que siempre se distinga del fondo.
- Expresiones exageradas: ojos que se agrandan, narices que olfatean, cachetes inflados al aguantar.

### Especificaciones técnicas

| Parámetro                                | Valor                                                             |
| ---------------------------------------- | ----------------------------------------------------------------- |
| Resolución del juego                     | 1920 × 1080 (escala automática a otras pantallas)                 |
| Tile 3/4                                 | 128 × 128 px en el juego                                          |
| Tile isométrico                          | 256 × 128 px (proporción 2:1)                                     |
| Cuadro de personaje                      | 256 × 256 px en el juego; personaje de unos 200 px de alto        |
| Escala de dibujo de personajes y objetos | 4× (un cuadro de personaje mide 86,7 mm en papel)                 |
| Escala de dibujo de fondos               | 2× (un fondo completo mide 325 × 183 mm, entra en A3)             |
| Escaneo                                  | 300 dpi, color                                                    |
| Líneas guía de las plantillas            | Celeste claro (se borra con un filtro de color al escanear)       |
| Exportación                              | PNG con transparencia, reducido a 1× (personajes) o 0,5× (fondos) |
| Filtro de textura en Godot               | Lineal (no es pixel art)                                          |

### Pipeline

1. Imprimir la plantilla correspondiente (A4 o A3, al 100 %, sin «ajustar a página»).
2. Bocetar en lápiz siguiendo las guías celestes.
3. Entintar con marcador o pluma.
4. Escanear a 300 dpi alineando con las cruces de registro de las esquinas.
5. Limpiar las guías celestes (Krita o GIMP: seleccionar por color y borrar) y separar la línea en una capa.
6. Colorear en digital debajo de la capa de línea.
7. Recortar cada cuadro por las marcas y exportar reducido a la escala final.
8. Importar en Godot y armar las animaciones (SpriteFrames) o los TileSets.

### Plantillas incluidas

| Archivo                                                                                       | Uso                                                           | Hoja | Escala |
| --------------------------------------------------------------------------------------------- | ------------------------------------------------------------- | ---- | -----: |
| [01_personaje_rotacion.pdf](../art/source/templates/plantillas/01_personaje_rotacion.pdf)     | Personaje de frente, perfil y espalda con guías de proporción | A4   |     4× |
| [02_animacion_tira.pdf](../art/source/templates/plantillas/02_animacion_tira.pdf)             | 6 cuadros de animación con línea de piso y eje central        | A4   |     4× |
| [03_expresiones.pdf](../art/source/templates/plantillas/03_expresiones.pdf)                   | 9 cabezas para expresiones y estados de NPC                   | A4   |     4× |
| [04_objetos_3-4.pdf](../art/source/templates/plantillas/04_objetos_3-4.pdf)                   | Objetos y muebles con huella de piso de 1×1 y 2×1 tiles       | A4   |     4× |
| [05_escenario_3-4.pdf](../art/source/templates/plantillas/05_escenario_3-4.pdf)               | Fondo completo 1920 × 1080 con grilla de tiles                | A3   |     2× |
| [06_escenario_isometrico.pdf](../art/source/templates/plantillas/06_escenario_isometrico.pdf) | Fondo completo con grilla isométrica 2:1                      | A3   |     2× |
| [07_objetos_isometricos.pdf](../art/source/templates/plantillas/07_objetos_isometricos.pdf)   | Objetos con huella romboidal                                  | A4   |     4× |
| [08_nubes_gas.pdf](../art/source/templates/plantillas/08_nubes_gas.pdf)                       | Partículas de gas en 3 tamaños y 3 intensidades               | A4   |     4× |
| [09_iconos_comida.pdf](../art/source/templates/plantillas/09_iconos_comida.pdf)               | Íconos de comida y UI de 128 px                               | A4   |     4× |

### Animaciones del protagonista (mínimo para el MVP)

En 3/4 alcanza con 3 direcciones dibujadas (abajo, arriba y costado), y el otro costado se espeja.

| Animación                  | Cuadros por dirección |   Total de dibujos |
| -------------------------- | --------------------: | -----------------: |
| Quieto (respira)           |                     2 |                  6 |
| Caminar                    |                     6 |                 18 |
| Soltar gas (pose delatora) |                     3 |                  9 |
| Aguantar (camina raro)     |                     4 |                 12 |
| Toser                      |                     3 | 3 (solo de frente) |
| Derrota (todos te miran)   |                     4 |                  4 |
| Victoria (cara de nada)    |                     3 |                  3 |

Total: unos 55 dibujos para el protagonista. Cada NPC necesita bastante menos: quieto, caminar y sus 4 estados de sospecha.

### Nombres de archivo

`tipo_nombre_animacion_direccion_cuadro.png`

Ejemplos: `pj_protagonista_caminar_abajo_03.png`, `npc_senora_olfatea_costado_01.png`, `bg_ascensor_base.png`, `obj_ventilador_on_02.png`.

## Implementación técnica en Godot 4

Godot 4 con GDScript, una escena por escenario y los datos de comida y NPC en recursos editables (`.tres`). Así se balancea sin tocar código.

### Estructura del proyecto

```text
res://
├── art/
│   ├── characters/
│   ├── npcs/
│   ├── props/
│   ├── backgrounds/
│   ├── gas/
│   └── ui/
├── audio/
│   ├── sfx/
│   └── music/
├── data/
│   ├── foods/
│   ├── menus/
│   └── npc_types/
├── scenes/
│   ├── levels/
│   ├── actors/
│   ├── props/
│   └── ui/
└── scripts/
    ├── gas/
    ├── actors/
    └── systems/
```

### Nodos y sistemas principales

| Sistema            | Implementación sugerida                                                                                                                                                 |
| ------------------ | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Escenario          | `Node2D` con `TileMapLayer` (piso y paredes) + sprite de fondo dibujado + Y-sort activado para personajes y objetos                                                     |
| Protagonista       | `CharacterBody2D` + `AnimatedSprite2D` + script de presión (`PressureComponent`)                                                                                        |
| NPC                | `CharacterBody2D` + `NavigationAgent2D` + máquina de estados (tranquilo, olfatea, busca, acusa) + `Area2D` de nariz y de oído + `RayCast2D` o área cónica para la vista |
| Gas                | `GasField` (singleton por nivel): grilla de densidad con difusión y advección; un `GPUParticles2D` o `MultiMeshInstance2D` dibuja las nubes a mano según la densidad    |
| Viento             | `WindSource` (nodo con dirección, fuerza y forma de cono) que escribe en el campo de viento del `GasField`                                                              |
| Ruido              | Señal global `noise_emitted(position, radius, tipo)` que escuchan los NPCs; los ruidos de cobertura emiten con tipo «cobertura»                                         |
| Comida             | Recurso `FoodData` con ruido, olor, duración, presión, mancha, ícono y efectos especiales                                                                               |
| Sospecha y puntaje | Autoload `GameState` que suma sospecha por NPC y puntaje del nivel                                                                                                      |
| UI                 | `CanvasLayer` con barra de presión, barra de sospecha, indicador de ropa e íconos del menú elegido                                                                      |

### Rendimiento del gas

Una grilla de 120 × 68 celdas (celdas de 16 px sobre 1920 × 1080) son unas 8.000 celdas: se puede simular en GDScript a 20–30 actualizaciones por segundo, separado del dibujado. Si queda lento, pasar esa parte a C# o a un compute shader.

### Herramientas sugeridas

- **Krita** (gratis) para limpiar escaneos y colorear.
- **Aseprite** o la ventana SpriteFrames de Godot para revisar el timing de animaciones.
- **Git + Git LFS** para versionar el proyecto con los PNG grandes.

## Alcance, roadmap y preguntas abiertas

El MVP es un solo escenario (el ascensor o la oficina) jugable de punta a punta con 4 comidas y 3 NPCs. Sirve para validar si el gas visible es divertido antes de dibujar todo.

### Fases

1. **Prototipo gris (sin arte):** gas con grilla de densidad, viento, un NPC que huele y sospecha, barra de presión. Pregunta a responder: ¿es divertido esquivar las narices?
2. **Vertical slice:** un escenario completo con arte a mano final, 4 comidas, 3 NPCs, ruidos de cobertura, puntaje y pantalla de resultados.
3. **Contenido:** los 5 escenarios, menú completo, desafíos y desbloqueables.
4. **Pulido:** sonido (¡clave en este juego!), música, tutorial, accesibilidad (opción de bajar el realismo de los sonidos), traducciones.
5. **Lanzamiento:** página de itch.io o Steam, tráiler, demo.

### Checklist del MVP

- [ ] Elegir vista definitiva (3/4 o isométrica)
- [ ] Prototipo del `GasField` con viento
- [ ] Protagonista con presión, soltar, aguantar y toser
- [ ] NPC con nariz, oído, vista y estados de sospecha
- [ ] 4 comidas como `FoodData`
- [ ] Escenario de prueba con 1 ventilador y 1 ventana
- [ ] Dibujar protagonista (unos 55 dibujos) y 3 NPCs
- [ ] Pantalla de menú previo y pantalla de resultados

### Preguntas abiertas

- ¿Vista cenital 3/4 o isométrica? Este documento recomienda 3/4.
- ¿Título del juego?
- ¿La mancha es derrota inmediata o una penalización con «cambio de ropa» limitado?
- ¿Habrá un modo multijugador local (dos jugadores que se echan la culpa)?
- ¿Público y clasificación: apto todo público o con humor más adulto?
- ¿PC primero o pensar en controles táctiles desde el inicio?
- ¿Quién dibuja y cuántas horas por semana? Define cuántos escenarios entran en la primera versión.
