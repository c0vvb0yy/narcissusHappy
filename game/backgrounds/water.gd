extends Node2D

var thoughts := [
	"his soul flowing down the river Styx, looking at the water's surface and seeing the most beautiful person he ever saw smiling back at him. Never having felt closer.",
	"As he felt a love that overrode all other sense of self-preservation.\nWhat was his self worth if it couldn't be with himself?",
	"finally seeing what everyone else saw about him. Finally able to believe everyone that he is the love-worthiest human."
]

var current_thought = 0
@export var time_window := 20.0
@export var speed := 10.0
var counter = 0.0

func _ready():
	set_bg_text()

func _process(delta):
	counter += delta / speed
	if counter >= time_window:
		if(current_thought < thoughts.size()-1):
			current_thought += 1
		else: current_thought = 0
		set_bg_text()
		counter = 0
		
		

func set_bg_text():
	$Control/BGText.text = "[fadeIn start=-1 speed=15 random=false]One must imagine Narcissus happy[/fadeIn]\n\n[fadeIn start=-1 speed=12 delay=55 random=true]"+thoughts[current_thought]+"[/fadeIn]"


func _on_bg_text_finished():
	print("finished!")
	pass # Replace with function body.
