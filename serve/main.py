from fastapi import FastAPI
import asyncio
import copy

app = FastAPI(
    title="Servidor do Jogo de Aventura",
    description="API para gerenciar o estado do mundo do jogo.",
    version="0.2.0",
)

# --- ESTADO INICIAL CONSTANTE ---
# Este dicionário serve como um "template" para um novo jogo. Nunca será modificado.
INITIAL_GAME_WORLD = {
    "version": "2.0",
    "player": {
        "hunger": 0, # LÓGICA INVERTIDA: 0 = Satisfeito
        "position": {"x": 557, "y": 528} 
    },
    "objects": [
        # Estes são os objetos que o Godot vai desenhar na tela.
        {"id": "apple_tree_1", "type": "fruit_tree", "fruits": 5, "position": {"x": 800, "y": 528}},
    ],
}

# --- Estado Ativo do Mundo do Jogo ---
# Esta variável será modificada durante o jogo e resetada a cada nova partida.
game_world = {}

# Flag para controlar se a lógica do jogo (como a fome) já começou.
game_started = False

@app.get("/", tags=["Root"])
async def read_root():
    """Retorna uma mensagem de boas-vindas."""
    return {"message": "Servidor do jogo de aventura está online!"}

@app.post("/world/reset", tags=["World"])
async def reset_world():
    """Reseta o estado do mundo para o estado inicial."""
    global game_world, game_started
    game_world = copy.deepcopy(INITIAL_GAME_WORLD)
    game_started = False # Garante que a lógica de fome reinicie corretamente.
    print("--- MUNDO DO JOGO RESETADO PARA O ESTADO INICIAL ---")
    return {"message": "Mundo do jogo resetado com sucesso."}

@app.get("/world/state", tags=["World"])
async def get_world_state():
    """Retorna o estado completo do mundo do jogo."""
    global game_started
    if not game_started:
        print("Primeira conexão do cliente, iniciando a lógica do jogo.")
        game_started = True
    print(f"--- Enviando estado do mundo para o cliente: {game_world}") # DEBUG
    return game_world

@app.post("/world/interact", tags=["World"])
async def interact_with_object(interaction: dict):
    """
    Processa uma interação do jogador com um objeto do mundo.
    Exemplo de corpo da requisição: {"object_id": "apple_tree_1", "action": "harvest"}
    """
    object_id = interaction.get("object_id")
    action = interaction.get("action")
    print(f"--- Interação recebida: object_id={object_id}, action={action}") # DEBUG

    if not object_id or not action:
        print("--- Erro: ID do objeto e ação são necessários.") # DEBUG
        return {"error": "ID do objeto e ação são necessários."}

    # Encontra o objeto no mundo
    target_object = next((obj for obj in game_world["objects"] if obj["id"] == object_id), None)

    if not target_object:
        print(f"--- Erro: Objeto com ID {object_id} não encontrado.") # DEBUG
        return {"error": f"Objeto com ID {object_id} não encontrado."}

    # Lógica de interação
    if action == "harvest" and target_object["type"] == "fruit_tree":
        if target_object["fruits"] > 0:
            target_object["fruits"] -= 1
            # Gera um ID único para a nova maçã
            new_apple_id = f"apple_{object_id}_{target_object['fruits']}"
            # Adiciona a maçã ao mundo, perto da árvore
            game_world["objects"].append({
                "id": new_apple_id,
                "type": "food",
                "position": {
                    "x": target_object["position"]["x"] + 50, # Perto da árvore
                    "y": target_object["position"]["y"]
                }
            })
            print(f"--- Maçã '{new_apple_id}' criada. Frutas restantes na árvore: {target_object['fruits']}") # DEBUG
            return {"message": f"Você colheu uma fruta de {object_id}!", "object_status": target_object}
        else:
            print(f"--- Não há mais frutas em {object_id}.") # DEBUG
            return {"message": f"Não há mais frutas em {object_id}."}
    elif action == "eat" and target_object["type"] == "food":
        player = game_world["player"]
        player["hunger"] = max(player["hunger"] - 25, 0) # LÓGICA INVERTIDA: Comer diminui a fome. max() evita fome negativa.
        
        # Remove a comida do mundo
        game_world["objects"] = [obj for obj in game_world["objects"] if obj["id"] != object_id]
        
        print(f"--- Jogador comeu '{object_id}'. Fome atual: {player['hunger']}. Objetos no mundo: {[obj['id'] for obj in game_world['objects']]}") # DEBUG
        return {"message": f"Você comeu {object_id} e sua fome diminuiu!", "player_status": player}
    
    print(f"--- Ação '{action}' desconhecida ou não aplicável a '{object_id}'.") # DEBUG
    return {"error": f"Ação '{action}' desconhecida ou não aplicável a '{object_id}'."}


async def update_status_periodically():
    """Função em segundo plano que atualiza o estado do mundo (fome do jogador)."""
    while True:
        print(f"DEBUG SERVER: Checking hunger update. game_started: {game_started}, current hunger: {game_world.get('player', {}).get('hunger')}")
        # A fome aumenta (piora) a cada 10 segundos.
        await asyncio.sleep(10)
        
        # Só atualiza a fome se o jogo tiver sido iniciado (após o primeiro GET em /world/state).
        if game_started:
            player = game_world.get("player")
            if player and player["hunger"] < 100:
                player["hunger"] += 2 # A fome AUMENTA com o tempo.
                print(f"Fome do jogador aumentou para: {player['hunger']}")

@app.on_event("startup")
async def on_startup():
    """Inicia a tarefa de fundo quando o servidor é iniciado."""
    # Garante que o mundo seja inicializado na inicialização do servidor
    await reset_world() 
    asyncio.create_task(update_status_periodically())