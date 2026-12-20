extends "res://scripts/ui/ink_page.gd"
func open(game):
	for n in get_children(): n.queue_free()
	modal("Paused")
	button("Resume",217,game.toggle_pause,true)
	button("Restart Match",288,func(): GameManager.go("match"))
	button("Controls",359,func(): controls(open.bind(game)))
	button("Yakku Form",430,codex.bind(game))
	button("Return to Dojo",501,func(): GameManager.go("dojo_home"))
func codex(game):
	for n in get_children(): n.queue_free()
	modal("Yakku Form")
	var story=label("When the Dream Devil tricked you into breaking his seal ten years ago, he left a trace of the curse in your mind. A decade under Chani’s Guardian taught you to bend that darkness to your will. For eight seconds, the curse is yours to command.",447,175,386,17)
	story.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	label("Tap the Yakku Form bar while grounded.",440,373,400,17,GOLD,true)
	label("20% faster startup   •   30% more damage",440,414,400,17,MILK,true)
	label("15% more reach   •   +3 chip damage",440,444,400,17,MILK,true)
	label("Standing heavy strikes break guards.",440,474,400,17,MILK,true)
	label("Once per round. Reusable in the dojo.",440,511,400,17,GOLD,true)
	button("Back",568,open.bind(game),true)
