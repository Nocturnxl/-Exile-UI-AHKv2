Init_mapinfo()
{
	global vars, settings, db, Json

	ErrorLevel := ID := check := check1 := font_height := font_width := ""
	If !FileExist("ini" vars.poe_version "\map info.ini")
	{
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\map info.ini", "Settings")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\map info.ini", "UI")
	}

	ini := IniBatchRead("ini" vars.poe_version "\map info.ini")
	If !ini.HasKey("pinned")
		If !vars.poe_version
		{
			ErrorLevel := EUI_Status(IniWrite, "001=1`n002=1`n003=1`n004=1`n007=1", "ini" vars.poe_version "\map info.ini", "pinned")
			ini.pinned := V1Map("001", 1, "002", 1, "003", 1, "004", 1, "007", 1)
		}
		Else
		{
			ErrorLevel := EUI_Status(IniWrite, "053=1`n054=1`n056=1", "ini" vars.poe_version "\map info.ini", "pinned")
			ini.pinned := V1Map("053", 1, "054", 1, "056", 1)
		}
	settings.mapinfo := V1Map("IDs", V1Map(), "pinned", V1Map())

	For key, val in ini.pinned
		settings.mapinfo.pinned[key] := val

	Loop Parse V1StrReplace(LLK_FileRead("data\english\map-info" vars.poe_version ".txt"), "`t"), "`n", "`r"
	{
		If !V1InStr(A_LoopField, "id=")
			Continue
		ID := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1), settings.mapinfo.IDs[ID] := V1Map("rank", !Blank(check := ini[ID].rank) ? check : (ID = "000" ? 3 : 0), "show", !Blank(check1 := ini[ID].show) ? check1 : 1)
	}

	settings.mapinfo.dColor := V1Array("00FF00", "FF8000", "FF0000", "FF00FF"), settings.mapinfo.eColor_default := V1Array("FF8000", "FFFF00", "009900", "00FF00")
	settings.mapinfo.dColor.0 := "FFFFFF", settings.mapinfo.eColor_default.0 := "FFFFFF"
	settings.mapinfo.color := V1Array(), settings.mapinfo.eColor := V1Array()
	Loop 5
		settings.mapinfo.color[5 - A_Index] := !Blank(check := ini.UI["difficulty " 5 - A_Index " color"]) ? check : settings.mapinfo.dColor[5 - A_Index] ,	settings.mapinfo.eColor[5 - A_Index] := !Blank(check := ini.UI["logbook " 5 - A_Index " color"]) ? check : settings.mapinfo.eColor_default[5 - A_Index]
	settings.mapinfo.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.mapinfo.fSize, &font_height, &font_width), settings.mapinfo.fHeight := font_height, settings.mapinfo.fWidth := font_width
	settings.mapinfo.trigger := !Blank(check := ini.settings["enable shift-clicking"]) ? check : 0
	settings.mapinfo.tabtoggle := !Blank(check := ini.settings["show panel while holding tab"]) ? check : 0
	settings.mapinfo.activation := !Blank(check := ini.settings.activation) ? check : "toggle"
	settings.mapinfo.position := !Blank(check := ini.settings.position) ? check : 2
	settings.mapinfo.roll_highlight := !Blank(check := ini.settings["highlight map rolls"]) ? check : 0, settings.mapinfo.roll_requirements := V1Map()
	settings.mapinfo.roll_colors := V1Array(!Blank(check := ini.UI["map rolls text color"]) ? check : "000000", !Blank(check1 := ini.UI["map rolls back color"]) ? check1 : "FFFF00")
	settings.mapinfo.roll_types := (!vars.poe_version ? V1Array("atlasdrops", "rarity", "pack size", "maps", "threads", "currency") : V1Array("rarity", "pack size", "monster rarity", "effectiveness", "waystones", ""))
	For index, val in settings.mapinfo.roll_types
		If val
			settings.mapinfo.roll_requirements[val] := !Blank(check := ini.UI[val " requirement"]) ? check : ""
}

Mapinfo_GUI(mode := 1)
{
	global vars, settings
	static toggle := 0

	summary := summary0 := summary1 := add := wSummary := hSummary := wSummary2 := hSummary2 := ""
	wPanels := hPanels := msc_count := wSpectrum := check := pic := hPic := hwnd := ""
	xControl := wControl := factor := hResize := pBitmap := hbmBitmap := style := yControl1 := ""
	outer := text := prefix := rolls := roll := color := spectrum := xPos := ""
	yPos := w_ := h_ := x := y := position := offset := w := ""
	h := ""
	v_map := vars.mapinfo.active_map ;short-cut variable
	If !v_map
		Return
	toggle := !toggle, v_GUI_name := "mapinfo" toggle
	mapinfo := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 " (mode = 2 ? " +E0x20" : ""))
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, 0, 0) ;% settings.mapinfo.fWidth/2, % settings.mapinfo.fWidth/2
	LLKGui.Font(v_GUI_name, "s" settings.mapinfo.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.mapinfo.main, vars.hwnd.mapinfo := V1Map("main", mapinfo), mod_count := 0

	If !vars.poe_version
		summary := summary0 := v_map.mods . Lang_Trans("maps_stats", 1) " | " v_map.atlasdrops . Lang_Trans("maps_stats", 2) " | " v_map.rarity . Lang_Trans("maps_stats", 3) " | " v_map.packsize . Lang_Trans("maps_stats", 4)
	Else summary := summary0 := v_map.mods . Lang_Trans("maps_stats2", 1) " | " v_map.rarity . Lang_Trans("maps_stats2", 2) " | " v_map.packsize . Lang_Trans("maps_stats2", 3) " | " v_map.monsterrarity . Lang_Trans("maps_stats2", 4) " | " v_map.monstereffect . Lang_Trans("maps_stats2", 5) , summary1 := v_map.waystones Lang_Trans("maps_stats2", 6) " | " v_map.revives " " Lang_Trans("mapinfo_rip")

	If !vars.poe_version
		Loop Parse "maps,threads,currency", "`,"
			add := " | " (!Blank(v_map[A_LoopField]) ? v_map[A_LoopField] . Lang_Trans("maps_stats", 4 + A_Index) : 0), summary .= add, summary1 .= V1StrReplace(add, Blank(summary1) ? " | " : "")

	dimensions := V1Array(), summary_array := V1Split(summary, "|", A_Space), summary_array0 := V1Split(summary0, "|", A_Space), summary_array1 := V1Split(summary1, "|", A_Space)
	LLK_PanelDimensions(summary_array, settings.mapinfo.fSize, &wSummary, &hSummary), LLK_PanelDimensions(summary_array1, settings.mapinfo.fSize, &wSummary2, &hSummary2)

	For index0, category in vars.mapinfo.categories
	{
		If Blank(category)
			Continue
		If V1InStr(category, "(")
			dimensions.Push(V1SubStr(category, 1, V1InStr(category, "(") - 2))
		Loop 5
		{
			For index, val in v_map[category][5 - A_Index]
				dimensions.Push((mode = 2) && V1InStr(val.1, ":") ? V1SubStr(val.1, 1, V1InStr(val.1, ":") - 1) : val.1), mod_count += (V1SubStr(val.2, 1, 1) != 3) ? 1 : 0
			For index, val in v_map[category][-1][5 - A_Index]
			{
				If (mode != 2)
					dimensions.Push(val.1)
				mod_count += (V1SubStr(val.2, 1, 1) != 3) ? 1 : 0
			}
		}
	}
	LLK_PanelDimensions(dimensions, settings.mapinfo.fSize, &wPanels, &hPanels), added := 0, yControl := hControl := 0, count := V1Map(), wPic := settings.mapinfo.fHeight*2 - 1
	wSummary0 := (vars.poe_version ? wSummary + settings.mapinfo.fWidth *3 : wSummary * summary_array0.Count())
	divisor := (wPanels + wPic - 1 > wSummary * summary_array0.Count()) ? 4 : summary_array0.Count()
	msc_count := LLK_HasVal(summary_array1, 0,,, 1).Count(), msc_count := (msc_count ? msc_count : 0)
	wPanels := wGUI := Max(wPanels + wPic - 1, wSummary * summary_array0.Count(), wSummary2 * (summary_array1.Count() - msc_count)), wSpectrum := wSummary * summary_array0.Count() - 2, wSpectrum1 := wSpectrum // mod_count
	While Mod(wGui, divisor)
		wGui += 1, wPanels += 1
	wPanels := wPanels - wPic + 1

	For index0, category in vars.mapinfo.categories
	{
		check := 0
		Loop 5
			check += v_map[category][5 - A_Index].Count() ? v_map[category][5 - A_Index].Count() : 0
		If (mode < 2)
			For index, v_array in v_map[category][-1]
				check += v_array.Count() ? v_array.Count() : 0
		If !check
			Continue
		count[category] := 0

		If (mode < 2)
		{
			pic := (V1InStr(category, "(") ? V1SubStr(category, V1InStr(category, "(") + 1, V1InStr(category, ")") - V1InStr(category, "(") - 1) : category), check += V1InStr(category, "(") ? 1 : 0
			hPic := Max(check*settings.mapinfo.fHeight - check + 1, settings.mapinfo.fHeight*2 - 1)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs x0 " (!added ? " y0" : " y" yControl + hControl - 1) " Section  Border BackgroundTrans w" wPic " h" hPic, " ")
			EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
			If !vars.pics.mapinfo[pic]
				vars.pics.mapinfo[pic] := Gdip_CreateBitmapFromFile("img\GUI\map-info\" pic . (category = "player" ? vars.poe_version : "") ".png")
			If V1InStr("area,heist", category)
				factor := hPic/wPic, hResize := V1Round(64 * factor), pBitmap := Gdip_CloneBitmapArea(vars.pics.mapinfo[pic],, 200 - hResize/2, 64, hResize,, 1)
			Else pBitmap := Gdip_CloneBitmapArea(vars.pics.mapinfo[pic],,, 64, V1Round(64 * (hPic/wPic)),, 1)
			hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)
			LLKGui.Add(v_GUI_name, "Pic", "xp yp h" hPic " w-1", "HBitmap:*" hbmBitmap)
			Gdip_DisposeImage(pBitmap), DeleteObject(hbmBitmap)
		}

		If V1InStr(category, "(")
		{
			LLKGui.Font(v_GUI_name, "underline")
			style := (mode < 2) ? "ys Section x+-1 y" yControl : "xs Section" . (added ? " y" yControl + hControl - 1 : "")
			hwnd := LLKGui.Add(v_GUI_name, "Text", style . (mode = 2 ? " Right" : " Center") "  Border w" wPanels . (mode = 2 ? " Right" : ""), " " V1SubStr(category, 1, V1InStr(category, "(") - 2) " ")
			LLKGui.Font(v_GUI_name, "norm")
			EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
			added += 1, count[category] += 1, yControl1 := yControl
		}

		Loop 5
		{
			outer := A_Index
			For index, val in v_map[category][5 - outer]
			{
				text := V1InStr(val.1, ":") && (mode = 2) ? V1SubStr(val.1, 1, V1InStr(val.1, ":") - 1) : val.1, prefix := ""
				If (mode < 2)
					style := !count[category] ? "ys x+-1 y" yControl : "xs y+-1"
				Else style := added ? "xs y" yControl + hControl - 1 : "xs"
				hwnd := LLKGui.Add(v_GUI_name, "Text", style . (!count[category] ? " Section" : "") " Border  w" wPanels " c" settings.mapinfo[(V1SubStr(val.2, 1, 1) = 3) ? "eColor" : "color"][settings.mapinfo.IDs[val.2].rank] (mode = 2 ? " Right" : "") . (check < 2 ? " 0x200 h" settings.mapinfo.fHeight*2 - 1 : ""), " " text " ")
				While vars.hwnd.mapinfo.HasKey(prefix "mod_" val.2)
					prefix := A_Index
				vars.hwnd.mapinfo[prefix "mod_" val.2] := hwnd, count[category] += 1, added += 1
				EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
				If (count[category] = 1)
					yControl1 := yControl
			}
		}
		LLKGui.Font(v_GUI_name, "strike")
		Loop 5
		{
			If (mode = 2)
				Break
			For index, val in v_map[category][-1][5 - A_Index]
			{
				text := V1InStr(val.1, ":") && (mode = 2) ? V1SubStr(val.1, 1, V1InStr(val.1, ":") - 1) : val.1, prefix := ""
				If (mode < 2)
					style := !count[category] ? "ys x+-1 y" yControl : "xs y+-1"
				Else style := added ? "xs y" yControl + hControl - 1 : "xs"
				hwnd := LLKGui.Add(v_GUI_name, "Text", style . (!count[category] ? " Section" : "") " Border  w" wPanels " c" settings.mapinfo[(V1SubStr(val.2, 1, 1) = 3) ? "eColor" : "color"][settings.mapinfo.IDs[val.2].rank] (mode = 2 ? " Right" : "") . (check < 2 ? " 0x200 h" settings.mapinfo.fHeight*2 - 1 : ""), " " text " ")
				While vars.hwnd.mapinfo.HasKey(prefix "mod_" val.2)
					prefix := A_Index
				vars.hwnd.mapinfo[prefix "mod_" val.2] := hwnd, count[category] += 1, added += 1
				EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
				If (count[category] = 1)
					yControl1 := yControl
			}
		}
		LLKGui.Font(v_GUI_name, "norm")
		If (mode = 2)
		{
			pic := (V1InStr(category, "(") ? V1SubStr(category, V1InStr(category, "(") + 1, V1InStr(category, ")") - V1InStr(category, "(") - 1) : category), check += V1InStr(category, "(") ? 1 : 0
			wPic := settings.mapinfo.fHeight*2 - 1, hPic := Max(check*settings.mapinfo.fHeight - check + 1, settings.mapinfo.fHeight*2 - 1)
			LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border BackgroundTrans y" yControl1 " h" yControl + hControl - yControl1 " w" wPic, " ")
			If !vars.pics.mapinfo[pic]
				vars.pics.mapinfo[pic] := Gdip_CreateBitmapFromFile("img\GUI\map-info\" pic . (category = "player" ? vars.poe_version : "") ".png")
			If V1InStr("area,heist", category)
				factor := hPic/wPic, hResize := V1Round(64 * factor), pBitmap := Gdip_CloneBitmapArea(vars.pics.mapinfo[pic],, 200 - hResize/2, 64, hResize,, 1)
			Else pBitmap := Gdip_CloneBitmapArea(vars.pics.mapinfo[pic],,, 64, V1Round(64 * (hPic/wPic)),, 1)
			hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)
			LLKGui.Add(v_GUI_name, "Pic", "xp yp h" hPic " w-1", "HBitmap:*" hbmBitmap)
			Gdip_DisposeImage(pBitmap), DeleteObject(hbmBitmap)
		}
	}

	panels := 0, rolls := settings.mapinfo.roll_types.Clone(), rolls.InsertAt(1, "mods")
	If (v_map.mods + v_map.atlasdrops > 0)
	{
		;Gui, %GUI_name%: Add, Text, % "xs BackgroundTrans x1 y" yControl + hControl " Section HWNDhwnd Center w" width + settings.mapinfo.fHeight*2 - 3, % summary
		For index, vSum in summary_array0
		{
			style := (index = 1 ? "xs Section y+" (yControl + hControl ? -1 : 0) " x" wGUI//2 - (wSummary * summary_array0.Count())//2 : "ys x+0"), roll := settings.mapinfo.roll_requirements[rolls[index]]
			color := settings.mapinfo.roll_highlight && !Blank(roll) && (V1SubStr(vSum, 1, -1) >= roll) ? " c" settings.mapinfo.roll_colors.1 : ""
			hwnd := LLKGui.Add(v_GUI_name, "Text", style "  BackgroundTrans Border Center w" wSummary . color, vSum)
			If color
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack c" settings.mapinfo.roll_colors.2, 100)
		}
		For index, vSum in summary_array1
		{
			If !vSum
				Continue
			panels += 1
			style := (panels = 1 ? "xs Section y+" (yControl + hControl ? -1 : 0) " x" wGUI//2 - ((!vars.poe_version ? wSummary * (summary_array1.Count() - msc_count) : wSummary2 * summary_array1.Count()))//2 : "ys x+0")
			roll := settings.mapinfo.roll_requirements[rolls[vars.poe_version ? index + 5 : index + 4]]
			If vars.poe_version && (index = 2)
				color := " c" settings.mapinfo.color[(v_map.revives < 4) ? 4 - v_map.revives : 1]
			Else color := settings.mapinfo.roll_highlight && !Blank(roll) && (V1SubStr(vSum, 1, -1) >= roll) ? " c" settings.mapinfo.roll_colors.1 : ""

			hwnd := LLKGui.Add(v_GUI_name, "Text", style "  BackgroundTrans Border Center w" (!vars.poe_version ? wSummary : wSummary2) . color, V1StrReplace(vSum, "  ", " "))
			If color && !(vars.poe_version && index = 2)
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack c" settings.mapinfo.roll_colors.2, 100)
		}
		added := 0, spectrum := V1Array(0, 0, 0, 0), spectrum[-1] := V1Array(0, 0, 0, 0), spectrum.0 := 0, spectrum[-1].0 := 0

		For index0, category in vars.mapinfo.categories
		{
			If !Blank(LLK_HasVal(vars.mapinfo.expedition_areas, V1InStr(category, "(") ? V1SubStr(category, 1, V1InStr(category, "(") - 2) : category))
				Continue
			Loop 5
			{
				spectrum[5 - A_Index] += v_map[category][5 - A_Index].Count() ? v_map[category][5 - A_Index].Count() : 0
				spectrum[-1][5 - A_Index] += v_map[category][-1][5 - A_Index].Count() ? v_map[category][-1][5 - A_Index].Count() : 0
			}
		}

		Loop 5
		{
			index0 := A_Index
			Loop spectrum[5 - A_Index]
			{
				style := !added ? "xs Section HWNDhwnd y+" settings.mapinfo.fHeight//5 " x" wGui/2 - (wSpectrum1 * mod_count)/2 : "ys x+0" ;(Mod(wSpectrum, mod_count) && LLK_IsBetween(added, Floor(mod_count/2), Ceil(mod_count/2)) ? (mod_count > 3 ? 2 : 1) : 0)
				hwnd := LLKGui.Add(v_GUI_name, "Progress", style " BackgroundBlack c" settings.mapinfo.color[5 - index0] " w" wSpectrum1 " h" settings.mapinfo.fHeight/3, 100)
				added += 1
			}
		}
		Loop 5
		{
			index0 := A_Index
			Loop spectrum[-1][5 - A_Index]
			{
				style := !added ? "xs Section HWNDhwnd y+" settings.mapinfo.fHeight//5 " x" wGui/2 - (wSpectrum1 * mod_count)/2 : "ys x+0" ;(Mod(wSpectrum, mod_count) && LLK_IsBetween(added, Floor(mod_count/2), Ceil(mod_count/2)) ? (mod_count > 3 ? 2 : 1) : 0)
				hwnd := LLKGui.Add(v_GUI_name, "Progress", style " BackgroundBlack Border c" settings.mapinfo.color[5 - index0] " w" wSpectrum1 " h" settings.mapinfo.fHeight/3, 100)
				added += 1
			}
		}
		EUI_Position(ControlGetPos, &xPos, &yPos, &w_, &h_, hwnd)
		LLKGui.Add(v_GUI_name, "Text", "Border BackgroundTrans x0 y" yControl + hControl - 1 " w" wGUI " h" yPos + h_ - (yControl + hControl) + settings.mapinfo.fHeight//4, " ")
	}

	If !mode
		EUI_Position(WinGetPos, &x, &y, , , "ahk_id " hwnd_old)
	Else
	{
		position := settings.mapinfo.position, offset := vars.client.h//50
		LLKGui.Show(v_GUI_name, "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.mapinfo.main)
		MouseGetPos(&xPos, &yPos)
		If (mode = 2)
			x := vars.client.x + vars.client.w - w, y := vars.client.y + vars.client.h/2 - h/2
		Else x := xPos + (V1InStr("12", position) ? -w/2 : (position = 3 ? -w - offset : offset)), y := yPos + (position = 1 ? -h - offset : (V1InStr("34", position)) ? -offset : (position = 2 ? 2*offset : 0))
		Gui_CheckBounds(&x, &y, w, h)
	}
	LLKGui.Show(v_GUI_name, (mode ? "NA " : "") "x" x " y" y)
	LLK_Overlay(mapinfo, "show", mode, v_GUI_name)

	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.mapinfo.main)
	If (w < 10)
		LLK_ToolTip(Lang_Trans("ms_map-info") ": " Lang_Trans("global_nothing"), 1.5,,,, "red"), LLK_Overlay(mapinfo, "destroy"), vars.mapinfo.active_map := ""
	LLK_Overlay(hwnd_old, "destroy"), vars.mapinfo.active_map.summary := summary
}

Mapinfo_Lineparse(line, &text, &value)
{
	global vars

	remove := remove2 := ""
	If !vars.poe_version && Lang_Match(line, vars.lang.mods_contract_alert, 0) ;remove the %-value from "per x% alert level" contract-mods
		remove := V1SubStr(line, V1InStr(line, vars.lang.mods_contract_alert.1)), remove := V1SubStr(remove, 1, V1InStr(remove, vars.lang.mods_contract_alert.2) + StrLen(vars.lang.mods_contract_alert.2) - 1) , remove2 := Lang_Trim(remove, vars.lang.mods_contract_alert), line := LLK_StringRemove(line, remove2 " , " remove2 "," remove2)

	Loop Parse line
	{
		If (A_Index = 1)
			text := "", value := ""
		If LLK_IsType(A_LoopField, "alpha") || V1InStr(",'", A_LoopField) || (A_LoopField = "-" && LLK_IsType(V1SubStr(line, A_Index + 1, 1), "alpha"))
			text .= A_LoopField
		Else If IsNumber(A_LoopField) || V1InStr(".", A_LoopField)
			value .= A_LoopField
	}
	text := V1StrReplace(text, "  ", " ")
	While (V1SubStr(text, 1, 1) = " ")
		text := V1SubStr(text, 2)
	While (V1SubStr(text, 0) = " ")
		text := V1SubStr(text, 1, -1)
}

Mapinfo_Parse(mode := 1, poe_version := "")
{
	global vars, settings, db
	static clip := ""
	__dynamic := V1Map()
	v_error := texts := values := text := value := check := enchant_text := enchant_value := ""
	magnitude_text := magnitude_value := index_check := expedition_npc := expedition_area := implicit_text := implicit_value := pushtext := ""
	tier := name := passes := affix := name_copy := ""
	If poe_version
		Return Mapinfo_Parse2(mode)

	item := vars.omnikey.item
	If mode
		clip := V1StrReplace(V1StrReplace(V1StrReplace(A_Clipboard, "`r`n", ";"), " — " Lang_Trans("items_unscalable")), " (augmented)")

	If LLK_PatternMatch(item.rarity, "", V1Array(Lang_Trans("items_normal"), Lang_Trans("items_unique"))) && !(V1InStr(item.name, "expedition logbook") || V1InStr(item.base, "expedition logbook"))
		v_error := V1Array(Lang_Trans("m_general_language", 3) ":`n" LLK_StringCase(Lang_Trans("items_normal") " && " Lang_Trans("items_unique")), 1.5, "Red")
	Else If item.unid
		v_error := V1Array(Lang_Trans("m_general_language", 3) ":`n" LLK_StringCase(Lang_Trans("items_unidentified")), 1.5, "Red")
	Else If V1InStr(clip, Lang_Trans("items_mapreward"))
		v_error := V1Array(Lang_Trans("m_general_language", 3) ":`nvaldo maps", 1.5, "Red")

	If v_error
	{
		LLK_ToolTip(v_error.1, v_error.2,,,, v_error.3), LLK_Overlay(vars.hwnd.mapinfo.main, "destroy"), vars.mapinfo.active_map := ""
		Return 0
	}

	If !IsObject(db.mapinfo)
		DB_Load("mapinfo")

	expedition_groups := db.mapinfo["expedition groups"].Clone(), vars.mapinfo.expedition_areas := db.mapinfo["expedition areas"].Clone(), vars.mapinfo.categories := db.mapinfo["mod types"].Clone(), vars.mapinfo.active_map := V1Map()
	For index, category in vars.mapinfo.categories
		vars.mapinfo.active_map[category] := V1Array()
	mod_count := 0, map_mods := V1Map(), content := V1Array(), mod_multi := 1, v_map := vars.mapinfo.active_map, mods := db.mapinfo.mods ;short-cut variables
	For key in v_map
		Loop 6
			v_map[key][5 - A_Index] := V1Array()

	Loop Parse clip, "`;"
	{
		If LLK_PatternMatch(A_LoopField, "{ ", V1Array(Lang_Trans("items_prefix"), Lang_Trans("items_suffix"), Lang_Trans("items_rareonly")))
		{
			mod_count += 1, texts := V1Array(), values := V1Array()
			Loop Parse A_LoopField, "`n"
			{
				If (A_Index = 1) || V1InStr(A_LoopField, Lang_Trans("items_deliriumreward")) || (V1SubStr(A_LoopField, 1, 1) = "(")
					Continue
				Mapinfo_Lineparse(Iteminfo_ModRangeRemove(A_LoopField), &text, &value)
				texts.Push(text)
				If IsNumber(value)
					values.Push(Format("{:0." (V1InStr(value, ".") ? 1 : 0) "f}", (mod_multi != 1) ? Floor(value * mod_multi) : value))
				Else values.Push("")
				check := "", value := ""
			}
			For index, text in texts
			{
				If mods.HasKey(text) && !LLK_HasKey(mods, text "|" texts[index + 1], 1) && !LLK_HasKey(mods, texts[index -1] "|" text, 1)
					map_mods[text] := map_mods.HasKey(text) ? map_mods[text] + values[index] : values[index]
				Else check .= !check ? text : "|" text, value .= !value ? values[index] : (V1InStr(check, " fewer trap") || V1SubStr(value, 0 - StrLen(values[index])) = values[index] || V1InStr(check, "inflict withered") ? "" : IsNumber(values[index]) ? "/" values[index] : "")
			}

			If check && mods.HasKey(check)
				map_mods[check] := value
			Else If check && !V1InStr(check, "also apply to rarity")
			{
				If mode && settings.general.dev
				{
					A_Clipboard := check
					LLK_ToolTip(check)
				}
				map_mods["unknown mod"] := !map_mods["unknown mod"] ? 1 : map_mods["unknown mod"] + 1
			}
		}
		Else If LLK_PatternMatch(A_LoopField, "", V1Array(Lang_Trans("items_elderguardian"))) || Lang_Match(A_LoopField, vars.lang.items_conqueror)
		{
			For outer in V1Array("", "")
				For mechanic in (outer = 1) ? V1Map("enslaver", 1, "eradicator", 1, "constrictor", 1, "purifier", 1) : V1Map("baran", 1, "drox", 1, "al-hezmin", 1, "veritania", 1)
					If V1InStr(A_LoopField, Lang_Trans("items_" mechanic), 1)
						content.Push(mechanic)
		}
		Else If V1InStr(A_LoopField, Lang_Trans("items_originator"))
			content.Push("originator")
		Else If V1InStr(A_LoopField, " (enchant)")
		{
			If (V1SubStr(A_LoopField, 1, 1) = "(")
				Continue
			Mapinfo_Lineparse(V1StrReplace(Iteminfo_ModRangeRemove(A_LoopField), " (enchant)"), &enchant_text, &enchant_value)
			If V1InStr(A_LoopField, Lang_Trans("mods_memory_magnitude"))
				Mapinfo_Lineparse(A_LoopField, &magnitude_text, &magnitude_value), mod_multi := Format("{:0.2f}", mod_multi + magnitude_value / 100)
			Else If mods.HasKey(enchant_text)
				map_mods[enchant_text] := map_mods.HasKey(enchant_text) ? map_mods[enchant_text] + enchant_value : enchant_value
		}
		Else If expedition_groups.HasKey(A_LoopField)
		{
			index_check := 1
			While LLK_HasVal(vars.mapinfo.expedition_areas, V1InStr(vars.mapinfo.categories[index_check], "(") ? V1SubStr(vars.mapinfo.categories[index_check], 1, V1InStr(vars.mapinfo.categories[index_check], "(") - 2) : vars.mapinfo.categories[index_check])
				index_check += 1
			expedition_npc := vars.mapinfo.expedition_npc := expedition_groups[A_LoopField], key := expedition_area " (" expedition_npc ")", vars.mapinfo.categories.InsertAt(index_check, key), v_map[key] := V1Array()
			Loop 6
				v_map[key][5 - A_Index] := V1Array()
		}
		Else If !Blank(LLK_HasVal(vars.mapinfo.expedition_areas, A_LoopField))
			expedition_area := LLK_StringCase(A_LoopField)
		Else If V1InStr(A_LoopField, " (implicit)")
		{
			If (V1SubStr(A_LoopField, 1, 1) = "(")
				Continue
			Mapinfo_Lineparse(V1StrReplace(Iteminfo_ModRangeRemove(A_LoopField), " (implicit)"), &implicit_text, &implicit_value)
			If (mods[implicit_text].type = "expedition")
			{
				pushtext := V1InStr(mods[implicit_text].text, ": +") ? V1StrReplace(mods[implicit_text].text, ": +", ": +" implicit_value,, 1) : V1InStr(mods[implicit_text].text, "%") ? V1StrReplace(mods[implicit_text].text, "%", implicit_value "%",, 1) : mods[implicit_text].text
				If !settings.mapinfo.IDs[mods[implicit_text].id].show
				{
					If !IsObject(v_map[key][-1][settings.mapinfo.IDs[mods[implicit_text].id].rank])
						v_map[key][-1][settings.mapinfo.IDs[mods[implicit_text].id].rank] := V1Array()
					v_map[key][-1][settings.mapinfo.IDs[mods[implicit_text].id].rank].Push(V1Array(pushtext, mods[implicit_text].id))
				}
				Else v_map[key][settings.mapinfo.IDs[mods[implicit_text].id].rank].Push(V1Array(pushtext, mods[implicit_text].id))
			}
		}
		Else If V1InStr(A_LoopField, Lang_Trans("items_maptier"))
			tier := V1SubStr(A_LoopField, -1), tier += 0
		Else
			For index, val in V1Array("atlasdrops", "rarity", "packsize", "maps", "threads", "currency")
			{
				If StrMatch(A_LoopField, Lang_Trans("items_map" val))
					__dynamic[val] := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), __dynamic[val] := V1StrReplace(V1StrReplace(__dynamic[val], "%"), "+")
				Else If (tier = 17) && (index > 3) && Blank(__dynamic[val])
					__dynamic[val] := 0
			}
	}

	If !item.itembase_copy
	{
		name := item.name_copy, passes := 0
		Loop
		{
			If (passes = 2)
				Break
			Loop
			{
				If (A_Index > StrLen(name))
				{
					affix := ""
					Break
				}
				affix := V1SubStr(name, 1, A_Index)
				If V1InStr(vars.omnikey.clipboard, Lang_Trans("items_affix", 1) . affix . Lang_Trans("items_affix", 2))
				{
					name := LLK_StringRemove(name, affix " , " affix "," affix), affix := "", passes += 1
					Continue 2
				}
			}
			Loop
			{
				If (A_Index > StrLen(name))
				{
					passes += 1, affix := ""
					Break
				}
				affix := V1SubStr(name, 1 - A_Index)
				If V1InStr(vars.omnikey.clipboard, Lang_Trans("items_affix", 1) . affix . Lang_Trans("items_affix", 2))
				{
					name := LLK_StringRemove(name, affix " , " affix "," affix), affix := "", passes += 1
					Continue 2
				}
			}
		}
	}
	Else name := item.itembase_copy
	name := Lang_Trim(name, vars.lang.items_mapname)

	For key, val in db.mapinfo.localization
		If V1InStr(name, key)
			name := V1StrReplace(name, key, val)

	For map_mod, value in map_mods
	{
		If (V1SubStr(mods[map_mod].text, 0) = ":")
			pushtext := mods[map_mod].text " " value
		Else pushtext := V1InStr(mods[map_mod].text, ": +") || V1InStr(mods[map_mod].text, ": -") ? V1StrReplace(V1StrReplace(mods[map_mod].text, ": -", ": -" value), ": +", ": +" value,, 1) : V1InStr(mods[map_mod].text, "%") ? V1StrReplace(mods[map_mod].text, "%", value "%",, 1) : mods[map_mod].text
		pushtext := V1StrReplace(pushtext, "(n)", "`n")
		If !settings.mapinfo.IDs[mods[map_mod].id].show
		{
			If !IsObject(v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank])
				v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank] := V1Array()
			v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank].Push(V1Array(pushtext, mods[map_mod].id))
		}
		Else v_map[mods[map_mod].type][settings.mapinfo.IDs[mods[map_mod].id].rank].Push(V1Array(pushtext, mods[map_mod].id))
	}

	For key, val in V1Map("maven's invitation", "mavenhub", "expedition logbook", "expedition", "contract:", "heist", "blueprint:", "heist", "writing invitation", "primordialboss1", "polaric invitation", "primordialboss2", "incandescent invitation", "primordialboss3", "screaming invitation", "primordialboss4", "blighted ", "blight", "blight-ravaged ", "blight")
		If V1InStr(item.name "`n" item.itembase, key)
		{
			v_map.tag := val
			Break
		}
	v_map.atlasdrops := __dynamic["atlasdrops"], v_map.rarity := __dynamic["rarity"], v_map.packsize := __dynamic["packsize"], v_map.maps := __dynamic["maps"], v_map.threads := __dynamic["threads"], v_map.currency := __dynamic["currency"], v_map.name := name, v_map.name_copy := name_copy, v_map.mods := mod_count, v_map.english := item.name "`n" item.itembase
	If content.Count()
		v_map.content := content.Clone()
	Return 1
}

Mapinfo_Parse2(mode)
{
	global vars, settings, db
	static clip := ""

	v_error := v_map := check := item_level := raw_text := enchants := v_mod := mod_full := ""
	mod_group := match := text := value := pushtext := ""
	item := vars.omnikey.item
	If mode
		clip := V1StrReplace(V1StrReplace(V1StrReplace(A_Clipboard, "{", "|{"), " — " Lang_Trans("items_unscalable")), " (augmented)")

	If LLK_PatternMatch(item.rarity, "", V1Array(Lang_Trans("items_normal"), Lang_Trans("items_unique")))
		v_error := V1Array(Lang_Trans("m_general_language", 3) ":`n" LLK_StringCase(Lang_Trans("items_normal") " && " Lang_Trans("items_unique")), 1.5, "Red")
	Else If item.unid
		v_error := V1Array(Lang_Trans("m_general_language", 3) ":`n" LLK_StringCase(Lang_Trans("items_unidentified")), 1.5, "Red")

	If v_error
	{
		LLK_ToolTip(v_error.1, v_error.2,,,, v_error.3), LLK_Overlay(vars.hwnd.mapinfo.main, "destroy"), vars.mapinfo.active_map := ""
		Return 0
	}

	If !IsObject(db.mapinfo)
		DB_Load("mapinfo")

	vars.mapinfo.categories := db.mapinfo["mod types"].Clone(), vars.mapinfo.active_map := V1Map()
	For index, category in vars.mapinfo.categories
		vars.mapinfo.active_map[category] := V1Array()
	mod_count := 0, map_mods := V1Map(), v_map := vars.mapinfo.active_map, mods := db.mapinfo.mods, parsed_lines := V1Map(), v_map.mods := v_map.atlasdrops := v_map.waystones := v_map.quantity := v_map.rarity := v_map.monstereffect := v_map.monsterrarity := v_map.packsize := 0

	For key in v_map
		Loop 6
			v_map[key][5 - A_Index] := V1Array()

	Loop Parse clip, "`n", "`r"
	{
		If !v_map.name
			If !V1InStr(A_LoopField, Lang_Trans("system_parenthesis"))
				Continue
			Else v_map.name := A_LoopField

		If V1InStr(A_LoopField, Lang_Trans("items_map_revives"))
			v_map.revives := V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), v_map.revives := (check := V1InStr(v_map.revives, " (")) ? V1SubStr(v_map.revives, 1, check - 1) : v_map.revives
		Else If V1InStr(A_LoopField, Lang_Trans("items_map_monstereffect"))
			v_map.monstereffect := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.monstereffect := (check := V1InStr(v_map.monstereffect, " (")) ? V1SubStr(v_map.monstereffect, 1, check - 1) : v_map.monstereffect, v_map.monstereffect := Trim(v_map.monstereffect, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_map_monsterrarity"))
			v_map.monsterrarity := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.monsterrarity := (check := V1InStr(v_map.monsterrarity, " (")) ? V1SubStr(v_map.monsterrarity, 1, check - 1) : v_map.monsterrarity, v_map.monsterrarity := Trim(v_map.monsterrarity, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_map_waystonechance"))
			v_map.waystones := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.waystones := (check := V1InStr(v_map.waystones, " (")) ? V1SubStr(v_map.waystones, 1, check - 1) : v_map.waystones, v_map.waystones := Trim(v_map.waystones, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_mapquantity"))
			v_map.quantity := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.quantity := (check := V1InStr(v_map.quantity, " (")) ? V1SubStr(v_map.quantity, 1, check - 1) : v_map.quantity, v_map.quantity := Trim(v_map.quantity, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_maprarity"))
			v_map.rarity := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.rarity := (check := V1InStr(v_map.rarity, " (")) ? V1SubStr(v_map.rarity, 1, check - 1) : v_map.rarity, v_map.rarity := Trim(v_map.rarity, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_mappacksize", vars.poe_version))
			v_map.packsize := V1SubStr(A_LoopField, V1InStr(A_LoopField, "+") + 1), v_map.packsize := (check := V1InStr(v_map.packsize, " (")) ? V1SubStr(v_map.packsize, 1, check - 1) : v_map.packsize, v_map.packsize := Trim(v_map.packsize, "%")
		Else If V1InStr(A_LoopField, Lang_Trans("items_ilevel"))
		{
			item_level := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2)
			raw_text := V1SubStr(clip, V1InStr(clip, Lang_Trans("items_ilevel"))), raw_text := V1SubStr(raw_text, V1InStr(raw_text, "-`r`n") + 3)
			Break
		}
	}

	If V1InStr(raw_text, "(enchant)")
	{
		Loop Parse V1SubStr(raw_text, 1, V1InStr(raw_text, "`r`n---") - 1), "`n", "`r "
			enchants .= (!enchants ? "" : "`r`n|") "{enchant}`r`n" V1StrReplace(A_LoopField, " (enchant)")
		raw_text := enchants "`r`n" V1SubStr(raw_text, V1InStr(raw_text, "|"))
	}
	Else raw_text := V1SubStr(raw_text, V1InStr(raw_text, "|") + 1)

	If (check := V1InStr(raw_text, "`r`n---"))
		raw_text := V1SubStr(raw_text, 1, check - 1)

	Loop Parse raw_text, "`|", "`r`n "
	{
		v_mod := V1SubStr(A_LoopField, V1InStr(A_LoopField, "`n") + 1), mod_full := A_LoopField
		If (check := V1InStr(v_mod, "`n("))
			v_mod := Trim(V1SubStr(v_mod, 1, check - 1), "`r ")

		mod_group := match := ""
		Loop Parse v_mod, "`n", "`r "
			Mapinfo_Lineparse(Iteminfo_ModRangeRemove(A_LoopField), &text, &value), parsed_lines[text] := !parsed_lines[text] ? value : parsed_lines[text] + value, mod_group .= (!mod_group ? "" : "`n") text

		For key, val in db.mapinfo.mods
			If V1RegExMatch(mod_group, "i)(^|\n)" V1StrReplace(key, "|", ".*"))
			{
				v_map.mods += V1InStr(mod_full, "{enchant}") || match ? 0 : 1, match := 1
				Loop Parse key, "|"
					If V1InStr(key, "|")
						map_mods[key] .= (A_Index = 1 ? "" : "/") . parsed_lines[A_LoopField]
					Else map_mods[key] := parsed_lines[A_LoopField]
				If V1InStr(val.ID, "044") || (val.ID = 44)
					map_mods[key] := V1SubStr(map_mods[key], 1, V1InStr(map_mods[key], "/") - 1) ;freeze/ignite/shock hybrid mod is always X/X/X %, so simply display as X%
			}

		If !match
		{
			map_mods["unknown mod"] := !map_mods["unknown mod"] ? 1 : map_mods["unknown mod"] + 1, v_map.mods += 1
			If mode && settings.general.dev
				LLK_ToolTip("unknown mod:`n" mod_group, 2)
		}
	}

	For map_mod, value in map_mods
	{
		If (V1SubStr(mods[map_mod].text, 0) = ":")
			pushtext := mods[map_mod].text " " value
		Else pushtext := V1InStr(mods[map_mod].text, ": +") || V1InStr(mods[map_mod].text, ": -") ? V1StrReplace(V1StrReplace(mods[map_mod].text, ": -", ": -" value), ": +", ": +" value,, 1) : V1InStr(mods[map_mod].text, "%") ? V1StrReplace(mods[map_mod].text, "%", value "%",, 1) : mods[map_mod].text
		pushtext := V1StrReplace(pushtext, "(n)", "`n")
		If !settings.mapinfo.IDs[mods[map_mod].id].show
		{
			If !IsObject(v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank])
				v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank] := V1Array()
			v_map[mods[map_mod].type][-1][settings.mapinfo.IDs[mods[map_mod].id].rank].Push(V1Array(pushtext, mods[map_mod].id))
		}
		Else v_map[mods[map_mod].type][settings.mapinfo.IDs[mods[map_mod].id].rank].Push(V1Array(pushtext, mods[map_mod].id))
	}
	Return 1
}

Mapinfo_Rank(v_hotkey)
{
	global vars, settings

	check := control := ErrorLevel := ""
	search := (vars.general.wMouse = vars.hwnd.settings.main) ? 1 : 0
	check := LLK_HasVal(!search ? vars.hwnd.mapinfo : vars.hwnd.settings, vars.general.cMouse), control := V1SubStr(check, V1InStr(check, "_") + 1)

	If !check
		Return

	If IsNumber(v_hotkey)
		ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.IDs[control].rank := v_hotkey), "ini" vars.poe_version "\map info.ini", control, "rank")
	Else ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.IDs[control].show := !settings.mapinfo.IDs[control].show), "ini" vars.poe_version "\map info.ini", control, "show")
	If !search
		Mapinfo_Parse(0, vars.poe_version), Mapinfo_GUI(0)
	Else Settings_menu("map-info",, 0)
	ErrorLevel := !KeyWait(Hotkeys_RemoveModifiers(A_ThisHotkey))
}
