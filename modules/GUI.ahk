Gui_Animate(mode, hwnd)
{
	global vars, settings

	multi := (mode = "close" ? -1 : 1)
	Loop 10
	{
		EUI_Status(WinSetTransColor, "Purple " (mode = "close" ? 255 : settings.general.animations.trans) + multi * A_Index * 20, "ahk_id " hwnd)
		Sleep(15)
	}
}

Gui_BackgroundPanel(HWND, rounded_corners := "[]", radius := "", border := "[]", color := 0)
{
	global vars, settings
	static brushes := V1Map()

	contrast := push := insert := resize := no_resize := size := pBitmap := G := ""
	hex_prev := aa := offset := ""
	override := V1InStr(IsObject(rounded_corners) ? rounded_corners.5 : rounded_corners, "override")
	cButtons := settings.general.cButtons, cButtons2 := settings.general.cButtons2, slop := settings[(override ? "leveltracker" : "general")].slop, contrast := settings.general.contrast
	If (rounded_corners.5 != "override") ;"override" is a temporary band-aid fix so the design toggle in the act-tracker section overrides the (currently hidden) global toggle
		If (rounded_corners = "override") || slop && (rounded_corners = 1)
			rounded_corners := V1Array(1, 1, 1, 1)
		Else If !settings.general.slop || !IsObject(rounded_corners)
			rounded_corners := V1Array(0, 0, 0, 0)

	If V1InStr(border, "push ")
		push := V1StrReplace(border, "push ")
	Else If V1InStr(border, "insert ")
		insert := V1StrReplace(border, "insert ")

	If Blank(color)
		color := 0
	trans := (StrLen(color) > 6)

	If border && IsNumber(border)
		resize := border
	Else resize := 0

	If IsObject(HWND)
		HWND := HWND.1, no_resize := 1

	is_window := EUI_Value(EUI_ControlList, "ahk_id " HWND)
	size := LLK_WinGetPos(HWND), size.h += (is_window || no_resize ? 0 : 2 + resize)

	If !IsObject(border)
	{
		border := V1Array()
		Loop Max(1 + (contrast ? 0 : 1), settings[(override ? "leveltracker" : "general")].fHeight//10)
			border.Push(!Blank(insert) ? insert : cButtons2)

		If !Blank(push)
			border.Push(push)
		Else If contrast && color && (color != cButtons2)
			border.Push(0)
		Else If !color
			border.Push(cButtons)
	}

	border.Push(RGB_Middle(color, border[border.MaxIndex()]))

	If !IsNumber(radius)
		radius := Ceil(is_window ? Min(size.h, size.w)/30 : (size.h - (no_resize ? 0 : 2))/3)

	pBitmap := Gdip_CreateBitmap(size.w, size.h), G := Gdip_GraphicsFromImage(pBitmap,, (is_window ? 3 : 4)), Gdip_SetPixelOffsetMode(G, 4)
	If !brushes[0]
		brushes[0] := Gdip_BrushCreateSolid(0xFF000000), brushes["800080"] := Gdip_BrushCreateSolid(0xFF800080)
	If LLK_HasVal(rounded_corners, 1)
		Gdip_FillRectangle(G, brushes[(!is_window ? 0 : "800080")], 0, 0, size.w, size.h)

	For index, hex in border
	{
		If !Blank(hex_prev) && (hex_prev = hex) && (!is_window || is_window && aa)
			Continue
		If !brushes[hex]
			brushes[hex] := Gdip_BrushCreateSolid("0xFF" . hex)
		If is_window && (index > 1 && !aa)
			Gdip_SetSmoothingMode(G, 4), aa := 1
		offset := index - 1
		Gdip_FillRoundedRectangle(g, brushes[hex], offset, offset, size.w - 2*offset, size.h - 2*offset, Max(1, radius - offset), (slop && border.Count() > 2 && index >= border.Count() - 1 ? V1Array(1, 1, 1, 1) : rounded_corners))
		hex_prev := hex
	}
	If !brushes[color]
		brushes[color] := Gdip_BrushCreateSolid(trans ? color : "0xFF" . color)

	If trans
		Gdip_SetCompositingMode(G, 1), Gdip_SetSmoothingMode(G, 3)
	If (color != border[border.MaxIndex()])
		Gdip_FillRoundedRectangle(g, brushes[color], border.Count(), border.Count(), size.w - 2*border.Count(), size.h - 2*border.Count(), Max(1, radius - border.Count()), (slop ? V1Array(1, 1, 1, 1) : rounded_corners))
	hBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap), Gdip_DisposeImage(pBitmap), Gdip_DeleteGraphics(G)
	Return hBitmap
}

Gui_BackgroundWindow(v_gui_name, width, height, radius, margin, trans) ;currently unused
{
	global vars, settings

	hbm := hdc := ""
	hwnd_window := LLKGui.New(v_gui_name, "-Caption +E0x80000 +E0x20 +LastFound +AlwaysOnTop +ToolWindow ")
	LLKGui.Show(v_gui_name, "NA")

	hbm := CreateDIBSection(width, height), hdc := CreateCompatibleDC(), obm := SelectObject(hdc, hbm), G := Gdip_GraphicsFromHDC(hdc)
	Gdip_SetSmoothingMode(G, 4), Gdip_SetPixelOffsetMode(G, 4)
	pBrush := Gdip_BrushCreateSolid(0xFF646464), pBrush2 := Gdip_BrushCreateSolid(0xFF000000)

	Gdip_FillRoundedRectangle(G, pBrush, 0, 0, width, height, radius)
	Gdip_FillRoundedRectangle(G, pBrush2, margin, margin, width - 2*margin, height - 2*margin, radius - 2)

	Gdip_DeleteBrush(pBrush), Gdip_DeleteBrush(pBrush2)
	UpdateLayeredWindow(hwnd_window, hdc, 0, 0, width, height, trans)

	SelectObject(hdc, obm), DeleteObject(hbm), DeleteDC(hdc), Gdip_DeleteGraphics(G)
	Return hwnd_window
}

Gui_CheckBounds(&xPos, &yPos, width, height)
{
	global vars, settings

	xPos := (xPos < vars.monitor.x) ? vars.monitor.x : (xPos + width >= vars.monitor.x + vars.monitor.w ? vars.monitor.x + vars.monitor.w - width : xPos)
	yPos := (yPos < vars.monitor.y) ? vars.monitor.y : (yPos + height >= vars.monitor.y + vars.monitor.h ? vars.monitor.y + vars.monitor.h - height : yPos)
}

Gui_ClientFiller(mode := "") ;creates a black full-screen GUI to fill blank space between the client and monitor edges when using custom resolutions
{
	global vars, settings

	hwnd := ErrorLevel := ""
	If Blank(mode)
	{
		hwnd := LLKGui.New("ClientFiller", "-DPIScale -Caption +ToolWindow +LastFound" (settings.general.ClientFillerTaskbar ? " +AlwaysOnTop" : "") " ")
		LLKGui.Color("ClientFiller", "Black")
		LLKGui.Margin("ClientFiller", 0, 0)
		EUI_Status(WinSetTransColor, "Fuchsia")
		LLKGui.Add("ClientFiller", "Progress", "Disabled BackgroundFuchsia x" (settings.general.ClientFillerSplit ? 0 : vars.client.x - vars.monitor.x) " y" vars.client.y - vars.monitor.y " w" (settings.general.ClientFillerSplit ? vars.monitor.w : vars.client.w) " h" vars.client.h, 0)
		If settings.general.ClientFillerSplit
		{
			LLKGui.Add("ClientFiller", "Progress", "Disabled BackgroundFuchsia x0 y0 w" (vars.client.x - vars.monitor.x) " h" vars.monitor.h)
			LLKGui.Add("ClientFiller", "Progress", "Disabled BackgroundFuchsia x" (vars.client.x - vars.monitor.x) + vars.client.w " y0 w" (vars.monitor.w - vars.client.w - (vars.client.x - vars.monitor.x)) " h" vars.monitor.h)
		}
		vars.hwnd.ClientFiller := hwnd
	}
	Else If (mode = "show")
	{
		EUI_Status(WinSetAlwaysOnTop, true, "ahk_id " vars.hwnd.poe_client)
		LLKGui.Show("ClientFiller", "NA x" vars.monitor.x " y" vars.monitor.y . (settings.general.ClientFillerTaskbar ? " w" vars.monitor.w " h" vars.monitor.h : " Maximize"))
		ErrorLevel := !WinWait("ahk_id " vars.hwnd.ClientFiller)
		EUI_Status(WinSetAlwaysOnTop, false, "ahk_id " vars.hwnd.poe_client)
	}
}

Gui_CreateGraph(width, height, graph, color)
{
	global vars, settings
	static brush := "", pen := ""

	hbmBitmap := hdcBitmap := wMargins := hMargins := baseline := ""
	wPen := Ceil(height/80)
	If !IsObject(brush)
		brush := V1Map("black", Gdip_BrushCreateSolid(0xFF000000)), pen := V1Map("baseline", Gdip_CreatePen(0xFFFFFFFF, 1))

	hbmBitmap := CreateDIBSection(width, height), hdcBitmap := CreateCompatibleDC(), obmBitmap := SelectObject(hdcBitmap, hbmBitmap), gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
	Gdip_FillRectangle(gBitmap, brush.black, 0, 0, width, height)

	wMargins := V1Round(width/40), hMargins := V1Round(height/20), width2 := width - 2*wMargins, height2 := height - 2*hMargins, line := V1Array()
	If !pen[color]
		pen[color] := Gdip_CreatePen("0xFF" . color, wPen)
	If !brush[color]
		brush[color] := Gdip_BrushCreateSolid("0xFF" . color)

	v_min := v_max := running := 0
	For index, val in graph
		running += val, v_min := (running < v_min ? running : v_min), v_max := (running > v_max ? running : v_max)

	xScale := Floor(width2 / Max(1, graph.Count()))
	yScale := v_max = v_min ? 0 : V1Round(height2 / (v_max - v_min), 4)
	baseline := hMargins + v_max * yScale, running := 0, line.InsertAt(1, wMargins, baseline)
	Gdip_DrawCurve(gBitmap, pen.baseline, V1Array(wMargins, baseline, width - wMargins, baseline))
	Gdip_SetSmoothingMode(gBitmap, 4)
	For index, val in graph
	{
		running += val, line.Push(index * xScale), line.Push(baseline - running * yScale)
		Gdip_FillRectangleC(gBitmap, brush[color], index * xScale, baseline - running * yScale, wPen)
	}

	Gdip_DrawCurve(gBitmap, pen[color], line, 0)

	SelectObject(hdcBitmap, obmBitmap), DeleteDC(hdcBitmap), Gdip_DeleteGraphics(gBitmap)
	Return hbmBitmap
}

Gui_DropDownList(v_object, coord_array, align := "", altsubmit := 0, prev_align := "Center")
{
	global vars, settings, json

	wList := hList := hwnd := x := y := w := h := xPos := ""
	yPos := safe := win_hover := control_hover := wMouse := cMouse := input := ""
	v_type := v_object.type
	hwnd_ddl := LLKGui.New("DDL", "-Caption -DPIScale +LastFound +ToolWindow +AlwaysOnTop +E0x02000000 +E0x00080000 ", "Exile UI: Drop-Down List")
	LLKGui.Color("DDL", "Black")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Font("DDL", "s" v_object.fSize " cWhite", vars.system.font)
	LLKGui.Margin("DDL", (v_object.type = "minimap" ? settings.lootfilter.fWidth//2 : 0), (v_object.type = "minimap" ? settings.lootfilter.fWidth//2 : 0))

	If !v_object.list.Count()
		Return
	Else If (v_object.list.Count() = 1)
		v_object.list.InsertAt(1, "")

	LLK_PanelDimensions(v_object.list, v_object.fSize, &wList, &hList), controls := V1Map(), HWNDs := V1Array(), wList := Max(wList, coord_array.3), hList := Max(hList, coord_array.4)
	For index, val in v_object.list
	{
		If (v_type = "minimap")
		{
			If !vars.pics.lootfilter[val]
				vars.pics.lootfilter[val] := LLK_ImageCache("img\GUI\lootfilter\" val ".png",, settings.lootfilter.fHeight2 - 2)
			hwnd := LLKGui.Add("DDL", "Pic", (A_Index = 1 ? "Section" : "ys") "  BackgroundTrans", "HBitmap:*" vars.pics.lootfilter[val])
		}
		Else hwnd := LLKGui.Add("DDL", "Text", "Section" (A_Index != 1 ? " xs" : " x0 y-1") " w" wList " h" hList " 0x200  BackgroundTrans" (val = v_object.current ? " cLime" : "") . (align ? " " align : ""), (!align ? " " : "") . val . (align = "right" ? " " : ""))
		controls[hwnd] := val, HWNDs.Push(hwnd)
	}

	LLKGui.Show("DDL", "NA x10000 y10000 AutoSize")
	LLKGui.Add("DDL", "Pic", "x0 y0", "HBitmap:" Gui_BackgroundPanel(hwnd_ddl, settings.general.slop, settings.general.radius,, settings.general.cButtons))
	EUI_Status(WinRedraw, "ahk_id " hwnd_ddl)
	Sleep(50)
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " hwnd_ddl)

	xPos := (v_type = "minimap" ? coord_array.1 + coord_array.3//2 - w//2 : coord_array.1), yPos := coord_array.2, Gui_CheckBounds(&xPos, &yPos, w, h)
	LLKGui.Show("DDL", "x" xPos " y" yPos)
	ErrorLevel := !WinWaitActive("ahk_id " hwnd_ddl)

	If (safe := vars.general.safe_mode)
	{
		MouseGetPos(&xPos, &yPos, &win_hover, &control_hover, 2)
		wMouse := Blank(win_hover) ? 0 : win_hover, cMouse := Blank(control_hover) ? 0 : control_hover
	}
	While Blank(input) && ((safe ? wMouse : vars.general.wMouse) = hwnd_ddl) && WinActive("ahk_id " hwnd_ddl)
	{
		If safe
		{
			MouseGetPos(&xPos, &yPos, &win_hover, &control_hover, 2)
			wMouse := Blank(win_hover) ? 0 : win_hover, cMouse := Blank(control_hover) ? 0 : control_hover
		}
		ErrorLevel := !KeyWait("LButton", "D T0.25")
		If (safe ? cMouse : vars.general.cMouse) && !ErrorLevel
			input := controls[safe ? cMouse : vars.general.cMouse]
	}
	If !Blank(input) && (v_object.cHWND)
	{
		LLKGui.Control("Text", v_object.cHWND, (!prev_align ? " " : "") . input . (prev_align = "right" ? " " : ""))
		LLKGui.Control("movedraw", v_object.cHWND)
	}
	If altsubmit
		input := V1Array(input, LLK_HasVal(HWNDs, (safe ? cMouse : vars.general.cMouse)))
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy("DDL")
	Return input
}

Gui_Dummy(hwnd) ;used for A_Gui checks: "If (A_Gui = hwnd)" doesn't work reliably if the hwnd is blank, so this function returns -1 instead
{
	If Blank(hwnd)
		Return -1
	Else Return hwnd
}

Gui_HelpToolTip(HWND_key)
{
	global vars, settings
	static toggle := 0

	xControl := y := wControl := h := x := donation := xWin := yWin := ""
	wWin := hWin := lootfilter := database := profile := ini := name := character := ""
	profile_name := Parse := index_mod := alignment := v_mod := v_string := sizes := font := ""
	color := settings_selection := width := height := ""
	If vars.general.drag
		Return

	EUI_Position(WinGetPos, &xControl, &y, &wControl, &h, "ahk_id " vars.hwnd.help_tooltips[HWND_key])
	If Blank(y) || Blank(h)
	{
		MouseGetPos(&x, &y)
		h := settings.general.fHeight
	}
	HWND_key := V1StrReplace(HWND_key, "|"), check := V1SubStr(HWND_key, 1, V1InStr(HWND_key, "_") - 1), control := V1SubStr(HWND_key, V1InStr(HWND_key, "_") + 1)
	If (check = "donation")
		check := "settings", donation := 1
	HWND_checks := V1Map("cheatsheet", 0, "cheatsheets", "cheatsheet_menu", "maptracker", "maptracker_logs", "maptrackernotes", "maptrackernotes_edit", "notepad", 0, "leveltracker", "leveltracker_screencap", "leveltrackereditor", "leveltracker_editor", "leveltrackerschematics", "skilltree_schematics", "actdecoder", 0, "lootfilter", 0, "snip", 0, "lab", 0, "searchstrings", "searchstrings_menu", "statlas", 0, "updater", "update_notification", "geartracker", 0, "seed-explorer", "legion", "radial", 0, "recombination", 0, "sanctum", 0, "sanctumrelics", "sanctum_relics", "anoints", 0, "exchange", 0, "alarm", 0, "leveltrackergems", "leveltracker_gempickups", "leveltrackergemcutting", "leveltracker_gemcutting", "async", 0, "asynclogs", "async_logs")

	If (check = "alarm") && V1InStr(HWND_key, "set ")
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.alarm.alarm_set.main)
	Else If (check != "settings")
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd[(HWND_checks[check] = 0) ? check : HWND_checks[check]][(check = "leveltrackerschematics") ? "info" : "main"])

	If !IsSet(xWin) || !IsNumber(xWin)
		xWin := 0
	If !IsSet(yWin) || !IsNumber(yWin)
		yWin := 0
	If !IsSet(wWin) || !IsNumber(wWin)
		wWin := 0
	If !IsSet(hWin) || !IsNumber(hWin)
		hWin := 0

	If (check = "lab" && V1InStr(control, "square"))
		vars.help.lab[control] := V1Array(vars.lab.compass.rooms[V1StrReplace(control, "square")].name), vars.help.lab[control].1 .= (vars.help.lab[control].1 = vars.lab.room.2) ? " (" Lang_Trans("lab_movemarker") ")" : ""

	If (check = "lootfilter") && V1RegExMatch(control, "i)^dummy|tier\s")
		lootfilter := settings.lootfilter.profile, database := (!IsObject(vars.help.lootfilter.rollback) ? vars.help2 : vars.help)
	Else database := (donation ? vars.settings.donations : (!IsObject(vars.help[check][control]) ? vars.help2 : vars.help))

	tooltip_width := (check = "settings") ? 34*settings.general.fWidth : wWin * (check = "cheatsheets" && vars.cheatsheet_menu.type = "advanced" ? 0.5 : V1InStr("leveltrackereditor, sanctum", check) ? 0.75 : 1)
	tooltip_width := (check = "actdecoder") ? 600 * Max(settings.actdecoder.sLayouts, 1) : (V1RegExMatch(check, "i)anoints|gemcutting") ? settings.general.fWidth * 50 : tooltip_width)
	tooltip_width := (check = "cheatsheet" ? settings.general.fWidth * 40 : tooltip_width)

	If (check = "exchange")
		tooltip_width := vars.exchange.wTooltip, xWin := xWin + wWin/2 - tooltip_width/2 - 1, yWin := y + h * (V1InStr(control, "edit field") ? 3 : 1)
	Else If (check = "alarm" || check = "leveltrackerschematics")
		tooltip_width := vars.monitor.h * 0.4, xWin := xWin + wWin/2 - tooltip_width/2
	Else If (check = "radial")
		tooltip_width := wWin * 2
	Else If (check = "lootfilter")
		tooltip_width := wWin/2
	Else If (check = "leveltrackergems")
		tooltip_width := settings.general.fWidth * 25

	If !tooltip_width
		Return

	toggle := !toggle, v_GUI_name := "help_tooltip" toggle, fHeight := settings.general.fHeight
	v_tooltip := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x20 +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, fHeight//2, fHeight//3)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.help_tooltips.main, vars.hwnd.help_tooltips.main := v_tooltip, vars.general.active_tooltip := vars.general.cMouse

	target_array := (donation ? database[control].2.Clone() : database[check][control].Clone())

	If (control = "leveltracker profile select")
	{
		profile := LLK_HasVal(vars.hwnd.settings, vars.general.cMouse), profile := V1SubStr(profile, 8, 1)
		profile := (IsNumber(profile) ? profile : ""), ini := IniBatchRead("ini" vars.poe_version "\leveling guide" profile ".ini", "info")
		If (name := ini.info.name) || (character := ini.info.character)
			target_array.InsertAt(1, Trim(ini.info.character ":`n" name, "`n:") "(/underline)(/bold)")
	}
	Else If (control = "iteminfo profiles")
	{
		profile := LLK_HasVal(vars.hwnd.help_tooltips, vars.general.cMouse), profile := V1SubStr(profile, V1InStr(profile, "|")), profile := (V1InStr(profile, "|") ? StrLen(profile) : 0)
		If !Blank(profile_name := settings.iteminfo["profile_name" profile])
			target_array.InsertAt(1, Lang_Trans("global_name") " " profile_name "(/bold)(/underline)")
	}

	If V1InStr(control, "updater changelog")
	{
		For index0, val in vars.updater.changelog
		{
			If !V1InStr(control, val.1.1)
				Continue
			For index, text in val
				If (index > 1)
				{
					If (index != 2)
						LLKGui.Add(v_GUI_name, "Text", "xs w" tooltip_width " h2 Border BackgroundTrans")
					LLKGui.Add(v_GUI_name, "Text", "Section " (index = 2 ? "x" fHeight//2 " y" fHeight//3 : "xs") " w" tooltip_width (V1InStr(text, "(/highlight)") ? " cFFFF00" : "") " BackgroundTrans", V1StrReplace(V1StrReplace(text, "&", "&&"), "(/highlight)"))
				}
		}
	}
	Else If lootfilter
	{
		Loop Parse control
			If IsNumber(A_LoopField) || (A_LoopField = "-")
				index_mod .= A_LoopField

		If V1InStr(control, "tier ")
			text := V1Array(V1Array((StrLen(V1SubStr(control, 6)) = 1 ? V1SubStr(control, 6) "-tier" : V1SubStr(control, 6))), V1Array(Lang_Trans("lootfilter_tierbrowse"))), alignment := " Center"
		Else
		{
			If (index_mod = 0)
				text := V1Array(V1Array(Lang_Trans("lootfilter_fullrollback")))
			Else
			{
				v_mod := (!V1InStr(control, "pending") ? vars.lootfilter.modifications["profile" lootfilter][index_mod] : vars.lootfilter.modifications_pending[index_mod])
				If !IsObject(v_mod) || (index_mod < 0) && vars.lootfilter.modifications_pending[index_mod]
					v_mod := vars.lootfilter.modifications_pending[index_mod]
				If v_mod.type
					text := V1Array(V1Array(LLK_StringCase(Lang_Trans("global_type") " " v_mod.type (v_mod.tier ? "`n" Lang_Trans("global_tier") . Lang_Trans("global_colon") . (v_mod.source.tier ? " " v_mod.source.tier " –>" : "") " " v_mod.tier : ""))))
				Else text := V1Array()
			}
			For key, val in v_mod.modifications
				If !IsNumber(key)
					key := LLK_StringCase(key), val := LLK_StringCase(val), text.Push(V1Array(LLK_StringCase(key ": " (IsObject(val) ? (v_string := LLK_ArrayDump(val, " ", "x")) : val)), (V1InStr(key, "color") ? RGB_Convert(v_string) : "")))
			If v_mod.warning
				text.Push(V1Array("warning: " v_mod.warning, "FF8000"))
			For index, v_array in text
				If V1InStr(v_array.1, "playalertsound")
				{
					parse := V1SubStr(v_array.1, V1InStr(v_array.1, ":") + 2), parse := V1Split(parse, " ")
					If (parse.Count() = 1 || parse.Count() = 2) && IsNumber(parse.1)
						text[index].1 := V1StrReplace(text[index].1, parse.1, LLK_HasVal(settings.lootfilter.sound_tags, parse.1),, 1)
				}
				Else If V1InStr(v_array.1, "minimapicon")
				{
					parse := V1SubStr(v_array.1, V1InStr(v_array.1, ":") + 2), parse := V1Split(parse, " "), sizes := V1Array("medium", "small"), sizes.0 := "large"
					If IsNumber(parse.1)
						text[index].1 := V1StrReplace(text[index].1, parse.1, Lang_Trans("global_" sizes[parse.1]),, 1)
				}

			If (index_mod >= 0)
				For index, val in database.lootfilter.rollback
					If !(index_mod = 0 && index = 1)
						text.Push(V1Array(val))

			If V1InStr(control, "pending")
				text.InsertAt(1, V1Array(Lang_Trans("lootfilter_pending"), "Yellow"))
			If V1RegExMatch(v_mod.action, "i)global\s|economy")
			{
				text.InsertAt(1, V1Array(Lang_Trans("lootfilter_globalsetting") . (V1InStr(v_mod.action, "economy") ? Lang_Trans("global_colon") " " Lang_Trans("lootfilter_economy") : ""), "Aqua"))
				For index, val in database.lootfilter["global setting info"]
					If !(index_mod = 0 && index = 1)
						text.Push(V1Array(val))
			}
			If V1RegExMatch(v_mod.action, "i)global\s|economy") && IsObject(vars.lootfilter.modifications_pending[index_mod])
				text.InsertAt(1, V1Array(Lang_Trans("lootfilter_pending"), "Yellow"))
		}
		For index, val in text
		{
			If (index != 1)
				LLKGui.Add(v_GUI_name, "Text", "xs w" tooltip_width " h2 Border BackgroundTrans")
			LLKGui.Add(v_GUI_name, "Text", "Section " (index = 1 ? "x" fHeight//2 " y" fHeight//3 : "xs") " w" tooltip_width . (val.2 ? " c" val.2 : "") . alignment " BackgroundTrans", val.1)
		}
	}
	Else For index, text in target_array
	{
		If IsObject(text)
			text := (vars.poe_version ? text.2 : text.1)
		If !text
			Continue
		font := V1InStr(text, "(/bold)") ? "bold" : "", font .= V1InStr(text, "(/underline)") ? (font ? " " : "") "underline" : "", font := !font ? "norm" : font, text := V1StrReplace(text, "&", "&&")
		color := (V1InStr(text, "(/highlight)") ? "FFFF00" : "White")
		For index0, remove in V1Array("underline", "bold", "highlight")
			text := V1StrReplace(text, "(/" remove ")")
		LLKGui.Font(v_GUI_name, font)
		settings_selection := (check = "settings" && V1RegExMatch(control, "i)^selection\s") ? 1 : 0)
		If (A_Index != 1)
			LLKGui.Add(v_GUI_name, "Text", "xs w" tooltip_width - 2*(fHeight//2) " h2 Border BackgroundTrans")
		LLKGui.Add(v_GUI_name, "Text", "Section " (A_Index = 1 ? "x" fHeight//2 " y" fHeight//3 : "xs") . (V1InStr(control, "recentchanges") ? "" : " Center ") . (settings_selection ? "" : " w" tooltip_width - 2*(fHeight//2)) . (vars.lab.room.2 && V1InStr(text, vars.lab.room.2) ? " cLime" : " c" color) " BackgroundTrans", LLK_StringCase(text))
	}

	LLKGui.Show(v_GUI_name, "NA AutoSize x10000 y10000")

	LLKGui.Add(v_GUI_name, "Pic", "x0 y0", "HBitmap:" Gui_BackgroundPanel(v_tooltip, settings.general.slop, settings.general.radius))
	EUI_Status(WinRedraw, "ahk_id " v_tooltip)
	Sleep(50)

	EUI_Position(WinGetPos, , , &width, &height, "ahk_id " v_tooltip)
	xPos := (check = "settings") ? vars.settings.x + vars.settings.wSelection - 1 : xWin + (check = "leveltrackereditor" ? (wWin - 2)//8 : 0)
	yPos := V1InStr(control, "updater changelog") && (height > vars.monitor.h - (y + h)) ? y - height - 1 : (y + h + height + 1 > vars.monitor.y + vars.monitor.h) ? y - height : y + h

	If (check = "lootfilter")
		xPos := xWin - width, yPos := y
	Else If (check = "leveltrackergems")
		xPos := xControl, yPos := y + h
	Else If (check = "statlas")
		yPos := yWin + hWin
	Else If (check = "exchange")
		yPos := yWin
	Else If (check = "alarm")
		yPos := yWin - height + 1
	Else If (check = "leveltrackerschematics")
		xPos := vars.client.x + vars.client.w/2 - tooltip_width/2
	Else If (check = "leveltrackergemcutting")
		xPos := (control = "general" ? xControl : xControl + wControl), yPos := (control = "general" ? y + h : y)
	Else If (check = "radial")
		xPos := xWin + wWin/2 - tooltip_width/2
	Else If (check = "actdecoder")
		xPos := (vars.general.xMouse + tooltip_width >= vars.monitor.x + vars.monitor.w ? vars.monitor.x + vars.monitor.w - tooltip_width : vars.general.xMouse)
	Else If settings_selection
		xPos := xControl, yPos := y + h - 1
	Else If (check = "settings")
		xPos := (vars.settings.x + vars.settings.w + width >= vars.monitor.x + vars.monitor.w ? vars.settings.x - width : vars.settings.x + vars.settings.w) , yPos := (V1RegExMatch(control, "i)updater.changelog|recentchanges") ? vars.settings.y : Max(vars.settings.y, y + h//2 - height//2))

	If (check = "alarm" && yPos < vars.monitor.y)
		yPos := yWin + hWin - 1

	If !V1RegExMatch(check, "i)leveltrackereditor|leveltrackergems")
		Gui_CheckBounds(&xPos, &yPos, width, height)
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" . (V1InStr("notepad, lab, leveltracker, snip, searchstrings, maptracker", check) ? yWin - (V1InStr("maptracker", check) ? height - 1 : 0) : yPos))
	LLK_Overlay(v_tooltip, (width < 10) ? "hide" : "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Gui_HWND(name)
{
	global vars

	For index, v_object in vars.GUI
		If (v_object.name = name)
			Return v_object.hwnd
}

Gui_Label(v_GUI_name, options, text := " ", v_tooltip := "", global_hwnd := "", corners := "[]", radius := "", border := "[]", color := "", enabled := "")
{
	global vars, settings

	no_border := hwnd_back := hwnd_toggle := tColor := hwnd_pic := split := ""
	cButtons := settings.general.cButtons, cButtons2 := settings.general.cButtons2
	If !border
		no_border := 1

	If (corners = 1)
		corners := V1Array(1, 1, 1, 1)

	If IsObject(global_hwnd)
		hwnd_back := global_hwnd.2, hwnd_toggle := global_hwnd.3, global_hwnd := global_hwnd.1

	If Blank(color)
		color := (settings.general.fill ? settings.general.cButtons2 : 0)

	If IsObject(enabled)
		tColor := enabled.2, enabled := enabled.1

	hwnd_text := LLKGui.Add(v_GUI_name, "Text", options " BackgroundTrans " (Blank(enabled) ? "" : " c" (enabled ? vars.settings.cEnabled : (Blank(tColor) ? settings.general.cDisabled : tColor))), text)
	If !(no_border && !color)
		hwnd_pic := LLKGui.Add(v_GUI_name, "Pic", (V1RegExMatch(options, "i)(^|\s)hidden($|\s)") ? "Hidden " : "") "xp yp BackgroundTrans ", "HBitmap:" Gui_BackgroundPanel(hwnd_text, (IsObject(corners) ? corners : 0), radius, border, color))

	If hwnd_toggle
		hwnd_toggle := LLKGui.Add(v_GUI_name, "Pic", "xp yp ", "HBitmap:" Gui_BackgroundPanel(V1Array(hwnd_pic), corners, radius,, color))

	If v_tooltip
		vars.hwnd.help_tooltips[v_tooltip] := hwnd_text

	v_object := vars
	For index, val in (split := V1Split(global_hwnd, ".", " `t`n`r"))
	{
		If (index = split.Count())
		{
			v_object[val] := hwnd_text
			If hwnd_back
				v_object[val . hwnd_back] := hwnd_pic
		}
		Else If !IsObject(v_object[val])
			v_object[val] := V1Map()
		v_object := v_object[val]
	}
	Return V1Map("text", hwnd_text, "back", hwnd_pic, "toggle", hwnd_toggle)
}

Gui_MenuWidget(cHWND := "", mode := "", v_hotkey := 1)
{
	global vars, settings

	selection := added := ErrorLevel := ""
	If !IsObject(mode)
	{
		selection := V1Map(5, "settings"), added := 1
		For index, feature in V1Array("leveltracker", "maptracker", "notepad", "lootfilter", "anoints")
			If !settings.general.dev && (feature = "anoints" && !vars.client.stream)
				Continue
			Else If settings.features[feature] || settings.qol[feature]
				selection[vars.radial.order[added]] := feature, added += 1

		vars.radial.active := "menu", Gui_RadialMenu(selection)
		If !Blank(settings.hotkeys.menuwidget)
		{
			ErrorLevel := !KeyWait(settings.hotkeys.menuwidget)
			ErrorLevel := !KeyWait(Hotkeys_Convert(settings.hotkeys.menuwidget))
		}
		Return
	}

	longpress := mode.longpress
	Switch mode.check
	{
		Default:
			LLK_ToolTip("no action")

		Case "anoints":
			If !longpress
				Anoints()
			Else Switch Gui_RadialMenu(V1Map(2, "settings", 5, "anoints"), "LButton")
			{
				Case "anoints":
					Anoints()
				Case "settings":
					Settings_menu("anoints")
			}

		Case "leveltracker":
			If !longpress
			{
				If (v_hotkey = 1)
					Leveltracker(cHWND, v_hotkey)
				Else If (v_hotkey = 2) && settings.leveltracker.geartracker
					Geartracker("toggle")
			}
			Else Switch Gui_RadialMenu(V1Map(2, "settings", 4, "close", 5, "leveltracker", 6, (settings.leveltracker.geartracker ? "geartracker" : "")), "LButton")
			{
				Case "close":
					Leveltracker_Toggle("destroy"), vars.hwnd.leveltracker := ""
				Case "geartracker":
					Geartracker("toggle")
				Case "leveltracker":
					Leveltracker(vars.general.cMouse, 1)
				Case "settings":
					Settings_menu("leveling tracker")
			}

		Case "lootfilter":
			If !longpress
				Lootfilter_Editor(Blank(vars.lootfilter.search[vars.lootfilter.search.0]) ? "" : "home")
			Else Switch Gui_RadialMenu(V1Map(2, "settings", 5, "lootfilter"), "LButton")
			{
				Case "settings":
					Settings_menu("filterspoon")
				Case "lootfilter":
					Lootfilter_Editor()
			}

		Case "maptracker":
			If !longpress
				Maptracker("", v_hotkey)
			Else Switch Gui_RadialMenu(V1Map(2, "settings", 5, "maptracker", 6, (vars.maptracker.pause ? "resume" : "pause")), "LButton")
			{
				Case "pause":
					Maptracker("", 2)
				Case "resume":
					Maptracker("", 2)
				Case "settings":
					Settings_menu("mapping tracker")
				Case "maptracker":
					Maptracker("", 1)
			}

		Case "notepad":
			If !longpress
				Notepad(v_hotkey = 1 ? "open" : "quick")
			Else Switch Gui_RadialMenu(V1Map(2, "settings", 4, "close", 5, "notepad", 6, "quick-note"), "LButton")
			{
				Case "close":
					For key, hwnd in vars.hwnd.notepad_widgets
						LLK_Overlay(hwnd, "destroy")
					vars.hwnd.notepad_widgets := V1Map(), vars.notepad_widgets := V1Map()
				Case "notepad":
					Notepad("open")
				Case "quick-note":
					Notepad("quick")
				Case "settings":
					Settings_menu("minor qol tools")
			}

		Case "settings":
			If !longpress
			{
				If WinExist("ahk_id " vars.hwnd.settings.main)
					Settings_menuClose()
				Else Settings_menu()
			}
			Else Switch Gui_RadialMenu(V1Map(2, "restart", 5, "settings", 8, "close"), "LButton")
			{
				Case "close":
					ExitApp()
				Case "restart":
					LLK_Restart()
				Case "settings":
					Settings_menu()
			}
	}
}

Gui_MsgBox(usecase, title := "exile ui", text := "[]", coords := "[]", choices := "[]", align := "Left")
{
	global vars, settings

	nodrag := check := control := xWin := yWin := width := height := xMouse := ""
	yMouse := x := y := ErrorLevel := color := wButtons := hButtons := yPos := ""
	If !IsObject(vars.settings)
		Settings_menu("init")
	If (coords = "nodrag")
		nodrag := 1, coords := ""

	If (check := LLK_HasVal(vars.MsgBox, usecase,,,, 1))
	{
		control := LLK_HasVal(vars.MsgBox[check].hwnd, usecase), usecase := check
		If (control = "title")
		{
			EUI_Position(WinGetPos, &xWin, &yWin, &width, &height, "ahk_id " vars.MsgBox[usecase].hwnd.main)
			MouseGetPos(&xMouse, &yMouse)
			While GetKeyState("LButton", "P")
			{
				LLK_Drag(width, height, &x, &y, 1, vars.MsgBox[check].name,, xMouse - xWin, yMouse - yWin)
				Sleep(15)
			}
			vars.general.drag := 0
			Return
		}
		Else ErrorLevel := !KeyWait("LButton")

		vars.MsgBox[usecase].choice := control
		LLK_Overlay(vars.MsgBox[usecase].hwnd.main, "destroy")
		Return
	}

	If !IsObject(text)
		text := V1Array(text)
	If !IsObject(vars.MsgBox)
		vars.MsgBox := V1Map()

	v_GUI := "MsgBox_" LLK_StringReplace(usecase, V1Array(V1Array(" ", "_"), V1Array("-", "_"))), fHeight := settings.general.fHeight
	hwnd_msgbox := LLKGui.New(v_GUI, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow  +E0x02000000 +E0x00080000")
	LLKGui.Color(v_GUI, "Black")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI, fHeight//2, fHeight//3)
	LLKGui.Font(v_GUI, "Bold s" settings.general.fSize " cWhite", vars.system.font)
	vars.MsgBox[usecase] := V1Map("hwnd", V1Map("main", hwnd_msgbox), "name", v_GUI), dimensions := V1Array(), wUnits := 48

	If V1RegExMatch(title, "i)^\(color:.*\)")
		color := V1SubStr(title, V1InStr(title, ":") + 1), color := V1SubStr(color, 1, V1InStr(color, ")") - 1), title := V1SubStr(title, V1InStr(title, ")") + 1)
	hwnd := LLKGui.Add(v_GUI, "Text", "Section x" fHeight//2 " y" fHeight//3 " w" wUnits*settings.general.fWidth " Center BackgroundTrans " (nodrag ? "" : " gGui_MsgBox") . (color ? " c" color : ""), LLK_StringCase(title))
	vars.MsgBox[usecase].hwnd.title := hwnd
	LLKGui.Font(v_GUI, "norm")

	For index, val in text
	{
		If V1RegExMatch(val, "\(color:.*\)")
			color := V1SubStr(val, V1InStr(val, "(color:") + 7), color := V1SubStr(color, 1, V1InStr(color, ")") - 1), val := V1StrReplace(val, "(color:" color ")"), color .= " "
		Else color := "White "
		LLKGui.Add(v_GUI, "Text", "Section xs y+" (index = 1 ? settings.general.fHeight : V1Round(0.4*settings.general.fHeight)) " w" wUnits*settings.general.fWidth " BackgroundTrans c" color . align, (nodrag ? val : LLK_StringCase(val)))
	}

	If !choices.Count()
		choices := V1Array("ok")
	For index, val in choices
		check := Lang_Trans("global_" val), dimensions.Push(check ? check : val)
	LLK_PanelDimensions(dimensions, settings.general.fSize, &wButtons, &hButtons)

	For index, val in choices
		Gui_Label(v_GUI, (index = 1 ? "Section xs x" fHeight//2 + (wUnits/2)*settings.general.fWidth - (choices.Count() = 1 ? wButtons/2 : wButtons + settings.general.fWidth//2) " y+" settings.general.fHeight//2 : "ys x+" settings.general.fWidth) " w" wButtons " Center gGUI_MsgBox", ((check := Lang_Trans("global_" val)) ? check : val),, "MsgBox." usecase ".hwnd." val, settings.general.slop, settings.general.radius,, settings.general.cButtons)

	LLKGui.Add(v_GUI, "Text", "xs y+1 w10 h" settings.general.fHeight//2 " BackgroundTrans")
	LLKGui.Show(v_GUI, "NA x10000 y10000 AutoSize")
	LLKGui.Add(v_GUI, "Pic", "x0 y0", "HBitmap:" Gui_BackgroundPanel(hwnd_msgbox, settings.general.slop, 2*settings.general.radius))
	EUI_Status(WinRedraw, "ahk_id " hwnd_msgbox)
	Sleep(50)
	EUI_Position(WinGetPos, , , &Width, &Height, "ahk_id " hwnd_msgbox)

	xPos := (Blank(coords.1) ? vars.monitor.x + vars.monitor.w//2 - width/2 : coords.1), yPos := (Blank(coords.2) ? vars.monitor.y + vars.monitor.h//2 - height/2 : coords.2)
	LLKGui.Show(v_GUI, "x" (Blank(xPos) ? "Center" : xPos) " y" (Blank(yPos) ? "Center" : yPos))
	LLK_Overlay(hwnd_msgbox, "show", 0, v_GUI)

	While Blank(vars.MsgBox[usecase].choice)
		Sleep(200)
	Return V1RegExMatch(vars.MsgBox[usecase].choice, "i)yes|ok")
}

Gui_Name(GuiHWND)
{
	global vars

	For index, val in vars.GUI
		If !Blank(LLK_HasVal(val, GuiHWND))
			Return val.name
}

Gui_RadialMenu(selection := "", longpress := 0)
{
	global vars, settings
	static toggle := 0

	active := height := v_GUI := animations := margin := index := val := v_click := ""
	img := v_file := style := hwnd := hwnd0 := entry := check0 := handle := ""
	xPos := yPos := xWin := yWin := wWin := hWin := count := outer := ""
	ErrorLevel := ""
	active := (vars.radial.active = "menu" ? "menu" : "macros"), height := 4 * settings[(active = "menu" ? "general" : "macros")].wMenu, toggle := !toggle, v_GUI := "radial_menu" toggle
	vars.radial.click_select := (longpress ? vars.radial.click_select : ""), vars.radial.wait := 1, animations := settings.general.animations

	radial_menu := LLKGui.New(v_GUI, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow  +E0x02000000 +E0x00080000")
	LLKGui.Color(v_GUI, "Purple")
	EUI_Status(WinSetTransColor, "Purple" (animations.enable && !longpress ? " " animations.trans : ""))
	LLKGui.Margin(v_GUI, (margin := V1Round(height/6)), margin)
	LLKGui.Font(v_GUI, "s" settings[(active = "menu" ? "general" : "macros")].sMenu " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.radial.main, vars.hwnd.radial := V1Map("main", radial_menu, "indexed", V1Map()), positions := V1Array(), poe2 := V1Map("anoints", 1, "lootfilter", 1)

	Loop 9
	{
		index := A_Index, val := selection[index]
		If val && !IsNumber(val)
		{
			v_click := vars.radial.click_select
			If (val = "settings") && (v_click && (v_click != "settings") || V1InStr("fasttravel, custommacros", vars.radial.active))
				img := "settings_bg"
			Else img := (val = "close" && v_click = "notepad" ? "notepad_close" : (val = "close" && v_click = "leveltracker" ? "leveltracker_close" : val))
			v_file := (val = "leveltracker" && !(vars.hwnd.leveltracker.main || vars.leveltracker.toggle)) ? "0" : (poe2[val] ? vars.poe_version : "")
			v_file := (val = "maptracker" && vars.maptracker.pause) ? 0 : v_file
			If !vars.pics.radial[active][img . v_file]
				vars.pics.radial[active][img . v_file] := LLK_ImageCache("img\GUI\radial menu\" img . v_file ".png", height)
			If V1RegExMatch(val, "i)(leveltracker|maptracker)$")
				If !vars.pics.radial[active][img . (v_file = "0" ? "" : "0")]
					vars.pics.radial[active][img . (v_file = "0" ? "" : "0")] := LLK_ImageCache("img\GUI\radial menu\" img . (v_file = "0" ? "" : "0") ".png", height)
		}

		style := (V1InStr("147", index) ? "Section" : "") . (V1InStr("47", index) ? " xs" : (index = 1 ? "" : " ys"))
		If !val
			hwnd := LLKGui.Add(v_GUI, "Progress", style " w" height + 2 " h" height + 2 " Disabled BackgroundTrans Hidden Border ")
		Else If (val != "settings" && vars.radial.active = "custommacros")
		{
			If !vars.pics.radial[active].square_black
				vars.pics.radial[active].square_black := LLK_ImageCache("img\GUI\square_black.png", height)
			hwnd0 := LLKGui.Add(v_GUI, "Text", style " w" height + 2 " h" height + 2 " Center 0x200 BackgroundTrans ", settings.macros["label_" val])
			hwnd := LLKGui.Add(v_GUI, "Pic", "xp yp Border ", "HBitmap:*" vars.pics.radial[active].square_black)
		}
		Else
		{
			hwnd := LLKGui.Add(v_GUI, "Pic", style " Border BackgroundTrans ", "HBitmap:*" vars.pics.radial[active][img . v_file])
			If (vars.radial.active = "fasttravel") || (vars.radial.active = "menu" && val = "settings") && (!vars.radial.click_select || vars.radial.click_select = "settings")
				hwnd := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp  Border BackgroundBlack c" (vars.radial.active = "menu" && vars.update.1 ? (vars.update.1 > 0 ? "Lime" : "Red") : "Black"), 100)
		}

		If val
		{
			vars.hwnd.radial[val] := vars.hwnd.radial.indexed[index] := hwnd
			If (vars.radial.active = "custommacros")
				vars.hwnd.radial.indexed[index "_text"] := hwnd0
			entry := (!Blank(check0 := vars.radial.click_select) ? check0 " " val : val)

			If check0 && (check0 != "settings") && (val = "settings")
				vars.hwnd.help_tooltips["radial_settings sub-menu" handle] := hwnd, handle .= "|"
			Else If vars.help.radial[entry].Count() || vars.help2.radial[entry].Count()
				vars.hwnd.help_tooltips["radial_" entry] := hwnd
		}
		Else vars.hwnd.radial.indexed[index] := hwnd
		EUI_Position(ControlGetPos, &xPos, &yPos, , , hwnd)
		positions[index] := V1Array(xPos, yPos)
	}

	If longpress && animations.enable
		Loop 9
		{
			EUI_Status(ControlMove, positions[5].1 + (positions[A_Index].1 - positions.5.1) / 2, positions.5.2 + (positions[A_Index].2 - positions.5.2) / 2, , , vars.hwnd.radial.indexed[A_Index])
			If (vars.radial.active = "custommacros")
				LLKGui.Control("+Hidden", vars.hwnd.radial.indexed[A_Index "_text"])
		}

	If !longpress
		xPos := vars.general.xMouse - 2 * margin - 1.5 * height, yPos := vars.general.yMouse - 2 * margin - 1.5 * height
	Else xPos := vars.radial.selection.x - 2 * margin - height, yPos := vars.radial.selection.y - 2 * margin - height

	Gui_CheckBounds(&xPos, &yPos, 4 * margin + 3 * height, 4 * margin + 3 * height)
	LLKGui.Show(v_GUI, "NA x" xPos " y" yPos)
	LLK_Overlay(radial_menu, "show",, v_GUI), LLK_Overlay(hwnd_old, "destroy")
	EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " radial_menu)
	vars.radial.window := V1Map("x1", xWin, "y1", yWin, "x2", xWin + wWin, "y2", yWin + hWin)

	If !longpress && animations.enable
		Gui_Animate("open", radial_menu)

	SetControlDelay(0)
	If longpress && animations.enable
	{
		Loop (count := positions.5.1 - positions.4.1)
		{
			outer := A_Index
			If (A_Index < count * 0.75) || Mod(A_Index, 3)
				Continue
			Loop 9
				If (A_Index != 5) && vars.hwnd.radial.indexed[A_Index]
				{
					xPos := positions.5.1 + (V1InStr("147", A_Index) ? -outer : (V1InStr("369", A_Index) ? outer : 0))
					yPos := positions.5.2 + (V1InStr("123", A_Index) ? -outer : (V1InStr("789", A_Index) ? outer : 0))
					EUI_Status(ControlMove, xPos, yPos, , , vars.hwnd.radial.indexed[A_Index])
				}
			Sleep(15)
		}
		If (vars.radial.active = "custommacros")
			Loop 9
				LLKGui.Control("-Hidden", vars.hwnd.radial.indexed[A_Index "_text"])
	}
	vars.radial.wait := 0

	If longpress
	{
		ErrorLevel := !KeyWait(longpress)
		val := LLK_HasVal(vars.hwnd.radial, vars.general.cMouse), LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
		Return val
	}
	Else vars.radial.hover_select := ""

	If settings.hotkeys.menuwidget
		ErrorLevel := !KeyWait(settings.hotkeys.menuwidget)
}

Gui_RadialMenu2(cHWND := "", v_hotkey := 1)
{
	global vars, settings

	check := xSelection := ySelection := wSelection := hSelection := longpress := ""
	check := LLK_HasVal(vars.hwnd.radial, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), start := A_TickCount
	ErrorLevel := !KeyWait("LButton", "T0.25")
	If ErrorLevel
	{
		EUI_Position(WinGetPos, &xSelection, &ySelection, &wSelection, &hSelection, "ahk_id " cHWND)
		longpress := 1, vars.radial.click_select := check, vars.radial.selection := V1Map("x", xSelection - 2, "y", ySelection - 2)
	}

	If !longpress
		LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""

	If !Blank(check)
		If (vars.radial.active = "menu")
			Gui_MenuWidget(cHWND, V1Map("longpress", longpress, "check", check), v_hotkey)
		Else If (vars.radial.active = "fasttravel")
			Macro_FastTravel(cHWND, V1Map("longpress", longpress, "check", check), v_hotkey)
		Else Macro_CustomMacros(cHWND, V1Map("longpress", longpress, "check", check), v_hotkey)

	If longpress
		LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
}

Gui_Slider(hwnd_label, array_mincurrentmax, interval, v_format := "", increment := 1)
{
	global vars, settings

	ErrorLevel := x := y := x1 := y1 := val := ""
	If hwnd_label && Blank(LLK_ControlGetPos(hwnd_label).x) || Blank(array_mincurrentmax.1) || Blank(array_mincurrentmax.2) || Blank(array_mincurrentmax.3) || !interval
	{
		LLK_ToolTip((settings.general.dev ? "invalid params" : Lang_Trans("global_error")),,,,, "Red")
		ErrorLevel := !KeyWait("LButton")
		Return
	}

	MouseGetPos(&x, &y)
	v_min := array_mincurrentmax.1, current := array_mincurrentmax.2, v_max := array_mincurrentmax.3
	While GetKeyState("LButton", "P")
	{
		MouseGetPos(&x1, &y1)
		If (Abs(x1 - x) >= Abs(y1 - y))
			val := (x1 >= x ? Min(current + increment * ((x1 - x)//interval), v_max) : Max(current - increment * ((x - x1)//interval), v_min))
		Else val := (y1 <= y ? Min(current + increment * ((y - y1)//interval), v_max) : Max(current - increment * ((y1 - y)//interval), v_min))
		LLKGui.Control("Text", hwnd_label, v_format.1 . val . v_format.2)
		LLKGui.Control("movedraw", hwnd_label)
		Sleep(50)
	}
	Return val
}

LLK_ControlGet(cHWND, v_GUI_name := "", subcommand := "")
{
	If v_GUI_name
		v_GUI_name := v_GUI_name ": "
	parse := LLKGui.Read(v_GUI_name subcommand, cHWND)
	Return parse
}

LLK_ControlGetPos(cHWND, return_val := "")
{
	x := y := width := height := ""
	EUI_Position(ControlGetPos, &x, &y, &width, &height, cHWND)
	Switch return_val
	{
		Case "x":
			Return x
		Case "y":
			Return y
		Case "w":
			Return width
		Case "h":
			Return height
		Default:
			Return V1Map("x", x, "y", y, "w", width, "h", height, "xMax", x + width, "yMax", y + height)
	}
}

LLK_Drag(width, height, &xPos, &yPos, top_left := 0, v_gui_name := "", snap := 0, xOffset := 0, yOffset := 0, ignore_bounds := 0) ; top_left parameter: GUI will be aligned based on top-left corner
{
	global vars, settings

	xMouse := yMouse := xTarget := yTarget := ""
	protect := (vars.pixelsearch.gamescreen.x1 < 8) ? 8 : vars.pixelsearch.gamescreen.x1 + 1, vars.general.drag := 1
	MouseGetPos(&xMouse, &yMouse)

	If top_left
		xPos := xMouse - xOffset, yPos := yMouse - yOffset
	Else xPos := xMouse, yPos := yMouse

	If !v_gui_name
		v_gui_name := A_Gui

	If !v_gui_name
	{
		LLK_ToolTip("missing gui-name",,,,, "red")
		Sleep(1000)
		Return
	}

	If !ignore_bounds
	{
		xPos := (xPos < vars.monitor.x) ? vars.monitor.x : xPos, yPos := (yPos < vars.monitor.y) ? vars.monitor.y : yPos
		If (xPos >= vars.monitor.x + vars.monitor.w)
			xPos := vars.monitor.x + vars.monitor.w - 1
		If (yPos >= vars.monitor.y + vars.monitor.h)
			yPos := vars.monitor.y + vars.monitor.h - 1
	}

	If (xPos >= vars.monitor.x + vars.monitor.w / 2) && !top_left
		xTarget := xPos - width + 1 - xOffset
	Else xTarget := xPos + (!top_left ? xOffset : 0)

	If (yPos >= vars.monitor.y + vars.monitor.h / 2) && !top_left
		yTarget := yPos - height + 1 - yOffset
	Else yTarget := yPos + (!top_left ? yOffset : 0)

	If !ignore_bounds
	{
		If top_left && (xTarget + width > vars.monitor.x + vars.monitor.w)
			xTarget := vars.monitor.x + vars.monitor.w - width, xPos := xTarget
		If top_left && (yTarget + height > vars.monitor.y + vars.monitor.h)
			yTarget := vars.monitor.y + vars.monitor.h - height, yPos := yTarget
	}

	If snap && LLK_IsBetween(xMouse, vars.monitor.x + vars.client.xc * 0.9, vars.monitor.x + vars.client.xc * 1.1)
		xPos := "", xTarget := vars.monitor.x + vars.client.xc - width/2
	Else If snap && LLK_IsBetween(yMouse, vars.monitor.y + vars.client.yc * 0.9, vars.monitor.y + vars.client.yc * 1.1)
		yPos := "", yTarget := vars.monitor.y + vars.client.yc - height/2 + 1
	Else If !ignore_bounds
		xPos -= vars.monitor.x, yPos -= vars.monitor.y

	LLKGui.Show(v_gui_name, (vars.client.stream ? "" : "NA ") "x" xTarget " y" yTarget)
}

LLK_FontDefault()
{
	global vars, settings

	Return LLK_IniRead("data\Resolutions.ini", vars.monitor.h "p", "font", 16)
}

LLK_FontDimensions(size, &font_height_x, &font_width_x)
{
	global vars

	font_check_x := font_check_y := font_check_w := font_check_h := ""
	LLKGui.New("font_size", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border")
	LLKGui.Margin("font_size", 0, 0)
	LLKGui.Color("font_size", "Black")
	LLKGui.Font("font_size", "cWhite s" size, vars.system.font)
	hwnd := LLKGui.Add("font_size", "Text", "Border ", "7")
	LLKGui.GetPos(hwnd, &font_check_x, &font_check_y, &font_check_w, &font_check_h)
	font_height_x := font_check_h
	font_width_x := font_check_w
	LLKGui.Destroy("font_size")
}

LLK_FontSizeGet(height, &font_width) ;returns a font-size that approximates the height passed to the function
{
	global vars

	hwnd := font_height := ""
	check := 0
	LLKGui.New("font_size", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow")
	LLKGui.Margin("font_size", 0, 0)
	LLKGui.Color("font_size", "Black")
	Loop
	{
		LLKGui.Font("font_size", "cWhite s" A_Index, vars.system.font)
		hwnd := LLKGui.Add("font_size", "Text", "Border ", "7")
		EUI_Position(ControlGetPos, , , &font_width, &font_height, hwnd)
		check += (font_height > height) ? 1 : 0
		If check
		{
			LLKGui.Destroy("font_size") ;it would be technically correct to return A_Index - 1 (i.e. the last index where font_height was still lower than height), but there is a lot of leeway with font-heights ;cont
			Return A_Index + 2 ;because every text exclusively uses lower-case letters
		}
	}
}

LLK_ImageCache(v_file, resize := "", use_height := "")
{
	global vars, settings

	pBitmap_resized := ""
	pBitmap := Gdip_CreateBitmapFromFile(v_file), resizeY := 10000
	If IsNumber(use_height)
		resize := 10000, resizeY := use_height
	If IsNumber(resize)
		pBitmap_resized := Gdip_ResizeBitmap(pBitmap, resize, resizeY, 1, 7, 1), Gdip_DisposeBitmap(pBitmap), pBitmap := pBitmap_resized
	pHBM := Gdip_CreateHBITMAPFromBitmap(pBitmap, 0), Gdip_DisposeImage(pBitmap)
	Return pHBM
}

LLK_Overlay(guiHWND, mode := "show", NA := 1, gui_name0 := "")
{
	global vars, settings

	v_gui_name := gui_index := key := check := remove := ""
	If Blank(guiHWND)
		Return

	If !Blank(gui_name0)
		vars.GUI.Push(V1Map("name", gui_name0, "hwnd", guiHWND, "show", 0, "dummy", ""))

	For index, val in vars.GUI
		If !Blank(LLK_HasVal(val, guiHWND))
		{
			v_gui_name := val.name, gui_index := index
			Break
		}

	If !V1InStr("showhide", guiHWND) && (Blank(v_gui_name) || Blank(gui_index))
		Return

	DetectHiddenWindows(true)
	If (guiHWND = "hide")
	{
		For index, val in vars.GUI
		{
			If (val.hwnd = vars.hwnd.settings.main) && settings.features.betrayal && (vars.settings.active = "betrayal-info") || !WinExist("ahk_id " val.hwnd) || V1InStr(vars.hwnd.cheatsheet_menu.main "," vars.hwnd.searchstrings_menu.main "," vars.hwnd.leveltracker_screencap.main "," vars.hwnd.notepad.main "," vars.hwnd.leveltracker_editor.main "," vars.hwnd.leveltracker_gempickups.main, val.hwnd)
				Continue
			LLKGui.Hide(val.name)
		}
	}
	Else If (guiHWND = "show")
	{
		For index, val in vars.GUI
		{
			If !val.show || !WinExist("ahk_id " val.hwnd)
				Continue
			LLKGui.Show(val.name, (NA ? "NA" : ""))
		}
	}
	Else If (mode = "show") || (mode = "hide") && !Blank(gui_name0)
	{
		vars.GUI[gui_index].show := (mode = "hide" ? 0 : 1)
		LLKGui.Show(v_gui_name, (mode = "show" ? (NA ? "NA" : "") : "Hide"))
	}
	Else If (mode = "hide")
	{
		If WinExist("ahk_id " guiHWND)
			LLKGui.Hide(v_gui_name)
		vars.GUI[gui_index].show := 0
	}
	Else If (mode = "destroy")
	{
		If WinExist("ahk_id " guiHWND)
			LLKGui.Destroy(v_gui_name)
		If (key := LLK_HasVal(vars.hwnd, guiHWND))
			vars.hwnd.Delete(key)
	}
	Else If (mode = "check")
	{
		check := (WinExist("ahk_id " guiHWND) ? 1 : 0)
		DetectHiddenWindows(false)
		Return check
	}

	For index, val in vars.GUI ;check for GUIs that have already been destroyed
	{
		If !WinExist("ahk_id " val.hwnd)
			remove := index ";" remove
	}
	Loop Parse remove, "`;"
		If IsNumber(A_LoopField)
			vars.GUI.RemoveAt(A_LoopField)
	DetectHiddenWindows(false)
}

LLK_PanelDimensions(v_array, fSize, &width, &height, align := "left", header_offset := 0, margins := 1, min_width := 0, use_key := 0, font_style := "")
{
	global vars

	v_string := outer := new_string := font := hwnd := w := h := min_string := ""
	LLKGui.New("panel_dimensions", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow")
	LLKGui.Margin("panel_dimensions", 0, 0)
	LLKGui.Color("panel_dimensions", "Black")
	LLKGui.Font("panel_dimensions", "s" fSize + header_offset " cWhite" (font_style ? " " font_style : ""), vars.system.font)
	width := min_width ? 9999 : 0, height := 0, v_string := v_array.1

	If min_width
	{
		v_array := V1Array()
		Loop Max(LLK_InStrCount(v_string, " "), 1)
		{
			outer := A_Index, new_string := ""
			Loop Parse v_string, A_Space
				new_string .= A_LoopField . (outer = A_Index ? "`n" : " ")
			If (V1SubStr(new_string, 0) = "`n")
				new_string := V1SubStr(new_string, 1, -1)
			v_array.Push(new_string)
		}
	}

	For index, val in v_array
	{
		If use_key
			val := index
		font := V1InStr(val, "(/bold)") ? "bold" : "", font .= V1InStr(val, "(/underline)") ? (font ? " " : "") "underline" : "", font := !font ? "norm" : font
		LLKGui.Font("panel_dimensions", (font_style ? font_style : font))
		val := V1StrReplace(V1StrReplace(V1StrReplace(val, "&&", "&"), "(/bold)"), "(/underline)"), val := V1StrReplace(val, "&", "&&")
		hwnd := LLKGui.Add("panel_dimensions", "Text", align "  Border", header_offset && (index = 1) ? " " val : margins ? " " V1StrReplace(val, "`n", " `n ") " " : val)
		LLKGui.Font("panel_dimensions", "norm s" fSize)
		EUI_Position(WinGetPos, , , &w, &h, "ahk_id " hwnd)
		height := (h > height) ? h : height
		width := (min_width && w < width || !min_width && w > width) ? w : width
		min_string := (w = width) ? val : min_string
	}

	LLKGui.Destroy("panel_dimensions")
	;width := Format("{:0.0f}", width* 1.25)
	If min_width
		Return min_string
	While Mod(width, 2)
		width += 1
	While Mod(height, 2)
		height += 1
}

LLK_Progress(HWND_bar, key, HWND_control := "", key_wait := 1, reset_state := 0, color := "", reset_color := "", background := "", reset_background := "") ;HWND_bar = HWND of the progress bar, key = key that is held down to fill the progress bar, HWND_control = HWND of the button (to undo clipping)
{
	global vars, settings

	ErrorLevel := ""
	If Blank(color)
		color := "Red"
	start := A_TickCount, val := 0
	hwnd := LLKGui.New("progress_bar", "-DPIScale +E0x20 +LastFound +AlwaysOnTop +ToolWindow -Caption +E0x02000000 +E0x00080000 ")
	LLKGui.Margin("progress_bar", 0, 0)
	EUI_Status(WinSetTransColor, "Purple", "ahk_id " hwnd)
	hwnd_bar := LLKGui.Add("progress_bar", "Progress", "x0 y0 w" settings.general.fWidth " h" 2*settings.general.fHeight " Vertical Range0-500  Background" settings.general.cButtons " c" color)
	LLKGui.Show("progress_bar", "NA x" vars.general.xMouse - settings.general.fWidth/2 " y" vars.general.yMouse - 2*settings.general.fHeight)

	While GetKeyState(key, "P")
	{
		LLKGui.Control("", HWND_bar, A_TickCount - start)
		If (A_TickCount >= start + 600)
		{
			If key_wait
				ErrorLevel := !KeyWait(key)
			val := 1
			Break
		}
		Sleep(20)
	}
	LLKGui.Destroy("progress_bar")
	Return val
}

LLK_ToolTip(message, duration := 1, x := "", y := "", name := "", color := "White", size := "", align := "", trans := "", center := 0, background := "", center_text := 0, width := 0, border := "[]")
{
	global vars, settings

	w := h := ""
	If !name
		name := 1

	vars.tooltip.wait := 1

	If !size
		size := settings.general.fSize

	If Blank(trans)
		trans := 255

	If align
		align := " " align

	xPos := V1InStr(x, "+") || V1InStr(x, "+-") ? vars.general.xMouse + V1StrReplace(x, "+") : (x != "") ? x : vars.general.xMouse
	yPos := V1InStr(y, "+") || V1InStr(y, "+-") ? vars.general.yMouse + V1StrReplace(y, "+") : (y != "") ? y : vars.general.yMouse

	hwnd := LLKGui.New("tooltip" name, "-DPIScale +E0x20 +LastFound +AlwaysOnTop +ToolWindow -Caption +E0x02000000 +E0x00080000 ")
	LLKGui.Color("tooltip" name, "Black")
	LLKGui.Margin("tooltip" name, settings.general.fHeight//2, settings.general.fHeight//3)
	EUI_Status(WinSetTransColor, "Purple" (trans != 255 ? " " trans : ""))
	LLKGui.Font("tooltip" name, "s" size* (name = "update" ? 1.4 : 1) " cWhite", vars.system.font)
	vars.hwnd["tooltip_" name] := hwnd

	LLKGui.Add("tooltip" name, "Text", (width ? "w" width " " : "") "c" color align (center_text ? " Center" : "") " BackgroundTrans", message)
	LLKGui.Add("tooltip" name, "Text", "xp y+0 w2 h2 BackgroundTrans")
	LLKGui.Show("tooltip" name, "NA x10000 y10000 AutoSize")
	LLKGui.Add("tooltip" name, "Pic", "x0 y0", "HBitmap:" Gui_BackgroundPanel(hwnd, settings.general.slop, settings.general.radius, border, background))
	EUI_Status(WinRedraw, "ahk_id " hwnd)
	Sleep(50)
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " hwnd)

	If center
		xPos -= w//2

	xPos := (xPos + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w : (xPos < vars.monitor.x ? vars.monitor.x : xPos)
	If IsNumber(y)
		yPos := (yPos + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : yPos
	Else yPos := (yPos - h < vars.monitor.y) ? vars.monitor.y + h : yPos

	LLKGui.Show("tooltip" name, "NA x" xPos " y" yPos - (y = "" || V1InStr(y, "+") || V1InStr(y, "-") ? h : 0))
	LLK_Overlay(hwnd, "show",, "tooltip" name)
	If duration
		vars.tooltip[hwnd] := A_TickCount + duration*1000
	vars.tooltip.wait := 0
}

LLK_WinGetPos(cHWND, return_val := "")
{
	x := y := width := height := ""
	EUI_Position(WinGetPos, &x, &y, &width, &height, "ahk_id " cHWND)
	Switch return_val
	{
		Case "array":
			Return V1Array(x, y, width, height)
		Case "x":
			Return x
		Case "y":
			Return y
		Case "w":
			Return width
		Case "h":
			Return height
		Default:
			Return V1Map("x", x, "y", y, "w", width, "h", height, "xMax", x + width, "yMax", y + height)
	}
}

RGB_Convert(RGB)
{
	channels := ""
	; Filter colours are decimal channels, optionally followed by alpha.
	; The overlay stores colours as RRGGBB or 0xAARRGGBB.
	if InStr(RGB, " ") {
		channels := StrSplit(RegExReplace(Trim(RGB), "\s+", " "), " ")
		if channels.Length < 3
			return "000000"
		return Format("{:02X}{:02X}{:02X}", channels[1], channels[2], channels[3])
	}
	hex := SubStr("000000" RegExReplace(RGB, "i)^0x", ""), -6)
	value := RegExMatch(hex, "i)^[0-9a-f]{6}$") ? Integer("0x" hex) : 0
	return V1Array(value >> 16, (value >> 8) & 255, value & 255)
}

RGB_Max(RGB, RGB2)
{
	first := RGB_Convert(RGB), second := RGB_Convert(RGB2)
	return (first[1] + first[2] + first[3] > second[1] + second[2] + second[3]) ? RGB : RGB2
}

RGB_Middle(RGB, RGB2 := "000000", gray := 0)
{
	avg := blueDominant := tint := ""
	first := RGB_Convert(RGB)
	if gray {
		avg := (first[1] + first[2] + first[3]) // 3
		blueDominant := first[3] > Max(first[1], first[2])
		tint := (blueDominant && avg < 150) || avg <= 75 ? 255 : 0
		return Format("{1:02X}{1:02X}{1:02X}", (avg + tint) // 2)
	}
	second := RGB_Convert(RGB2)
	return Format("{:02X}{:02X}{:02X}", (first[1] + second[1]) // 2, (first[2] + second[2]) // 2, (first[3] + second[3]) // 2)
}

RGB_Picker(RGB := "", colors := "", color := "Black")
{
	global vars, settings
	static palette := "", hwnd_final := "", sliders := ""

	static __dynamic := V1Map()
	input := style := columns := marked := hwnd := letter := w := h := ""
	xPos := yPos := picked_rgb := hover_last := current_rgb := rgb_last := ""
	If IsObject(colors)
	{
		palette := V1Array()
		For hex in colors
			palette.Push(V1Array(hex))
		;palette := [palette]
	}
	Else If !palette
	{
		palette := V1Array()
		palette.Push(V1Array("330000", "660000", "990000", "CC0000", "FF0000", "FF3333", "FF6666", "FF9999", "FFCCCC"))
		palette.Push(V1Array("331900", "663300", "994C00", "CC6600", "FF8000", "FF9933", "FFB266", "FFCC99", "FFE5CC"))
		palette.Push(V1Array("333300", "666600", "999900", "CCCC00", "FFFF00", "FFFF33", "FFFF66", "FFFF99", "FFFFCC"))
		palette.Push(V1Array("193300", "336600", "4C9900", "66CC00", "80FF00", "99FF33", "B2FF66", "CCFF99", "E5FFCC"))
		palette.Push(V1Array("003300", "006600", "009900", "00CC00", "00FF00", "33FF33", "66FF66", "99FF99", "CCFFCC"))
		palette.Push(V1Array("003319", "006633", "00994C", "00CC66", "00FF80", "33FF99", "66FFB2", "99FFCC", "CCFFE5"))
		palette.Push(V1Array("003333", "006666", "009999", "00CCCC", "00FFFF", "33FFFF", "66FFFF", "99FFFF", "CCFFFF"))
		palette.Push(V1Array("001933", "003366", "004C99", "0066CC", "0080FF", "3399FF", "66B2FF", "99CCFF", "CCE5FF"))
		palette.Push(V1Array("000033", "000066", "000099", "0000CC", "0000FF", "3333FF", "6666FF", "9999FF", "CCCCFF"))
		palette.Push(V1Array("190033", "330066", "4C0099", "6600CC", "7F00FF", "9933FF", "B266FF", "CC99FF", "E5CCFF"))
		palette.Push(V1Array("330033", "660066", "990099", "CC00CC", "FF00FF", "FF33FF", "FF66FF", "FF99FF", "FFCCFF"))
		palette.Push(V1Array("330019", "660033", "99004C", "CC0066", "FF007F", "FF3399", "FF66B2", "FF99CC", "FFCCE5"))
		palette.Push(V1Array("000000", "202020", "404040", "606060", "808080", "A0A0A0", "C0C0C0", "E0E0E0", "FFFFFF"))
	}

	If (A_Gui = "RGB_palette")
	{
		Loop Parse "rgb"
			If (RGB = __dynamic["hwnd_" A_LoopField])
				LLKGui.Control("", __dynamic["hwnd_edit_" A_LoopField], (input := LLK_ControlGet(RGB)))
			Else If (RGB = __dynamic["hwnd_edit_" A_LoopField])
			{
				If ((input := LLK_ControlGet(RGB)) > 255)
				{
					LLKGui.Control("-gRGB_Picker", RGB)
					LLKGui.Control("", RGB, (input := 255))
					LLKGui.Control("+gRGB_Picker", RGB)
				}
				LLKGui.Control("", __dynamic["hwnd_" A_LoopField], input)
			}
		Return
	}

	hwnd_GUI := V1Map(), vars.RGB_picker := V1Map("cancel", 0)
	hwnd_palette := LLKGui.New("RGB_palette", "-Caption -DPIScale +LastFound +ToolWindow +AlwaysOnTop +Border +E0x02000000 +E0x00080000 ", "Exile UI: RGB-Picker")
	LLKGui.Color("RGB_palette", color)
	LLKGui.Font("RGB_palette", "s" settings.general.fSize " cWhite", vars.system.font)
	LLKGui.Margin("RGB_palette", settings.general.fWidth, settings.general.fWidth)

	For index0, val0 in palette
		For index, val in val0
		{
			style := (A_Index = 1) ? "Section " (index0 != 1 ? "ys x+-1" : "") : "xs y+" (LLK_IsBetween(index, 5, 6) ? settings.general.fWidth / 5 : -1), columns := index0
			LLKGui.Add("RGB_palette", "Text", style " Center 0x200 BackgroundTrans HWNDhwnd_" val " w" settings.general.fWidth * 2 " h" settings.general.fWidth * 2 " c" (index >= 5 || V1RegExMatch(val, "i)00FF00|00FFFF|FFA500|FFFF00|FFFFFF") ? "Black" : "White"), (RGB = val) ? "X" : "", __dynamic)
			If (RGB = val)
				marked := val
			hwnd := LLKGui.Add("RGB_palette", "Progress", "xp yp Disabled Background646464 c" val " w" settings.general.fWidth * 2 " h" settings.general.fWidth * 2 " ", 100)
			hwnd_GUI[hwnd] := "`"" val "`""
		}

	If !colors
	{
		For index, val in RGB_Convert(RGB)
		{
			letter := (index = 1 ? "R" : (index = 2 ? "G" : "B"))
			LLKGui.Add("RGB_palette", "Text", "Section Border Center " (index = 1 ? "x" settings.general.fWidth " y+-1" : "xs y+-1") " w" settings.general.fWidth*3, letter)
			LLKGui.Add("RGB_palette", "Slider", "ys x+-1 hp Border Range0-255 Tooltip gRGB_Picker HWNDhwnd_" letter " w" settings.general.fWidth*20 - 9, val, __dynamic)
			LLKGui.Font("RGB_palette", "s" settings.general.fSize - 4)
			LLKGui.Add("RGB_palette", "Edit", "ys Number Right Limit3 x+-1 hp cBlack gRGB_Picker HWNDhwnd_edit_" letter " w" settings.general.fWidth*3 - 1, val, __dynamic)
			LLKGui.Font("RGB_palette", "s" settings.general.fSize)
		}
		LLKGui.Add("RGB_palette", "Progress", "Disabled Section xs y+-1 w" settings.general.fWidth*3 " hp Background646464 c" (Blank(RGB) ? "000000" : RGB), 100)
		LLKGui.Add("RGB_palette", "Pic", "ys x+-1 hp-2 w-1 Border", "HBitmap:*" vars.pics.global.arrow_right)
		hwnd_final := LLKGui.Add("RGB_palette", "Progress", "Disabled ys x+-1 w" settings.general.fWidth*3 " hp  Background646464 c" (Blank(RGB) ? "000000" : RGB), 100)
	}
	hwnd_save := LLKGui.Add("RGB_palette", "Text", (colors ? "hp " : "") "ys x+-1 Border  0x200", " " Lang_Trans("global_apply") " ")

	LLKGui.Show("RGB_palette", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " hwnd_palette)
	xPos := vars.general.xMouse - w/2, yPos := vars.general.yMouse - h/2, Gui_CheckBounds(&xPos, &yPos, w, h)

	EUI_Status(ControlFocus, hwnd_save)
	LLKGui.Show("RGB_palette", "x" xPos " y" yPos)
	ErrorLevel := !WinWait("ahk_id " hwnd_palette, , 2)

	While Blank(picked_rgb) && !vars.RGB_picker.cancel && WinActive("ahk_id " hwnd_palette)
	{
		ErrorLevel := !KeyWait("LButton", "D T0.1")
		If !ErrorLevel && hwnd_GUI.HasKey(vars.general.cMouse)
			hover_last := vars.general.cMouse, rgb := V1StrReplace(hwnd_GUI[hover_last], "`"")
		Else If !ErrorLevel && (vars.general.cMouse = hwnd_save)
			picked_rgb := current_rgb
		Else
		{
			If !colors
			{
				current_rgb := ""
				Loop Parse "rgb"
					current_rgb .= Format("{:02X}", LLK_ControlGet(__dynamic["hwnd_" A_LoopField]))
				LLKGui.Control("+c" current_rgb, hwnd_final)

				If (current_rgb != marked)
					LLKGui.Control("Text", __dynamic["hwnd_" marked], "")
				If (__dynamic["hwnd_" current_rgb])
				{
					LLKGui.Control("Text", __dynamic["hwnd_" current_rgb], "X")
					marked := current_rgb
				}
			}
			Else current_rgb := marked
			Sleep(10)
			Continue
		}
		ErrorLevel := !KeyWait("LButton")
		If (rgb != rgb_last)
		{
			rgb_last := rgb, sliders := RGB_Convert(rgb)
			For index, val in V1Array("r", "g", "b")
			{
				If !colors
				{
					LLKGui.Control("", __dynamic["hwnd_" val], sliders[index])
					LLKGui.Control("", __dynamic["hwnd_edit_" val], sliders[index])
				}
				LLKGui.Control("Text", __dynamic["hwnd_" marked], "")
				LLKGui.Control("Text", __dynamic["hwnd_" rgb], "X")
				marked := rgb
			}
		}
	}
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy("RGB_palette")
	vars.Delete("RGB_picker")
	If colors
		palette := ""
	Return picked_rgb
}

ToolTip_Mouse(mode := "", timeout := 0)
{
	global vars, settings
	static name := "", start := ""

	text := ErrorLevel := hwnd := hwnd1 := xPos := yPos := ""
	If mode
	{
		If (mode = "reset")
			name := "", start := ""
		Else
		{
			vars.tooltip_mouse := V1Map("name", mode, "timeout", timeout)
			SetTimer(ToolTip_Mouse, 10)
		}
		Return
	}

	Switch vars.tooltip_mouse.name
	{
		Case "chromatics":
			text := Lang_Trans("omnikey_chromes") . "`n" . Lang_Trans("omnikey_escape")
			If GetKeyState("V", "P")
			{
				SetTimer(ToolTip_Mouse, 0)
				ErrorLevel := !KeyWait("V")
				Sleep(100)
				vars.tooltip_mouse := ""
			}
		Case "cluster":
			text := Lang_Trans("omnikey_clustersearch") . "`n" . Lang_Trans("omnikey_escape")
			If GetKeyState("Control", "P") && GetKeyState("F", "P")
			{
				SetTimer(ToolTip_Mouse, 0)
				A_Clipboard := vars.omnikey.item.cluster_enchant
				ErrorLevel := !KeyWait("F")
				Sleep(100)
				SendInput("^{a}^{v}")
				Sleep(100)
				vars.tooltip_mouse := ""
			}
		Case "searchstring":
			text := Lang_Trans("omnikey_scroll") . " " . (V1InStr(vars.searchstrings.clipboard, ";") ? "" : vars.searchstrings.active.3 "/" vars.searchstrings.active.4) . "`n" . Lang_Trans("omnikey_escape")
		Case "killtracker":
			text := Lang_Trans("maptracker_kills")
		Case "lab":
			text := "-> " . Lang_Trans("omnikey_labimport") . "`n-> " . Lang_Trans("omnikey_labimport", 2) . "`n-> " . Lang_Trans("omnikey_labimport", 3) . "`n-> " . Lang_Trans("omnikey_labimport", 4) . "`n-> " . Lang_Trans("omnikey_labimport", 5) . "`n-> " Lang_Trans("omnikey_labimport", 6) . "`n" . Lang_Trans("omnikey_escape")
	}

	If vars.tooltip_mouse.timeout && WinActive("ahk_group poe_window") && IsNumber(start) && (A_TickCount >= start + 1000) || GetKeyState("ESC", "P") && (name != "killtracker") || !vars.tooltip_mouse
	{
		LLKGui.Destroy("tooltip_mouse")
		vars.hwnd.Delete("tooltip_mouse"), name := "", start := "", vars.tooltip_mouse := ""
		SetTimer(ToolTip_Mouse, 0)
		Return
	}

	If vars.hwnd.tooltip_mouse.main && !WinExist("ahk_id " vars.hwnd.tooltip_mouse.main) || (name != vars.tooltip_mouse.name)
	{
		start := A_TickCount
		hwnd := LLKGui.New("tooltip_mouse", "-DPIScale +E0x20 +LastFound +AlwaysOnTop +ToolWindow -Caption +Border  +E0x02000000 +E0x00080000")
		LLKGui.Color("tooltip_mouse", "Black")
		LLKGui.Margin("tooltip_mouse", settings.general.fwidth / 2, 0)
		EUI_Status(WinSetTransparent, 255)
		LLKGui.Font("tooltip_mouse", "s" settings.general.fSize " cWhite", vars.system.font)
		hwnd1 := LLKGui.Add("tooltip_mouse", "Text", "" . (vars.tooltip_mouse.name = "searchstring" ? " w" settings.general.fWidth*14 : ""), text)
		vars.hwnd.tooltip_mouse := V1Map("main", hwnd, "text", hwnd1)
	}

	name := vars.tooltip_mouse.name
	MouseGetPos(&xPos, &yPos)
	LLKGui.Show("tooltip_mouse", "NA x" xPos + settings.general.fWidth*3 " y" yPos)
}
