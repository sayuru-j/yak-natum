extends "res://scripts/ui/ink_page.gd"
func open(game):
	for n in get_children(): n.queue_free()
	modal("Paused")
	button("Resume",217,game.toggle_pause,true)
	button("Restart Match",288,func(): GameManager.go("match"))
	button("Controls",359,func(): controls(open.bind(game)))
	button("Return to Dojo",430,func(): GameManager.go("dojo_home"))
