Init_betrayal()
{
	global vars, settings, Json

	check := font_height := font_width := ErrorLevel := ""
	If vars.poe_version
		Return

	ini := IniBatchRead("ini" vars.poe_version "\betrayal info.ini")
	settings.betrayal := V1Map(), v_file := FileExist("data\" settings.general.lang_client "\Betrayal.json") ? settings.general.lang_client : "english"
	settings.betrayal.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.betrayal.fSize, &font_height, &font_width), settings.betrayal.fHeight := font_height, settings.betrayal.fWidth := font_width
	settings.betrayal.dColors := V1Array("00D000", "Yellow", "E90000")
	settings.betrayal.colors := V1Array()
	settings.betrayal.colors[0] := "White"
	settings.betrayal.sPrio := vars.client.h * (2/15)
	settings.betrayal.ruthless := !Blank(check := ini.settings.ruthless) ? check : 0

	Loop 3
		settings.betrayal.colors[A_Index] := !Blank(check := ini.settings["rank " A_Index " color"]) ? check : settings.betrayal.dColors[A_Index]

	If !IsObject(vars.betrayal.board) && (V1SubStr(ini.settings.board, 1, 1) . V1SubStr(ini.settings.board, 0) = "{}")
		vars.betrayal.board := Json.Load(ini.settings.board), vars.betrayal.board0 := ini.settings.board

	vars.betrayal.members := Json.Load(LLK_FileRead("data\" v_file "\Betrayal.json", 0, "65001")), vars.betrayal.members_localized := V1Map(), vars.betrayal.divisions_localized := V1Map()
	vars.betrayal.timestamp := vars.betrayal.members._timestamp, vars.betrayal.members.Delete("_timestamp")
	For key in vars.betrayal.members ;create an object with localized names (solely for alphabetical ordering)
		vars.betrayal.members_localized[Lang_Trans("betrayal_" key)] := key
	vars.betrayal.divisions := V1Map("transportation", V1Map(), "fortification", V1Map(), "research", V1Map(), "intervention", V1Map()) ;each object stores the BIS members of a given division
	For key in vars.betrayal.divisions ;create an object with localized names (solely for alphabetical ordering)
		vars.betrayal.divisions_localized[Lang_Trans("betrayal_" key, 2)] := key
	vars.betrayal.divisions.list := V1Array("transportation", "fortification", "research", "intervention")

	If !FileExist("ini" vars.poe_version "\betrayal info.ini")
	{
		ErrorLevel := EUI_Status(IniWrite, settings.general.fSize, "ini" vars.poe_version "\betrayal info.ini", "Settings", "font-size")
		For member in vars.betrayal.members
			ErrorLevel := EUI_Status(IniWrite, "transportation=0`nfortification=0`nresearch=0`nintervention=0", "ini" vars.poe_version "\betrayal info.ini", member)
	}
	If !LLK_HasKey(ini, "- ruthless", 1,,, 1)
		For member in vars.betrayal.members
			ErrorLevel := EUI_Status(IniWrite, "transportation=0`nfortification=0`nresearch=0`nintervention=0", "ini" vars.poe_version "\betrayal info.ini", member " - ruthless")

	For member in vars.betrayal.members
	{
		vars.betrayal.members[member].ranks := V1Map()
		For division in vars.betrayal.divisions
			vars.betrayal.members[member].ranks[division] := !Blank(check := ini[member (settings.betrayal.ruthless ? " - ruthless" : "")][division]) ? check : 0
	}
	Betrayal_RefreshRanks()
}

Betrayal()
{
	global vars, settings

	ThisHotkey_copy := A_ThisHotkey, start := A_TickCount
	If !IsObject(vars.betrayal.board)
		vars.betrayal.board := V1Map()

	Loop Parse "*~!+#^"
		ThisHotkey_copy := V1StrReplace(ThisHotkey_copy, A_LoopField)

	If GetKeyState("RButton", "P")
	{
		Betrayal_Calibrate()
		Return
	}
	Else Betrayal_Search(ThisHotkey_copy)
}

Betrayal_Calibrate(cHWND := "")
{
	global vars, settings
	static pBetrayal := "", hbmBetrayal := ""

	selection := hwnd := ddl := w := h := ""
	If cHWND && (cHWND = vars.hwnd.betrayal_setup.ddl) ;function is called by interacting with the screen-cap window
	{
		If !vars.betrayal.members_localized[A_GuiControl] && !vars.betrayal.divisions_localized[A_GuiControl]
			Return
		selection := vars.betrayal.members_localized[A_GuiControl] ? vars.betrayal.members_localized[A_GuiControl] : vars.betrayal.divisions_localized[A_GuiControl]

		If vars.pics.betrayal_checks[selection]
			DeleteObject(vars.pics.betrayal_checks[selection])
		vars.pics.betrayal_checks[selection] := Gdip_CreateHBITMAPFromBitmap(pBetrayal, 0)
		Gdip_SaveBitmapToFile(pBetrayal, "img\Recognition (" vars.client.h "p)\Betrayal\" selection ".bmp", 100)
	}
	Else
	{
		pBetrayal := Screenchecks_ImageRecalibrate()
		If (pBetrayal <= 0)
			Return
		Else hbmBetrayal := Gdip_CreateHBITMAPFromBitmap(pBetrayal)
		hwnd := LLKGui.New("betrayal_setup", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
		LLKGui.Margin("betrayal_setup", 12, 4)
		LLKGui.Color("betrayal_setup", "Black")
		LLKGui.Font("betrayal_setup", "s" settings.general.fSize " cWhite", vars.system.font)
		vars.hwnd.betrayal_setup := V1Map("main", hwnd)

		LLKGui.Add("betrayal_setup", "Picture", "Section Border BackgroundTrans", "HBitmap:*" hbmBetrayal)
		ddl := Lang_Trans("betrayal_transportation", 2) "||" Lang_Trans("betrayal_fortification", 2) "|" Lang_Trans("betrayal_research", 2) "|" Lang_Trans("betrayal_intervention", 2) "|----------|"
		For member in vars.betrayal.members_localized
			ddl .= member "|"
		hwnd := LLKGui.Add("betrayal_setup", "DDL", "ys Section cBlack  gBetrayal_Calibrate", ddl)
		vars.hwnd.betrayal_setup.ddl := hwnd
		LLKGui.Add("betrayal_setup", "Text", "xs Section wp", Lang_Trans("betrayal_abort"))
		LLKGui.Show("betrayal_setup", "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.betrayal_setup.main)
		LLKGui.Show("betrayal_setup", "x" vars.monitor.x + vars.client.xc - w//2 " y" vars.monitor.y + vars.client.yc - h//2)
		While WinActive("ahk_id " vars.hwnd.betrayal_setup.main) ;use this kind of loop instead of a hard-coded hotkey to close this setup-window
			Sleep(100)
		If IsObject(vars.hwnd.betrayal_setup)
			LLK_ToolTip(Lang_Trans("global_screencap") "`n" Lang_Trans("global_abort"),,,,, "red")
		Else LLK_ToolTip(Lang_Trans("global_screencap") "`n" Lang_Trans("global_success"),,,,, "lime")
	}
	DeleteObject(hbmBetrayal), Gdip_DisposeImage(pBetrayal)
	vars.hwnd.Delete("betrayal_setup")
	LLKGui.Destroy("betrayal_setup")
}

Betrayal_Info(member, div := "", x := "", y := "")
{
	global vars, settings
	static toggle := 0

	width := height := color := pos := hwnd := color1 := w := h := ""
	xPos := yPos := ""
	div_check := V1Map("t", "transportation", "f", "fortification", "r", "research", "i", "intervention"), loc_check := V1Map("t", "trans", "f", "fort", "r", "research", "i", "inter")
	toggle := !toggle, v_GUI_name := "betrayal_info" toggle
	v_betrayal_info := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Font(v_GUI_name, "s" settings.betrayal.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.betrayal_info.main, vars.hwnd.betrayal_info := V1Map("main", v_betrayal_info), vars.hwnd.betrayal_info.active := member

	parse := V1Array()
	For key, division in vars.betrayal.divisions.list
		parse.Push(vars.betrayal.members[member].rewards[division][settings.betrayal.ruthless ? 2 : 1]) ;push the active member's reward-texts into an array
	LLK_PanelDimensions(parse, settings.betrayal.fSize, &width, &height, "center") ;use the array to get the maximum width/height among all text-boxes

	Loop Parse member ", 1, transportation, t, fortification, f, research, r, intervention, i", "`,", A_Space ;create the GUI: header with name, left-side column with TFRI, right-side column with rewards
	{
		division := (StrLen(A_LoopField) = 1) ? div_check[A_LoopField] : A_LoopField, color := settings.betrayal.colors[vars.betrayal.members[member].ranks[division]]

		If (A_LoopField = member)
			pos := " x" settings.betrayal.fWidth*2 " y0 Section w" width
		Else If (A_LoopField = "transportation")
			pos := " xs Section"
		Else If (StrLen(A_LoopField) = 1)
			pos := " xp-" settings.betrayal.fWidth*2 " yp"
		Else pos := " xs"

		If (A_LoopField = member)
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Center BackgroundTrans Border " pos, Lang_Trans("betrayal_" member))
			vars.hwnd.betrayal_info[member] := hwnd
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "BackgroundBlack Disabled cRed Border xp yp wp hp  range0-500", 0)
			vars.hwnd.betrayal_info[member "_progress"] := hwnd
		}
		Else If (StrLen(A_Loopfield) = 1)
		{
			color1 := (A_LoopField = V1SubStr(div, 1, 1)) ? "606060" : "Black"
			LLKGui.Add(v_GUI_name, "Text", pos " center BackgroundTrans Border 0x200 hp w" settings.betrayal.fWidth* 2, (A_LoopField = 1) ? " " : V1SubStr(Lang_Trans("betrayal_" div_check[A_LoopField]), 1, 1))
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Background" color1, 0)
		}
		Else
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "center BackgroundTrans  Border c" color pos " w" width, vars.betrayal.members[member].rewards[division][settings.betrayal.ruthless ? 2 : 1])
			vars.hwnd.betrayal_info[A_Loopfield "_"] := hwnd
		}
	}
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.betrayal_info.main)
	vars.betrayal.wInfo := w

	If x && y ;coordinates passed through function-parameters (when mouse is hovering over the prio-view on the top-edge of the screen)
		xPos := x - w/2, yPos := y
	Else
	{
		If (vars.general.xMouse + w/2 > vars.client.x + vars.client.w)
			xPos := vars.client.x + vars.client.w - w
		Else xPos := (vars.general.xMouse - w/2 < vars.client.x) ? vars.client.x : vars.general.xMouse - w/2
		If V1InStr(A_Gui, "settings_menu")
			yPos := (vars.general.yMouse + settings.general.fHeight + h > vars.client.y + vars.client.h) ? vars.client.y + vars.client.h - h : vars.general.yMouse + settings.general.fHeight
		Else yPos := (vars.general.yMouse + 2*settings.betrayal.fHeight + h > vars.client.y + vars.client.h) ? vars.client.y + vars.client.h - h : vars.general.yMouse + 2*settings.betrayal.fHeight
	}
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(v_betrayal_info, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Betrayal_Prioview()
{
	global vars, settings
	static toggle := 0

	wMembers := width := height := division := hwnd := color := pos := w := ""
	h := ""
	unspec := 0, added := 0, toggle := !toggle, v_GUI_name := "betrayal_prioview" toggle
	div_check := V1Map("trans", "transportation", "fort", "fortification", "research", "research", "inter", "intervention")
	v_betrayal_prioview := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ") ;the 'E0x' styles improve UI rendering and reduce flicker but require inverted control stacking
	LLKGui.Margin(v_GUI_name, settings.betrayal.fWidth, 0)
	LLKGui.Color(v_GUI_name, 202020)
	LLKGui.Font(v_GUI_name, "s" settings.betrayal.fSize " cWhite", vars.system.font)
	EUI_Status(WinSetTransColor, "202020")
	hwnd_old := WinExist("ahk_id " vars.hwnd.betrayal_prioview.main) ? vars.hwnd.betrayal_prioview.main : "", vars.hwnd.betrayal_prioview := V1Map("main", v_betrayal_prioview), wMembers := V1Array()

	For key in vars.betrayal.members ; create an array with every member in order to find the widest
		wMembers.Push(Lang_Trans("betrayal_" key))
	For key in div_check
		wMembers.Push(Lang_Trans("betrayal_" key)) ; also push division headers into the array
	LLK_PanelDimensions(wMembers, settings.betrayal.fSize, &width, &height)

	For member in vars.betrayal.members
		If !vars.betrayal.board[member]
			unspec += 1

	Loop Parse "transportation, fortification, unassigned, research, intervention", "`,", A_Space
	{
		division := (A_LoopField = "unassigned") ? "" : A_LoopField
		If (A_LoopField = "unassigned")
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? "" : "ys ") " w" 2*width " Section Center  BackgroundTrans Border cGray", Lang_Trans("betrayal_" A_LoopField))
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp cRed Disabled BackgroundBlack range0-500 ", 0) ;progress and text controls are stacked in reverse order for the 'E0x' styles
			vars.hwnd.betrayal_prioview.unassigned_progress := hwnd
		}
		Else
		{
			color := vars.betrayal.divisions[div_check[A_LoopField]].Count() ? settings.betrayal.colors.1 : "Gray"
			For member in vars.betrayal.divisions[div_check[A_LoopField]] ;check if division has the BIS constellation
			{
				;if a given member is not in this division, check if they are in a secondary T1 position
				If (vars.betrayal.board[member] != div_check[A_LoopField]) && Blank(LLK_HasVal(vars.betrayal.members[member].first, vars.betrayal.board[member])) || (vars.betrayal.divisions[div_check[A_LoopField]].Count() = 1) && (vars.betrayal.board[member] != division) ;cont
					color := "Gray"
			}

			pos := (A_LoopField = "research") ? "ys y0 " : (A_Index = 1) ? "" : "ys "
			LLKGui.Add(v_GUI_name, "Text", pos " Section w" width " Center BackgroundTrans Border c" color, Lang_Trans("betrayal_" A_LoopField))
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp cRed Border BackgroundBlack range0-500 ", 0)
			vars.hwnd.betrayal_prioview[A_LoopField "_progress"] := hwnd
		}

		For member_loc, member in vars.betrayal.members_localized
		{
			If (division = vars.betrayal.board[member])
			{
				If IsObject(vars.betrayal.members[member].first) && Blank(LLK_HasVal(vars.betrayal.members[member].first, division)) || !IsObject(vars.betrayal.members[member].first) && IsObject(vars.betrayal.members[member].second) && !LLK_HasVal(vars.betrayal.members[member].second, division) ;cont
					color := settings.betrayal.colors.3
				Else If !IsObject(vars.betrayal.members[member].first) && IsObject(vars.betrayal.members[member].second) && !Blank(LLK_HasVal(vars.betrayal.members[member].second, division))
					color := settings.betrayal.colors.1
				Else If !Blank(LLK_HasVal(vars.betrayal.members[member].first, division))
					color := settings.betrayal.colors.1
				Else color := "White"

				pos := (!division && added = 0) ? "Section xs " : (added = unspec//2) ? "Section x+0 ys " : "xs "
				LLKGui.Add(v_GUI_name, "Text", pos " w" width " BackgroundTrans Border c" color, " " Lang_Trans("betrayal_" member))
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Background" (vars.hwnd.betrayal_info.active = member ? "606060" : "Black") " cRed Border range0-500 ", 0)
				vars.hwnd.betrayal_prioview[member "_progress"] := hwnd
				If !division
					added += 1
			}
		}
	}
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.betrayal_prioview.main)
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + vars.client.xc - w//2 " y" vars.client.y)
	vars.betrayal.hPrioview := h, LLK_Overlay(v_betrayal_prioview, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Betrayal_Rank(v_hotkey)
{
	global vars, settings

	rank := color := division := ErrorLevel := ""
	hotkey0 := Hotkeys_RemoveModifiers(A_ThisHotkey)
	rank := (v_hotkey = "space") ? 0 : v_hotkey, color := settings.betrayal.colors[rank]
	If vars.betrayal.divisions.HasKey(V1StrReplace(LLK_HasVal(vars.hwnd.betrayal_info, vars.general.cMouse), "_"))
	{
		division := V1StrReplace(LLK_HasVal(vars.hwnd.betrayal_info, vars.general.cMouse), "_")
		If (rank = vars.betrayal.divisions[division][vars.hwnd.betrayal_info.active].2)
			Return
		LLKGui.Control("+c" color, vars.hwnd.betrayal_info[division "_"]) ;control's HWND tagged with "_" to avoid confusion with prio-view header's which are also stored under %division%
		LLKGui.Control("movedraw", vars.hwnd.betrayal_info[division "_"])

		vars.betrayal.members[vars.hwnd.betrayal_info.active].ranks[division] := rank
		ErrorLevel := EUI_Status(IniWrite, rank, "ini\betrayal info.ini", vars.hwnd.betrayal_info.active (settings.betrayal.ruthless ? " - ruthless" : ""), division)
		Betrayal_RefreshRanks()
		If !WinActive("ahk_id " vars.hwnd.settings.main)
			Betrayal_Prioview()
	}
	ErrorLevel := !KeyWait(hotkey0)
}

Betrayal_RefreshRanks()
{
	global vars, settings

	For key, division in vars.betrayal.divisions.list
	{
		vars.betrayal.divisions[division] := V1Map()
		For member in vars.betrayal.members
		{
			vars.betrayal.members[member].first := LLK_HasVal(vars.betrayal.members[member].ranks, 1,,, 1)
			vars.betrayal.members[member].second := LLK_HasVal(vars.betrayal.members[member].ranks, 2,,, 1)
			If (vars.betrayal.members[member].ranks[division] = 1)
				vars.betrayal.divisions[division][member] := 1 ;store member as a BIS position in this division
		}
	}
}

Betrayal_Search(v_hotkey)
{
	global vars, settings

	parse := ErrorLevel := pNeedle := width := x1 := x2 := y1 := y2 := ""
	result := LIST := hover := ""
	prioview := 1, removed := V1Array(), delay := V1Array("", 0)
	Loop Files "img\Recognition (" vars.client.h "p)\Betrayal\*.bmp" ;delete any non-Betrayal or unintentionally saved files to prevent unnecessary scanning
	{
		parse := V1SubStr(A_LoopFileName, 1, V1InStr(A_LoopFileName, ".") - 1)
		If (parse = "") || !vars.betrayal.members.HasKey(parse) && !vars.betrayal.divisions.HasKey(parse)
			ErrorLevel := EUI_Status(FileDelete, "img\Recognition (" vars.client.h "p)\Betrayal\" parse ".bmp")
	}

	Betrayal_Prioview(), vars.betrayal.rbutton := 0

	member1 := "", division1 := "", LIST0 := ""
	xPrev := vars.general.xMouse, yPrev := vars.general.yMouse ;mouse-position at the start of this loop
	pHaystack := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)

	Loop Files "img\Recognition (" vars.client.h "p)\Betrayal\*.bmp"
	{
		parse := V1SubStr(A_LoopFileName, 1, V1InStr(A_LoopFileName, ".") - 1)
		If vars.betrayal.divisions.HasKey(parse) ;skip divisions and recently unassigned members
			continue

		If !vars.pics.betrayal_checks[parse]
			vars.pics.betrayal_checks[parse] := LLK_ImageCache(A_LoopFilePath)
		pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.betrayal_checks[parse])
		width := Gdip_GetImageWidth(pNeedle)
		x1 := (vars.general.xMouse - vars.client.x - vars.client.w/3 < 0) ? 0 : vars.general.xMouse - vars.client.x - vars.client.w/3
		x2 := (vars.general.xMouse - vars.client.x + vars.client.w/3 > vars.client.w) ? vars.client.w - 1 : vars.general.xMouse - vars.client.x + vars.client.w/3
		y1 := (vars.general.yMouse - vars.client.y - vars.client.h/4 < 0) ? 0 : vars.general.yMouse - vars.client.y - vars.client.h/4
		y2 := (vars.general.yMouse - vars.client.y + vars.client.h/4 > vars.client.h) ? vars.client.h - 1 : vars.general.yMouse - vars.client.y + vars.client.h/4 > vars.client.h
		result := Gdip_ImageSearch(pHaystack, pNeedle, &LIST, x1, y1, x2, y2, vars.imagesearch.variation + 20,, 1, 1)
		Gdip_DisposeImage(pNeedle)

		If !LLK_InRange(xPrev, vars.general.xMouse, settings.betrayal.sPrio/8) || !LLK_InRange(yPrev, vars.general.yMouse, settings.betrayal.sPrio/8) ;if cursor was moved since the start, restart the loop
			break

		If (result > 0)
		{
			member1 := V1StrReplace(A_LoopFileName, ".bmp")
			LIST0 := LIST "," width
			Break
		}
	}


	;if cursor was moved since the start or if there was no result, restart the loop
	If !member1 || !LLK_InRange(xPrev, vars.general.xMouse, settings.betrayal.sPrio/8) || !LLK_InRange(yPrev, vars.general.yMouse, settings.betrayal.sPrio/8) || !GetKeyState(v_hotkey, "P")
		Gdip_DisposeImage(pHaystack)
	Else
	{
		For key, division in vars.betrayal.divisions.list ;scan the division
		{
			If !FileExist("img\Recognition (" vars.client.h "p)\Betrayal\" division ".bmp")
				continue

			If !vars.pics.betrayal_checks[division]
				vars.pics.betrayal_checks[division] := LLK_ImageCache("img\Recognition (" vars.client.h "p)\Betrayal\" division ".bmp")
			pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.betrayal_checks[division])
			width := Gdip_GetImageWidth(pNeedle), result := Gdip_ImageSearch(pHaystack, pNeedle, &LIST, x1, y1, x2, y2, vars.imagesearch.variation + 20,, 1, 1)
			Gdip_DisposeImage(pNeedle)

			If !LLK_InRange(xPrev, vars.general.xMouse, settings.betrayal.sPrio/8) || !LLK_InRange(yPrev, vars.general.yMouse, settings.betrayal.sPrio/8) ;if cursor was moved since the start, restart the loop
				break

			If (result > 0)
			{
				division1 := division, LIST0 := LIST "," width
				Break
			}
		}
		Gdip_DisposeImage(pHaystack)

		;make sure the cursor hasn't moved too much during the scan (to prevent extreme niche cases where members and divisions get mixed up)
		If LLK_InRange(xPrev, vars.general.xMouse, settings.betrayal.sPrio/8) && LLK_InRange(yPrev, vars.general.yMouse, settings.betrayal.sPrio/8)
		{
			If member1
				vars.betrayal.board[member1] := division1

			If member1 && (member1 != vars.hwnd.betrayal_info.active)
				Betrayal_Info(member1, division1)
			Betrayal_Prioview()
		}
	}

	While GetKeyState(v_hotkey, "P")
	{
		If vars.general.cMouse && !Blank(LLK_HasVal(vars.hwnd.betrayal_prioview, vars.general.cMouse))
			hover := V1Array(LLK_HasVal(vars.hwnd.betrayal_prioview, vars.general.cMouse), "betrayal_prioview")
		Else If vars.general.cMouse && !Blank(LLK_HasVal(vars.hwnd.betrayal_info, vars.general.cMouse))
			hover := V1Array(LLK_HasVal(vars.hwnd.betrayal_info, vars.general.cMouse), "betrayal_info")
		Else hover := ""

		If (V1SubStr(hover.1, 0, 1) = "_") ;exclusion-rule to avoid interaction with division text-panels (the ones which display the rewards)
			hover := ""

		If vars.betrayal.rbutton && hover
		{
			;object := StrReplace(hover.2, "_") ;HWND-objects can be derived from the GUI-name by removing the underscore (GUI: this_name, Object: vars.hwnd.thisname)
			If LLK_Progress(vars.hwnd[hover.2][hover.1], "RButton", vars.hwnd[hover.2][hover.1])
			{
				If (V1StrReplace(hover.1, "_progress") = "unassigned") ;reset the whole board
					vars.betrayal.board := V1Map()
				Else If vars.betrayal.members.HasKey(V1StrReplace(hover.1, "_progress")) ;set a single member to unassigned
				{
					vars.betrayal.board[V1StrReplace(hover.1, "_progress")] := ""
					removed.Push(V1StrReplace(hover.1, "_progress"))
				}
				Else
				{
					For member in vars.betrayal.members
					{
						If V1InStr(vars.betrayal.board[member], V1StrReplace(hover.1, "_progress")) ;set all members within a specific division to unassigned
							vars.betrayal.board[member] := ""
					}
				}
				vars.hwnd.betrayal_info.active := ""
				Betrayal_Prioview()
				LLK_Overlay(vars.hwnd.betrayal_info.main, "destroy")
				ErrorLevel := !KeyWait("RButton")
			}
		}

		If (vars.general.wMouse = vars.hwnd.betrayal_prioview.main) && vars.betrayal.members.HasKey(V1StrReplace(hover.1, "_progress"))
		{
			If (V1StrReplace(hover.1, "_progress") = delay.1)
				delay.2 += 1
			Else delay := V1Array(V1StrReplace(hover.1, "_progress"), 1)
			If (delay.2 = 2) && (delay.1 != vars.hwnd.betrayal_info.active)
			{
				Betrayal_Info(V1StrReplace(hover.1, "_progress"), vars.betrayal.board[V1StrReplace(hover.1, "_progress")], vars.general.xMouse, vars.client.y + 1.05*vars.betrayal.hPrioview)
				Betrayal_Prioview()
				delay := V1Array("", 0)
			}
			continue
		}
		Else delay := V1Array("", 0)

		Sleep(200)
	}

	ErrorLevel := !KeyWait(v_hotkey)
	LLK_Overlay(vars.hwnd.betrayal_prioview.main, "destroy"), LLK_Overlay(vars.hwnd.betrayal_info.main, "destroy")
	vars.hwnd.Delete("betrayal_info"), vars.hwnd.Delete("betrayal_prioview")
}
