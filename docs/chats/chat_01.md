
# Godot Adventure Game com Servidor FastAPI

## Arquitetura do Jogo

Nossa arquitetura será a seguinte:

- Godot (Cliente): Será responsável pela renderização dos gráficos, controle do personagem pelo jogador e por fazer requisições HTTP para o nosso servidor.
- FastAPI (Servidor): Manterá o estado do jogo, como o nível de fome do personagem e a lógica de sobrevivência.

## Parte 1: Criando o Servidor com FastAPI
O servidor FastAPI irá gerenciar a lógica de sobrevivência do nosso personagem.

1. Configurando o Ambiente

Primeiro, instale o FastAPI e o Uvicorn (um servidor ASGI para rodar nossa aplicação):

```sh
# pip install fastapi uvicorn
pip install fastapi uvicorn
```
2. Criando o Servidor

Crie um arquivo chamado main.py. Este servidor terá rotas para:

- Obter o status atual do jogador (nível de fome).
- Informar ao servidor que o jogador coletou comida.
- Reduzir a fome do jogador ao longo do tempo.
```python
 
from fastapi import FastAPI
import asyncio

app = FastAPI()

# Estado inicial do jogador

player_status = {
    "hunger": 100
}

@app.get("/player/status")
async def get_player_status():
    """Retorna o status atual do jogador."""
    return player_status

@app.post("/player/collect_food")
async def collect_food():
    """Aumenta a fome do jogador quando ele coleta comida."""
    player_status["hunger"] = min(player_status["hunger"] + 25, 100)
    return player_status

async def decrease_hunger():
    """Diminui a fome do jogador ao longo do tempo."""
    while True:
        await asyncio.sleep(5)  # A cada 5 segundos
        if player_status["hunger"] > 0:
            player_status["hunger"] -= 2

@app.on_event("startup")
async def startup_event():
    """Inicia a tarefa de diminuir a fome em segundo plano."""
    asyncio.create_task(decrease_hunger())

```
3. Rodando o Servidor

Para iniciar o servidor, execute o seguinte comando no seu terminal, no mesmo diretório do arquivo main.py:
```sh
uvicorn main:app --reload
```
Seu servidor estará rodando em http://127.0.0.1:8000. Você pode acessar http://127.0.0.1:8000/docs no seu navegador para ver a documentação interativa da API.

## Parte 2: Criando o Jogo em Godot 2D
Agora, vamos criar o jogo em Godot que irá se comunicar com o nosso servidor FastAPI.

1. Configurando o Projeto Godot

Abra o Godot e crie um novo projeto 2D.
Crie uma cena principal (por exemplo, Main.tscn).

2. Criando o Personagem

- Crie uma nova cena para o personagem.
- Use um `CharacterBody2D` como nó raiz.
- Adicione um `Sprite2D` para a aparência do personagem e um `CollisionShape2D` para a física.
- Adicione um script ao CharacterBody2D para controlar o movimento.
**Exemplo de script de movimento do personagem (player.gd):**

```gdscript
 Show full code block 
extends CharacterBody2D

@export var speed = 200

func _physics_process(delta):
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    velocity = direction * speed
    move_and_slide()
    
```
3. Criando os Alimentos

Crie uma nova cena para os alimentos.
Use um Area2D como nó raiz. Isso nos permitirá detectar quando o jogador entra na área do alimento.
Adicione um Sprite2D para a aparência do alimento e um CollisionShape2D.
Conecte o sinal body_entered do Area2D a um script.
Exemplo de script do alimento (food.gd):

```gdscript
 
extends Area2D

func _on_body_entered(body):
    if body.name == "Player":
        # O jogador coletou o alimento
        # Aqui faremos a requisição para o servidor
        get_parent().get_node("Player").collect_food()
        queue_free() # Remove o alimento da cena
```
4. Comunicando com o Servidor FastAPI

Na cena principal (Main.tscn), adicione um nó HTTPRequest. Vamos usá-lo para fazer as chamadas para a nossa API.

No script do seu jogador (player.gd), adicione a lógica para fazer as requisições:

```gdscript

extends CharacterBody2D

@export var speed = 200

# Referência ao nó HTTPRequest
@onready var http_request = get_node("/root/Main/HTTPRequest")

var hunger = 100

func _ready():
    # Conecta o sinal de requisição completa a uma função
    http_request.request_completed.connect(_on_request_completed)
    # Inicia um timer para atualizar o status do jogador periodicamente
    var timer = Timer.new()
    timer.wait_time = 1.0
    timer.timeout.connect(update_status)
    add_child(timer)
    timer.start()

func _physics_process(delta):
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    velocity = direction * speed
    move_and_slide()

func collect_food():
    # Faz uma requisição POST para o endpoint de coletar comida
    http_request.request("http://127.0.0.1:8000/player/collect_food", [], HTTPClient.METHOD_POST)

func update_status():
    # Faz uma requisição GET para obter o status do jogador
    http_request.request("http://127.0.0.1:8000/player/status")

func _on_request_completed(result, response_code, headers, body):
    var json = JSON.parse_string(body.get_string_from_utf8())
    if json:
        hunger = json["hunger"]
        print("Nível de fome atual: ", hunger)
        # Aqui você pode atualizar uma barra de fome na UI do jogo

```
5. Montando a Cena Principal

* Na sua cena `Main.tscn`, instancie o seu jogador e alguns alimentos.
* Adicione o nó `HTTPRequest`.
* Adicione uma interface de usuário (UI) para mostrar o nível de fome do jogador.

**Próximos Passos**
Com essa estrutura, você tem a base para o seu jogo. A partir daqui, você pode expandir o projeto:

- **Interface do Usuário:** Crie uma barra de fome que seja atualizada em tempo real.
- **Mais Interações:** Adicione diferentes tipos de alimentos que recuperam diferentes quantidades de "fome".
- **Estado de Morte:** Se a fome do jogador chegar a zero, implemente uma lógica de "game over".
- **Persistência de Dados:** Use um banco de dados como o SQLite ou PostgreSQL com o FastAPI para salvar o progresso do jogador.
- **WebSockets:** Para uma comunicação em tempo real mais eficiente, você pode usar WebSockets com FastAPI, o que é ideal para jogos multiplayer ou para atualizações de estado mais rápidas.
Este é um ótimo projeto para explorar a integração entre um motor de jogo e um serviço web moderno. Boa sorte com o desenvolvimento

