extends RefCounted

const CardDB = preload("res://scripts/core/card_db.gd")


static func validate_heroes(heroes: Array) -> Array:
	var issues := []
	if heroes.size() != 2:
		return ["Для DarkLands нужны ровно два героя."]
	for i in heroes.size():
		if not heroes[i] is String or not CardDB.valid_loadout(heroes[i]):
			issues.append("Герой %d: недействительная колода или карта героя." % (i + 1))
		elif CardDB.hero_deck_error(heroes[i]) != "":
			issues.append(CardDB.hero_deck_error(heroes[i]))
	return issues
