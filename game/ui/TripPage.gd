extends Control

## Wspólna góra zakładki Wyprawa. Trasa, zadania i tryby leżą obok siebie,
## a po dotarciu do oazy w tym samym rzędzie zmienia się akt.
const UI = preload("res://ui/FarmUI.gd")
var u

func top(game, current: int) -> void:
	u = game
	u.shell.subtabs([["Trasa",u.go.bind("expeditions")],["Zadania",u.go.bind("tasks")],["Tryby lotu",u.go.bind("modes")]],current)

func heading(root, value: String, at: Vector2, width := 500.) -> Label:
	return UI.label(u,root,value,Rect2(at.x,at.y,width,46),33,UI.INK,"marker","left")

func pair(root, box: Rect2, name_text: String, value: String, px := 26) -> void:
	UI.label(u,root,name_text,Rect2(box.position.x,box.position.y,box.size.x*.52,box.size.y),px-1,UI.TEAL,"body","left")
	UI.label(u,root,value,Rect2(box.position.x+box.size.x*.45,box.position.y,box.size.x*.55,box.size.y),px+2,UI.INK,"marker","right")
