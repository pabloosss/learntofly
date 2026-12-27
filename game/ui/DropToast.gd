extends Control

const UI=preload("res://ui/FarmUI.gd")
const Loot=preload("res://progression/Loot.gd")
const Art=preload("res://ui/TreasureArt.gd")

func show_drop(u,id:String,total:int):
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	z_index=46
	size=Vector2(374,99)
	var r=Loot.info(id)
	var rim=Color(Art.TRIM[r.set_id])
	var base=UI.panel(self,Rect2(0,0,374,99),UI.INK,17,4,4)
	base.add_theme_stylebox_override("panel",UI.plate(Color("#30203a"),17,4,3,rim))
	var badge=Art.icon(u,self,id,Rect2(6,5,109,88))
	badge.pivot_offset=badge.size*.5
	UI.label(u,self,r.name,Rect2(123,6,239,45),30,UI.LIGHT,"marker","left")
	UI.label(u,self,"Za czas gry   •   Dziś %d / 5"%total,Rect2(123,48,236,36),23,UI.HONEY,"body","left")
	for i in 5:UI.panel(self,Rect2(124+45*i,82,39,5),UI.HONEY if i<total else Color("#675574"),2,0,0)
	position=Vector2(-28,114)
	u.sound("buy")
	var tween=create_tween()
	if u.s.motion:
		position.x=-460
		badge.rotation=-.25
		tween.tween_property(self,"position:x",-28.,.34).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
		tween.parallel().tween_property(badge,"rotation",.0,.6).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	tween.tween_interval(3.)
	if u.s.motion:tween.tween_property(self,"modulate:a",0.,.26)
	tween.tween_callback(queue_free)
