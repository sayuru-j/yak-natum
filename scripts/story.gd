extends RefCounted
const ACTS=["Village of the Desperate","The Blood Tovil","Hall of Eighteen Masks","The Graveyard Gate","Eclipse Peak"]
const PLACES=["Asarana Kama","The ritual clearing","The ruined Walawwa","Sohona","The mountain shrine"]
const BOSSES=["Kalu Yaka","Riri Yaka","Maha Kola Sanniya","Mahasona","The Dream Devil"]
const DEVIL_MODELS={"Kalu Yaka":"kalu_yaka","Riri Yaka":"riri_yaka","Mahasona":"mahasona"}
func opponent_model():
	return DEVIL_MODELS.get(bout()[1],"") if active and !complete() else ""

const NAMES=["Angampora","Kinissa","Kastane","Ethunu Kaduwa","Exorcist’s Kastane","Lansa","Dual Pandam","Keththa"]
const ARMS=["unarmed","kinissa","kastane","ethunu","blessed","lansa","pandam","keththa"]
const INTRO=[
"Ten years ago, Father kept the devils he captured behind seals in his room. One spoke to me in a dream. ‘Just lift the paper. I want to see the Sun.’ I did.",
"He killed the Guardian of Rivi and stole the Sun. Chani’s Guardian drove him back before he could steal the Moon. Night settled over our island.",
"In their desperation, people took the Devil’s Deal in their sleep. They woke with strange faces and tore down Father’s other seals. One of the freed devils killed him.",
"Chani’s Guardian took me in. For ten years we trained by the light of a single oil lamp. Tonight she hands me Father’s book of seals. ‘Bring them home.’"]
const AFTER=[
"The sickles fall. For the first time in years, the village sleeps without dreaming. A child points across the flooded fields. ‘The others went where the drums are.’",
"Riri’s blood hisses on the coals. Each drumbeat draws fire from Rivi to burn away the strength of Chani’s Guardian. The rhythm leads to the old Walawwa.",
"‘I remember those little hands lifting the seal,’ the last mask whispers. ‘You want a name? Mahasona killed your father. He waits at Sohona.’",
"Mahasona falls. I find Father’s blessed Kastane beneath his burial cloth. One stroke cuts through the barrier. A path opens to Eclipse Peak.",
"I close the seal with my own hands. The chains break. For the first time in ten years, the sea catches the light of Rivi."]
const BOUTS=[
[0,"The Reaper","sickle","A farmer stands knee-deep in his field. ‘He promised rain,’ he says. His sickle rises."],
[0,"The Watchman","staff","A watchman bars the flooded lane. His staff beats out a warning long after the village has gone silent."],
[0,"The Knife Seller","kinissa","Two blades gleam beneath the last torch. A shadow moves behind their owner."],
[0,"Kalu Yaka","kinissa","The Shadow Stalker sinks low in the reeds. Watch for quick rushes and sweeps."],
[1,"The Fire Dancer","pandam","A dancer steps through the burning arch. Each turn tightens the devil’s hold."],
[1,"The Drummer","staff","The Yak Bera falls silent. Its keeper takes up a staff."],
[1,"Riri Yaka","kastane","The Blood Demon draws a crimson blade. Even a guarded blow draws blood."],
[2,"The False Student","unarmed","The first acolyte bows exactly as I do. Even my old teacher’s limp is there."],
[2,"The Long Reach","lansa","The second acolyte strikes from the far end of the hall. Close the distance."],
[2,"Maha Kola Sanniya","kinissa","The Lord of Masks chooses a new face each round. First the trickster, then the bruiser, then the spear."],
[3,"The Pale Guard","kastane","A cursed swordsman stands beside an open grave. Father’s name is carved on the stone."],
[3,"The Last Sentinel","lansa","Beyond the last grave, a sentinel guards the climb to the peak."],
[3,"Mahasona","keththa","My father’s killer raises his weapon. His reach is enormous. Wait for the swing to pass."],
[4,"The Dream Devil","unarmed","‘You opened the door once. Open it again.’ The voice is unchanged. A second shadow moves before he strikes."]]
var save_path="user://shrine.cfg"
var active=false
var step=0
var page=0
var dealt=false
var daylight=false
var choice=0
var arm=0
var returning=false
var phase=0
func act():
	return BOUTS[mini(step,BOUTS.size()-1)][0]
func masks():
	return 5 if complete() else act()
func complete():
	return step>=BOUTS.size()
func bout():
	return BOUTS[step]
func boss():
	return bout()[1]==BOSSES[act()]
func unlocked():
	var options=range(mini(4,masks())+1)
	if step>=2: options.append(5)
	if step>=5: options.append(6)
	if step>=12: options.append(7)
	return options
func win():
	step+=1
	if complete() and !dealt: daylight=true
	choice=0
	if step in [4,7,10,13]: arm=masks()
	save()
func choose(accept):
	choice=1 if accept else -1
	dealt=dealt or accept
	save()
func save():
	var cfg=ConfigFile.new()
	for k in ["step","page","dealt","choice","arm"]:
		cfg.set_value("story",k,get(k))
	cfg.set_value("story","daylight",daylight)
	cfg.save(save_path)
func restore():
	var cfg=ConfigFile.new()
	if cfg.load(save_path)==OK:
		for k in ["step","page","dealt","choice","arm"]:
			set(k,cfg.get_value("story",k,get(k)))
		# Completed saves from before the daylight unlock.
		daylight=cfg.get_value("story","daylight",complete() and !dealt)
func restart(reset_unlocks=false):
	if reset_unlocks: daylight=false
	step=0
	page=0
	arm=0
	choice=0
	dealt=false
	save()
func prepare(game):
	var enemy=game.b
	var round_index=game.wins[0]+game.wins[1]
	var style=bout()[2]
	var title=bout()[1]
	var power=1.0
	var chip=0
	var tint=""
	phase=0
	if boss():
		phase=act()+1
		match act():
			1:
				chip=4
				tint="ff123d"
			2:
				style=["kinissa","keththa","lansa"][round_index]
				power=[1.,1.35,1.][round_index]
				title=["Trickster","Bruiser","Spear"][round_index]
			3:
				power=1.28
			4:
				if game.wins[0]>0:
					phase=6
					tint="ff7400"
					power=1.4
					title="Solar Fire"
	enemy.equip(style)
	enemy.set_devil(boss())
	enemy.weapon=enemy.weapon.duplicate()
	enemy.weapon.weapon_name=title
	if tint!="": enemy.weapon.trail_color=Color(tint)
	enemy.power=power*(1.2 if choice==1 else 1.)
	enemy.chip=chip
	game.a.equip(ARMS[arm])
	game.a.attune(choice==1)
	game.a.power=1.3 if choice==1 else 1.
	game.ai.style=phase
	if phase==3: game.ai.style=[1,4,0][round_index]