# FruitTree.gd
extends Area2D

var object_id = ""
var player = null

# Esta função é chamada quando um corpo (como o jogador) entra na área.
func _on_body_entered(body):
	# Verificamos se o corpo que entrou é o jogador (precisamos adicionar o jogador ao grupo "player").
	if body.is_in_group("player"):
		player = body
		print("Jogador perto da árvore: ", object_id)
		# Aqui poderíamos mostrar uma dica na tela, como "Pressione E para colher".

# Esta função é chamada quando o corpo sai da área.
func _on_body_exited(body):
	if body.is_in_group("player"):
		player = null
		print("Jogador longe da árvore.")

# Esta função é chamada a cada frame.
func _process(_delta):
	# Se o jogador está na área e pressiona a tecla de interação...
	if player and Input.is_action_just_pressed("ui_interact"):
		# print(f"Tentando interagir com a árvore {object_id}")
		# Chamamos a função de interação que definimos no script do jogador.
		player.interact_with_object(object_id, "harvest")
