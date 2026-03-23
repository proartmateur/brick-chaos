extends Node2D

var inventario_bloques = [
	preload("res://bloque_tierra.tscn"),   # Índice 0 (Inventario)
	preload("res://bloque_pasto.tscn"),    # Índice 1 (Inventario)
	preload("res://bloque_metal.tscn")     # Índice 2 (Inventario)
]

# El mapeo perfecto que inventaste:
var inventario_indexes = [
	0, # Al índice 0 le toca el frame 0
	14, # Al índice 1 le toca el frame 2
	15  # Al índice 2 le toca el frame 3
]

var indice_seleccionado = 0 
var tamano_grid = 32
var fisica_activa = false 

@onready var cursor = $Cursor
@onready var contador_hud = $CanvasLayer/ContadorHUD 

func _ready():
	seleccionar_bloque(0)

func _process(_delta):
	# (Aquí está tu código actual del cursor que sigue al ratón)
	var mouse_pos = get_global_mouse_position()
	var celda_x = floor(mouse_pos.x / tamano_grid) * tamano_grid
	var celda_y = floor(mouse_pos.y / tamano_grid) * tamano_grid
	cursor.position = Vector2(celda_x, celda_y)
	
	# --- NUEVO CÓDIGO DEL CONTADOR ---
	# get_node_count_in_group es extremadamente rápido para la CPU
	var cantidad_bloques = get_tree().get_node_count_in_group("bloques")
	
	# Actualizamos el texto en pantalla
	contador_hud.text = "Bloques: " + str(cantidad_bloques)

func _unhandled_input(event):
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.is_echo():
		alternar_fisica()
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		colocar_bloque()

	if event is InputEventKey and event.pressed and not event.is_echo():
		if event.keycode == KEY_A:
			var nuevo_indice = indice_seleccionado - 1
			if nuevo_indice < 0:
				nuevo_indice = inventario_bloques.size() - 1
			seleccionar_bloque(nuevo_indice)
			
		elif event.keycode == KEY_D:
			var nuevo_indice = (indice_seleccionado + 1) % inventario_bloques.size()
			seleccionar_bloque(nuevo_indice)
		
		elif event is InputEventKey and event.keycode == KEY_ESCAPE and event.pressed and not event.is_echo():
			borrar_todo()
			fisica_activa = false

func seleccionar_bloque(nuevo_indice):
	# 1. Guardamos nuestra posición real en el inventario (0, 1 o 2)
	indice_seleccionado = nuevo_indice
	
	# 2. Buscamos el frame que le toca usando TU arreglo de mapeo, 
	# pero SIN sobreescribir indice_seleccionado
	var frame_correspondiente = inventario_indexes[indice_seleccionado]
	
	# 3. Se lo pasamos al cursor
	cursor.frame = frame_correspondiente

func colocar_bloque():
	# Como indice_seleccionado nunca pasa de 2, esto ya no va a crashear
	var escena_a_instanciar = inventario_bloques[indice_seleccionado]
	var nuevo_bloque = escena_a_instanciar.instantiate()
	
	nuevo_bloque.position = cursor.position + Vector2(tamano_grid / 2.0, tamano_grid / 2.0)
	nuevo_bloque.freeze = not fisica_activa
	nuevo_bloque.add_to_group("bloques")
	add_child(nuevo_bloque)

func alternar_fisica():
	fisica_activa = !fisica_activa 
	var bloques = get_tree().get_nodes_in_group("bloques")
	
	for bloque in bloques:
		bloque.freeze = not fisica_activa
		if fisica_activa:
			bloque.sleeping = false
			
func borrar_todo():
	# Obtenemos la lista de todos los bloques que existen en el nivel
	var bloques = get_tree().get_nodes_in_group("bloques")
	
	# Recorremos la lista y destruimos cada uno
	for bloque in bloques:
		bloque.queue_free()
		
	print("¡Lienzo limpiado!")
