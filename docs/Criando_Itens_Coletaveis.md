# Tutorial: Criando Itens Coletáveis (Comida)

Este tutorial explica como criar um item coletável para o nosso jogo. O objetivo é que, quando o jogador passar por cima deste item, ele seja "coletado" (desapareça) e a fome do jogador seja restaurada.

## A Escolha do Nó: `Area2D`

Para um item que precisa detectar a presença do jogador sem causar uma colisão física (o jogador não deve "bater" na comida, mas sim passar por ela), o nó `Area2D` é a escolha perfeita. Ele é especializado em detectar quando outros corpos entram ou saem de sua área.

## Passo 1: Criando a Cena `Food.tscn`

1.  **Nova Cena:** No Godot, vá em `Cena` -> `Nova Cena`.
2.  **Nó Raiz:** Clique em `Outro Nó` e na janela de busca, procure por `Area2D`. Clique em `Criar`.
3.  **Renomear:** Renomeie o nó `Area2D` para `Food`.

## Passo 2: Adicionando o Visual (`Sprite2D`)

Um `Area2D` é invisível. Precisamos dar a ele uma imagem.

1.  Com o nó `Food` selecionado, clique no ícone `+` para adicionar um nó filho.
2.  Escolha `Sprite2D`.
3.  No `Inspetor` do `Sprite2D`, arraste o arquivo `icon.svg` do painel `Sistema de Arquivos` para a propriedade `Texture`.
4.  **(Opcional)** Para diferenciar a comida do jogador, no `Inspetor` do `Sprite2D`, vá para a seção `Visibility` -> `Modulate` e mude a cor para um verde ou amarelo.

## Passo 3: Adicionando a Área de Detecção (`CollisionShape2D`)

O `Area2D` precisa saber qual é a sua área de detecção.

1.  Selecione o nó `Food` novamente e adicione um nó filho `CollisionShape2D`.
2.  Você verá um aviso. No `Inspetor` do `CollisionShape2D`, clique em `[vazio]` ao lado da propriedade `Shape`.
3.  Escolha `Novo RectangleShape2D` (ou `CircleShape2D`).
4.  Use as alças na janela de visualização para ajustar o tamanho da forma de colisão para cobrir a área do seu sprite.

## Passo 4: Criando a Lógica (`food.gd`)

Agora, vamos adicionar o script que fará a mágica acontecer.

1.  Selecione o nó raiz `Food` e anexe um novo script a ele, salvando-o como `food.gd`.
2.  Cole o seguinte código:

```gdscript
# food.gd
extends Area2D

# O ID deste objeto específico, que será fornecido pelo servidor.
var object_id: String

# Esta função é chamada automaticamente quando um corpo entra na área.
func _on_body_entered(body):
	# Verificamos se o corpo que entrou é o nosso jogador.
	if body.is_in_group("player"):
		# Em vez de o item se destruir, ele pede ao jogador para interagir com ele.
		# O servidor então decidirá o que acontece.
		body.interact_with_object(object_id, "collect")
		
		# O item não se remove mais. O servidor decidirá se ele deve desaparecer,
		# e a cena principal irá removê-lo na próxima atualização de estado.
		# queue_free()
```

## Passo 5: Conectando o Sinal

O passo de conectar o sinal `body_entered` ao script `food.gd` permanece exatamente o mesmo.

1.  Selecione o nó raiz `Food`.
2.  Vá para a aba `Nó` -> `Sinais`.
3.  Dê um duplo clique em `body_entered(body: Node2D)` e conecte-o à função `_on_body_entered` no seu script.

## Passo 6: Como Funciona no Novo Sistema

No nosso novo sistema orientado pelo servidor, o fluxo de coleta é diferente:

1.  O servidor envia o estado do mundo, que inclui um objeto do tipo "food" com um ID único.
2.  A cena `Main.tscn` instancia a cena `Food.tscn` e define a variável `object_id` dela.
3.  Quando o jogador entra na `Area2D` da comida, o script `food.gd` agora chama a função `interact_with_object` no jogador, passando seu `object_id`.
4.  O jogador envia uma requisição ao servidor.
5.  O servidor processa a coleta, remove a comida do seu estado de mundo e aumenta a fome do jogador.
6.  Na próxima vez que o cliente pedir o estado do mundo, o objeto de comida não estará mais na lista, e o `Main.tscn` não o recriará, fazendo-o desaparecer da tela.