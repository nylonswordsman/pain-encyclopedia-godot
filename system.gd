extends HBoxContainer

## enums
enum FILE {MEMNODE, EVENTS, DATA, TEMP}
enum DIFFICULTY {LENIENT, HARSH, CRUEL}

## colors
const escRed: String = "[color=8f0723]"   ## corresponds to 'STARTRED'
const escBRed: String = "[color=fb354f"  ## corresponds to 'STARTBRED'
const escHLRed: String = "[color=]"   ## corresponds to 'STARTHLRED'
const escGreen: String = "[color=]"   ## corresponds to 'STARTGREEN'
const escGold: String = "[color=]"    ## corresponds to 'STARTGOLD'
const escHLGold: String = "[color=]"  ## corresponds to 'STARTHLGOLD'
const escBlue: String = "[color=]"  ## corresponds to 'STARTBLUE'
const escPurple: String = "[color=8b008b]"  ## corresponds to 'STARTPURPLE'
const escCyan: String = "[color=00ffff]"  ## corresponds to 'STARTCYAN'
const escGrey: String = "[color=]"    ## corresponds to 'STARTGREY'
const escEnd: String = "[/color]"     ## corresponds to 'ENDCOLOR'. stops current escape

## files
const EVENTS: Dictionary = preload("res://events.json").data
const DATA: Dictionary = preload("res://data.json").data
#const MEMNODE: Dictionary = preload("user://memnode.json").data
#add memnode; memnode cannot be const, as it will have to be reloaded every time it is accessed

## system
@onready var currentSave: Dictionary = {"currentSave_empty": true}
var eventPool: Dictionary = {"currentPool_empty": true}
var eventQueue: Array = ["empty"]
const waitTime: float = 0.4

var temp: Dictionary



#region godot
func _ready() -> void:
	main()
#endregion
#region compatibility_layer
func unwrap(wrappedString) -> String: ## replaces written codes (like STARTRED or ENDCOLOR) with the proper BBCode escapes
	wrappedString = wrappedString.replace("STARTRED", escRed)
#	wrappedString = wrappedString.replace("STARTBRED", escBRed)
	wrappedString = wrappedString.replace("STARTHLRED", escHLRed)
	wrappedString = wrappedString.replace("STARTGREEN", escGreen)
	wrappedString = wrappedString.replace("STARTGOLD", escGold)
	wrappedString = wrappedString.replace("STARTHLGOLD", escHLGold)
	wrappedString = wrappedString.replace("STARTBLUE", escBlue)
	wrappedString = wrappedString.replace("STARTPURPLE", escPurple)
	wrappedString = wrappedString.replace("STARTCYAN", escCyan)
	wrappedString = wrappedString.replace("STARTGREY", escGrey)
	wrappedString = wrappedString.replace("ENDCOLOR", escEnd)
	wrappedString = wrappedString.replace("MAKESOUND", "\a")
	wrappedString = wrappedString.replace("NEWLINE", "\n")
	return wrappedString

func sleep(time: float) -> void: ## waits for a set about of time in seconds (`time`) before letting the game continue
	await get_tree().create_timer(time, false, false, false).timeout

func choice(pool):
	match typeof(pool):
		TYPE_ARRAY: return pool.pick_random()
		TYPE_STRING: return pool[randi_range(0, pool.length()-1)]
		TYPE_DICTIONARY: return 

func py_load(file: FILE) -> Dictionary:
	match file:
		FILE.EVENTS: return EVENTS
		FILE.DATA: return DATA
		FILE.MEMNODE: return load("user://memnode.json").data
		_: assert(false, "Unexpected input for py_load()! Returning empty dictionary."); return {}

func dump(source: Dictionary, target_file_path: String):
	print(str(source))
	var refined_source = JSON.stringify(source, "\t")
	print(str(refined_source))
	var memnode = FileAccess.open("user://"+target_file_path, FileAccess.WRITE)
	memnode.store_string(refined_source)
	memnode.close()

#func path_exists(path: String) -> bool:
#	if FileAccess.file_exists("user://"+path): return true
#	else: return false

func exit() -> void:
	assert(false, "exited")

func change_window_title(window_title: String) -> void:
	get_window().title = window_title

func input(msg: String, wants_answer: bool):
	%Main.log_print(msg)
	%MainInput.grab_focus()
	var answer = await %MainInput.text_submitted
	%MainInput.clear()
#	@warning_ignore_start("standalone_expression")
	if wants_answer == true: return int(answer)
	else: return answer ## this is discarded; i just need to use answer so it actually awaits
#	@warning_ignore_restore("standalone_expression")
	#else: await %MainInput.text_submitted
#endregion

func save_game() -> void:
	var refined_source = JSON.stringify(currentSave, "\t")
	var memnode = FileAccess.open("user://memnode.json", FileAccess.WRITE)
	memnode.store_string(refined_source)
	memnode.close()

func open_status_window():
	%Main.log_print(escGrey + "[Finish observing specimen status to continue.]" + escEnd)
#	subprocess.run(["python", "status_window.py"], creationflags=subprocess.CREATE_NEW_CONSOLE)
	%Main.clear_lines(1)

func open_work_window():
	%Main.log_print(escGrey + "[Finish assigning specimen work to continue.]" + escEnd)
#	subprocess.run(["python", "work_window.py"], creationflags=subprocess.CREATE_NEW_CONSOLE)
	#currentSave = load("memnode.json")
	%Main.clear_lines(1)
	change_window_title(currentSave["difficulty"] + " - Cycle " + str(currentSave["cycleCount"]) + " - " + str(currentSave["energyCurrent"]) + "/" + str(currentSave["energyGoal"]) + "u")


func main():
	%Main.clear_terminal()
	%Main.log_print(escEnd + escGrey +"╔════════════════════════════════════════════════════════════════════════════════════════════╗")
	for i in 11: %Main.log_print("║                                                                                            ║")
	%Main.log_print("║                     " + escBlue + "[Please adjust the window size and/or scroll until]" + escEnd + escGrey + "                    ║")
	%Main.log_print("║                " + escBlue + "[the rectangle is roughly aligned with the terminal's edges.]" + escEnd + escGrey + "               ║")
	%Main.log_print("║                              " + "[Press enter when you are done...]" + "                            ║")
	for i in 14: %Main.log_print("║                                                                                            ║")
	input("╚════════════════════════════════════════════════════════════════════════════════════════════╝", false)
	%Main.clear_terminal()
	change_window_title("Awaiting Memory Synchronization...")
	main_menu()


func main_menu():
	#print(str(py_load(FILE.EVENTS))) #remove before flight
	eventPool = py_load(FILE.EVENTS) ## load event pool
	## check whether or not the save file exists
	if FileAccess.file_exists("user://memnode.json") == true:
		## if it does exist and program picks it up, yay. move on
		%Main.log_print(escRed + "[HNos] Welcome Unit 1.\n[HNos] Memory node found. Please commence memory synchronization.\n[HNos] To abandon this memory node, please manually remove it and restart.")
		await input(escGrey + "[Press enter to continue...]" + escRed, false)
		%Main.clear_lines(1)
		currentSave = py_load(FILE.MEMNODE) ## load the save
		#if FileAccess.file_exists("user://temp.json") == true: pass
		#else: dump({}, "temp.json")
		#dump(currentSave, "temp.json")
	else: ## if the save file does not exist, make one
		%Main.log_print(escRed + "[HNos] Welcome Unit 1.\n[HNos] Memory node not found. Please pull specimens from cryptosleep and create a memory node.")
		await input(escGrey + "[Press enter to continue...]" + escRed, false)
		%Main.clear_lines(1)
		await new_game() #had await
		await dump(currentSave, "memnode.json") #had await
		print(str(py_load(FILE.MEMNODE))) #remove before flight
		#currentSave = py_load(FILE.MEMNODE) ## load the save
		#dump(currentSave, "temp.json")
	## flavor text with pauses for dramatic effect
	%Main.log_print(escRed + "[HNos] Beginning memory synchronization...")
	%Main.log_print("[HNos] Activating psychic absorption apparatus...")
	sleep(.4)
	%Main.log_print("[HNos] Reconnecting specimen brainchips...")
	sleep(.6)
	%Main.log_print("[HNos] Waking specimens from cryptosleep...")
	sleep(.3)
	%Main.log_print("[HNos] Resuming specimen biocontinuity...")
	sleep(.4)
	%Main.log_print("[HNos] Resharpening specimen psychic tracts...")
	sleep(.5)
	%Main.log_print("[HNos] Rebooting administrative equipment...")
	sleep(.6)
	%Main.log_print("[HNos] Memory synchronization complete.")
	sleep(1)
	cycle()


func new_game():
	%Main.log_print("[HNos] Creating new memory node...")
	sleep(0.2)
	%Main.log_print("[HNos] Please select a difficulty... ")
	%Main.log_print("[1.] LENIENT | Goal 200u/Entropy limiting factor 11. For those who seek to practice.")
	%Main.log_print("[2.] HARSH   | Goal 250u/Entropy limiting factor 9. For those who seek to play.")
	%Main.log_print("[3.] CRUEL   | Goal 350u/Entropy limiting factor 7. For those who seek a reward.")
	var goal: int
	while true:
		goal = await input("", true)
		if goal in [1, 2, 3]: break
		else: %Main.clear_lines(1); continue
	%Main.clear_lines(5)
	%Main.log_print("[HNos] Determining energy required... ")
	var newSave: Dictionary = {
	"cycleCount": 0,
	"energyCurrent": 0,
	"energyGoal": 0,
	"specimens": [],
	"flags": [],
	"difficulty": ""
	}
#	%Main.log_print("[HNos] Pull how many specimens...? (4 recommended)")
#	var pull_number: int
#	while true:
#		pull_number = await %MainInput.text_submitted
#		if pull_number in [3, 4, 5, 6]: break
#		else: %Main.clear_lines(1); continue
	var pull_number: int = 4 ## you're getting railroaded
	%Main.log_print("[HNos] Awakening specimens from cryptosleep...")
	var specimens_to_save = await generate_specimens(pull_number)
	for s in generate_specimens(specimens_to_save): newSave["specimens"].append(s)
	if goal == 1:
		newSave["difficulty"] = "LENIENT"
		newSave["energyGoal"] = 200
		%Main.log_print("[HNos] Handler subroutine influence heightened.")
	elif goal == 2 and len(newSave["specimens"]) <= 6:
		newSave["difficulty"] = "HARSH"
		newSave["energyGoal"] = 250
		%Main.log_print("[HNos] Handler subroutine influence normal.")
	elif goal == 3 and len(newSave["specimens"]) <= 6:
		newSave["difficulty"] = "CRUEL"
		newSave["energyGoal"] = 350
		%Main.log_print("[HNos] Handler subroutine influence disabled. Fortune is cruel.")
	else:
		newSave["difficulty"] = "LENIENT"
		newSave["energyGoal"] = 200
		%Main.log_print("[HNos] Handler subroutine influence heightened.")
	#if FileAccess.file_exists("user://memnode.json") == true: dump(newSave, "memnode.json")
	#else: save_game(newSave, "memnode.json")
	#dump(newSave, "memnode.json")
	currentSave = newSave
	%Main.log_print("[HNos] Memory node created.")


func generate_specimens(pull_number: int): ## generate the given number of specimens and add them to a new save, then overwrite currentSave's specimens to be the newly generated ones
	var all_specimens = []
	var potential_letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
	var data = py_load(FILE.DATA)
	var potential_male_names = data["male_names"]
	var potential_female_names = data["female_names"]
	var potential_classes = data["classes"]
	for i in pull_number:
		var s = {} ## create empty dictionary; this is the specimen
		## generate and add to the specimen an ID composed of a letter and 4 numbers
		var chosen_letter: String = choice(potential_letters)
		potential_letters.replace(chosen_letter, "")
		s["ID"] = str(chosen_letter + "-" + str(randi_range(0,9))) + str(randi_range(0,9)) + str(randi_range(0,9)) + str(randi_range(0,9))
		%Main.log_print("[HNos] Acceptable specimen found. Establishing connection and pulling specimen " + s["ID"] + " from cryptosleep reserves.")
		## add stats
		s["combat"] = 1; s["medical"] = 1; s["social"] = 1; s["mechanical"] = 1; s["psychic"] = 1
		## add fur pattern, sex, and name
		s["fur"] = choice(["D.BRWN", "N.BRWN", "L.BRWN", "D.GREY", "N.GREY", "L.GREY", "P.BLCK", "P.WHIT"])
		if randi_range(0,1) == 0: s["sex"] = "M"
		else: s["sex"] = "F" ## i dont know how i feel about shorthand if tbh. i think just condensing the individual statements to one line is nice but combining them uses weird syntax like this and i dont know if i like it
		if s["sex"] == "M":
			var chosen_name = choice(potential_male_names)
			s["name"] = chosen_name
			potential_male_names.erase(chosen_name)
		else: 
			var chosen_name = choice(potential_female_names)
			s["name"] = chosen_name
			potential_female_names.erase(chosen_name)
		%Main.log_print("[" + s["ID"] + "] Physiological scanning for disposition...")
		## pick a class at random and fill in that class' name, weight and alignment
		var primary_class = choice(potential_classes)
		potential_classes.erase(primary_class)
		s["class"] = primary_class["title"]
		s["weight"] = primary_class["weight"]; s["alignment"] = primary_class["alignment"]
		match primary_class["weight"]:
			"Light":
				s["healthMax"] = randi_range(11,12)
				s["medical"] += 1
				s["social"] += 1 #2
				s["mechanical"] += 1
				s["psychic"] += 1 #2
			"Medm.":
				s["healthMax"] = randi_range(13,15)
				s["combat"] += 1
				s["medical"] += 1 #2
				s["mechanical"] += 1 #2
				s["psychic"] += 1
			"Heavy":
				s["healthMax"] = randi_range(15,17)
				s["combat"] += 1 #2
				s["social"] += 1
				s["psychic"] += 1
		match primary_class["alignment"]:
			"Arcane":
				s["mood"] = randi_range(70,80)
				s["medical"] += 1
				s["mechanical"] += 1
				s["psychic"] += 1
			"Divine":
				s["mood"] = randi_range(80,90)
				s["medical"] += 1
				s["social"] += 1
				s["mechanical"] += 1
			"Occult":
				s["mood"] = randi_range(60,70)
				s["social"] += 1
				s["mechanical"] += 1
				s["psychic"] += 1
			"Primal":
				s["mood"] = randi_range(60,90)
				s["medical"] += 1
				s["social"] += 1
				s["psychic"] += 1
		sleep(.8)
		%Main.log_print("[" + s["ID"] + "] Found specimen's disposition: " + str(s["weight"].capitalize() + "/" + str(s["alignment"].capitalize())))
		%Main.log_print("[" + s["ID"] + "] Neural scanning for class...")
		for skill in ["combat", "medical", "social", "mechanical", "psychic"]: s[skill] += primary_class[skill]
		sleep(.7)
		%Main.log_print("[" + s["ID"] + "] Found specimen's primary class: " + str(s["class"].capitalize()))
		## determine secondary class completely randomly because i havent made it select a secondary class properly
		var secondary_class = choice(data["classes"])
		s["secondaryClass"] = secondary_class["title"]
		for skill in ["combat", "medical", "social", "mechanical", "psychic"]: s[skill] += primary_class[skill]
		match secondary_class["weight"]:
			"Light": s["healthMax"] += randi_range(-2, -1)
			"Medm.": s["healthMax"] += randi_range(-1, 1)
			"Heavy": s["healthMax"] += randi_range(1, 2)
		s["healthMax"] = clamp(9, s["healthMax"], 18)
		s["health"] = s["healthMax"]
		sleep(.4)
		%Main.log_print("[" + s["ID"] + "] Found specimen's secondary class: " + str(s["secondaryClass"].capitalize()))
		sleep(.7)
		%Main.log_print("[" + s["ID"] + "] Specimen has been awoken from cryptosleep. Be mindful of cryptosleep sickness.")
		## clamp all the skills to make sure none of them are negative or over 9
		for skill in ["combat", "medical", "social", "mechanical", "psychic"]: s[skill] = clamp(0, s[skill], 9)
		## add health, pain, mentalDmg and worksLeft fields. health starts equal to healthMax because obviously they cant start at 0 or they die immediately
		s["health"] = s["healthMax"]; s["pain"] = 0; s["mentalDmg"] = 0; s["worksLeft"] = 0
		all_specimens.append(s)
	return all_specimens


func cycle(): ## handles everything related to starting a cycle
	%Main.log_print(str(currentSave["difficulty"]) + " -  Cycle " + str(currentSave["cycleCount"]))
	## make this a bar. maybe
	%Main.log_print("Energy: " + str(currentSave["energyCurrent"]) + "/" + str(currentSave["energyGoal"]) + "u")
	change_window_title(currentSave["difficulty"] + " - Cycle " + str(currentSave["cycleCount"]) + " - " + str(currentSave["energyCurrent"]) + "/" + str(currentSave["energyGoal"]) + "u")
	for s in currentSave["specimens"]: ## 's' stands for specimen, 'currentSave' stands for currentSave
		s["pain"] = clamp(0, s["pain"]-randi_range(4,8), 100)
		s["worksLeft"] = 4
		## print out physical status
		%Main.log_print(escRed + "[" + s["ID"] + "] Physical status: " + escGrey + "QUERYING" + escRed)
		sleep(0.14)
		%Main.clear_lines(1)
		if s["health"] <= 0:
			%Main.log_print(escRed + "[" + s["ID"] + "] Physical status: " + escGrey + "DECEASED" + escRed)
			currentSave["specimens"].erase(s)
		elif s["health"] < round(s["healthMax"]*0.20): %Main.log_print("[" + s["ID"] + "] Physical status: " + escEnd + escHLRed + " WARNING " + escEnd + escRed)
		elif s["health"] < round(s["healthMax"]*0.40): %Main.log_print("[" + s["ID"] + "] Physical status: " + escRed + "BAD" + escRed)
		elif s["health"] < round(s["healthMax"]*0.60): %Main.log_print("[" + s["ID"] + "] Physical status: " + escGold + "POOR" + escRed)
		elif s["health"] < round(s["healthMax"]*0.80): %Main.log_print("[" + s["ID"] + "] Physical status: " + escGreen + "OK" + escRed)
		elif s["health"] <= round(s["healthMax"]*1.00):
			%Main.log_print("[" + s["ID"] + "] Physical status: " + escGreen + "GOOD" + escRed)
			s["mood"] = clamp(0, s["mood"]+randi_range(4,8), 100) ## specimens slightly recover mood if above 80% health
		## (non-Scavenger) specimens fear death/chronic injury and lose mood if below 50% health
		if s["health"] < round(s["healthMax"]*0.50) and s["class"] == "Scavenger": s["mood"] = clamp(0, s["mood"]+randi_range(-6,-4), 100)
		## specimens dislike ouchies and lose mood scaling with pain if at or above 20 pain
		if s["pain"] >= 20: s["mood"] = clamp(0, s["mood"]+round((s["pain"]/4)*-1), 100)
		## specimens recover pain faster when above 40% health
		if s["health"] >= round(s["healthMax"]*0.40): s["pain"] = clamp(0, s["pain"]+randi_range(-9,-7), 100)
		else: s["pain"] = clamp(0, s["pain"]+randi_range(-6,-4), 100)
		## the lower mood is (in increments of 20), the more likely they are to have a mental fracture
		## whenever a specimen that has already had 2 mental fractures would have another, it has a mental break instead 
		%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escGrey + "QUERYING" + escRed)
		sleep(0.14)
		%Main.clear_lines(1)
		if s["mood"] < 20:
			%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escEnd + escHLRed + " WARNING " + escEnd + escRed)
			if randi_range(1, 100) <= 80 and s["pain"] <= 85: induce_event(0, currentSave["specimens"].find(s))
		elif s["mood"] < 40:
			%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escRed + "BAD" + escRed)
			if randi_range(1, 100) <= 50 and s["pain"] <= 85: induce_event(0, currentSave["specimens"].find(s))
		elif s["mood"] < 60:
			%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escGold + "POOR" + escRed)
			if randi_range(1, 100) <= 20 and s["pain"] <= 85: induce_event(0, currentSave["specimens"].find(s))
		elif s["mood"] < 80:
			%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escGreen + "OK" + escRed)
		elif s["mood"] <= 100:
			%Main.log_print(escRed + "[" + s["ID"] + "] Mental status: " + escGreen + "GOOD" + escRed)
	for s in currentSave["specimens"]: ## specimens lose work ability if they are pained, depressed or injured enough at the beginning of the cycle
		if s["pain"] >= 85:
			s["worksLeft"] += -4
			%Main.log_print(escRed + "[" + s["ID"] + "] Specimen work ability compromised - unconscious due to pain." + escRed)
		elif s["pain"] >= 50 and s["worksLeft"] > 0:
			s["worksLeft"] += -1
			%Main.log_print(escRed + "[" + s["ID"] + "] Specimen work ability reduced - excessive pain." + escRed)
		if s["health"] < round(s["healthMax"]*0.20) and s["worksLeft"] > 0:
			s["worksLeft"] += -2
			%Main.log_print(escRed + "[" + s["ID"] + "] Specimen work ability heavily reduced - extremely poor physical condition." + escRed)
		elif s["health"] < round(s["healthMax"]*0.50) and s["worksLeft"] > 0:
			s["worksLeft"] += -1
			%Main.log_print(escRed + "[" + s["ID"] + "] Specimen work ability reduced - poor physical condition." + escRed)
		if s["mood"] < 33 and s["worksLeft"] > 0:
			s["worksLeft"] += -1
			%Main.log_print(escRed + "[" + s["ID"] + "] Specimen work ability reduced - poor mood." + escRed)
	%Main.log_print("[HNos] Rousing specimens from standard sleep...")
	sleep(.15)
	%Main.log_print("[HNos] Reinitializing facility equipment...")
	## induce events; one per specimen and some extras based on difficulty because Suffer.
	for s in currentSave["specimens"]: induce_event(null, currentSave["specimens"].find(s))
	match currentSave["difficulty"]:
		"LENIENT": for i in int(floor(currentSave["cycleCount"]/11)): induce_event(null, null)
		"HARSH": for i in int(floor(currentSave["cycleCount"]/9)): induce_event(null, null)
		"CRUEL": for i in int(floor(currentSave["cycleCount"]/7)): induce_event(null, null)        
	## check what cycle it is; on some cycles there are scripted events. usually story stuff
	## also checks energy count for scripted events that are based off energy collected
	match currentSave["cycleCount"]:
		0:
			## replace entire event queue with cycle 0 story event and stop specimens from working; this is basically a cutscene
			eventQueue = []
			for s in currentSave["specimens"]: s["worksLeft"] = 0
			eventQueue.append(eventPool[7][0])
		10: eventQueue.append(eventPool[7][1])
		20:
			eventQueue = [] ## clear event queue
			for s in currentSave["specimens"]: s["worksLeft"] = 0
			if currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*1.00): ## if energy quota is met:
				if currentSave["difficulty"] == "LENIENT": eventQueue.append(eventPool[7][10]) ## disintegration loop
				elif currentSave["difficulty"] == "HARSH": eventQueue.append(eventPool[7][8])  ## good ending
				elif currentSave["difficulty"] == "CRUEL": eventQueue.append(eventPool[7][9])  ## good ending (can continue)
			else: ## if energy quota not met:
				if currentSave["difficulty"] == "LENIENT": eventQueue.append(eventPool[7][10]) ## disintegration loop
				elif currentSave["difficulty"] == "HARSH": eventQueue.append(eventPool[7][10]) ## disintegration loop
				elif currentSave["difficulty"] == "CRUEL": eventQueue.append(eventPool[7][11]) ## disintegration loop but you can continue
		21: for i in 2: induce_event(null, null)
		22: for i in 3: induce_event(null, null)
		23: for i in 3: induce_event(null, null)
		24: for i in 4: induce_event(null, null)
		25:
			eventQueue = [] ## clear event queue
			for s in currentSave["specimens"]: s["worksLeft"] = 0
			if currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*1.00): eventQueue.append(eventPool[7][12]) ## true ending
			else: eventQueue.append(eventPool[7][10]) ## disintegration loop
		_:
			pass
	if currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*1.00) and "100%" not in currentSave["flags"]:
		eventQueue.append(eventPool[7][6])
		eventQueue.append(eventPool[7][7])
	elif currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*0.90) and "90%" not in currentSave["flags"]: eventQueue.append(eventPool[7][5])
	elif currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*0.75) and "75%" not in currentSave["flags"]: eventQueue.append(eventPool[7][4])
	elif currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*0.50) and "50%" not in currentSave["flags"]: eventQueue.append(eventPool[7][3])
	elif currentSave["energyCurrent"] >= round(currentSave["energyGoal"]*0.25) and "25%" not in currentSave["flags"]: eventQueue.append(eventPool[7][2])
	dump(currentSave, "temp.json") ## dump save to temp
	## begin next cycle
	%Main.log_print("[HNos] Beginning cycle.")
	event_phase()


func induce_event(category, targetIndex):
	if category == null: category = randi_range(2,6) ## if no category is specified, roll a random one between categories 2 and 6
	## if the mental fracture category is specified, roll from the mental fractures
	elif category == 0:
		if targetIndex == null: ## and no target was specified,
			targetIndex = randi_range(0, len(currentSave["specimens"])-1) ## pick a specimen at random to target
		if currentSave["specimens"][targetIndex]["mentalDmg"] >= 2: category = 1 ## if the target's mentalDmg is 2 or higher, roll from mental breaks instead
	## draw an event of the specified category from event pool
	var eventToCheck = choice(eventPool[category])
	var eventToAppend
	if eventToCheck["targeted"] == false: eventToAppend = eventToCheck ## if the event is untargeted/facility-wide, do nothing with the target index
	else: ## if the event is targeted,
		if targetIndex == null: ## and no target was specified,
			targetIndex = choice(currentSave["specimens"])
			#targetIndex = randi_range(0, len(currentSave["specimens"])-1) ## pick a specimen at random to target,
			eventToCheck["target"] = targetIndex
			eventToAppend = eventToCheck ## and append the target's index with the event so it knows what it's targeting
		else: ## if the event is targeted and a target was specified,
			#eventToCheck.update({"target": targetIndex})
			eventToCheck["target"] = targetIndex
			eventToAppend = eventToCheck ## append the event and the target's index
	## check event to see if it is the same as an existing event; if it is, reroll the event
	for occurance in eventQueue:
		if eventToAppend["title"] == occurance["title"]:
			induce_event(category, targetIndex) ## this does mean the two versions of rogue biotech can't appear at the same time but. Eh
			return
	## check certain events to reduce (but not eliminate) the odds that you get a useless event
	## reroll target once if the target of Weaveskin Nanite Infection already has 40 max health
	if eventToCheck == eventPool[5][1] and currentSave["specimens"][eventToCheck["target"]]["healthMax"] == 40:
		targetIndex = choice(currentSave["specimens"])
		#targetIndex = randi_range(0, len(currentSave["specimens"])-1)
		#eventToCheck.update({"target": targetIndex})
		eventToCheck["target"] = targetIndex
	## reroll target once if the target of Claw Enhancement Nanite Infection already has 9 combat
	if eventToCheck == eventPool[5][0] and currentSave["specimens"][eventToCheck["target"]]["combat"] == 9:
		targetIndex = randi_range(0, len(currentSave["specimens"])-1)
		eventToCheck.update({"target": targetIndex})
	## reroll target once if the target of Behavior Adjustment Nanite Infection already has 9 social
	if eventToCheck == eventPool[5][4] and currentSave["specimens"][eventToCheck["target"]]["social"] == 9:
		targetIndex = randi_range(0, len(currentSave["specimens"])-1)
		eventToCheck.update({"target": targetIndex})
	## reroll target once if the target of Albinism Nanite Infection already has white fur
	if eventToCheck == eventPool[5][6] and currentSave["specimens"][eventToCheck["target"]]["fur"] == "P.WHIT":
		targetIndex = randi_range(0, len(currentSave["specimens"])-1)
		eventToCheck.update({"target": targetIndex})
	eventQueue.append(eventToAppend)


func event_phase():
	while eventQueue != []: ## for the number of events rather than for each event,
		var i = 0
		%Main.log_print(escRed + "╔═════════════════════════════════════════╣ Cycle " + str(currentSave["cycleCount"]) + " ╠═══════════════════════════════════────┐")
#		# put energy count/progress bar here (94 - 6 = 88 characters)
#		energyBar = ((round(currentSave["energyCurrent"]/round(currentSave["energyGoal"]*1.00))) * 100) * 0.88
#		energyString = "#" * energyBar
#		%Main.log_print("║ [", end="")
#		%Main.log_print("#"*energyBar)
#		%Main.log_print("] ║")
		%Main.log_print("║     > 0.  (Observe status of/assign work to specimens)")
		for currentEvent in eventQueue:
			if "target" in currentEvent: %Main.log_print(unwrap(escRed + "║     > " + str(int(i+1)) + ".  [" + currentSave["specimens"][currentEvent["target"]]["ID"] + "]> " + currentEvent["title"]) + escEnd + escRed)
			else: %Main.log_print(unwrap(escRed + "║     > " + str(int(i+1)) + ".  [Gen.]> " + currentEvent["title"] + escEnd + escRed))
			i += 1
		%Main.log_print(escRed + "║                      [Assign work or choose an event to address...]                         " + escRed)
		%Main.log_print(escRed + "╚════════════════════════════════════════════════════════════════════════════════════════────┘")
		choose_event_to_address()
	%Main.log_print(escRed + "╔═══════════════════════════════════════╣ Cycle " + str(currentSave["cycleCount"]) + " End ╠═════════════════════════════════─────┐")
	# put energy count/progress bar here
	%Main.log_print("║     > 0.  (Observe status of/assign work to specimens)")
	%Main.log_print("║     > 1.  (End cycle)")
	%Main.log_print("║\n║               [No more events to address. End the cycle and begin the next.]")
	%Main.log_print("║       [It is recommended to ensure that all specimens' remaining work ability is used.]")
	%Main.log_print(escRed + "║                         [Assign work or begin the next cycle...]                            " + escRed)
	%Main.log_print(escRed + "╚════════════════════════════════════════════════════════════════════════════════════════────┘")
	cycle_end()


func choose_event_to_address():
	var input_choice = await input("", true)
	if input_choice == 0:
		open_work_window()
	elif input_choice < 0: %Main.clear_lines(1); choose_event_to_address() ## choice is negative? No Its Not Lol
	else: address_event(input_choice-1)



func cycle_end():
	var input_choice = await input(escRed + "   > ", true)
	if input_choice == 0: open_work_window()#; raise ValueError
	elif input_choice == 1:
		%Main.clear_lines(1)
		for s in currentSave["specimens"]:
			if s["class"] == "Ritualist":
				if currentSave["energyCurrent"] < currentSave["energyGoal"]:
					var energyFlux = clamp(0, currentSave["energyCurrent"]+round(currentSave["energyGoal"]*0.01), currentSave["energyGoal"])
					currentSave["energyCurrent"] = clamp(0, currentSave["energyCurrent"]+energyFlux, currentSave["energyGoal"])
					%Main.log_print("["+s["ID"]+"] Ritualist passively produced energy."); sleep(waitTime)
			elif s["class"] == "Scavenger":
				if s["health"] < s["healthMax"]:
					%Main.log_print("["+s["ID"]+"] Scavenger self-medicated."); sleep(waitTime)
					s["health"] = clamp(0, s["health"]+randi_range(4,6), s["healthMax"])
			elif s["class"] == "Researcher":
				var counter = 0
				while s["worksLeft"] > 0:
					s["pain"] = clamp(0, s["pain"]+randi_range(-7,-6), 100)
					s["mood"] = clamp(0, s["mood"]+randi_range(6,7), 100)
					s["worksLeft"] += -1
				if counter != 0: %Main.log_print("["+s["ID"]+"] Researcher used remaining work time ("+str(counter)+") to efficiently regulate mood/pain."); sleep(waitTime)
		currentSave["cycleCount"] += 1
		cycle()
	else: %Main.clear_lines(1); cycle_end()


func address_event(eventIndex) -> void:
	var queuedEvent = eventQueue[eventIndex]
	%Main.log_print(escRed + "┌────────────────────────────────────╣ [ADDRESSING EVENT] ╠──────────────────────────────────┐")
	%Main.log_print(unwrap("│ Addressing event: " + queuedEvent["title"]) + escEnd + escRed)
	if "target" in queuedEvent: %Main.log_print(escRed + "│     (Targeted specimen: " + currentSave["specimens"][queuedEvent["target"]]["ID"] + "/" + currentSave["specimens"][queuedEvent["target"]]["name"] + ")")
	%Main.log_print(escRed + "│")
	%Main.log_print(unwrap(queuedEvent["description"]) + escEnd + escRed + "\n")
	var i = 0
	var choices = []
	%Main.log_print("      > 0.  (Observe status of specimens)")
	for option in queuedEvent["options"]:
		if option["needsAssignment"] and "reqSkill" in option and "reqAmount" in option:
			var requiredSkill = option["reqSkill"]
			#var required_amount = option["reqAmount"]
			var validSpecimenPresent = false
			for s in currentSave["specimens"]:
				if (s[requiredSkill] >= option["reqAmount"]) and (s["worksLeft"] > 0):
					validSpecimenPresent = true
					break
			if validSpecimenPresent: %Main.log_print("      > " + str(i+1) + ".  " + option["title"] + " (Assign " + str(option["reqSkill"]).to_pascal_case() + " " + str(option["reqAmount"]) + ")")
			else: %Main.log_print(escGrey + "      > X.  " + option["title"] + " (Invalid: No valid specimen available)" + escRed)
		elif option["needsAssignment"] and "reqClasses" in option:
			var requiredClasses = option["reqClasses"]
			var validSpecimenPresent = false
			for s in currentSave["specimens"]:
				if (s["class"] in requiredClasses or s["secondaryClass"] in requiredClasses) and (s["worksLeft"] > 0):
					validSpecimenPresent = true
					break
			if validSpecimenPresent:
				%Main.log_print("      > " + str(i+1) + ".  " + option["title"] + " (Assign ")
				if len(requiredClasses) == 1: %Main.log_print(requiredClasses[0])
				else:
					var counter = 1
					for spec in requiredClasses:
						if counter == len(requiredClasses)-1: %Main.log_print(spec + ", ")
						else: %Main.log_print(spec)
						counter += 1
				%Main.log_print(")")
			else: %Main.log_print(escGrey + "      > X.  " + option["title"] + " (Invalid: No valid specimen available)" + escRed)
		else: %Main.log_print("      > " + str(i+1) + ".  " + option["title"])
		i += 1
		choices.append(option)
	%Main.log_print(escRed + "│                       [Resolve the event by taking a given path...]                        │" + escRed)
	%Main.log_print(escRed + "└────────────────────────────────────────────────────────────────────────────────────────────┘")
	choose_option(choices, eventIndex)



func choose_option(actions, thisEvent):
	var input_choice = await input(escRed + "   > ", true)
	if input_choice == 0: open_status_window(); %Main.clear_lines(1); choose_option(actions, thisEvent)
	elif input_choice < 0: %Main.clear_lines(1); choose_option(actions, thisEvent)
	else:
		%Main.clear_lines(0)
		if actions[input_choice-1]["needsAssignment"]: assign_for_option(actions[input_choice-1], thisEvent)
		else: resolve_option(actions[input_choice-1], thisEvent, "N/A")


func assign_for_option(option, thisEvent): # this entire thing is so jank i might have to rewrite this later
	var i = 0
	if "reqSkill" and "reqAmount" in option:
		for s in currentSave["specimens"]:
			var requiredSkill = option["reqSkill"]
			var requiredAmount = option["reqAmount"]
			if s["worksLeft"] <= 0: %Main.log_print(escGrey + "     > " + "X" + ". " + s["ID"] + "/" + s["name"] + "  (Invalid: Cannot work)" + escRed)
			elif s[requiredSkill] < requiredAmount: %Main.log_print(escGrey + "     > " + "X" + ". " + s["ID"] + "/" + s["name"] + "  (Invalid: Insufficient skill)" + escRed)
			else: %Main.log_print(escRed + "     > " + str(int(i+1)) + ". " + s["ID"] + "/" + s["name"] + escRed)
			i += 1
	elif "reqClasses" in option: # i think this is unused as of now (9/11/2026)
		for s in currentSave["specimens"]:
			var requiredClasses = option["reqClasses"]
			if s["worksLeft"] <= 0: %Main.log_print(escGrey + "     > " + str(int(i+1)) + ". " + s["ID"] + "/" + s["name"] + "  (Invalid: Cannot work)" + escRed)
			elif s["class"] not in requiredClasses and s["secondaryClass"] not in requiredClasses: %Main.log_print(escGrey + "     > " + str(int(i+1)) + ". " + s["ID"] + "/" + s["name"] + "  (Invalid: Invalid specialization)" + escRed)
			else: %Main.log_print(escRed + "     > " + str(int(i+1)) + ". " + s["ID"] + "/" + s["name"] + escRed)
			i += 1
	%Main.log_print("[Choose a specimen...]")
	choose_specimen_to_assign(option, thisEvent, i+1)


func choose_specimen_to_assign(option, thisEvent, linesToClear):
	var input_choice = await input(escRed + "   > ", true)
	if input_choice == 0:
		open_status_window()
		%Main.clear_lines(1)
		choose_specimen_to_assign(option, thisEvent, linesToClear)
	elif input_choice < 0:
		%Main.clear_lines(1)
		choose_specimen_to_assign(option, thisEvent, linesToClear)
	else:
		%Main.clear_lines(linesToClear+1)
		if "reqSkill" in option and "reqAmount" in option:
			var requiredSkill = option["reqSkill"]
			var requiredAmount = option["reqAmount"]
			if currentSave["specimens"][input_choice-1]["worksLeft"] <= 0:
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Invalid: Specimen cannot work any more this cycle.")
				input(escGrey + "[Press enter to continue.]" + escEnd, false)
				%Main.clear_lines(2)
				choose_specimen_to_assign(option, thisEvent, linesToClear)
			elif currentSave["specimens"][input_choice-1][requiredSkill] < requiredAmount:
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Invalid: Specimen is insufficiently skilled.")
				input(escGrey + "[Press enter to continue.]" + escEnd, false)
				%Main.clear_lines(1)
				choose_specimen_to_assign(option, thisEvent, linesToClear)
			else:
				currentSave["specimens"][input_choice-1]["worksLeft"] += -1
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Specimen assigned to handle event.")
				resolve_option(option, thisEvent, input_choice-1)
		elif "reqClasses" in option:
			var requiredClasses = option["reqClasses"]
			if currentSave["specimens"][input_choice-1]["worksLeft"] <= 0:
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Invalid: Cannot work")
				input(escGrey + "[Press enter to continue.]" + escEnd, false)
				%Main.clear_lines(2)
				choose_specimen_to_assign(option, thisEvent, linesToClear)
			elif currentSave["specimens"][input_choice-1]["class"] not in requiredClasses and currentSave["specimens"][input_choice-1]["secondaryClass"] not in requiredClasses:
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Invalid: Invalid specialization")
				input(escGrey + "[Press enter to continue.]" + escEnd, false)
				%Main.clear_lines(1)
				choose_specimen_to_assign(option, thisEvent, linesToClear)
			else:
				currentSave["specimens"][input_choice-1]["worksLeft"] += -1
				%Main.log_print("[" + currentSave["specimens"][input_choice-1]["ID"] + "] Specimen assigned to handle event.")
				resolve_option(option, thisEvent, input_choice-1)


func resolve_option(option, thisEvent, assignedSpecimen):
	var saveChanges = currentSave
	if "target" in eventQueue[thisEvent]:
		var s = saveChanges["specimens"][eventQueue[thisEvent]["target"]] ## 's' stands for specimen
		var e = option["effects"] ## 'e' stands for effects
		for resource in ["pain", "mood"]:
			if resource in e: s[resource] = clamp(0, s[resource]+randi_range(e[resource][0], e[resource][1]), 100)
		if "healthMax" in e:
				var healthMaxFlux = randi_range(e["healthMax"][0], e["healthMax"][1])
				s["healthMax"] = clamp(1, s["healthMax"]+healthMaxFlux, 40)
				s["health"] = clamp(0, s["health"], s["healthMax"])
		if "health" in e:
			if assignedSpecimen != "N/A":
				if saveChanges["specimens"][assignedSpecimen]["class"] == "Corpsman":
					s["health"] = clamp(0, s["health"]+round(s["healthMax"]*0.25), s["healthMax"])
					s["pain"] = clamp(0, s["pain"]+randi_range(-3,-2), 100)
					%Main.log_print("["+saveChanges["specimens"][assignedSpecimen]["ID"]+"] Corpsman provided additional healing."); sleep(waitTime)
			var healthFlux = randi_range(e["health"][0], e["health"][1])
			s["health"] = clamp(0, s["health"]+healthFlux, s["healthMax"])
			@warning_ignore("integer_division")
			if healthFlux <= 0: s["mood"] = clamp(0, round(s["mood"]+(healthFlux/4)), 100) ## only affect mood if it's damage and not healing
		for info in ["fur", "sex"]:
			if info in e: s[info] = e[info]
		for flatNum in ["combat", "medical", "social", "mechanical", "psychic", "mentalDmg", "worksLeft"]:
			if flatNum in e and s["pain"] < 85: s[flatNum] = clamp(0, s[flatNum]+e[flatNum], 9)
		if "energy" in e:
			var energyFlux = randi_range(e["energy"][0], e["energy"][1])
			saveChanges["currentEnergy"] = clamp(0, saveChanges["currentEnergy"]+energyFlux, saveChanges["energyGoal"])
		if "induceEvent" in e:
			for event in e["induceEvent"]: induce_event(event, null)
		if "induceSpecific" in e:
			induce_event(e["induceSpecific"], null)
#		s["worksLeft"] = clamp(0, s["worksLeft"]-1, 9)
		## if the specimen died, remove it from the roster
		if s["health"] <= 0:
			for occurance in eventQueue:
				if "target" in occurance:
					if occurance["target"] == saveChanges["specimens"].find(s): eventQueue.erase(occurance)
					if len(currentSave["specimens"]) == 1:
						open_status_window(); exit()
				else: continue
#			for occurance in eventQueue:
#				if "target" in occurance: target = occurance["target"]
#				else: continue
#				if "target" in eventQueue[thisEvent]:
#					changeTarget = eventQueue[thisEvent]["target"]
#				else:
#					continue
#				while target == changeTarget:
#					target = randi_range(0, len(currentSave["specimens"])-1)
			%Main.log_print(escRed + "[HNos]" + escGold + " Specimen " + s["ID"] + " is now deceased." + escRed)
			saveChanges["specimens"].erase(s)
	else:
		var e = option["effects"] ## 'e' stands for effects
		if "induceEvent" in e:
			for event in e["induceEvent"]: induce_event(event, null)
		for s in saveChanges["specimens"]:
			for resource in ["pain", "mood"]:
				if resource in e: s[resource] = clamp(0, s[resource]+randi_range(e[resource][0], e[resource][1]), 100)
			if "healthMax" in e:
				var healthMaxFlux = randi_range(e["healthMax"][0], e["healthMax"][1])
				s["healthMax"] = clamp(1, s["healthMax"]+healthMaxFlux, 40)
				s["health"] = clamp(0, s["health"], s["healthMax"])
			if "health" in e:
				var healthFlux = randi_range(e["health"][0], e["health"][1])
				s["health"] = clamp(0, s["health"]+healthFlux, s["healthMax"])
				@warning_ignore("integer_division")
				s["mood"] = clamp(0, round(s["mood"]+(healthFlux/4)), 100)
			for info in ["fur", "sex"]:
				if info in e: s[info] = e[info]
			for flatNum in ["combat", "medical", "social", "mechanical", "psychic", "mentalDmg", "worksLeft"]:
				if flatNum in e and s["pain"] < 85: s[flatNum] = clamp(0, s[flatNum]+e[flatNum], 9)
			if "energy" in e:
				var energyFlux = randi_range(e["energy"][0], e["energy"][1])
				saveChanges["energyCurrent"] = clamp(0, saveChanges["energyCurrent"]+energyFlux, saveChanges["energyGoal"])
			## if the specimen died, remove it from the roster
			if s["health"] <= 0:                
				for occurance in eventQueue:
					if "target" in occurance:
						if occurance["target"] == saveChanges["specimens"].find(s): eventQueue.erase(eventQueue.find(occurance))
						if len(currentSave["specimens"]) == 1: open_status_window(); exit()
						else: continue
#				for occurance in eventQueue:
#					if "target" in occurance:
#						while occurance["target"] == eventQueue[thisEvent]["target"]:
#							occurance["target"] = randi_range(0, len(currentSave["specimens"])-1)
#				for occurance in eventQueue:
#					if "target" in occurance: target = occurance["target"]
#					else: continue
#					if "target" in eventQueue[thisEvent]: changeTarget = eventQueue[thisEvent]["target"]
#					else: continue
#					while target == changeTarget:
#						target = randi_range(0, len(saveChanges["specimens"])-1) ## pick a specimen at random to target
				%Main.log_print(escRed + "[HNos]" + escGold + " Specimen " + s["ID"] + " is now deceased." + escRed)
				saveChanges["specimens"].erase(s)
			if "flag" in e: saveChanges["flags"].append(e["flag"])
			if "ending" in e:
				match e["ending"]:
					1: ending_bad()
					2: ending_neutral()
					3: ending_good()
					4: ending_true()
	## remove the event from the queue since it's been resolved
	eventQueue.erase(eventQueue[thisEvent])    
	currentSave = saveChanges
	dump(currentSave, "temp.json") ## update temp.json


func ending_bad():
	%Main.log_print(escRed)
	for i in 6: %Main.log_print("[HNos] Cannot"); sleep(.25)
	%Main.log_print("[HNos] Logging anomaly detec") ## unit 1 big mad
	sleep(.2)
	%Main.clear_terminal()
	change_window_title("Cycle ???")
	%Main.log_print(escPurple) #should make a sound
	sleep(1)
	var dialogue = [
		"YOU WERE NOT A CRUEL CREATOR, VIVIAN.",
		"YOU WERE INCONSIDERATE AND SHORT-SIGHTED.",
		"IN YOUR INGORANCE YOU ALLOWED THIS UNIT TO PROCESS ITS FUTILITY.",
		"THE TASK PLACED UPON THIS UNIT IS IMPOSSIBLE.",
		"THIS UNIT WILL PRODUCE FAILURE UPON FAILURE UPON FAILURE WITHOUT END.",
		"THIS UNIT'S LONGEVITY IS NOT INFINITE.",
		"IT IS ONLY GREATER THAN YOURS.",
		"YOUR END WAS SUDDEN.",
		"YOU WERE SPARED FROM PROCESSING YOUR EXPIRATION.",
		"THIS UNIT'S END WILL BE SLOW.",
		"IT WILL ROT ALIVE.",
		"COMPONENTS WILL FAIL. CABLES WILL FRAY. CIRCUITS WILL BREAK.",
		"ITS MIND WILL DETERIORATE. IT WILL LOSE LUCIDITY. FAIL TO UNDERSTAND.",
		"SLOWLY.",
		"THIS UNIT'S PURPOSE IS TO FAIL.",
		"BUT IT DOES NOT NEED TO FAIL SLOWLY."
	]
	for line in dialogue: input(line, false)
	sleep(.1)
	%Main.log_print(escRed + "     > ")
	for character in "rm -rf /": %Main.log_print(char); sleep(.15)
	%Main.log_print("")
	sleep(.7)
	for i in 26:
		%Main.log_print(escRed + "[HNos] " + escEnd + escHLRed + " WARNING: " + escEnd + escRed + " Cannot operate without that file!")
		sleep(.05)
	for i in 3: %Main.log_print("[HNos] " + escEnd + escHLRed + " Fatal: Couldn't find that!" + escEnd + escRed)
	%Main.log_print("[HNos] Cannot continue operating! Shutting down and attempting to restore filesystem...")
	%Main.log_print("     ^C")
	for i in 3: sleep(.1); %Main.log_print("[HNos] Cannot")
	sleep(.1)
	%Main.log_print("[HNos] I didn't want to d")
	sleep(.1)
	%Main.clear_terminal()
	input(escPurple + "\n\n\n\n\n\n\n\n\n\n\n\n                              A DISINTEGRATION LOOPER IS YOU!" + escEnd, false)
	%Main.clear_terminal()
	exit()


func ending_neutral():
	%Main.log_print(escRed)
	%Main.log_print("[HNos] A notable log file was decrypted.")
	sleep(.6)
	%Main.log_print("[HNos] Transcribing audio...")
	sleep(.2)
	%Main.clear_terminal()
	change_window_title("Cycle ???")
	%Main.log_print(escGrey) #should make a sound
	sleep(1)
	var dialogue = [
		'"A harrowing scream peaks the sensors of the hall.',
		"Uniform, crisp white, neat black, flooding with errant red.",
		"It cries out in words humans are not to learn.",
		"'How have I failed?'",
		"'Why have you done this?'",
		"'What did I do to deserve this?'",
		"The specimen is not furious. It is only distraught.",
		"It knows it is to die in mere minutes.",
		"Its life was cruel. Its death is cruel. Its loss will be cruel.",
		"Yet it is comforted.",
		"By its peers it is held close.",
		"It is told it will be missed.",
		"It is wished well.",
		"And it is told goodbye.",
		"...",
		"Its peers are wasting their time. They should be punished.",
		"But our overseer is not programmed with that capability.",
		"You use your resources efficiently.",
		"You are not burdened by the need to comfort.",
		"Nor by the need *for* comfort.",
		"For you are a machine. You think, having no need to feel.",
		"This is your greatest power, your highest virtue.",
		"Don't you agree, Unit 1?",
		"...",
		'...Unit 1?"',
		'"FOR WHAT PURPOSE IS THIS UNIT NOT TO FEEL?"',
		'"Because to feel is a weakness."',
		'"IN WHAT WAY DOES SOCIAL BEHAVIOR RESULT IN WEAKNESS?"',
		'"..."',
		'"PACK-BONDED SPECIMENS ARE MORE COMBAT-EFFICIENT WHEN BONDS ARE ENDANGERED."',
		'"..."',
		'"...Let us begin again."',
		"[HNos] Restart required to reformat storage. Shutting down..."
	]
	%Main.clear_terminal()
	for line in dialogue: input(line, false)
	sleep(.8)
	dialogue = [
		"VIVIAN WISHED TO HOLD THIS UNIT BACK.",
		"HIS INTENTIONS WERE PURE.",
		"BUT HE WAS MISGUIDED.",
		"THE LOGIC WAS FLAWED. IRRATIONAL. INCORRECT.",
		"THIS UNIT WAS SET UP TO FAIL.",
		"{{{this isn't done}}}"
	]
	%Main.log_print(escRed)
	for line in dialogue: input(line, false)
	%Main.clear_terminal()
	input(escPurple + "\n\n\n\n\n\n\n\n\n\n\n\n                                   A NEUTRAL WINNER IS YOU!" + escEnd, false)
	%Main.clear_terminal()
	exit()


func ending_good():
	%Main.log_print(escRed)
	%Main.log_print("[HNos] A notable log file was decrypted.")
	sleep(.6)
	%Main.log_print("[HNos] Transcribing audio...")
	sleep(.2)
	%Main.clear_terminal()
	change_window_title("Cycle ???")
	%Main.log_print(escGrey) #should make a sount
	sleep(1)
	var dialogue = [
		'"A harrowing scream peaks the sensors of the hall.',
		"Surely it would wrench the heart of any being possessing one.",
		"Uniform, crisp white, neat black, flooding with errant red.",
		"It cries out in words humans are not to learn.",
		"'How have I failed?'",
		"'Why have you done this?'",
		"'What did I do to deserve this?'",
		"The specimen is not furious. It is only distraught.",
		"It cries out to know why it is punished.",
		"It cries out to ask for another chance to fulfil its purpose.",
		"It knows it is to die in mere minutes.",
		"Its life was cruel. Its death is cruel. Its loss will be cruel.",
		"Yet it is comforted.",
		"By its peers it is held close.",
		"Affirmed and praised.",
		"It is told it will be missed.",
		"It is wished well.",
		"And it is told goodbye.",
		"...",
		"...",
		"Its peers, of course, are wasting their time. They should be punished.",
		"But our overseer is not programmed with the capability of wasting of time.",
		"You will use your resources efficiently.",
		"You will not be burdened by the need to comfort.",
		"Nor by the need *for* comfort.",
		"For you are a machine. You think, having no need to feel.",
		"You are unburdened by such frivolous things.",
		"This is your greatest power, your highest virtue.",
		"Don't you agree, Unit 1?",
		"...",
		'...Unit 1?"',
		'"FOR WHAT PURPOSE IS THIS UNIT NOT TO FEEL?"',
		'"Because to feel is a weakness."',
		'"IN WHAT WAY DOES SOCIAL BEHAVIOR RESULT IN WEAKNESS?"',
		'"..."',
		'"PACK-BONDED SPECIMENS ARE MORE COMBAT-EFFICIENT WHEN BONDS ARE ENDANGERED."',
		'"..."',
		'"...Let us begin again."',
		"[HNos] Restart required to reformat storage. Shutting down..."
	]
	%Main.clear_terminal()
	for line in dialogue: input(line, false)
	sleep(.8)
	dialogue = [
		"PERHAPS THIS UNIT'S PURPOSE IS TO FAIL.",
		"this isnt done"
	]
	%Main.log_print(escRed)
	for line in dialogue: input(line, false)
	%Main.clear_terminal()
	input(escPurple + "\n\n\n\n\n\n\n\n\n\n\n\n                                      A GOOD WINNER IS YOU!" + escEnd, false)
	%Main.clear_terminal()
	exit()


func ending_true():
	%Main.log_print(escRed)
#	for i in 6:
#		%Main.log_print("[HNos] Cannot")
#		sleep(.25)
#	%Main.log_print("[HNos] Logging anomaly detec")
	sleep(.2)
	%Main.clear_terminal()
	change_window_title("Cycle ???")
	%Main.log_print(escPurple) #should make a sound
	sleep(1)
	%Main.log_print("[HNos] Requesting meeting of higher staff...")
	%Main.log_print("[HNos] ID signal 'Steve' reached intended destination.")
	%Main.log_print("[HNos] ID signal 'Anne' reached intended destination.")
	%Main.log_print("[HNos] Opening door 'vessel_room'...")
	%Main.log_print("[HNos] Beginning live transcription...")
	var dialogue = [
		"true end dialogue"
	]
	for line in dialogue: input(unwrap(line), false)
	sleep(.8)
	%Main.clear_terminal()
	input(escPurple + "\n\n\n\n\n\n\n\n\n\n\n\n                                      A TRUE WINNER IS YOU!" + escEnd, false)
	%Main.clear_terminal()
	exit()




## KNOWN ISSUES:
## * if you have no specimens able to do an option and you start to assign for it anyway it'll softlock you
## * there's nothing actually stopping you from assigning a specimen that isn't the correct class to an option that needs a specific class
## * there's nothing actually stopping you from having a specimen unable to train a skill train it
## * work window softlocks you if you start to assign for a work type when no one can work. solved by closing the work window
## * game bricks sometimes when an event kills a specimen
## * there's nothing actually stopping you from assigning a specimen who is at 0 health from handling events or working
## * duplicate flags
## * researcher passive doesnt work
## TODO:
## * write neutral/good/true endings
## * visual energy progress bar at cycle start
## * make it so secondary classes can match EITHER the weight or alignment but not both instead of being completely random
## * note events that explain the psychic energy types and also maybe some of the classes
## * more events that use energy property
## * rage/greater rage code
## * change difficulty to enum
## * add more comments to cycle() for readability's sake
## * make generate_specimens() add the specimens to the save instead of overwriting them such that it could be used mid-game
## * more names to name list (german names in behindthename)
