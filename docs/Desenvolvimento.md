# Documentação do Desenvolvimento

Este arquivo detalha a arquitetura e o fluxo de dados do projeto, servindo como um guia para entender como o cliente (Godot) e o servidor (FastAPI) trabalcam juntos.

## Arquitetura Cliente-Servidor

O projeto adota uma arquitetura cliente-servidor estrita, onde o **servidor é a única fonte de verdade**. Isso significa que o cliente é, em grande parte, uma "tela burra" que apenas renderiza o estado que o servidor lhe envia e encaminha as ações do jogador para o servidor para validação.

### 1. Backend (Servidor com FastAPI)

O cérebro do jogo, responsável por toda a lógica e persistência do estado.

*   **Tecnologia:** Python com FastAPI.
*   **Arquivo Principal:** `serve/main.py`.
*   **Estado do Jogo (`game_world`):**
    *   Um dicionário Python na memória que armazena absolutamente tudo sobre o estado atual do jogo:
        *   `player`: Contém o estado do jogador (fome, posição, etc.).
        *   `objects`: Uma lista de dicionários, onde cada dicionário representa um objeto no mundo (uma árvore, uma casa, um animal) com suas propriedades (ID, tipo, posição, quantidade de frutas, etc.).
*   **Endpoints da API:**
    *   `GET /`: Endpoint simples para verificar se o servidor está online.
    *   `GET /world/state`: O endpoint mais importante. O cliente Godot o chama periodicamente para obter o estado completo e mais recente do `game_world`.
    *   `POST /world/interact`: Usado quando o jogador realiza uma ação (ex: colher uma fruta). O cliente envia o ID do objeto e a ação, e o servidor processa a lógica, atualiza o `game_world` e retorna uma mensagem de resultado.
*   **Lógica Assíncrona:**
    *   Usa `asyncio` para executar uma tarefa em segundo plano (`update_status_periodically`) que simula a passagem do tempo, como diminuir a fome do jogador a cada 10 segundos.

### 2. Frontend (Cliente com Godot Engine)

A parte visual e interativa do jogo.

*   **Tecnologia:** Godot Engine.
*   **Estrutura de Nós Principal (`Main.tscn`):**
    *   `HTTPRequest`: Um nó global usado para todas as comunicações com o servidor.
    *   `Player`: A cena do jogador, que contém o script `player.gd`.
    *   `WorldObjects`: Um nó `Node2D` vazio que serve como um contêiner para todos os objetos do mundo que são instanciados dinamicamente.
*   **Scripts Principais:**
    *   **`player.gd` (O Comunicador):**
        *   É o principal ponto de contato com o backend.
        *   Usa um `Timer` para chamar a função `get_world_state_from_server()` a cada 2 segundos.
        *   Essa função faz uma requisição ao endpoint `/world/state`.
        *   No callback `_on_request_completed`, ele processa a resposta JSON do servidor.
        *   Ele atualiza seu próprio estado (fome) e emite sinais para o resto do jogo, como `hunger_updated` e, crucialmente, `world_objects_updated`, passando a lista de objetos recebida.
        *   Expõe uma função `interact_with_object(id, action)` que outros nós podem chamar para iniciar uma interação com o servidor.
    *   **`main.gd` (O Construtor do Mundo):**
        *   O script mais importante para a renderização dinâmica.
        *   Ele escuta o sinal `world_objects_updated` do `player.gd`.
        *   Quando o sinal é recebido, ele executa a função `_on_world_objects_updated`, que:
            1.  **Limpa** todos os filhos do nó `WorldObjects`.
            2.  **Itera** sobre a lista de dados de objetos recebida do servidor.
            3.  Usa um `match` no campo `type` de cada objeto para decidir qual cena (`FruitTree.tscn`, `House.tscn`, etc.) deve ser instanciada.
            4.  Define a `position` da nova instância.
            5.  Adiciona a instância como filha do `WorldObjects`, fazendo-a aparecer no jogo.

## Fluxo de Dados de Interação (Exemplo: Colher Fruta)

1.  O jogador move o personagem `Player` para perto de uma `FruitTree`.
2.  A `FruitTree` detecta a presença do jogador (provavelmente usando um `Area2D`).
3.  O script da `FruitTree` chama a função `get_node("/root/Main/Player").interact_with_object(self.object_id, "harvest")`.
4.  O `player.gd` recebe essa chamada e envia uma requisição **POST** para o endpoint `/world/interact` do servidor, com um corpo JSON contendo o ID da árvore e a ação "harvest".
5.  O servidor FastAPI recebe a requisição, encontra a árvore na lista `game_world["objects"]`, diminui sua contagem de `fruits`, aumenta a `hunger` do jogador e retorna uma mensagem de sucesso.
6.  A próxima vez que o `player.gd` chamar o `/world/state`, ele receberá o novo estado do jogador (fome restaurada) e da árvore (menos uma fruta), e o `main.gd` irá redesenhar o mundo para refletir isso.
