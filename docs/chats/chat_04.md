Ótima pergunta! O efeito Parallax é uma técnica visual fantástica que adiciona uma grande sensação de profundidade e profissionalismo a um jogo 2D. É o efeito que você vê quando está em um carro em movimento: as montanhas distantes parecem se mover lentamente, enquanto as árvores próximas passam voando.

Em Godot, esse efeito é surpreendentemente fácil de implementar usando dois nós principais:

ParallaxBackground: Este é o nó "gerente". Ele controla o efeito geral e precisa saber qual câmera seguir.
ParallaxLayer: Este é um filho do ParallaxBackground. Cada ParallaxLayer contém os elementos visuais (como sprites de nuvens, montanhas, etc.) e define a "velocidade" com que eles se movem.
Como Funciona a "Velocidade" (Motion Scale)
A propriedade mais importante de um ParallaxLayer é a Motion Scale (Escala de Movimento). Ela diz ao Godot o quão rápido aquela camada deve se mover em relação à câmera.

Motion Scale = (1, 1): A camada se move na mesma velocidade da câmera. Sem efeito parallax.
Motion Scale = (0, 0): A camada fica completamente parada. Perfeito para um sol distante ou um céu estático.
Motion Scale = (0.5, 0.5): A camada se move na metade da velocidade da câmera, parecendo estar mais distante.
Motion Scale = (0.2, 0.2): A camada se move a 20% da velocidade da câmera, parecendo estar muito, muito distante.
Quanto menor o valor da Motion Scale, mais distante e mais lento o objeto parecerá.

Tutorial: Adicionando um Fundo com Parallax ao seu Jogo
Vamos adicionar um fundo com nuvens distantes e colinas mais próximas à sua cena Main.tscn.

1. Adicione o Nó ParallaxBackground

Abra a sua cena Main.tscn.
Selecione o nó raiz Main.
Clique no + para adicionar um nó filho e procure por ParallaxBackground.
Importante: Na árvore de cena, arraste o ParallaxBackground para ser o primeiro filho do nó Main. Isso garante que ele seja desenhado atrás de todo o resto (jogador, cenário, comida, etc.).
2. Crie a Camada das Nuvens (Muito Distante)

Selecione o ParallaxBackground e adicione um nó filho ParallaxLayer. Renomeie-o para Nuvens.
No Inspetor do Nuvens, configure a Motion Scale para um valor baixo, como x = 0.2 e y = 0.2.
Agora, adicione um Sprite2D como filho do Nuvens.
No Inspetor do Sprite2D, carregue uma imagem de nuvens na propriedade Texture.
3. Crie a Camada das Colinas (Distância Média)

Selecione o ParallaxBackground novamente e adicione outro nó filho ParallaxLayer. Renomeie-o para Colinas.
No Inspetor do Colinas, configure a Motion Scale para um valor médio, como x = 0.5 e y = 0.5.
Adicione um Sprite2D como filho do Colinas e carregue uma imagem de colinas na Texture.
Sua árvore de cena deve se parecer com isto:

plaintext
 Show full code block 
- Main (Node2D)
  - ParallaxBackground
    - Nuvens (ParallaxLayer)
      - Sprite2D (com a imagem das nuvens)
    - Colinas (ParallaxLayer)
      - Sprite2D (com a imagem das colinas)
  - Cenario (com o TileMap)
  - Player
  - Food
  - ...
4. O Truque Final: Repetição Infinita (Mirroring)

Se você rodar o jogo agora, o fundo vai se mover, mas ele vai acabar e deixar um espaço vazio. Para criar um fundo infinito, precisamos fazer a imagem se repetir.

Selecione o Sprite2D das nuvens. No Inspetor, vá para a seção Texture e mude a propriedade Repeat para Enabled.
Agora, selecione o nó pai Nuvens (ParallaxLayer). No Inspetor, encontre a propriedade Motion Mirroring.
No campo x de Motion Mirroring, digite a largura exata em pixels da sua imagem de nuvens. Se sua imagem tem 1024px de largura, digite 1024.
Faça o mesmo para a camada Colinas (ative o Repeat no sprite e configure o Motion Mirroring na ParallaxLayer).

Agora, quando você mover seu personagem, o fundo se moverá em diferentes velocidades, criando uma bela ilusão de profundidade, e ele se repetirá infinitamente!