
 Agora que o servidor está funcionando e testado, vamos voltar para o Godot e fazer o jogo se comunicar com ele.

Vamos criar o script para o nosso personagem. Este script será responsável por três coisas:
```
- 1. Movimentar o personagem na tela.
- 2. Fazer requisições HTTP para o nosso servidor FastAPI.
- 3. Processar as respostas do servidor para atualizar o estado do jogo.
```

**1. Configurando a Cena em Godot**

Antes de adicionar o script, certifique-se de que sua cena principal (vamos chamá-la de `Main.tscn`) tenha a seguinte estrutura:

```plaintext
- Node2D (ou Node) (renomeado para "Main")
  - CharacterBody2D (seu personagem, renomeado para "Player")
    - Sprite2D
    - CollisionShape2D
  - HTTPRequest  (um nó adicionado para fazer as chamadas de rede)

```

**2. Criando o Script do Jogador**
Anexe um novo script ao seu nó Player (por exemplo, player.gd) e cole o seguinte código:

```gdscript
# player.gd
extends CharacterBody2D

# --- Variáveis de Movimento ---
@export var speed = 200

# --- Variáveis de Rede ---
# Referência ao nó HTTPRequest que deve estar na cena principal.
# Ajuste o caminho se sua estrutura de cena for diferente.
@onready var http_request = get_node("/root/Main/HTTPRequest")
var server_url = "http://127.0.0.1:8000"

# --- Variáveis de Estado do Jogo ---
var hunger = 100

# Chamado quando o nó entra na árvore da cena pela primeira vez.
func _ready():
    # Conecta o sinal 'request_completed' do nó HTTPRequest a uma função nossa.
    # Esta função será chamada sempre que uma requisição terminar.
    http_request.request_completed.connect(_on_request_completed)

    # Vamos testar a conexão com o servidor assim que o jogo começar.
    test_server_connection()

    # Cria um Timer para pedir o status do jogador periodicamente.
    var status_update_timer = Timer.new()
    status_update_timer.wait_time = 2.0 # A cada 2 segundos
    status_update_timer.timeout.connect(update_status_from_server)
    add_child(status_update_timer)
    status_update_timer.start()

# Chamado a cada frame de física.
func _physics_process(delta):
    # Lógica de movimento simples
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    velocity = direction * speed
    move_and_slide()

# --- Funções de Comunicação com o Servidor ---

func test_server_connection():
    print("Testando conexão com o servidor...")
    http_request.request(server_url + "/")

func update_status_from_server():
    # Faz uma requisição GET para obter o status do jogador.
    http_request.request(server_url + "/player/status")

func collect_food():
    print("Jogador coletou comida! Enviando para o servidor...")
    # Faz uma requisição POST para o endpoint de coletar comida.
    # O terceiro argumento (um array vazio) é para os headers.
    # O quarto argumento é o método HTTP.
    http_request.request(server_url + "/player/collect_food", [], HTTPClient.METHOD_POST)

# --- Processamento da Resposta ---

# Esta função é chamada automaticamente quando qualquer requisição do nó HTTPRequest termina.
func _on_request_completed(result, response_code, headers, body):
    # Primeiro, verificamos se a requisição foi bem-sucedida.
    if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
        print("Erro na requisição! Código: ", response_code)
        return

    # Converte o corpo da resposta (que vem em bytes) para um objeto JSON.
    var json_data = JSON.parse_string(body.get_string_from_utf8())

    if json_data == null:
        print("Erro ao decodificar o JSON da resposta.")
        return

    # Agora, verificamos o que a resposta contém.
    if "message" in json_data:
        # Esta é a resposta do nosso endpoint de teste.
        print("Resposta do servidor: ", json_data["message"])
    elif "hunger" in json_data:
        # Esta é a resposta do status do jogador ou da coleta de comida.
        self.hunger = json_data["hunger"]
        print("Fome atualizada do servidor: ", self.hunger)
        # AQUI você pode atualizar sua interface de usuário (UI), como uma barra de fome.
```
**O que este script faz:**
1. `_ready()`: Assim que o jogo começa, ele se conecta ao sinal `request_completed` do nó `HTTPRequest`. Em seguida, ele chama a função `test_server_connection()` para verificar se a API está respondendo e inicia um `Timer` que irá pedir o status do jogador a cada 2 segundos.
2. `_physics_process()`: Controla o movimento básico do personagem usando as setas do teclado.
3. Funções de Requisição:
* test_server_connection(): Chama o endpoint / que criamos.
* update_status_from_server(): Chama GET /player/status.
* collect_food(): Chama POST /player/* collect_food. Você precisará chamar esta função de outro lugar (por exemplo, quando o jogador colidir com um item de comida).
4. `_on_request_completed()`: Esta é a função mais importante. Ela recebe a resposta do servidor, verifica se houve erros, converte a resposta de JSON para um formato que o Godot entende e atualiza as variáveis do jogo.

Agora, ao rodar seu projeto Godot (com o servidor FastAPI já em execução), você deverá ver as mensagens de log na janela de saída do Godot, confirmando que a comunicação está funcionando!