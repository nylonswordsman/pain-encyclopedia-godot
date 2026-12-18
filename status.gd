extends Log

@onready var system = %System
@onready var currentSave = system.currentSave
const wait_time: float = 0.6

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


func clamp(minCap, value, maxCap):
	return min(max(minCap, value), maxCap)

#region godot
func open_status() -> void:
	display_status()
	input(escGrey + "     [Press enter to finish observation...]" + escEnd, false)
	exit()

func open_work() -> void:
	work_main()
#endregion
#region compatibility_layer
func input(msg: String, wants_answer: bool): #swap for system.gd's input() once it's finished
	%Status.log_print(msg)
	%StatusInput.grab_focus()
	if wants_answer: return int(await %StatusInput.text_submitted)
	else: await %StatusInput.text_submitted
	%StatusInput.clear()

func exit() -> void:
	#dump save
	print("exited")

func sleep(time: float) -> void:
	await get_tree().create_timer(time, false, false, false).timeout

func randint(range_min: int, range_max: int) -> int:
	return randi_range(range_min, range_max)
#endregion
#region status
func display_status():
	currentSave = system.currentSave
	log_print(escEnd+escGrey+"  ------------- Energy: "+str(currentSave["energyCurrent"])+"/"+str(currentSave["energyGoal"])+"u -------------"+escRed+"\n")
	system.system("title Current specimens: " + str(len(currentSave["specimens"])))
	if len(currentSave["specimens"]) == 0:
			log_print(escGold + "           [No specimens connected.]")
			log_print(escGold + "[Take care not to allow unnecessary casualties.]\n\n")
			input(escGrey + "          [Press enter to go back...]" + escEnd, false)
			exit()
	else:
		for s in currentSave["specimens"]: ## 's' stands for specimen
#                ## the following comment dunes i could not figure out how to get work but am keeping it in case i wanna come back to it later
#                cmbt = 0 += s["combat"]
#                medi = 0 += s["medical"]
#                socl = 0 += s["social"]
#                mech = 0 += s["mechanical"]
#                psyc = 0 += s["psychic"]
#
#                stats = {
#                    "cmbt": s["combat"],
#                    "medi": s["medical"],
#                    "socl": s["social"],
#                    "mech": s["mechanical"],
#                    "psyc": s["psychic"]
#                }
#                var newStats: Dictionary = {"cmbt": 0,"medi": 0,"socl": 0,"mech": 0,"psyc": 0}
#                for stat in stats:
#                    newStats[stat] += stats[stat]
#                    match stat:
#						0:                        
#						1, 2, 3, 4, 5: newStats[stat] = str(escRed + str(s[stat]) + escEnd)
#						6, 7, 8: newStats[stat] = str(escBRed + str(s[stat]) + escEnd)
#						9: newStats[stat] = str(escGold + str(s[stat]) + escEnd)
#                    log_print(newStats[stat]) #remove before flight
#                log_print(newStats)
			## i would love to have just for-looped this process but i could not for the life of me figure it out
			var cmbt: String = "" ## combat skill
			if s["combat"] == 9: cmbt = escGold + str(s["combat"]) + escRed
			elif s["combat"] >= 6: cmbt = escBRed + str(s["combat"]) + escEnd + escRed
			elif s["combat"] == 0: cmbt = escPurple + str(s["combat"]) + escRed
			else: cmbt = escRed + str(s["combat"]) + escRed
			var medi: String = "" ## medical skill
			if s["medical"] == 9: medi = escGold + str(s["medical"]) + escRed
			elif s["medical"] >= 6: medi = escBRed + str(s["medical"]) + escEnd + escRed
			elif s["medical"] == 0: medi = escPurple + str(s["medical"]) + escRed
			else: medi = escRed + str(s["medical"]) + escRed
			var socl: String = "" ## social skill
			if s["social"] == 9: socl = escGold + str(s["social"]) + escRed
			elif s["social"] >= 6: socl = escBRed + str(s["social"]) + escEnd + escRed
			elif s["social"] == 0: socl = escPurple + str(s["social"]) + escRed
			else: socl = escRed + str(s["social"]) + escRed
			var mech: String = "" ## mechanical skill
			if s["mechanical"] == 9: mech = escGold + str(s["mechanical"]) + escRed
			elif s["mechanical"] >= 6: mech = escBRed + str(s["mechanical"]) + escEnd + escRed
			elif s["mechanical"] == 0: mech = escPurple + str(s["mechanical"]) + escRed
			else: mech = escRed + str(s["mechanical"]) + escRed
			var psyc: String = "" ## psychic skill
			if s["psychic"] == 9: psyc = escGold + str(s["psychic"]) + escRed
			elif s["psychic"] >= 6: psyc = escBRed + str(s["psychic"]) + escEnd + escRed
			elif s["psychic"] == 0: psyc = escPurple + str(s["psychic"]) + escRed
			else: psyc = escRed + str(s["psychic"]) + escRed
			var work: String = "" ## works left
			if s["worksLeft"] <= 0: work = escRed + str(s["worksLeft"])
			else: work = escBRed + str(s["worksLeft"]) + escEnd + escRed
			@warning_ignore("unused_variable")
			var maxHealth: String = "" ## maximum health
			if s["healthMax"] >= 40: maxHealth = escPurple + str(s["healthMax"]) + escRed
			if s["healthMax"] <= 8: maxHealth = escBRed + str(s["healthMax"]) + escEnd + escRed
			else: maxHealth = escRed + str(s["healthMax"]) + escRed
			@warning_ignore("unused_variable")
			var currentHealth: String = "" ## current health, colored based on how full it is
			if s["health"] <= 7: currentHealth = escGold + str(s["health"]) + escEnd + escRed
			if s["health"] < round(s["healthMax"]*0.50) and s["class"] != "Scavenger": currentHealth = escBRed + str(s["health"]) + escEnd + escRed
			else: currentHealth = escRed + str(s["health"]) + escRed
			@warning_ignore("unused_variable")
			var pain: String = "" ## current pain
			if s["pain"] >= 85: pain = escGold + str(s["pain"]) + escRed
			elif s["pain"] >= 20: pain = escBRed + str(s["pain"]) + escEnd + escRed
			else: pain = escRed + str(s["pain"]) + escRed
			@warning_ignore("unused_variable")
			var mood: String = "" ## current mood
			if s["mood"] < 20: mood = escGold + str(s["mood"]) + escRed
			elif s["mood"] < 40: mood = escBRed + str(s["mood"]) + escEnd + escRed
			else: mood = escRed + str(s["mood"]) + escRed
			@warning_ignore("unused_variable")
			var mentaldmg: String = ""
			if s["mentalDmg"] <= 0: mentaldmg = escRed + str(s["mentalDmg"]) + escRed
			elif s["mentalDmg"] == 1: mentaldmg = escBRed + str(s["mentalDmg"]) + escEnd + escRed
			elif s["mentalDmg"] >= 2: mentaldmg = escGold + str(s["mentalDmg"]) + escRed
			## printing phase
#				log_print(cmbt + " " + medi + " " + socl + " " + mech + " " + psych)
#				log_print(f"{cmbt} {medi} {socl} {mech} {psyc}")
			log_print(escRed+"╔═════════════════╣ "+s["ID"]+" ╠══════════════─────┐")
			log_print("║ CMBT: "+cmbt+"  MEDI: "+medi+"  SOCL: "+socl+"  MECH: "+mech+"  PSYC: "+psyc)
			log_print("║ WEIGHT/ALIGN.: "+s["weight"]+"/"+s["alignment"]+"    WORK LEFT: "+work)
			log_print("║ CLASS/SEC.CLS: "+escBRed+s["class"]+escEnd+escRed+"/"+s["secondaryClass"])
			log_print("║ SEX: "+s["sex"]+"  FUR: "+s["fur"]+"  INF.NAME: "+s["name"])
			log_print("╟──────────────────────────────────────────────┤")
			log_print("║ HEA.: {currentHealth}/{maxHealth}  PAIN: {pain}  MOOD: {mood}  MNTL.DMG: {mentaldmg}")
			log_print("╚═════════════════════════════════════════─────┘\n")
#endregion


func work_main():
	while true:
		clear_terminal()
		display_status()
		log_print("[0.] Back: Return to event phase.")
		log_print("[1.] Rest: Take time to regulate condition.")
		log_print("[2.] Doctor: Assist another medically.")
		log_print("[3.] Store Energy: Store psychic energy.")
		log_print("[4.] Train: Improve a skill. 2x work needed.")
		log_print("[5.] Refine: Improve another's maximum health.")
		log_print("  [Review status and assign work or cancel...]")
		choose_work()

func choose_work():
	while true:
		var input_choice = await input(escRed+"> ", true)
		if input_choice == 0: exit()
		if input_choice in [1, 2, 3, 4, 5]: display_workers(input_choice)
		else: clear_lines(1); choose_work(); return

func display_workers(workType):
	@warning_ignore("unused_variable")
	var i: int = 0
	var workCost: int = 1
	var skill: String
	match workType:
		1: skill = "social"
		2: skill = "medical"
		3: skill = "psychic"
		4:
			skill = "N/A" ## "N/A" instead of None because i dont want to deal with None
			workCost += 1
		5: skill = "mechanical"
	log_print("{escRed}[0]. Go back")
	for s in currentSave["specimens"]:
		## not enough work
		if s["worksLeft"] < workCost:
			log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+"  (Invalid: Unable to work){escRed}")
			i += 1; continue
		## 0 health
		elif s["health"] <= 0:
			log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+"  (Invalid: Critical condition){escRed}")
			i += 1; continue
		## incapable of that work type/0 in that skill
		if skill != "social" and skill != "N/A":
			if s[skill] == 0:
				log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+"  (Invalid: Incapable of that){escRed}")
				i += 1; continue
		## mindbreaker/hemomancer who might hit 0 health if they do their thing
		if (s["class"] == "Mindbreaker" and skill == "psychic" and s["health"] <= max(round(s["healthMax"]*0.1), 3)) or (s["class"] == "Hemomancer" and skill == "medical" and s["health"] <= max(round(s["healthMax"]*0.25), 4)):
			log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escGold}WARN: Unsafe{escRed})")
		## mindbreaker/hemomancer storing energy/doctoring
		elif (s["class"] == "Mindbreaker" and skill == "psychic") or (s["class"] == "Hemomancer" and skill == "medical"):
			log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escBRed}Unstable{escEnd}{escRed})")
		## elite not training
		elif s["class"] == "Elite" and skill != "N/A":
			log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escRed}Inefficient{escRed})")
		## medic/machinist/elite doing their favored work types
		elif (s["class"] == "Medic" and skill == "medical") or (s["class"] == "Machinist" and skill == "mechanical") or (s["class"] == "Elite" and skill == "N/A"):
			log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" ({escBRed}Efficient{escEnd}{escRed})")
		## biotechnician refining
		elif s["class"] == "Biotech." and skill == "mechanical": log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escBRed}Superior{escEnd}{escRed})")
		## paragon doctoring
		elif s["class"] == "Paragon" and skill == "medical": log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escBRed}Favored{escEnd}{escRed})")
		## commander resting
		elif s["class"] == "Commander" and skill == "social": log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])} | {escBRed}Favored{escEnd}{escRed})")
		## misc. training
		elif skill == "N/A": log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+"{escRed}")
		## misc. working
		else: log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (Skill: {str(s[skill])}){escRed}")
		i += 1
	log_print("          [Choose a specimen to work...]")
	choose_worker(workType, workCost, skill)


func choose_worker(workType, workCost, skill):
	var input_choice = await input(escRed+"> ", true)
	if input_choice == 0: work_main(); return
	else:
		var workerIndex: int = input_choice-1
		match workType:
			1: execute_rest(workerIndex)
			2: display_doctor_targets(); execute_doctor(workerIndex, await choose_target())
			3: execute_store_energy(workerIndex)
			4: display_skills(workerIndex); execute_train(workerIndex, await choose_skill(workerIndex))
			5: display_refine_targets(workerIndex); execute_refine(workerIndex, await choose_target())
			_: clear_lines(1); choose_worker(workType, workCost, skill)


func display_doctor_targets():
	@warning_ignore("unused_variable")
	var i: int = 0
	for s in currentSave["specimens"]:
		if s["health"] >= s["healthMax"]: log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+" (HEA: "+s["health"]+"/"+s["healthMax"]+" | Maximum){escRed}")
		else: log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (HEA: "+s["health"]+"/"+s["healthMax"]+"){escRed}")
		i += 1
	log_print("     [Choose a specimen to be treated...]")


func choose_target():
	var input_choice: int = await input(escRed+"> ", true)
	var targetIndex = input_choice-1
	if targetIndex in currentSave["specimens"]: return targetIndex
	else: clear_lines(1); choose_target(); return


func display_refine_targets(workerIndex):
	var d = currentSave["specimens"][workerIndex]
	@warning_ignore("unused_variable")
	var i: int = 0
	for s in currentSave["specimens"]:
		if d["class"] == "Biotech.":
			if s["healthMax"] >= 40:
				log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+" (M.HEA: "+s["healthMax"]+" | Biotech Maximum){escRed}")
			else: log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (M.HEA: "+s["healthMax"]+"){escRed}")
		else:
			if s["healthMax"] >= 30:
				log_print("{escGrey}[X]. "+s["ID"]+"/"+s["name"]+" (M.HEA: "+s["healthMax"]+" | Maximum){escRed}")
			else: log_print("{escRed}[{str(int(i+1))}]. "+s["ID"]+"/"+s["name"]+" (M.HEA: "+s["healthMax"]+"){escRed}")
		i += 1
	log_print("     [Choose a specimen to be refined...]")


func display_skills(workerIndex):
	var s = currentSave["specimens"][workerIndex]
	if s["combat"] in [0,9]: log_print("{escGrey}[X]. Combat     ("+s["combat"]+"){escRed}") ## if it's 0 or 9
	else: log_print("[1]. Combat     ("+s["combat"]+")")
	if s["medical"] in [0,9]: log_print("{escGrey}[X]. Medical    ("+s["medical"]+"){escRed}")
	else: log_print("[2]. Medical    ("+s["medical"]+")")
	if s["social"] in [0,9]: log_print("{escGrey}[X]. Social     ("+s["social"]+"){escRed}")
	else: log_print("[3]. Social     ("+s["social"]+")")
	if s["mechanical"] in [0,9]: log_print("{escGrey}[X]. Mechanical ("+s["mechanical"]+"){escRed}")
	else: log_print("[4]. Mechanical ("+s["mechanical"]+")")
	if s["psychic"] in [0,9]: log_print("{escGrey}[X]. Psychic    ("+s["psychic"]+"){escRed}")
	else: log_print("[5]. Psychic    ("+s["psychic"]+")")
	log_print("          [Choose a skill to train...]")


func choose_skill(workerIndex):
	while true:
#		try:
			var input_choice: int = await input(escRed + "> ", true)
			match input_choice:
				1:
					if currentSave["specimens"][workerIndex]["combat"] not in [0,9]: return "combat"
					elif currentSave["specimens"][workerIndex]["combat"] == 0:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Incapable of that.{escRed}", false)
						clear_lines(2)
						continue
					elif currentSave["specimens"][workerIndex]["combat"] == 9:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Already mastered that.{escRed}", false)
						clear_lines(2)
						continue
				2:
					if currentSave["specimens"][workerIndex]["medical"] not in [0,9]: return "medical"
					elif currentSave["specimens"][workerIndex]["medical"] == 0:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Incapable of that.{escRed}", false)
						clear_lines(2)
						continue
					elif currentSave["specimens"][workerIndex]["medical"] == 9:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Already mastered that.{escRed}", false)
						clear_lines(2)
						continue
				3:
					if currentSave["specimens"][workerIndex]["social"] not in [0,9]: return "social"
					elif currentSave["specimens"][workerIndex]["social"] == 0:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Incapable of that.{escRed}", false)
						clear_lines(2)
						continue
					elif currentSave["specimens"][workerIndex]["social"] == 9:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Already mastered that.{escRed}", false)
						clear_lines(2)
						continue
				4:
					if currentSave["specimens"][workerIndex]["mechanical"] not in [0,9]: return "mechanical"
					elif currentSave["specimens"][workerIndex]["mechanical"] == 0:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Incapable of that.{escRed}", false)
						clear_lines(2)
						continue
					elif currentSave["specimens"][workerIndex]["mechanical"] == 9:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Already mastered that.{escRed}", false)
						clear_lines(2)
						continue
				5:
					if currentSave["specimens"][workerIndex]["psychic"] not in [0,9]: return "psychic"
					elif currentSave["specimens"][workerIndex]["psychic"] == 0:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Incapable of that.{escRed}", false)
						clear_lines(2)
						continue
					elif currentSave["specimens"][workerIndex]["psychic"] == 9:
						input("{escGrey}["+currentSave["specimens"][workerIndex]["ID"]+"] Invalid: Already mastered that.{escRed}", false)
						clear_lines(2)
						continue
				_: clear_lines(1); continue
#		except TypeError: clear_lines(1)


func execute_rest(workerIndex):
	var s = currentSave["specimens"][workerIndex]
	var moodFlux: int
	var painFlux: int
	if s["class"] == "Elite":
		moodFlux = randint(4, 5)+(round((s["social"]*0.60)*0.70))
		painFlux = randint(-5, -4)+(round(s["social"]*-0.70))
	elif s["class"] == "Commander":
		moodFlux = randint(3, 4)+(round(s["social"]*0.70))
		painFlux = randint(-5, -3)+(round(s["social"]*-0.70))
		for specimen in currentSave["specimens"]:
			s["mood"] = clamp(0, s["mood"]+randint(2,4), 100)
		log_print("{escRed}["+s["ID"]+"] Commander boosted morale."); sleep(wait_time)
	else:
		moodFlux = randint(4, 5)+(round(s["social"]*0.70))
		painFlux = randint(-5, -4)+(round(s["social"]*0.70)*-1)
	s["mood"] = clamp(0, s["mood"]+moodFlux, 100)
	s["pain"] = clamp(0, s["pain"]+painFlux, 100)
	s["worksLeft"] += -1


func execute_doctor(workerIndex, targetIndex):
	var d = currentSave["specimens"][workerIndex] ## 'd' stands for doctor
	var p = currentSave["specimens"][targetIndex] ## 'p' stands for patient
	## assigning heal formula according to class; some classes are better or worse at doctoring than others
	var healthFlux: int
	if d["class"] == "Medic": healthFlux = max(round((d["medical"]+randint(-1, 1))*1.20), 2)
	elif d["class"] == "Hemomancer": healthFlux = max(round((d["medical"]+1)*1.30), 5)
	elif d["class"] == "Elite": healthFlux = round(((d["medical"]*0.6)+randint(-2, -1))*1.20)
	else: healthFlux = round((d["medical"]+randint(-2, -1))*1.2)
	## the actual heal
	p["health"] = clamp(0, p["health"]+healthFlux, p["healthMax"])
	## assigning an additional effect according to class, if the specimen is one of the classes that has those
	if d["class"] == "Hemomancer":
		log_print("{escRed}["+d["ID"]+"] Hemomancer operating beyond safety limits."); sleep(wait_time)
		d["health"] = clamp(0, d["health"]+max(round(d["healthMax"]*-0.20), -6), d["healthMax"])
		if d["health"] <= 0: 
			log_print("{escRed}["+d["ID"]+"] {escGold}WARN: Physical status compromised.{escRed}"); sleep(wait_time)
	elif d["class"] == "Paragon":
		d["mood"] = clamp(0, d["mood"]+randint(2, 3), 100)
		p["mood"] = clamp(0, p["mood"]+randint(3, 4), 100)
		log_print("{escRed}["+d["ID"]+"] Paragon boosted doctor/patient morale."); sleep(wait_time)
	d["worksLeft"] += -1


func execute_store_energy(workerIndex):
	var s = currentSave["specimens"][workerIndex] ## 's' stands for specimen
	var energyFlux: int
	var healthFlux: int
	if s["class"] == "Mindbreaker": energyFlux = max((randint(1,2)+round(s["psychic"]*0.75)), randint(4,5))
	elif s["class"] == "Elite": energyFlux = max((randint(1,2)+round((s["psychic"]*0.55)*0.50)), randint(2,3))
	else: energyFlux = max((randint(1,2)+round(s["psychic"]*0.45)), randint(2,3))
	if s["class"] == "Mindbreaker":
		log_print("{escRed}["+s["ID"]+"] Mindbreaker operating beyond safety limits."); sleep(wait_time)
		healthFlux = min(round(s["healthMax"]*-0.10), randint(-3, -2))
		if s["health"] + healthFlux <= 0:
			s["mentalDmg"] = clamp(0, s["mentalDmg"]+1, 3)
			log_print("{escRed}["+s["ID"]+"] {escGold}WARN: Mental state damaged.{escRed}"); sleep(wait_time)
		else: s["health"] = clamp(0, s["health"]+healthFlux, s["healthMax"])
		s["pain"] = clamp(0, s["pain"]+round(s["psychic"]*0.40), 100)

	currentSave["energyCurrent"] = clamp(0, currentSave["energyCurrent"]+energyFlux, currentSave["energyGoal"])
	s["worksLeft"] += -1


func execute_train(workerIndex, skill):
	var s = currentSave["specimens"][workerIndex] ## 's' stands for specimen
	s[skill] = clamp(0, s[skill]+1, 9)
	if s["class"] == "Elite": s[skill] = clamp(0, s[skill]+1, 9)
	s["worksLeft"] += -2


func execute_refine(workerIndex, targetIndex):
	var d = currentSave["specimens"][workerIndex] ## 'd' stands for doctor
	var p = currentSave["specimens"][targetIndex] ## 'p' stands for patient
	var healthMaxFlux: int
	if d["class"] == "Elite": healthMaxFlux = round(((d["mechanical"]*0.60)+randint(-5,-4)*0.6))
	elif d["class"] == "Machinist": healthMaxFlux = round((d["mechanical"]+randint(-2, -1)*0.6))
	else: healthMaxFlux = round((d["mechanical"]+randint(-5,-4)*0.60))
	if d["class"] == "Biotech.":
		p["healthMax"] = clamp(0, p["healthMax"]+healthMaxFlux, 40)
		if p["healthMax"] > 30:
			log_print("{escRed}["+d["ID"]+"] Biotechnician refined beyond 30."); sleep(wait_time)
	else: p["healthMax"] = clamp(0, p["healthMax"]+healthMaxFlux, 30)
	d["worksLeft"] += -1
