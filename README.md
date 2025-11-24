# Godot com Backend em Python (FastAPI)

Este projeto é um exemplo de um jogo 2D desenvolvido com a **Godot Engine** que se comunica com um servidor de backend feito em **Python** com **FastAPI**. Ele demonstra uma arquitetura cliente-servidor, onde o estado do jogo é gerenciado de forma autoritativa pelo servidor.

![Godot Client](docs/janela_jogo.png) <!-- Adicione um screenshot do seu jogo aqui -->

##  Apresentação do Projeto



O projeto é dividido em duas partes principais:

1.  **`godot_client/` (Frontend):** O cliente do jogo, desenvolvido com a Godot Engine. É responsável por renderizar o mundo, capturar a entrada do jogador e se comunicar com o servidor.
2.  **`serve/` (Backend):** O servidor, desenvolvido com FastAPI. Ele gerencia o estado do mundo, a lógica do jogo (fome, interações) e atua como a fonte da verdade.

Para uma explicação detalhada da arquitetura, consulte o documento de [Desenvolvimento](./docs/Desenvolvimento.md).

## Como Executar o Projeto

Para executar o projeto, você precisará ter o **servidor de backend** e o **cliente Godot** rodando simultaneamente.

### 1. Backend (Servidor FastAPI)

O servidor é o cérebro do jogo e deve ser iniciado primeiro.

1.  **Navegue até a pasta do servidor:**
    ```bash
    cd serve
    ```

2.  **Crie e ative um ambiente virtual (recomendado):**
    ```bash
    # Crie o ambiente
    python -m venv .venv
    # Ative no Windows
    .venv\Scripts\activate
    # Ative no macOS/Linux
    source .venv/bin/activate
    ```

3.  **Instale as dependências:**
    Use o arquivo `requirements.txt` para instalar todas as bibliotecas necessárias.
    ```bash
    pip install -r requirements.txt
    ```

4.  **Inicie o servidor:**
    ```bash
    uvicorn main:app --reload
    ```
    O servidor estará disponível em `http://127.0.0.1:8000`. Você pode acessar a documentação interativa da API em `http://127.0.0.1:8000/docs`.

### 2. Frontend (Cliente Godot)

Com o servidor em execução, você pode iniciar o cliente do jogo.

1.  **Abra a Godot Engine.**
2.  Clique em **Importar** e selecione o arquivo `project.godot` dentro da pasta `godot_client`.
3.  Com o projeto aberto, pressione **F5** para executá-lo.

O jogo irá se conectar automaticamente ao servidor local.

## Documentação Completa

Toda a documentação do projeto, incluindo tutoriais e explicações detalhadas, está na pasta `docs/`.

*   **[Apresentação do Projeto](./docs/Apresentação.md):** Uma visão geral da arquitetura e das tecnologias.
*   **[Como Usar](./docs/Como_usar.md):** Instruções detalhadas de setup.
*   **[Desenvolvimento](./docs/Desenvolvimento.md):** Detalhes técnicos sobre o fluxo de dados e a comunicação.
*   **Tutoriais:**
    *   [Criando o Jogador](./docs/Criando_O_Jogador.md)
    *   [Criando Cenários](./docs/Criando_Cenarios.md)
    *   [Criando Itens Coletáveis](./docs/Criando_Itens_Coletaveis.md)

## Estrutura de Pastas

```
.
├── .venv/                   # Ambiente virtual do Python
├── docs/                     # Documentação do projeto
├── godot_client/             # Projeto do cliente Godot
│   ├── player.gd
│   ├── main.gd
│   └── project.godot
├── serve/                    # Projeto do servidor FastAPI
│   ├── main.py
│   └── requirements.txt
└── README.md                 # Este arquivo
```
