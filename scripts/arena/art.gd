extends Node2D
var index:int
var left=-400
var right=1700
var top=-100
var bottom=850
func fit_bounds(view:Vector2):
	# Keep enough scenery beyond the camera for parallax and impact shake.
	var x=ceili(maxf(0,view.x*.5-440)/200)*200
	var y=ceili(maxf(0,view.y*.5-300)/100)*100
	if left==-x and top==-y: return
	left=-x
	right=1300+x
	top=-y
	bottom=750+y
	queue_redraw()
var r=RandomNumberGenerator.new()
func rr(a,b):
	return r.randf_range(a,b)
func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)
func poly(coords,c):
	var pts=PackedVector2Array()
	for j in range(0,coords.size(),2):
		pts.append(Vector2(coords[j],coords[j+1]))
	draw_colored_polygon(pts,c)
func line(x,y,u,v,c,w=1):
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)
func glow(x,y,s,c):
	for i in range(76,0,-1):
		draw_circle(Vector2(x,y),s*i/76.0,Color(c,0.014))
func tower(x,y,s,c):
	rect(x-36*s,y,72*s,380,c)
	line(x,y-106*s,x,y,c,3*s)
	for i in 6:
		draw_circle(Vector2(x,y-(95-i*7)*s),s*(i+2)*0.72,c)
	for i in 5:
		var w=(65+i*10)*s
		var h=y+i*39*s
		poly([x-w,h-10*s,x-w*.68,h-6*s,x-w*.35,h-15*s,x,h-(55 if i==0 else 34)*s,x+w*.35,h-15*s,x+w*.68,h-6*s,x+w,h-10*s,x+w*.82,h+4*s,x+w*.46,h+9*s,x-w*.46,h+9*s,x-w*.82,h+4*s],c)
		for k in range(-4,5):
			if rr(0,1)>.36:
				rect(x+(k*7-2)*s,h+10*s,4*s,8*s,Color("ffcb77"))
func ridge(base,amp,c,trees):
	var prev=base
	var shift=rr(0,6)
	for x in range(left,right,5):
		var y=base+amp*(sin(x*.012+shift)+.45*cos(x*.025)+.22*sin(x*.041))+rr(-4,4)
		poly([x-5,prev,x,y,x,640,x-5,640],c)
		if trees:
			var h=rr(5,43)
			poly([x-8,y+6,x,y-h,x+6,y+6],c)
			for j in 3:
				draw_circle(Vector2(x+rr(-9,9),y-rr(0,h*.88)),rr(2,9),c)
		prev=y
func branch(p:Vector2,a:float,l:float,n:int,c:Color):
	var q=p+Vector2.from_angle(a)*l
	draw_line(p,q,c,n*n*.93,true)
	if n>1:
		branch(q,a+rr(-.55,.12),l*.78,n-1,c)
		branch(q,a+rr(.14,.82),l*.69,n-1,c)
	else:
		var highlight=Color("a095c0") if place_id in [-1,0,1,4] else Color("df9262")
		for i in 42:
			var t=q+Vector2(rr(-44,44),rr(-14,14))
			var tip=Vector2.from_angle(rr(-.78,.44))*rr(9,27)
			var across=tip.orthogonal()*rr(.15,.36)
			var tone=c.lerp(highlight,rr(.03,.31) if i>32 else rr(.0,.08))
			draw_colored_polygon([t-tip,t+across,t+tip,t-across*.58],tone)
func lantern(x,y,s):
	var ink=Color("291424")
	line(x,-60,x,y,ink,3)
	glow(x,y,153*s,Color("ff862c"))
	for i in 11:
		var w=(22-abs(5-i)*1.4)*s
		rect(x-w,y+(i-5)*6*s,2*w,5.8*s,Color("ff6734").lerp(Color("fff2a4"),1-abs(5-i)*.18))
	for i in [-1,1]:
		rect(x-15*s,y+i*35*s,30*s,7*s,ink)
	glow(x,y,40*s,Color("ffb846"))
	for d in [-1,1]:
		line(x+d*10*s,y-32*s,x+d*13*s,y+29*s,Color("be4d244f"),1.5)
	line(x,y+39*s,x,y+78*s,Color("a42d19"),5*s)
var eclipse=false
var place_id=-1
func _draw():
	if place_id>=0:
		island(place_id)
		return
	r.seed=4711
	if index==0:
		rect(left,top,right-left,100-top,Color("24223e"))
		var colors=[Color("24223e"),Color("46416c"),Color("827bb0"),Color("bdb2d4"),Color("e7cad3"),Color("886b94")]
		for j in 5:
			for i in 130:
				rect(left,j*130+i-30,right-left,1.1,colors[j].lerp(colors[j+1],i/130.0))
		glow(667,328,367,Color("baccff"))
		draw_circle(Vector2(667,328),134,Color("f3f5ff"),true,-1,true)
		for j in 52:
			var x=rr(-300,1500)
			var y=rr(10,445)
			var c=Color("dfdefd",rr(.02,.13))
			for i in 14:
				var u=x+rr(-120,120)
				var v=y+rr(-13,13)
				poly([u-rr(30,165),v,u+14,v-rr(1,9),u+rr(60,180),v+2,u,v+2],c)
		ridge(395,61,Color("968cb4"),false)
		ridge(442,43,Color("7c739e"),false)
		tower(1053,229,1.12,Color("635985"))
		tower(154,343,.68,Color("69628b"))
		ridge(472,31,Color("55517b"),true)
		for i in 12:
			var x=rr(370,880)
			var y=rr(154,255)
			var w=rr(4,11)
			poly([x-w,y-3,x-3,y-2,x,y,x+w,y-5,x+3,y,x,y+3],Color("383255"))
	elif index==1:
		ridge(525,36,Color("3e3b60"),true)
		var ink=Color("282542")
		for x in range(left,right,88):
			rect(x,492,12,98,ink)
			rect(x-3,489,18,7,ink)
			draw_circle(Vector2(x+6,485),7,ink)
			rect(x,510,90,9,ink)
			rect(x,554,90,6,ink)
		for side in [-1,1]:
			var x=640+side*623
			rect(x-17,410,34,180,ink)
			branch(Vector2(x,418),-1.57-side*.38,145,6,ink)
			branch(Vector2(x,320),-1.57-side*.91,104,5,ink)
	else:
		var ink=Color("160f1d")
		rect(left,top,100-left,585-top,Color("332039"))
		rect(1180,top,right-1180,585-top,Color("332039"))
		for x in [left,1180]:
			var width=100-left if x==left else right-1180
			for k in ceili(width/30.):
				rect(x+30*k,-60,5,650,ink)
			for k in 16:
				rect(x,k*39,width,6,ink)
		for x in [82,1198]:
			rect(x-27,-50,54,650,ink)
			rect(x+(-26 if x>640 else 23),-50,3,650,Color("8f3930"))
			rect(x-35,531,70,60,ink)
			rect(x-34,540,68,3,Color("85352b"))
		rect(left,top,right-left,37-top,ink)
		for x in range(0,1300,49):
			rect(x,36,26,13,ink)
		for x in [162,1118]:
			lantern(x,197,.95)
		rect(left,585,right-left,bottom-585,ink)
		floor_extension(ink)
		for i in 145:
			var c=Color("504466").lerp(ink,minf(i/120.0,1))
			rect(left,585+i,right-left,1,c)
			var w=rr(48,286)
			rect(660-w+rr(-52,52),585+i,w*2,1,Color("d1c8fc",rr(.01,.34)*(1-i/146.0)))
		for i in 550:
			rect(rr(-300,1500),rr(586,720),rr(3,145),rr(.5,2),Color(ink,.32))
		for i in range(-ceili((right-left)/200.),ceili((right-left)/200.)+1):
			line(640+i*100,585,640+i*(100+.56*(bottom-585)),bottom,ink,2)
		for y in [586,602,631,674,719]:
			rect(left,y,right-left,3,ink)
		for i in 45:
			var x=rr(0,1280)
			var y=rr(590,710)
			line(x,y,x+rr(3,12),y+rr(-3,3),Color("a391ae",.54),1.5)
func mask_art(x,y,i):
	var c=Color(["21959b","bf3631","bd7bc8","83553f","df7d24"][i%5])
	draw_circle(Vector2(x,y),28,Color("140f20"))
	draw_circle(Vector2(x,y),24,c)
	for d in [-1,1]:
		poly([x+d*9,y-19,x+d*29,y-37,x+d*22,y-7],c)
		draw_circle(Vector2(x+d*11,y-4),8,Color("ffda74"))
		draw_circle(Vector2(x+d*11,y-4),4,Color.BLACK)
		if d==-1: rect(x-14,y+8,28,9,Color("2b1224"))
		poly([x+d*13,y+10,x+d*8,y+10,x+d*9,y+23],Color("fff3bc"))
func lamp(x,y):
	var metal=Color("af6934")
	line(x,y,x,y+99,metal,6)
	poly([x-28,y,x+28,y,x+9,y+13,x-9,y+13],metal)
	glow(x,y-14,91,Color("ff8626"))
	poly([x-10,y-2,x-12,y-15,x+5,y-41,x+4,y-26,x+11,y-12,x+8,y-2],Color("ff9b42"))
	poly([x-6,y-3,x+1,y-26,x+6,y-3],Color("fff5cd"))
	line(x-25,y,x+25,y,Color("ffc179"),2)
	for k in 9:
		draw_circle(Vector2(x+rr(-16,16),y-rr(38,79)),rr(.4,1.6),Color("ffca75"))
func island(id):
	r.seed=123+id
	var ink=Color("110f21")
	var mid=Color(["555381","2f5974","a23829","60344e","553e64","873534","ca552f"][id])
	var sky=Color(["cacedf","c3edf7","ffad50","e89461","cfa3af","ee8955","ffdf83"][id])
	if index==0:
		for y in range(top,620):
			var t=clampf(y/510.,0,1)
			rect(left,y,right-left,1.1,ink.lerp(mid,t*2) if t<.5 else mid.lerp(sky,t*2-1))
		var x=478 if id==5 else 668
		glow(x,265,268,sky)
		draw_circle(Vector2(x,265),112,Color("ff5034") if id==4 else sky)
		draw_circle(Vector2(x,265),104,Color("fff5cf") if id==6 else Color("edf4ff"))
		if id==6 and eclipse: draw_circle(Vector2(x+24,235),93,ink)
		if id==5:
			glow(861,247,227,Color("ff7126"))
			draw_circle(Vector2(861,247),109,Color("ff8b22"))
			draw_circle(Vector2(861,247),94,ink)
			for k in 27:
				var p=Vector2.from_angle(k*.233)
				draw_line(Vector2(861,247)+p*91,Vector2(861,247)+p*rr(104,138),ink,9,true)
			for d in [-1,1]:
				for j in range(-32,33):
					draw_arc(Vector2(861+12*j,247+d*8*j),10,0,TAU,12,ink,4,true)
		ridge(445,49,mid.lerp(sky,.42),false)
		if id==0:
			tower(282,310,.89,mid.lerp(sky,.2))
			tower(1070,335,.65,mid.lerp(sky,.23))
		ridge(489,41,mid,true)
		for j in 80:
			rect(rr(-220,1270),rr(175,535),rr(48,382),rr(1,5),Color(sky,.075))
	elif index==1:
		if id==1:
			rect(left,467,right-left,130,mid)
			for j in 330:
				rect(rr(-140,1360),rr(471,585),rr(4,96),rr(1,3),Color(sky,.43))
			for x in [74,246,945,1140]:
				rect(x-64,395,128,79,ink)
				poly([x-95,397,x,329,x+95,397],ink)
				rect(x-39,417,32,39,sky)
				lamp(x+53,416)
		elif id==4:
			for x in range(-100,1500,82):
				var y=rr(423,537)
				rect(x,y,55,180,ink)
				draw_circle(Vector2(x+27,y),27,ink)
				rect(x+24,y,5,37,mid)
			for j in 55: rect(rr(-240,1200),rr(418,572),rr(154,504),rr(4,17),Color(sky,.052))
		else:
			for x in [122,1158]:
				rect(x-31,10,62,587,ink)
				rect(x-34,128,68,12,mid)
				lamp(x+(-65 if x>640 else 65),409)
			rect(left,top,right-left,100-top,ink)
			if id==2:
				for x in range(150,1161,18):
					var y=111+sin((x-150)*.0063)*56
					line(x,75,x+13,y+rr(44,90),Color("8d8135"),12)
				for x in [274,1006]:
					draw_circle(Vector2(x,473),72,ink)
					draw_circle(Vector2(x,473),61,Color("c17b47"))
					for k in 16:
						draw_circle(Vector2(x,473)+Vector2.from_angle(k*TAU/16)*53,4,ink)
			if id==3:
				for j in 18:
					var x=88+(j%9)*138
					var y=163+84*(j/9)
					line(x,95,x,y,ink,3)
					mask_art(x,y,j)
			if id==0:
				rect(632,129,411,59,ink)
				for j in 5:
					var x=678+j*79
					line(x,144,x,174,Color("e4b05c"),3)
					draw_circle(Vector2(x,174),5,Color("e4b05c"))
					if j<GameManager.story.masks(): mask_art(x,157,j)
		for x in [0,1280]:
			branch(Vector2(x,400),-1.5,127,6,ink)
			var d=1 if x==0 else -1
			poly([x-18,397,x+18,397,x+24+d*7,554,x+54,586,x-53,586,x-21+d*7,550],ink)
	else:
		rect(left,585,right-left,bottom-585,ink)
		floor_extension(ink)
		for i in 131:
			rect(left,585+i,right-left,1,mid.lerp(ink,i/130.))
			rect(rr(314,684),585+i,rr(80,362),1,Color(sky,.13))
		for j in 510: rect(rr(-210,1420),rr(586,720),rr(4,140),2,Color(ink,.42))
		for y in [586,614,658,714]: rect(left,y,right-left,3,ink)
		if id==0:
			lamp(236,487)
			lamp(1010,487)
func floor_extension(ink):
	if bottom<=850: return
	for y in range(720,bottom,54):
		rect(left,y,right-left,3,ink.lightened(.035))
		for i in 60:
			rect(rr(left,right),y+rr(2,52),rr(25,170),1,ink.lightened(.022))