extends "res://scripts/ui/ink_page.gd"
func open(game):
	modal("Victory" if game.wins[0]==2 else "Defeat")
	label("YOU                  RIVAL",450,184,380,16,GOLD,true)
	label("%d     —     %d"%game.wins,450,214,380,39,MILK,true,true)
	label("Best combo     %d     •     Damage     %d"%[game.a.best,game.a.damage],430,298,420,19,MILK,true)
	button("Rematch",371,func(): GameManager.go("match"),true)
	if !GameManager.story.active: button("Armoury",439,armory)
	button("Dojo Home",507,func(): GameManager.go("dojo_home"))
func armory():
	GameManager.armory=true
	GameManager.go("dojo_home")
func story_win(cleared,chapter):
	GameManager.narrate("%02d"%(18+chapter) if cleared else "22")
	var story=GameManager.story
	modal("Mask sealed" if cleared else "Victory")
	var message=story.AFTER[chapter] if cleared else "The deal is broken. Another islander wakes from the nightmare."
	var reward={2:"Lansa",5:"Dual Pandam",12:"Keththa"}.get(story.step,"")
	if reward!="": label("Unlocked   •   "+reward,421,389,438,18,GOLD,true)
	var body=label(message,461,201,360,19)
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	body.size=Vector2(360,175)
	if cleared: label("Unlocked   •   "+story.NAMES[story.arm],421,389,438,18,GOLD,true)
	button("Continue",459,continue_story,true)
	button("Moonlit Shrine",526,func(): GameManager.go("dojo_home"))
func continue_story():
	GameManager.story.returning=true
	GameManager.go("dojo_home")