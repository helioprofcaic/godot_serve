# hud.gd
extends CanvasLayer

# Referências para os nós da nossa interface
@onready var progress_bar = $ProgressBar
@onready var hunger_value_label = $HungerValueLabel
@onready var game_over_label = $GameOverLabel

# Esta função é chamada automaticamente quando o sinal "hunger_updated" do jogador é recebido.
func _on_player_hunger_updated(new_hunger_value):
	# Calcula o valor da "vida" invertendo o valor da fome.
	# Se a fome é 0, a vida é 100. Se a fome é 100, a vida é 0.
	var life_value = 100 - new_hunger_value
	progress_bar.value = life_value
	
	# Atualiza o texto do label para mostrar a fome atual
	hunger_value_label.text = "Fome: " + str(new_hunger_value) + "%"

# Esta função será chamada quando o sinal "player_died" for recebido.
func _on_player_died():
	game_over_label.show()
