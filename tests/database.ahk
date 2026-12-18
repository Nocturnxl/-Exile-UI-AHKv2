#Requires AutoHotkey v2.0.34 64-bit
#SingleInstance Off
#NoTrayIcon
; Only load the data modules. Their UI-only functions reference other parts
; of the application, which this offline test deliberately does not start.
#Warn VarUnset, Off
#Include ..\data\V2Objects.ahk
#Include ..\data\V2Strings.ahk
#Include ..\data\V2Commands.ahk
#Include ..\data\JSON.ahk
#Include ..\modules\_functions.ahk
#Include ..\modules\languages.ahk
#Include ..\modules\map-info.ahk
#Include ..\modules\leveling tracker.ahk
#Include ..\modules\client log.ahk
#Include ..\modules\item-checker.ahk
#Include ..\modules\anoints.ahk

ExpectData(condition, message) {
	if !condition
		throw Error(message)
}

TestEdition(version) {
	global vars, settings, db
	vars := V1Map("poe_version", version, "anoints", V1Map(), "log", V1Map("level", 20, "arealevel", 20))
	settings := V1Map("general", V1Map("lang", "english", "lang_client", "english", "dev", 0))
	db := V1Map()
	vars.lang := Lang_Load("english\UI.txt")
	for k, entries in Lang_Load("english\client.txt")
		vars.lang[k] := entries
	ExpectData(Lang_Trans("system_font") = "Fontin SmallCaps", "English UI")
	ExpectData(Lang_Trans("quest_fallen") = "fallen from grace", "Client strings")
	ExpectData(Lang_Trans("global_timeunits", 4) = "hours", "Language token splitting")
	character := Log_CharacterInfo("2026/12/17 13:59:30 [INFO Client 9999] : Enigma (Witch) is now level 20", true)
	ExpectData(character.1 == 20 && character.2 = "witch" && character.3 == "Enigma", "Character log parser")

	DB_Load("leveltracker")
	TestGuide(version)
	id := version ? "g1_1" : "1_1_1", title := version ? "the riverbank" : "Twilight Strand"
	ExpectData(db.leveltracker.areaIDs[id].name = title, "First area name")
	ExpectData(db.leveltracker.arealvls[id] == 1, "First area level")
	ExpectData(db.leveltracker.areas.Count() >= (version ? 6 : 10), "Act data")
	if version
		ExpectData(db.leveltracker.gems.skill.HasKey("acidic concoction"), "PoE 2 skill lookup")
	else
		ExpectData(db.leveltracker.gems.absolution.quests.HasKey("fallen from grace"), "PoE 1 quest index")
	ExpectData(Leveltracker_Experience(20, 0, "act-tracker") == "100%", "XP at character level")
	ExpectData(Leveltracker_Experience(45, 0, "act-tracker") != "100%", "XP penalty")

	DB_Load("mapinfo")
	ExpectData(db.mapinfo.mods.Count() > 20 && db.mapinfo["mod types"].Count(), "Map modifier index")
	Mapinfo_Lineparse("Monsters have 33% increased Attack Speed", &label, &amount)
	ExpectData(label = "Monsters have increased Attack Speed" && amount == "33", "Map modifier parsing")
	DB_Load("anoints")
	ExpectData(vars.anoints.timestamp && !db.anoints.HasKey("_timestamp"), "Anoint metadata")
	settings.anoints := V1Map("reforge", true)
	vars.anoints.stock := V1Array(3, 2, 0), reforges := 0
	ExpectData(Anoints_Check("2, 2, 2", &reforges) && reforges == 1, "Reforge feasibility")
	ExpectData(vars.anoints.stock.1 == 3 && vars.anoints.stock.2 == 2, "Anoint check leaves inventory untouched")
	if version {
		DB_Load("maps")
		ExpectData(db.maps.Count() && !db.maps.HasKey("_translation_notes"), "PoE 2 map data")
		ExpectData(Log_Get("MapAlpineRidge", "areaname") = "alpine ridge (tower)", "Map log translation")
		ExpectData(db.anoints.HasKey("A Debt to Darkness"), "PoE 2 anoint lookup")
	} else {
		ExpectData(db.anoints.oils.1 = "clear" && db.anoints.amulets.HasKey("Acrimony"), "PoE 1 oil recipe")
		DB_Load("TLDR")
		ExpectData(db.altar_dictionary.Count() && db.vaalareas_dictionary.Count(), "PoE 1 dictionary building")
	}
	for tableName in ["item_mods", "item_bases", "item_drops", "relics"] {
		DB_Load(tableName)
		ExpectData(db[tableName].Count() > 1, tableName)
	}
	ExpectData(db.item_drops.HasKey("Abyssus"), "Unique item search")
}

TestGuide(version) {
	global vars, settings
	guide := JSON.Load(LLK_FileRead("data\english\[leveltracker] default guide" version ".json", 1))
	contents := "[progress]`r`npages=3`r`n[guide]`r`n"
	For act, pages in guide
		contents .= "act" act '="' JSON.Dump(pages) '"`r`n'
	vars.leveltracker := V1Map()
	settings.leveltracker := V1Map("profile", 1, "guide1", V1Map("info", V1Map("leaguestart", 1, "bandit", "none")))
	root := A_Temp "\ExileUI-Guide-" DllCall("GetCurrentProcessId") "-" A_TickCount
	folder := root "\ini" version, path := folder "\leveling guide1.ini", old := A_WorkingDir
	if FileExist(root)
		throw Error("Unexpected fixture path collision")
	DirCreate(folder)
	try {
		FileAppend(contents, path, "UTF-16")
		SetWorkingDir(root)
		Leveltracker_Load()
		parsed := vars.leveltracker.guide
		ExpectData(LLK_HasVal(parsed.import.1, version ? "kill the_bloated_miller" : "kill hillock"), "Starting objective")
		ExpectData(parsed.progress == 3 && parsed.import.Count() > 50, "Guide load and progress")
	} finally {
		SetWorkingDir(old)
		if FileExist(path)
			FileDelete(path)
		DirDelete(folder)
		DirDelete(root)
	}
}

TestUtilities() {
	ExpectData(Leveltracker_PobRemoveTags("^1Absolution") == "Absolution", "PoB color index")
	ExpectData(Leveltracker_PobRemoveTags("^xFFAA12Absolution") == "Absolution", "PoB RGB color")
	ExpectData(Leveltracker_PobRemoveTags("A&#39;B&amp;C") == "ABC", "PoB entities")
	modifier := "+75(70-79) to maximum Life"
	ExpectData(Iteminfo_ModRangeRemove(modifier) == "+75 to maximum Life", "Item range stripping")
	roll := Iteminfo_ModRollCheck(modifier)
	ExpectData(roll.1 == 70 && roll.2 == 75 && roll.3 == 79, "Item rolls")
	ExpectData(LLK_TimeSince("20261217010000", "20261217030000") == "2 hours", "Hour boundary")
	ExpectData(FormatSeconds(90061) == "01:01:01:01", "Day boundary")
	ExpectData(LLK_StringRemove("A + B", " ,+") == "AB", "Character removal")
	ExpectData(LLK_TrimDecimals("123.4500") == "123.45", "Decimal trimming")
	ExpectData(LLK_ArrayDump(LLK_ArraySort(V1Array(3, 1, 2, 2)), ",") == "1,2,3", "Numeric key sort")
}

try {
	SetWorkingDir(A_ScriptDir "\..")
	TestEdition("")
	TestEdition(" 2")
	TestUtilities()
	FileAppend("PoE 1 and PoE 2 database, leveling, map and utility checks passed`n", "*")
	ExitApp(0)
} catch Error as dbFailure {
	FileAppend(dbFailure.Message " " dbFailure.Extra " at " dbFailure.File ":" dbFailure.Line "`n" dbFailure.Stack "`n", "**")
	ExitApp(1)
}
