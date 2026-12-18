Init_Lang(mode := 0)
{
	global vars, settings, Json, db

	lang := lang_parse := ""
	lang := LLK_IniRead("ini" vars.poe_version "\config.ini", "settings", "language", "english"), settings.general.lang := !FileExist("data\" lang "\UI.txt") ? "english" : lang
	If (lang != "english") ;load English help-tooltips into secondary object as a fallback (in case a translation is not up-to-date and missing certain tooltip-texts)
		vars.help := Json.Load(LLK_FileRead("data\" (!FileExist("data\" lang "\help tooltips.json") ? "english" : lang) "\help tooltips.json",, "65001")), vars.help2 := Json.Load(LLK_FileRead("data\english\help tooltips.json",, "65001"))
	Loop 2
		vars["lang" (A_Index = 1 ? "" : 2)] := Lang_Load((A_Index = 1 ? lang : "english") "\UI.txt")
	vars.help.settings["lang translators"] := vars.lang.translator.Clone(), vars.system.font := Lang_Trans("system_font")

	prev_lang := settings.general.lang_client ? settings.general.lang_client : ""
	If !FileExist("data\" settings.general.lang_client0 "\")
		settings.general.lang_client := "unknown", vars.system.font := "Fontin SmallCaps"
	Else
	{
		settings.general.lang_client := settings.general.lang_client0, lang_parse := Lang_Load(settings.general.lang_client0 "\client.txt")
		For key, val in lang_parse
			vars.lang[key] := val.Clone()
		vars.system.font := Lang_Trans("system_font"), vars.help.settings["lang contributors"] := vars.lang.contributor.Clone()

		If (settings.general.lang_client != "english")
		{
			vars.omnikey.poedb_loc := V1Map()
			For key, val in vars.omnikey.poedb
				vars.omnikey.poedb_loc[Lang_Trans("items_class_" key)] := val
		}
	}

	If prev_lang && (prev_lang != settings.general.lang_client)
	{
		Gui_MsgBox("lang swap",, V1Array(Lang_Trans("msg_langswitch"), Lang_Trans("msg_restart")),,, "Center")
		LLK_Restart()
	}
}

Lang_Match(text, v_array, v_case := 1)
{
	global vars, settings

	check := 1
	If !IsObject(v_array) || !v_array.Count()
		Return
	For index, v_string in v_array
	{
		check *= V1InStr(text, v_string, v_case) ? 1 : 0
		If !check
			Break
	}
	Return check
}

Lang_Trim(text, v_array, omit := "")
{
	global vars, settings

	For index, v_string in v_array
		text := V1StrReplace(text, v_string,,, 1)
	While text && V1InStr(" " omit, V1SubStr(text, 1, 1))
		text := V1SubStr(text, 2)
	While text && V1InStr(" " omit, V1SubStr(text, 0))
		text := V1SubStr(text, 1, -1)
	Return text
}

Lang_Load(v_file)
{
	global vars

	line := key := val := ""
	v_array := V1Array()
	Loop Parse V1StrReplace(LLK_FileRead("data\" v_file, 1, "65001"), "`t"), "`n", "`r"
	{
		line := V1StrReplace(A_LoopField, "&", "&&")
		While (V1SubStr(line, 1, 1) = " ")
			line := V1SubStr(line, 2)
		While (V1SubStr(line, 0) = " ")
			line := V1SubStr(line, 1, -1)
		If Blank(line) || (V1SubStr(line, 1, 1) = ";")
			Continue
		If !V1InStr(line, "=") || Mod(LLK_InStrCount(line, "`""), 2)
		{
			MsgBox("Potential error in file `"data\" v_file ", line " A_Index ".`nLine was skipped.", "Exile UI")
			Continue
		}
		key := V1SubStr(line, 1, V1InStr(line, "=") - 1), val := V1SubStr(line, V1InStr(line, "=") + 1), val := V1InStr(val, ";##") ? V1SubStr(val, 1, V1InStr(val, ";##") - 1) : val
		While (V1SubStr(key, 1, 1) = " ")
			key := V1SubStr(key, 2)
		While (V1SubStr(key, 0) = " ")
			key := V1SubStr(key, 1, -1)
		While (V1SubStr(val, 1, 1) = " ")
			val := V1SubStr(val, 2)
		While (V1SubStr(val, 0) = " ")
			val := V1SubStr(val, 1, -1)
		val := V1StrReplace(V1SubStr(val, 2, -1), ";", "`n")

		If !val
			Continue
		If !IsObject(v_array[key])
			v_array[key] := V1Array()
		Loop Parse V1StrReplace(val, "#", "¢"), "¢"
			If !Blank(A_LoopField)
				v_array[key].Push(A_LoopField)
	}
	Return v_array
}

Lang_Trans(key, index := 1, insert := "", remove_colon := 0)
{
	global vars

	check := ""
	index := (Blank(index) ? 1 : V1StrReplace(index, " "))
	value := (!Blank(vars.lang[key][index]) ? vars.lang[key][index] : vars.lang2[key][index]), check := 0
	If IsObject(insert)
		For index0, v_string in (!Blank(vars.lang[key][index]) ? vars.lang[key] : vars.lang2[key])
			value := (index0 = 1 ? "" : value), check += (index0 >= index ? 1 : 0), value .= (index0 >= index ? v_string . insert[check] : "")
	Return (Blank(value) ? "0000" : RTrim(value, (remove_colon ? ":" . Lang_Trans("global_colon") : "")))
}
