extends Resource
class_name DiceRollShortcut

enum ShortcutType {
	NUMBER_1,
	NUMBER_2,
	NUMBER_3,
	NUMBER_4,
	NUMBER_5,
}

static var type_label: Dictionary[ShortcutType, String] = {
	ShortcutType.NUMBER_1: "1",
	ShortcutType.NUMBER_2: "2",
	ShortcutType.NUMBER_3: "3",
	ShortcutType.NUMBER_4: "4",
	ShortcutType.NUMBER_5: "5",
}

static var number_type: Dictionary[int, ShortcutType] = {
	1: ShortcutType.NUMBER_1,
	2: ShortcutType.NUMBER_2,
	3: ShortcutType.NUMBER_3,
	4: ShortcutType.NUMBER_4,
	5: ShortcutType.NUMBER_5
}

@export var type: ShortcutType = ShortcutType.NUMBER_1
@export var preset_name: String = ""

static func create(_type: ShortcutType, _preset_name: String) -> DiceRollShortcut:
	var result: DiceRollShortcut = DiceRollShortcut.new()
	result.type = _type
	result.preset_name = _preset_name
	return result
