# player.gd
extends CharacterBody2D

# --- Sinais ---
signal hunger_updated(new_hunger_value)
signal player_died
signal world_objects_updated(objects)

# --- Variáveis de Movimento ---
@export var speed = 200
@export var jump_velocity = -450.0

# --- Variáveis de Rede ---
@export var http_request: HTTPRequest
var server_url = "http://127.0.0.1:8000"

# --- Variáveis de Estado do Jogo ---
var hunger = 0 # LÓGICA INVERTIDA: Começa em 0 (satisfeito)
var is_dead = false

# Pega o valor padrão de gravidade das configurações do projeto.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity") if ProjectSettings.has_setting("physics/2d/default_gravity") else 980.0

func reset_game_world():
	var headers = []
	var url = server_url + "/world/reset"
	print("--- CLIENT: Enviando requisição POST para resetar o mundo: {url}".format({"url": url})) # DEBUG
	http_request.request(url, headers, HTTPClient.METHOD_POST, "")
	print("Enviando requisição para resetar o mundo do jogo...")

func _ready():
	http_request.request_completed.connect(_on_request_completed)
	# PRIMEIRO, reseta o mundo no servidor para garantir um início limpo.
	reset_game_world()

func _on_status_update_timer_timeout():
	# Esta função é chamada a cada 2 segundos pelo nosso nó Timer.
	# Ela simplesmente pede a atualização do estado do mundo.
	print("--- CLIENT: Solicitando estado do mundo ao servidor.") # DEBUG
	get_world_state_from_server()

func _physics_process(delta):
	# Verificação de segurança a cada frame para garantir que o jogador morra
	if hunger >= 100 and not is_dead: # LÓGICA INVERTIDA: Morre se a fome for >= 100
		die()
		
	if is_dead:
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed

	if direction != 0:
		$Sprite2D.flip_h = direction < 0

	move_and_slide()

# --- Funções de Comunicação com o Servidor ---

func get_world_state_from_server():
	# Pede o estado completo do mundo para o servidor.
	var url = server_url + "/world/state"
	print("--- CLIENT: Enviando requisição GET para estado do mundo: {url}".format({"url": url})) # DEBUG
	http_request.request(url)

func interact_with_object(object_id, action):
	var body = JSON.stringify({"object_id": object_id, "action": action})
	var headers = ["Content-Type: application/json"]
	var url = server_url + "/world/interact"
	print("--- CLIENT: Enviando requisição POST para interagir: {url}, object_id={object_id}, action={action}".format({"url": url, "object_id": object_id, "action": action})) # DEBUG
	http_request.request(url, headers, HTTPClient.METHOD_POST, body)

func die():
	if is_dead:
		return
	
	is_dead = true
	print("O jogador morreu!")
	emit_signal("player_died")
	
	# Em vez de esconder o nó, desativamos sua física e processamento.
	# Isso impede que o jogador se mova ou caia, mas mantém o nó (e seus timers) na árvore.
	set_physics_process(false)
	get_node("CollisionShape2D").set_deferred("disabled", true)

# --- Processamento da Resposta ---

func _on_request_completed(_result, response_code, _headers, body):
	print("--- CLIENT: Requisição concluída. Código: {code}, Corpo: {body}".format({"code": response_code, "body": body.get_string_from_utf8()})) # DEBUG
	if response_code != 200:
		print("Erro na requisição! Código: ", response_code)
		return

	var json_data = JSON.parse_string(body.get_string_from_utf8())
	if not json_data:
		print("Erro: Resposta JSON inválida.")
		return

	# Verifica se a resposta é do estado do mundo
	if "player" in json_data and "objects" in json_data:
		handle_world_state_update(json_data)
	# Verifica se a resposta é de uma interação
	elif "message" in json_data:
		handle_interaction_response(json_data)
		# Se a resposta for do reset, busca o estado inicial logo em seguida.
		if "Mundo do jogo resetado com sucesso." in json_data["message"]:
			# Agora que o mundo foi resetado, buscamos o estado pela primeira vez
			# e iniciamos o timer para as atualizações futuras.
			get_world_state_from_server()
			if $StatusUpdateTimer != null:
				$StatusUpdateTimer.start()
			else:
				print("ERRO: Node 'StatusUpdateTimer' não encontrado como filho de Player. Verifique a cena.")


func handle_world_state_update(world_state):
	# Adiciona um print para verificar a versão do servidor
	# if "version" in world_state:
	#	print("Versão do servidor: ", world_state["version"])
	# else:
	# 	print("Versão do servidor: não encontrada (código antigo)")

	# Atualiza a fome do jogador
	var new_hunger = world_state["player"]["hunger"]
	if new_hunger != self.hunger:
		self.hunger = new_hunger
		emit_signal("hunger_updated", self.hunger)
	
	# A verificação de morte deve acontecer sempre que recebemos um estado,
	# não apenas quando a fome muda.
	if self.hunger >= 100: # LÓGICA INVERTIDA: Morre se a fome for >= 100
		die()
	
	# Emite um sinal com os objetos do mundo para a cena principal poder desenhá-los
	emit_signal("world_objects_updated", world_state["objects"])

func handle_interaction_response(interaction_response):
	print("Resposta da interação: ", interaction_response["message"])
	# Se a interação afetou o status do jogador, atualiza
	if "player_status" in interaction_response:
		var player_status = interaction_response["player_status"]
		if "hunger" in player_status:
			self.hunger = player_status["hunger"]
			emit_signal("hunger_updated", self.hunger)
			print("Fome atualizada após interação: ", self.hunger)

func collect_food(food_id):
	# print(f"Coletando comida {food_id}")
	interact_with_object(food_id, "eat")
