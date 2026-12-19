Init_maptracker()
{
	global vars, settings

	ErrorLevel := check := height := width := ""
	If !FileExist("ini" vars.poe_version "\map tracker.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\map tracker.ini", "settings")
	If !FileExist("ini" vars.poe_version "\map tracker log.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\map tracker log.ini", "blank")

	If !IsObject(settings.maptracker)
		settings.maptracker := V1Map()
	ini := IniBatchRead("ini" vars.poe_version "\map tracker.ini")

	settings.maptracker.loot := !Blank(check := ini.settings["enable loot tracker"]) ? check : 0
	settings.maptracker.hide := !Blank(check := ini.settings["hide panel when paused"]) ? check : 0
	settings.maptracker.kills := !Blank(check := ini.settings["enable kill tracker"]) ? check : 0
	settings.maptracker.kills_omnikey := !Blank(check := ini.settings["omni-key refreshes kills"]) ? check : 0
	settings.maptracker.mapinfo := !Blank(check := ini.settings["log mods from map-info panel"]) ? check : 0
	settings.maptracker.notes := !Blank(check := ini.settings["enable notes"]) ? check : 0
	settings.maptracker.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.maptracker.fSize, &height, &width), settings.maptracker.fWidth := width, settings.maptracker.fHeight := height
	settings.maptracker.fSize2 := !Blank(check := ini.settings["font-size2"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.maptracker.fSize2, &height, &width), settings.maptracker.fWidth2 := width, settings.maptracker.fHeight2 := height
	settings.maptracker.rename := !Blank(check := ini.settings["rename boss maps"]) ? check : 1
	settings.maptracker.sidecontent := !Blank(check := ini.settings["track side-areas"]) ? check : 1
	settings.maptracker.character := !Blank(check := ini.settings["log character info"]) ? check : 0
	settings.maptracker.league := !Blank(check := ini.settings["log league info"]) ? check : 0
	settings.maptracker.mechanics := !Blank(check := ini.settings["track league mechanics"]) ? check : 0
	settings.maptracker.page_entries := !Blank(check := ini.settings["entries per page"]) ? check : 0
	settings.maptracker.portal_reminder := !Blank(check := ini.settings["portal-scroll reminder"]) ? check : 0
	settings.maptracker.portal_hotkey := !Blank(check := ini.settings["portal-scroll hotkey"]) ? check : ""
	If !Blank(settings.maptracker.portal_hotkey)
	{
		HotIf("(vars.log.areaID = vars.maptracker.map.id) && settings.features.maptracker && settings.maptracker.mechanics && settings.maptracker.portal_reminder && vars.maptracker.map.content.Count() && WinActive(`"ahk_id `" vars.hwnd.poe_client)")
		If settings.maptracker.portal_hotkey_old
			EUI_Hotkey("~" Hotkeys_Convert(settings.maptracker.portal_hotkey_old), "Maptracker_Reminder", "Off")
		EUI_Hotkey("~" Hotkeys_Convert(settings.maptracker.portal_hotkey), "Maptracker_Reminder", "On")
		settings.maptracker.portal_hotkey_old := settings.maptracker.portal_hotkey_single := settings.maptracker.portal_hotkey
		Loop Parse "+!^#"
			settings.maptracker.portal_hotkey_single := V1StrReplace(settings.maptracker.portal_hotkey_single, A_LoopField)
		If Blank(settings.maptracker.portal_hotkey_single)
			settings.maptracker.portal_hotkey_single := settings.maptracker.portal_hotkey
	}
	settings.maptracker.xCoord := !Blank(check := ini.settings["x-coordinate"]) ? check : ""
	settings.maptracker.yCoord := !Blank(check := ini.settings["y-coordinate"]) ? check : ""
	settings.maptracker.dColors := V1Map("date_unselected", "404040", "date_selected", "505080", "infopanel", "000066", "league 1", "330000", "league 2", "001933", "league 3", "003300", "league 4", "330066", "league 5", "009999", "league 6", "99004C", "league 7", "666600", "league 8", "CC6600", "league 9", "990099", "league 10", "4067C3")
	settings.maptracker.colors := V1Map()
	If !IsObject(vars.maptracker)
	{
		If !vars.poe_version
			vars.maptracker := V1Map("keywords", V1Array(), "mechanics", V1Map("blight", 1, "delirium", 1, "expedition", 1, "legion", 2, "ritual", 2, "incursion", 1, "bestiary", 1, "betrayal", 1, "delve", 1, "ultimatum", 1, "maven", 1, "mirage", 1))
		Else vars.maptracker := V1Map("keywords", V1Array(), "mechanics", V1Map("delirium", 1, "expedition", 2, "ritual", 2))
		If vars.poe_version
			vars.maptracker.leagues := V1Array(V1Array("ea standard", 20241206, 20250403), V1Array("ea dawn", 20250404, 20250828), V1Array("ea abyss", 20250829, 20251211), V1Array("ea vaal", 20251212, 20260525), V1Array("ea aldur", 20260529, 20261207), V1Array("conquerors", 20261211, 20271212))
		Else vars.maptracker.leagues := V1Array(V1Array("crucible", 20230407, 20230815), V1Array("ancestor", 20230818, 20231205), V1Array("affliction", 20231208, 20240326), V1Array("necropolis", 20240329, 20240723), V1Array("settlers", 20240726, 20250609), V1Array("mercenaries", 20250613, 20251027), V1Array("keepers", 20251031, 20260302), V1Array("mirage", 20260306, 20260720), V1Array("allflame", 20260724, 20261110), V1Array("umbra", 20261113, 20271212))
	}

	If settings.general.dev && !settings.maptracker.dColors.HasKey("league " vars.maptracker.leagues.MaxIndex())
		Gui_MsgBox("map-tracker colors",, "map-tracker logviewer:`nnot enough league colors",,, "Center")

	For mechanic in vars.maptracker.mechanics
		settings.maptracker[mechanic] := !Blank(check := ini.mechanics[mechanic]) ? check : (V1InStr("seer,mist", mechanic) ? 1 : 0)

	settings.maptracker.colors.date_unselected := !Blank(check := ini.UI["date_unselected color"]) ? check : settings.maptracker.dColors.date_unselected
	settings.maptracker.colors.date_selected := !Blank(check := ini.UI["date_selected color"]) ? check : settings.maptracker.dColors.date_selected
	settings.maptracker.colors.infopanel := !Blank(check := ini.UI["infopanel color"]) ? check : settings.maptracker.dColors.infopanel
	For index, v_array in vars.maptracker.leagues
		settings.maptracker.colors["league " index] := !Blank(check := ini.UI["league " index " color"]) ? check : settings.maptracker.dColors["league " index]
	vars.maptracker.dialog := V1InStr(LLK_FileRead(vars.system.config), "output_all_dialogue_to_chat=true")
}

Maptracker(cHWND := "", v_hotkey := "")
{
	global vars, settings

	write := start := width := height := v_gui_name := xPos := yPos := ErrorLevel := ""
	check := LLK_HasVal(vars.hwnd.maptracker, cHWND)
	If check
	{
		If (check = "drag")
		{
			If (v_hotkey = 2)
				settings.maptracker.xCoord := settings.maptracker.yCoord := "", write := 1
			start := A_TickCount
			While (v_hotkey = 1) && GetKeyState("LButton", "P")
				If (A_TickCount >= start + 250)
				{
					If !width
					{
						EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.maptracker.main)
						vars.maptracker.drag := 1, v_gui_name := Gui_Name(vars.hwnd.maptracker.main)
					}
					LLK_Drag(width, height, &xPos, &yPos,, v_gui_name, 1)
					Sleep(1)
				}
			vars.general.drag := 0
			If !Blank(xPos) || !Blank(yPos)
				settings.maptracker.xCoord := Blank(xPos) ? "center" : xPos + (xPos >= vars.monitor.w / 2 ? 1 : 0), settings.maptracker.yCoord := yPos + (yPos >= vars.monitor.h / 2 ? 1 : 0), write := 1
			If write
			{
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker.xCoord, "ini" vars.poe_version "\map tracker.ini", "Settings", "x-coordinate")
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker.yCoord, "ini" vars.poe_version "\map tracker.ini", "Settings", "y-coordinate")
				Maptracker_GUI(), vars.maptracker.drag := 0
			}
			Return
		}
		If (check = "notes")
		{
			Maptracker_NoteEdit("edit")
			Return
		}
		If (check = "character")
		{
			LLK_ToolTip(LLK_StringCase(settings.general.character "`n" vars.log.character_class " (" vars.log.level ")" . (settings.general.build ? "`n" settings.general.build : "") . (settings.maptracker.league ? "`n" Maptracker_League() : "")), 0,,, "maptracker_charinfo",,,,, 1)
			ErrorLevel := !KeyWait("LButton")
			LLK_Overlay(vars.hwnd.tooltip_maptracker_charinfo, "destroy")
			Return
		}
		If (v_hotkey = 2)
			Return
		If Maptracker_Towncheck() && (vars.maptracker.refresh_kills = 2)
			Maptracker_Kills()
		Else If Maptracker_Check(2)
			LLK_ToolTip(Lang_Trans("maptracker_save", 2), 1.5,,,, "Red")
		Else If !Maptracker_Check(2) && vars.maptracker.map.date_time && LLK_Progress(vars.hwnd.maptracker.delbar, "LButton")
		{
			Maptracker_Save(), vars.maptracker.Delete("map"), Maptracker_GUI()
			LLK_ToolTip(Lang_Trans("maptracker_save", 1),,,,, "Lime")
			ErrorLevel := !KeyWait("LButton")
		}
		Return
	}

	If (v_hotkey = 1) && !WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
	{
		If !LLK_Overlay(vars.hwnd.maptracker_logs.main, "check") ;!WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
			Maptracker_Logs()
		Else LLK_Overlay(vars.hwnd.maptracker_logs.main, "show")
	}
	Else If (v_hotkey = 1) && WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
		LLK_Overlay(vars.hwnd.maptracker_logs.main, "hide")
	Else If (v_hotkey = 2)
	{
		vars.maptracker.pause := vars.maptracker.pause ? 0 : 1
		Maptracker_GUI()
	}
}

Maptracker_Check(mode := 0) ;checks if player is in a map or map-related content: 0 to only check for maps, 1 to check for side-areas, 2 to check both
{
	global vars, settings

	mode_check := (vars.poe_version ? V1Array("abyss_depths", "abyss_boss") : V1Array("abyssleague", "endgame_labyrinth_trials", "mapsidearea", "SettlersBossFallenStar"))
	For key, val in (vars.poe_version ? V1Map("map", 0, "breach", 0, "ritual", 0, "abyss_depths", 0, "abyss_boss", 0, "Expedition", 0) : V1Map("mapworlds", 0, "maven", 0, "betrayal", 0, "incursion", 0, "heist", "heisthub", "mapatziri", 0, "legionleague", 0, "expedition", 0, "atlasexilesboss", 0, "breachboss", 0, "affliction", 0, "bestiary", 0, "sanctum", "sanctumfoyer", "synthesis", 0, "abyssleague", 0, "endgame_labyrinth_trials", 0, "mapsidearea", 0, "azmeri", 0, "SettlersBossFallenStar", 0, "HarvestLeagueBoss", 0, "ChayulaLeagueTowerBoss", 0, "FaridunLeagueBoss", 0, "MapAtlasEncounter", 0, "AuguryLeagueBoss", 0))
	{
		If !mode && !Blank(LLK_HasVal(mode_check, key)) || (mode = 1) && Blank(LLK_HasVal(mode_check, key))
			Continue
		If vars.poe_version && LLK_StringCompare(vars.log.areaID, V1Array(key)) || !vars.poe_version && LLK_StringCompare(vars.log.areaID, V1Array(key)) && (!val || val && !V1InStr(vars.log.areaID, val))
			Return 1
	}
}

Maptracker_DateSelect()
{
	global vars, settings
	static toggle := 0, pick := "", leagues := ""

	month := xLogs := yLogs := wLogs := hLogs := xButton := yButton := year_override := ""
	run_count := wColumn := hColumn := allButton := league_count := run_count_league := hwnd1 := hwnd := ""
	hRow := wControl := wControl1 := hControl1 := width0 := xControl := yYear := hYear := ""
	wYears := hwnd00 := hwnd0 := color := added := check := space := RGB := ""
	selection := double_click := delHWND := delDate := league_check := pCheck := ""
	pLeagues := 0
	ErrorLevel := !KeyWait("LButton")
	entries := vars.maptracker.entries_copy, active_date := vars.maptracker.active_date
	If !leagues
		leagues := vars.maptracker.leagues
	If !IsObject(vars.hwnd.maptracker_dates)
		vars.hwnd.maptracker_dates := V1Map()

	runs := V1Map(), years := V1Map(), months := V1Map(), lMonth := 0, month_names := V1Array()
	Loop 12
	{
		month := EUI_Value(FormatTime, 200000 + A_Index, "MMM")
		lMonth := (StrLen(month) > lMonth) ? StrLen(month) : lMonth, month_names.Push(LLK_StringCase(month))
	}

	For date, v_array in entries
		For index, v_object in v_array
			runs[date "," v_object.time] := "", years[V1SubStr(date, 1, 4)] := "", months[V1SubStr(date, 6, 2) " " month_names[V1SubStr(date, 6, 2)]] := ""

	If !runs.Count()
	{
		If A_Gui
			LLK_ToolTip(Lang_Trans("global_match"), 1.5,,,, "red")
		LLK_Overlay(vars.hwnd.maptracker_dates.main, "destroy")
		Return
	}

	EUI_Position(WinGetPos, &xLogs, &yLogs, &wLogs, &hLogs, "ahk_id " vars.hwnd.maptracker_logs.main)
	EUI_Position(WinGetPos, &xButton, &yButton, , , "ahk_id " vars.hwnd.maptracker_logs.date_selected)
	toggle := !toggle, v_GUI_name := "maptracker_dates" toggle, pick := !pick ? vars.maptracker.active_date : pick
	maptracker_dates := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, 800080)
	EUI_Status(WinSetTransColor, "800080")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 " cWhite", vars.system.font)

	hwnd_old := vars.hwnd.maptracker_dates.main, vars.hwnd.maptracker_dates := V1Map("colors", V1Map(), "main", maptracker_dates, "toggle", toggle), column := V1Array()

	If Blank(LLK_HasKey(runs, V1SubStr(pick, 1, 4), 1))
		year_override := 1

	For index, v_array in leagues
	{
		run_count := 0
		For v_run in runs
			If LLK_IsBetween(V1StrReplace(V1SubStr(v_run, 1, 10), "/"), v_array.2, v_array.3) || settings.general.dev
				run_count += 1
		If !run_count
			Continue
		column.Push(v_array.1 " (" run_count ")")
	}
	If column.Count()
		LLK_PanelDimensions(column, settings.maptracker.fSize2, &wColumn, &hColumn)

	For year in years
	{
		If (years.Count() > 1) && (A_Index = 1)
		{
			LLKGui.Add(v_GUI_name, "Text", "Section Hidden Center Border BackgroundTrans", "")
			allButton := 1
		}

		If !league_count
			For index, v_array in leagues
			{
				run_count_league := 0
				For v_run in runs
					If LLK_IsBetween(V1StrReplace(V1SubStr(v_run, 1, 10), "/"), v_array.2, v_array.3) || settings.general.dev
						run_count_league += 1
				If !run_count_league
					Continue

				pLeagues += 1
				LLKGui.Add(v_GUI_name, "Text", "xs" (!league_count ? " Section" : " y+0") " w" settings.maptracker.fHeight2 " h" settings.maptracker.fHeight2 " Border BackgroundTrans", " ")
				hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" settings.maptracker.colors["league " pLeagues], 100)
				LLKGui.Add(v_GUI_name, "Text", "ys yp x+0 Border BackgroundTrans" (active_date = v_array.1 ? " cLime" : "") . " w" wColumn, " " v_array.1 " (" run_count_league ")")
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Border Range0-500 Vertical BackgroundBlack c" settings.maptracker.colors["league " pLeagues], 500)
				vars.hwnd.maptracker_dates[v_array.1] := hwnd, vars.hwnd.maptracker_dates.colors["league " pLeagues] := vars.hwnd.help_tooltips["maptracker_logviewer league colors" league_count] := hwnd1, league_count .= "|"
				EUI_Position(ControlGetPos, , , , &hRow, hwnd)
			}

		If league_count && (A_Index = 1)
			LLKGui.Add(v_GUI_name, "Progress", "ys x+0 Section Background646464 w" settings.maptracker.fWidth2/2 " h" hRow * StrLen(league_count)) ;- (StrLen(league_count) - 1)

		If wControl
			LLK_PanelDimensions(V1Array("  " year " (" LLK_HasKey(runs, year, 1,, 1).Count() ")  "), settings.maptracker.fSize2 + 2, &wControl1, &hControl1), width0 := (wControl >= wControl1) ? " wp" : " w" wControl1
		pick := (A_Index = years.Count()) && year_override && !Blank(LLK_HasKey(runs, year, 1)) ? year : pick
		LLKGui.Add(v_GUI_name, "Text", "ys" (A_Index = 1 ? " Section" : "") " x+0 Center Border BackgroundTrans" (StrMatch(year, active_date, 1) ? " cLime" : "") . (width0 ? width0 : ""), "  " year " (" LLK_HasKey(runs, year, 1,, 1).Count() ")  ")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Border Range0-500 Vertical BackgroundBlack c" settings.maptracker.colors["date_" (V1InStr(pick, year) ? "" : "un") "selected"], 500)
		vars.hwnd.maptracker_dates[year] := hwnd

		If (A_Index = years.Count())
		{
			For index, val in V1Array("date_unselected", "date_selected")
			{
				LLKGui.Add(v_GUI_name, "Text", "ys w" settings.maptracker.fHeight2 " h" settings.maptracker.fHeight2 " Border BackgroundTrans", " ")
				hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" settings.maptracker.colors[val], 100)
				vars.hwnd.maptracker_dates.colors[val] := vars.hwnd.help_tooltips["maptracker_logviewer selection colors " index] := hwnd1
			}
			LLKGui.Add(v_GUI_name, "Pic", "ys x+0 hp-2 w-1 Border BackgroundTrans", "HBitmap:*" vars.pics.global.help)
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border  BackgroundBlack", 0)
			vars.hwnd.help_tooltips["maptracker_logviewer date help"] := hwnd
		}
		EUI_Position(ControlGetPos, &xControl, &yYear, &wControl, &hYear, hwnd)
		wYears := xControl + wControl
		If (years.Count() > 1) && (A_Index = years.Count())
		{
			hwnd00 := LLKGui.Add(v_GUI_name, "Text", "x0 y0 Center Border  BackgroundTrans w" wYears . (active_date = "all" ? " cLime" : ""), Lang_Trans("maptracker_all") " (" runs.Count() ")")
			hwnd0 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Border Range0-500 Vertical BackgroundBlack c" settings.maptracker.colors.date_unselected, 500)
			vars.hwnd.maptracker_dates.all := hwnd0, vars.hwnd.maptracker_dates.all_button := hwnd00
		}
	}

	For year in years
		If V1InStr(pick, year)
			For month in months
			{
				run_count := LLK_HasKey(runs, year "/" V1SubStr(month, 1, 2), 1,, 1).Count()
				If run_count
				{
					color := StrMatch(active_date, year "/" V1SubStr(month, 1, 2), 1) ? " cLime" : ""
					LLKGui.Add(v_GUI_name, "Text", (!added ? "xs y" yYear + hYear : "ys x+0") " Section Border BackgroundTrans" color, " " V1SubStr(month, V1InStr(month, " ") + 1) . (run_count ? " (" run_count ") " : " "))
					hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Border Range0-500 Vertical BackgroundBlack c" settings.maptracker.colors.date_selected, 500)
					added := 1, vars.hwnd.maptracker_dates[year "/" V1SubStr(month, 1, 2)] := hwnd
					For date, v_array in entries
					{
						If !V1InStr(date, year "/" V1SubStr(month, 1, 2))
							Continue
						For index, array0 in leagues
							If LLK_IsBetween(V1StrReplace(date, "/"), array0.2, array0.3)
							{
								color := settings.maptracker.colors["league " index]
								Break
							}
							Else color := settings.maptracker.colors.date_unselected
						LLKGui.Add(v_GUI_name, "Text", "xs y+0 Border Right wp BackgroundTrans" (V1InStr(active_date, date) ? " cLime": ""), " " V1SubStr(date, 9, 2) + 0 " (" Format("{:0" StrLen(run_count) "}", v_array.Count()) ") ")
						hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Border Range0-500 Vertical BackgroundBlack c" color, 500)
						vars.hwnd.maptracker_dates[date] := hwnd
					}
				}
			}
	LLKGui.Show(v_GUI_name, "x" xButton " y" yButton)
	LLK_Overlay(maptracker_dates, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	ErrorLevel := !WinWaitActive("ahk_id " maptracker_dates)
	ErrorLevel := !KeyWait("LButton")
	While WinActive("ahk_id " maptracker_dates) ;loop that waits for inputs while the date selection is on screen
	{ ;some drawbacks: GetKeyState doesn't work with certain keys (similar loops in the script use dedicated hotkeys, but the hotkeys section has become bloated)
		check := LLK_HasVal(vars.hwnd.maptracker_dates.colors, vars.general.cMouse)
		If !Blank(check) && ((space := GetKeyState("Space", "P")) || GetKeyState("LButton", "P"))
		{
			RGB := (space ? settings.maptracker.dColors[check] : RGB_Picker(settings.maptracker.colors[check]))
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("Space")
			If Blank(RGB)
				Continue
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.maptracker.colors[check] := RGB) "`"", "ini" vars.poe_version "\map tracker.ini", "UI", check " color")
			Maptracker_DateSelect()
			Return
		}

		check := LLK_HasVal(vars.hwnd.maptracker_dates, vars.general.cMouse)
		If !Blank(check) && GetKeyState("LButton", "P")
		{
			pick := check, selection := 1
			If IsNumber(pick)
			{
				ErrorLevel := !KeyWait("LButton")
				ErrorLevel := !KeyWait("LButton", "D T0.2")
				double_click := !ErrorLevel
			}
			If V1InStr(pick, "/") && (StrLen(check) > 4) || LLK_HasVal(vars.maptracker.leagues, pick,,,, 1) || double_click || (pick = "all")
			{
				ErrorLevel := !KeyWait("LButton")
				vars.maptracker.active_date := pick, vars.maptracker.active_page := 1, Maptracker_Logs()
				Break
			}
			SetTimer(Maptracker_DateSelect, -100)
			Break
		}
		If GetKeyState("DEL", "P") && vars.general.cMouse && !Blank(LLK_HasVal(vars.hwnd.maptracker_dates, vars.general.cMouse))
		{
			delHWND := vars.general.cMouse
			If LLK_Progress(delHWND, "DEL",,, 500)
			{
				delDate := LLK_HasVal(vars.hwnd.maptracker_dates, vars.general.cMouse)
				league_check := LLK_HasVal(leagues, delDate,,,, 1)
				Loop Parse LLK_IniRead("ini" vars.poe_version "\map tracker log.ini"), "`n", "`r"
					If (league_check && LLK_IsBetween(V1StrReplace(V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, " ") - 1), "/"), leagues[league_check].2, leagues[league_check].3) || StrMatch(A_LoopField, delDate) || (delDate = "all")) && runs.HasKey(V1StrReplace(A_LoopField, " ", ","))
					{
						ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\map tracker log.ini", A_LoopField)
						If vars.maptracker.entries.HasKey(pCheck := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, " ") - 1))
							vars.maptracker.entries.Delete(pCheck)
					}
				ErrorLevel := !KeyWait("DEL")
				If V1InStr(active_date, delDate)
				{
					vars.maptracker.active_date := "all"
					If (delDate = "all")
						vars.maptracker.keywords := V1Map()
				}
				vars.maptracker.active_page := 1
				Maptracker_Logs("DEL") ;StrMatch(active_date, delDate) || (delDate = "all") || (active_date = "all") ? "DEL" : "refresh")
				SetTimer(Maptracker_DateSelect, -100)
				Break
			}
		}
		Sleep(10)
	}
	If !delDate && (pick = "all" || double_click || !selection || V1InStr(pick, "/") && (StrLen(pick) > 4) || LLK_HasVal(vars.maptracker.leagues, pick,,,, 1))
		LLK_Overlay(maptracker_dates, "destroy") ;, pick := vars.maptracker.active_date
}

Maptracker_Edit(cHWND := "")
{
	global vars, settings

	text := ErrorLevel := date := time := check := ""
	edit := vars.maptracker.selected_edit ;short-cut variable
	If cHWND
	{
		text := LLK_ControlGet(vars.hwnd.maptracker_logs.mapedit)
		If LLK_PatternMatch(text, "", V1Array("[", "=", "]"))
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 5) "[=]", 2,,,, "red")
			Return
		}
		While V1InStr(text, "  ")
			text := V1StrReplace(text, "  ", " ")
		While (V1SubStr(text, 1, 1) = " ")
			text := V1SubStr(text, 2)
		While (V1SubStr(text, 0) = " ")
			text := V1SubStr(text, 1, -1)
		If Blank(text)
			Return
		ErrorLevel := EUI_Status(IniWrite, text, "ini" vars.poe_version "\map tracker log.ini", edit.1, "map")
		If IsObject(vars.maptracker.entries)
		{
			date := V1SubStr(edit.1, 1, V1InStr(edit.1, " ") - 1), time := V1SubStr(edit.1, V1InStr(edit.1, " ") + 1), check := LLK_HasVal(vars.maptracker.entries[date], time,,,, 1)
			If check
				vars.maptracker.entries[V1SubStr(edit.1, 1, V1InStr(edit.1, " ") - 1)][check].map := text
		}
		Maptracker_Logs()
		Return
	}
	v_maptracker_edit := LLKGui.New("maptracker_edit", "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color("maptracker_edit", "Black")
	LLKGui.Margin("maptracker_edit", 0, 0)
	LLKGui.Font("maptracker_edit", "s" settings.maptracker.fSize2 " cBlack", vars.system.font)
	vars.hwnd.maptracker_logs.maptracker_edit := v_maptracker_edit

	hwnd := LLKGui.Add("maptracker_edit", "Edit", " w" edit.5 " h" edit.6, V1SubStr(edit.2, 2))
	vars.hwnd.maptracker_logs.mapedit := hwnd
	hwnd := LLKGui.Add("maptracker_edit", "Button", " xp yp hp Default Hidden gMaptracker_Edit", "ok")
	LLKGui.Show("maptracker_edit", "x" edit.3 " y" edit.4)

	While WinActive("ahk_id " v_maptracker_edit)
		Sleep(10)
	LLKGui.Destroy("maptracker_edit")
}

Maptracker_Filter(v_object) ;checks a run's characteristics based on the current search-filter
{
	global vars

	plus := convert := seconds := Parse := exclude := pVal := pLower := pUpper := ""
	level := keyword := stats := pMinimum := ""
	excludes := V1Array()
	If !vars.maptracker.keywords.Count()
		Return 1
	For search, val in vars.maptracker.keywords
	{
		If Blank(val)
			Continue

		If (search = "run") && V1InStr(val, ":")
		{
			plus := V1InStr(val, "+")
			For index, val0 in V1Split(val, "-")
			{
				convert := V1Array(0, 0, 0), val := (index = 1) ? "" : val, seconds := 0
				Loop Parse val0, "`:", A_Space
					convert.InsertAt(1, Blank(A_LoopField) || !IsNumber(A_LoopField) ? 0 : A_LoopField)
				Loop 3
					seconds += convert[A_Index] * (A_Index = 1 ? 1 : A_Index = 2 ? 60 : 3600)
				val .= (Blank(val) ? "" : "-") seconds
			}
			val .= plus && !V1InStr(val, "-") ? "+" : ""
		}

		If (search = "content")
			For shorthand, v_array in V1Map("elder", V1Array("constrictor", "enslaver", "eradicator", "purifier"), "sirus", V1Array("al-hezmin", "baran", "drox", "veritania"))
				If V1InStr(val, "!" shorthand)
					val := V1StrReplace(val, "!" shorthand), excludes.Push(v_array.1), excludes.Push(v_array.2), excludes.Push(v_array.3), excludes.Push(v_array.4)
				Else If V1InStr(val, shorthand)
					val := V1StrReplace(val, shorthand, "(" v_array.1 "|" v_array.2 "|" v_array.3 "|" v_array.4 ")")

		While V1InStr(val, "!")
		{
			parse := V1SubStr(val, V1InStr(val, "!"))
			If (V1SubStr(parse, 2, 1) = "(")
				parse := V1SubStr(parse, 1, V1InStr(parse, ")")), exclude := V1SubStr(parse, 2, -1)
			Else If V1InStr(parse, ",")
				parse := V1SubStr(parse, 1, V1InStr(parse, ",")), exclude := V1SubStr(parse, 2, -1)
			Else If V1InStr(parse, " ")
				parse := V1SubStr(parse, 1, V1InStr(parse, " ")), exclude := V1SubStr(parse, 2, -1)
			Else exclude := V1SubStr(parse, 2)
			val := V1StrReplace(val, parse), excludes.Push(V1StrReplace(exclude, ".", " "))
		}

		While val && V1InStr(" |", V1SubStr(val, 1, 1))
			val := V1SubStr(val, 2)
		While val && V1InStr(" |", V1SubStr(val, 0))
			val := V1SubStr(val, 1, -1)

		If !Blank(val) && !V1InStr(val, "|") && V1InStr("deaths,kills,portals,tier,run", search)
		{
			If (val = v_object[search]) || (V1SubStr(val, 0) = "+" && IsNumber(pVal := V1SubStr(val, 1, -1)) && v_object[search] >= pVal) || V1InStr(val, "-") && IsNumber(pLower := V1SubStr(val, 1, V1InStr(val, "-") - 1)) && IsNumber(pUpper := V1SubStr(val, V1InStr(val, "-") + 1)) && LLK_IsBetween(v_object[search], pLower, pUpper)
				Continue
			Else Return
		}
		Else If excludes.Count() && LLK_PatternMatch(v_object[search], "", excludes,,, 0)
			Return
		Else If (val = "yes") && V1InStr("loot,mapinfo,notes,content,character,league", search)
		{
			If v_object[search]
				Continue
			Else Return
		}
		Else If (val = "no") && V1InStr("loot,mapinfo,notes,content,character,league", search)
		{
			If !v_object[search]
				Continue
			Else Return
		}
		Else
		{
			If (search = "character") && V1InStr((parse := V1StrReplace(v_object.character, "(n)", "`n")), "(")
				level := V1SubStr(parse, V1InStr(parse, "(") + 1), level := V1SubStr(level, 1, V1InStr(level, ")") - 1)
			Else level := 0
			Loop Parse val, "`,", A_Space
			{
				If Blank(A_LoopField)
					Continue
				keyword := A_LoopField

				If (search = "mapinfo") && IsNumber(V1SubStr(keyword, 1, -1)) && LLK_HasVal(vars.lang.maps_stats, V1SubStr(keyword, 0))
				{
					If Blank(v_object.mapinfo)
						Return
					stats := V1Map()
					For index, val in vars.lang.maps_stats
						stats[val] := 0
					Loop Parse V1SubStr(v_object.mapinfo, 1, V1InStr(v_object.mapinfo, ";") - 1), "|", A_Space
						stats[V1SubStr(A_LoopField, 0)] := V1SubStr(A_LoopField, 1, -1)
					If (stats[V1SubStr(keyword, 0)] < V1SubStr(keyword, 1, -1))
						Return
				}
				Else If (search = "character") && ((IsNumber(A_LoopField) && level = A_LoopField) || (IsNumber(pMinimum := V1SubStr(A_LoopField, 1, -1)) && (V1SubStr(A_LoopField, 0) = "+") && level >= pMinimum) || (V1InStr(A_LoopField, "-") && IsNumber(pLower := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "-") - 1)) && IsNumber(pUpper := V1SubStr(A_LoopField, V1InStr(A_LoopField, "-") + 1)) && LLK_IsBetween(level, pLower, pUpper)))
					Continue
				Else If !V1RegExMatch(v_object[search], "i)" V1StrReplace(A_LoopField, " ", "."))
					Return
			}
		}
	}
	Return 1
}

Maptracker_GUI(mode := 0)
{
	global vars, settings
	static wait := "", toggle := 0

	spacing := w := h := yPos := ""
	If wait
		Return
	wait := 1, toggle := !toggle, v_GUI_name := "maptracker" toggle
	v_maptracker := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 " (vars.maptracker.pause ? " +E0x20" : ""))
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.maptracker.fWidth/2, 0)
	LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize . (vars.maptracker.pause ? " cGray" : " cWhite"), vars.system.font)
	hwnd_old := vars.hwnd.maptracker.main, vars.hwnd.maptracker := V1Map("main", v_maptracker)

	hwnd := LLKGui.Add(v_GUI_name, "Progress", "x0 y0 BackgroundWhite  w" settings.maptracker.fWidth * 0.6 " h" settings.maptracker.fWidth * 0.6, 0)
	vars.hwnd.maptracker.drag := hwnd, tier := !V1SubStr(vars.maptracker.map.tier, 1, 1) ? V1SubStr(vars.maptracker.map.tier, 2) : vars.maptracker.map.tier
	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x0 y0 0x200 h" Ceil(settings.maptracker.fHeight * 1.25) " BackgroundTrans " (vars.maptracker.pause ? " cGray" : ""), Blank(vars.maptracker.map.name) ? " " Lang_Trans("maptracker_idle") " " : " " Lang_Trans("maptracker_tier", 3) tier " " (V1InStr(vars.maptracker.map.name, ":") ? V1SubStr(vars.maptracker.map.name, V1InStr(vars.maptracker.map.name, ":") + 2) : vars.maptracker.map.name) . (vars.maptracker.map.time ? " " FormatSeconds(vars.maptracker.map.time, 0) : "") " ")
	vars.hwnd.maptracker.save := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Vertical Range0-500 BackgroundBlack cGreen ", 0)
	vars.hwnd.maptracker.delbar := hwnd, count := 0

	If settings.maptracker.notes
	{
		If !vars.pics.maptracker.notes0
			For index, tag in V1Array("", "0")
				vars.pics.maptracker["notes" tag] := LLK_ImageCache("img\GUI\mapping tracker\notes" tag ".png")
		Loop 3
			count += vars.maptracker.notes[A_Index].Count()
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys x+0 hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.maptracker["notes" (count ? "" : "0")])
		vars.hwnd.maptracker.notes := hwnd, spacing := 1
	}

	If settings.maptracker.character
	{
		If !vars.pics.maptracker.character
			vars.pics.maptracker.character := LLK_ImageCache("img\GUI\mapping tracker\character.png"), vars.pics.maptracker.character0 := LLK_ImageCache("img\GUI\mapping tracker\character0.png"),
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys" (!spacing ? " x+0" : "") "  hp w-1 BackgroundTrans", "HBitmap:*" vars.pics.maptracker["character" (vars.log.level ? "" : 0)])
		spacing := 1
		If vars.log.level
			vars.hwnd.maptracker.character := hwnd
	}

	For index, content in vars.maptracker.map.content
	{
		If !vars.pics.maptracker["content_" content]
			vars.pics.maptracker["content_" content] := LLK_ImageCache("img\GUI\mapping tracker\" content ".png")
		LLKGui.Add(v_GUI_name, "Pic", "ys" (!spacing ? " x+0" : "") " hp w-1 BackgroundTrans", "HBitmap:*" vars.pics.maptracker["content_" content])
		spacing := 1
	}

	If mode
	{
		vars.maptracker.loot := vars.maptracker.map.loot.Count() ? 1 : 0 ;flag to determine if the loot-list is on display
		For loot, stack in vars.maptracker.map.loot
		{
			loot := (StrLen(loot) > 30) ? V1SubStr(loot, 1, 30) . " [...]" : loot
			LLKGui.Add(v_GUI_name, "Text", "xs Section" . (A_Index = 1 ? " y+" settings.maptracker.fWidth/2 : " y+0"), loot (stack > 1 ? " (" stack ")" : ""))
		}
	}
	Else vars.maptracker.loot := 0

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " v_maptracker)
	xPos := Blank(settings.maptracker.xCoord) ? vars.client.x - vars.monitor.x + vars.client.w - Floor(vars.client.h * 0.6155) : (settings.maptracker.xCoord = "center") ? vars.client.xc - w/2 + 1 : settings.maptracker.xCoord
	xPos := (xPos >= vars.monitor.w / 2) ? xPos - w : xPos
	yPos := Blank(settings.maptracker.yCoord) ? vars.client.y - vars.monitor.y + vars.client.h : settings.maptracker.yCoord, yPos := (yPos >= vars.monitor.h / 2) ? yPos - h : yPos
	style := vars.maptracker.pause && settings.maptracker.hide ? "Hide" : "Show"
	vars.maptracker.panelPos := V1Map("x", vars.monitor.x + xPos, "y", vars.monitor.y + yPos, "w", w, "h", h)
	LLKGui.Configure(v_GUI_name ": " style, "NA x" vars.monitor.x + xPos " y" vars.monitor.y + yPos)
	LLK_Overlay(v_maptracker, style,, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	wait := 0
}

Maptracker_Kills()
{
	global vars, settings

	If IsNumber(vars.maptracker.refresh_kills_last) && (vars.maptracker.refresh_kills_last + 500 > A_TickCount) ;prevent spamming this function
		Return

	A_Clipboard := "/kills"
	Omni_Release()
	ErrorLevel := !KeyWait("LButton")
	EUI_Status(WinActivate, "ahk_group poe_window")
	ErrorLevel := !WinWaitActive("ahk_group poe_window")
	SendInput("{Enter}^{v}{Enter}")
	vars.maptracker.refresh_kills_last := A_TickCount
	Sleep(100)
	Log_Loop(1)
}

Maptracker_League()
{
	global vars, settings

	league := ""
	For index, val in settings.general.league
		league .= (league && !V1InStr("normal,trade", val) ? " " : "") . (V1InStr("normal,trade", val) ? "" : Lang_Trans("global_league_" val))
	Return league
}

Maptracker_Logs(mode := "")
{
	global vars, settings
	static toggle := 0

	hFont := delete := date_isLeague := ddl := active_date := x := y := w := ""
	h := ErrorLevel := pCheck := page_count := max_pages := reverse_object := header := icon := ""
	index_sum := date_check := gLabel := width := height := font_height := font_width := header_tooltips := ""
	yEdit := hEdit := hwnd_button := hwnd_search := index_page := outer := sum_row := text := ""
	hSum := color := gLabel1 := second_row := icon_handle := ""
	hFont := settings.maptracker.fHeight2 * 1.5, max_lines := Floor(vars.monitor.h*0.75 / hFont)

	If !IsObject(vars.maptracker.entries)
		Maptracker_LogsLoad()
	entries := vars.maptracker.entries, entries_copy := V1Map()

	For date, runs in entries
		If !runs.Count()
			delete .= (Blank(delete) ? "" : "|") date

	Loop Parse delete, "|"
		entries.Delete(A_LoopField)

	If entries.Count()
	{
		date_isLeague := LLK_HasVal(vars.maptracker.leagues, vars.maptracker.active_date,,,, 1)
		If (vars.maptracker.active_date != "all") && vars.maptracker.active_date && !date_isLeague && !LLK_HasKey(entries, vars.maptracker.active_date, 1) ;reset selected date if the previous one no longer exists
			vars.maptracker.active_date := "all"
		ddl := V1Array(), active_date := vars.maptracker.active_date
		For date, runs in entries
			For v_run, content in runs
			{
				If V1InStr("all", active_date) && !vars.maptracker.keywords.Count() || Maptracker_Filter(content)
				{
					If !IsObject(entries_copy[date])
						entries_copy[date] := V1Array()
					entries_copy[date].Push(content)
					If Blank(LLK_HasVal(ddl, date))
						ddl.Push(date)
				}
				If (v_run = runs.Count())
					If !Blank(LLK_HasVal(ddl, date))
						ddl[LLK_HasVal(ddl, date)] := date " (" Format("{:03}", entries_copy[date].Count()) ")"
			}
		entries := vars.maptracker.entries_copy := entries_copy.Clone()

		If !WinExist("ahk_id " vars.hwnd.maptracker_logs.main) && !ddl.Count()
		{
			vars.maptracker.keywords := V1Map()
			SetTimer(Maptracker_Logs, -200)
			Return
		}

		If !vars.maptracker.active_date ;&& !Blank(LLK_HasVal(ddl, vars.maptracker.active_date, 1)))
			active_date := vars.maptracker.active_date := "all" ;SubStr(ddl[ddl.Count()], 1, InStr(ddl[ddl.Count()], " ") - 1)
		Else If (mode = "refresh")
			Return

		If !ddl.Count() && vars.maptracker.keywords.Count()
		{
			EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.maptracker_logs.searches[vars.maptracker.focus])
			If (mode != "DEL")
			{
				LLK_ToolTip(Lang_Trans("global_match"), 1.5, x, y + h - 1,, "red"), vars.maptracker.keywords := vars.maptracker.keywords_lastworking.Clone(), vars.maptracker.entries_copy := vars.maptracker.entries_lastworking.Clone()
				Return
			}
			Else
			{
				vars.maptracker.keywords := V1Map(), Maptracker_Logs()
				Return
			}
		}
		vars.maptracker.keywords_lastworking := vars.maptracker.keywords.Clone(), vars.maptracker.entries_lastworking := vars.maptracker.entries_copy.Clone()
	}
	Else vars.maptracker.active_date := Lang_Trans("global_none"), entries := vars.maptracker.entries_copy := entries_copy.Clone()

	toggle := !toggle, v_GUI_name := "maptracker_logs" toggle
	v_maptracker_logs := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, -1, -1)
	LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.maptracker_logs.main, vars.hwnd.maptracker_logs := V1Map("main", v_maptracker_logs, "toggle", toggle, "searches", V1Map()), keywords := vars.maptracker.keywords.Count(), active_date := vars.maptracker.active_date

	hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section  y+" settings.maptracker.fHeight2/4 " x" settings.maptracker.fWidth2/2 . (keywords || active_date != "all" ? " cLime" : ""), Lang_Trans("maptracker_logs"))
	vars.hwnd.maptracker_logs.focus_control := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center yp-1 Border  gMaptracker_DateSelect x+" settings.general.fWidth/2 . (vars.maptracker.active_date = Lang_Trans("global_none") ? " cRed" : ""), " " V1StrReplace(vars.maptracker.active_date, "/", "-") " ")
	vars.hwnd.maptracker_logs.date_selected := vars.hwnd.help_tooltips["maptracker_logviewer day-select"] := hwnd

	hwnd00 := LLKGui.Add(v_GUI_name, "Text", "ys yp Border BackgroundTrans 0x200 Center  gMaptracker_Logs2 x+" settings.maptracker.fWidth2 / 2 . (keywords || active_date != "all" ? " cLime" : ""), " " Lang_Trans("maptracker_export") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack cGreen  range0-500", 0)
	vars.hwnd.maptracker_logs.export := hwnd00, vars.hwnd.maptracker_logs.export_progress := vars.hwnd.help_tooltips["maptracker_logviewer export"] := hwnd

	run_count := 0
	For date, v_array in entries
		If (active_date = "all") || V1InStr(date, vars.maptracker.active_date) || date_isLeague && LLK_IsBetween(V1StrReplace(date, "/"), vars.maptracker.leagues[date_isLeague].2, vars.maptracker.leagues[date_isLeague].3)
			run_count += v_array.Count()

	If (max_lines < settings.maptracker.page_entries)
		ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.page_entries := 0), "ini" vars.poe_version "\map tracker.ini", "settings", "entries per page")

	page_entries := !(pCheck := settings.maptracker.page_entries) ? max_lines : pCheck

	If (run_count > Min(max_lines, page_entries))
	{
		vars.maptracker.active_page := !vars.maptracker.active_page ? 1 : vars.maptracker.active_page, page_count := 0
		LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.maptracker.fWidth2, Lang_Trans("maptracker_page"))
		Loop
		{
			If (A_Index < vars.maptracker.active_page - 5 && A_Index < Ceil(run_count / Min(max_lines, page_entries)) - 10)
				Continue
			If (Ceil(run_count / Min(max_lines, page_entries)) < A_Index) || (page_count = 11)
				Break
			page_count += 1, max_pages := A_Index
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border Center gMaptracker_Logs2  x+" . (page_count = 1 ? settings.maptracker.fWidth2/2 : settings.maptracker.fWidth2/4) " w" settings.maptracker.fWidth2 * 3 . (A_Index = vars.maptracker.active_page ? " cFuchsia" : ""), A_Index)
			vars.hwnd.maptracker_logs["page_" A_Index] := hwnd
		}
	}
	Else vars.maptracker.active_page := 1, max_pages := 1

	If (vars.maptracker.active_page > max_pages)
	{
		vars.maptracker.active_page := max_pages
		LLKGui.Control("+cFuchsia", vars.hwnd.maptracker_logs["page_" max_pages])
		LLKGui.Control("movedraw", vars.hwnd.maptracker_logs["page_" max_pages])
	}

	LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.maptracker.fWidth2, Lang_Trans("global_uisize"))
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gMaptracker_Logs2  x+" settings.maptracker.fWidth2//2 " w" settings.maptracker.fWidth2 * 2, "–")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gMaptracker_Logs2  x+" settings.maptracker.fWidth2//4 " w" settings.maptracker.fWidth2 * 2, "r")
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gMaptracker_Logs2  x+" settings.maptracker.fWidth2//4 " w" settings.maptracker.fWidth2 * 2, "+")
	vars.hwnd.maptracker_logs.font_minus := hwnd, vars.hwnd.maptracker_logs.font_reset := hwnd1, vars.hwnd.maptracker_logs.font_plus := hwnd2

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.maptracker.fWidth2 " w" settings.maptracker.fHeight2 " Border BackgroundTrans gMaptracker_logs2 ", " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" settings.maptracker.colors.infopanel, 100)
	vars.hwnd.maptracker_logs.color_infopanel := hwnd, vars.hwnd.help_tooltips["maptracker_logviewer infopanel color"] := hwnd1

	hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys  x+" settings.maptracker.fWidth2, Lang_Trans("maptracker_page", 2))
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gMaptracker_Logs2  x+" settings.maptracker.fWidth2//2 . (!settings.maptracker.page_entries ? " cFuchsia" : ""), " " Lang_Trans("global_auto") " ")
	page_entries := max_lines, vars.hwnd.maptracker_logs.entries_auto := hwnd, vars.hwnd.help_tooltips["maptracker_logviewer page-entries"] := hwnd0
	While (page_entries > 5) && Mod(page_entries, 5)
		page_entries -= 1
	Loop
	{
		If (page_entries <= 5)
			Break
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gMaptracker_Logs2  x+" settings.maptracker.fWidth2//4 " w" settings.maptracker.fWidth2 * 3 . (settings.maptracker.page_entries = page_entries ? " cFuchsia" : ""), page_entries)
		vars.hwnd.maptracker_logs["entries_" page_entries] := hwnd
		page_entries -= 5
	}
	page_entries := !(pCheck := settings.maptracker.page_entries) ? max_lines : pCheck

	table := V1Array(V1Array("#", "center", V1Array("#", "777777")), V1Array("time", "right", V1Array(Lang_Trans("maptracker_time", 2), "7777-77-77, 77:77")) , V1Array("map", "left", V1Array(Lang_Trans("maptracker_map"), "777777777777777777777777777777777777777")), V1Array("tier", "right", V1Array(Lang_Trans("maptracker_tier"), "77")) , V1Array("run", "right", V1Array(Lang_Trans("maptracker_run"), "7:77:77")), V1Array("e-exp", "right", V1Array(Lang_Trans("maptracker_e-exp"), "77.7%")), V1Array("deaths", "right", V1Array(".", "77")) , V1Array("portals", "right", V1Array(".", "77")), V1Array("kills", "right", V1Array(".", "777777")), V1Array("loot", "center", V1Array(".", "77777777")), V1Array("mapinfo", "center", V1Array(".", "77777777")) , V1Array("notes", "center", V1Array(".", "77777777")), V1Array("character", "center", V1Array(".", "77777777")), V1Array("league", "center", V1Array(".", "77777777")), V1Array("content", "center", V1Array("content"))), columns := V1Map(), combined_runs := 0

	For date, v_array in entries
	{
		reverse_object := date (!reverse_object ? "" : ", " reverse_object)
		If (active_date = "all") || V1InStr(date, vars.maptracker.active_date) || date_isLeague && LLK_IsBetween(V1StrReplace(date, "/"), vars.maptracker.leagues[date_isLeague].2, vars.maptracker.leagues[date_isLeague].3)
			combined_runs += v_array.Count()
	}

	For index, val in table
	{
		header := val.1, icon := V1InStr(" deaths, portals, kills, loot, mapinfo, notes, character, league,", " " val.1 ",") ? 1 : 0, index_sum := 0, date_check := 1
		;If !date_check && (header = "time") && (vars.maptracker.active_date != Lang_Trans("global_none"))
		;	date_check := IsNumber(StrReplace(vars.maptracker.active_date, "/")) && (StrLen(StrReplace(vars.maptracker.active_date, "/")) < 7) || !IsNumber(StrReplace(vars.maptracker.active_date, "/")) ? 1 : 0, val.3 := !date_check ? [Lang_Trans("maptracker_time"), "77:77"] : val.3.Clone()

		gLabel := V1InStr(" deaths, kills, loot, mapinfo, notes, character, league, content,", " " val.1 ",") ? " gMaptracker_LogsFilter" : ""
		LLK_PanelDimensions(val.3, settings.maptracker.fSize2, &width, &height,, 4), LLK_FontDimensions(settings.maptracker.fSize2 + 4, &font_height, &font_width)
		width := (width < hFont) ? hFont : width * (header = "content" ? 3 : 1), header_tooltips := V1Array("map", "e-exp", "deaths", "portals", "kills", "loot", "mapinfo", "notes", "character", "league", "content", "tier", "run")
		If (header = "#")
		{
			LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs BackgroundTrans Hidden Border  x-1 y+" settings.maptracker.fHeight2/4 " w" width, " ")
			EUI_Position(ControlGetPos, , &yEdit, , &hEdit, hwnd)
			hwnd_button := LLKGui.Add(v_GUI_name, "Button", "xp yp wp hp Hidden Default gMaptracker_Logs2 ", "ok")
			LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 + 4)
			LLKGui.Add(v_GUI_name, "Text", "xs y+-1 Center BackgroundTrans Border w" width, "#")
			vars.hwnd.maptracker_logs.filter_button := hwnd_button
		}
		Else If (header = "e-exp")
			Continue
		Else
		{
			LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 - (V1InStr("time,e-exp", header) ? 0 : 4))
			If (header = "time")
			{
				LLKGui.Add(v_GUI_name, "Text", "ys Section BackgroundTrans Right w" width - hEdit*2 - settings.maptracker.fWidth2//2 " h" hEdit . (keywords ? " cLime" : ""), Lang_Trans("global_search"))
				hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "ys w" hEdit " h-1 BackgroundTrans  x+" settings.maptracker.fWidth2//4, "HBitmap:*" vars.pics.global.help)
				hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys w" hEdit " Border BackgroundTrans Center gMaptracker_Logs2  cRed 0x200 x+" settings.maptracker.fWidth2//4, "X")
				vars.hwnd.maptracker_logs.filter_reset := hwnd1, vars.hwnd.help_tooltips["maptracker_logviewer search"] := hwnd2
			}
			Else If (header = "e-exp")
				LLKGui.Add(v_GUI_name, "Text", "ys Section BackgroundTrans Border w" width, " ")
			Else
			{
				hwnd_search := LLKGui.Add(v_GUI_name, "Edit", "ys Section cBlack  gMaptracker_Logs2 w" width " h" hEdit (!Blank(pCheck := vars.maptracker.keywords[header]) ? " cGreen" : ""), pCheck)
				vars.hwnd.maptracker_logs.searches[header] := vars.hwnd.help_tooltips["maptracker_logviewer search " header (V1InStr("mapinfo", header) ? vars.poe_version : "")] := hwnd_search
			}
			LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 + 4)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs y+-1 BackgroundTrans Border Center  w" width . gLabel, icon ? "" : (header = "#") ? "" : Lang_Trans("maptracker_" header . (V1InStr("kills,loot", header) ? 1 : ""), (header = "time" && date_check) ? 2 : 1))
		}
		vars.hwnd.maptracker_logs["column_" val.1] := hwnd
		LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2)
		If icon
		{
			If !vars.pics.maptracker["header_" header]
				vars.pics.maptracker["header_" header] := LLK_ImageCache("img\GUI\mapping tracker\" header ".png")
			hwnd := LLKGui.Add(v_GUI_name, "Pic", "xp+" (width - font_height)/2 " yp hp w-1 ", "HBitmap:*" vars.pics.maptracker["header_" header])
		}
		If !Blank(LLK_HasVal(header_tooltips, header))
			vars.hwnd.help_tooltips["maptracker_logviewer header " header] := hwnd
		index_sum := -1, index_page := 0
		Loop Parse reverse_object, "`,", A_Space ;create the table line by line
		{
			date := A_LoopField, v_array := entries[date], outer := A_Index
			If (active_date = "all") || V1InStr(date, vars.maptracker.active_date) || date_isLeague && LLK_IsBetween(V1StrReplace(date, "/"), vars.maptracker.leagues[date_isLeague].2, vars.maptracker.leagues[date_isLeague].3)
				For index, content in v_array
				{
					index_sum += 1
					If (!sum_row || outer = sum_row) && (index = 1) ;add an extra row for sum/average-tooltips
					{
						If (header = "#")
							LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 * 0.6, "Times New Roman")
						text := (header = "#") ? "Σ" : ""
						hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Border  Center BackgroundTrans w" width . (hSum ? " h" hSum : "") . (V1InStr("#,e-exp", header) ? "" : " gMaptracker_Logs2") . (keywords || active_date != "all" ? " cLime" : ""), text)
						vars.hwnd.maptracker_logs["avgsum_" header] := hwnd
						If (text = "Σ")
						{
							EUI_Position(ControlGetPos, , , , &hSum, hwnd)
							vars.hwnd.help_tooltips["maptracker_logviewer sum avg"] := hwnd
						}
						If !V1InStr("#,e-exp", header)
							LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack c" settings.maptracker.colors.infopanel, 100)
						If (header = "#")
							LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2, vars.system.font)
						sum_row := outer
					}
					If (index_sum >= Min(max_lines, page_entries) * vars.maptracker.active_page || index_sum < (vars.maptracker.active_page - 1) * Min(max_lines, page_entries))
						Continue
					vars.maptracker.max_lines := index_page += 1
					runs := combined_runs + 1, color := (header = "#") && (keywords || active_date != "all") ? " cLime" : ""
					text := V1InStr(" loot, content, mapinfo, notes, character, league,", " " val.1 ",") ? "" : (header = "#") ? runs - index_sum - 1 : (val.2 = "left" ? " " : "") . (Blank(content[val.1]) ? (header = "e-exp") ? "" : 0 : content[val.1]) . (val.2 = "right" ? " " : "")
					text := (header = "time") ? V1SubStr(text, 1, 5) . " " : (header = "run") ? FormatSeconds(text, 0) " " : text
					text := (header = "time" && date_check) ? V1StrReplace(date, "/", "-") ", " text : text
					gLabel1 := (V1InStr(" loot, mapinfo, character, league,", " " val.1 ",") && content[val.1] || V1InStr(" map, notes,", " " header ",") ? " gMaptracker_Logs2" : (header = "tier") ? " gMaptracker_LogsFilter" : "")
					hwnd0 := LLKGui.Add(v_GUI_name, "Text", "xs Border 0x200 BackgroundTrans  " val.2 " w" width . gLabel1 . color " h" hFont, text)
					If (header = "map")
					{
						hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack Vertical cRed  range0-500", 0)
						vars.hwnd.maptracker_logs["delbar_" date " " content.time] := hwnd
					}
					vars.hwnd.maptracker_logs[header "_" date " " content.time] := hwnd0
					If (!second_row)
						second_row := vars.maptracker.second_row := hwnd0 ;store the handle of a cell in the second row
					If (header = "content") && content[header]
						Loop Parse content[header], "`;", A_Space
						{
							If !vars.pics.maptracker["content_" A_LoopField]
								vars.pics.maptracker["content_" A_LoopField] := LLK_ImageCache("img\GUI\mapping tracker\" A_LoopField ".png")
							icon := LLKGui.Add(v_GUI_name, "Pic", (A_Index = 1 ? "xp+" settings.maptracker.fWidth2/4 + 1 " yp+" 1 + settings.maptracker.fHeight2 * 0.1 " h" settings.maptracker.fHeight2 * 1.3 : "x+" settings.maptracker.fWidth2/4 " yp hp") " w-1  gMaptracker_LogsFilter BackgroundTrans", "HBitmap:*" vars.pics.maptracker["content_" A_LoopField])
							vars.hwnd.maptracker_logs["content_" A_LoopField . icon_handle] := icon, icon_handle .= "|"
						}
					If V1InStr(" loot, mapinfo, notes, character, league,", " " val.1 ",")
						LLKGui.Add(v_GUI_name, "Progress", "xp yp w" width " hp Border BackgroundBlack c" settings.maptracker.colors.infopanel " Range0-1", content[val.1] && (content[val.1] != "¢¢¢") ? 1 : 0)
				}
		}
	}
	vars.maptracker.displayed_runs := index_sum

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.maptracker_logs.main)
	;If (mode != "filter")
	;	ControlFocus,, % "ahk_id " vars.hwnd.maptracker_logs.focus_control
	EUI_Status(ControlFocus, (Blank(vars.maptracker.focus) ? vars.hwnd.maptracker_logs.filter_reset : vars.hwnd.maptracker_logs.searches[vars.maptracker.focus]))
	Sleep(100)
	If vars.maptracker.focus
		SendInput("{END}")
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + vars.client.xc - w/2 " y" vars.monitor.y + vars.monitor.h * 0.15)
	LLK_Overlay(vars.hwnd.maptracker_logs.main, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Maptracker_Logs2(cHWND)
{
	global vars, settings

	check := input := ErrorLevel := RGB := pCheck := height := width := x := ""
	y := start := w := h := date := time := check0 := ""
	If (check := LLK_HasVal(vars.hwnd.maptracker_logs.searches, cHWND))
	{
		input := LLK_ControlGet(cHWND)
		LLKGui.Control("+c" (input = vars.maptracker.keywords[check] ? "Green" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
		Return
	}

	check := LLK_HasVal(vars.hwnd.maptracker_logs, cHWND), control := V1StrReplace(V1SubStr(check, V1InStr(check, "_") + 1), !V1InStr(check, "removesearch_") ? "|" : "")
	If !V1RegExMatch(check, "i)map_|export")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	Switch check
	{
		Case "export":
			If (vars.system.click = 2)
			{
				If !FileExist("exports\")
					LLK_FilePermissionError("create", A_ScriptDir "\exports")
				Else Run("explore exports\")
			}
			Else If vars.maptracker.displayed_runs && LLK_Progress(vars.hwnd.maptracker_logs.export_progress, "LButton")
				Maptracker_LogsCSV()
		Case "color_infopanel":
			RGB := (vars.system.click = 1 ? RGB_Picker(settings.maptracker.colors.infopanel) : settings.maptracker.dColors.infopanel)
			If Blank(RGB)
				Return
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.maptracker.colors.infopanel := RGB) "`"", "ini" vars.poe_version "\map tracker.ini", "UI", "infopanel color")
			Maptracker_Logs()
		Case "filter_button":
			vars.maptracker.keywords := V1Map()
			For search, hwnd in vars.hwnd.maptracker_logs.searches
				If !Blank(pCheck := LLK_ControlGet(hwnd))
					vars.maptracker.keywords[search] := pCheck
			hwnd := EUI_Value(ControlGetFocus, "ahk_id " vars.hwnd.maptracker_logs.main)
			vars.maptracker.focus := LLK_HasVal(vars.hwnd.maptracker_logs.searches, hwnd), Maptracker_Logs()
		Case "filter_reset":
		{
			vars.maptracker.focus := ""
			If vars.maptracker.keywords.Count()
				vars.maptracker.keywords := V1Map(), Maptracker_Logs()
			Else
			{
				EUI_Status(ControlFocus, vars.hwnd.maptracker_logs.filter_reset)
				For search, hwnd in vars.hwnd.maptracker_logs.searches
					LLKGui.Control("", hwnd, "")
			}
		}
		Default:
			If V1InStr(check, "page_")
				vars.maptracker.active_page := control, Maptracker_Logs()
			Else If V1InStr(check, "font_")
			{
				If (control = "reset")
					settings.maptracker.fSize2 := settings.general.fSize
				Else settings.maptracker.fSize2 += (control = "plus") ? 1 : (settings.maptracker.fSize2 > 6) ? -1 : 0
				LLK_FontDimensions(settings.maptracker.fSize2, &height, &width), settings.maptracker.fWidth2 := width, settings.maptracker.fHeight2 := height
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker.fSize2, "ini" vars.poe_version "\map tracker.ini", "settings", "font-size2")
				ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.page_entries := 0), "ini" vars.poe_version "\map tracker.ini", "settings", "entries per page")
				Maptracker_Logs()
			}
			Else If V1InStr(check, "entries_")
			{
				ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.page_entries := control), "ini" vars.poe_version "\map tracker.ini", "settings", "entries per page")
				Maptracker_Logs()
			}
			Else If V1InStr(check, "loot_")
				Maptracker_LogsTooltip(control, "loot", cHWND)
			Else If V1InStr(check, "mapinfo_")
				Maptracker_LogsTooltip(control, "mapinfo", cHWND)
			Else If V1InStr(check, "notes_")
			{
				If (vars.system.click = 1)
					Maptracker_LogsTooltip(control, "notes", cHWND)
				Else
				{
					EUI_Position(WinGetPos, &x, &y, , , "ahk_id " cHWND)
					Maptracker_NoteEdit("", V1Array(x, y, "map tracker log", control))
				}
			}
			Else If V1InStr(check, "character_")
				Maptracker_LogsTooltip(control, "character", cHWND)
			Else If V1InStr(check, "league_")
				Maptracker_LogsTooltip(control, "league", cHWND)
			Else If V1InStr(check, "map_")
			{
				If (vars.system.click = 1)
				{
					start := A_TickCount
					While GetKeyState("LButton", "P")
						If (A_TickCount >= start + 200)
						{
							EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " cHWND)
							vars.maptracker.selected_edit := V1Array(control, A_GuiControl, x, y, w, h)
							Maptracker_Edit()
							ErrorLevel := !KeyWait("LButton")
							Return
						}
					Maptracker_LogsFilter(cHWND)
				}
				Else
				{
					start := A_TickCount
					While GetKeyState("RButton", "P")
						If (A_TickCount >= start + 200)
							If LLK_Progress(vars.hwnd.maptracker_logs["delbar_" control], "RButton")
							{
								date := V1SubStr(control, 1, V1InStr(control, " ") - 1), time := V1SubStr(control, V1InStr(control, " ") + 1), check0 := LLK_HasVal(vars.maptracker.entries[date], time,,,, 1)
								If check0
									vars.maptracker.entries[date].RemoveAt(check0)
								ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\map tracker log.ini", control)
								ErrorLevel := !KeyWait("RButton")
								Maptracker_Logs("DEL")
								Return
							}
							Else Return
					Maptracker_LogsFilter(cHWND)
				}
			}
			Else If V1InStr(check, "avgsum_")
				Maptracker_LogsTooltip("avgsum", control, cHWND)
			Else LLK_ToolTip("no action")
	}
}

Maptracker_LogsCSV()
{
	global vars, settings, json

	date_check := folder_missing := ErrorLevel := ""
	active_date := vars.maptracker.active_date, leagues := vars.maptracker.leagues, entries := V1Map()
	For key, v_array in vars.maptracker.entries_copy
	{
		date_check := LLK_HasVal(vars.maptracker.leagues, V1StrReplace(active_date, "/"),,,, 1)
		If V1InStr(key, active_date) || (active_date = "all") || date_check && LLK_IsBetween(active_date, leagues[date_check][2], leagues[date_check][3])
			For index, v_object in v_array
			{
				entries[key ", " v_object.time] := V1Map()
				For key1, val in v_object
					If (key != "time")
						entries[key ", " v_object.time][key1] := val
			}
	}

	v_file := "map logs (" V1StrReplace(active_date, "/", "-") ").csv"
	;append := """date, time"",map,tier/level,run,e-exp,deaths,portals,kills,loot,map info,content"
	append := "`"" Lang_Trans("maptracker_time", 2) "`"," Lang_Trans("maptracker_map") "," Lang_Trans("maptracker_tier", 2) "," Lang_Trans("maptracker_run") "," Lang_Trans("maptracker_e-exp") "," Lang_Trans("maptracker_deaths") "," Lang_Trans("maptracker_portals") "," Lang_Trans("maptracker_kills1") "," Lang_Trans("maptracker_loot1") "," Lang_Trans("ms_map-info") "," Lang_Trans("maptracker_notes") "," Lang_Trans("maptracker_character") "," Lang_Trans("maptracker_content")

	For date, val in entries
	{
		date := "`"" V1StrReplace(date, "/", "-") "`"", val.map := "`"" val.map "`"", val.run := "`"" FormatSeconds(val.run) ".00`"", val.loot := "`"" (!val.loot ? "" : V1StrReplace(val.loot, "; ", "`r`n")) "`""
		val.mapinfo := "`"" V1StrReplace(val.mapinfo, "; ", "`r`n") "`"", val.notes := V1StrReplace(V1StrReplace(V1StrReplace(val.notes, "(n)", "`r`n"), "¢", "`r`n"), "§", "`r`n"), val.character := V1StrReplace(val.character, "(n)", "`r`n")

		Loop Parse val.notes, "`n", "`r"
		{
			If (A_Index = 1)
				val.notes := ""
			If Blank(A_LoopField)
				Continue
			val.notes .= (Blank(val.notes) ? "" : "`r`n") A_LoopField
		}
		Loop Parse val.content, "`;", A_Space
		{
			If (A_Index = 1)
				val.content := ""
			val.content .= (!val.content ? "" : "`r`n") (Lang_Trans("mechanic_" A_LoopField) ? Lang_Trans("mechanic_" A_LoopField) : (A_LoopField = 0) ? "" : A_LoopField)
		}
		append .= "`n" date "," val.map "," val.tier "," val.run "," val["e-exp"] "," val.deaths "," val.portals "," val.kills "," val.loot "," val.mapinfo ",`"" val.notes "`",`"" val.character "`",`"" val.content "`""
	}

	For search, val in vars.maptracker.keywords
		append .= (A_Index = 1 ? "`n`nsearch-filter:" : "") "`n`"" search ": " val "`""

	If !FileExist("exports\")
	{
		folder_missing := 1
		ErrorLevel := EUI_Status(DirCreate, "exports\")
		Sleep(250)
	}
	If !FileExist("exports\") && folder_missing
	{
		LLK_FilePermissionError("create", A_ScriptDir "\exports")
		Return
	}

	ErrorLevel := EUI_Status(FileDelete, "exports\" v_file)
	ErrorLevel := EUI_Status(FileAppend, append, "exports\" v_file)
	LLK_ToolTip(Lang_Trans("maptracker_export") "`n" Lang_Trans("global_" (!ErrorLevel ? "success" : "fail")), 1.5,,,, !ErrorLevel ? "Lime" : "Red")
}

Maptracker_LogsFilter(cHWND) ;adds operators/keywords to the search-bar when icons or headers are clicked
{
	global vars

	check := control := search0 := search := override := pCheck := ""
	ErrorLevel := !KeyWait("LButton")
	ErrorLevel := !KeyWait("RButton")

	If (vars.system.click = 1)
		ErrorLevel := !KeyWait("LButton", "D T0.2")
	Else ErrorLevel := !KeyWait("RButton", "D T0.2")
	double_click := !ErrorLevel ? 1 : 0, check := LLK_HasVal(vars.hwnd.maptracker_logs, cHWND), control := V1SubStr(V1StrReplace(check, "|"), V1InStr(check, "_") + 1)
	search0 := V1SubStr(check, 1, V1InStr(check, "_") - 1), input := LLK_ControlGet(vars.hwnd.maptracker_logs.searches[search0])
	While (V1SubStr(input, 1, 1) = " ")
		input := V1SubStr(input, 2)
	While (V1SubStr(input, 0) = " ")
		input := V1SubStr(input, 1, -1)
	control_text := V1StrReplace(A_GuiControl, " ", ".")
	If V1InStr(check, "map_")
	{
		If !double_click && V1InStr(input, V1SubStr(control_text, 2))
			Return
		If (vars.system.click = 1)
			search := (Blank(input) ? "" : V1SubStr(input, V1InStr(input, " ",, 0) + 1, 1) = "!" ? " " : "|") V1SubStr(control_text, 2)
		Else search := " !" V1SubStr(control_text, 2)
		;search := (Blank(input) ? "" : (vars.system.click = 1) ? "|" : " !") SubStr(A_GuiControl, 2)
	}
	Else If V1InStr(check, "tier_")
	{
		If (vars.system.click = 1)
			override := 1, search := V1SubStr(A_GuiControl, 1, -1)
		Else search := " !" V1SubStr(A_GuiControl, 1, -1)
	}
	Else If V1InStr(check, "content_")
	{
		If !double_click && V1InStr(input, control)
			Return
		If (vars.system.click = 1)
			search := (Blank(input) ? "" : V1SubStr(input, V1InStr(input, " ",, 0) + 1, 1) = "!" ? " " : "|") V1StrReplace(control, " ", ".")
		Else search := " !" V1StrReplace(control, " ", ".")
	}
	Else
	{
		override := 1, search0 := control, vars.maptracker.focus := control
		If (vars.system.click = 1)
			search := (V1InStr("deaths,kills", control) ? "1+" : "yes")
		Else search := (V1InStr("deaths,kills", control) ? "0" : "no")
	}

	If Blank(search)
		Return
	;While (SubStr(search, 1, 1) = " " && (SubStr(search, 2, 1) != "!" || Blank(input)))
	;	search := SubStr(search, 2)
	input := (search0 != "tier" ? input : "") search
	If double_click
		Loop Parse search, ",|", A_Space
		{
			If Blank(A_LoopField)
				Continue
			vars.maptracker.keywords[search0] := (Blank(pCheck := vars.maptracker.keywords[search0]) || V1InStr(pCheck, A_LoopField) || override ? "" : pCheck (vars.system.click = 1 ? ", " : " ")) A_LoopField
			vars.maptracker.focus := search0, vars.maptracker.active_page := 1, Maptracker_Logs()
			Return
		}
	LLKGui.Control("", vars.hwnd.maptracker_logs.searches[search0], (V1SubStr(input, 1, 1) = " ") ? V1SubStr(input, 2) : input)
	EUI_Status(ControlFocus, vars.hwnd.maptracker_logs.searches[search0])
	Return
}

Maptracker_LogsLoad()
{
	global vars, settings, db

	Parse := v_object := date := time := key := val := v_map := rename := ""
	check := matches := boss := ""
	vars.maptracker.entries := V1Map(), entries := vars.maptracker.entries
	ini := EUI_Value(EUI_ReadFile, "ini" vars.poe_version "\map tracker log.ini")
	ini := StrLower(ini)
	Loop Parse ini, "`n", "`r"
	{
		If Blank(A_LoopField) || V1InStr(A_LoopField, "[blank]")
			Continue
		If V1InStr(A_LoopField, "[")
		{
			If v_object.Count()
				entries[date].InsertAt(1, v_object)
			date := V1SubStr(A_LoopField, 2, -1), time := V1SubStr(date, V1InStr(date, " ") + 1), date := V1SubStr(date, 1, V1InStr(date, " ") - 1)
			If !IsObject(entries[date])
				entries[date] := V1Array()
			v_object := V1Map("time", time)
		}
		Else
		{
			key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1), val := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1), val := (V1SubStr(val, 1, 1) = "`"") ? V1SubStr(val, 2, -1) : val
			val := (key = "tier" && V1SubStr(val, 1, 1) = "0") ? V1SubStr(val, 2) : val
			If (key = "mapinfo") && (V1SubStr(val, 2, 1) = "m")
				val := V1StrReplace(val, "m", "x",, 1)
			If vars.poe_version
			{
				If (key = "map") && !V1InStr(val, "savannah")
					For original, replacement in V1Map("savanna", "savannah", "gothic city", "grimhaven", "abyss", "marrow", "the phaaryl megalith", "the ezomyte megaliths", "vaal factory", "the assembly", "vaal foundry", "molten vault", "ornatechambers", "ornate chambers")
						val := V1StrReplace(val, original, replacement)
				If (key = "map") && V1InStr(val, " citadel") && !V1InStr(val, "the ")
					For k, v in V1Map("copper citadel", "the copper citadel", "iron citadel", "the iron citadel", "stone citadel", "the stone citadel")
						val := V1StrReplace(val, k, v)
			}
			If (key = "map") && V1RegExMatch(val, "i)[a-zA-Z]\:[a-zA-Z]")
				val := V1StrReplace(val, ":", ": ")

			If vars.poe_version && (key = "map")
			{
				If !IsObject(db.maps)
					DB_Load("maps")
				v_map := val, rename := 0
				If (check := V1InStr(v_map, Lang_Trans("global_colon"))) || (check := V1InStr(v_map, ":"))
					rename := (V1RegExMatch(v_map, "i)" Lang_Trans("maps_boss") "(:|" Lang_Trans("global_colon") ")") ? 1 : 0), v_map := V1SubStr(v_map, check + 1), v_map := Trim(v_map, " ")
				If (check := V1InStr(v_map, "("))
					v_map := V1SubStr(v_map, 1, check - 1), v_map := Trim(v_map, " ")
				matches := V1Array()
				For mKey, mObject in db.maps.maps
					If V1RegExMatch(mKey, "i)" V1StrReplace(v_map, " ", ".") "$")
						boss := Lang_Trans("maps_" mObject.boss), matches.Push(rename && boss ? boss : mObject.name)

				If (matches.Count() = 1)
					val := V1StrReplace(val, v_map, matches.1)
			}

			Loop Parse val, "`;", A_Space ;parse side-content info
			{
				If !A_LoopField || (key != "content")
					Continue
				If (A_Index = 1)
					val := "", parse := ""

				If V1InStr(A_LoopField, "(vaal area)")
					parse := "vaal area"
				Else If V1InStr(A_LoopField, "trial of ")
					parse := "lab trial"
				Else parse := A_LoopField
				val .= !val ? parse : "; " parse
			}
			v_object[key] := (key = "content" && !val) || (key = "notes" && val = "¢¢¢") ? "" : val
		}
	}
	If v_object.Count()
		entries[date].InsertAt(1, v_object)
}

Maptracker_LogsTooltip(ini_section, ini_key, cHWND)
{
	global vars, settings, json

	active_date := date_isLeague := totals := runs := column := key := replace := list := ""
	boxes := boxes1 := sum := sum_content := boxes2 := count := percent := text := ""
	key_content := count_content := list_content := pDate := pTime := pCheck := maptracker_tooltip := width := ""
	height := width1 := height1 := width2 := height2 := wRow := hRow := style := ""
	hwnd := yControl := hControl := x := y := w := h := wGui := ""
	hGui := xPos := yPos := ""
	If (ini_section = "avgsum") ;clicking a cell for totals/averages
	{
		active_date := vars.maptracker.active_date, date_isLeague := LLK_HasVal(vars.maptracker.leagues, V1StrReplace(active_date, "/"),,,, 1), totals := V1Map(), runs := 0, column := ini_key
		For date, v_array in vars.maptracker.entries_copy
		{
			If (active_date = "all") || V1InStr(date, vars.maptracker.active_date) || date_isLeague && LLK_IsBetween(V1StrReplace(date, "/"), vars.maptracker.leagues[date_isLeague].2, vars.maptracker.leagues[date_isLeague].3)
			{
				For v_run, v_object in v_array
				{
					runs += 1, key := (column = "time") ? V1SubStr(v_object[column], 1, 2) ":00" : v_object[column]
					If (column = "content") && Blank(key)
						key := "none"
					Else If (column = "character") && !Blank(key)
						key := V1StrReplace(key, "(n)", "`n"), replace := V1SubStr(key, V1InStr(key, "(") - 1), replace := V1SubStr(replace, 1, V1InStr(replace, ")")) , key := V1StrReplace(V1StrReplace(key, replace,,, 1), "`n", "(n)"), key := V1StrReplace(key, "(n)", " (",, 1), key := V1InStr(key, "(n)") ? V1StrReplace(key, "(n)", ")(n)") : key ")"
					Else If Blank(key)
						Continue
					If Blank(totals[key])
						totals[key] := 0
					totals[key] += 1
				}
			}
		}
		For key, val in totals
			list .= (Blank(list) ? "" : "`n") val "x " key
		list := Sort(list, "D`n N R")
		boxes := V1Array(V1InStr("deaths,portals,kills,run,loot", column) ? Lang_Trans("maptracker_sum") : "#")
		boxes1 := V1Array(V1InStr("deaths,portals,kills,run,loot", column) ? Lang_Trans("maptracker_average") : "%"), sum := 0, sum_content := V1Map()
		If !V1InStr("deaths,portals,kills,run", column)
			boxes2 := V1Array((column = "tier" ? "t/l" : column))
		Loop Parse list, "`n"
		{
			count := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "x") - 1)
			percent := Format("{:0.2f}", count/runs*100), text := A_Index, percent := (V1InStr(percent, ".") >= 4) ? V1SubStr(percent, 1, V1InStr(percent, ".") - 1) : percent
			key := V1SubStr(A_LoopField, V1InStr(A_LoopField, " ") + 1)
			If (column = "mapinfo")
				replace := V1SubStr(key, 1, V1InStr(key, ";") - 1), key := V1StrReplace(key, replace, V1StrReplace(replace, "|", ";"))
			Else If (column = "character")
				key := V1StrReplace(key, "(n)", "`n")
			If !key && (column != "content")
				Continue
			sum += count * key
			If V1InStr("content ,loot ,notes ,mapinfo ,character ", column " ")
			{
				Loop Parse (column = "notes") ? V1StrReplace(key, "(n)", "`n") : key, (column = "notes") ? "§¢" : ";", A_Space
				{
					key_content := !A_LoopField ? (column = "content" ? Lang_Trans("global_none") : "") : (column = "mapinfo" && V1InStr(A_LoopField, ":")) ? V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, ":") -1) : A_LoopField, count_content := 0
					If (column = "mapinfo") && IsNumber(V1SubStr(A_LoopField, 1, -1)) ;currently unused: list occurrence of 1-20, 21-40, 41-60%... quant, rarity, pack-size
					{
						Continue
					}
					If !key_content || (column = "mapinfo") && (V1SubStr(key_content, 1, 1) = "-")
						Continue
					If (column = "loot" && V1InStr(key_content, "("))
						count_content := V1SubStr(key_content, V1InStr(key_content, "(") + 1), count_content := V1SubStr(count_content, 1, V1InStr(count_content, ")") - 1), key_content := V1SubStr(key_content, 1, V1InStr(key_content, " (") - 1)
					If Blank(sum_content[key_content])
						sum_content[key_content] := 0
					sum_content[key_content] += count * (count_content ? count_content : 1)
				}
			}
			If V1InStr("time ,map ,tier ,character ,league ", column " ")
				boxes.Push(count), boxes1.Push(percent), boxes2.Push((column = "character") ? V1StrReplace(key, "`n", " `n ") : key)
		}
		If V1InStr("deaths,portals,kills,run", column)
			boxes.Push((column = "run") ? FormatSeconds(sum, 0) : sum), boxes1.Push((column = "run") ? FormatSeconds(V1Round(sum/runs), 0) : Format("{:0.2f}", sum/runs))
		Else If V1InStr("content ,loot ,notes ,mapinfo ", column " ")
		{
			For key, val in sum_content
				list_content .= (Blank(list_content) ? "" : "§") val "x " key
			list_content := Sort(list_content, "D§ N R")
			Loop Parse list_content, "§"
			{
				count := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "x") - 1)
				percent := Format("{:0.2f}", count/runs * (column = "loot" ? 1 : 100)), text := A_Index, key := V1SubStr(A_LoopField, V1InStr(A_LoopField, " ") + 1)
				percent := (V1InStr(percent, ".") >= 4) ? V1SubStr(percent, 1, V1InStr(percent, ".") - 1) : percent
				boxes.Push(count), boxes1.Push(percent), boxes2.Push(V1StrReplace(key, "`n", " `n "))
			}
		}
		text := (boxes.Count() > 1) ? "." : ""
	}
	Else
	{
		pDate := V1SubStr(ini_section, 1, V1InStr(ini_section, " ") - 1), pTime := V1SubStr(ini_section, V1InStr(ini_section, " ") + 1), pCheck := LLK_HasVal(vars.maptracker.entries_copy[pDate], pTime,,,, 1)
		text := V1StrReplace(vars.maptracker.entries_copy[pDate][pCheck][ini_key], V1InStr("notes, character", ini_key) ? "(n)" : "; ", "`n")
		If (ini_key = "mapinfo")
			text := V1StrReplace(V1StrReplace(text, "`n- ", "¢"), "`n", "`n   "), text := V1StrReplace(text, "p | ", "p`n"), text := (V1SubStr(text, 1, 1) = "-") ? V1SubStr(text, 2) : text
		Else If (ini_key = "notes")
			text := V1StrReplace(text, "§", "¢")
	}

	If !Blank(text)
	{
		If (ini_section != "avgsum")
		{
			boxes := V1Array()
			Loop Parse text, (ini_key = "loot") ? "`n" : "¢", A_Space
				If !Blank(A_LoopField)
					boxes.Push(V1StrReplace(A_LoopField, "`n", " `n "))
			If !boxes.Count()
				Return
		}

		maptracker_tooltip := LLKGui.New("maptracker_tooltip", "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
		LLKGui.Color("maptracker_tooltip", settings.maptracker.colors.infopanel)
		LLKGui.Margin("maptracker_tooltip", 0, 0)
		LLKGui.Font("maptracker_tooltip", "s" settings.maptracker.fSize2 " cWhite", vars.system.font)

		LLK_PanelDimensions(boxes, settings.maptracker.fSize2, &width, &height), LLK_PanelDimensions(boxes1, settings.maptracker.fSize2, &width1, &height1), LLK_PanelDimensions(boxes2, settings.maptracker.fSize2, &width2, &height2)

		For index, text in boxes
		{
			If (column = "notes" || column = "character") && (ini_section = "avgsum")
				LLK_PanelDimensions(V1Array(boxes2[index]), settings.maptracker.fSize2, &wRow, &hRow)
			style := (ini_section = "avgsum") ? " 0x200" (index = 1 ? " Center" : " Right") : (ini_key = "mapinfo" && index = 1 && !vars.poe_version) ? " Center" : ""
			hwnd := LLKGui.Add("maptracker_tooltip", "Text", "Section " (index = 1 ? "" : " xs y+-1") . style " Border w" width . (hRow ? " h" hRow : ""), " " text " ")
			If (ini_section = "avgsum")
			{
				LLKGui.Add("maptracker_tooltip", "Text", "ys x+-1 0x200 Border w" width1 . (hRow ? " h" hRow : "") . (index = 1 ? " Center" : " Right"), " " boxes1[index] " ")
				If !Blank(boxes2[index])
					LLKGui.Add("maptracker_tooltip", "Text", "ys x+-1 Border w" width2 . (index = 1 ? " Center" : (column = "tier") ? " Right" : ""), " " boxes2[index] " ")
			}
			EUI_Position(ControlGetPos, , &yControl, , &hControl, hwnd)
			If (yControl + hControl >= vars.monitor.h * 0.69)
				Break
		}

		LLKGui.Show("maptracker_tooltip", "NA x10000 y10000")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " cHWND)
		If (ini_section = "avgsum")
			EUI_Position(WinGetPos, , &y, , , "ahk_id " vars.maptracker.second_row)
		EUI_Position(WinGetPos, , , &wGui, &hGui, "ahk_id " maptracker_tooltip)
		xPos := (x + wGui >= vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - wGui : x
		yPos := (y >= vars.monitor.y + vars.monitor.h/2) ? (y + h - hGui < vars.monitor.y ? vars.monitor.y : y + h - hGui) : (y + hGui >= vars.monitor.y + vars.monitor.h ? vars.monitor.y + vars.monitor.h - hGui : y)
		LLKGui.Show("maptracker_tooltip", "x" xPos " y" yPos)
		vars.hwnd.maptracker_logs.sum_tooltip := maptracker_tooltip
	}
}

Maptracker_Loot(mode := "")
{
	global vars, settings
	static last := V1Array()

	check := name := v_base := rarity := stack := ""
	If (mode = "clear")
		last := V1Array(), vars.maptracker.loot := 0

	If !vars.maptracker.map.date_time || (mode = "clear") || !Screenchecks_ImageSearch("stash") || vars.maptracker.pause
		Return
	Else If (mode = "back")
	{
		If !last.Count() || !vars.maptracker.loot
			Return
		check := last.Pop()
		vars.maptracker.map.loot[check.1] -= check.2
		If !vars.maptracker.map.loot[check.1]
			vars.maptracker.map.loot.Delete(check.1)
		Maptracker_GUI(1)
		LLK_ToolTip(Lang_Trans("maptracker_loot", 2), 0.5,,,, "Lime")
		Return
	}

	A_Clipboard := ""
	SendInput("^{c}")
	ErrorLevel := !ClipWait(0.1)
	If !A_Clipboard
	{
		LLK_ToolTip(Lang_Trans("global_error"),,,,, "red")
		Return
	}
	Else A_Clipboard := LLK_StringCase(A_Clipboard)

	Loop Parse A_Clipboard, "`n", "`r"
	{
		If (A_Index = 3)
			name := V1StrReplace(A_LoopField, "superior ")
		If (A_Index = 4) && !V1InStr(A_LoopField, "---")
			v_base := A_LoopField
		If StrMatch(A_LoopField, Lang_Trans("items_rarity"))
			rarity := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2)
		If StrMatch(A_LoopField, Lang_Trans("items_stack"))
		{
			stack := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), stack := V1SubStr(stack, 1, V1InStr(stack, "/") - 1)
			Loop Parse stack
				stack := (A_Index = 1) ? "" : stack, stack .= IsNumber(A_LoopField) ? A_LoopField : ""
		}
	}
	stack := !stack ? 1 : stack
	If (rarity = Lang_Trans("items_normal"))
		v_base := name
	Else If (rarity = Lang_Trans("items_unique"))
		v_base := ""

	If !name && !v_base
	{
		LLK_ToolTip(Lang_Trans("global_error", 3), 0.5,,,, "Red")
		Return
	}
	LLK_ToolTip(Lang_Trans("maptracker_loot", 1), 0.5,,,, "Lime")

	If Blank(vars.maptracker.map.loot[v_base ? v_base : name])
		vars.maptracker.map.loot[v_base ? v_base : name] := 0
	vars.maptracker.map.loot[v_base ? v_base : name] += stack

	last.Push(V1Array(v_base ? v_base : name, stack))
	Maptracker_GUI(1)
}

Maptracker_Mapinfo()
{
	global vars, settings

	check := index1 := ""
	v_map := vars.mapinfo.active_map ;short-cut variable
	parse := !vars.poe_version ? v_map.summary "; " : ""
	For index0, category in vars.mapinfo.categories
	{
		check := 0
		Loop 5
		{
			index1 := A_Index, check += v_map[category][5 - A_Index].Count() ? 1 : 0
			check += v_map[category][-1][A_Index].Count() ? 1 : 0
		}
		If !check
			Continue
		parse .= "- " category ":; "
		Loop 5
		{
			For index, val in v_map[category][5 - A_Index]
				parse .= val.1 "; "
			For index, val in v_map[category][-1][5 - A_Index]
				parse .= val.1 "; "
		}
	}
	For index, mechanic in v_map.content
		If !LLK_HasVal(vars.maptracker.map.content, mechanic)
			vars.maptracker.map.content.Push(mechanic)
	If (V1SubStr(parse, -1) = "; ")
		parse := V1SubStr(parse, 1, -2)
	vars.maptracker.map.mapinfo := parse, vars.mapinfo.active_map.expired := 1 ;flag to prevent the maptracker from logging the same map-info more than once
}

Maptracker_MechanicsCheck()
{
	global vars, settings
	static wait := ""

	pScreen_copy := pNeedle := LIST := ""
	check := 0, start := A_TickCount
	For mechanic, v_type in vars.maptracker.mechanics
		If (v_type = 2)
			check += (!settings.maptracker[mechanic] || !FileExist("img\Recognition (" vars.client.h "p)\Mapping Tracker\" mechanic . vars.poe_version ".bmp") ? 0 : 1)
	If wait || !check ;|| !LLK_IsBetween(vars.general.xMouse - vars.client.x, vars.client.x, vars.client.x + vars.client.w) || !LLK_IsBetween(vars.general.yMouse - vars.client.y, vars.client.y, vars.client.y + vars.client.h)
		Return
	wait := 1, pScreen := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)
	If settings.general.blackbars ;crop the screenshot if there are black bars
		pScreen_copy := Gdip_CloneBitmapArea(pScreen, vars.client.x - vars.monitor.x, 0, vars.client.w, vars.client.h,, 1), Gdip_DisposeImage(pScreen), pScreen := pScreen_copy

	For mechanic, v_type in vars.maptracker.mechanics
	{
		If !settings.maptracker[mechanic] || (v_type != 2) || !Blank(LLK_HasVal(vars.maptracker.map.content, mechanic)) || (mechanic = "expedition" && V1InStr(vars.log.areaID, "expedition"))
			Continue

		If !vars.pics.maptracker_checks[mechanic]
			vars.pics.maptracker_checks[mechanic] := LLK_ImageCache("img\Recognition (" vars.client.h "p)\Mapping Tracker\" mechanic . vars.poe_version ".bmp")
		pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.maptracker_checks[mechanic])

		If (0 < Gdip_ImageSearch(pScreen, pNeedle, &LIST,,,,, 10))
			vars.maptracker.map.content.Push(mechanic)
		Gdip_DisposeImage(pNeedle)
	}
	Gdip_DisposeImage(pScreen), Maptracker_GUI(), wait := 0
}

Maptracker_NoteAdd(cHWND := "")
{
	global vars

	item := ""
	A_Clipboard := ""
	SendInput("^{c}")
	ErrorLevel := !ClipWait(0.05)
	If Blank(A_Clipboard)
	{
		LLK_ToolTip(Lang_Trans("global_fail"),,,,, "red")
		Return
	}

	A_Clipboard := LLK_StringCase(A_Clipboard)
	Loop Parse A_Clipboard, "`n", "`r"
	{
		item := V1InStr(A_LoopField, "---") ? item : A_LoopField
		If (A_Index = 3) || V1InStr(A_LoopField, "---")
			Break
	}

	If Blank(item)
		Return
	add := (V1InStr(A_Clipboard, Lang_Trans("items_class") " " Lang_Trans("items_map fragments")) ? "" : "1#") item, LLK_ToolTip(Lang_Trans("global_success"), 0.5,,,, "Lime")
	Maptracker_NoteEdit(,, V1Array(add, V1InStr(A_Clipboard, Lang_Trans("items_class") " " Lang_Trans("items_map fragments"))))
}

Maptracker_NoteEdit(cHWND := "", array0 := "", add := "") ;array0 = [xPos, yPos, ini-file, section]
{
	global vars, settings
	static edit := "", toggle := 0, notes := V1Map("logs", V1Array(V1Array(), V1Array(), V1Array()), "tracker", V1Array(V1Array(), V1Array(), V1Array())), v_file := "", section := "", xTarget := "", yTarget := "", category := ""

	remove := input := pDate := pTime := pCheck := outer := ini_string := width := ""
	height := color := notes_added := w := h := xPos := yPos := ""
	ErrorLevel := !KeyWait("RButton")
	check := LLK_HasVal(vars.hwnd.maptrackernotes_edit, cHWND), panelPos := vars.maptracker.panelPos

	If (cHWND = "refresh") ;notes tagged with "#" are limited to X map runs, so the static arrays inside this function need to be refreshed each time notes "expire" after saving a run
	{
		notes.tracker := V1Array(V1Array(), V1Array(), V1Array())
		For index0, v_array in vars.maptracker.notes
			For index, note in v_array
				notes.tracker[index0].Push(note)
		vars.maptracker.notes := notes.tracker.Clone()
		Return
	}
	Else If IsNumber(V1SubStr(check, 1, 1)) ;long-clicking an entry in the panel which are arranged in arrays within an array: [[user-notes], [items], [scarabs]]
	{
		If !LLK_Progress(vars.hwnd.maptrackernotes_edit[check "_bar"], "LButton") ;long-clicking prevents annoying misclicks
			Return
		If (check = 0) ;the "notes" header is stored as "0" in the HWND object
			notes[category] := V1Array(V1Array(), V1Array(), V1Array())
		Else notes[category][V1SubStr(check, 1, 1)].RemoveAt(V1SubStr(check, V1InStr(check, "_") + 1)) ;else remove note X.Y
		remove := 1
	}
	Else If (check != "save") && !IsObject(add)
		category := !Blank(LLK_PatternMatch(A_Gui, "maptracker_logs", V1Array("0", "1"))) ? "logs" : "tracker"

	If (cHWND = "edit") ;clicking the notes-icon in the maptracker panel
		array0 := V1Array(vars.general.xMouse, vars.general.yMouse)
	Else If IsObject(add) ;omni-clicking an item while the note-editor is open
	{
		If (category = "logs") && V1InStr(add.1, "#") && IsNumber(V1SubStr(add.1, 1, V1InStr(add.1, "#") - 1))
			add.1 := V1SubStr(add.1, V1InStr(add.1, "#") + 1)
		If add.2
		{
			notes[category].3.InsertAt(1, add.1)
			If (notes[category].3.Count() > 5)
				notes[category].3.Pop()
		}
		Else notes[category].2.InsertAt(1, add.1)
	}
	Else If (check = "save") ;hitting ENTER when the edit-field is focused
	{
		input := V1StrReplace(LLK_ControlGet(vars.hwnd.maptrackernotes_edit.notes), "&", "&&")
		While (V1SubStr(input, 1, 1) = " ")
			input := V1SubStr(input, 2)
		While (V1SubStr(input, 0) = " ")
			input := V1SubStr(input, 1, -1)
		If Blank(input)
			Return
		notes[category].1.Push(input)
	}
	Else If !Blank(array0.3) ;right-clicking a notes-entry in the log-viewer
	{
		v_file := array0.3, section := array0.4, notes.logs := V1Array(V1Array(), V1Array(), V1Array())
		pDate := V1SubStr(section, 1, V1InStr(section, " ") - 1), pTime := V1SubStr(section, V1InStr(section, " ") + 1), pCheck := LLK_HasVal(vars.maptracker.entries_copy[pDate], pTime,,,, 1)
		Loop Parse vars.maptracker.entries_copy[pDate][pCheck].notes, "¢"
		{
			If Blank(A_LoopField)
				Continue
			outer := A_Index
			Loop Parse A_LoopField, "§"
				notes.logs[outer].Push(V1StrReplace(A_LoopField, "(n)", "`n"))
		}
	}

	If (category = "logs") && (add.1 || remove || input)
	{
		For key, v_array in notes.logs
		{
			For index, note in v_array
				ini_string .= (index = 1 ? "" : "§") . V1StrReplace(note, "`n", "(n)")
			ini_string .= "¢"
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" ini_string "`"", "ini" vars.poe_version "\map tracker log.ini", section, "notes")
		pDate := V1SubStr(section, 1, V1InStr(section, " ") - 1), pTime := V1SubStr(section, V1InStr(section, " ") + 1), pCheck := LLK_HasVal(vars.maptracker.entries[pDate], pTime,,,, 1)
		If pCheck
			vars.maptracker.entries[pDate][pCheck].notes := (ini_string = "¢¢¢") ? "" : V1StrReplace(ini_string, "(n)", "`n")
		Maptracker_Logs()
		If !LLK_HasVal(vars.maptracker.entries_copy[pDate], pTime,,,, 1)
			Return
	}

	If IsObject(array0)
		xTarget := array0.1, yTarget := array0.2
	toggle := !toggle, v_GUI_name := "maptrackernotes_edit" toggle
	v_maptracker_edit := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Fuchsia")
	EUI_Status(WinSetTransColor, "Fuchsia")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.maptrackernotes_edit.main, vars.hwnd.maptrackernotes_edit := V1Map("main", v_maptracker_edit), notes_copy := V1Array("777777777777777777777777777777")

	For key, v_array in notes[category]
		For index, note in v_array
			notes_copy.Push(note)
	LLK_PanelDimensions(notes_copy, settings.maptracker.fSize2, &width, &height)

	If (category = "tracker")
		vars.maptracker.notes := ""

	LLKGui.Add(v_GUI_name, "Pic", "Section x0 y0 Border BackgroundTrans h" height - 2 " w-1", "HBitmap:*" vars.pics.global.help)
	hwnd00 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border  BackgroundBlack", 0)
	vars.hwnd.help_tooltips["maptrackernotes_help"] := hwnd00
	hwnd := LLKGui.Add(v_GUI_name, "Text", "xp yp BackgroundTrans Center  Border w" width . (notes_copy.Count() > 1 ? " gMaptracker_NoteEdit" : ""), Lang_Trans("m_maptracker_notes") ":")
	hwnd0 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp  Disabled BackgroundBlack cRed Range0-500", 0)
	vars.hwnd.maptrackernotes_edit.0 := hwnd, vars.hwnd.maptrackernotes_edit.0_bar := hwnd0

	For index0, v_array in notes[category]
		For index, note in v_array
		{
			color := (index0 = 3) ? " cCCCC00" : ""
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs y+-1 BackgroundTrans Section Border  gMaptracker_NoteEdit w" width . color, " " V1StrReplace(note, "`n", " `n "))
			hwnd0 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp  Disabled BackgroundBlack cRed Range0-500", 0)
			notes_added := 1, vars.hwnd.maptrackernotes_edit[index0 "_" index] := hwnd, vars.hwnd.maptrackernotes_edit[index0 "_" index "_bar"] := hwnd0
			If (category = "tracker")
			{
				If !IsObject(vars.maptracker.notes)
					vars.maptracker.notes := V1Array(V1Array(), V1Array(), V1Array())
				vars.maptracker.notes[index0].Push(note)
			}
		}

	LLKGui.Font(v_GUI_name, "s" settings.maptracker.fSize2 - 4)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "Section xs y+-1  Lowercase cBlack -Wrap r1 w" width . (add.1 || remove || input ? "" : " Disabled"))
	hwnd0 := LLKGui.Add(v_GUI_name, "Button", "xp yp wp hp Default Hidden Center  gMaptracker_NoteEdit", "ok")
	vars.hwnd.maptrackernotes_edit.notes := hwnd, vars.hwnd.maptrackernotes_edit.save := hwnd0

	If vars.hwnd.maptracker_logs.main && WinActive("ahk_id " vars.hwnd.maptracker_logs.main)
	{
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " v_maptracker_edit)
	If (category = "logs")
		xPos := xTarget, yPos := (yTarget > vars.monitor.y + vars.monitor.h / 2) ? yTarget - h : yTarget
	Else xPos := PanelPos.x - (PanelPos.w > w ? 0 : w - PanelPos.w), yPos := panelPos.y + (panelPos.y < vars.monitor.y + vars.monitor.h/2 ? panelPos.h - 1 : -h)

	xPos := (w > PanelPos.w) && (xPos - (w - PanelPos.w) < vars.monitor.x) ? vars.monitor.x : xPos
	yPos := (yPos + h >= vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : (yPos < vars.monitor.y) ? vars.monitor.y : yPos

	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(v_maptracker_edit, "show", 1, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	ErrorLevel := !KeyWait(vars.hotkeys.tab)
	EUI_Status(ControlFocus, hwnd0)
	LLKGui.Control("-Disabled", hwnd)
	If (category = "tracker")
		Maptracker_GUI()
	EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
}

Maptracker_ParseDialogue(line)
{
	global vars, settings

	For mechanic, v_type in vars.maptracker.mechanics
		If (v_type = 1) && (V1InStr(vars.log.areaID, mechanic) || LLK_PatternMatch(vars.log.areaID, "", V1Array("affliction", "maven", "heist", "sanctum", "primordialboss", "harvestleagueboss"),,, 0)) ;don't track contents in league-specific instances (logbook, temple, syndicate hideouts, heists, etc.)
			Return

	For mechanic, v_type in vars.maptracker.mechanics
	{
		If (v_type = 2) || !settings.maptracker[mechanic] || !Blank(LLK_HasVal(vars.maptracker.map.content, mechanic))
			Continue
		For index, identifier in vars.lang["log_" mechanic . (V1InStr("expedition", mechanic) ? vars.poe_version : "")]
			If V1InStr(line, identifier, 1)
			{
				vars.maptracker.map.content.Push(mechanic)
				Return
			}
	}
}

Maptracker_Reminder()
{
	global vars, settings

	mechanics := 0
	ignore := V1Array("vaal area", "abyssal depths", "abyssal boss", "lab trial", "maven", "harvest", "delirium", "starfall crater", "baran", "veritania", "al-hezmin", "drox", "purifier", "enslaver", "eradicator", "constrictor", "ritual", "originator")

	For index, mechanic in vars.maptracker.map.content
	{
		For index0, mechanic0 in ignore
			If V1InStr(mechanic, mechanic0)
				Continue 2
		If (vars.mapinfo.active_map.tag = mechanic) ; don't show reminder in maps that are exclusive to mechanics, e.g. blight(-ravaged) maps
			Continue
		mechanics += 1
	}

	If mechanics
		LLK_ToolTip(Lang_Trans("maptracker_check"), 3, vars.monitor.x + vars.client.xc, vars.monitor.y,, "aqua", settings.general.fSize + 12,,, 1)
	ErrorLevel := !KeyWait(settings.maptracker.portal_hotkey_single)
}

Maptracker_Save(mode := 0)
{
	global vars, settings

	v_map := content := loot := run_count := note_count := notes := outer := character := ""
	league := ErrorLevel := v_object := ""
	v_map := vars.maptracker.map, backlog_kills := v_map.kills.Clone()
	If settings.maptracker.kills
		vars.maptracker.map.kills := (vars.maptracker.map.kills.Count() = 2) ? vars.maptracker.map.kills.2 - vars.maptracker.map.kills.1 : 0
	Else vars.maptracker.map.kills := 0

	For key, val in vars.maptracker.map.content
		content .= !content ? val : "; " val

	For key, val in vars.maptracker.map.loot
		loot .= (!loot ? "" : "; ") . key . (val > 1 ? " (" val ")" : "")

	If !mode
	{
		For index0, v_array in vars.maptracker.notes
		{
			For index, note in v_array
			{
				run_count := ""
				If V1InStr(note, "#") && IsNumber(V1SubStr(note, 1, V1InStr(note, "#") - 1))
					run_count := V1SubStr(note, 1, V1InStr(note, "#") - 1)
				note_count := Blank(note_count) ? 0 : note_count
				note := V1StrReplace(V1SubStr(note, run_count ? StrLen(run_count) + 2 : 1), "`n", "(n)")
				While (V1SubStr(note, 1, 1) = " ")
					note := V1SubStr(note, 2)
				While (V1SubStr(note, 0) = " ")
					note := V1SubStr(note, 1, -1)
				notes .= (index = 1 ? "" : "§") . note
				If run_count
					If (run_count = 1)
					{
						vars.maptracker.notes[index0][index] := "_remove_"
						Continue
					}
					Else vars.maptracker.notes[index0][index] := V1StrReplace(vars.maptracker.notes[index0][index], run_count "#", run_count - 1 "#")
				note_count += 1
			}
			notes .= "¢"
		}

		If !Blank(note_count) ;non-blank var implies that notes were present prior to saving, so check whether notes need to be removed after a map-run
		{
			Loop vars.maptracker.notes.Count()
			{
				outer := A_Index
				Loop vars.maptracker.notes[outer].Count()
					If (vars.maptracker.notes[outer][A_Index] = "_remove_")
						vars.maptracker.notes[outer].Delete(A_Index)
			}
			If !note_count ;if there aren't any notes left, clear the notes-array
				vars.maptracker.notes := ""
			Maptracker_NoteEdit("refresh"), Maptracker_GUI()
		}

		If settings.maptracker.character && vars.log.level
			character := settings.general.character "(n)" vars.log.character_class " (" vars.log.level ")" (settings.general.build ? "(n)" settings.general.build : "")
		If settings.maptracker.league
			league := Maptracker_League()

		ErrorLevel := EUI_Status(IniWrite, "map=" v_map.name "`ntier=" v_map.tier "`nrun=" v_map.time "`nportals=" v_map.portals "`ndeaths=" v_map.deaths "`nkills=" v_map.kills "`ncontent=" (!content ? 0 : content) "`nloot=" (!loot ? 0 : loot) . "`nmapinfo=" vars.maptracker.map.mapinfo "`ne-exp=" v_map.experience (v_map.experience && !V1InStr(v_map.experience, "?") ? "%" : "") "`nnotes=`"" (settings.maptracker.notes ? notes : "") "`"`ncharacter=`"" character "`"" . "`nleague=`"" (!league ? 0 : league) "`"", "ini" vars.poe_version "\map tracker log.ini", v_map.date_time)
		If IsObject(vars.maptracker.entries)
		{
			v_object := V1Map("content", !content ? 0 : content, "deaths", v_map.deaths, "e-exp", Blank(v_map.experience) ? "" : v_map.experience (!V1InStr(v_map.experience, "?") ? "%" : ""), "kills", v_map.kills, "loot", !loot ? 0 : loot, "map", v_map.name, "mapinfo", vars.maptracker.map.mapinfo, "notes", settings.maptracker.notes ? V1StrReplace(notes, "(n)", "`n") : "", "portals", v_map.portals, "run", v_map.time, "tier", v_map.tier + 0, "time", V1SubStr(v_map.date_time, V1InStr(v_map.date_time, " ") + 1), "character" , V1StrReplace(character, "(n)", "`n"), "league", league ? league : 0)
			If !IsObject(vars.maptracker.entries[V1SubStr(v_map.date_time, 1, V1InStr(v_map.date_time, " ") - 1)])
				vars.maptracker.entries[V1SubStr(v_map.date_time, 1, V1InStr(v_map.date_time, " ") - 1)] := V1Array()
			vars.maptracker.entries[V1SubStr(v_map.date_time, 1, V1InStr(v_map.date_time, " ") - 1)].InsertAt(1, v_object)
			LLK_Overlay(vars.hwnd.maptracker_logs.main, "destroy")
		}
	}
	If IsObject(vars.maptracker.map) && (vars.maptracker.map_prev != -1)
		vars.maptracker.map_prev := V1Map("date_time", vars.maptracker.map.date_time, "kills", backlog_kills)
	Else vars.maptracker.map_prev := V1Map()
	vars.maptracker.map := V1Map("date_time", vars.log.date_time, "id", vars.log.areaID, "seed", vars.log.areaseed, "tier", vars.log.areatier, "level", vars.log.arealevel, "portals", 1, "time", -1, "deaths", 0, "loot", V1Map(), "content", V1Array())
	Maptracker_Loot("clear")
	If WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
		Maptracker_Logs()
}

Maptracker_Timer()
{
	global vars, settings
	static inactive := "", mapname_replace := "", mapname_add := ""

	new := side_areas := active_map := ""
	If !settings.features.maptracker || vars.maptracker.drag
		Return

	If !mapname_replace
	{
		mapname_replace := V1Map("azmerileagueboss", "the king in the mists", "mavenboss", Lang_Trans("maps_maven"), "mavenhub", Lang_Trans("maps_maven_invitation"), "MapWorldsPrimordialBoss1", Lang_Trans("maps_hunger"), "MapWorldsPrimordialBoss2", Lang_Trans("maps_blackstar"), "MapWorldsPrimordialBoss3", Lang_Trans("maps_exarch"), "MapWorldsPrimordialBoss4", Lang_Trans("maps_eater"), "MapWorldsShapersRealm", Lang_Trans("maps_shaper"), "MapWorldsElderArena", Lang_Trans("maps_elder"), "MapWorldsElderArenaUber", Lang_Trans("maps_elder", 2), "harvestleagueboss", Lang_Trans("maps_oshabi"), "mapatziri1", Lang_Trans("maps_atziri"), "mapatziri2", Lang_Trans("maps_atziri", 2), "atlasexilesboss5", Lang_Trans("maps_sirus"), "synthesis_mapboss", Lang_Trans("maps_cortex"), "faridunleagueboss", Lang_Trans("maps_saresh"), "abyssleagueboss3", Lang_Trans("maps_zorath"), "AuguryLeagueBoss", Lang_Trans("maps_covenqueen"))
		mapname_add := V1Map("heist", Lang_Trans("maps_heist"), "expedition", Lang_Trans("maps_logbook"), "affliction", Lang_Trans("maps_delirium"), "MapAtlasEncounter_", Lang_Trans("maps_anomaly"))
	}

	If !(settings.maptracker.hide && vars.maptracker.pause) && !Maptracker_Check(2) && !WinExist("ahk_id " vars.hwnd.maptracker.main) && !WinExist("ahk_id " vars.hwnd.maptracker_logs.main) && !vars.hwnd.recombination.main && !vars.hwnd.lootfilter.main && (WinActive("ahk_group poe_window") || WinActive("ahk_id " vars.hwnd.maptracker_logs.main) || vars.settings.active = "mapping tracker") || vars.maptracker.toggle
		Maptracker_GUI(), inactive := 0
	Else If WinExist("ahk_id " vars.hwnd.maptracker.main) && (Maptracker_Check(2) && !vars.maptracker.toggle && !vars.maptracker.pause || settings.maptracker.hide && vars.maptracker.pause || WinExist("ahk_id " vars.hwnd.maptracker_logs.main) || vars.hwnd.recombination.main || vars.hwnd.lootfilter.main) ;else hide it
		inactive += 1
	Else inactive := 0

	If WinExist("ahk_id " vars.hwnd.maptracker.main) && (inactive = 2)
		LLK_Overlay(vars.hwnd.maptracker.main, "destroy")

	If Maptracker_Towncheck() && (vars.maptracker.refresh_kills = 2) && WinExist("ahk_id " vars.hwnd.maptracker.main) && !vars.maptracker.pause && Gui_Name(vars.hwnd.maptracker.main) ;flash the tracker as a reminder to update the kill-count
	{
		LLKGui.Color(Gui_Name(vars.hwnd.maptracker.main), (vars.maptracker.color = "Maroon") ? "Black" : "Maroon")
		LLKGui.Configure(Gui_Name(vars.hwnd.maptracker.main) ": -E0x20")
		vars.maptracker.color := (vars.maptracker.color = "Maroon") ? "Black" : "Maroon"
		LLKGui.Control("+Background" vars.maptracker.color, vars.hwnd.maptracker.delbar)
	}
	Else If (!Maptracker_Towncheck() || (vars.maptracker.refresh_kills > 2)) && (vars.maptracker.color = "Maroon") && WinExist("ahk_id " vars.hwnd.maptracker.main) && Gui_Name(vars.hwnd.maptracker.main) ;reset the tracker to black after updating the kill-count
	{
		LLKGui.Color(Gui_Name(vars.hwnd.maptracker.main), "Black")
		vars.maptracker.color := "Black"
		LLKGui.Control("+BackgroundBlack", vars.hwnd.maptracker.delbar)
	}

	If (vars.maptracker.last_kills || IsObject(vars.maptracker.map_prev)) && vars.log.areaID && !Maptracker_Check(2) && !Maptracker_Towncheck() && !V1InStr(vars.log.areaID, "_town")
		vars.maptracker.last_kills := "", vars.maptracker.map_prev := -1

	If !Maptracker_Check(2) || !settings.maptracker.sidecontent && Maptracker_Check(1) || vars.maptracker.pause ;when outside a map, don't advance the timer (or track character-movement between maps/HO)
	{
		vars.maptracker.map.died := 0
		Return
	}

	If (A_TimeIdle >= 10000) ;pause tracking when AFK for longer than 10 seconds
		Return

	If vars.poe_version && vars.maptracker.map.died && (vars.maptracker.map.seed != vars.log.areaseed) && !Maptracker_Check(1)
		vars.maptracker.map.seed := vars.log.areaseed, vars.maptracker.map.died := 0

	If !IsObject(vars.maptracker.map) ;entering the very first map
		Maptracker_Save(1), new := 1 ;flag to specify that this is a new map
	Else
	{
		If vars.poe_version && Blank(vars.log.areaname) && !Blank(vars.log.areaID)
			vars.log.areaname := Log_Get(vars.log.areaID, "areaname")

		If !vars.maptracker.map.name && vars.log.areaname ;get the map's name from the client.txt's area-name
		{
			If settings.maptracker.rename
				For key, val in mapname_replace ;some area-names may be replaced for better filtering
					If (key = vars.log.areaID)
					{
						vars.maptracker.map.name := Lang_Trans("maps_boss") ": " val
						Break
					}
			For key, val in mapname_add ;some area-names are modified for better clarity, e.g. "heist: bunker", "logbook: XYZ"
				If StrMatch(vars.log.areaID, key)
				{
					vars.maptracker.map.name := val ": " vars.log.areaname
					Break
				}
			vars.maptracker.map.name := !vars.maptracker.map.name ? vars.log.areaname : vars.maptracker.map.name
		}

		If !Maptracker_Check(1) && (vars.maptracker.map.id != vars.log.areaID || !V1InStr(vars.log.areaID, "sanctum") && vars.maptracker.map.seed != vars.log.areaseed) ;entering a new map
			Maptracker_Save(), new := 1

		vars.maptracker.map.portals += vars.maptracker.hideout && !new ? 1 : 0 ;entering through a portal from hideout? -> increase portal-count
		side_areas := V1Map("lab trial", "endgame_labyrinth_trials_", "abyssal boss", "abyss_boss", "abyssal depths", (vars.poe_version ? "abyss_depths" : "abyssleague"), "vaal area", "mapsidearea", "starfall crater", "SettlersBossFallenStar")

		If Maptracker_Check(1)
			For key, val in side_areas
			{
				If (!vars.poe_version && vars.log.areaID = "abyssleagueboss3") || !Blank(LLK_HasVal(vars.maptracker.map.content, key)) || !V1InStr(vars.log.areaID, val)
					Continue
				vars.maptracker.map.content.Push(key)
			}

		active_map := vars.mapinfo.active_map
		If settings.features.mapinfo && settings.maptracker.mapinfo && !vars.maptracker.map.mapinfo && !active_map.expired && (active_map.name || LLK_HasVal(vars.mapinfo.categories, vars.log.areaname, 1) || active_map.tag && V1InStr(vars.log.areaID, active_map.tag))
		{
			If LLK_PatternMatch(vars.mapinfo.active_map.tag, "", V1Array("mavenhub", "heist", "blight"))
				vars.maptracker.map.name := (settings.maptracker.rename && vars.mapinfo.active_map.tag = "mavenhub" ? Lang_Trans("maps_boss") ": " : "") LLK_StringCase(vars.mapinfo.active_map.name)
			Maptracker_Mapinfo() ;include map-info in logs
		}

		If vars.log.level && !vars.maptracker.map.experience
			vars.maptracker.map.experience := V1StrReplace(Leveltracker_Experience(), "%")
	}
	If new && settings.maptracker.kills ;if entered map is new and kill-tracker is enabled, create a reminder-tooltip that follows the mouse
		If (vars.maptracker.refresh_kills = 3) && vars.maptracker.last_kills
			vars.maptracker.map.kills := V1Array(vars.maptracker.last_kills), vars.maptracker.refresh_kills := 2
		Else ToolTip_Mouse("killtracker"), vars.maptracker.refresh_kills := 1 ;three-state flag used to determine which kill-count is parsed from the client-log and how the tracker needs to be colored
	vars.maptracker.map.time += 1 ;advance the timer

	If Maptracker_Check() && (vars.maptracker.refresh_kills > 2) ;when re-entering a map after updating the kill-tracker, set its state to 2 so it starts flashing again the next time the hideout is entered
		vars.maptracker.refresh_kills := 2
}

Maptracker_Towncheck()
{
	global vars, settings

	If V1RegExMatch(vars.log.areaID, "i)^hideout|heisthub|menagerie|sanctumfoyer|abyss_hub")
		Return 1
}
