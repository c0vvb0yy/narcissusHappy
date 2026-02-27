extends RichTextLabel

var counter = 1
var reversing = false
var countdown = 1

var fadeIn: FadeIn

#func _ready():
	
	#print(self.custom_effects)
	#print(self.visible_ratio)
	#print(self.visible_characters)
	#print("first written")
	#fadeIn = FadeIn.new()
	#
	#install_effect(fadeIn)
	#self.parse_bbcode("[wave amp=5.0 freq=15.0 connected=0][shake rate=8.0 level=2 connected=0]")
	#print(self.custom_effects)
	#self.push_context()
	#self.push_customfx(fadeIn, {"start": 0})
	#print(self.custom_effects)
	#print(self.text)

func ready_visible_characters():
	self.visible_characters = 0
	self.visible_ratio = 1
	print(self.visible_ratio)

func process_visible_characters():
	self.visible_characters = countdown
	print(self.visible_characters)
	

func _process(delta):
	counter += 1
	if counter >= 1:
		countdown += 1
		#print(self.tags)
		self.visible_ratio = 1
		self.pop_context()
		print(self.visible_characters)
		print(self.custom_effects)
		self.push_context()
		self.push_customfx(fadeIn, {"start": countdown})
		print(self.custom_effects)
		#self.append_text("[fade start=" + str(countdown) + " length=2]" + self.text + "[/fade]")
		print(self.text)
		print(countdown)
		counter = 0

	#self.parse_bbcode("[wave amp=5.0 freq=15.0 connected=0][shake rate=8.0 level=2 connected=0]" + self.text + "[/shake][/wave]")
	
