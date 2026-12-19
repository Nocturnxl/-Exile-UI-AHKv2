Init_qol()
{
	global vars, settings, json

	ErrorLevel := check := check1 := check2 := check3 := v_object := dump := font_height := ""
	font_width := v_array := ""
	If !FileExist("ini" vars.poe_version "\qol tools.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\qol tools.ini", "settings")

	ini := IniBatchRead("ini" vars.poe_version "\qol tools.ini")
	settings.qol := V1Map("alarm", !Blank(check := ini.features.alarm) ? check : 0 , "notepad", !Blank(check1 := ini.features.notepad) ? check1 : 0 , "lab", (settings.general.lang_client = "unknown") ? 0 : !Blank(check2 := ini.features.lab) ? check2 : 0 , "quickpob", !Blank(check3 := ini.features.quickpob) ? check3 : 0)

	If ini.HasKey("mapevents")
	{
		v_object := V1Map("events", V1Map(), "settings", V1Map())
		For key, val in ini.mapevents
			v_object[(!V1InStr(key, "color") && V1RegExMatch(key, "i)enable|hideout") ? "events" : "settings")][key] := val
		For key, val in v_object
		{
			dump := ""
			For k, v in val
				dump .= (dump ? "`n" : "") . V1StrReplace(k, "enable ") "=" (V1InStr(k, "-color") ? "`"" v "`"" : v)
			ErrorLevel := EUI_Status(IniWrite, dump, "ini" vars.poe_version "\notifications.ini", key)
		}
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\qol tools.ini", "mapevents")
	}

	settings.alarm := V1Map("fSize", !Blank(check := ini.alarm["font-size"]) ? check : settings.general.fSize)
	LLK_FontDimensions(settings.alarm.fSize, &font_height, &font_width), settings.alarm.fHeight := font_height, settings.alarm.fWidth := font_width
	settings.alarm.fSize2 := settings.alarm.fSize - 4
	LLK_FontDimensions(settings.alarm.fSize2, &font_height, &font_width), settings.alarm.fHeight2 := font_height, settings.alarm.fWidth2 := font_width
	settings.alarm.color := !Blank(check := ini.alarm["font-color"]) ? check : "FFFFFF"
	settings.alarm.color1 := !Blank(check := ini.alarm["background color"]) ? check : "000000"
	settings.alarm.xPos := !Blank(check := ini.alarm["x-coordinate"]) ? check : "center"
	settings.alarm.yPos := !Blank(check := ini.alarm["y-coordinate"]) ? check : vars.client.y - vars.monitor.y
	settings.alarm.orientation := !Blank(check := ini.alarm.orientation) ? check : "horizontal"
	vars.alarm := V1Map("timers", V1Map(), "defaults", V1Map(), "single_use", V1Map())

	For timer, timestamp in ini["alarm - timers"]
	{
		v_array := ""
		If (V1SubStr(timestamp, 1, 1) . V1SubStr(timestamp, 0) = "[]")
			Try v_array := json.load(timestamp)
		If !Blank(v_array.1)
			timestamp := v_array.1, vars.alarm.defaults[timer] := v_array.2
		If (timestamp > A_Now)
		{
			timestamp .= "|"
			While vars.alarm.timers.HasKey(timestamp)
				timestamp .= "|"
			vars.alarm.timers[timestamp] := timer
		}
		Else vars.alarm.timers["xyz|" timer] := timer
	}

	If V1InStr(vars.log.areaID, "labyrinth_")
		Lab("init")

	settings.notepad := V1Map("fSize", !Blank(check := ini.notepad["font-size"]) ? check : settings.general.fSize)
	LLK_FontDimensions(settings.notepad.fSize, &font_height, &font_width), settings.notepad.fHeight := font_height, settings.notepad.fWidth := font_width
	settings.notepad.color := !Blank(check := ini.notepad["font-color"]) ? check : "FFFFFF"
	settings.notepad.color1 := !Blank(check := ini.notepad["background color"]) ? check : "000000"
	settings.notepad.trans := !Blank(check := ini.notepad["transparency"]) ? check : 5, settings.notepad.trans := (settings.notepad.trans > 5) ? 5 : settings.notepad.trans
	settings.notepad.xQuickNote := !Blank(check := ini.notepad["x-coordinate quicknote"]) ? check : ""
	settings.notepad.yQuickNote := !Blank(check := ini.notepad["y-coordinate quicknote"]) ? check : ""
	vars.notepad := V1Map("toggle", 0), vars.notepad_widgets := V1Map(), vars.hwnd.notepad_widgets := V1Map()

	settings.quickpob := V1Map("exe", V1Array("", "Path of Building" (vars.poe_version ? "-PoE2" : "") ".exe"))
	settings.quickpob.exe.1 := (!Blank(check := ini.quickpob["install folder"]) ? check : "")
	If !FileExist(settings.quickpob.exe.1)
		settings.quickpob.exe.1 := 0
	settings.quickpob.hotkey := (!Blank(check := ini.quickpob.hotkey) ? check : "")
	settings.quickpob.hotkey_alt := (!Blank(check := ini.quickpob["alt modifier"]) ? check : 0)
	settings.quickpob.hotkey_ctrl := (!Blank(check := ini.quickpob["ctrl modifier"]) ? check : 0)
	settings.quickpob.snip_offset := (!Blank(check := ini.quickpob["snip offset"]) ? check : 0)
	settings.quickpob.mode := (!Blank(check := ini.quickpob.mode) ? check : "full")
	If !Blank(settings.quickpob.hotkey) && Hotkeys_Convert(settings.quickpob.hotkey)
	{
		HotIfWinActive("ahk_group poe_window")
		EUI_Hotkey(Hotkeys_Convert((settings.quickpob.hotkey_alt ? "!" : "") . (settings.quickpob.hotkey_ctrl ? "^" : "") . settings.quickpob.hotkey), "QuickPob", "On")
	}
	Else settings.quickpob.hotkey := ""
}

Alarm(v_hotkey := 1, cHWND := "", mode := "")
{
	global vars, settings
	static toggle := 0, tick := 0

	time := sections := units := input := input1 := v_error := x := y := ""
	w := h := check := ErrorLevel := control := start := transform := alarm_set := ""
	wText := hText := hwnd := hwnd1 := xEdit := yEdit := wEdit := hEdit := ""
	xPos := yPos := xWin := yWin := wWin := hWin := pCheck := wTimers := ""
	hTimers := section2 := hwnd0 := offset := v_pause := timestamp0 := timer := color := ""
	color1 := v_buffer := handle := ""
	mode := (mode = "expired") ? mode : "", tick += 1

	If (A_Gui = "alarm_set" || v_hotkey = "alarm_set") || (v_hotkey = 2 && cHWND = vars.hwnd.alarm.new)
	{
		If (v_hotkey = "alarm_set") && (cHWND = vars.hwnd.alarm.alarm_set.cancel)
		{
			Hotkeys_ESC()
			Return
		}
		time := A_Now, sections := V1Array(), units := V1Array("seconds", "minutes", "hours")
		input := LLK_ControlGet(vars.hwnd.alarm.alarm_set.edit), input := !input ? 0 : input
		If Blank(vars.alarm.override)
		{
			input1 := LLK_ControlGet(vars.hwnd.alarm.alarm_set.edit1)
			Loop Parse input1, "µ", " |;,."
				input1 := A_LoopField
			If !Blank(input1) && (LLK_PatternMatch(input1, "", V1Array("[", "]", "=")))
				v_error := 1
		}
		Else input1 := vars.alarm.override

		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.alarm.alarm_set.edit)
		Loop Parse (input := V1StrReplace(input, " ", ":")), ":"
		{
			If Blank(A_LoopField) || (A_Index > 3) || !IsNumber(A_LoopField)
				v_error := 1
			sections.InsertAt(1, A_LoopField)
		}
		If !V1InStr(input, ":") && !IsNumber(input) || v_error
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),, x, y + h,, "red")
			Return
		}
		For index, section in sections
			time := EUI_Value(DateAdd, time, section, units[index])
		time .= "|"
		While vars.alarm.timers.HasKey(time)
			time .= "|"
		If !Blank(input1) && (check := LLK_HasVal(vars.alarm.timers, input1))
			vars.alarm.timers.Delete(check)
		vars.alarm.timers[time] := input1, x := y := w := h := ""
		If !Blank(input1)
			ErrorLevel := EUI_Status(IniWrite, "`"[" V1StrReplace(time, "|") ",`"" (vars.alarm.defaults[input1] := (!input ? "" : input)) "`"]`"", "ini" vars.poe_version "\qol tools.ini", "alarm - timers", input1)
		LLKGui.Destroy("alarm_set")
		vars.hwnd.alarm.alarm_set := ""
		EUI_Status(WinActivate, "ahk_group poe_window")
		If !(v_hotkey = 2 && cHWND = vars.hwnd.alarm.new)
			Return
	}
	Else If !Blank(cHWND)
	{
		check := LLK_HasVal(vars.hwnd.alarm, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
		If (check = "drag")
		{
			start := A_TickCount, vars.alarm.drag := 1
			EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.alarm.main)
			While GetKeyState("LButton", "P")
				If (A_TickCount >= start + 500)
				{
					If !transform
					{
						LLKGui.Configure(Gui_Name(vars.hwnd.alarm.main) ": +E0x20")
						transform := 1
					}
					LLK_Drag(w, h, &x, &y,, "alarm" toggle, 1)
					Sleep(1)
				}
			vars.general.drag := 0
			If WinExist("ahk_id " vars.hwnd.alarm.main)
				LLKGui.Configure(Gui_Name(vars.hwnd.alarm.main) ": -E0x20")
			If transform
			{
				settings.alarm.xPos := (Blank(x) ? "center" : x), settings.alarm.yPos := (Blank(y) ? "center" : y)
				ErrorLevel := EUI_Status(IniWrite, settings.alarm.xPos, "ini" vars.poe_version "\qol tools.ini", "alarm", "x-coordinate")
				ErrorLevel := EUI_Status(IniWrite, settings.alarm.yPos, "ini" vars.poe_version "\qol tools.ini", "alarm", "y-coordinate")
			}
			vars.alarm.drag := 0
			Return
		}
		Else If V1InStr(check, "pauseresume_")
		{
			If !IsObject(vars.alarm.single_use[control])
				vars.alarm.single_use[control] := V1Map("offset", -1, "pause", 0)
			vars.alarm.single_use[control].pause := !vars.alarm.single_use[control].pause
			Return
		}
		Else If (check = "new") || (cHWND = "start")
		{
			ErrorLevel := !KeyWait("LButton")
			alarm_set := LLKGui.New("alarm_set", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow ", "LLK-UI: alarm set")
			LLKGui.Color("alarm_set", "Black")
			LLKGui.Margin("alarm_set", 0, 0)
			LLKGui.Font("alarm_set", "s" Max(6, settings.alarm.fSize * 0.7) " cWhite", vars.system.font)
			vars.hwnd.alarm.alarm_set := V1Map("main", alarm_set), LLK_PanelDimensions(V1Array(Lang_Trans("global_name"), Lang_Trans("global_time")), Max(6, settings.alarm.fSize * 0.7), &wText, &hText)

			LLKGui.Add("alarm_set", "Edit", "r1 Hidden w" vars.alarm.wTimers)
			LLKGui.Add("alarm_set", "Text", "xp yp hp Section Right Border 0x200 w" wText, Lang_Trans("global_time") " ")
			hwnd := LLKGui.Add("alarm_set", "Edit", "ys x+-1 cBlack  Center r1 w" vars.alarm.wTimers, vars.alarm.defaults[vars.alarm.override])
			If !(cHWND = "start")
			{
				LLKGui.Add("alarm_set", "Text", "Section hp xs y+-1 Right Border 0x200 w" wText, Lang_Trans("global_name") " ")
				hwnd1 := LLKGui.Add("alarm_set", "Edit", "ys x+-1 cBlack Center Limit  r1 w" vars.alarm.wTimers)
				vars.alarm.override := ""
			}
			vars.hwnd.alarm.alarm_set.edit := vars.hwnd.help_tooltips["alarm_set time"] := hwnd, vars.hwnd.alarm.alarm_set.edit1 := vars.hwnd.help_tooltips["alarm_set name"] := hwnd1
			LLKGui.Add("alarm_set", "Button", "xp yp hp wp Hidden Default gAlarm cBlack", "OK")

			If (cHWND = "start")
			{
				EUI_Position(WinGetPos, &xEdit, &yEdit, &wEdit, &hEdit, "ahk_id " vars.hwnd.alarm["timer_" vars.alarm.override])
				xPos := xEdit - wText + 1, yPos := yEdit
			}
			Else xPos := vars.alarm.xPanel + vars.alarm.wPanel//2 - wText, yPos := vars.alarm.yPanel

			hwnd := LLKGui.Add("alarm_set", "Text", "Section xs y+-1 Center Border  0x200 w" V1Round((wText + vars.alarm.wTimers - 1) / 2), Lang_Trans("global_start"))
			hwnd1 := LLKGui.Add("alarm_set", "Text", "ys Center Border  0x200 w" V1Round((wText + vars.alarm.wTimers - 1) / 2) " x+" (Mod(wText + vars.alarm.wTimers - 1, 2) ? -1 : 0), Lang_Trans("global_cancel"))
			vars.hwnd.alarm.alarm_set.start := hwnd, vars.hwnd.alarm.alarm_set.cancel := hwnd1
			LLKGui.Show("alarm_set", "NA x10000 y10000")

			EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " alarm_set)
			xPos := (xPos < vars.monitor.x) ? vars.monitor.x : (xPos + wWin >= vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - wWin : xPos
			yPos := (yPos + hWin >= vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - hWin : yPos
			LLKGui.Show("alarm_set", "NA x" xPos " y" yPos)
			EUI_Status(ControlFocus, hwnd)
			Return
		}
		Else If V1InStr(check, "name_")
		{
			vars.alarm.drag := 1
			If LLK_Progress(cHWND, "RButton")
			{
				pCheck := LLK_HasVal(vars.alarm.timers, control)
				vars.alarm.timers.Delete(pCheck), vars.alarm.defaults.Delete(pCheck)
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\qol tools.ini", "alarm - timers", control)
				ErrorLevel := !KeyWait("RButton")
			}
			Else
			{
				vars.alarm.drag := 0
				Return
			}
			mode := vars.alarm.toggle ? "" : "expired"
		}
		Else If V1InStr(check, "timer_")
		{
			vars.alarm.drag := 1, pCheck := LLK_HasVal(vars.alarm.timers, control)
			If (v_hotkey = 2)
			{
				ErrorLevel := !KeyWait("RButton")
				If (V1SubStr(control, 0) != "|")
				{
					vars.alarm.timers.Delete(pCheck)
					vars.alarm.timers["xyz|" control] := control
					ErrorLevel := EUI_Status(IniWrite, "`"[0,`"" (vars.alarm.defaults[control] ? vars.alarm.defaults[control] : "") "`"]`"", "ini" vars.poe_version "\qol tools.ini", "alarm - timers", control)
				}
				Else vars.alarm.timers.Delete(control), vars.alarm.single_use.Delete(control)
			}
			Else If (v_hotkey = 1)
			{
				ErrorLevel := !KeyWait("LButton")
				If !V1InStr(pCheck, "xyz|")
				{
					If (pCheck > A_Now)
					{
						vars.alarm.drag := 0
						Return
					}
					If (V1SubStr(control, 0) != "|")
						vars.alarm.timers.Delete(pCheck)
					Else vars.alarm.timers.Delete(control)

					time := A_Now "|"
					While vars.alarm.timers.HasKey(time)
						time .= "|"
					If (V1SubStr(control, 0) != "|")
					{
						vars.alarm.timers[time] := control
						ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\qol tools.ini", "alarm - timers", control)
					}
					Else vars.alarm.timers[time] := ""
				}
				Else If V1InStr(pCheck, "xyz|")
				{
					vars.alarm.override := control
					Alarm("", "start"), vars.alarm.drag := 0
					Return
				}
			}
			vars.alarm.drag := 0
			mode := vars.alarm.toggle ? "" : "expired"
		}
		Else If (check = "orientation")
		{
			settings.alarm.orientation := (settings.alarm.orientation = "horizontal") ? "vertical" : "horizontal"
			ErrorLevel := EUI_Status(IniWrite, settings.alarm.orientation, "ini" vars.poe_version "\qol tools.ini", "alarm", "orientation")
			Alarm()
		}
		Else LLK_ToolTip("no action")
	}

	toggle := !toggle, v_GUI_name := "alarm" toggle, vars.alarm.override := ""
	v_alarm := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.alarm.fSize " c" settings.alarm.color, vars.system.font)
	hwnd_old := vars.hwnd.alarm.main, vars.hwnd.alarm := V1Map("main", v_alarm, "alarm_set", vars.hwnd.alarm.alarm_set.Clone()), orientation := settings.alarm.orientation
	LLK_PanelDimensions(V1Array("77:77:77"), settings.alarm.fSize, &wTimers, &hTimers), added := 0, section := (orientation = "horizontal" ? "ys x+" settings.alarm.fWidth//2 : "xs y+" settings.alarm.fWidth//2), section2 := (section = "ys") ? "xs y+" settings.alarm.fWidth//2 : "ys x+" settings.alarm.fWidth//2
	vars.alarm.wTimers := wTimers

	If Blank(mode)
	{
		LLKGui.Add(v_GUI_name, "Text", "Border BackgroundTrans w" settings.alarm.fHeight//3 " h" settings.alarm.fHeight//3, "")
		hwnd0 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  BackgroundWhite", 0)
		LLKGui.Add(v_GUI_name, "Text", "Section xp yp Border BackgroundTrans Center w" (orientation = "horizontal" ? settings.alarm.fHeight : wTimers//2), "+")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Background" settings.alarm.color1, 0)
		vars.hwnd.alarm.drag := vars.hwnd.help_tooltips["alarm_drag"] := hwnd0, vars.hwnd.alarm.new := vars.hwnd.help_tooltips["alarm_add"] := hwnd

		If (orientation = "vertical")
		{
			LLKGui.Add(v_GUI_name, "Text", "ys x+0 Border BackgroundTrans Center w" (orientation = "horizontal" ? settings.alarm.fHeight : wTimers//2), ">")
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Background" settings.alarm.color1, 0)
			vars.hwnd.alarm.orientation := vars.hwnd.help_tooltips["alarm_orientation"] := hwnd
		}
	}

	For timestamp, description in vars.alarm.timers
	{
		offset := vars.alarm.single_use[timestamp].offset, offset := (!offset ? 0 : offset), v_pause := vars.alarm.single_use[timestamp].pause
		timestamp0 := timestamp, timestamp := V1StrReplace(timestamp, "|")
		If (mode = "expired") && (timestamp > A_Now)
			Continue
		timer := timestamp
		timer := EUI_Value(DateAdd, timer, offset, "seconds")
		timer := EUI_Value(DateDiff, timer, A_Now, "seconds")
		color := " c" settings.alarm["color" (timestamp < A_Now ? "1" : "")], color1 := settings.alarm["color" (timestamp < A_Now ? "" : "1")]
		If (mode = "expired") && (Mod(tick, 2) || v_pause)
			v_buffer := V1SubStr(color, 3), color := " c" color1, color1 := v_buffer
		LLKGui.Add(v_GUI_name, "Text", ((A_Index != 1 || Blank(mode)) && (Blank(mode) || mode = "expired") ? section : "") " Section Border BackgroundTrans Center w" wTimers . color, FormatSeconds(Abs(timer), 0))
		hwnd0 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Background" color1, 0)

		LLKGui.Font(v_GUI_name, "s" Max(6, settings.alarm.fSize * 0.7))
		LLKGui.Add(v_GUI_name, "Text", "xs y+-1 Border BackgroundTrans Center wp", (!Blank(description) ? description : Lang_Trans("global_" (v_pause ? "resume" : "pause"))))
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Vertical Range0-500 Background" settings.alarm.color1 " c" settings.alarm.color, 0)
		LLKGui.Font(v_GUI_name, "s" settings.alarm.fSize)
		If !Blank(description)
		{
			vars.hwnd.alarm["name_" description] := hwnd
			If vars.alarm.toggle
				vars.hwnd.help_tooltips["alarm_name" handle] := hwnd
		}
		Else
		{
			description := timestamp0
			vars.hwnd.alarm["pauseresume_" description] := hwnd
		}

		If vars.alarm.toggle
			vars.hwnd.help_tooltips["alarm_timer" (Blank(timer) ? " idle" : "") handle] := hwnd0
		vars.hwnd.alarm["timer_" description] := hwnd0, handle .= "|"
	}

	If Blank(mode) && (orientation = "horizontal")
	{
		LLKGui.Font(v_GUI_name, "s" settings.alarm.fSize * 0.7)
		LLKGui.Add(v_GUI_name, "Text", section " Section Border BackgroundTrans Center 0x200 w" settings.alarm.fHeight " h" settings.alarm.fHeight, "v")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Background" settings.alarm.color1, 0)
		LLKGui.Font(v_GUI_name, "s" settings.alarm.fSize)
		vars.hwnd.alarm.orientation := vars.hwnd.help_tooltips["alarm_orientation"] := hwnd
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " v_alarm)
	If (w < 25)
		LLKGui.Destroy(v_GUI_name)
	Else
	{
		xPos := (settings.alarm.xPos = "center") ? vars.client.xc - w / 2 + 1 : settings.alarm.xPos, xPos := (xPos >= vars.monitor.w / 2) ? xPos - w + 1 : xPos
		xPos := (xPos >= vars.monitor.w) ? vars.monitor.w - w : xPos
		yPos := (settings.alarm.yPos = "center") ? vars.client.yc - h / 2 + 1 : settings.alarm.yPos, yPos := (yPos >= vars.monitor.h / 2) ? yPos - h + 1 : yPos
		yPos := (yPos >= vars.monitor.h) ? vars.monitor.h - h : yPos
		LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + xPos " y" vars.monitor.y + yPos)
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " v_alarm)
		vars.alarm.xPanel := x, vars.alarm.yPanel := y, vars.alarm.wPanel := w, vars.alarm.hPanel := h
		LLK_Overlay(v_alarm, "show",, v_GUI_name)
	}
	LLK_Overlay(hwnd_old, "destroy"), vars.alarm.drag := 0
}

Alarm_Close()
{
	global vars, settings

	If WinExist("ahk_id " vars.hwnd.alarm.main)
		LLK_Overlay(vars.hwnd.alarm.main, "destroy")
	Else SetTimer(Alarm_Close, 0)
}

EssenceTooltip(cHWND)
{
	global vars, settings, db
	static control := "", widths := V1Map(), toggle := 0

	name := tier := v_type := wColumn1 := height := wColumn2 := hwnd := xPos := ""
	yPos := w := h := ""
	check := LLK_HasVal(vars.hwnd.essences, cHWND)
	If WinExist("ahk_id " vars.hwnd.essences.main) && (control = check)
		Return
	control := check

	If !IsObject(db.essences)
		DB_Load("essences")

	name := vars.omnikey.item.name, tier := V1SubStr(name, 1, V1InStr(name, " ") - 1), tier := LLK_HasVal(db.essences._tiers, tier), left_column := V1Array(), right_column := V1Array(), columns := V1Map()
	For type0 in db.essences
		If V1InStr(vars.omnikey.item.name, type0)
			v_type := type0
	If !v_type
		Return
	For index, val in db.essences[v_type][tier].1
		left_column.Push(val)
	For index, val in db.essences[v_type][tier + 1].1
		left_column.Push(val)
	For index, val in db.essences[v_type][tier].2
		right_column.Push(val)
	For index, val in db.essences[v_type][tier + 1].2
		right_column.Push(val)
	If !widths.HasKey(v_type "_" tier)
		LLK_PanelDimensions(left_column, settings.general.fSize, &wColumn1, &height), LLK_PanelDimensions(right_column, settings.general.fSize, &wColumn2, &height), widths[v_type "_" tier] := V1Array(wColumn1, wColumn2)

	toggle := !toggle, v_GUI_name := "essences" toggle
	essences := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.essences.main, vars.hwnd.essences := V1Map("main", essences)

	For index, val in db.essences[v_type][tier].1
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Center Border 0x200  w" widths[v_type "_" tier].1 (A_Index = 1 ? " Section" : " xs Section"), LLK_HasVal(db.essences[v_type][tier + 1].1, val) && (check = val) ? val "`n" : val)
		columns[val] := 1
		If !Blank(LLK_HasVal(db.essences[v_type][tier + 1].1, val))
			vars.hwnd.essences[val] := hwnd
		LLKGui.Add(v_GUI_name, "Text", "Border BackgroundTrans ys w" widths[v_type "_" tier].2, " " db.essences[v_type][tier].2[index] (LLK_HasVal(db.essences[v_type][tier + 1].1, val) && (check = val) ? "`n " : ""))
		If !Blank(LLK_HasVal(db.essences[v_type][tier + 1].1, val)) && (check = val)
			LLKGui.Add(v_GUI_name, "Text", "Border xp wp wp hp cLime", " `n " db.essences[v_type][tier + 1].2[LLK_HasVal(db.essences[v_type][tier + 1].1, val)])
	}
	For index, val in db.essences[v_type][tier + 1].1
	{
		If columns[val]
			Continue
		LLKGui.Add(v_GUI_name, "Text", "xs Section Center Border 0x200 cLime w" widths[v_type "_" tier].1, val)
		LLKGui.Add(v_GUI_name, "Text", "Border BackgroundTrans ys cLime w" widths[v_type "_" tier].2, " " db.essences[v_type][tier + 1].2[index])
	}
	If WinExist("ahk_id " hwnd_old)
		EUI_Position(WinGetPos, &xPos, &yPos, , , "ahk_id " hwnd_old)
	Else
	{
		LLKGui.Show(v_GUI_name, "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &w, &h, "ahk_id " essences)
		xPos := (vars.general.xMouse + vars.monitor.w/100 + w - 1 > vars.monitor.x + vars.monitor.w - 1) ? vars.monitor.x + vars.monitor.w - w + 1 : vars.general.xMouse + vars.monitor.w/100
		yPos := (vars.general.yMouse - h/2 > vars.monitor.y + vars.monitor.h - 1) ? vars.monitor.y + vars.monitor.h - h + 1 : vars.general.yMouse - h/2
	}
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(essences, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Lab(mode := "", override := 0)
{
	global vars, settings, Json
	static toggle := 0

	check := ErrorLevel := step := pBitmap := lab_compass_json := roomname := pBitmap_copy := w := ""
	h := scale := dim := width := started := hwnd := file_missing := x := ""
	y := ""
	start := A_TickCount, check := LLK_HasVal(vars.hwnd.lab, vars.general.cMouse), control := V1SubStr(check, V1InStr(check, "_") + 1)
	While (mode = "override") && GetKeyState("LButton", "P") && (vars.lab.compass.rooms[control].name = vars.log.areaname)
		If (A_TickCount >= start + 250)
			vars.lab.rooms[vars.lab.room.1] := "", mode := "progress", override := control

	If (mode = "override")
		Return

	If !IsObject(vars.lab) || (mode = "init")
		vars.lab := V1Map("rooms", V1Array())

	If (mode = "link")
	{
		If GetKeyState(vars.hotkeys.tab, "P")
			LLK_ToolTip(Lang_Trans("global_releasekey") " " vars.hotkeys.tab, 0,,, "poelab"), vars.alarm.toggle := 0, LLK_Overlay(vars.hwnd.alarm.main, "destroy")
		ErrorLevel := !KeyWait(vars.hotkeys.tab)
		LLK_Overlay(vars.hwnd.tooltip_poelab, "destroy"), LLK_Overlay(vars.hwnd.lab.main, "destroy"), LLK_Overlay(vars.hwnd.lab.button, "destroy"), vars.lab.toggle := 0
		Run("https://www.poelab.com/")
		ErrorLevel := !WinWaitActive("ahk_group snipping_tools", , 0.5)
		ToolTip_Mouse("lab", 1)
	}

	If (mode = "import" || mode = "link")
	{
		ErrorLevel := !WinWaitNotActive("ahk_group poe_window", , 2)
		A_Clipboard := ""
		LLK_ToolTip("to support poelab, please consider disabling ad-block and leaving the site open in the background while running lab", 0, vars.client.x + vars.client.w/2, vars.client.y, "poelab_support", "Yellow",,,, 1,, 1, vars.client.w/4)
		While !WinActive("ahk_group poe_window")
		{
			If !step
				pBitmap := Gdip_CreateBitmapFromClipboard()
			If !step && (pBitmap > 0)
			{
				LLK_ToolTip(Lang_Trans("global_success"), 1.5,,,, "lime")
				A_Clipboard := "", vars.lab := V1Map("rooms", V1Array())
				ErrorLevel := EUI_Status(FileDelete, "img\lab compass.json")
				step := 1
			}
			If (step = 1) && V1InStr(A_Clipboard, "www.poelab.com") && V1InStr(A_Clipboard, ".json")
			{
				step := 2
				Try lab_compass_json := Json.Load(HTTPtoVar(A_Clipboard))
				If lab_compass_json.Count()
				{
					LLK_ToolTip(Lang_Trans("global_success"), 1.5,,,, "lime")
					Loop lab_compass_json.rooms.Count()
						roomname := lab_compass_json.rooms[A_Index].name, lab_compass_json.rooms[A_Index].name := Lang_Trans("lab_" roomname) ? Lang_Trans("lab_" roomname) : roomname
					ErrorLevel := EUI_Status(FileAppend, Json.Dump(lab_compass_json), "img\lab compass.json")
					vars.tooltip_mouse := ""
					Break
				}
				Run(A_Clipboard)
				Sleep(500)
				A_Clipboard := ""
			}
			If (step = 2) && V1InStr(A_Clipboard, "`"difficulty`":")
			{
				Try lab_compass_json := Json.Load(A_Clipboard)
				If lab_compass_json.Count()
				{
					LLK_ToolTip(Lang_Trans("global_success"), 1.5,,,, "lime")
					Loop lab_compass_json.rooms.Count()
						roomname := lab_compass_json.rooms[A_Index].name, lab_compass_json.rooms[A_Index].name := Lang_Trans("lab_" roomname) ? Lang_Trans("lab_" roomname) : roomname
					ErrorLevel := EUI_Status(FileAppend, Json.Dump(lab_compass_json), "img\lab compass.json")
					vars.tooltip_mouse := ""
					Break
				}
				Else LLK_ToolTip(Lang_Trans("global_fail"), 1.5,,,, "red")
				A_Clipboard := ""
			}
			Sleep(250)
		}
		ErrorLevel := !WinWaitActive("ahk_group poe_window")
		vars.tooltip[vars.hwnd.tooltip_poelab_support] := A_TickCount + 1000

		If !step
		{
			LLK_ToolTip(Lang_Trans("global_abort"), 1.5, vars.monitor.x + vars.client.xc, vars.monitor.y + vars.client.yc,, "red", settings.general.fSize + 8,,, 1), Gdip_DisposeImage(pBitmap)
			Return
		}
		pBitmap_copy := Gdip_CloneBitmapArea(pBitmap, 257, 42, 1175, 556,, 1), Gdip_DisposeImage(pBitmap)
		pBitmap := Gdip_ResizeBitmap(pBitmap_copy, vars.client.w * 53/128, 10000, 1, 7, 1)
		Gdip_SaveBitmapToFile(pBitmap, "img\lab.jpg", 100), Gdip_DisposeImage(pBitmap_copy), Gdip_DisposeImage(pBitmap)
		If vars.pics.lab.lab
			Gdip_DisposeImage(vars.pics.lab.lab), vars.pics.lab.lab := ""
		Return
	}

	If !FileExist("img\lab.jpg")
		ErrorLevel := EUI_Status(FileDelete, "img\lab compass.json")

	If !IsObject(vars.lab.compass) && FileExist("img\lab compass.json")
		vars.lab.compass := LLK_FileRead("img\lab compass.json"), vars.lab.compass := Json.Load(vars.lab.compass)
	If !vars.lab.scale
		pBitmap := Gdip_LoadImageFromFile("img\lab.jpg"), Gdip_GetImageDimensions(pBitmap, &w, &h), vars.lab.width := !w ? vars.client.w * 53/128 : w, vars.lab.height := !h ? (vars.client.w * 53/128)/2.112 : h, vars.lab.scale := vars.lab.width/1175, Gdip_DisposeImage(pBitmap)

	scale := vars.lab.scale, dim := 50 * scale, difficulties := V1Map(33, "normal", 55, "cruel", 68, "merciless", 75, "uber", 83, "uber"), text_height := dim/2
	If !vars.lab.custom_font
		vars.lab.custom_font := LLK_FontSizeGet(text_height, &width)

	If !vars.lab.rooms.Count()
	{
		If V1InStr(vars.log.areaID, "labyrinth_") && !V1InStr(vars.log.areaID, "airlock")
		{
			For index, room in vars.lab.compass.rooms
				If (room.name = vars.log.areaname)
				{
					vars.lab.room := V1Array(index, room.name), vars.lab.rooms[index] := V1Map("name", room.name, "seed", "")
					Break
				}
		}
		Else vars.lab.room := V1Array(1, vars.lab.compass.rooms.1.name), vars.lab.rooms.1 := V1Map("name", vars.lab.compass.rooms.1.name, "seed", "")
		started := 1, vars.lab.outdated := !Blank(vars.lab.compass.date) && (V1StrReplace(vars.lab.compass.date, "-") != V1SubStr(A_NowUTC, 1, 8)) ? 1 : 0
	}

	If (mode = "progress") && !started
	{
		vars.lab.room := V1Array(override ? override : vars.lab.exits.numbers[LLK_HasVal(vars.lab.exits.names, vars.log.areaname)], override ? vars.lab.compass.rooms[override].name : vars.lab.exits.names[LLK_HasVal(vars.lab.exits.names, vars.log.areaname)], vars.log.areaID)
		vars.lab.rooms[vars.lab.room.1] := V1Map("name", vars.log.areaname, "seed", vars.log.areaseed)
	}
	Else If (mode = "backtrack")
		vars.lab.room := V1Array(override, vars.lab.rooms[override].name)

	If (vars.lab.room.2 = "aspirant's trial")
		Loop vars.lab.compass.rooms.Count()
		{
			If (A_Index = vars.lab.room.1)
				Continue
			Else If (A_Index < vars.lab.room.1)
				vars.lab.rooms[A_Index] := V1Map("name", vars.lab.rooms[A_Index].name ? 1 : 0, "seed", vars.lab.rooms[A_Index].seed ? 1 : 0)
			Else vars.lab.rooms[A_Index] := ""
		}

	vars.lab.exits := V1Map("numbers", V1Array(), "names", V1Array())
	For dir, v_number in vars.lab.compass.rooms[vars.lab.room.1].exits
		vars.lab.exits.numbers.Push(v_number), vars.lab.exits.names.Push(vars.lab.compass.rooms[v_number].name)
	If mode && V1InStr("progress,init,backtrack", mode) && !GetKeyState(vars.hotkeys.tab, "P")
		Return

	toggle := !toggle, v_GUI_name := "lab_overlay" toggle
	v_lab := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" vars.lab.custom_font " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.lab.main, hwnd_old2 := vars.hwnd.lab.button, vars.hwnd.lab := V1Map("main", v_lab)

	If !IsObject(vars.pics.lab)
	{
		vars.pics.lab := V1Map()
		For index, val in V1Array("square_red_trans", "square_purple_trans", "square_green_trans", "square_trans", "lab1", "lab2", "lab3")
			vars.pics.lab[val] := LLK_ImageCache("img\GUI\" val ".png")
	}

	If vars.lab.outdated
	{
		LLKGui.Font(v_GUI_name, "s" LLK_FontSizeGet(vars.lab.height/8, &width))
		LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Center w" vars.lab.width " h" vars.lab.height, "`n`n" Lang_Trans("lab_outdated") "`n`n" Lang_Trans("lab_outdated", 2) " " vars.lab.compass.date "`n" Lang_Trans("lab_outdated", 3) " " V1SubStr(A_NowUTC, 1, 4) "-" V1SubStr(A_NowUTC, 5, 2) "-" V1SubStr(A_NowUTC, 7, 2))
		LLKGui.Font(v_GUI_name, "s" vars.lab.custom_font)
		LLKGui.Add(v_GUI_name, "Pic", "x0 y0 BackgroundTrans w" vars.lab.width " h" vars.lab.height, "HBitmap:*" vars.pics.lab.square_red_trans)
	}
	Else If !V1InStr(vars.log.areaID, "airlock") && !Blank(vars.lab.compass.difficulty) && (difficulties[vars.log.arealevel] != vars.lab.compass.difficulty)
	{
		LLKGui.Font(v_GUI_name, "s" LLK_FontSizeGet(vars.lab.height/8, &width))
		LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Center w" vars.lab.width " h" vars.lab.height, "`n`n" Lang_Trans("lab_mismatch") "`n`n" Lang_Trans("lab_outdated", 2) " " vars.lab.compass.difficulty "`n" Lang_Trans("lab_mismatch", 2) " " difficulties[vars.log.arealevel])
		LLKGui.Font(v_GUI_name, "s" vars.lab.custom_font)
		LLKGui.Add(v_GUI_name, "Pic", "x0 y0 BackgroundTrans w" vars.lab.width " h" vars.lab.height, "HBitmap:*" vars.pics.lab.square_red_trans)
		vars.lab.mismatch := 1
	}

	For index, room in vars.lab.compass.rooms
	{
		If V1InStr(vars.log.areaID, "airlock") || vars.lab.mismatch || vars.lab.outdated
			Continue
		If !Blank(LLK_HasVal(vars.lab.exits.numbers, index)) && (vars.lab.exits.numbers.Count() > 1) && !(vars.lab.room.2 = "aspirant's trial" && index > vars.lab.room.1) ;&& !(vars.lab.room.1 > index)
			LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Center x" . (room.x + 12) * scale - dim/2 " w" dim*2 " y" . (room.y + 48) * scale - text_height, V1SubStr(room.name, 1, 2) " " V1SubStr(room.name, V1InStr(room.name, " ") + 1, 2))
		If (vars.lab.room.1 = index)
			hwnd := LLKGui.Add(v_GUI_name, "Pic", "BackgroundTrans  x" . (room.x + 12) * scale " w" dim " h" dim " y" . (room.y + 48) * scale, "HBitmap:*" vars.pics.lab.square_purple_trans)
		Else If vars.lab.rooms[index].Count() && vars.lab.rooms[index].name
			hwnd := LLKGui.Add(v_GUI_name, "Pic", "BackgroundTrans  x" . (room.x + 12) * scale " w" dim " h" dim " y" . (room.y + 48) * scale, "HBitmap:*" vars.pics.lab.square_green_trans)
		Else hwnd := LLKGui.Add(v_GUI_name, "Pic", "BackgroundTrans  x" . (room.x + 12) * scale " w" dim " h" dim " y" . (room.y + 48) * scale, "HBitmap:*" vars.pics.lab.square_trans)
		vars.hwnd.lab["square_" index] := vars.hwnd.help_tooltips["lab_square" room.id] := hwnd
	}
	If FileExist("img\lab.jpg")
	{
		If !vars.pics.lab.lab
			vars.pics.lab.lab := LLK_ImageCache("img\lab.jpg")
		LLKGui.Add(v_GUI_name, "Pic", "x0 y0", "HBitmap:*" vars.pics.lab.lab)
	}
	Else
	{
		LLKGui.Font(v_GUI_name, "s" LLK_FontSizeGet(vars.lab.height/8, &width))
		LLKGui.Add(v_GUI_name, "Text", "x0 y0 Center 0x200 w" vars.client.w * 53/128 " h" . (vars.client.w * 53/128)/2.112, Lang_Trans("cheat_loaderror") " img\lab.jpg")
		LLKGui.Font(v_GUI_name, "s" vars.lab.custom_font)
		file_missing := 1
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " v_lab)
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + vars.client.xc - w/2 " y" vars.monitor.y + vars.monitor.h - h)
	EUI_Position(WinGetPos, &x, &y, , , "ahk_id " v_lab)

	GUI_name2 := "lab_button" toggle
	lab2 := LLKGui.New(GUI_name2, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(GUI_name2, "Black")
	LLKGui.Margin(GUI_name2, 0, 0)
	LLKGui.Font(GUI_name2, "s" vars.lab.custom_font " cWhite", vars.system.font)

	hwnd := LLKGui.Add(GUI_name2, "Pic", "h" dim*0.95 " w-1 ", "HBitmap:*" vars.pics.lab["lab" (file_missing || vars.lab.outdated || vars.lab.mismatch ? "3" : Blank(vars.lab.compass.difficulty) ? "2" : "1")])
	vars.hwnd.lab.button := lab2, vars.hwnd.help_tooltips["lab_button"] := hwnd
	LLKGui.Show(GUI_name2, "NA x" x " y" y)
	LLK_Overlay(v_lab, "show",, v_GUI_name), LLK_Overlay(lab2, "show",, GUI_name2)
	LLK_Overlay(hwnd_old, "destroy"), LLK_Overlay(hwnd_old2, "destroy")
}

Notepad(cHWND := "", v_hotkey := "", color := 0)
{
	global vars, settings
	static toggle := 0, hwnd_reminder := "", hwnd_reminder_edit := ""

	check_text := ErrorLevel := check := prev_color := parse := xWin := yWin := wWin := ""
	hWin := xMouse := yMouse := xPos := yPos := index := rgb_picked := refresh_widget := ""
	width := height := name := ini := v_error := x := y := w := ""
	h := x0 := y0 := w0 := h0 := wBox := hBox := w2 := ""
	hwndbar := handle := hwnd0 := hwnd01 := hwnd1 := hwnd11 := handle1 := size := ""
	If (cHWND = "save") ;save any changes made to a note
	{
		If Blank(vars.notepad.selected_entry)
			Return
		check_text := V1StrReplace(LLK_ControlGet(vars.hwnd.notepad.note), "&&", "&")
		While !Blank(check_text) && V1InStr(" `n", V1SubStr(check_text, 1, 1))
			check_text := V1SubStr(check_text, 2)
		While !Blank(check_text) && V1InStr(" `n", V1SubStr(check_text, 0))
			check_text := V1SubStr(check_text, 1, -1)
		check_text := V1StrReplace(check_text, "`n", "(n)")
		If (check_text != LLK_IniRead("ini" vars.poe_version "\qol tools.ini", "notepad", vars.notepad.selected_entry))
		{
			ErrorLevel := EUI_Status(IniWrite, "`"" check_text "`"", "ini" vars.poe_version "\qol tools.ini", "notepad", vars.notepad.selected_entry)
			vars.notepad.entries[vars.notepad.selected_entry] := V1StrReplace(check_text, "(n)", "`n")
			If vars.hwnd.notepad_widgets.HasKey(vars.notepad.selected_entry)
				Notepad_Widget(vars.notepad.selected_entry, 5, color)
		}
		Return
	}
	Else If (cHWND = "color")
	{
		A_Clipboard := ""
		SendInput("^{c}")
		ErrorLevel := !ClipWait(0.1)
		If !Blank(A_Clipboard)
		{
			check := LLK_InStrCount(A_Clipboard, "§")
			If check && ((check != 2) || V1SubStr(A_Clipboard, 1, 1) != "§")
			{
				LLK_ToolTip(Lang_Trans("global_error") ": §",,,,, "red"), A_Clipboard := ""
				Return
			}
			prev_color := V1InStr(A_Clipboard, "§") && V1InStr(A_Clipboard, ": ") ? V1SubStr(A_Clipboard, V1InStr(A_Clipboard, "§") + 1, 6): "", color := LLK_StringCase(RGB_Picker(prev_color))
			If !Blank(color)
			{
				Sleep(100)
				parse := A_Clipboard
				While (V1SubStr(parse, 1, 1) = " ")
					parse := V1SubStr(parse, 2)
				While (V1SubStr(parse, 0) = " ")
					parse := V1SubStr(parse, 1, -1)
				If (V1SubStr(parse, 1, 1) = "§")
					A_Clipboard := V1StrReplace(A_Clipboard, V1SubStr(parse, 1, 9)), A_Clipboard := V1StrReplace(A_Clipboard, "§"), parse := V1SubStr(parse, 10, -1)
				If (color != prev_color)
					A_Clipboard := V1StrReplace(A_Clipboard, parse, "§" color ": " V1StrReplace(parse, "`r`n", "§`r`n§" color ": ") "§")
				SendInput("^{v}")
				Sleep(100)
				Notepad("save",, 1)
			}
		}
		Return
	}

	start := A_TickCount, check := LLK_HasVal(vars.hwnd.notepad, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), sum_height := 0, max_width := vars.monitor.w*0.9, max_height := vars.monitor.h*0.9

	If (check = "winbar")
	{
		start := A_TickCount
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.notepad.main)
		MouseGetPos(&xMouse, &yMouse)
		While GetKeyState("LButton", "P")
		{
			LLK_Drag(wWin, hWin, &xPos, &yPos, 1,,, xMouse - xWin, yMouse - yWin, 1)
			Sleep(1)
		}
		vars.general.drag := 0
		If !Blank(yPos)
			vars.notepad.x := xPos, vars.notepad.y := yPos
		Return
	}
	Else If V1InStr(check, "color_")
	{
		index := V1InStr(check, "textcolor_") ? 1 : 2
		If (vars.system.click = 1)
			rgb_picked := RGB_Picker(vars.notepad.settings[control][index])
		If (vars.system.click = 1) && Blank(rgb_picked)
			Return
		Else vars.notepad.settings[control][index] := (vars.system.click = 1) ? rgb_picked : ""
		ErrorLevel := EUI_Status(IniWrite, (vars.notepad.settings[control].1 = settings.notepad.color ? "" : vars.notepad.settings[control].1) "|" (vars.notepad.settings[control].2 = settings.notepad.color1 ? "" : vars.notepad.settings[control].2), "ini" vars.poe_version "\qol tools.ini", "notepad tab settings", control)
		Notepad("save"), refresh_widget := vars.hwnd.notepad_widgets.HasKey(control) ? 1 : 0
	}
	Else If (A_Gui = "notepad_reminder")
	{
		Notepad_Widget(LLK_ControlGet(hwnd_reminder_edit), -1)
		LLKGui.Destroy("notepad_reminder")
		EUI_Status(WinActivate, "ahk_group poe_window")
		Return
	}
	Else If (cHWND = "quick")
	{
		If !WinExist("ahk_id " vars.hwnd.notepad_widgets.notepad_reminder_feature)
		{
			hwnd_reminder := LLKGui.New("notepad_reminder", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border ", "LLK-UI: notepad reminder")
			LLKGui.Color("notepad_reminder", "Black")
			LLKGui.Margin("notepad_reminder", settings.general.fWidth/2, settings.general.fWidth/2)
			LLKGui.Font("notepad_reminder", "s" settings.general.fSize - 2 " cWhite", vars.system.font)

			LLKGui.Add("notepad_reminder", "Text", "Section", "quick-note:")
			hwnd_reminder_edit := LLKGui.Add("notepad_reminder", "Edit", "xs cBlack r1  w" settings.general.fWidth*25)
			LLKGui.Add("notepad_reminder", "Button", "Default Hidden xp yp wp hp gNotepad")
			LLKGui.Show("notepad_reminder", "NA x10000 y10000")
			EUI_Position(WinGetPos, , , &width, &height, "ahk_id " hwnd_reminder)
			LLKGui.Show("notepad_reminder", "x" vars.monitor.x + vars.client.xc - width/2 " y" vars.monitor.y + vars.client.yc - height/2)
			vars.system.click := 1
			While WinActive("ahk_id " hwnd_reminder)
				Sleep(10)
			If WinExist("ahk_id " hwnd_reminder)
				LLKGui.Destroy("notepad_reminder")
		}
		Else LLK_Overlay(vars.hwnd.notepad_widgets.notepad_reminder_feature, "destroy"), vars.hwnd.notepad_widgets.Delete("notepad_reminder_feature")
		EUI_Status(WinActivate, "ahk_group poe_window")
		Return
	}
	Else If (check = "winx") || (cHWND = "open") && WinExist("ahk_id " vars.hwnd.notepad.main)
	{
		ErrorLevel := !KeyWait("LButton")
		Notepad("save"), LLK_Overlay(vars.hwnd.notepad.main, "destroy"), vars.hwnd.notepad.main := ""
		Return
	}
	Else If (check = "add")
	{
		name := LLK_ControlGet(vars.hwnd.notepad.name), ini := LLK_IniRead("ini" vars.poe_version "\qol tools.ini", "notepad")
		While (V1SubStr(name, 1, 1) = " ")
			name := V1SubStr(name, 2)
		While (V1SubStr(name, 0) = " ")
			name := V1SubStr(name, 1, -1)
		Loop Parse name
			v_error := V1InStr("[=]", A_LoopField) ? Lang_Trans("global_errorname", 5) . "[=]" : v_error
		If V1InStr(ini, "`n" name "=")
			v_error := Lang_Trans("global_errorname", 4)
		If Blank(name) || v_error
		{
			EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.notepad.name)
			LLK_ToolTip(Lang_Trans("global_errorname", 2) . (v_error ? ":`n" v_error : ""), v_error ? 2 : 1, x, y + h,, "red")
			Return
		}
		Notepad("save"), vars.notepad.selected_entry := name
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\qol tools.ini", "notepad", name)
	}
	Else If V1InStr(check, "select_")
	{
		start := A_TickCount
		While GetKeyState("LButton", "P")
			If (A_TickCount >= start + 200)
			{
				Notepad("save"), Notepad_Widget(control)
				ErrorLevel := !KeyWait("LButton")
				EUI_Status(WinActivate, "ahk_group poe_window")
				Return
			}
		If (v_hotkey = 2 || vars.system.click = 2)
		{
			If LLK_Progress(vars.hwnd.notepad["delbar_" control], "RButton")
			{
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\qol tools.ini", "notepad", control)
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\qol tools.ini", "notepad tab settings", control)
				vars.notepad.selected_entry := (control = vars.notepad.selected_entry) ? "" : vars.notepad.selected_entry
				If vars.hwnd.notepad_widgets.HasKey(control)
					LLK_Overlay(vars.hwnd.notepad_widgets[control], "destroy"), vars.hwnd.notepad_widgets.Delete(control)
				ErrorLevel := !KeyWait("RButton")
			}
			Else Return
		}
		If !Blank(vars.notepad.selected_entry)
			Notepad("save")
		vars.notepad.selected_entry := (v_hotkey = 1 || vars.system.click = 1) ? control : vars.notepad.selected_entry
	}
	Else If (check = "drag")
	{
		EUI_Position(WinGetPos, &x0, &y0, &w0, &h0, "ahk_id " vars.hwnd.notepad.note)
		Notepad("save")
		While GetKeyState("LButton", "P")
		{
			MouseGetPos(&xMouse, &yMouse)
			wBox := (xMouse - x0 < settings.general.fWidth*20) ? settings.general.fWidth*20 : (xMouse - x0 > max_width) ? max_width : xMouse - x0
			hBox := (yMouse - y0 < settings.general.fWidth*30) ? settings.general.fWidth*30 : (yMouse - y0 > max_height) ? max_height : yMouse - y0
			Sleep(10)
		}
	}
	wBox := !wBox ? settings.notepad.fWidth*20 : wBox, hBox := !hBox ? settings.notepad.fWidth*30 : hBox
	toggle := !toggle, v_GUI_name := "notepad" toggle
	v_notepad := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.general.fWidth/2, settings.general.fWidth/2)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.notepad.main, vars.hwnd.notepad := V1Map("main", v_notepad)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Section  Center Border gNotepad", "exile ui: notepad")
	vars.hwnd.notepad.winbar := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1  Center Border gNotepad w" settings.general.fWidth*2, "x")
	vars.hwnd.notepad.winx := hwnd

	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
	LLKGui.Add(v_GUI_name, "Text", "xs Section Hidden Border cBlack x" settings.general.fWidth/2, "  ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Hidden Border  cBlack", "  ")
	EUI_Position(ControlGetPos, , , &w2, , hwnd)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 BackgroundTrans ", Lang_Trans("notepad_add") " ")
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
	EUI_Position(ControlGetPos, , , &w, , hwnd)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys x+-1 r1 cBlack  w" wBox)
	vars.hwnd.notepad.name := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Button", "xp yp wp hp Hidden Default gNotepad ", "OK")
	vars.hwnd.notepad.add := hwnd
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)

	Notepad_Reload(), check := 0, entry_count := 0
	For entry, text in vars.notepad.entries
	{
		If (entry = "notepad_reminder_feature")
			Continue
		entry_count += 1, vars.notepad.selected_entry .= (entry_count = 1 && Blank(vars.notepad.selected_entry)) ? entry : ""
		If (vars.notepad.selected_entry = entry)
			LLKGui.Font(v_GUI_name, "underline")
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xs w" w . (entry_count = 1 ? " Section" : " y+-1") " BackgroundTrans Border Center  gNotepad c" vars.notepad.settings[entry].1, V1StrReplace(entry, "&", "&&"))
		EUI_Position(ControlGetPos, , , , &h, hwnd)
		If (vars.notepad.selected_entry = entry)
			LLKGui.Font(v_GUI_name, "norm")
		hwndbar := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Range0-500 Background" vars.notepad.settings[entry].2 " c" vars.notepad.settings[entry].1, 0)
		vars.hwnd.notepad["select_" entry] := hwnd, sum_height += h - 1, vars.hwnd.notepad["delbar_" entry] := vars.hwnd.help_tooltips["notepad_widget" handle] := hwndbar
		hwnd0 := LLKGui.Add(v_GUI_name, "Text", "x+-1 hp Border BackgroundTrans  gNotepad", "  ")
		hwnd01 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack  c" vars.notepad.settings[entry].1, 100)
		hwnd1 := LLKGui.Add(v_GUI_name, "Text", "x+-1 hp Border BackgroundTrans  gNotepad", "  ")
		hwnd11 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack  c" vars.notepad.settings[entry].2, 100)
		vars.hwnd.notepad["textcolor_" entry] := hwnd0, vars.hwnd.notepad["textcolor_" entry "_bar"] := vars.hwnd.help_tooltips["notepad_colors" handle] := hwnd01, check += !Blank(text) ? 1 : 0
		vars.hwnd.notepad["backcolor_" entry] := hwnd1, vars.hwnd.notepad["backcolor_" entry "_bar"] := vars.hwnd.help_tooltips["notepad_colors1" handle] := hwnd11, handle1 := handle "|", handle .= "|"
	}
	If (sum_height)
	{
		hwnd0 := LLKGui.Add(v_GUI_name, "Text", "xs Center BackgroundTrans  w" w + 2 * w2 - 2, Lang_Trans("notepad_howto"))
		EUI_Position(ControlGetPos, , , , &h0, hwnd0)
		LLKGui.Font(v_GUI_name, "s" settings.notepad.fSize)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys x+-1 cBlack -Wrap Multi Hidden " . (Blank(vars.notepad.entries[vars.notepad.selected_entry]) ? " w" wBox : ""), vars.notepad.entries[vars.notepad.selected_entry])
		EUI_Position(ControlGetPos, , , &w, &h, hwnd)
		w := (w < wBox) ? wBox : (w > max_width) ? max_width : w, sum_height += h0 - 1
		h := (h < hBox) ? hBox : (h > max_height) ? max_height : h
		EUI_Status(ControlMove, , , w, , vars.hwnd.notepad.name)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "xp yp cBlack -Wrap Multi  w" w " h" h, vars.notepad.entries[vars.notepad.selected_entry])
		vars.hwnd.help_tooltips["notepad_widget help"] := hwnd0, vars.hwnd.notepad.note := hwnd, size := settings.general.fWidth/2
		EUI_Position(ControlGetPos, &x, &y, &w, &h, hwnd)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "x" x + w - 1 " y" y + h - 1 " w" size " h" size " BackgroundWhite  gNotepad BackgroundTrans", "")
		vars.hwnd.notepad.drag := hwnd
		LLKGui.Add(v_GUI_name, "Progress", "x" x + w - 1 " y" y + h - 1 " w" size " h" size " BackgroundWhite", 0)
		LLKGui.Margin(v_GUI_name, 0, 0)
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000 AutoSize")
	EUI_Status(ControlFocus, vars.hwnd.notepad.winbar)
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " v_notepad)
	vars.notepad.w := w, vars.notepad.h := h
	EUI_Status(ControlMove, , , w - settings.general.fWidth*2 + 1, , vars.hwnd.notepad.winbar)
	EUI_Status(ControlMove, w - settings.general.fWidth*2, , , , vars.hwnd.notepad.winx)
	Sleep(50)
	xPos := Blank(vars.notepad.x) ? vars.monitor.x + vars.client.xc - w/2 : (vars.notepad.x + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w : vars.notepad.x
	yPos := Blank(vars.notepad.y) ? vars.monitor.y + vars.client.yc - h/2 : (vars.notepad.y + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : vars.notepad.y
	Gui_CheckBounds(&xPos, &yPos, w, h)
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(v_notepad, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	If refresh_widget
		Notepad_Widget(control)
}

Notepad_Reload()
{
	global vars, settings
	static skip := V1Array("font-color", "font-size", "button-offset", "x-coordinate button", "y-coordinate button", "transparency", "x-coordinate quicknote", "y-coordinate quicknote", "background color")

	check := ""
	vars.notepad.entries := V1Map("notepad_reminder_feature", vars.notepad.entries.notepad_reminder_feature), vars.notepad.settings := V1Map()
	ini := IniBatchRead("ini" vars.poe_version "\qol tools.ini", "notepad"), ini1 := IniBatchRead("ini" vars.poe_version "\qol tools.ini", "notepad tab settings")
	For key, val in ini.notepad
	{
		val := V1StrReplace(val, "(n)", "`n")
		If LLK_HasVal(skip, key)
			Continue
		vars.notepad.entries[key] := val, vars.notepad.settings[key] := V1Split(!Blank(check := ini1["notepad tab settings"][key]) ? check : settings.notepad.color "|" settings.notepad.color1, "|")
		Loop 2
			If Blank(vars.notepad.settings[key][A_Index])
				vars.notepad.settings[key][A_Index] := settings.notepad["color" (A_Index = 1 ? "" : "1")]
	}
}

Notepad_Widget(tab, mode := 0, color := 0)
{
	global vars, settings
	static toggle := 0, reminder_text := ""

	width := height := start := ErrorLevel := longpress := parse_name := page := pages := ""
	multi := style := segment := colon := rgb := v_continue := w := h := ""
	x := y := xPos := yPos := ""
	If (mode = -1)
	{
		If Blank(tab)
			Return
		reminder_text := tab, tab := "notepad_reminder_feature"
		If !IsObject(vars.notepad.entries)
			vars.notepad.entries := V1Map()
		LLK_PanelDimensions(V1Array(reminder_text), settings.notepad.fSize, &width, &height)
		vars.notepad.entries[tab] := reminder_text, vars.notepad_widgets[tab] := V1Map("x", Blank(settings.notepad.xQuickNote) ? vars.client.xc - width/2 + 1 : settings.notepad.xQuickNote, "y", Blank(settings.notepad.yQuickNote) ? vars.client.y - vars.monitor.y : settings.notepad.yQuickNote)
	}
	Else
	{
		If Blank(vars.notepad.entries[tab]) && A_Gui
		{
			LLK_ToolTip(Lang_Trans("cheat_entrynotext", 1, V1Array(V1StrReplace(tab, "&", "&&"))), 2,,,, "Red")
			Return
		}
		If (mode = 2) && GetKeyState("LButton", "P") ;prevent widget destruction while dragging
			Return
		start := A_TickCount
		If (mode = 2)
		{
			ErrorLevel := !KeyWait("RButton")
			LLK_Overlay(vars.hwnd.notepad_widgets[tab], "destroy"), vars.hwnd.notepad_widgets.Delete(tab)
			Return
		}

		If (mode != 5) ;mode 5 is used to refresh a widget whenever the text in the corresponding tab is changed
		{
			longpress := V1InStr(A_Gui, "notepad") ? 1 : 0
			While GetKeyState("LButton", "P") && !longpress
				If (A_TickCount >= start + 200)
					longpress := 1
		}

		If V1InStr(vars.notepad.entries[tab], "`n#`n") && (mode = 4)
			vars.notepad_widgets[tab].page += (vars.notepad_widgets[tab].page != vars.notepad_widgets[tab].text.Count()) ? 1 : 0, mode := 0
		Else If V1InStr(vars.notepad.entries[tab], "`n#`n") && (mode = 3)
			vars.notepad_widgets[tab].page -= (vars.notepad_widgets[tab].page > 1) ? 1 : 0, mode := 0
		Else If !A_Gui && !longpress && !color
			Return

		If V1InStr(vars.notepad.entries[tab], "`n#`n") && (V1InStr(A_Gui, "notepad") || color)
		{
			vars.notepad_widgets[tab] := V1Map("text", V1Array(), "page", (vars.notepad_widgets[tab].page ? vars.notepad_widgets[tab].page : "1"), "x", vars.notepad_widgets[tab].x, "y", vars.notepad_widgets[tab].y)
			Loop Parse V1StrReplace(vars.notepad.entries[tab], "`n#`n", "¢"), "¢", "`r`n"
				vars.notepad_widgets[tab].text.Push(A_LoopField)
			vars.notepad_widgets[tab].page := (vars.notepad_widgets[tab].page > vars.notepad_widgets[tab].text.Count()) ? vars.notepad_widgets[tab].text.Count() : vars.notepad_widgets[tab].page
		}
		Else If !V1InStr(vars.notepad.entries[tab], "`n#`n") && V1InStr(A_Gui, "notepad")
			vars.notepad_widgets[tab].Delete("text") ;simply delete this key in case a scrollable widget turns into a regular one
	}

	Loop Parse tab
		parse_name .= LLK_IsType(A_LoopField, "alnum") ? A_LoopField : "_"
	toggle := !toggle, v_GUI_name := "widget_" V1StrReplace(parse_name, " ", "_") . toggle
	widget := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 " . (vars.notepad.toggle ? "" : " +E0x20"))
	LLKGui.Color(v_GUI_name, (tab = "notepad_reminder_feature") ? "White" : vars.notepad.settings[tab].2)
	LLKGui.Margin(v_GUI_name, settings.notepad.fWidth/2, 0)
	LLKGui.Font(v_GUI_name, "s" settings.notepad.fSize " c" (tab = "notepad_reminder_feature" ? "Red" : vars.notepad.settings[tab].1), vars.system.font)
	hwnd_old := vars.hwnd.notepad_widgets[tab], vars.hwnd.notepad_widgets[tab] := widget
	If (V1InStr(A_Gui, "notepad") || mode = 1)
		LLK_Overlay(hwnd_old, "destroy")

	If IsObject(vars.notepad_widgets[tab].text)
	{
		page := vars.notepad_widgets[tab].page, pages := vars.notepad_widgets[tab].text.Count(), multi := 1
		LLKGui.Add(v_GUI_name, "Text", "Section", V1StrReplace(tab, "&", "&&") " (" page "/" pages "):") ;StrReplace(vars.notepad_widgets[tab].text[page], "&", "&&")
	}

	If (tab = "notepad_reminder_feature")
		LLKGui.Add(v_GUI_name, "Text", "Section cRed", V1StrReplace(vars.notepad.entries[tab], "&", "&&"))
	Else
	{
		Loop Parse multi ? V1StrReplace(vars.notepad_widgets[tab].text[page], "&", "&&") : V1StrReplace(vars.notepad.entries[tab], "&", "&&"), "`n"
		{
			style := "xs Section y+0", segment := color := colon := rgb := ""
			If V1InStr(A_LoopField, "§",, 2) && (V1SubStr(A_LoopField, V1InStr(A_LoopField, "§") + 7, 2) = ": ")
			{
				Loop Parse A_LoopField
				{
					v_continue := 0
					If (A_LoopField = "§") && Blank(color)
					{
						If !Blank(segment)
						{
							LLKGui.Add(v_GUI_name, "Text", style, segment)
							style := "ys x+0"
						}
						color := "start", segment := "", v_continue := rgb := 1
					}
					Else If (A_LoopField = "§")
					{
						LLKGui.Add(v_GUI_name, "Text", style " c" color, segment)
						style := "ys x+0", color := segment := colon := rgb := "", v_continue := 1
					}
					Else If (color = "start") || !Blank(color) && (StrLen(color) < 6)
						color := (color = "start") ? A_LoopField : color . A_LoopField, v_continue := 1
					Else If !colon && rgb && (A_LoopField = ":")
						colon := A_Index
					If v_continue || colon && LLK_IsBetween(A_Index, colon, colon + 1)
						Continue
					segment .= A_LoopField
				}
			}
			Else segment := A_LoopField
			If !Blank(segment)
				LLKGui.Add(v_GUI_name, "Text", style, segment)
		}
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " widget)
	While longpress && (V1InStr(A_Gui, "notepad") || mode = 1) && GetKeyState("LButton", "P")
	{
		LLK_Drag(w, h, &x, &y,, v_GUI_name, 1)
		Sleep(1)
	}
	vars.general.drag := 0
	If longpress && (tab = "notepad_reminder_feature") && !Blank(y)
	{
		settings.notepad.xQuickNote := x, settings.notepad.yQuickNote := y
		ErrorLevel := EUI_Status(IniWrite, x, "ini" vars.poe_version "\qol tools.ini", "notepad", "x-coordinate quicknote")
		ErrorLevel := EUI_Status(IniWrite, y, "ini" vars.poe_version "\qol tools.ini", "notepad", "y-coordinate quicknote")
	}

	If !vars.notepad.toggle && (tab != "notepad_reminder_feature")
		EUI_Status(WinSetTransparent, 50 * settings.notepad.trans, "ahk_id " widget)
	If !IsObject(vars.notepad_widgets[tab])
		vars.notepad_widgets[tab] := V1Map()
	If !Blank(y)
		vars.notepad_widgets[tab].x := x, vars.notepad_widgets[tab].y := y

	xPos := Blank(vars.notepad_widgets[tab].x) ? vars.client.xc - w/2 + 1 : vars.notepad_widgets[tab].x, xPos := (xPos >= vars.monitor.w / 2) ? xPos - w + 1 : xPos
	yPos := vars.notepad_widgets[tab].y, yPos := (yPos >= vars.monitor.h / 2) ? yPos - h + 1 : yPos
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + xPos " y" vars.monitor.y + yPos)
	LLK_Overlay(widget, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

QuickPoB(cHWND := "")
{
	global vars, settings

	check := ErrorLevel := xWin := yWin := wWin := hWin := xMouse := yMouse := ""
	xPos := yPos := trade := long_press := win_title := v_tooltip := hwnd_pob := style := ""
	bmp := ""
	check := LLK_HasVal(vars.hwnd.quickpob, cHWND,,,, 1), control := LLK_HasVal(vars.hwnd.quickpob[check], cHWND)
	If check
	{
		ErrorLevel := !KeyWait("RButton")
		If (vars.system.click = 2)
		{
			For iHBM, HBM in vars.hwnd.quickpob[check].data.HBMs
				DeleteObject(HBM)
			LLK_Overlay(vars.hwnd.quickpob[check].main, "destroy"), vars.hwnd.quickpob.Delete(check)
		}
		Else If (control != "header")
		{
			EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " Gui_HWND(A_GUI))
			MouseGetPos(&xMouse, &yMouse)
			While GetKeyState("LButton", "P")
			{
				LLK_Drag(wWin, hWin, &xPos, &yPos, 1, A_Gui,, xMouse - xWin, yMouse - yWin)
				Sleep(15)
			}
			vars.general.drag := 0
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		}
		Else QuickPob_Gui("toggle", Gui_HWND(A_Gui))
		Return
	}

	If !IsObject(vars.quickpob)
		vars.quickpob := V1Map()

	v_hotkey := settings.quickpob.hotkey
	pob_windows := EUI_Value(WinGetCount, "ahk_exe " settings.quickpob.exe.2)
	If (pob_windows > 1)
		LLK_ToolTip(Lang_Trans("quickpob_multi"), 2,,,, "Red")
	Else If !pob_windows && (!settings.quickpob.exe.1 || !FileExist(settings.quickpob.exe.1))
		LLK_ToolTip(Lang_Trans("m_qol_quickpob") . Lang_Trans("global_colon") "`n" Lang_Trans("global_setup", 2), 1.5,,,, "Red")
	Else
	{
		A_Clipboard := ""
		If (trade := Screenchecks_ImageSearch("tradesearch"))
			Click()
		Else SendInput("^{c}")

		ErrorLevel := !ClipWait(0.1)
		If !A_Clipboard
		{
			LLK_ToolTip(Lang_Trans("m_qol_quickpob") . Lang_Trans("global_colon") "`n" Lang_Trans("omnikey_copyfail"), 1.5,,,, "FF8000")
			ErrorLevel := !KeyWait(v_hotkey)
			Return
		}

		ErrorLevel := !KeyWait(v_hotkey, "T0.2")
		If (long_press := ErrorLevel)
		{
			LLK_ToolTip(Lang_Trans("global_ok"),,,,, "Lime")
			ErrorLevel := !KeyWait(v_hotkey)
		}
		Else If !settings.quickpob.snip_offset
		{
			LLK_ToolTip(Lang_Trans("m_qol_quickpob") . Lang_Trans("global_colon") "`n" Lang_Trans("global_setup", 2), 1.5,,,, "Red")
			ErrorLevel := !KeyWait(v_hotkey)
			Return
		}
		Else If V1RegExMatch(A_Clipboard, "i)" Lang_Trans("items_rarity") ".*" Lang_Trans("items_normal"))
		{
			LLK_ToolTip(LLK_StringCase(Lang_Trans("m_qol_quickpob") . Lang_Trans("global_colon") "`n" Lang_Trans("iteminfo_unsupported") " " Lang_Trans("system_parenthesis") . Lang_Trans("items_normal") . Lang_Trans("system_parenthesis", 2)), 2,,,, "FF8000")
			ErrorLevel := !KeyWait(v_hotkey)
			Return
		}

		If !WinExist("ahk_exe " settings.quickpob.exe.2)
		{
			Run(settings.quickpob.exe.1)
			ErrorLevel := !WinWait("ahk_exe " settings.quickpob.exe.2, , 2)
			vars.quickpob.error := ErrorLevel
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)

			If !vars.quickpob.error
			{
				win_title := EUI_Value(WinGetTitle, "ahk_exe " settings.quickpob.exe.2)
				While V1RegExMatch(win_title, "i)^path.of.building" (vars.poe_version ? ".\(poe2\)" : "") "$")
				{
					If (A_Index = 1)
						LLK_ToolTip(Lang_Trans("quickpob_loading") "`n" Lang_Trans("omnikey_escape"), 0,,, "quickpobwait", "Yellow"), vars.quickpob.pending := 1
					If vars.quickpob.error && !v_tooltip
						LLK_Overlay(vars.hwnd.tooltip_quickpobwait, "destroy"), v_tooltip := 1
					If (A_Index = 100)
					{
						vars.quickpob.error := 3
						Break
					}
					Sleep(100)
					win_title := EUI_Value(WinGetTitle, "ahk_exe " settings.quickpob.exe.2)
				}
				LLK_Overlay(vars.hwnd.tooltip_quickpobwait, "destroy")
			}
		}

		If !vars.quickpob.error && WinExist("ahk_exe " settings.quickpob.exe.2)
		{
			vars.quickpob.hwnd_pob := hwnd_pob := WinExist("ahk_exe " settings.quickpob.exe.2)
			style := EUI_Value(WinGetExStyle, "ahk_id " hwnd_pob)
			If !long_press
			{
				vars.quickpob.in_progress := vars.quickpob.style := 1
				If !(style & 0x80)
					EUI_Status(WinSetExStyle, "+0x80", "ahk_id " hwnd_pob)
				EUI_Status(WinSetTransparent, 1, "ahk_id " hwnd_pob)
			}
			Else
			{
				vars.quickpob.style := 0
				EUI_Status(WinSetExStyle, "-0x80", "ahk_id " hwnd_pob) ;redundant in some cases but also serves as a "ready-check" for instances where PoB is still booting up
			}

			EUI_Status(WinActivate, "ahk_id " hwnd_pob)
			ErrorLevel := !WinWaitActive("ahk_id " hwnd_pob)
			SendEvent("{Control down}")
			SendEvent("{Blind}{3}{v}")
			SendEvent("{Control up}")

			If !long_press
			{
				MouseGetPos(&xMouse, &yMouse)
				MouseMove(vars.monitor.x + vars.monitor.w, vars.monitor.y + 1.1*vars.system.caption, 0)
				SendEvent("{Blind}{PgDn}{PgDn}{PgDn}{PgDn}")
				bmp := Gdip_BitmapFromHWND(hwnd_pob, 1)
				MouseMove(xMouse, yMouse, 0)
				QuickPoB_Gui(bmp)
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				EUI_Status(WinMoveBottom, "ahk_id " hwnd_pob)
				EUI_Status(WinSetTransparent, "Off", "ahk_id " hwnd_pob)
			}
		}
		Else
		{
			If WinExist("ahk_exe " settings.quickpob.exe.2)
				EUI_Status(WinClose, "ahk_exe " settings.quickpob.exe.2)
			LLK_ToolTip(Lang_Trans("quickpob_fail", vars.quickpob.error), 2,,,, "Red")
		}
	}
	vars.quickpob.pending := vars.quickpob.error := 0
	ErrorLevel := !KeyWait(v_hotkey)
	vars.quickpob.in_progress := 0
}

QuickPoB_Gui(mode := "", v_gui_hwnd := "")
{
	global vars, settings
	static bg_colors := V1Map(), bg_colors2 := V1Map()

	bmp := hwnd_pob := compact := count := width := height := offset := bmp_crop := ""
	pEffect := color := row := target_color := yMin := yMax := xMax := prev := ""
	color2 := bottom_edge := yCalcs_check := outer := pixel_check := pixels := hHeader := yCalcs := ""
	HBMs := crop := v_gui_name := gui_index := gui_toggle := guiPos := hwnd_old := hwnd := ""
	xWin := yWin := wWin := hWin := xPos := yPos := ""
	If (mode = "flush")
	{
		bg_colors := V1Map(), bg_colors2 := V1Map()
		Return
	}
	Else If (mode != "toggle")
		bmp := mode

	If !IsObject(vars.hwnd.quickpob)
		vars.hwnd.quickpob := V1Array(), vars.hwnd.quickpob.0 := ""

	If (mode != "toggle")
	{
		hwnd_pob := vars.quickpob.hwnd_pob
		If (vars.hwnd.quickpob.Count() = 1)
			compact := (settings.quickpob.mode = "compact")
		Else Loop (count := Max(vars.hwnd.quickpob.MaxIndex(), vars.hwnd.quickpob.Count()))
			If IsObject(vars.hwnd.quickpob[count - A_Index].data)
			{
				compact := vars.hwnd.quickpob[count - A_Index].data.compact
				Break
			}
		If V1RegExMatch(A_Clipboard, "i)" Lang_Trans("items_class") ".*" Lang_Trans("items_class_rings"))
			compact := 0

		Gdip_GetImageDimensions(bmp, &width, &height), offset := settings.quickpob.snip_offset
		bmp_crop := Gdip_CloneBitmapArea(bmp, offset - 1, height//20, (width := width - offset + 1), (height := height - height//20),, 1), Gdip_DisposeBitmap(bmp), bmp := bmp_crop
		pEffect := Gdip_CreateEffect(5, 0, 10), Gdip_BitmapApplyEffect(bmp, pEffect), Gdip_DisposeEffect(pEffect)

		If !bg_colors.Count()
			Loop height
				color := Gdip_GetPixelColor(bmp, 0, A_Index - 1, 4), bg_colors[color] := 1

		Loop height
		{
			row := height - A_Index, color := Gdip_GetPixelColor(bmp, 1, row, 4)
			If bg_colors[color]
				If !target_color
					Continue
				Else
				{
					yMin := row + 1
					Break
				}

			If !target_color
				target_color := color, yMax := row

			If !xMax
				Loop width
				{
					prev := color2, color2 := Gdip_GetPixelColor(bmp, A_Index + 1, row, 4)
					If (bottom_edge = "frame") && (color2 != target_color) || (bottom_edge = "cropped") && (color2 != target_color) && (prev = target_color)
						xMax := A_Index - 1
					If xMax
						Break
					Else If !bottom_edge
						bottom_edge := (Gdip_GetPixelColor(bmp, 20, row, 4) = target_color ? "frame" : "cropped")
				}
		}

		width := (xMax ? xMax + 1 : width), height := (yMin && yMax ? yMax - yMin + 1 : height), yCalcs_check := V1Map()
		bmp_crop := Gdip_CloneBitmapArea(bmp, 1, yMin, width, height,, 1), Gdip_DisposeBitmap(bmp), bmp := bmp_crop
		Loop height
		{
			outer := A_Index, pixel_check := 0, pixels := V1Map()
			If !bg_colors2.Count() && (Gdip_GetPixelColor(bmp, width//2, height - A_Index, 4) != target_color)
			{
				Loop width
					bg_colors2[Gdip_GetPixelColor(bmp, A_Index - 1, height - outer, 4)] := 1
				bg_colors2.Delete(target_color)
			}
			If !hHeader && bg_colors2.Count()
			{
				Loop width
				{
					If !bg_colors2[(color := Gdip_GetPixelColor(bmp, A_Index - 1, outer - 1, 4))] && (color != target_color)
						Break
					Else pixel_check += 1, pixels[color] := 1
				}
				If (pixel_check = width) && (pixels.Count() > 1)
					hHeader := outer - 1
			}
			If !yCalcs
				Loop width//2
					If yCalcs
						Break
					Else If !bg_colors2[(color := Gdip_GetPixelColor(bmp, A_Index - 1, height - outer, 4))] && V1InStr(color, V1SubStr(color, 1, 2),,, 3)
						yCalcs := height - outer + 1
					Else If (color != target_color)
						yCalcs_check[color] := 1
		}
		If (yCalcs_check.Count() = 1)
			yCalcs := 0

		HBMs := V1Array()
		If hHeader
		{
			crop := Gdip_CloneBitmapArea(bmp, 0, 0, width, hHeader), HBMs.1 := Gdip_CreateHBITMAPFromBitmap(crop), Gdip_DisposeBitmap(crop)
			crop := Gdip_CloneBitmapArea(bmp, 0, hHeader, width, (yCalcs ? yCalcs : height) - hHeader), HBMs.2 := Gdip_CreateHBITMAPFromBitmap(crop), Gdip_DisposeBitmap(crop)
		}
		Else crop := Gdip_CloneBitmapArea(bmp, 0, 0, width, (yCalcs ? yCalcs : height)), HBMs.1 := Gdip_CreateHBITMAPFromBitmap(crop), Gdip_DisposeBitmap(crop)

		If yCalcs
			crop := Gdip_CloneBitmapArea(bmp, 0, yCalcs, width, height - yCalcs), HBMs.Push(Gdip_CreateHBITMAPFromBitmap(crop)), Gdip_DisposeBitmap(crop)

		Gdip_DisposeBitmap(bmp), v_gui_name := "QuickPob_" (gui_index := vars.quickpob.max_index := vars.hwnd.quickpob.Length() + 1) "_0"
	}
	Else gui_index := LLK_HasVal(vars.hwnd.quickpob, v_gui_hwnd,,,, 1), gui_toggle := vars.hwnd.quickpob[gui_index].data.gui := !vars.hwnd.quickpob[gui_index].data.gui , v_gui_name := "QuickPob_" gui_index "_" gui_toggle, guiPos := LLK_WinGetPos(vars.hwnd.quickpob[gui_index].main)

	hwnd_quickpob := LLKGui.New(v_gui_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_gui_name, "Purple")
	LLKGui.Font(v_gui_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_gui_name, 0, 0)

	If (mode = "toggle")
		hwnd_old := vars.hwnd.quickpob[gui_index].main, vars.hwnd.quickpob[gui_index] := V1Map("main", hwnd_quickpob, "data", vars.hwnd.quickpob[gui_index].data.Clone()), HBMs := vars.hwnd.quickpob[gui_index].data.HBMs , vars.hwnd.quickpob[gui_index].data.compact := !vars.hwnd.quickpob[gui_index].data.compact
	Else vars.hwnd.quickpob[gui_index] := V1Map("main", hwnd_quickpob, "data", V1Map("compact", compact, "gui", 0, "HBMs", HBMs.Clone(), "target_color", target_color))

	data := vars.hwnd.quickpob[gui_index].data
	For index, hbm in HBMs
	{
		If data.compact && (HBMs.Count() > 2) && (index = 2)
			Continue
		hwnd := LLKGui.Add(v_gui_name, "Pic", (index = 1 ? "Section" : "xs") " gQuickPob ", "HBitmap:*" hbm)
		vars.hwnd.quickpob[gui_index][(index = 1 && HBMs.Count() > 2 ? "header" : "pic" index)] := hwnd
	}

	If data.price || (mode != "toggle") && V1InStr(A_Clipboard, "note: ~b/o")
	{
		If !data.price
			data.price := Trim(V1SubStr(A_Clipboard, V1InStr(A_Clipboard, "note: ~b/o ") + 11), " `r`n")
		LLKGui.Add(v_gui_name, "Text", "xp y+-1 wp Center BackgroundTrans", data.price)
		LLKGui.Add(v_gui_name, "Progress", "Disabled xp yp wp hp Background" data.target_color " cBlack", 100)
	}
	LLKGui.Show(v_gui_name, "NA x10000 y10000")

	EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " hwnd_quickpob)
	If (mode != "toggle")
		xPos := vars.general.xMouse - wWin//2, yPos := vars.general.yMouse - (compact || vars.general.yMouse >= vars.client.y + vars.client.h//2 ? hWin : 0)
	Else xPos := guiPos.x, yPos := guiPos.y
	Gui_CheckBounds(&xPos, &yPos, wWin, hWin)

	LLKGui.Show(v_gui_name, "NA x" xPos " y" yPos)
	If (wWin + hWin < 100)
	{
		LLK_ToolTip(Lang_Trans("global_error"),,,,, "Red")
		LLKGui.Destroy(v_gui_name)
		For index, hbm in vars.hwnd.quickpob[gui_index].data.HBMs
			DeleteObject(hbm)
		vars.hwnd.quickpob.Delete(gui_index)
	}
	Else LLK_Overlay(hwnd_quickpob, "show",, v_gui_name)
	LLK_Overlay(hwnd_old, "destroy")
}
