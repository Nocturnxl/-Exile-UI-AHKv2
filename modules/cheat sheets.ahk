Init_cheatsheets()
{
	global vars, settings

	ErrorLevel := check := font_height := font_width := ""
	If !FileExist("ini" vars.poe_version "\cheat-sheets.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\cheat-sheets.ini", "settings")

	If FileExist("cheat-sheets 2\[sample] expedition island rumors\")
	{
		ErrorLevel := EUI_Status(DirDelete, "cheat-sheets 2\[sample] expedition island rumors\", 1)
		If FileExist("cheat-sheets 2\expedition island rumors\")
			ErrorLevel := EUI_Status(DirMove, "cheat-sheets 2\expedition island rumors\", "cheat-sheets 2\expedition rumors\", 2)
	}

	settings.cheatsheets := V1Map(), ini := IniBatchRead("ini" vars.poe_version "\cheat-sheets.ini")
	settings.cheatsheets.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.cheatsheets.fSize, &font_height, &font_width), settings.cheatsheets.fHeight := font_height, settings.cheatsheets.fWidth := font_width
	settings.cheatsheets.dColors := V1Array("Lime", "Yellow", "Red", "Aqua")
	settings.cheatsheets.colors := V1Array(), settings.cheatsheets.colors[0] := "White"
	settings.cheatsheets.modifiers := V1Array("alt", "ctrl")
	settings.cheatsheets.modifier := !Blank(check := ini.settings["modifier-key"]) ? check : "alt"
	If Blank(LLK_HasVal(settings.cheatsheets.modifiers, settings.cheatsheets.modifier)) ;force alt if modifier-key is an unexpected key
		settings.cheatsheets.modifier := "alt"
	Loop 4
		settings.cheatsheets.colors[A_Index] := !Blank(check := ini.UI["rank " A_Index " color"]) ? check : settings.cheatsheets.dColors[A_Index]
	vars.cheatsheets.count_advanced := 0 ;save number of advanced sheets (used in the settings menu to determine if list of advanced sheets will be shown or not)

	;rebuild list of cheat-sheets
	vars.cheatsheets.list := V1Map(), vars.cheatsheets.samples := V1Array()
	Loop Files "cheat-sheets" vars.poe_version "\[sample]*", "D"
		vars.cheatsheets.samples.Push(V1Map("folder", A_LoopFilePath, "version", LLK_IniRead(A_LoopFilePath "\info.ini", "general", "version")))
	Loop Files "cheat-sheets" vars.poe_version "\*", "D"
		If !V1InStr(A_LoopFileName, "[")
			vars.cheatsheets.list[A_LoopFileName] := V1Map()

	For key in vars.cheatsheets.list
	{
		If !IsObject(vars.cheatsheets[key])
			vars.cheatsheets[key] := V1Map()
		ini := IniBatchRead("cheat-sheets" vars.poe_version "\" key "\info.ini")
		vars.cheatsheets.list[key].enable := !Blank(check := ini.general.enable) ? check : 1
		vars.cheatsheets.list[key].area := !Blank(check := ini.general["image search"]) ? check : "static"
		vars.cheatsheets.list[key].type := !Blank(check := ini.general.type) ? check : "images"
		vars.cheatsheets.list[key].activation := !Blank(check := ini.general.activation) ? check : "hold"
		vars.cheatsheets.list[key].version := !Blank(check := ini.general.version) ? check : 0
		vars.cheatsheets.list[key].scale := !Blank(check := ini.UI.scale) ? check : 1
		vars.cheatsheets.list[key].pos := !Blank(check := ini.UI.position) ? check : "2,2"
		vars.cheatsheets.list[key].pos := V1Array(V1SubStr(vars.cheatsheets.list[key].pos, 1, 1), V1SubStr(vars.cheatsheets.list[key].pos, 3, 1))
		Loop Parse ini["image search"]["last coordinates"], "`,"
		{
			If (A_Index = 1)
				vars.cheatsheets.list[key].x1 := A_LoopField
			Else If (A_Index = 2)
				vars.cheatsheets.list[key].y1 := A_LoopField
			Else If (A_Index = 3)
				vars.cheatsheets.list[key].x2 := A_LoopField
			Else vars.cheatsheets.list[key].y2 := A_LoopField
		}

		If (vars.cheatsheets.list[key].type = "advanced")
		{
			vars.cheatsheets.count_advanced += 1
			vars.cheatsheets.list[key].variation := !Blank(check := ini.general["image search variation"]) ? check : 0 ;each sheet has its own imgsearch-variation (strictness) which is determined on-the-fly, then saved for future use
			vars.cheatsheets.list[key].entries := V1Map() ;store the entries here
			For kEntry, vEntry in ini.entries
			{
				vars.cheatsheets.list[key].entries[kEntry] := V1Map("panels", V1Array(), "ranks", V1Array()) ;each entry has panels which may also be ranked
				Loop 4
				{
					vars.cheatsheets.list[key].entries[kEntry].panels[A_Index] := V1StrReplace(ini[kEntry]["panel " A_Index], "^^^", "`n")
					vars.cheatsheets.list[key].entries[kEntry].ranks[A_Index] := !Blank(check := ini[kEntry]["panel " A_Index " rank"]) ? check : 0
				}
			}
		}
		Else If (vars.cheatsheets.list[key].type = "app")
			vars.cheatsheets.list[key].title := ini.general["app title"]
		Else If (vars.cheatsheets.list[key].type = "images")
			vars.cheatsheets.list[key].header := !Blank(check := ini.general["00-position"]) ? check : "top"
	}
}

Cheatsheet_Activate(name, v_hotkey := "")
{
	global vars, settings

	v_type := vars.cheatsheets.list[name].type, activation := vars.cheatsheets.list[name].activation
	vars.cheatsheets.active := V1Map("name", name, "type", v_type, "toggle", GetKeyState("alt", "P") + GetKeyState("ctrl", "P") + GetKeyState("shift", "P"))

	Switch v_type
	{
		Case "images":
			Cheatsheet_Image(name)
			If (activation = "hold") && (vars.cheatsheets.active.toggle < 2)
			{
				While !Blank(v_hotkey) && GetKeyState(v_hotkey, "P") || GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P") ;key-release cannot be placed in the function itself because it may be called multiple times via hotkeys (unlike app-based and advanced sheets)
					Sleep(50)
				Cheatsheet_Close()
			}
		Case "app":
			Cheatsheet_App(name, v_hotkey)
		Case "advanced":
			Cheatsheet_Advanced(name, v_hotkey)
	}
}

Cheatsheet_Add(name, v_type)
{
	global vars, settings

	xPos := yPos := width := height := v_error := ""
	EUI_Position(WinGetPos, &xPos, &yPos, &width, &height, "ahk_id " vars.hwnd.settings.name)
	name := Trim(name, " ")
	Loop Parse name
	{
		If !LLK_IsType(A_LoopField, "alnum")
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 3), 2, xPos, yPos + height,, "red")
			Return
		}
	}
	If (name = "")
	{
		LLK_ToolTip(Lang_Trans("global_errorname"), 1.5, xPos, yPos + height,, "red")
		Return
	}
	If FileExist("cheat-sheets" vars.poe_version "\" name "\")
		If !Gui_MsgBox("cheatsheet duplicate", Lang_Trans("global_errorname", 4), Lang_Trans("cheat_duplicate"),, V1Array("yes", "no"), "Center")
		{
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.settings.main)
			Return
		}
	ErrorLevel := EUI_Status(DirDelete, "cheat-sheets" vars.poe_version "\" name, 1)
	If FileExist("cheat-sheets" vars.poe_version "\" name "\")
		v_error := 1, LLK_FilePermissionError("delete", A_ScriptDir "\cheat-sheets" vars.poe_version "\" name)
	ErrorLevel := EUI_Status(DirCreate, "cheat-sheets" vars.poe_version "\" name)
	If !v_error && !FileExist("cheat-sheets" vars.poe_version "\" name "\")
		v_error := 1, LLK_FilePermissionError("create", A_ScriptDir "\cheat-sheets" vars.poe_version "\" name)

	If v_error
		Return
	types := V1Array("images", "app", "advanced"), v_type := LLK_HasVal(V1Array(Lang_Trans("m_cheat_images"), Lang_Trans("m_cheat_app"), Lang_Trans("m_cheat_advanced")), v_type)
	If !v_type
		Return
	ErrorLevel := EUI_Status(IniWrite, 1, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "enable")
	ErrorLevel := EUI_Status(IniWrite, types[v_type], "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "type")
	ErrorLevel := EUI_Status(IniWrite, 1, "cheat-sheets" vars.poe_version "\" name "\info.ini", "UI", "scale")
	ErrorLevel := EUI_Status(IniWrite, "2,2", "cheat-sheets" vars.poe_version "\" name "\info.ini", "UI", "position")
	ErrorLevel := EUI_Status(IniWrite, "static", "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "image search")
	ErrorLevel := EUI_Status(IniWrite, "hold", "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "activation")
	Settings_menu("cheat-sheets")
}

Cheatsheet_Advanced(name, v_hotkey := "")
{
	global vars, settings

	pHaystack := pNeedle := x1 := x2 := y1 := y2 := pResult := result := ""
	panel1 := panel2 := panel3 := panel4 := hwnd := style := color := w := ""
	height := xPos := xScreenOffset := ErrorLevel := ""
	variation := vars.imagesearch.variation
	If GetKeyState("RButton", "P") && !A_Gui
	{
		Cheatsheet_Calibrate()
		Return
	}

	If !V1InStr(A_Gui, "cheatsheet_menu")
	{
		pHaystack := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)
		LLK_ToolTip(Lang_Trans("global_scan"), 0, vars.general.xMouse + vars.client.w/100, vars.general.yMouse, "cheatsheet")
		While (v_hotkey && GetKeyState(v_hotkey, "P") || GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")) && (variation <= 75)
		{
			Loop Files "cheat-sheets" vars.poe_version "\" name "\[check] *.bmp"
			{
				If !vars.pics.cheatsheets_checks[name " " A_LoopFileName]
					vars.pics.cheatsheets_checks[name " " A_LoopFileName] := LLK_ImageCache(A_LoopFilePath)
				pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.cheatsheets_checks[name " " A_LoopFileName])

				If (pNeedle <= 0)
					Continue
				x1 := (vars.general.xMouse - vars.client.x - vars.client.w/3 < 0) ? 0 : vars.general.xMouse - vars.client.x - vars.client.w/3
				x2 := (vars.general.xMouse - vars.client.x + vars.client.w/3 > vars.client.w) ? vars.client.w - 1 : vars.general.xMouse - vars.client.x + vars.client.w/3
				y1 := (vars.general.yMouse - vars.client.y - vars.client.h/4 < 0) ? 0 : vars.general.yMouse - vars.client.y - vars.client.h/4
				y2 := (vars.general.yMouse - vars.client.y + vars.client.h/4 > vars.client.h) ? vars.client.h - 1 : vars.general.yMouse - vars.client.y + vars.client.h/4 > vars.client.h
				pResult := Gdip_ImageSearch(pHaystack, pNeedle,, x1, y1, x2, y2, variation,,, 1)
				Gdip_DisposeImage(pNeedle)
				If (pResult > 0)
				{
					result := V1StrReplace(A_LoopFileName, "." A_LoopFileExt), result := V1SubStr(result, V1InStr(result, "[check] ") + 8)
					Break 2
				}
			}
			variation += 10
		}
		LLK_Overlay(vars.hwnd.tooltip_cheatsheet, "destroy")
		Gdip_DisposeImage(pHaystack)
	}
	Else
	{
		result := vars.cheatsheet_menu.entry
		LLKGui.Submit("cheatsheet_menu", "NoHide")
	}

	vars.cheatsheets.entry := result

	If !result
	{
		LLK_ToolTip(Lang_Trans("global_match"))
		Return
	}

	If result && WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main) && vars.cheatsheet_menu.entry
		Cheatsheet_MenuEntrySave()

	Loop 4
		%("panel" A_Index)% := vars.cheatsheets.list[name].entries[result].panels[A_Index]

	If (panel1 panel2 panel3 panel4 = "")
	{
		LLK_ToolTip(Lang_Trans("cheat_entrynotext", 1, V1Array(result)), 2)
		Return
	}

	vars.cheatsheets.active.type := "advanced", width := 0
	Loop 2 ;GUI drawn twice (first one determines max required width)
	{
		hwnd := LLKGui.New("cheatsheet", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
		LLKGui.Color("cheatsheet", "Black")
		LLKGui.Margin("cheatsheet", 0, 0)
		LLKGui.Font("cheatsheet", "s" settings.cheatsheets.fSize " cWhite", vars.system.font)
		vars.hwnd.cheatsheet := V1Map("main", hwnd)

		style := (A_Index = 2) ? "w" width : ""
		Loop Parse vars.cheatsheets.entry "^" panel1 "^" panel2 "^" panel3 "^" panel4, "`^"
		{
			If (A_LoopField = "")
				continue
			color := settings.cheatsheets.colors[vars.cheatsheets.list[name].entries[result].ranks[A_Index]]
			If (A_Index = 1)
				hwnd := LLKGui.Add("cheatsheet", "Text", "Section " style " xs Border Center ", vars.cheatsheets.entry)
			Else hwnd := LLKGui.Add("cheatsheet", "Text", "Section " style " c" color " xs Border Center ", V1StrReplace(A_LoopField, "&", "&&"))
			EUI_Position(ControlGetPos, , , &w, , hwnd) ;panels have an HWND in order to check if the cursor is hovering over them
			vars.hwnd.cheatsheet["panel" A_Index] := hwnd
			width := (1.1*w > width) ? 1.1*w : width
		}
	}

	LLKGui.Show("cheatsheet", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.cheatsheet.main)
	If (vars.general.xMouse - width/2 < vars.monitor.x)
		xPos := xScreenOffset
	Else xPos := (vars.general.xMouse + width/2 > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - width : vars.general.xMouse - width/2
	yPos := (vars.general.yMouse + height > vars.client.y + vars.client.h) ? vars.client.y + vars.client.h - height : vars.general.yMouse
	LLKGui.Show("cheatsheet", "NA x" xPos " y" yPos)
	LLK_Overlay(vars.hwnd.cheatsheet.main, "show",, "cheatsheet")

	If (vars.cheatsheets.list[name].activation = "hold") && (vars.cheatsheets.active.toggle < 2)
	{
		If v_hotkey
			ErrorLevel := !KeyWait(v_hotkey)
		Omni_Release()
		If V1InStr(A_Gui, "cheatsheet_menu")
			ErrorLevel := !KeyWait("LButton")
		LLK_Overlay(vars.hwnd.cheatsheet.main, "hide")
		vars.cheatsheets.active.type := "advanced"
	}
}

Cheatsheet_App(name, v_hotkey := "")
{
	global vars, settings

	ErrorLevel := ""
	If !vars.cheatsheets.list[name].title
	{
		LLK_ToolTip(Lang_Trans("cheat_nowindowtitle"), 2,,,, "red")
		Return
	}

	If !WinExist(vars.cheatsheets.list[name].title)
	{
		If !FileExist("cheat-sheets" vars.poe_version "\" name "\app.lnk")
		{
			LLK_ToolTip(Lang_Trans("cheat_nowindow", 1, V1Array(vars.cheatsheets.list[name].title)), 1.5,,,, "red")
			Return
		}
		Run("cheat-sheets" vars.poe_version "\" name "\app.lnk")
		ErrorLevel := !WinWaitActive(vars.cheatsheets.list[name].title)
		EUI_Status(WinMaximize, vars.cheatsheets.list[name].title)
	}

	vars.cheatsheets.active.type := "app"
	If WinExist(vars.cheatsheets.list[name].title)
	{
		EUI_Status(WinActivate, vars.cheatsheets.list[name].title)
		If (vars.cheatsheets.list[name].activation = "hold") && (vars.cheatsheets.active.toggle < 2)
		{
			If v_hotkey
				ErrorLevel := !KeyWait(v_hotkey)
			Omni_Release()
			EUI_Status(WinActivate, "ahk_group poe_window")
			;WinSet, Bottom,, % cheatsheets_apptitle_%parse%
			EUI_Status(WinMinimize, vars.cheatsheets.list[name].title)
		}
		Else ErrorLevel := !WinWaitActive("ahk_group poe_window")
	}
	Cheatsheet_Close()
}

Cheatsheet_Calibrate()
{
	global vars, settings

	parse := ddl := w := h := ErrorLevel := ""
	name := vars.cheatsheets.active.name, prohibited := V1Array("general", "ui", "image search", "entries")
	If (A_Gui = "cheatsheet_calibration")
	{
		parse := LLK_ControlGet(vars.hwnd.cheatsheet_calibration.choice)
		While (V1SubStr(parse, 1, 1) = " ")
			parse := V1SubStr(parse, 2)
		While (V1SubStr(parse, 0) = " ")
			parse := V1SubStr(parse, 1, -1)
		If !parse
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 1), 1.5,,,, "red")
			Return
		}
		If !Blank(LLK_HasVal(prohibited, parse)) ;entry-name cannot be the same as existing ini-sections (otherwise, they will be deleted when the entry is deleted)
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),,,,, "red")
			Return
		}
		Loop Parse parse
		{
			If !LLK_IsType(A_LoopField, "alnum")
			{
				LLK_ToolTip(Lang_Trans("global_errorname", 3), 2,,,, "red")
				Return
			}
		}
		vars.cheatsheets.active.choice := LLK_ControlGet(vars.hwnd.cheatsheet_calibration.choice, "cheatsheet_calibration")
		If V1InStr(A_GuiControl, Lang_Trans("global_edit"))
		{
			If WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main) && (vars.cheatsheet_menu.type = "advanced") && vars.cheatsheet_menu.entry
				Cheatsheet_MenuEntrySave()
			vars.cheatsheet_menu := V1Map("active", name, "entry", vars.cheatsheets.active.choice)
			If !WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main)
				Cheatsheet_Menu(name, 1)
		}
		Return
	}

	pBitmap := Screenchecks_ImageRecalibrate()
	If (pBitmap <= 0)
		Return

	hwnd := LLKGui.New("cheatsheet_calibration", "-Caption +Border +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ")
	LLKGui.Margin("cheatsheet_calibration", settings.general.fWidth//2, settings.general.fHeight//4)
	LLKGui.Color("cheatsheet_calibration", "Black")
	LLKGui.Font("cheatsheet_calibration", "cWhite s" settings.general.fSize " underline", vars.system.font)
	vars.hwnd.cheatsheet_calibration := V1Map("main", hwnd)

	hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)
	LLKGui.Add("cheatsheet_calibration", "Picture", "Section Border BackgroundTrans", "HBitmap:*" hbmBitmap)
	DeleteObject(hbmBitmap)

	For entry in vars.cheatsheets.list[name].entries
		ddl .= entry "|"

	LLKGui.Add("cheatsheet_calibration", "Text", "Section BackgroundTrans", Lang_Trans("cheat_calibrate"))
	LLKGui.Font("cheatsheet_calibration", "norm")
	hwnd := LLKGui.Add("cheatsheet_calibration", "ComboBox", "Section xs BackgroundTrans  wp-" settings.general.fWidth*16 " cBlack r" vars.cheatsheets.list[name].entries.Count(), ddl)
	vars.hwnd.cheatsheet_calibration.choice := hwnd
	LLKGui.Add("cheatsheet_calibration", "Text", "ys hp 0x200 Border Center w" settings.general.fWidth*5 " gCheatsheet_Calibrate", " " Lang_Trans("global_save") " ")
	LLKGui.Add("cheatsheet_calibration", "Text", "ys hp 0x200 Border Center w" settings.general.fWidth*10 " gCheatsheet_Calibrate", " " Lang_Trans("global_save") " && " Lang_Trans("global_edit") " ")
	;Gui, cheatsheet_calibration: Add, Button, % "x0 y0 BackgroundTrans Hidden Default gCheatsheets vCheatsheets_calibration_save2", % "save"

	LLKGui.Show("cheatsheet_calibration", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.cheatsheet_calibration.main)
	LLKGui.Show("cheatsheet_calibration", "x" vars.monitor.x + vars.client.xc - w/2 " y" vars.monitor.y + vars.client.yc - h/2)
	While !vars.cheatsheets.active.choice && WinActive("ahk_id " vars.hwnd.cheatsheet_calibration.main)
		Sleep(50)

	If vars.cheatsheets.active.choice
	{
		Gdip_SaveBitmapToFile(pBitmap, "cheat-sheets" vars.poe_version "\" name "\[check] " vars.cheatsheets.active.choice ".bmp", 100)
		If Blank(LLK_HasVal(vars.cheatsheets.list[name].entries, vars.cheatsheets.active.choice))
		{
			If !IsObject(vars.cheatsheets.list[name].entries[vars.cheatsheets.active.choice])
				vars.cheatsheets.list[name].entries[vars.cheatsheets.active.choice] := V1Map("panels", V1Array(), "ranks", V1Array())
			ErrorLevel := EUI_Status(IniWrite, 1, "cheat-sheets" vars.poe_version "\" name "\info.ini", "entries", vars.cheatsheets.active.choice)
		}
		If WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main)
			Cheatsheet_Menu(name, 1)
	}
	Else LLK_ToolTip(Lang_Trans("global_screencap") " " Lang_Trans("global_abort"),,,,, "red")

	Gdip_DisposeImage(pBitmap)
	LLKGui.Destroy("cheatsheet_calibration")
	vars.hwnd.Delete("cheatsheet_calibration")
}

Cheatsheet_Close()
{
	global vars, settings

	LLK_Overlay(vars.hwnd.cheatsheet.main, "hide")
	vars.cheatsheets.active := vars.hwnd.cheatsheet.main := ""
}

Cheatsheet_Image(name := "", v_hotkey := "") ;'hotkey' parameter used when overlay is modified (resized, moved, images added, etc.) by specific hotkeys
{
	global vars, settings

	hotkey0 := cheatsheets_loaded_images := ErrorLevel := x := y := start := key := index := ""
	v_file := style := pBitmap := width := height := pBitmap_copy := hbmBitmap := ""
	valid := added := 0
	ignore := V1Array("Up", "Down", "Left", "Right", "F1", "F2", "F3", "Space", "WheelUp", "WheelDown", vars.hotkeys.tab)
	hotkey0 := Hotkeys_RemoveModifiers(v_hotkey), v_hotkey := GetKeyName(hotkey0)
	If !name
		name := vars.cheatsheets.active.name
	Loop Files "cheat-sheets" vars.poe_version "\" name "\[*"
	{
		If !V1InStr(A_LoopFileName, "[check]") && !V1InStr(A_LoopFileName, "[sample]") && V1InStr("jpg,png,bmp", A_LoopFileExt)
			valid += 1
	}
	If !valid
	{
		LLK_ToolTip(Lang_Trans("cheat_nofiles"), 2,,,, "red")
		vars.cheatsheets[name].include := V1Array()
		cheatsheets_loaded_images := ""
		If !V1InStr(hotkey0, "wheel")
			ErrorLevel := !KeyWait(hotkey0)
		Return
	}

	If (v_hotkey = 0)
		v_hotkey := 10

	If !IsObject(vars.cheatsheets[name].include)
		vars.cheatsheets[name].include := V1Array()
	has_00 := FileExist("cheat-sheets" vars.poe_version "\" name "\[00].*")

	If !Blank(LLK_HasVal(ignore, v_hotkey))
	{
		If (v_hotkey = "Space")
			vars.cheatsheets[name].include := V1Array()
		Else If V1InStr("up,down,left,right", v_hotkey)
		{
			vars.cheatsheets.list[name].pos.1 += (v_hotkey = "left" && vars.cheatsheets.list[name].pos.1 > 1) ? -1 : (v_hotkey = "right" && vars.cheatsheets.list[name].pos.1 < 3) ? 1 : 0
			vars.cheatsheets.list[name].pos.2 += (v_hotkey = "up" && vars.cheatsheets.list[name].pos.2 > 1) ? -1 : (v_hotkey = "down" && vars.cheatsheets.list[name].pos.2 < 3) ? 1 : 0
			ErrorLevel := EUI_Status(IniWrite, vars.cheatsheets.list[name].pos.1 "," vars.cheatsheets.list[name].pos.2, "cheat-sheets" vars.poe_version "\" name "\info.ini", "UI", "position")
		}
		Else If V1InStr("F1,F2,F3", v_hotkey)
		{
			vars.cheatsheets.list[name].scale += (v_hotkey = "F1" && vars.cheatsheets.list[name].scale > 0.5) ? -0.1 : ((v_hotkey = "F2" && vars.cheatsheets.list[name].scale < 2)) ? 0.1 : 0
			vars.cheatsheets.list[name].scale /= (v_hotkey = "F3") ? vars.cheatsheets.list[name].scale : 1
			ErrorLevel := EUI_Status(IniWrite, Format("{:0.1f}", vars.cheatsheets.list[name].scale), "cheat-sheets" vars.poe_version "\" name "\info.ini", "UI", "scale")
		}
		Else If V1InStr(v_hotkey, "wheel")
		{
			EUI_Position(WinGetPos, &x, &y, , , "ahk_id " vars.hwnd.cheatsheet.main)
			If has_00
			{
				LLK_ToolTip(Lang_Trans("cheat_flip") "`n" Lang_Trans("cheat_flip", 2), 2, x, y,, "Yellow")
				If !V1InStr(hotkey0, "wheel")
					ErrorLevel := !KeyWait(hotkey0)
				Return
			}
			If !IsNumber(vars.cheatsheets[name].include.1)
			{
				LLK_ToolTip(Lang_Trans("cheat_flip") "`n" Lang_Trans("cheat_flip", 3), 2, x, y,, "Yellow")
				If !V1InStr(hotkey0, "wheel")
					ErrorLevel := !KeyWait(hotkey0)
				Return
			}
			start := A_TickCount, key := 1, index := 1
			If V1InStr(v_hotkey, "up")
				key := (vars.cheatsheets[name].include.1 > 1) ? -1 : 0, index := key

			While !FileExist("cheat-sheets" vars.poe_version "\" name "\[" vars.cheatsheets[name].include.1 + index "]*") && !FileExist("cheat-sheets" vars.poe_version "\" name "\[0" vars.cheatsheets[name].include.1 + index "]*")
			{
				If (A_Index = 100)
				{
					index := 0
					Break
				}
				index += key
			}
			vars.cheatsheets[name].include.1 += index
			vars.cheatsheets[name].include.1 := (vars.cheatsheets[name].include.1 < 10) ? "0" vars.cheatsheets[name].include.1 : vars.cheatsheets[name].include.1
		}
		Else If (v_hotkey = vars.hotkeys.tab)
		{
			If !has_00
			{
				If !V1InStr(hotkey0, "wheel")
					ErrorLevel := !KeyWait(hotkey0)
				Return
			}
			vars.cheatsheets[name].include0 := V1Array()
			For key, index in vars.cheatsheets[name].include
				vars.cheatsheets[name].include0.Push(index)
			vars.cheatsheets[name].include := V1Array()
			Loop Files "cheat-sheets" vars.poe_version "\" name "\[*"
			{
				If V1InStr(A_LoopFileName, "check") || V1InStr(A_LoopFileName, "sample") || !V1InStr("jpg,png,bmp", A_LoopFileExt)
					continue
				vars.cheatsheets[name].include.Push(V1SubStr(A_LoopFileName, 2, 2))
			}
		}
		v_hotkey := ""
	}

	For key, index in vars.cheatsheets[name].include
	{
		If !FileExist("cheat-sheets" vars.poe_version "\" name "\[" index "]*") && !FileExist("cheat-sheets" vars.poe_version "\" name "\*] " index ".*") || has_00 && !LLK_HasVal(vars.cheatsheets[name].include, "00") ;previously-loaded image is no longer available
		{
			vars.cheatsheets[name].include := V1Array() ;reset overlay to blank
			Break
		}
	}

	If !vars.cheatsheets[name].include.Count() ;activated overlay is 'blank'
	{
		If has_00
			vars.cheatsheets[name].include.1 := "00" ;if segmented, set overlay to base-state
		Else
		{
			Loop Files "cheat-sheets" vars.poe_version "\" name "\[*" ;if not segmented, load first available image
			{
				If V1InStr(A_LoopFileName, "check") || V1InStr(A_LoopFileName, "sample") || !V1InStr("jpg,png,bmp", A_LoopFileExt)
					continue
				vars.cheatsheets[name].include.1 := V1SubStr(A_LoopFileName, 2, 2)
				Break
			}
		}
	}

	If v_hotkey && (!Blank(LLK_HasVal(vars.cheatsheets[name].include, v_hotkey)) || !FileExist("cheat-sheets" vars.poe_version "\" name "\[" v_hotkey "]*.*") && !FileExist("cheat-sheets" vars.poe_version "\" name "\*] " v_hotkey ".*") && !FileExist("cheat-sheets" vars.poe_version "\" name "\[0" v_hotkey "]*.*")) ;cont
	{
		If !V1InStr(hotkey0, "wheel")
			ErrorLevel := !KeyWait(hotkey0)
		Return
	}
	Else If LLK_IsType(v_hotkey, "alnum") && has_00
		vars.cheatsheets[name].include.Push((v_hotkey < 10) ? "0" v_hotkey : v_hotkey)
	Else If LLK_IsType(v_hotkey, "alnum") && !has_00
		vars.cheatsheets[name].include := V1Array((v_hotkey < 10) ? "0" v_hotkey : v_hotkey)

	hwnd := LLKGui.New("cheatsheet", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
	LLKGui.Color("cheatsheet", "Black")
	LLKGui.Margin("cheatsheet", 0, 0)
	EUI_Status(WinSetTransparent, 255)
	LLKGui.Font("cheatsheet", "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	vars.hwnd.cheatsheet := V1Map("main", hwnd)

	For key, index in vars.cheatsheets[name].include
	{
		v_file := ""
		If IsNumber(index)
		{
			Loop Files "cheat-sheets" vars.poe_version "\" name "\[" index "]*"
			{
				If V1InStr("jpg,png,bmp", A_LoopFileExt)
				{
					v_file := A_LoopFilePath
					Break
				}
			}
		}
		Else
		{
			Loop Files "cheat-sheets" vars.poe_version "\" name "\*] " index ".*"
			{
				If V1InStr("jpg,png,bmp", A_LoopFileExt)
				{
					v_file := A_LoopFilePath
					Break
				}
			}
		}
		If !v_file
		{
			If !V1InStr(hotkey0, "wheel")
				ErrorLevel := !KeyWait(hotkey0)
			Return
		}

		If (index = "00")
			style := (vars.cheatsheets.list[name].header = "top") ? "xs" : "ys"

		pBitmap := Gdip_LoadImageFromFile(v_file)
		If (pBitmap <= 0)
		{
			Gui_MsgBox("cheat-sheet load error",, Lang_Trans("cheat_loaderror") " " v_file)
			If !V1InStr(hotkey0, "wheel")
				ErrorLevel := !KeyWait(hotkey0)
			Return
		}
		Gdip_GetImageDimensions(pBitmap, &width, &height)

		If (height >= vars.monitor.h*0.9)
		{
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, ((vars.monitor.h*0.9) / height) * width, 10000, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}
		Else If (width >= vars.monitor.w*0.9)
		{
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, vars.monitor.w*0.9, 10000, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}

		Gdip_GetImageDimensions(pBitmap, &width, &height)
		If (vars.cheatsheets.list[name].scale != 1)
		{
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, width* vars.cheatsheets.list[name].scale, 10000, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}

		hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)
		If (index = "00")
			LLKGui.Add("cheatsheet", "Picture", "Section xs BackgroundTrans", "HBitmap:*" hbmBitmap)
		Else LLKGui.Add("cheatsheet", "Picture", style " Section BackgroundTrans", "HBitmap:*" hbmBitmap)
		added += 1
		DeleteObject(hbmBitmap), Gdip_DisposeImage(pBitmap)
	}

	If added
	{
		;If (vars.cheatsheets.list[name].pos.2 = 1)
		hwnd := LLKGui.Add("cheatsheet", "Pic", "x0 y0 h" settings.general.fHeight " w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
		vars.hwnd.help_tooltips["cheatsheet_image general"] := hwnd

		LLKGui.Show("cheatsheet", "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.cheatsheet.main)
		style := ""
		Switch vars.cheatsheets.list[name].pos.1
		{
			Case 1:
				style .= "x" vars.client.x
			Case 2:
				style .= "x" vars.monitor.x + vars.client.xc - width//2
			Case 3:
				style .= "x" vars.client.x + vars.client.w - width
		}
		Switch vars.cheatsheets.list[name].pos.2
		{
			Case 1:
				style .= " y" vars.client.y
			Case 2:
				style .= " y" vars.monitor.y + vars.client.yc - height//2
			Case 3:
				style .= " y" vars.client.y + vars.client.h - height
		}
		LLKGui.Show("cheatsheet", "NA AutoSize " style)
		LLK_Overlay(vars.hwnd.cheatsheet.main, "show",, "cheatsheet")
		vars.cheatsheets.active.type := "image"
	}
	If !V1InStr(hotkey0, "wheel")
		ErrorLevel := !KeyWait(hotkey0)
}

Cheatsheet_Info(name)
{
	global vars, settings

	pBitmap := width := height := pBitmap_copy := hbmBitmap := ini := ""
	hwnd := LLKGui.New("cheatsheet_info", "-Caption +E0x20 +Border +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ")
	LLKGui.Margin("cheatsheet_info", settings.general.fWidth, settings.general.fHeight/2)
	LLKGui.Color("cheatsheet_info", "Black")
	EUI_Status(WinSetTransparent, 255)
	LLKGui.Font("cheatsheet_info", " cWhite s" settings.general.fSize, vars.system.font)
	vars.hwnd.cheatsheet_info := hwnd
	image := ""

	If FileExist("cheat-sheets" vars.poe_version "\" name "\[sample].*") || FileExist("cheat-sheets" vars.poe_version "\" name "\[check].bmp")
	{
		Loop Files "cheat-sheets" vars.poe_version "\" name "\[sample].*"
		{
			If V1InStr("jpg,bmp,png", A_LoopFileExt)
			{
				image := A_LoopFilePath
				Break
			}
		}
		If (image = "")
			image := "cheat-sheets" vars.poe_version "\" name "\[check].bmp"

		pBitmap := Gdip_CreateBitmapFromFile(image)
		Gdip_GetImageDimensions(pBitmap, &width, &height)

		If (width > settings.general.fWidth*35)
		{
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, settings.general.fWidth*35, 10000, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}
		hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitMap)
		LLKGui.Add("cheatsheet_info", "Picture", "Section Border BackgroundTrans", "HBitmap:*" hbmBitmap)
		DeleteObject(hbmBitmap), Gdip_DisposeImage(pBitmap)
	}
	Else LLKGui.Add("cheatsheet_info", "Text", "Border 0x200 Center w" settings.general.fWidth*35 " h" settings.general.fWidth*16, "no image available")

	If (image != "")
	{
		LLKGui.Font("cheatsheet_info", "underline")
		LLKGui.Add("cheatsheet_info", "Text", "Section xs BackgroundTrans w" settings.general.fWidth*35, "instructions:")
		LLKGui.Font("cheatsheet_info", "norm")
		ini := EUI_Value(EUI_ReadIni, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "instructions", "to recalibrate, screen-cap the area displayed above")
		While (ini != "" && ini != " ")
		{
			LLKGui.Add("cheatsheet_info", "Text", "xs y+0 BackgroundTrans w" settings.general.fWidth*35, "–> " ini)
			ini := EUI_Value(EUI_ReadIni, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "instructions" A_Index, A_Space)
		}
	}
	LLKGui.Font("cheatsheet_info", "underline")
	LLKGui.Add("cheatsheet_info", "Text", "xs y+" settings.general.fHeight//2 " w" settings.general.fWidth*35, "information:")
	LLKGui.Font("cheatsheet_info", "norm")
	LLKGui.Add("cheatsheet_info", "Text", "xs y+0 w" settings.general.fWidth*35, "–> type: " vars.cheatsheets.list[name].type "`n–> screen-check: " vars.cheatsheets.list[name].area "`n–> " Lang_Trans("global_activation") " " vars.cheatsheets.list[name].activation) ;cont

	ini := EUI_Value(EUI_ReadIni, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "description", A_Space)
	While (ini != "")
	{
		If (A_Index = 1)
			LLKGui.Add("cheatsheet_info", "Text", "xs y+" settings.general.fHeight/2 " BackgroundTrans w" settings.general.fWidth*35, "description")
		LLKGui.Add("cheatsheet_info", "Text", "xs y+0 BackgroundTrans w" settings.general.fWidth*35, "–> " ini)
		ini := EUI_Value(EUI_ReadIni, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "description" A_Index, A_Space)
	}
	LLKGui.Show("cheatsheet_info", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.cheatsheet_info)
	xPos := (vars.general.xMouse - vars.client.x + width > vars.client.w) ? vars.client.x + vars.client.w - width : vars.general.xMouse
	yPos := (vars.general.yMouse - vars.client.y + height > vars.client.h) ? vars.client.y + vars.client.h - height : vars.general.yMouse
	LLKGui.Show("cheatsheet_info", "NA x" xPos " y" yPos)
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy("cheatsheet_info")
	vars.hwnd.Delete("cheatsheet_info")
}

Cheatsheet_Menu(name, refresh := 0) ;refresh = 0 will flush data stored in vars.cheatsheet_menu and build the window from scratch
{
	global vars, settings
	static toggle := 0

	xPos := yPos := ySection := width := height := files := handle := hwnd1 := ""
	position := file_00 := v_loop := v_file := xSection := wSection := style := x := ""
	y := w := h := ""
	If !refresh
		vars.cheatsheet_menu := V1Map("active", name)
	LLK_Overlay(vars.hwnd.settings.main, "hide")

	If WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main)
		EUI_Position(WinGetPos, &xPos, &yPos, , , "ahk_id " vars.hwnd.cheatsheet_menu.main)
	toggle := !toggle, v_GUI_name := "cheatsheet_menu" toggle
	v_cheatsheet_menu := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ", "Exile UI: cheat-sheet")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.general.fWidth/2, settings.general.fHeight/8)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.cheatsheet_menu.main, vars.hwnd.cheatsheet_menu := V1Map("main", v_cheatsheet_menu)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x-1 y-1 Border Hidden gCheatsheet_Menu2 Center ", Lang_Trans("cheat_header"))
	vars.hwnd.cheatsheet_menu.winbar := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border Hidden Center gCheatsheet_MenuClose  w" settings.general.fWidth*2, "x")
	vars.hwnd.cheatsheet_menu.winx := hwnd

	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section x" settings.general.fWidth/2 " cSilver Center ", Lang_Trans("global_name"))
	vars.hwnd.cheatsheet_menu.name := hwnd
	EUI_Position(ControlGetPos, , &ySection, , , hwnd)
	LLKGui.Add(v_GUI_name, "Text", "ys Center", name)
	LLKGui.Add(v_GUI_name, "Text", "Section xs cSilver Center", Lang_Trans("global_type"))
	main_text := LLKGui.Add(v_GUI_name, "Text", "ys Center ", Lang_Trans("m_cheat_" vars.cheatsheets.list[name].type))
	hwnd0 := LLKGui.Add(v_GUI_name, "Text", "Section xs cSilver Center ", Lang_Trans("cheat_check"))
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
	LLK_PanelDimensions(V1Array(Lang_Trans("cheat_static"), Lang_Trans("cheat_dynamic")), settings.general.fSize - 4, &width, &height,,, 1)
	hwnd := LLKGui.Add(v_GUI_name, "DDL", "ys w" width + settings.general.fWidth " hp r2 gCheatsheet_Menu2 AltSubmit ", V1StrReplace(Lang_Trans("cheat_static") "|" Lang_Trans("cheat_dynamic") "|", Lang_Trans("cheat_" vars.cheatsheets.list[name].area) "|", Lang_Trans("cheat_" vars.cheatsheets.list[name].area) "||"))
	vars.hwnd.help_tooltips["cheatsheets_menu screencheck"] := hwnd0, vars.hwnd.cheatsheet_menu.check := vars.hwnd.help_tooltips["cheatsheets_menu screencheck|"] := hwnd
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
	hwnd0 := LLKGui.Add(v_GUI_name, "Text", "Section xs cSilver Center ", Lang_Trans("global_activation"))
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
	LLK_PanelDimensions(V1Array(Lang_Trans("global_hold"), Lang_Trans("global_toggle")), settings.general.fSize - 4, &width, &height,,, 1)
	hwnd := LLKGui.Add(v_GUI_name, "DDL", "ys w" width + settings.general.fWidth " hp r2 gCheatsheet_Menu2 AltSubmit ", V1StrReplace(Lang_Trans("global_hold") "|" Lang_Trans("global_toggle") "|", Lang_Trans("global_" vars.cheatsheets.list[name].activation) "|", Lang_Trans("global_" vars.cheatsheets.list[name].activation) "||"))
	vars.hwnd.help_tooltips["cheatsheets_menu activation"] := hwnd0, vars.hwnd.cheatsheet_menu.activation := vars.hwnd.help_tooltips["cheatsheets_menu activation|"] := hwnd
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)

	If (vars.cheatsheets.list[name].type = "images")
	{
		vars.cheatsheet_menu.type := "images", files := 0, handle := ""
		Loop 99
		{
			If FileExist("cheat-sheets" vars.poe_version "\" name "\[0" A_Index "]*") || FileExist("cheat-sheets" vars.poe_version "\" name "\[" A_Index "]*")
				files := (A_Index < 10) ? "0" A_Index : A_Index
		}

		LLKGui.Font(v_GUI_name, "underline")
		LLKGui.Add(v_GUI_name, "Text", "y+" settings.general.fHeight//2 " Section xs", Lang_Trans("cheat_manage"))
		hwnd0 := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
		LLKGui.Font(v_GUI_name, "norm")
		hwnd1 := LLKGui.Add(v_GUI_name, "Text", "Section xs  Center w" settings.general.fWidth*2, "00")
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/2 " Border gCheatsheet_Menu2 ", " " Lang_Trans("global_paste") " ")
		vars.hwnd.help_tooltips["cheatsheets_menu image-files"] := hwnd0, vars.hwnd.help_tooltips["cheatsheets_menu 00"] := hwnd1, vars.hwnd.cheatsheet_menu.paste_00 := vars.hwnd.help_tooltips["cheatsheets_menu paste"] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gCheatsheet_Menu2 ", " " Lang_Trans("global_snip") " ")
		vars.hwnd.cheatsheet_menu.snip_00 := vars.hwnd.help_tooltips["cheatsheets_menu snip0"] := hwnd

		If FileExist("cheat-sheets" vars.poe_version "\" name "\[00]*")
		{
			position := EUI_Value(EUI_ReadIni, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "00-position", "top")
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gCheatsheet_Menu2  Center", " " Lang_Trans("global_show") " ")
			file_00 := 1, vars.hwnd.cheatsheet_menu.preview_00 := vars.hwnd.help_tooltips["cheatsheets_menu show"] := hwnd
			hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans gCheatsheet_Menu2 ", " " Lang_Trans("global_delete", 2) " ")
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Border BackgroundBlack cRed range0-500 ", "")
			vars.hwnd.cheatsheet_menu.del_00 := hwnd0, vars.hwnd.cheatsheet_menu.delbar_00 := vars.hwnd.help_tooltips["cheatsheets_menu delete"] := hwnd
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
			hwnd := LLKGui.Add(v_GUI_name, "DDL", "ys x+" settings.general.fWidth/2 " w" settings.general.fWidth*5 " cBlack gCheatsheet_Menu2 ", V1StrReplace("top|left|", position, position "|"))
			vars.hwnd.cheatsheet_menu.position := vars.hwnd.help_tooltips["cheatsheets_menu header"] := hwnd
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
		}

		Loop files
		{
			v_loop := (A_Index < 10) ? "0" A_Index : A_Index, handle .= "|"
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs  Center w" settings.general.fWidth*2, v_loop)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/2 " Border gCheatsheet_Menu2 ", " " Lang_Trans("global_paste") " ")
			vars.hwnd.cheatsheet_menu["paste_" v_loop] := vars.hwnd.help_tooltips["cheatsheets_menu paste" handle] := hwnd
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gCheatsheet_Menu2 ", " " Lang_Trans("global_snip") " ")
			vars.hwnd.cheatsheet_menu["snip_" v_loop] := vars.hwnd.help_tooltips["cheatsheets_menu snip" (file_00 ? "0" : "") handle] := hwnd

			If FileExist("cheat-sheets" vars.poe_version "\" name "\[" v_loop "]*")
			{
				Loop Files "cheat-sheets" vars.poe_version "\" name "\[" v_loop "]*"
					v_file := V1SubStr(A_LoopFileName, 1, V1InStr(A_LoopFileName, ".") - 1)
				If (StrLen(v_file) = 4 || StrLen(v_file) > 6) ;file not tagged or tagged incorrectly
					v_file := ""
				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gCheatsheet_Menu2  BackgroundTrans", " " Lang_Trans("global_show") " ")
				vars.hwnd.cheatsheet_menu["preview_" v_loop] := vars.hwnd.help_tooltips["cheatsheets_menu show" handle] := hwnd
				hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans  gCheatsheet_Menu2", " " Lang_Trans("global_delete", 2) " ")
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Border BackgroundBlack cRed range0-500 ", 0)
				vars.hwnd.cheatsheet_menu["del_" v_loop] := hwnd0, vars.hwnd.cheatsheet_menu["delbar_" v_loop] := vars.hwnd.help_tooltips["cheatsheets_menu delete" handle] := hwnd
				LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
				hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys x+" settings.general.fWidth/2 " w" settings.general.fWidth*2 " cBlack Center Limit1 gCheatsheet_Menu2 ", V1SubStr(v_file, 0))
				vars.hwnd.cheatsheet_menu["tag_" v_loop] := vars.hwnd.help_tooltips["cheatsheets_menu hotkey" handle] := hwnd
				LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
			}
		}
		v_file := (files < 9) ? "0" files + 1 : files + 1
		LLKGui.Add(v_GUI_name, "Text", "Section xs cLime Center w" settings.general.fWidth*2, v_file)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border cLime gCheatsheet_Menu2 ", " " Lang_Trans("global_paste") " ")
		vars.hwnd.cheatsheet_menu["paste_" v_file] := vars.hwnd.help_tooltips["cheatsheets_menu paste|" handle] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border cLime gCheatsheet_Menu2 ", " " Lang_Trans("global_snip") " ")
		vars.hwnd.cheatsheet_menu["snip_" v_file] := vars.hwnd.help_tooltips["cheatsheets_menu snip|" handle] := hwnd

		If files
		{
			LLKGui.Add(v_GUI_name, "Text", "Section xs Hidden Center w" settings.general.fWidth*2, v_file)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border gCheatsheet_Menu2 ", " " Lang_Trans("global_preview") " ")
			vars.hwnd.cheatsheet_menu.preview_sheet := vars.hwnd.help_tooltips["cheatsheets_menu preview"] := hwnd
		}
	}
	Else If (vars.cheatsheets.list[name].type = "app")
	{
		vars.cheatsheet_menu.type := "app", handle := ""
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+" settings.general.fHeight/2, Lang_Trans("cheat_title"))
		LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "Section xs w" settings.general.fWidth*18 " cBlack ", vars.cheatsheets.list[name].title)
		vars.hwnd.cheatsheet_menu.title := vars.hwnd.help_tooltips["cheatsheets_menu windowtitle"] := hwnd
		LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border  gCheatsheet_Menu2", " " Lang_Trans("global_test") " ")
		vars.hwnd.cheatsheet_menu.test_title := hwnd

		LLKGui.Add(v_GUI_name, "Text", "xs y+" settings.general.fHeight/2 " Section", Lang_Trans("cheat_launch"))
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section Border " . (FileExist("cheat-sheets" vars.poe_version "\" name "\app.lnk") ? "cLime" : "cWhite") " gCheatsheet_Menu2 ", " " Lang_Trans("cheat_exe") " ")
		vars.hwnd.cheatsheet_menu.pick := vars.hwnd.help_tooltips["cheatsheets_menu exe-pick"] := hwnd
		hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans gCheatsheet_Menu2 ", " " Lang_Trans("global_delete", 2) " ")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack cRed range0-500 Disabled ", 0)
		vars.hwnd.cheatsheet_menu.exe_del := hwnd0, vars.hwnd.cheatsheet_menu.exe_delbar := vars.hwnd.help_tooltips["cheatsheets_menu exe-delete"] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gCheatsheet_Menu2 ", " " Lang_Trans("global_test") " ")
		vars.hwnd.cheatsheet_menu.test_exe := vars.hwnd.help_tooltips["cheatsheets_menu exe-test"] := hwnd
	}
	Else If (vars.cheatsheets.list[name].type = "advanced")
	{
		vars.cheatsheet_menu.type := "advanced", handle := ""
		LLKGui.Font(v_GUI_name, "underline bold")
		LLKGui.Add(v_GUI_name, "Text", "y+" settings.general.fHeight//2 " Section xs BackgroundTrans", Lang_Trans("global_newentry"))
		LLKGui.Font(v_GUI_name, "norm")
		LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "Section xs w" settings.general.fWidth*18 " cBlack ")
		vars.hwnd.cheatsheet_menu.entryname := vars.hwnd.help_tooltips["cheatsheets_menu entry-about"] := hwnd
		LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans  gCheatsheet_Menu2", " " Lang_Trans("global_add") " ")
		vars.hwnd.cheatsheet_menu.entryadd := vars.hwnd.help_tooltips["cheatsheets_menu entry-about|"] := hwnd
		EUI_Position(ControlGetPos, &xSection, , &wSection, , hwnd)
		width := xSection + wSection

		If vars.cheatsheets.list[name].entries.Count()
		{
			LLKGui.Font(v_GUI_name, "underline bold")
			LLKGui.Add(v_GUI_name, "Text", "Section xs y+" settings.general.fHeight//2, Lang_Trans("global_savedentry"))
			LLKGui.Font(v_GUI_name, "norm")
		}

		For entry in vars.cheatsheets.list[name].entries
		{
			If (A_Index = 1) && !vars.cheatsheet_menu.entry
				vars.cheatsheet_menu.entry := entry
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs w" settings.general.fWidth*2 " Center ", A_Index)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border Center gCheatsheet_Menu2 " . (FileExist("cheat-sheets" vars.poe_version "\" name "\[check] " entry ".*") ? "" : " cGray"), " " Lang_Trans("global_image") " ")
			vars.hwnd.cheatsheet_menu["previewentry_" entry] := vars.hwnd.help_tooltips["cheatsheets_menu entry-image" handle] := hwnd
			hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Center Border BackgroundTrans  gCheatsheet_Menu2", " " Lang_Trans("global_delete", 2) " ")
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Border range0-500 BackgroundBlack cRed ", 0)
			vars.hwnd.cheatsheet_menu["delentry_" entry] := hwnd0, vars.hwnd.cheatsheet_menu["delbarentry_" entry] := vars.hwnd.help_tooltips["cheatsheets_menu entry-delete" handle] := hwnd
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/2 " BackgroundTrans c" . (entry = vars.cheatsheet_menu.entry ? "Fuchsia" : "White") "  gCheatsheet_Menu2", entry)
			vars.hwnd.cheatsheet_menu["selectentry_" entry] := vars.hwnd.help_tooltips["cheatsheets_menu entry-select" handle] := hwnd
			EUI_Position(ControlGetPos, &xSection, , &wSection, , hwnd)
			width := (xSection + wSection > width) ? xSection + wSection : width, handle .= "|"
		}

		LLKGui.Add(v_GUI_name, "Text", "Section x" width + settings.general.fWidth*2 " y" ySection - 1 " BackgroundTrans", Lang_Trans("cheat_notes"))
		LLKGui.Add(v_GUI_name, "Edit", "xs Hidden Center r4")
		Loop 4
		{
			style := (A_Index = 1) ? "Section xp yp " : "Section xs "
			LLKGui.Add(v_GUI_name, "Text", style "hp 0x200 Section Border w" settings.general.fWidth*2 " Center", A_Index ":")
			hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys hp x+0 Center Border Limit cBlack  w" settings.general.fWidth*32 (!vars.cheatsheet_menu.entry ? " ReadOnly" : ""), vars.cheatsheets.list[name].entries[vars.cheatsheet_menu.entry].panels[A_Index]) ;cont
			vars.hwnd.cheatsheet_menu["panelentry_" A_Index] := hwnd
		}
		If vars.cheatsheet_menu.entry
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs Border Center gCheatsheet_Menu2 ", " " Lang_Trans("global_preview") " ")
			vars.hwnd.cheatsheet_menu.preview_sheet := vars.hwnd.help_tooltips["cheatsheets_menu entry-preview"] := hwnd
		}
	}

	LLKGui.Show(v_GUI_name, "x10000 y10000")
	LLK_Overlay(v_cheatsheet_menu, "show",, v_GUI_name)
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.cheatsheet_menu.main)
	EUI_Status(ControlMove, , , w + 1 - settings.general.fWidth*2, , vars.hwnd.cheatsheet_menu.winbar)
	LLKGui.Control("-Hidden", vars.hwnd.cheatsheet_menu.winbar)
	EUI_Status(ControlMove, w - settings.general.fWidth*2, , , , vars.hwnd.cheatsheet_menu.winx)
	LLKGui.Control("-Hidden", vars.hwnd.cheatsheet_menu.winx)
	Sleep(50)
	If !Blank(xPos)
		xPos := (xPos + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w : xPos, yPos := (yPos + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : yPos
	LLKGui.Show(v_GUI_name, "x" . (!Blank(xPos) ? xPos " y" yPos : vars.client.x " y" vars.monitor.y + vars.client.yc - h//2))
	LLK_Overlay(v_cheatsheet_menu, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	If !WinExist("ahk_id " vars.hwnd.snip.main)
		LLKGui.Control("Focus", vars.hwnd.cheatsheet_menu.name)
	Else EUI_Status(WinActivate, "ahk_id " vars.hwnd.snip.main)
}

Cheatsheet_Menu2(cHWND) ;function to handle inputs within the 'cheatsheet_menu' GUI (similar to the secondary functions for the settings menu)
{
	global vars, settings

	check := choice := ErrorLevel := pBitmap := title := app := xWin := yWin := ""
	wWin := hWin := xMouse := yMouse := xPos := yPos := ""
	name := vars.cheatsheet_menu.active, check := LLK_HasVal(vars.hwnd.cheatsheet_menu, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If (check = "check") ;toggling the screen-check DDL
	{
		choice := V1Array("static", "dynamic"), vars.cheatsheets.list[name].area := choice[LLK_ControlGet(cHWND)]
		ErrorLevel := EUI_Status(IniWrite, vars.cheatsheets.list[name].area, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "image search")
	}
	Else If (check = "activation") ;toggling the activation DDL
	{
		choice := V1Array("hold", "toggle"), vars.cheatsheets.list[name].activation := choice[LLK_ControlGet(cHWND)]
		ErrorLevel := EUI_Status(IniWrite, vars.cheatsheets.list[name].activation, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "activation")
	}
	Else If V1InStr(check, "preview_") && !V1InStr(check, "sheet") ;long-clicking an img-index for preview
		Cheatsheet_MenuPreview(name, "[" control "]*")
	Else If V1InStr(check, "paste_") ;clicking a paste button to load an img into an index-slot
		Cheatsheet_MenuPaste(control)
	Else If V1InStr(check, "snip_") ;clicking a snip button to initiate screen-capping for an index-slot
	{
		If (control = "00") || FileExist("cheat-sheets" vars.poe_version "\" name "\[00]*")
			pBitmap := SnippingTool(1)
		Else
		{
			A_Clipboard := ""
			SendInput("#+{s}")
			ErrorLevel := !WinWait("ahk_group snipping_tools", , 2)
			ErrorLevel := !WinWaitNotActive("ahk_group snipping_tools")
			ErrorLevel := !ClipWait(0.1)
			pBitmap := Gdip_CreateBitmapFromClipboard()
		}
		If (pBitmap <= 0)
			Return
		ErrorLevel := EUI_Status(FileDelete, "cheat-sheets" vars.poe_version "\" name "\[" control "]*")
		Gdip_SaveBitmapToFile(pBitmap, "cheat-sheets" vars.poe_version "\" name "\[" control "].png", 100)
		Gdip_DisposeImage(pBitmap)
		Cheatsheet_Menu(name)
	}
	Else If V1InStr(check, "del_") ;long-clicking a del button to delete the image of an index-slot
	{
		If LLK_Progress(vars.hwnd.cheatsheet_menu["delbar_" control], "LButton", cHWND)
		{
			ErrorLevel := EUI_Status(FileDelete, "cheat-sheets" vars.poe_version "\" name "\[" control "]*")
			Cheatsheet_Menu(name)
		}
		Else Return
	}
	Else If (check = "position") ;setting the header-position for image-sheets
	{
		vars.cheatsheets.list[name].header := LLK_ControlGet(cHWND)
		ErrorLevel := EUI_Status(IniWrite, LLK_ControlGet(cHWND), "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "00-position")
	}
	Else If V1InStr(check, "tag_") ;assigning a hotkey to an index-slot
		Cheatsheet_MenuTag(cHWND, control)
	Else If (check = "preview_sheet") ;long-clicking the preview button
		Cheatsheet_Activate(name, "LButton")
	Else If (check = "test_title") ;clicking the test button to test a chosen window-title
	{
		title := LLK_ControlGet(vars.hwnd.cheatsheet_menu.title)
		If (StrLen(title) < 4)
			LLK_ToolTip(Lang_Trans("cheat_shorttitle"), 1.5,,,, "red")
		Else If WinExist(title)
		{
			EUI_Status(WinActivate, title)
			vars.cheatsheets.list[name].title := title
			ErrorLevel := EUI_Status(IniWrite, title, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "app title")
			ErrorLevel := !KeyWait("LButton")
			EUI_Status(WinActivate, "ahk_group poe_window")
		}
	}
	Else If (check = "pick") ;clicking the pick button to pick an exe/shortcut file
	{
		app := FileSelect(35, A_Desktop, "Choose which file to launch", "applications/shortcuts (*.exe; *.lnk)"), ErrorLevel := (app = "")
		If ErrorLevel || !app
		{
			LLK_ToolTip(Lang_Trans("global_abort"))
			Return
		}
		If V1InStr(app, ".lnk")
			ErrorLevel := EUI_Status(FileCopy, app, "cheat-sheets" vars.poe_version "\" name "\app.lnk", 1)
		Else If V1InStr(app, ".exe")
			ErrorLevel := EUI_Status(FileCreateShortcut, app, "cheat-sheets" vars.poe_version "\" name "\app.lnk")
		If FileExist("cheat-sheets" vars.poe_version "\" name "\app.lnk")
		{
			LLKGui.Control("+cLime", vars.hwnd.cheatsheet_menu.pick)
			LLKGui.Control("movedraw", vars.hwnd.cheatsheet_menu.pick)
		}
		While !WinActive("ahk_group poe_window")
			EUI_Status(WinActivate, "ahk_group poe_window")
	}
	Else If (check = "exe_del") ;long-clicking the del button to remove an app
	{
		If LLK_Progress(vars.hwnd.cheatsheet_menu.exe_delbar, "LButton", cHWND)
		{
			ErrorLevel := EUI_Status(FileDelete, "cheat-sheets" vars.poe_version "\" name "\app.lnk")
			LLKGui.Control("+cWhite", vars.hwnd.cheatsheet_menu.pick)
			LLKGui.Control("movedraw", vars.hwnd.cheatsheet_menu.pick)
		}
		Else Return
	}
	Else If (check = "test_exe") ;clicking the test button to test the exe/shortcut file
	{
		If !FileExist("cheat-sheets" vars.poe_version "\" name "\app.lnk")
		{
			LLK_ToolTip(Lang_Trans("cheat_noexe"), 1.5,,,, "red")
			Return
		}
		Else Run("cheat-sheets" vars.poe_version "\" name "\app.lnk")
	}
	Else If (check = "entryadd") ;clicking the add button to add a new entry
	{
		Cheatsheet_MenuEntrySave()
		Cheatsheet_MenuEntryAdd()
		Return
	}
	Else If V1InStr(check, "previewentry_") ;long-clicking the preview button to view an entry's img-file
		Cheatsheet_MenuPreview(name, "[check] " control "*")
	Else If V1InStr(check, "delentry_") ;long-clicking the delete button to delete an entry
	{
		If LLK_Progress(vars.hwnd.cheatsheet_menu["delbarentry_" control], "LButton", cHWND)
		{
			ErrorLevel := EUI_Status(IniDelete, "cheat-sheets" vars.poe_version "\" name "\info.ini", "entries", control)
			ErrorLevel := EUI_Status(IniDelete, "cheat-sheets" vars.poe_version "\" name "\info.ini", control)
			ErrorLevel := EUI_Status(FileDelete, "cheat-sheets" vars.poe_version "\" name "\[check] " control ".*")
			vars.cheatsheets.list[name].entries.Delete(control)
			If (control = vars.cheatsheet_menu.entry)
				Cheatsheet_Menu(name)
			Else
			{
				Cheatsheet_MenuEntrySave()
				Cheatsheet_Menu(name, 1)
			}
			ErrorLevel := !KeyWait("LButton")
			Return
		}
		Else Return
	}
	Else If V1InStr(check, "selectentry_") ;clicking an entry in the list
	{
		If (control = vars.cheatsheet_menu.entry)
			Return
		LLKGui.Control("+cWhite", vars.hwnd.cheatsheet_menu["selectentry_" vars.cheatsheet_menu.entry])
		LLKGui.Control("movedraw", vars.hwnd.cheatsheet_menu["selectentry_" vars.cheatsheet_menu.entry])
		Cheatsheet_MenuEntrySave()
		Loop 4
			LLKGui.Control("text", vars.hwnd.cheatsheet_menu["panelentry_" A_Index], vars.cheatsheets.list[name].entries[control].panels[A_Index])
		vars.cheatsheet_menu.entry := control
		LLKGui.Control("+cFuchsia", cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "winbar")
	{
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.cheatsheet_menu.main)
		MouseGetPos(&xMouse, &yMouse)
		While GetKeyState("LButton", "P")
		{
			LLK_Drag(wWin, hWin, &xPos, &yPos, 1, A_Gui,, xMouse - xWin, yMouse - yWin, 1)
			Sleep(1)
		}
		vars.general.drag := 0
	}
	Else LLK_Tooltip("no action")

	If !V1InStr(check, "snip_") && !V1InStr(check, "tag_")
		LLKGui.Control("Focus", vars.hwnd.cheatsheet_menu.name)
}

Cheatsheet_MenuClose()
{
	global vars, settings

	ErrorLevel := ""
	name := vars.cheatsheet_menu.active
	If (vars.cheatsheets.list[name].type = "app") && (LLK_ControlGet(vars.hwnd.cheatsheet_menu.title) = "")
	{
		vars.cheatsheets.list[name].title := ""
		ErrorLevel := EUI_Status(IniWrite, "", "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "app title")
	}
	Else If (vars.cheatsheets.list[name].type = "app") && (LLK_ControlGet(vars.hwnd.cheatsheet_menu.title) != "") && (LLK_ControlGet(vars.hwnd.cheatsheet_menu.title) != "a")
	{
		vars.cheatsheets.list[name].title := LLK_ControlGet(vars.hwnd.cheatsheet_menu.title)
		ErrorLevel := EUI_Status(IniWrite, vars.cheatsheets.list[name].title, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "app title")
	}
	Else If (vars.cheatsheet_menu.type = "advanced") && (vars.cheatsheet_menu.entry)
		Cheatsheet_MenuEntrySave()

	LLK_Overlay(vars.hwnd.cheatsheet_menu.main, "destroy"), SnipGuiClose()
	EUI_Status(WinActivate, "ahk_group poe_window")
	If vars.hwnd.settings.main
		LLK_Overlay(vars.hwnd.settings.main, "show")
}

Cheatsheet_MenuEntryAdd()
{
	global vars, settings

	x := y := h := ""
	name := vars.cheatsheet_menu.active
	EUI_Position(WinGetPos, &x, &y, , &h, "ahk_id " vars.hwnd.cheatsheet_menu.entryname)
	entryname := LLK_ControlGet(vars.hwnd.cheatsheet_menu.entryname)
	While (V1SubStr(entryname, 1, 1) = " ")
		entryname := V1SubStr(entryname, 2)
	While (V1SubStr(entryname, 0) = " ")
		entryname := V1SubStr(entryname, 1, -1)
	If !entryname
	{
		LLK_ToolTip(Lang_Trans("global_errorname"),, x, y + h,, "red")
		Return
	}
	Loop Parse "general,ui,image search,entries", "`,"
	{
		If (entryname = A_LoopField)
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),, x, y + h,, "red")
			Return
		}
	}
	Loop Parse entryname
	{
		If !LLK_IsType(A_LoopField, "alnum")
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 3), 2, x, y + h,, "red")
			Return
		}
	}
	If LLK_IniRead("cheat-sheets" vars.poe_version "\" name "\info.ini", "entries", entryname)
	{
		LLK_ToolTip(Lang_Trans("global_errorname", 4), 1.5,,,, "red")
		Return
	}
	ErrorLevel := EUI_Status(IniWrite, 1, "cheat-sheets" vars.poe_version "\" name "\info.ini", "entries", entryname)
	vars.cheatsheets.list[name].entries[entryname] := V1Map("panels", V1Array(), "ranks", V1Array())
	Loop 4
	{
		ErrorLevel := EUI_Status(IniWrite, "", "cheat-sheets" vars.poe_version "\" name "\info.ini", entryname, "panel " A_Index)
		vars.cheatsheets.list[name].entries[entryname].panels.Push("")
		ErrorLevel := EUI_Status(IniWrite, 0, "cheat-sheets" vars.poe_version "\" name "\info.ini", entryname, "panel " A_Index " rank")
		vars.cheatsheets.list[name].entries[entryname].ranks.Push(0)
	}
	Cheatsheet_Menu(name, 1)
}

Cheatsheet_MenuEntrySave()
{
	global vars, settings

	name := ErrorLevel := ""
	name := vars.cheatsheet_menu.active, ini := IniBatchRead("cheat-sheets" vars.poe_version "\" name "\info.ini")
	Loop 4
	{
		vars.cheatsheets.list[name].entries[vars.cheatsheet_menu.entry].panels[A_Index] := LLK_ControlGet(vars.hwnd.cheatsheet_menu["panelentry_" A_Index])
		If (V1StrReplace(LLK_ControlGet(vars.hwnd.cheatsheet_menu["panelentry_" A_Index]), "`n", "^^^") != ini[vars.cheatsheet_menu.entry]["panel " A_Index])
			ErrorLevel := EUI_Status(IniWrite, "`"" V1StrReplace(LLK_ControlGet(vars.hwnd.cheatsheet_menu["panelentry_" A_Index]), "`n", "^^^") "`"", "cheat-sheets" vars.poe_version "\" name "\info.ini", vars.cheatsheet_menu.entry, "panel " A_Index)
	}
}

Cheatsheet_MenuPaste(index)
{
	global vars, settings

	ErrorLevel := pBitmap := ""
	name := vars.cheatsheet_menu.active
	If V1InStr(A_Clipboard, ":\",,, 2) && V1InStr(A_Clipboard, "`r`n") ;multiple files in clipboard
	{
		If (index = "00")
		{
			LLK_ToolTip(Lang_Trans("cheat_multifiles"), 2,,,, "red")
			Return
		}

		If !Gui_MsgBox("cheat-sheet multipaste",, Lang_Trans("lvltracker_multipaste", 3, V1Array(LLK_InStrCount(A_Clipboard, ":"), index)),, V1Array("yes", "no"))
			Return
		Else
		{
			Loop Parse A_Clipboard, "`n", "`r"
			{
				If !V1InStr(".bmp.png.jpg", V1SubStr(A_LoopField, -3))
					continue
				ErrorLevel := EUI_Status(FileCopy, A_LoopField, "cheat-sheets" vars.poe_version "\" name "\[" index "].*", 1)
				index += 1, index := (index < 10) ? "0" index : index
			}
			Return
		}
	}
	Else If V1InStr(A_Clipboard, ":\") && V1InStr(".bmp.png.jpg", V1SubStr(A_Clipboard, -3)) ;single img-file in clipboard
		ErrorLevel := EUI_Status(FileCopy, A_Clipboard, "cheat-sheets" vars.poe_version "\" name "\[" index "].*", 1)
	Else
	{
		pBitmap := Gdip_CreateBitmapFromClipboard()
		If (pBitmap <= 0)
		{
			LLK_ToolTip(Lang_Trans("global_imageinvalid"), 2,,,, "red")
			Return
		}
		Else
		{
			ErrorLevel := EUI_Status(FileDelete, "`"cheat-sheets`" vars.poe_version `"\`"name `"\[`"index `"]*`"")
			Gdip_SaveBitmapToFile(pBitmap, "cheat-sheets" vars.poe_version "\" name "\[" index "].png", 100)
			Gdip_DisposeImage(pBitmap)
		}
	}
	Cheatsheet_Menu(name)
}

Cheatsheet_MenuPreview(name, filename)
{
	global vars, settings

	ErrorLevel := width := height := ratio := pBitmap_copy := hbmBitmap := xPos := yPos := ""
	If !FileExist("cheat-sheets" vars.poe_version "\" name "\" filename)
	{
		LLK_ToolTip(Lang_Trans("cheat_filemissing"),,,,, "red")
		ErrorLevel := !KeyWait("LButton")
		Return
	}
	hwnd := LLKGui.New("cheatsheet_tooltip", "-Caption +E0x20 +Border +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ")
	LLKGui.Margin("cheatsheet_tooltip", 0, 0)
	LLKGui.Color("cheatsheet_tooltip", "Black")
	LLKGui.Font("cheatsheet_tooltip", "cWhite s" settings.general.fSize, vars.system.font)
	vars.hwnd.cheatsheet_tooltip := hwnd

	v_file := ""
	Loop Files "cheat-sheets" vars.poe_version "\" name "\" filename
	{
		If V1InStr("jpg,bmp,png", A_LoopFileExt)
		{
			v_file := A_LoopFilePath
			Break
		}
	}
	pBitmap := Gdip_LoadImageFromFile(v_file)
	If (pBitmap <= 0)
	{
		LLK_ToolTip(Lang_Trans("cheat_loaderror") " " v_file, 1.5,,,, "red")
		Return
	}
	Else
	{
		Gdip_GetImageDimensions(pBitmap, &width, &height)
		If (height > vars.monitor.h*0.9)
		{
			ratio := (vars.monitor.h * 0.9) / height
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, ratio * width, ratio * height, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}
		Else If (width > vars.monitor.w*0.9)
		{
			pBitmap_copy := pBitmap
			pBitmap := Gdip_ResizeBitmap(pBitmap_copy, vars.monitor.w * 0.9, 10000, 1, 7)
			Gdip_DisposeImage(pBitmap_copy)
		}

		hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)
		LLKGui.Add("cheatsheet_tooltip", "Picture", "Section BackgroundTrans", "HBitmap:*" hbmBitmap)
		DeleteObject(hbmBitmap), Gdip_DisposeImage(pBitmap)

		LLKGui.Show("cheatsheet_tooltip", "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.cheatsheet_tooltip)
		xPos := (vars.general.xMouse - vars.client.x + vars.client.w/100 + width > vars.client.w) ? vars.client.x + vars.client.w - width : vars.general.xMouse + vars.client.w/100
		yPos := (vars.general.yMouse - vars.client.y + height/2 > vars.client.h) ? vars.client.y + vars.client.h - height : (vars.general.yMouse - vars.client.y - height/2 < vars.client.y) ? vars.client.y : vars.general.yMouse - height/2 ;cont
		LLKGui.Show("cheatsheet_tooltip", "NA x" xPos " y" yPos)
	}
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy("cheatsheet_tooltip")
	vars.hwnd.Delete("cheatsheet_tooltip")
}

Cheatsheet_MenuTag(cHWND, index)
{
	global vars, settings

	x := y := w := ErrorLevel := ""
	key := LLK_ControlGet(cHWND), name := vars.cheatsheet_menu.active
	EUI_Position(WinGetPos, &x, &y, &w, , "ahk_id " cHWND)

	If key && (!LLK_IsType(key, "alpha") || (key = " "))
	{
		LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5, x + w, y,, "red")
		LLKGui.Control("", cHWND, "")
		Return
	}
	If FileExist("cheat-sheets" vars.poe_version "\" name "\*] " key ".*")
	{
		LLK_ToolTip(Lang_Trans("m_hotkeys_error", 2), 1.5, x + w, y,, "red")
		LLKGui.Control("", cHWND, "")
		Return
	}

	If key
		ErrorLevel := EUI_Status(FileMove, "cheat-sheets" vars.poe_version "\" name "\[" index "]*", "cheat-sheets" vars.poe_version "\" name "\[" index "] " key ".*", 1)
	Else ErrorLevel := EUI_Status(FileMove, "cheat-sheets" vars.poe_version "\" name "\[" index "]*", "cheat-sheets" vars.poe_version "\" name "\[" index "].*", 1)
}

Cheatsheet_Rank(v_hotkey)
{
	global vars, settings

	check := ErrorLevel := ""
	check := LLK_HasVal(vars.hwnd.cheatsheet, vars.general.cMouse), name := vars.cheatsheets.active.name, control := V1StrReplace(check, "panel"), entry := vars.cheatsheets.entry
	hotkey0 := Hotkeys_RemoveModifiers(A_ThisHotkey)
	rank := (v_hotkey = "space") ? 0 : v_hotkey

	If V1InStr(check, "panel")
	{
		vars.cheatsheets.list[name].entries[entry].ranks[control] := rank
		ErrorLevel := EUI_Status(IniWrite, rank, "cheat-sheets" vars.poe_version "\" name "\info.ini", entry, "panel " control " rank")
		LLKGui.Control("+c" settings.cheatsheets.colors[rank], vars.general.cMouse)
		LLKGui.Control("movedraw", vars.general.cMouse)
	}
	ErrorLevel := !KeyWait(hotkey0)
}

Cheatsheet_Search(name)
{
	global vars, settings

	x1 := y1 := x2 := y2 := LIST := width := height := ErrorLevel := ""
	If !FileExist("cheat-sheets" vars.poe_version "\" name "\[check].bmp") ;return 0 if reference img-file is missing
	{
		If V1InStr(A_Gui, "settings_menu")
			LLK_ToolTip(Lang_Trans("global_calibrate", 2),,,,, "yellow")
		Return 0
	}

	If !vars.cheatsheets.list[name].x1 && !V1InStr(A_Gui, "settings_menu") ;return 0 if check has not been tested before
		Return 0

	pHaystack := V1InStr(A_Gui, "settings_menu") ? Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1) : vars.cheatsheets.pHaystack
	If V1InStr(A_Gui, "settings_menu") ;search whole client-area if search was initiated from settings menu
		x1 := 0, y1 := 0, x2 := 0, y2 := 0
	Else ;otherwise, load last-known coordinates
	{
		x1 := (vars.cheatsheets.list[name].area = "static") ? vars.cheatsheets.list[name].x1 : (vars.cheatsheets.list[name].x1 - 100 <= 0) ? 0 : vars.cheatsheets.list[name].x1 - 100
		y1 := (vars.cheatsheets.list[name].area = "static") ? vars.cheatsheets.list[name].y1 : (vars.cheatsheets.list[name].y1 - 100 <= 0) ? 0 : vars.cheatsheets.list[name].y1 - 100
		x2 := (vars.cheatsheets.list[name].area = "static") ? vars.cheatsheets.list[name].x1 + vars.cheatsheets.list[name].x2 : (vars.cheatsheets.list[name].x1 + vars.cheatsheets.list[name].x2 + 100 >= vars.client.w) ? vars.client.w - 1 : vars.cheatsheets.list[name].x1 + vars.cheatsheets.list[name].x2 + 100 ;cont
		y2 := (vars.cheatsheets.list[name].area = "static") ? vars.cheatsheets.list[name].y1 + vars.cheatsheets.list[name].y2 : (vars.cheatsheets.list[name].y1 + vars.cheatsheets.list[name].y2 + 100 >= vars.client.h) ? vars.client.h - 1 : vars.cheatsheets.list[name].y1 + vars.cheatsheets.list[name].y2 + 100 ;cont
	}

	If !vars.pics.cheatsheets_checks[name " [check].bmp"]
		vars.pics.cheatsheets_checks[name " [check].bmp"] := LLK_ImageCache("cheat-sheets" vars.poe_version "\" name "\[check].bmp")
	pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.cheatsheets_checks[name " [check].bmp"]) ;load reference img-file that will be searched for in the screenshot

	If (pNeedle <= 0)
	{
		Gui_MsgBox("cheat-sheet error",, Lang_Trans("cheat_loaderror") " " name)
		Gdip_DisposeImage(pHaystack)
		Return 0
	}
	If (Gdip_ImageSearch(pHaystack, pNeedle, &LIST, x1, y1, x2, y2, vars.imagesearch.variation,, 1, 1) > 0) ;reference img-file was found in the screenshot
	{
		If V1InStr(A_Gui, "settings_menu") ;if search was initiated from settings menu, save positive coordinates
		{
			Gdip_GetImageDimension(pNeedle, &width, &height) ;get dimensions of the reference img-file
			ErrorLevel := EUI_Status(IniWrite, LIST "," Format("{:0.0f}", width) "," Format("{:0.0f}", height), "cheat-sheets" vars.poe_version "\" name "\info.ini", "image search", "last coordinates") ;write string to ini-file
		}
		Gdip_DisposeImage(pNeedle) ;clear reference-img file from memory
		If V1InStr(A_Gui, "settings_menu")
			Gdip_DisposeImage(pHaystack) ;clear screenshot from memory
		Return 1
	}
	Gdip_DisposeImage(pNeedle)
	If V1InStr(A_Gui, "settings_menu")
	{
		LLK_ToolTip(Lang_Trans("global_negative"),,,,, "Red")
		Gdip_DisposeImage(pHaystack)
	}
	Return 0
}

Cheatsheet_TAB()
{
	global vars, settings

	ErrorLevel := ""
	If FileExist("cheat-sheets" vars.poe_version "\" vars.cheatsheets.active.name "\[00].*")
	{
		Cheatsheet_Image("", vars.hotkeys.tab)
		ErrorLevel := !KeyWait(vars.hotkeys.tab)
		vars.cheatsheets[vars.cheatsheets.active.name].include := V1Array()
		For key, val in vars.cheatsheets[vars.cheatsheets.active.name].include0
			vars.cheatsheets[vars.cheatsheets.active.name].include.Push(val)
		Cheatsheet_Image()
	}
	ErrorLevel := !KeyWait(vars.hotkeys.tab)
}
