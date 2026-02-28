extends Node2D

var thoughts := [
	"his soul flowing down the river Styx, looking at the water's surface and seeing the most beautiful person he ever saw smiling back at him. Never having felt closer.",
	"As he felt a love that overrode all other sense of self-preservation.\nWhat was his self worth if it couldn't be with himself?",
	"finally seeing what everyone else saw about him. Finally able to believe everyone that he is the love-worthiest human."
]

var current_thought = 0
@export var time_window := 2.6
var counter = 0.0

@onready var label : RichTextLabel = $Control/BGText

func _ready():
	set_bg_text()

func _process(delta):
	counter += delta
	if counter >= time_window :
		if(current_thought < thoughts.size()-1):
			current_thought += 1
		else: current_thought = 0
		set_bg_text()
		counter = 0
		
		

func set_bg_text():
	label.text = "[fadeIn start=-1 speed=15 random=false]One must imagine Narcissus happy[/fadeIn]\n\n[fadeIn start=-1 speed=15 delay=65 random=true]"+thoughts[current_thought]+"[/fadeIn]"
	print(label.get_parsed_text())
	print(label.get_parsed_text().length())
	print(label.get_parsed_text().length() * 0.14)
	time_window = label.get_parsed_text().length() * 0.14
