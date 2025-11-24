# Como Usar o Projeto

Este guia rápido irá ajudá-lo a configurar e executar o ambiente de desenvolvimento completo, incluindo o servidor de backend e o cliente do jogo.

## Pré-requisitos

*   **Python 3.7+** instalado.
*   **Godot Engine 4.x** instalada.
*   Um terminal ou linha de comando.

## Passo 1: Configurando e Executando o Backend (Servidor)

O servidor é o cérebro do jogo e precisa estar em execução para que o cliente Godot funcione corretamente.

1.  **Navegue até a Pasta do Servidor:**
    Abra seu terminal e navegue até a pasta `serve` dentro do projeto:
    ```bash
    cd serve
    ```

2.  **Crie e Ative um Ambiente Virtual (Recomendado):**
    É uma boa prática isolar as dependências do projeto.
    ```bash
    # Crie o ambiente virtual
    python -m venv .venv

    # Ative o ambiente (Windows)
    .venv\Scripts\activate

    # Ative o ambiente (macOS/Linux)
    source .venv/bin/activate
    ```

3.  **Instale as Dependências:**
    Com o ambiente virtual ativado, instale os pacotes Python necessários. O arquivo `requirements.txt` ainda não existe, então vamos listar os pacotes principais. Você pode instalá-los diretamente:
    ```bash
    pip install fastapi "uvicorn[standard]"
    ```
    *Observação: Se um arquivo `requirements.txt` for adicionado no futuro, você poderá usar `pip install -r requirements.txt`.*

4.  **Inicie o Servidor:**
    Execute o servidor usando o `uvicorn`. Ele irá recarregar automaticamente se você fizer alterações no código.
    ```bash
    uvicorn main:app --reload
    ```

5.  **Verifique se Está Funcionando:**
    Abra seu navegador e acesse [http://127.0.0.1:8000](http://127.0.0.1:8000). Você deve ver a mensagem `{"message":"Servidor do jogo de aventura está online!"}`. Você também pode ver a documentação interativa da API em [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs).

## Passo 2: Executando o Frontend (Cliente Godot)

Com o servidor em execução, agora você pode iniciar o cliente do jogo.

1.  **Abra o Projeto no Godot:**
    *   Inicie a Godot Engine.
    *   Na tela do Gerenciador de Projetos, clique em `Importar`.
    *   Navegue até a pasta `godot_client` dentro do diretório do projeto e selecione o arquivo `project.godot`.

2.  **Execute o Jogo:**
    *   Com o projeto aberto no editor da Godot, pressione a tecla `F5` (ou clique no botão `Executar` no canto superior direito).
    *   A janela do jogo será aberta.

## Como Funciona a Interação

*   O jogo em Godot fará requisições HTTP para o servidor FastAPI em `http://127.0.0.1:8000`.
*   O servidor processará essas requisições, atualizará o estado do jogo (como a fome do jogador) e enviará de volta o estado atualizado.
*   O cliente Godot então usará essa informação para atualizar a interface e os objetos no mundo do jogo.

Se ambos os componentes estiverem em execução, você poderá controlar o personagem no mundo do jogo, e seu estado será totalmente gerenciado pelo servidor Python!
