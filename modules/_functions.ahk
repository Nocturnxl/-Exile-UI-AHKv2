Blank(var)
{
	If (var = "")
		Return 1
	Return 0
}

CheckClient()
{
	global vars

	title := path := ""
	clients := EUI_Value(WinGetCount, WinExist("ahk_exe GeForceNOW.exe") ? "ahk_exe GeForceNOW.exe" : "ahk_class POEWindowClass")
	If (clients > 1)
		LLK_Error("Multiple game-clients detected. Tool will exit.")

	If WinExist("ahk_exe GeForceNOW.exe")
		title := EUI_Value(WinGetTitle, "ahk_exe GeForceNOW.exe")
	Else
	{
		path := EUI_Value(EUI_ProcessPath, "ahk_class POEWindowClass")
		title := EUI_Value(WinGetTitle, "ahk_class POEWindowClass")
		path := V1SubStr(path, 1, V1InStr(path, "\",, 0) - 1), path := V1SubStr(path, V1InStr(path, "\",, 0) + 1)
	}

	If V1InStr(title . path, "2") || V1InStr(title . path, "ii")
		Return " 2"
}

DB_Load(database)
{
	global vars, settings, db, json

	lang := lang2 := section := line := key := val := v_tldr := ""
	If (database = "leveltracker")
	{
		lang := settings.general.lang, lang2 := settings.general.lang_client
		If !vars.poe_version
			db.leveltracker := V1Map("areas", Json.Load(LLK_FileRead("data\" (FileExist("data\" lang "\[leveltracker] areas.json") ? lang : "english") "\[leveltracker] areas.json")) , "gems", Json.Load(LLK_FileRead("data\" (FileExist("data\" lang "\[leveltracker] gems.json") ? lang : "english") "\[leveltracker] gems.json")) , "trees", V1Map("supported", V1Array("3_29", "3_30")))
		Else
			db.leveltracker := V1Map("areaIDs", V1Map(), "areas", json.load(LLK_FileRead("data\" (FileExist("data\" lang "\[leveltracker] areas 2.json") ? lang : "english") "\[leveltracker] areas 2.json")) , "trees", V1Map("supported", V1Array("0_4", "0_5")), "gems", Json.Load(LLK_FileRead("data\" (FileExist("data\" lang2 "\[leveltracker] gems 2.json") ? lang2 : "english") "\[leveltracker] gems 2.json")))

		If db.leveltracker.gems.HasKey("renamed")
			db.leveltracker.renamed_gems := LLK_CloneObject(db.leveltracker.gems.renamed), db.leveltracker.gems.Delete("renamed")

		For iAct, aAct in db.leveltracker.areas
			For iArea, oArea in aAct
				If oArea.crafting_recipe
					db.leveltracker.areaIDs[oArea.id] := oArea.map_name ? V1Map("name", oArea.name, "mapname", oArea.map_name, "craft", oArea.crafting_recipe) : V1Map("name", oArea.name, "craft", oArea.crafting_recipe)
				Else db.leveltracker.areaIDs[oArea.id] := oArea.map_name ? V1Map("name", oArea.name, "mapname", oArea.map_name) : V1Map("name", oArea.name)

		If !vars.poe_version
			For gem in db.leveltracker.gems
				If !V1RegExMatch(gem, "i)flask|quest|comment")
					db.leveltracker.gems[gem].quests[Lang_Trans("quest_fallen")] := V1Map("vendor", V1Array())

		db.leveltracker.arealvls := V1Map()
		For iAct, aZones in db.leveltracker.areas
			For iZone, vZone in aZones
				If vZone.lvl
					db.leveltracker.arealvls[vZone.id] := vZone.lvl
	}
	Else If (database = "maps")
		db.maps := Json.Load(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\maps" vars.poe_version ".json") ? settings.general.lang_client : "english") "\maps" vars.poe_version ".json",, "65001")) , db.maps.Delete("_translation_notes")
	Else If (database = "item_mods")
		db.item_mods := Json.Load(LLK_FileRead("data\global\item mods" vars.poe_version ".json"))
	Else If (database = "item_bases")
		db.item_bases := Json.Load(LLK_FileRead("data\global\item bases" vars.poe_version ".json", 1))
	Else If (database = "item_drops")
		db.item_drops := Json.Load(LLK_FileRead("data\global\item drop-tiers" vars.poe_version ".json"))
	Else If (database = "anoints")
	{
		db.anoints := Json.Load(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\anoints" vars.poe_version ".json") ? settings.general.lang_client : "english") "\anoints" vars.poe_version ".json", 1, "65001"))
		If !vars.poe_version
			db.anoints.oils := V1Array("clear", "sepia", "amber", "verd", "teal", "azure", "indi", "violet", "crim", "black", "opal", "silver", "gold", "prism")
		vars.anoints.timestamp := db.anoints._timestamp, db.anoints.Delete("_timestamp")
	}
	Else If (database = "essences")
		db.essences := Json.Load(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\essences.json") ? settings.general.lang_client : "english") "\essences.json",, "65001"))
	Else If (database = "mapinfo")
	{
		db.mapinfo := V1Map("localization", V1Map(), "maps", V1Map(), "mods", V1Map(), "mod types", V1Array(), "expedition areas", V1Array(), "expedition groups", V1Map())
		Loop Parse V1StrReplace(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\map-info" vars.poe_version ".txt") ? settings.general.lang_client : "english") "\map-info" vars.poe_version ".txt", 1), "`t"), "`n", "`r"
		{
			section := (V1SubStr(A_LoopField, 1, 1) = "[") ? LLK_StringRemove(V1SubStr(A_LoopField, 2, V1InStr(A_LoopField, "]") - 2), "# , #") : section
			If !A_LoopField || (V1SubStr(A_LoopField, 1, 1) = ";") || (V1SubStr(A_LoopField, 1, 1) = "[")
			{
				line := ""
				Continue
			}
			line := V1InStr(A_LoopField, ";##") ? V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, ";##") - 1) : A_LoopField
			key := V1InStr(line, "=") ? V1SubStr(line, 1, V1InStr(line, "=") - 1) : "", val := V1InStr(line, "=") ? V1SubStr(line, V1InStr(line, "=") + 1) : ""

			If (section = "Map Names") && V1InStr(line, "=")
				db.mapinfo.localization[key] := val
			Else If LLK_PatternMatch(section, "", V1Array("mod types", "expedition areas"))
				db.mapinfo[section].Push(line)
			Else If (section = "expedition groups")
				db.mapinfo[section][key] := val
			Else If LLK_PatternMatch(key, "", V1Array("type", "text", "ID"))
			{
				If !IsObject(db.mapinfo.mods[section])
					db.mapinfo.mods[section] := V1Map()
				If settings.general.dev && (key = "ID") && db.mapinfo.mods[section].ID
					Gui_MsgBox("map-info warning",, "duplicate: " section,,, "Center")
				db.mapinfo.mods[section][key] := V1StrReplace(val, "&", "&&")
				If settings.general.dev && (key = "type") && (val != "expedition") && !LLK_HasVal(db.mapinfo["mod types"], val)
					Gui_MsgBox("map-info warning",, "invalid mod-type for:`n" section,,, "Center")
			}
		}
	}
	Else If (database = "TLDR")
	{
		v_tldr := Json.Load(LLK_FileRead("data\english\TLDR-tooltips.json"))
		db.altars := v_tldr["eldritch altars"].Clone()
		db.altar_dictionary := V1Array()
		For outer in V1Array("", "")
			For index1, key in V1Array("boss", "minions", "player")
			{
				If (outer = 1)
				{
					If !IsObject(db.altars[key "_check"])
						db.altars[key "_check"] := V1Array()
					For index, v_array in db.altars[key]
						Loop Parse v_array.1, "`n", "`r"
							If !LLK_HasVal(db.altars[key "_check"], A_LoopField)
								db.altars[key "_check"].Push(A_LoopField)
				}
				Else
				{
					For iDB, kDB in db.altars[key "_check"]
						Loop Parse V1StrReplace(kDB, "`n", " "), A_Space
							If !LLK_HasVal(db.altar_dictionary, A_LoopField)
								db.altar_dictionary.Push(A_LoopField)
				}
			}

		db.vaalareas := v_tldr["vaal side areas"].Clone()
		db.vaalareas_dictionary := V1Array()
		For key in db.vaalareas
			Loop Parse key, A_Space
				If !LLK_HasVal(db.vaalareas_dictionary, A_LoopField)
					db.vaalareas_dictionary.Push(A_LoopField)
	}
	Else If (database = "legion")
		db.legion := Json.Load(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\timeless jewels.json") ? settings.general.lang_client : "english") "\timeless jewels.json"))
	Else If (database = "relics")
		db.relics := Json.Load(LLK_FileRead("data\" (FileExist("data\" settings.general.lang_client "\[sanctum] relics" vars.poe_version ".json") ? settings.general.lang_client : "english") "\[sanctum] relics" vars.poe_version ".json"))
}

FormatSeconds(seconds, leading_zeroes := 1) ; Convert the specified number of seconds to hh:mm:ss format.
{
	days := 0, time := 19990101 ; *Midnight* of an arbitrary date.
	While (seconds >= 86400)
		days += 1, seconds -= 86400
	time := DateAdd(time, seconds, "seconds")
	time := EUI_Value(FormatTime, time, "HH:mm:ss")
	If days
		time := (days < 10 ? "0" : "") days ":" time
	While !leading_zeroes && V1InStr("0:", V1SubStr(time, 1, 1)) && (StrLen(time) > 4) ;remove leading 0s and colons
		time := V1SubStr(time, 2)
	return time
}

HTTPtoVar(v_URL, mode := "URL", currency := "") ; taken from the AHK-wiki, adapted to also fetch data from bulk-exchange
{
	global vars, settings, json

	item := v_array := limits_max := limits_current := status := limits := pCurrent := pMax := ""
	If (mode = "exchange")
		item := v_URL, v_URL := "https://www.pathofexile.com/api/trade/exchange/" V1StrReplace(settings.stash.league, " ", "%20"), v_array := V1Array()
	whr := ComObject("WinHttp.WinHttpRequest.5.1")
	whr.Open((mode = "exchange") ? "POST" : "GET", v_URL, true)
	If (mode = "exchange")
		whr.SetRequestHeader("Content-Type", "application/json")
	whr.Send((mode = "exchange") ? "{`"query`":{`"status`":{`"option`":`"onlineleague`"},`"have`":[`"" currency "`"],`"want`":[`"" item "`"]},`"sort`":{`"have`":`"asc`"},`"engine`":`"new`"}" : "")
	; Using 'true' above and the call below allows the script to remain responsive.
	whr.WaitForResponse()

	If (mode = "exchange")
	{
		limits_max := V1Split(whr.GetResponseHeader("X-Rate-Limit-Ip"), ",", A_Space), limits_current := V1Split(whr.GetResponseHeader("X-Rate-Limit-Ip-State"), ",", A_Space)
		status := whr.Status(), limits := V1Map()
		Loop limits_max.Count()
		{
			pCurrent := V1Split(limits_current[A_Index], ":", A_Space), pMax := V1Split(limits_max[A_Index], ":", A_Space)
			limits[pCurrent.2] := V1Array(pCurrent.1, pMax.1, pMax.3)
		}
		v_array.1 := (V1SubStr(whr.ResponseText, 1, 1) . V1SubStr(whr.ResponseText, 0) != "{}") || V1InStr(whr.ResponseText, "`"error`"") ? "" : json.Load(whr.ResponseText)
		v_array.2 := limits, v_array.3 := status, v_array.4 := (status = 429) ? whr.GetResponseHeader("Retry-After") : ""
	}
	Return (mode = "URL" ? Trim(whr.ResponseText, " `r`n`t") : v_array)
}

IniBatchRead(v_file, section := "", encoding := "1200")
{
	key := val := ""
	ini := V1Map(), v_file := Blank(section) ? LLK_FileRead(v_file, 1, encoding) : LLK_IniRead(v_file, section)
	If !Blank(section)
		ini[section] := V1Map()
	If Blank(section) && !V1InStr(v_file, "[") && !V1InStr(v_file, "]") || !Blank(section) && (v_file = " " || v_file = "")
		Return ini

	Loop Parse v_file, "`n", " `r"
	{
		If Blank(A_LoopField)
			Continue
		If (V1SubStr(A_LoopField, 1, 1) = "[")
		{
			section := V1SubStr(A_LoopField, 2, -1), ini[section] := V1Map()
			Continue
		}
		If V1InStr(A_LoopField, "=")
			key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1), val := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1)
		Else key := A_LoopField, val := ""

		val := (V1SubStr(val, 1, 1) = "`"" && V1SubStr(val, 0, 1) = "`"") ? V1SubStr(val, 2, -1) : val

		If section
			ini[section][key] := val
	}
	Return ini
}

LLK_ArrayDump(v_array, separator := " ", filler := "")
{
	v_string := ""
	If !IsObject(v_array)
		Return v_array
	For index, val in v_array
		v_string .= (Blank(v_string) ? "" : separator) . (Blank(val) ? filler : val)
	Return v_string
}

LLK_ArraySort(v_array)
{
	parse := V1Map(), parse2 := V1Array()
	For index, val in v_array
		parse[val] := 1

	For key in parse
		parse2.Push(key)

	Return parse2
}

LLK_CloneObject(v_object)
{
	is_array := new_object := ""
	For key, val in v_object
		If !IsNumber(key)
			is_array := 1

	If is_array
		new_object := V1Array()
	Else new_object := V1Map()

	For key, val in v_object
		If !IsObject(val)
			new_object[key] := val
		Else new_object[key] := LLK_CloneObject(val)
	Return new_object
}

LLK_Error(ErrorMessage, restart := 0)
{
	Gui_MsgBox("error",, ErrorMessage, "nodrag")
	If restart
		Reload()
	ExitApp()
}

LLK_FilePermissionError(issue, folder)
{
	v_array := V1Array("The tool couldn't " issue " a file/folder: " folder , "There seeem to be write-permission issues in the current folder location." , "Try moving the tool to a different location or running it as administrator." , "The tool will now close.")
	Gui_MsgBox("file permission",, v_array, "nodrag")
	ExitApp()
}

LLK_FileRead(v_file, keep_case := 0, encoding := "65001")
{
	read := EUI_Value(EUI_ReadFile, (!Blank(encoding) && encoding != "blank" ? "*P" encoding " " : "") v_file)
	If !keep_case
		read := StrLower(read)
	Return Trim(read, " `r`n`t")
}

LLK_FormatTime(time, v_format)
{
	formatted := EUI_Value(FormatTime, time, v_format)
	Return formatted
}

LLK_HasKey(v_object, value, v_InStr := 0, case_sensitive := 0, all_results := 0, recurse := 0)
{
	If !IsObject(v_object) || Blank(value)
		Return
	parse := V1Array()
	For key, val in v_object
	{
		If (key = value) || v_InStr && V1InStr(key, value, case_sensitive) || recurse && IsObject(val) && LLK_HasKey(val, value, v_InStr, case_sensitive, all_results, recurse)
		{
			If !all_results
				Return key
			Else parse.Push(key)
		}
	}

	If all_results
		Return (parse.Count() ? parse : "")
	Return
}

LLK_HasVal(v_object, value, v_InStr := 0, case_sensitive := 0, all_results := 0, recurse := 0, check_decimals := 0) ; check_decimals is a band-aid fix for very specific use-cases where X and X.000[...] need to be distinguished
{
	If !IsObject(v_object) || Blank(value)
		Return
	parse := V1Array()
	For key, val in v_object
		If (val = value) && !check_decimals || (val = value) && V1InStr(val, ".") && V1InStr(value, ".") && check_decimals || v_InStr && V1InStr(val, value, case_sensitive) || recurse && IsObject(val) && LLK_HasVal(val, value, v_InStr, case_sensitive, all_results, recurse, check_decimals)
		{
			If !all_results
				Return key
			Else parse.Push(key)
		}

	If all_results && parse.Count()
		Return parse
	Return
}

LLK_HasRegex(v_object, regex, all_results := 0, check_key := 0)
{
	If !IsObject(v_object)
		Return
	parse := V1Array()
	For key, val in v_object
		If V1RegExMatch(!check_key ? val : key, regex)
		{
			If !all_results
				Return key
			Else parse.Push(key)
		}

	If all_results && parse.Count()
		Return parse
}

LLK_IniRead(v_file, section := "", key := "", default := "")
{
	v_iniread := EUI_Value(EUI_ReadIni, v_file, section, key, Blank(default) ? A_Space : default)
	v_iniread := (v_iniread = " ") ? "" : v_iniread ;work-around for situations where A_Space is taken literally instead of "blank" (blank return is hard-coded as %A_Space%, so % "" doesn't work)
	If !Blank(default) && Blank(v_iniread) ;IniRead's 'default' is only used if the key cannot be found in the ini-file
		Return default ;if the key in the ini-file is blank, the target-variable will also be blank (instead of storing 'default')
	Else Return v_iniread
}

LLK_InRange(x, y, range)
{
	If (y >= x - range) && (y <= x + range)
		Return 1
	Else Return 0
}

LLK_InStrCount(v_string, character, delimiter := "")
{
	count := 0
	Loop Parse v_string, delimiter
		If (A_Loopfield = character)
			count += 1
	Return count
}

LLK_IsBetween(var, x, y)
{
	z := ""
	If Blank(x) || Blank(y)
		Return
	x += 0, y += 0
	If (x > y)
		z := x, x := y, y := z
	If (x <= var) && (var <= y)
		Return 1
	Else Return 0
}

LLK_IsType(character, v_type)
{
	If (character = "")
		Return 0
	If (character = " ") && (v_type = "alpha" || v_type = "alnum")
		Return 1
	Else If V1IsType(character, v_type)
		Return 1
}

LLK_Log(message)
{
	global vars

	If !vars.logging
		Return

	logstamp := EUI_Value(FormatTime, A_Now, "yyyy-MM-dd`, HH:mm:ss")
	ErrorLevel := EUI_Status(FileAppend, (V1InStr(message, "---") ? "`r`n" : "") "[" logstamp "] " message "`r`n", "data\log.txt")
}

LLK_MaxIndex(v_array)
{
	Return v_array[v_array.MaxIndex()]
}

LLK_ObjectSum(v_object)
{
	sum := 0
	For key, val in v_object
		sum += val
	Return sum
}

LLK_PatternMatch(text, v_string, v_object, swap := 0, value := 1, v_case := 1) ;swap param switches the order around, val param determines if values or keys of the object are used
{
	check := ""
	For index, val in v_object
	{
		val := value ? val : index
		check := swap ? val . v_string : v_string . val
		If V1InStr(text, check, v_case)
		{
			While (V1SubStr(val, 1, 1) = " ")
				val := V1SubStr(val, 2)
			Return V1InStr(val, " ") ? V1SubStr(val, 1, V1InStr(val, " ") - 1) : val
		}
	}
}

LLK_Restart()
{
	Reload()
	ExitApp()
}

LLK_StringCase(v_string, mode := 0, title := 0)
{
	If mode
		v_string := (title ? "T" : "") = "T" ? StrTitle(v_string) : StrUpper(v_string)
	Else v_string := (title ? "T" : "") = "T" ? StrTitle(v_string) : StrLower(v_string)
	Return v_string
}

LLK_StringCompare(v_string, needles)
{
	For index, needle in needles
		If !Blank(needle) && (V1SubStr(v_string, 1, StrLen(needle)) = needle)
			Return 1
}

LLK_StringRemove(v_string, characters)
{
	Loop Parse characters, "`,"
	{
		If (A_LoopField = "")
			Continue
		v_string := V1StrReplace(v_string, A_LoopField)
	}
	Return v_string
}

LLK_StringReplace(v_string, v_array)
{
	For index, pair in v_array
		v_string := V1StrReplace(v_string, pair.1, pair.2)
	Return v_string
}

LLK_StrSplit(v_string, v_type := "array", quotes := 1)
{
	new_val := ""
	v_array := V1Array(), v_object := V1Map()
	Loop Parse v_string, " "
	{
		If (!V1InStr(A_LoopField, "`"") || V1RegExMatch(A_LoopField, "i)^`".*`"$")) && !new_val
			v_array.Push((quotes ? "`"" : "") . V1StrReplace(A_LoopField, "`"") . (quotes ? "`"" : ""))
		Else If !V1InStr(A_LoopField, "`"") && new_val
			new_val .= " " A_LoopField
		Else If V1RegExMatch(A_LoopField, "i)^`"")
			new_val := A_LoopField
		Else If V1RegExMatch(A_LoopField, "i)`"$")
			v_array.Push((quotes ? "`"" : "") . V1StrReplace(new_val " " A_LoopField, "`"") . (quotes ? "`"" : "")), new_val := ""
	}
	If (v_type = "array")
		Return v_array
	For index, val in v_array
		v_object[val] := 1
	Return v_object
}

LLK_TimeElapsed(timestamp, unit := "minutes", UTC := 1)
{
	now := (UTC ? A_NowUTC : A_Now)
	now := EUI_Value(DateDiff, now, timestamp, unit)
	Return now
}

LLK_TimeSince(timestamp_early, timestamp_late, short := 0)
{
	unit := 1
	timestamp_late := DateDiff(timestamp_late, timestamp_early, "Minutes")
	For index, val in V1Array(60, 24, 7)
		If (timestamp_late >= val)
			timestamp_late := V1Round(timestamp_late / val, 1), unit += 2
		Else Break

	timestamp_late := V1StrReplace(timestamp_late, ".0")
	timestamp_late := (timestamp_late >= 10 ? V1Round(timestamp_late) : timestamp_late)
	Return timestamp_late . (short ? "" : " ") . V1SubStr(Lang_Trans("global_timeunits", unit + (timestamp_late != 1 ? 1 : 0)), 1, (short ? 1 : 1000))
}

LLK_TrimDecimals(v_string)
{
	check := ""
	If !V1InStr(v_string, ".")
		Return v_string
	While V1InStr("0.", (check := V1SubStr(v_string, 0))) && !Blank(check)
	{
		v_string := V1SubStr(v_string, 1, -1)
		If (check = ".")
			Break
	}
	Return v_string
}

OCR_Start(x, y, w, h, debug_key := "", usecase := "", opt_params := "[]", opt_effects := "[]") ; debug key: separate key that -- if held down during scans -- opens a GUI with the screen-cap and scan results
{ ; opt_effects: array, and each index is an array itself consisting of the 4 parameters used by Gdip_CreateEffect(), e.g. [5, 0, 35, 0]
	global vars, settings, json

	vars.ocr_comms := V1Map(), v_object := V1Map()
	LLKGui.New("ocr_comms", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border", "Exile UI: OCR")
	EUI_Status(WinSetTransparent, 1)
	v_object.client := V1Array(vars.hwnd.poe_client, vars.client.h), v_object.clip := V1Array(x, y, w, h)
	If settings.general.blackbars
		v_object.blackbars := V1Array(vars.client.x - vars.monitor.x, 0, vars.client.w, vars.client.h)
	If usecase
		v_object.usecase := usecase
	If !Blank(debug_key)
		v_object.debug := debug_key
	If (settings.general.lang_client = "english")
		v_object.language := "english"
	If opt_params.Count()
		v_object.params := opt_params.Clone()
	If opt_effects.Count()
		v_object.effects := opt_effects.Clone()

	LLKGui.Add("ocr_comms", "Text", "", json.dump(v_object))
	LLKGui.Show("ocr_comms", "NA x10000 y10000")

	ErrorLevel := EUI_Status(Run, "`"" A_AhkPath "`" `"" A_ScriptDir "\modules\_ocr thread.ahk`"", A_ScriptDir)
	If ErrorLevel
	{
		If (usecase != "TLDR")
			LLK_ToolTip(Lang_Trans("ocr_fail"), 2,,,, "Red")
		LLKGui.Destroy("ocr_comms")
		Return
	}
	Else If !(debug_key && GetKeyState(debug_key, "P"))
		While !ocr_failed && Blank(vars.ocr_comms.text)
		{
			If !start
				start := A_TickCount
			If (A_TickCount >= start + 3000)
				ocr_failed := 1
			Sleep(25)
		}

	If (vars.ocr_comms.text = "JSON error")
	{
		LLK_ToolTip("json error", 1,,,, "Red")
		LLKGui.Destroy("ocr_comms")
		Return
	}

	If ocr_failed || (vars.ocr_comms.text = "OCR failed") || debug_key && GetKeyState(debug_key, "P")
	{
		ErrorLevel := !WinWaitClose("OCR debug")
		If (usecase != "TLDR") && ((vars.ocr_comms.text = "OCR failed") || !(debug_key && GetKeyState(debug_key, "P")))
			LLK_ToolTip(Lang_Trans("global_fail"), 1,,,, "Red")
		ErrorLevel := !KeyWait(debug_key)
		LLKGui.Destroy("ocr_comms")
		Return
	}
	LLKGui.Destroy("ocr_comms")
	Return V1SubStr(vars.ocr_comms.text, V1InStr(vars.ocr_comms.text, "`n") + 1)
}

SnipGuiClose()
{
	global vars, settings

	x := y := w := h := ""
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.snip.main)
	vars.snip := V1Map("x", x, "y", y, "w", w, "h", h)
	LLKGui.Destroy("snip")
	vars.hwnd.Delete("snip")
}

StrMatch(v_string, check, match_length := 0)
{
	If (V1SubStr(v_string, 1, StrLen(check)) = check) && (match_length && StrLen(v_string) = StrLen(check) || !match_length)
		Return 1
}

StringSend(v_string, WindowTitle := "") ;based on example #4 on https://www.autohotkey.com/docs/v1/lib/OnMessage.htm
{
	global vars

	CopyDataStruct := Buffer(3*A_PtrSize, 0)
	SizeInBytes := (StrLen(v_string) + 1) * (true ? 2 : 1)
	NumPut("UInt", SizeInBytes, CopyDataStruct, A_PtrSize)
	NumPut("Ptr", StrPtr(v_string), CopyDataStruct, 2*A_PtrSize)
	ErrorLevel := EUI_SendMessage(0x004A, 0, CopyDataStruct.Ptr, , Blank(WindowTitle) ? vars.general.bThread : WindowTitle)
	Return (ErrorLevel = "FAIL" ? 0 : ErrorLevel)
}

; Version formatting is also used to display the bundled changelog.
UpdateParseVersion(v_string)
{
	Loop Parse v_string
	{
		If (A_Index = 1)
			v_string := ""
		v_string .= (A_Index = 1) ? "1." : (A_Index = 3) ? A_LoopField "." : (V1InStr("47", A_Index) && A_LoopField = "0") ? "" : (A_LoopField = ".") ? " (hotfix " : A_LoopField
	}
	v_string .= V1InStr(v_string, "(hotfix") ? ")" : ""
	Return v_string
}

UpdateSort()
{
	global vars, settings

	version := date := check := feature := change := ""
	features := V1Map("0major changes", V1Array()), remove := V1Array()
	For iVersion, aVersion in vars.updater.changelog
		For iLine, vLine in aVersion
		{
			If (iLine = 1)
				version := vLine.1, date := ""
			Else If (iLine = 2)
				date := vLine
			Else If (check := V1InStr(vLine, ":"))
			{
				If V1InStr(vLine, "new feature:")
				{
					If !IsObject(features["new feature"])
						features["new feature"] := V1Array()
					vLine := V1StrReplace(vLine, "new feature: "), check := V1InStr(vLine, ":")
					features["new feature"].Push(version " (" date ")`n" vLine)
				}
				feature := V1SubStr(vLine, 1, check - 1), change := V1SubStr(vLine, check + 2)
			}
			Else change := vLine, feature := ""

			If V1InStr(vLine, "/highlight")
				features["0major changes"].Push((feature ? feature ":" : "") . (date ? " " version " (" date ")" : "") "`n" change)
			If date
				change := version " (" date ")`n" change
			If !feature || (iLine < 3)
				Continue

			If !IsObject(features[feature])
				features[feature] := V1Array()
			features[feature].Push(change)
		}

	For key in vars.help.settings
		If V1InStr(key, "recentchanges")
			remove.Push(key)
	For iRemove, kRemove in remove
		vars.help.settings.Delete(kRemove)
	For key, v_array in features
	{
		vars.help.settings["recentchanges " (key := V1StrReplace(key, 0))] := v_array.Clone()
		While !Blank(vars.help.settings["recentchanges " key].6)
			vars.help.settings["recentchanges " key].RemoveAt(6)
	}
	Return features
}

URL(cHWND)
{
	global vars

	ErrorLevel := !KeyWait("LButton")
	v_URL := vars.URLs[cHWND]
	If Blank(v_URL)
		Return
	Run(v_URL)
}
