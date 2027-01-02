extends Control

@onready var objective: RichTextLabel = $objective
@onready var timer: Timer = $Timer

signal finished

var tasks = [
	{"action": "door", "text": "Open the door", "total": 1},
	{"action": "Clean", "text": "Clean the room", "total": 15},
	{"action": "trash", "text": "Take out the trash", "total": 1},
]
var index = 0
var counter = 0
var all_done := false

func _ready() -> void:
	timer.one_shot = true
	if not timer.timeout.is_connected(_on_timer_timeout):
		timer.timeout.connect(_on_timer_timeout)
		
	display()

func is_in_progress(action):
	return index < tasks.size() and tasks[index]["action"] == action

func to_do(action):
	if not is_in_progress(action):
		return         
	counter += 1
	if counter >= tasks[index]["total"]:
		index += 1     
		counter = 0
		all_done = index >= tasks.size()
		if all_done:
			finished.emit()
	display()
	
func display():
	if index >= tasks.size():
		var last = tasks[-1]
		objective.text = "%s (%d/%d)" % [last["text"], last["total"], last["total"]]
		timer.start()
		return
	var t = tasks[index]
	objective.text = "%s (%d/%d)" % [t["text"], counter, t["total"]]
	
func set_tasks(new_tasks):
	timer.stop()    
	tasks = new_tasks
	index = 0
	counter = 0
	all_done = false
	display()
	
func removeDisplay():
	objective.text = ""

func _on_timer_timeout() -> void:
	removeDisplay()
