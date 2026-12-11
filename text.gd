extends RichTextLabel
class_name Log


func log_print(message: String) -> void:
	text += "\n" + message

func clear_lines(lines_to_clear: int):
	for i in lines_to_clear: remove_paragraph(get_paragraph_count()-1)

func clear_terminal():
	text = ""

func clamp(minCap, value, maxCap):
	return min(max(minCap, value), maxCap)


#func randint():
#	pass

#func randchoice():
#	pass
