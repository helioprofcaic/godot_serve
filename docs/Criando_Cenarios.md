# Tutorial: Criando Cenários Visuais e Interativos

Este tutorial aborda duas técnicas essenciais para construir o mundo do seu jogo: criar um fundo com sensação de profundidade (efeito parallax) e criar objetos de cenário com os quais o jogador pode colidir.

## 1. Criando um Fundo com Efeito Parallax (Céu e Nuvens)

O efeito parallax é o que faz com que objetos distantes (como nuvens) se movam mais devagar que objetos próximos, criando uma ilusão de profundidade.

### Como Funciona

Usamos dois tipos de nós:
*   **`ParallaxBackground`**: O nó principal que gerencia o efeito.
*   **`ParallaxLayer`**: Um filho do `ParallaxBackground`. Cada camada contém imagens e se move a uma velocidade diferente, controlada pela propriedade `Motion Scale`. Quanto menor o valor, mais lento e distante o objeto parece.

### Passo a Passo

1.  **Adicione o Nó Principal:**
    *   Na sua cena `Main.tscn`, adicione um nó `ParallaxBackground`.
    *   **Importante:** Na árvore de cena, posicione-o no topo da lista para que ele seja desenhado atrás de tudo.

2.  **Crie a Camada do Céu (Estática):**
    *   Adicione um `ParallaxLayer` como filho do `ParallaxBackground`.
    *   No `Inspetor` deste `ParallaxLayer`, deixe a `Motion Scale` em `(0, 0)`. Isso fará com que ele fique completamente parado.
    *   Adicione um `Sprite2D` como filho deste `ParallaxLayer` e coloque a imagem do seu céu na propriedade `Texture`.

3.  **Crie a Camada das Nuvens (Lenta):**
    *   Adicione **outro** `ParallaxLayer` como filho do `ParallaxBackground`.
    *   No `Inspetor`, defina a `Motion Scale` para um valor baixo, como `(0.2, 0.2)`.
    *   Adicione um `Sprite2D` como filho desta camada e coloque a imagem de uma nuvem.
    *   **Para criar um fundo infinito:**
        *   Selecione o `Sprite2D` da nuvem. No `Inspetor`, na seção `Texture`, mude `Repeat` para `Enabled`.
        *   Selecione o nó pai `ParallaxLayer` da nuvem. No `Inspetor`, na propriedade `Motion Mirroring`, digite a largura em pixels da sua imagem de nuvem no campo `x`. Isso fará a imagem se repetir perfeitamente.

## 2. Criando Cenário Colidível (Floresta com Chão)

Para criar um chão ou uma parede a partir de uma imagem, não basta usar um `Sprite2D`, pois ele não tem física. Precisamos combiná-lo com um corpo físico.

### Como Funciona

Usamos uma combinação de três nós:
*   **`StaticBody2D`**: O nó principal. Representa um objeto físico que não se move.
*   **`Sprite2D`**: Filho do `StaticBody2D`. É a parte visual, a imagem da sua floresta.
*   **`CollisionShape2D` ou `CollisionPolygon2D`**: Filho do `StaticBody2D`. É a forma de colisão invisível que o jogador irá tocar.

### Passo a Passo

1.  **Crie o Corpo Estático:**
    *   Na sua cena `Main.tscn`, adicione um nó `StaticBody2D`. Renomeie-o para algo descritivo, como `Floresta`.

2.  **Adicione o Visual:**
    *   Adicione um `Sprite2D` como filho do `StaticBody2D` e coloque a imagem da sua floresta na propriedade `Texture`.

3.  **Desenhe a Colisão:**
    *   Adicione um `CollisionPolygon2D` como filho do `StaticBody2D`.
    *   Com o `CollisionPolygon2D` selecionado, use as ferramentas no topo da janela de visualização para desenhar um polígono que contorne a área do chão ou das paredes na sua imagem. Clique para adicionar pontos e clique no primeiro ponto para fechar a forma.

4.  **Controle a Ordem de Desenho (Z Index):**
    *   Se o jogador aparecer atrás da floresta, selecione o nó `Player` e, no `Inspetor`, aumente seu `Z Index` para um valor como `10`. Isso garante que ele seja sempre desenhado na frente do cenário.

Com essas técnicas, você pode construir mundos complexos, visualmente atraentes e interativos.