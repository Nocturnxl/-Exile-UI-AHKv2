Init_searchstrings()
{
	global vars, settings

	ErrorLevel := ""
	If !vars.poe_version && !FileExist("ini\search-strings.ini")
	{
		ErrorLevel := EUI_Status(IniWrite, 0, "ini\search-strings.ini", "searches", "beast crafting")
		ErrorLevel := EUI_Status(IniWrite, "", "ini\search-strings.ini", "beast crafting", "last coordinates")
		ErrorLevel := EUI_Status(IniWrite, "`"warding`"", "ini\search-strings.ini", "beast crafting", "00-flasks: curse")
		ErrorLevel := EUI_Status(IniWrite, "`"sealing|lizard`"", "ini\search-strings.ini", "beast crafting", "00-flasks: bleed")
		ErrorLevel := EUI_Status(IniWrite, "`"earthing|conger`"", "ini\search-strings.ini", "beast crafting", "00-flasks: shock")
		ErrorLevel := EUI_Status(IniWrite, "`"convection|deer`"", "ini\search-strings.ini", "beast crafting", "00-flasks: freeze")
		ErrorLevel := EUI_Status(IniWrite, "`"damping|urchin`"", "ini\search-strings.ini", "beast crafting", "00-flasks: ignite")
		ErrorLevel := EUI_Status(IniWrite, "`"antitoxin|skunk`"", "ini\search-strings.ini", "beast crafting", "00-flasks: poison")
	}
	Else If vars.poe_version && !FileExist("ini 2\search-strings.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini 2\search-strings.ini", "searches")

	If !IsObject(vars.searchstrings)
		vars.searchstrings := V1Map()
	vars.searchstrings.list := V1Map(), vars.searchstrings.enabled := 0, ini := IniBatchRead("ini" vars.poe_version "\search-strings.ini"), remove := V1Array()

	settings.searchstrings := V1Map("universal_hotkey", ini["universal_search-strings"].hotkey_)
	HotIfWinActive("ahk_group poe_ahk_window")
	If !Blank(settings.searchstrings.universal_hotkey) && Hotkeys_Convert(settings.searchstrings.universal_hotkey)
		EUI_Hotkey(Hotkeys_Convert(settings.searchstrings.universal_hotkey), "String_Universal", "On")
	Else settings.searchstrings.universal_hotkey := ""

	For key in ini["hideout lilly"]
		If V1InStr(key, "exile leveling")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", "hideout lilly", key)
			remove.Push(key)
		}

	For index, val in remove
		ini["hideout lilly"].Delete(val)

	For key, val in ini.searches
	{
		If (settings.general.lang_client != "english" && !vars.client.stream && key = "beast crafting")
			Continue
		vars.searchstrings.list[key] := V1Map("enable", val)
		If val
			vars.searchstrings.enabled += 1
	}
	vars.searchstrings.list["universal_search-strings"] := V1Map("enable", 1)

	For key in vars.searchstrings.list
	{
		Loop Parse ini[key]["last coordinates"], "`,"
		{
			If (A_Index = 1)
				vars.searchstrings.list[key].x1 := A_LoopField
			Else if (A_Index = 2)
				vars.searchstrings.list[key].y1 := A_LoopField
			Else if (A_Index = 3)
				vars.searchstrings.list[key].x2 := A_LoopField + vars.searchstrings.list[key].x1
			Else vars.searchstrings.list[key].y2 := A_LoopField + vars.searchstrings.list[key].y1
		}

		For inikey, inival in ini[key]
		{
			If V1InStr(inikey, "last coordinates") || V1InStr(inikey, "_")
				Continue
			If !IsObject(vars.searchstrings.list[key].strings)
				vars.searchstrings.list[key].strings := V1Map()
			inikey := LLK_StringCase(inikey), vars.searchstrings.list[key].strings[inikey] := V1Array()
			Loop Parse V1StrReplace(inival, " `;`;`; ", "`n"), "`n"
			{
				If Blank(A_LoopField)
					Continue
				vars.searchstrings.list[key].strings[inikey].Push(A_LoopField)
			}
			vars.searchstrings.list[key].strings[inikey].0 := V1StrReplace(inival, " `;`;`; ", "`n")
		}
	}
}

String_ContextMenu(name := "")
{
	global vars, settings

	v_string := ErrorLevel := ""
	strings := vars.searchstrings.list[name].strings ;short-cut
	If (name = "exile-leveling")
		vars.searchstrings.active := V1Array("exile-leveling", "vendor"), v_string := "vendor"

	If (A_Gui = "searchstrings_context") || (name = "exile-leveling") || (strings.Count() = 1)
	{
		ErrorLevel := !KeyWait("LButton")
		If (name = "exile-leveling")
			A_Clipboard := vars.leveltracker.string.1
		Else If (strings.Count() = 1)
		{
			For key in strings
				v_string := key, vars.searchstrings.active := V1Array(name, key)
		}
		Else If (name != "exile-leveling")
			name := vars.searchstrings.active.1, v_string := vars.searchstrings.list[name].strings.HasKey("00-" A_GuiControl) ? "00-" A_GuiControl : A_GuiControl, vars.searchstrings.active.2 := v_string
		LLKGui.Destroy("searchstrings_context")
		vars.hwnd.Delete("searchstrings_context")
		EUI_Status(WinActivate, "ahk_group poe_window")
		ErrorLevel := !WinWaitActive("ahk_group poe_window")
		If (name != "exile-leveling")
			vars.searchstrings.clipboard := vars.searchstrings.list[name].strings[v_string].1, A_Clipboard := V1StrReplace(vars.searchstrings.list[name].strings[v_string].1, ";")
		SendInput("^{f}")
		Sleep(100)
		SendInput("{DEL}^{v}{Enter}")

		If (name != "exile-leveling") && (vars.searchstrings.list[name].strings[v_string].2 = "") && !V1InStr(vars.searchstrings.list[name].strings[v_string].1, ";") || (name = "exile-leveling" && Blank(vars.leveltracker.string.2))
			Return
		If (name != "exile-leveling") && (vars.searchstrings.list[name].strings[v_string].Length() > 1)
			vars.searchstrings.active.3 := 1, vars.searchstrings.active.4 := vars.searchstrings.list[name].strings[v_string].Length()
		Else If (name = "exile-leveling") && !Blank(vars.leveltracker.string.2)
			vars.searchstrings.active := V1Array("exile-leveling", "vendor", 1, vars.leveltracker.string.Count())
		ToolTip_Mouse("searchstring")
		Return
	}

	If !vars.searchstrings.list[name].strings.Count()
	{
		LLK_ToolTip(Lang_Trans("cheat_entrynotext", 1, V1Array(V1StrReplace(name, "_", " "))), 1.5,,,, "yellow")
		Return
	}
	hwnd := LLKGui.New("searchstrings_context", "-Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
	LLKGui.Margin("searchstrings_context", settings.general.fWidth, settings.general.fHeight/3)
	LLKGui.Color("searchstrings_context", "Black")
	LLKGui.Font("searchstrings_context", "s" settings.general.fSize " cWhite", vars.system.font)
	vars.hwnd.searchstrings_context := hwnd, vars.searchstrings.active := V1Array(name)

	For key, val in strings
		LLKGui.Add("searchstrings_context", "Text", "y+" settings.general.fHeight/3 (Blank(val.0) ? " cGray" : " gString_ContextMenu"), V1StrReplace(key, "00-"))
	LLKGui.Show("searchstrings_context", "NA x" vars.general.xMouse " y" vars.general.yMouse)
}

String_Menu(name)
{
	global vars, settings
	static toggle := 0

	x := y := yPos := xPos := width := xPos_max := header := height := ""
	added := style := cEntry := w := h := ""
	LLK_Overlay(vars.hwnd.settings.main, "hide")
	If WinExist("ahk_id " vars.hwnd.searchstrings_menu.main)
		EUI_Position(WinGetPos, &x, &y, , , "ahk_id " vars.hwnd.searchstrings_menu.main)
	If !IsObject(vars.searchstrings.menu)
		vars.searchstrings.menu := V1Map()
	vars.searchstrings.menu.active := V1Array(name, vars.searchstrings.menu.active.2), active := vars.searchstrings.menu.active
	toggle := !toggle, v_GUI_name := "searchstrings_menu" toggle
	searchstrings_menu := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +Border +E0x02000000 +E0x00080000 ", "exile UI: search-string configuration")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.general.fWidth/2, settings.general.fHeight/4)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.searchstrings_menu.main, vars.hwnd.searchstrings_menu := V1Map("main", searchstrings_menu)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Section Border Center gString_Menu2 ", Lang_Trans("search_header") " " V1StrReplace(name, "_", " "))
	vars.hwnd.searchstrings_menu.winbar := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border gString_MenuClose Center  w" settings.general.fWidth*2, "x")
	vars.hwnd.searchstrings_menu.winx := hwnd

	LLKGui.Font(v_GUI_name, "bold underline s" settings.general.fSize)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs  x" settings.general.fWidth/2, Lang_Trans("global_newentry"))
	EUI_Position(WinGetPos, , &yPos, , , "ahk_id " hwnd)
	LLKGui.Font(v_GUI_name, "norm s" settings.general.fSize - 2)
	hwnd0 := LLKGui.Add(v_GUI_name, "Picture", "ys BackgroundTrans hp w-1 ", "HBitmap:*" vars.pics.global.help)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "xs w" settings.general.fWidth*15 " cBlack ", "")
	vars.hwnd.help_tooltips["searchstrings_config entry-about"] := hwnd0, vars.hwnd.searchstrings_menu.name := hwnd
	EUI_Position(WinGetPos, &xPos, , &width, , "ahk_id " hwnd)
	xPos_max := (xPos + width > xPos_max) ? xPos + width : xPos_max

	For key, value in vars.searchstrings.list[name].strings
	{
		If V1InStr(key, "00-")
			Continue
		If !header
		{
			LLKGui.Font(v_GUI_name, "bold underline s" settings.general.fSize)
			LLKGui.Add(v_GUI_name, "Text", "Section xs y+" settings.general.fHeight*0.8 " Center BackgroundTrans", Lang_Trans("global_savedentry"))
			LLKGui.Font(v_GUI_name, "norm")
			hwnd := LLKGui.Add(v_GUI_name, "Picture", "ys BackgroundTrans hp w-1 ", "HBitmap:*" vars.pics.global.help)
			EUI_Position(WinGetPos, &xPos, , &width, &height, "ahk_id " hwnd)
			vars.hwnd.help_tooltips["searchstrings_config entry-list"] := hwnd, xPos_max := (xPos + width > xPos_max) ? xPos + width : xPos_max, added := 0, header := 1
		}

		If !vars.searchstrings.menu.active.2
			vars.searchstrings.menu.active.2 := key
		style := !added ? "y+0" : "y+" settings.general.fHeight/6, added += 1
		LLKGui.Add(v_GUI_name, "Text", "Section xs Border " style " Center BackgroundTrans", " " Lang_Trans("global_delete", 2) " ")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp range0-500 Disabled BackgroundBlack cRed ", "")
		vars.hwnd.searchstrings_menu["delbar_" key] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xp yp wp hp gString_Menu2 ", "")
		vars.hwnd.searchstrings_menu["del_" key] := hwnd
		cEntry := Blank(value.1) ? " cGray" : " cWhite", cEntry := (key = vars.searchstrings.menu.active.2) ? " cFuchsia" : cEntry
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/2 cEntry "  gString_Menu2", key)
		vars.hwnd.searchstrings_menu["select_" key] := hwnd
		EUI_Position(WinGetPos, &xPos, , &width, , "ahk_id " hwnd)
		xPos_max := (xPos + width > xPos_max) ? xPos + width : xPos_max
	}

	;Gui, %GUI_name%: Font, % "s"settings.general.fSize
	hwnd := LLKGui.Add(v_GUI_name, "Button", "hidden x0 y0 default gString_Menu2 ", "ok")
	vars.hwnd.searchstrings_menu.add := hwnd
	style := (Blank(active.2) ? "ReadOnly " : "cBlack ") " w" settings.general.fWidth*40
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "x" xPos_max + settings.general.fWidth " y" yPos " r12 Border  " style, Blank(active.2) ? "" : vars.searchstrings.list[active.1].strings[active.2].0)
	vars.hwnd.searchstrings_menu.edit := hwnd
	LLKGui.Show(v_GUI_name, "x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.searchstrings_menu.main)
	EUI_Status(ControlMove, , , w + 1 - settings.general.fWidth*2, , vars.hwnd.searchstrings_menu.winbar)
	EUI_Status(ControlMove, w - settings.general.fWidth*2, , , , vars.hwnd.searchstrings_menu.winx)
	Sleep(50)
	If !Blank(x)
		x := (x + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w : x, y := (y + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : y
	LLKGui.Show(v_GUI_name, Blank(x) ? "x" vars.client.x " y" vars.monitor.y +vars.client.yc - h//2 : "x" x " y" y)
	LLK_Overlay(searchstrings_menu, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

String_Menu2(cHWND)
{
	global vars, settings

	check := ErrorLevel := name := x := y := w := h := v_error := ""
	start := xWin := yWin := wWin := hWin := xMouse := yMouse := xPos := ""
	yPos := ""
	check := LLK_HasVal(vars.hwnd.searchstrings_menu, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), active := vars.searchstrings.menu.active
	String_MenuSave()
	If V1InStr(check, "del_")
	{
		If LLK_Progress(vars.hwnd.searchstrings_menu["delbar_" control], "LButton")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", active.1, control)
			Init_searchstrings()
			If (active.2 = control)
				active.2 := ""
		}
		Else Return
	}
	Else If V1InStr(check, "select_")
		active.2 := control
	Else If (check = "add")
	{
		name := Trim(LLK_ControlGet(vars.hwnd.searchstrings_menu.name), " ")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.searchstrings_menu.name)
		If (name = "last coordinates")
			v_error := V1Array("invalid name", 1)
		If vars.searchstrings.list[active.1].strings.HasKey(name)
			v_error := V1Array("name already in use", 1.5)
		Loop Parse name
			If !LLK_IsType(A_LoopField, "alnum")
				v_error := V1Array("regular letters, spaces,`nand numbers only", 2)
		If (name = "")
			v_error := V1Array("name cannot be blank", 1.5)
		If v_error.1
		{
			LLK_ToolTip(v_error.1, v_error.2, x, y + h,, "red")
			Return
		}
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\search-strings.ini", active.1, name)
		active.2 := name
		Init_searchstrings()
	}
	Else If (check = "winbar")
	{
		start := A_TickCount
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.searchstrings_menu.main)
		MouseGetPos(&xMouse, &yMouse)
		While GetKeyState("LButton", "P")
		{
			If (A_TickCount >= start + 100)
				LLK_Drag(wWin, hWin, &xPos, &yPos, 1, A_Gui,, xMouse - xWin, yMouse - yWin)
			Sleep(1)
		}
		vars.general.drag := 0
		Return
	}

	If V1InStr(check, "del_") || V1InStr(check, "select_") || (check = "add")
		String_Menu(vars.searchstrings.menu.active.1)
}

String_MenuClose()
{
	global vars, settings

	String_MenuSave()
	EUI_Status(WinActivate, "ahk_group poe_window")
	LLK_Overlay(vars.hwnd.settings.main, "show"), vars.searchstrings.menu.active.2 := ""
	LLKGui.Destroy(Gui_Name(vars.hwnd.searchstrings_menu.main))
}

String_MenuSave()
{
	global vars, settings

	ErrorLevel := ""
	active := vars.searchstrings.menu.active, edit := LLK_ControlGet(vars.hwnd.searchstrings_menu.edit)
	If Blank(active.2) || !WinExist("ahk_id " vars.hwnd.searchstrings_menu.main)
		Return
	While (V1SubStr(edit, 1, 1) = " ") || (V1SubStr(edit, 1, 1) = "`n")
		edit := V1SubStr(edit, 2)
	While (V1SubStr(edit, 0) = " ") || (V1SubStr(edit, 0) = "`n")
		edit := V1SubStr(edit, 1, -1)
	If (edit != vars.searchstrings.list[active.1].strings[active.2].0)
	{
		ErrorLevel := EUI_Status(IniWrite, "`"" V1StrReplace(edit, "`n", " `;`;`; ") "`"", "ini" vars.poe_version "\search-strings.ini", active.1, active.2)
		Init_searchstrings()
	}
}

String_Scroll(v_hotkey)
{
	global vars, settings

	index := original := ""
	If (A_TickCount < vars.searchstrings.scroll + 300)
		Return

	active := vars.searchstrings.active, clip := vars.searchstrings.clipboard, vars.searchstrings.scroll := A_TickCount
	If V1InStr(v_hotkey, "WheelUp")
	{
		If V1InStr(clip, ";")
			index := V1SubStr(clip, V1InStr(clip, ";") + 1), index := V1SubStr(index, 1, V1InStr(index, ";") - 1), original := ";" index ";", index += 1 ;isolate scroll-index and increase by 1
		Else If (active.3 > 1)
			active.3 -= 1
		Else Return
	}
	Else If V1InStr(v_hotkey, "WheelDown")
	{
		If V1InStr(clip, ";")
			index := V1SubStr(clip, V1InStr(clip, ";") + 1), index := V1SubStr(index, 1, V1InStr(index, ";") - 1), original := ";" index ";", index -= 1 ;isolate scroll-index and increase by 1
		Else If (active.3 < active.4)
			active.3 += 1
		Else Return
	}
	Else
	{
		SetTimer(ToolTip_Mouse, 0)
		LLKGui.Destroy("tooltip_mouse")
		vars.Delete("tooltip_mouse"), vars.searchstrings.Delete("active"), vars.hwnd.Delete("tooltip_mouse")
		ToolTip_Mouse("reset")
		Return
	}

	If !V1InStr(clip, ";")
		LLKGui.Control("text", vars.hwnd.tooltip_mouse.text, Lang_Trans("omnikey_scroll") " " vars.searchstrings.active.3 "/" vars.searchstrings.active.4 "`n" Lang_Trans("omnikey_escape"))
	If index
		vars.searchstrings.clipboard := V1StrReplace(vars.searchstrings.clipboard, original, ";" index ";"), A_Clipboard := V1StrReplace(vars.searchstrings.clipboard, ";")
	Else A_Clipboard := (active.1 = "exile-leveling") ? vars.leveltracker.string[active.3] : vars.searchstrings.list[active.1].strings[active.2][active.3]
	SendInput("^{f}")
	Sleep(100)
	SendInput("{DEL}^{v}{Enter}")
}

String_Search(name)
{
	global vars, settings

	x1 := y1 := x2 := y2 := LIST := width := height := ErrorLevel := ""
	var := vars.searchstrings.list[name]
	If !FileExist("img\Recognition (" vars.client.h "p)\GUI\[search-strings" vars.poe_version "] " name ".bmp") ;return 0 if reference img-file is missing
	{
		If V1InStr(A_Gui, "settings_menu")
			LLK_ToolTip(Lang_Trans("global_calibrate", 2),,,,, "yellow")
		Return 0
	}

	If !var.x1 && !V1InStr(A_Gui, "settings_menu") ;return 0 if search doesn't have coordinates or strings
		Return 0

	pHaystack_searchstrings := V1InStr(A_Gui, "settings_menu") ? Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1) : vars.searchstrings.pHaystack
	If V1InStr(A_Gui, "settings_menu") ;search whole client-area if search was initiated from settings menu, or if this specific search doesn't have last-known coordinates
		x1 := 0, y1 := 0, x2 := 0, y2 := 0
	Else x1 := var.x1, y1 := var.y1, x2 := var.x2, y2 := var.y2

	If !vars.pics.search_strings[name]
		vars.pics.search_strings[name] := LLK_ImageCache("img\Recognition (" vars.client.h "p)\GUI\[search-strings" vars.poe_version "] " name ".bmp")
	pNeedle_searchstrings := Gdip_CreateBitmapFromHBITMAP(vars.pics.search_strings[name]) ;load reference img-file that will be searched for in the screenshot
	If V1InStr(A_Gui, "settings_menu") && (pNeedle_searchstrings <= 0)
	{
		Gui_MsgBox("cheat-sheet loaderror",, Lang_Trans("cheat_loaderror") " " name)
		Gdip_DisposeImage(pHaystack_searchstrings)
		Return 0
	}

	If (Gdip_ImageSearch(pHaystack_searchstrings, pNeedle_searchstrings, &LIST, x1, y1, x2, y2, vars.imagesearch.variation,, 1, 1) > 0) ;reference img-file was found in the screenshot
	{
		If V1InStr(A_Gui, "settings_menu") ;if search was initiated from settings menu, save positive coordinates
		{
			Gdip_GetImageDimension(pNeedle_searchstrings, &width, &height) ;get dimensions of the reference img-file
			ErrorLevel := EUI_Status(IniWrite, LIST "," Format("{:0.0f}", width) "," Format("{:0.0f}", height), "ini" vars.poe_version "\search-strings.ini", name, "last coordinates") ;write coordinates to ini-file
		}
		Gdip_DisposeImage(pNeedle_searchstrings) ;clear reference-img file from memory
		If V1InStr(A_Gui, "settings_menu")
			LLK_ToolTip(Lang_Trans("global_positive"),,,,, "lime"), Gdip_DisposeImage(pHaystack_searchstrings)
		Return 1
	}
	Else Gdip_DisposeImage(pNeedle_searchstrings)

	If V1InStr(A_Gui, "settings_menu")
		LLK_ToolTip(Lang_Trans("global_negative"),,,,, "red"), Gdip_DisposeImage(pHaystack_searchstrings)
	Return 0
}

String_Universal()
{
	global vars, settings

	String_ContextMenu("universal_search-strings")
	ErrorLevel := !KeyWait(Hotkeys_Convert(settings.searchstrings.universal_hotkey))
}
