# Apresentação do Projeto: Godot com Backend em Python

Bem-vindo à documentação do nosso projeto de jogo, uma demonstração de como integrar um cliente de jogo feito na **Godot Engine** com um servidor de backend robusto desenvolvido em **Python** usando o framework **FastAPI**.

## Visão Geral

Este projeto foi criado para servir como um exemplo prático e um ponto de partida para desenvolvedores que desejam construir jogos com uma arquitetura cliente-servidor. Em vez de manter toda a lógica e o estado do jogo no cliente (o que pode ser inseguro e difícil de gerenciar), nós separamos as responsabilidades:

*   **O Backend (Servidor):** É a autoridade central, o "cérebro" do jogo. Ele gerencia o estado de todos os jogadores e objetos no mundo, processa as regras do jogo (como a passagem do tempo e a fome) e valida as ações dos jogadores.
*   **O Frontend (Cliente Godot):** É a parte visual e interativa. Sua principal responsabilidade é renderizar o mundo do jogo com base nos dados recebidos do servidor, capturar os comandos do jogador e enviá-los ao backend para processamento.

## Tecnologias Utilizadas

*   **Godot Engine:** Uma engine de jogos 2D e 3D de código aberto, conhecida por sua flexibilidade e facilidade de uso.
*   **Python:** Uma linguagem de programação versátil e poderosa, ideal para o desenvolvimento de servidores.
*   **FastAPI:** Um framework web moderno e de alta performance para a construção de APIs em Python.
*   **HTTP e JSON:** O cliente e o servidor se comunicam através de requisições HTTP, trocando dados no formato JSON, um padrão leve e universal.

## O que este Projeto Demonstra

*   Como estruturar um jogo com uma arquitetura cliente-servidor.
*   Como usar o nó `HTTPRequest` no Godot para se comunicar com uma API externa.
*   Como criar um servidor em Python com FastAPI para gerenciar o estado de um jogo.
*   Como desserializar dados JSON no Godot para atualizar dinamicamente o mundo do jogo.
*   Um fluxo de interação completo: o jogador pressiona uma tecla, o Godot envia uma requisição, o FastAPI processa a ação, atualiza o estado do mundo e o Godot reflete essa mudança visualmente.

Explore os outros documentos para aprender a usar o projeto, entender os detalhes do desenvolvimento e seguir os tutoriais passo a passo.
