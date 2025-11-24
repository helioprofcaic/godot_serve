# food.gd
extends Area2D

var object_id = "" # Adicionado para armazenar o ID do objeto do servidor

# Esta função é chamada automaticamente quando um corpo entra na área.
func _on_body_entered(body):
	# Verificamos se o corpo que entrou é o nosso jogador.
	# A verificação 'body.has_method("collect_food")' é uma forma segura
	# de garantir que o corpo é o jogador (ou algo que possa coletar comida).
	if body.has_method("collect_food"):
		# Chama a função 'collect_food' no script do jogador, passando o ID da comida.
		body.collect_food(object_id)
		
		# Remove o item de comida da cena.
		queue_free()
