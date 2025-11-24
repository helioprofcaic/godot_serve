# main.gd
extends Node2D

# Pre-carrega as cenas dos objetos do mundo para que possamos instanciá-las.
const FruitTree = preload("res://FruitTree.tscn")
const House = preload("res://House.tscn")
const Food = preload("res://Food.tscn") # Adicionado para instanciar comida
# Adicionaremos a vaca mais tarde
# const Cow = preload("res://Cow.tscn")

# Referências aos nós da cena que vamos precisar.
@onready var player = $Player
@onready var world_objects_container = $WorldObjects

func _ready():
	# Conecta o sinal do jogador a uma função neste script.
	# Quando o jogador receber dados do mundo, ele nos avisará.
	player.world_objects_updated.connect(_on_world_objects_updated)

func _on_world_objects_updated(objects):
	# 1. Limpa todos os objetos antigos do mundo.
	for child in world_objects_container.get_children():
		child.queue_free()

	# 2. Itera sobre os novos objetos recebidos do servidor.
	for obj_data in objects:
		var instance = null
		var obj_type = obj_data.get("type", "")

		# Escolhe qual cena instanciar com base no tipo do objeto.
		match obj_type:
			"fruit_tree":
				instance = FruitTree.instantiate()
				# Passa o ID do servidor para o objeto da árvore.
				instance.object_id = obj_data["id"]
			"house":
				instance = House.instantiate()
			"food": # Adicionado para instanciar comida
				instance = Food.instantiate()
				instance.object_id = obj_data["id"] # Passa o ID do servidor para o objeto de comida
			"animal":
				# Por enquanto, ignoramos os animais.
				pass
			_:
				print("Tipo de objeto desconhecido: ", obj_type)
				continue

		# Se a instância foi criada com sucesso...
		if instance:
			# Define a posição dela no mundo.
			instance.position = Vector2(obj_data["position"]["x"], obj_data["position"]["y"])
			# Adiciona a instância à cena.
			world_objects_container.add_child(instance)
