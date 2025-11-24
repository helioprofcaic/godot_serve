# Tutorial: Criando o Personagem do Jogador

Este tutorial cobre a criação da cena do jogador (`Player.tscn`), que é o personagem controlado pelo usuário. A cena será um "pacote" completo, contendo o visual, a física e a lógica do personagem.

## A Escolha do Nó: `CharacterBody2D`

Para um personagem que será controlado e precisa interagir com o mundo físico (colidir com paredes, por exemplo), o nó `CharacterBody2D` é a escolha ideal. Ele vem com funcionalidades embutidas para movimento e colisão, como a função `move_and_slide()`, que simplifica enormemente a programação da física.

## Passo 1: Criando a Cena `Player.tscn`

1.  **Nova Cena:** No Godot, vá em `Cena` -> `Nova Cena`.
2.  **Nó Raiz:** Clique em `Outro Nó` e procure por `CharacterBody2D`. Clique em `Criar`.
3.  **Renomear:** Renomeie o nó `CharacterBody2D` para `Player`.

## Passo 2: Adicionando o Visual (`Sprite2D`)

O `CharacterBody2D` é invisível por padrão.

1.  Com o nó `Player` selecionado, adicione um nó filho do tipo `Sprite2D`.
2.  No `Inspetor` do `Sprite2D`, arraste uma imagem do seu personagem do painel `Sistema de Arquivos` para a propriedade `Texture`. (Você pode usar o `icon.svg` padrão como um placeholder).

## Passo 3: Adicionando o Corpo Físico (`CollisionShape2D`)

Para que o `CharacterBody2D` possa colidir com outros objetos, ele precisa de uma forma de colisão.

1.  Selecione o nó `Player` novamente e adicione um nó filho `CollisionShape2D`.
2.  Com o `CollisionShape2D` selecionado, vá ao `Inspetor`. Na propriedade `Shape`, clique em `[vazio]` e escolha uma forma apropriada, como `Novo RectangleShape2D` ou `Novo CapsuleShape2D`.
3.  Use as alças na janela de visualização para ajustar o tamanho da forma para que ela corresponda ao visual do seu personagem.

## Passo 4: Criando a Lógica (`player.gd`)

Este script é o coração do cliente do jogo. Ele gerencia o movimento, o estado local (como a fome) e, mais importante, toda a comunicação com o servidor.

1.  Selecione o nó raiz `Player` e anexe um novo script chamado `player.gd`.
2.  Adicione o seguinte código como base. Ele inclui a estrutura para sinais, movimento e, crucialmente, a comunicação de rede.

```gdscript
# player.gd
extends CharacterBody2D

# --- Sinais ---
# Sinal para avisar a UI que a fome mudou.
signal hunger_updated(new_hunger_value)
# Sinal para avisar a cena principal que o mundo precisa ser redesenhado.
signal world_objects_updated(objects)

# --- Variáveis de Movimento ---
@export var speed = 200

# --- Variáveis de Rede ---
# Uma referência ao nó HTTPRequest na cena principal.
@onready var http_request = get_node("/root/Main/HTTPRequest")
var server_url = "http://127.0.0.1:8000"

# --- Estado do Jogador ---
var hunger = 100

func _ready():
	# Conecta o sinal de conclusão da requisição à nossa função de tratamento.
	http_request.request_completed.connect(_on_request_completed)
	
	# Inicia um Timer para buscar o estado do mundo do servidor periodicamente.
	var status_update_timer = Timer.new()
	status_update_timer.wait_time = 2.0 # A cada 2 segundos
	status_update_timer.timeout.connect(get_world_state_from_server)
	add_child(status_update_timer)
	status_update_timer.start()
	
	# Busca o estado inicial assim que o jogo começa.
	get_world_state_from_server()

func _physics_process(delta):
	# Lógica de movimento padrão (controlada pelo teclado).
	var direction = Input.get_axis("ui_left", "ui_right")
	velocity.x = direction * speed
	move_and_slide()

# --- Funções de Comunicação com o Servidor ---

# Pede o estado completo do mundo para o servidor.
func get_world_state_from_server():
	http_request.request(server_url + "/world/state")

# Envia uma ação de interação para o servidor.
func interact_with_object(object_id, action):
	var body = JSON.stringify({"object_id": object_id, "action": action})
	var headers = ["Content-Type: application/json"]
	http_request.request(server_url + "/world/interact", headers, HTTPClient.METHOD_POST, body)

# --- Processamento da Resposta do Servidor ---

func _on_request_completed(_result, response_code, _headers, body):
	if response_code != 200:
		print("Erro na requisição! Código: ", response_code)
		return

	var json_data = JSON.parse_string(body.get_string_from_utf8())
	if not json_data:
		print("Erro: Resposta JSON inválida.")
		return

	# Se a resposta contém o estado do mundo, lida com ela.
	if "player" in json_data and "objects" in json_data:
		handle_world_state_update(json_data)

# Atualiza o estado do jogador e emite os sinais apropriados.
func handle_world_state_update(world_state):
	# Atualiza a fome.
	var new_hunger = world_state["player"]["hunger"]
	if new_hunger != self.hunger:
		self.hunger = new_hunger
		# Emite o sinal para que a UI (como o HUD) possa ser atualizada.
		emit_signal("hunger_updated", self.hunger)
	
	# Emite o sinal com os novos objetos do mundo.
	emit_signal("world_objects_updated", world_state["objects"])
```

## Passo 5: Adicionando o Jogador a um Grupo

Para que outros objetos (como a comida) possam identificar o jogador facilmente, vamos adicioná-lo a um grupo.

1.  Selecione o nó raiz `Player` na árvore de cena.
2.  Vá para a aba `Nó` (ao lado do `Inspetor`).
3.  Clique em `Grupos`.
4.  Digite `player` no campo de texto e clique em `Adicionar`.

Agora, qualquer outro script pode verificar se um corpo é o jogador usando `body.is_in_group("player")`.

## Passo 6: Usando o Jogador no Jogo

O processo de instanciar o `Player.tscn` na sua cena `Main.tscn` permanece o mesmo. No entanto, lembre-se que a cena `Main.tscn` agora também precisa conter o nó `HTTPRequest` para que o script do jogador possa encontrá-lo.

## Passo 5: Usando o Jogador no Jogo

1.  Abra sua cena principal, `Main.tscn`.
2.  Instancie a cena `Player.tscn` (usando o ícone de corrente).
3.  Posicione o jogador onde você deseja que ele comece o jogo.

Com esses passos, você tem um personagem funcional e modular, pronto para explorar o mundo do seu jogo!