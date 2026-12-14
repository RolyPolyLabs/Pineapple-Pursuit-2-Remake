extends Screen
## Online top 10 for each mode, as a table. Arrows switch modes.
## Players can change their name in NameBox (Enter or the Save button).

## [name shown, board ID]
const BOARDS := [
	["classic", "classic"],
	["defend", "defend"],
	["last stand", "last-stand"],
	["chaos", "chaos"],
]

## Look of normal rows, and of the player's own row.
@export var row_style: LabelSettings
@export var me_style: LabelSettings
## Background and divider lines for each cell. Alt is used on every other row.
@export var cell_box: StyleBoxFlat
@export var cell_box_alt: StyleBoxFlat

var _index := 0

@onready var table: GridContainer = $Table
@onready var status: Label = $Status
@onready var name_box: LineEdit = $NameBox


func _ready() -> void:
	CheddaBoards.scoreboard_loaded.connect(_on_scoreboard_loaded)
	# Display names: shown on boards, don't have to be unique (no "_1" added).
	CheddaBoards.display_name_changed.connect(_on_name_changed)
	CheddaBoards.display_name_error.connect(_on_name_error)
	# Your name arrives a moment after the game starts; fill the box when it does.
	CheddaBoards.profile_loaded.connect(_on_profile_loaded)


func _on_open() -> void:
	name_box.text = CheddaBoards.get_shown_name() if main.online else ""
	name_box.editable = main.online
	_load()


# --- Loading the board ---------------------------------------------------------

func _load() -> void:
	$ModeName.text = BOARDS[_index][0]
	if not main.online:
		_show_status("offline")
		return
	_show_status("loading...")
	CheddaBoards.get_scoreboard(BOARDS[_index][1], 10)


func _on_scoreboard_loaded(board_id, _config, entries) -> void:
	# Ignore answers for a board we're no longer looking at.
	if not visible or board_id != BOARDS[_index][1]:
		return
	if entries.is_empty():
		_show_status("no scores yet")
		return
	_clear_table()
	status.hide()
	var me := CheddaBoards.get_shown_name()
	for e in entries:
		# Numbers from the internet arrive as floats, so turn them into ints.
		var rank := int(e.rank)
		var score := int(e.score)
		var player_name := CheddaBoards.get_entry_name(e)
		var style := me_style if player_name == me else row_style
		var box := cell_box_alt if rank % 2 == 0 and cell_box_alt else cell_box
		_add_cell("%d." % rank, style, box, HORIZONTAL_ALIGNMENT_RIGHT)
		_add_cell(player_name, style, box, HORIZONTAL_ALIGNMENT_LEFT, true)
		_add_cell(str(score), style, box, HORIZONTAL_ALIGNMENT_RIGHT)


# --- Table helpers -------------------------------------------------------------

func _add_cell(text: String, style: LabelSettings, box: StyleBoxFlat,
		align: HorizontalAlignment, wide := false) -> void:
	var label := Label.new()
	label.text = text
	label.label_settings = style
	label.horizontal_alignment = align
	if box:
		label.add_theme_stylebox_override("normal", box)
	if wide:
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	table.add_child(label)


func _clear_table() -> void:
	for child in table.get_children():
		child.queue_free()


func _show_status(text: String) -> void:
	_clear_table()
	status.text = text
	status.show()


# --- Changing your name ----------------------------------------------------------

func _on_name_box_text_submitted(_text := "") -> void:
	var new_name := name_box.text.strip_edges()
	if not main.online or new_name.is_empty():
		return
	name_box.release_focus()
	CheddaBoards.set_display_name(new_name)


func _on_save_pressed() -> void:
	_on_name_box_text_submitted()


func _on_name_changed(new_name) -> void:
	print("Name saved: ", new_name)
	name_box.text = new_name
	_load()


func _on_name_error(reason) -> void:
	print("Name failed: ", reason)
	_show_status("name error: %s" % reason)


func _on_profile_loaded(_nickname, _score, _streak, _achievements, _play_count) -> void:
	# Don't overwrite what the player is typing.
	if visible and not name_box.has_focus():
		name_box.text = CheddaBoards.get_shown_name()


# --- Buttons -----------------------------------------------------------------------

func _on_left_pressed() -> void:
	_index = wrapi(_index - 1, 0, BOARDS.size())
	_load()


func _on_right_pressed() -> void:
	_index = wrapi(_index + 1, 0, BOARDS.size())
	_load()


func _on_back_pressed() -> void:
	main.go_to("Title")
