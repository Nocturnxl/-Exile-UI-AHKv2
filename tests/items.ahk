#Requires AutoHotkey v2.0.34 64-bit
#SingleInstance Off
#NoTrayIcon
; Exercise the item and filter parsers without registering game hotkeys.
; Unused UI functions reference modules outside this fixture.
#Warn VarUnset, Off
#Warn Unreachable, StdOut
#Include ..\data\V2Objects.ahk
#Include ..\data\V2Strings.ahk
#Include ..\data\V2Commands.ahk
#Include ..\data\JSON.ahk
#Include ..\modules\_functions.ahk
#Include ..\modules\languages.ahk
#Include ..\modules\GUI.ahk
#Include ..\modules\item-checker.ahk
#Include ..\modules\lootfilter.ahk

ExpectItem(condition, description) {
	if !condition
		throw Error(description)
}

TestItemStats(version) {
	global vars
	vars.poe_version := version
	vars.iteminfo := V1Map("UI", V1Map(), "item", V1Map("quality", 0, "class", "bows", "itembase", "Thicket Bow"))
	lines := ["Physical Damage: 10-20", "Elemental Damage: 2-4, 7-9, 3-5", "Chaos Damage: 1-3", "Attacks per Second: 2"]
	if version
		lines[2] := "Fire Damage: 2-4 (fire), 7-9 (cold), 3-5 (lightning)"
	clipText := ""
	for line in lines
		clipText .= line Chr(13) Chr(10)
	vars.iteminfo.clipboard := clipText
	if version
		Iteminfo_Stats2()
	else
		Iteminfo_Stats()
	dps := vars.iteminfo.item.dps
	ExpectItem(dps.phys = 30 && dps.ele = 30 && dps.chaos = 4 && dps.total = 64, "DPS for PoE" version)
}

TestItemDefences() {
	global vars, settings, db
	settings.iteminfo.itembase := 1
	vars.poe_version := ""
	DB_Load("item_bases")
	vars.iteminfo.item := V1Map("class", "gloves", "itembase", "Iron Gauntlets", "quality", 0)
	vars.iteminfo.clipboard := "Armour: 9" Chr(10) "Requirements:" Chr(10) "Item Level: 4"
	Iteminfo_Stats()
	ExpectItem(vars.iteminfo.item.base_percent = 100, "PoE 1 perfect base roll")
	vars.poe_version := " 2"
	DB_Load("item_bases")
	vars.iteminfo.item := V1Map("class", "gloves", "itembase", "Ancient Mitts")
	vars.iteminfo.clipboard := "Armour: 100" Chr(10) "Item Level: 70"
	Iteminfo_Stats2()
	ExpectItem(vars.iteminfo.item.defenses.armour.1 = 120, "PoE 2 armour at 20% quality")
}

TestItemMods() {
	global vars
	vars.poe_version := ""
	ExpectItem(Iteminfo_ModgroupCheck("Infamous") = "infamous", "Named affix group")
	ExpectItem(Iteminfo_ModgroupCheck("of the Elder") = "elder", "Influenced modifier")
	roll := Iteminfo_ModRollCheck("+37(32-40) to maximum Mana")
	ExpectItem(roll.1 = 32 && roll.2 = 37 && roll.3 = 40, "Minimum, current and maximum rolls")
	summary := Iteminfo_Compare("+20 to maximum life" Chr(10) "+10 to maximum life" Chr(10) "+35% to fire resistance")
	ExpectItem(InStr(summary, "to_maximum_life=30") && InStr(summary, "to_fire_resistance=35"), "Aggregated modifiers")
}

TestItemFilters() {
	global vars
	bow := V1Map("class", "Bows", "itembase", "Thicket Bow")
	vars.lootfilter := V1Map("search", V1Map(0, 1, 1, V1Map("item", bow)))
	hit := Lootfilter_Match(V1Map("lines", V1Array(V1Map("BaseType ==", '"Thicket Bow"'))))
	ExpectItem(hit.matches.HasKey("Thicket Bow"), "Filter exact base")
	miss := Lootfilter_Match(V1Map("lines", V1Array(V1Map("BaseType ==", '"Short Bow"'))))
	ExpectItem(!miss, "Filter nonmatching base")
	byClass := Lootfilter_Match(V1Map("lines", V1Array(V1Map("Class ==", '"Bows"'))))
	ExpectItem(byClass.matches.HasKey("Thicket Bow"), "Filter class")
}

try {
	SetWorkingDir(A_ScriptDir "\..")
	vars := V1Map("lang", Lang_Load("english\client.txt"))
	settings := V1Map("iteminfo", V1Map("itembase", 0), "general", V1Map("lang_client", "english"))
	db := V1Map("item_bases", V1Map())
	TestItemStats("")
	TestItemStats(" 2")
	TestItemDefences()
	TestItemMods()
	TestItemFilters()
	FileAppend("Weapon DPS, modifiers and loot filter checks passed" Chr(10), "*")
	ExitApp(0)
} catch Error as itemFailure {
	FileAppend(itemFailure.Message " " itemFailure.Extra Chr(10) itemFailure.Stack Chr(10), "**")
	ExitApp(1)
}
