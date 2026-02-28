@tool
extends RichTextEffect
class_name FadeIn

var bbcode = "fadeIn"
var set_glyphs = [""]
var shuffled = false

func _process_custom_fx(char_fx: CharFXTransform) -> bool:
	var speed = char_fx.env.get("speed", 10)
	var start_index = char_fx.env.get("start", -1)
	var initial_delay = char_fx.env.get("delay", 0)
	var last_character_index = char_fx.env.get("last", 3)
	#if char_fx.elapsed_time > char_fx.range.y:
		#print(char_fx.elapsed_time)
		#return true
	if start_index <= -1:
		start_index = (char_fx.elapsed_time * speed) - char_fx.relative_index - initial_delay #- char_fx.relative_index
	
	if char_fx.relative_index > start_index + 3 :#|| char_fx.relative_index  :
		char_fx.color.a = 0
	if char_fx.relative_index == start_index + 3:
		char_fx.color.a = randf_range(0.1, 0.2) if (char_fx.env.get("random", true)) else 0.2
	if char_fx.relative_index == start_index + 2:
		char_fx.color.a = randf_range(0.1, 0.5) if (char_fx.env.get("random", true)) else 0.5
	if char_fx.relative_index == start_index + 1:
		char_fx.color.a = randf_range(0.1, 0.75) if (char_fx.env.get("random", true)) else 0.75
		#print(char_fx.elapsed_time)
	if(char_fx.relative_index <= start_index):
		#print(char_fx.elapsed_time)
		char_fx.color.a = 1
	#print(start_index)
	return true
	#if(speed == 0 || speed == 0.): speed = 1
	#var vertical_magnitude = char_fx.env.get("v", 1)
	##char_fx.offset.y = char_fx.relative_index * char_fx.elapsed_time
	#if(char_fx.offset.y > 0.0):
		#char_fx.offset.y += (speed * char_fx.elapsed_time  ) / char_fx.glyph_count
	##char_fx.offset.x = horizontal_magnitude * sin(Vector2(char_fx.elapsed_time, char_fx.elapsed_time).dot(Vector2(12.34067, 94.2436))) / 100000
	##print(char_fx.offset.y)
	##print(char_fx.elapsed_time)
	##char_fx.offset.y += randf_range(0, vertical_magnitude)
	#
	#var duration = char_fx.env.get("duration", 1.0)
	#var t  = (char_fx.elapsed_time) /  char_fx.relative_index  * duration
	#var a = clamp(t, 0.0, 1.0)
	#char_fx.color.a = a
	#return true

#5.15643655555554
#4.12083366666666

#0.983
#1.983
#2.989
#14
