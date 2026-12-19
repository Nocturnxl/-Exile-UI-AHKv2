Init_cloneframes()
{
	global vars, settings

	ErrorLevel := check := check1 := check3 := hwnd := ""
	If !FileExist("ini" vars.poe_version "\clone frames.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\clone frames.ini", "settings")

	settings.cloneframes := V1Map(), ini := IniBatchRead("ini" vars.poe_version "\clone frames.ini")
	settings.cloneframes.gamescreen := 0 ;!Blank(check := ini.settings["gamescreen toggle"]) ? check : (!Blank(check1 := ini.settings["enable pixel-check"]) ? (check1 ? 2 : check1) : 0)
	settings.cloneframes.inventory := 0 ;!Blank(check := ini.settings["inventory toggle"]) ? check : (!Blank(check1 := ini.settings["hide in inventory"]) ? check1 : 1)
	settings.cloneframes.speed := speed := !Blank(check := ini.settings["performance"]) ? check : 2
	settings.cloneframes.toggle := 1 ;!Blank(check := ini.settings.toggle) ? check : 1
	settings.cloneframes.closebutton_toggle := 0 ; !Blank(check := ini.settings["close button toggle"]) ? check : 0

	If !IsObject(vars.cloneframes)
		vars.cloneframes := V1Map("enabled", 0, "gamescreen", 0, "inventory", 0, "scroll", V1Map(), "intervals", V1Array(200, 100, 50, 33))
	Else ;when calling this function to update clone-frames, destroy old GUIs just in case
	{
		If !vars.general.MultiThreading
			For cloneframe in vars.cloneframes.list
				LLKGui.Destroy("cloneframe_" V1StrReplace(cloneframe, " ", "_"))
		vars.cloneframes.enabled := vars.cloneframes.gamescreen := vars.cloneframes.inventory := 0, vars.cloneframes.list := V1Map(), vars.cloneframes.editing := ""
	}

	settings.cloneframes.fps := 1000//vars.cloneframes.intervals[speed]
	vars.hwnd.cloneframes := V1Map()
	For key, val in ini
	{
		If (key = "settings")
			key := "settings_cloneframe" ;dummy entry for clone-frame creation
		vars.cloneframes.list[key] := V1Map("enable", !Blank(check := ini[key].enable) ? check : 1, "gamescreen", !Blank(check1 := ini[key]["gamescreen toggle"]) ? check1 : (key = "settings_cloneframe" ? 0 : settings.cloneframes.gamescreen) , "inventory", !Blank(check3 := ini[key]["inventory toggle"]) ? check3 : (key = "settings_cloneframe" ? 0 : settings.cloneframes.inventory))

		If (settings.cloneframes.toggle = 1 && key != "settings_cloneframe")
			vars.cloneframes.list[key].gamescreen := settings.cloneframes.gamescreen, vars.cloneframes.list[key].inventory := settings.cloneframes.inventory

		If !vars.general.MultiThreading
		{
			hwnd := LLKGui.New("cloneframe_" V1StrReplace(key, " ", "_"), "-Caption +E0x80000 +E0x20 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ")
			vars.hwnd.cloneframes[key] := hwnd
		}
		If vars.cloneframes.list[key].enable
			vars.cloneframes.enabled += 1, vars.cloneframes.gamescreen += vars.cloneframes.list[key].gamescreen, vars.cloneframes.inventory += vars.cloneframes.list[key].inventory

		vars.cloneframes.list[key].xSource := Format("{:0.0f}", !Blank(check := ini[key]["source x-coordinate"]) ? check : vars.client.x - vars.monitor.x + 4) ;coordinates refer to monitor's coordinates (without offsets)
		vars.cloneframes.list[key].ySource := Format("{:0.0f}", !Blank(check := ini[key]["source y-coordinate"]) ? check : vars.client.y - vars.monitor.y + 4)
		vars.cloneframes.list[key].width := Format("{:0.0f}", !Blank(check := ini[key]["frame-width"]) ? check : 200)
		vars.cloneframes.list[key].height := Format("{:0.0f}", !Blank(check := ini[key]["frame-height"]) ? check : 200)
		vars.cloneframes.list[key].xTarget := Format("{:0.0f}", !Blank(check := ini[key]["target x-coordinate"]) ? check : vars.client.xc - 100)
		vars.cloneframes.list[key].yTarget := Format("{:0.0f}", !Blank(check := ini[key]["target y-coordinate"]) ? check : vars.client.y - vars.monitor.y + 13)
		vars.cloneframes.list[key].xScale := !Blank(check := ini[key]["scaling x-axis"]) ? check : 100
		vars.cloneframes.list[key].yScale := !Blank(check := ini[key]["scaling y-axis"]) ? check : 100
		vars.cloneframes.list[key].opacity := !Blank(check := ini[key]["opacity"]) ? check : 5
		vars.cloneframes.list[key].group := !Blank(check := ini[key].group) ? check : (key = "settings_cloneframe" ? 99 : "")
	}
	vars.cloneframes.enabled -= 1, vars.cloneframes["list", "settings_cloneframe", "enable"] := 0 ;set the dummy entry to disabled
}

Cloneframes_Check()
{
	global vars, settings

	location := vars.log.areaID
	If vars.cloneframes.enabled && (!LLK_StringCompare(location, V1Array("hideout")) && !LLK_PatternMatch(location, "", V1Array("_town", "heisthub", "KalguuranSettlersLeague", "incursionhub", "abyss_hub", "g2_13"),,, 0)) && !vars.sanctum.active && (location != "login") && !vars.hwnd.lootfilter.main || (vars.settings.active = "clone-frames")
		Cloneframes_Show()
	Else Cloneframes_Hide()
}

Cloneframes_Hide()
{
	global vars, settings

	For cloneframe in vars.cloneframes.list
	{
		If vars.hwnd.cloneframes[cloneframe] && WinExist("ahk_id " vars.hwnd.cloneframes[cloneframe])
			LLKGui.Hide("cloneframe_" V1StrReplace(cloneframe, " ", "_"))
		If vars.hwnd.cloneframe_borders.main && WinExist("ahk_id " vars.hwnd.cloneframe_borders.main)
			LLKGui.Hide("cloneframe_border")
		If vars.hwnd.cloneframe_borders.second && WinExist("ahk_id " vars.hwnd.cloneframe_borders.second)
			LLKGui.Hide("cloneframe_border2")
	}
}

Cloneframes_SettingsAdd()
{
	global vars, settings

	v_error := x := y := w := h := ""
	name := LLK_ControlGet(vars.hwnd.settings.name)
	While (V1SubStr(name, 1, 1) = " ")
		name := V1SubStr(name, 2)
	While (V1SubStr(name, 0) = " ")
		name := V1SubStr(name, 1, -1)

	If vars.cloneframes.list.HasKey(name)
		v_error := V1Array(Lang_Trans("global_errorname", 4), 1.5, "red")
	Else If vars.cloneframes.editing
		v_error := V1Array(Lang_Trans("m_clone_exitedit"), 1.5, "red")
	Else If (name = "")
		v_error := V1Array(Lang_Trans("global_errorname", 1), 1.5, "red")

	Loop Parse name
		If !LLK_IsType(A_LoopField, "alnum")
		{
			v_error := V1Array(Lang_Trans("global_errorname", 3), 2, "red")
			Break
		}

	If V1InStr(name, "settings")
		v_error := V1Array(Lang_Trans("global_errorname", 5) "settings", 2, "red")

	If v_error
	{
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.settings.name)
		LLK_ToolTip(v_error.1, v_error.2, x, y + h,, v_error.3)
		Return
	}

	ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\clone frames.ini", name)
	ErrorLevel := EUI_Status(IniWrite, 1, "ini" vars.poe_version "\clone frames.ini", name, "enable")
	Cloneframes_Thread(), Settings_menu("clone-frames"), Settings_ScreenChecksValid()
}

Cloneframes_SettingsRefresh(name := "")
{
	global vars, settings

	style := (name != "") ? "-" : "+"
	If (vars.cloneframes.editing != "")
	{
		LLKGui.Control("+c" . (vars.cloneframes.list[vars.cloneframes.editing].enable ? "White" : "Gray"), vars.hwnd.settings["enable_" vars.cloneframes.editing])
		LLKGui.Control("movedraw", vars.hwnd.settings["enable_" vars.cloneframes.editing])
	}

	Init_cloneframes(), Cloneframes_Thread()
	vars.cloneframes.editing := name
	If vars.general.MultiThreading
		StringSend("clone-edit=" name)
	LLKGui.Control("+cLime", vars.hwnd.settings["enable_" vars.cloneframes.editing])
	LLKGui.Control("movedraw", vars.hwnd.settings["enable_" vars.cloneframes.editing])
	If (name = "")
	{
		name := "settings_cloneframe"
		Settings_menu("clone-frames")
		Return
	}
	LLKGui.Control(style "Hidden", vars.hwnd.settings.xSource) ;it's not possible to remove Disabled and set the new value with a single GuiControl call
	LLKGui.Control("", vars.hwnd.settings.xSource, vars.cloneframes.list[name].xSource)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.ySource)
	LLKGui.Control("", vars.hwnd.settings.ySource, vars.cloneframes.list[name].ySource)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.width)
	LLKGui.Control("", vars.hwnd.settings.width, vars.cloneframes.list[name].width)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.height)
	LLKGui.Control("", vars.hwnd.settings.height, vars.cloneframes.list[name].height)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.xTarget)
	LLKGui.Control("", vars.hwnd.settings.xTarget, vars.cloneframes.list[name].xTarget)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.yTarget)
	LLKGui.Control("", vars.hwnd.settings.yTarget, vars.cloneframes.list[name].yTarget)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.xScale)
	LLKGui.Control("", vars.hwnd.settings.xScale, vars.cloneframes.list[name].xScale)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.yScale)
	LLKGui.Control("", vars.hwnd.settings.yScale, vars.cloneframes.list[name].yScale)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.opacity)
	LLKGui.Control("", vars.hwnd.settings.opacity, vars.cloneframes.list[name].opacity)
	LLKGui.Control(style "Hidden", vars.hwnd.settings.xSource)
	LLKGui.Control("+c" (style = "+" ? "White" : "Lime"), vars.hwnd.settings.edit_text)
	LLKGui.Control("movedraw", vars.hwnd.settings.edit_text)
	LLKGui.Control((style = "+") ? "-g +c" settings.general.cDisabled : "+gSettings_cloneframes2 +cLime", vars.hwnd.settings.save)
	LLKGui.Control("movedraw", vars.hwnd.settings.save)
	LLKGui.Control((style = "+") ? "-g +c" settings.general.cDisabled : "+gSettings_cloneframes2 +cRed", vars.hwnd.settings.discard)
	LLKGui.Control("movedraw", vars.hwnd.settings.discard)
}

Cloneframes_SettingsSave()
{
	global vars, settings

	name := ErrorLevel := ""
	name := vars.cloneframes.editing, group := vars.cloneframes.list[name].group
	For key, val in vars.cloneframes.list
		If (key = name) || !Blank(group) && (val.group = group)
		{
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].xSource, "ini" vars.poe_version "\clone frames.ini", key, "source x-coordinate")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].ySource, "ini" vars.poe_version "\clone frames.ini", key, "source y-coordinate")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].xTarget, "ini" vars.poe_version "\clone frames.ini", key, "target x-coordinate")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].yTarget, "ini" vars.poe_version "\clone frames.ini", key, "target y-coordinate")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].width, "ini" vars.poe_version "\clone frames.ini", key, "frame-width")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].height, "ini" vars.poe_version "\clone frames.ini", key, "frame-height")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].xScale, "ini" vars.poe_version "\clone frames.ini", key, "scaling x-axis")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].yScale, "ini" vars.poe_version "\clone frames.ini", key, "scaling y-axis")
			ErrorLevel := EUI_Status(IniWrite, vars.cloneframes.list[key].opacity, "ini" vars.poe_version "\clone frames.ini", key, "opacity")
		}

	Cloneframes_SettingsRefresh()
}

Cloneframes_SettingsApply(cHWND, v_hotkey := "")
{
	global vars, settings, json
	static hotkeys := V1Map("LButton", 1, "RButton", 1, "MButton", 1, "WheelUp", 1, "WheelDown", 1)

	editing := value := v_object := ""
	If Blank(vars.cloneframes.editing)
		Return
	check := V1StrReplace(LLK_HasVal(vars.cloneframes.scroll, cHWND), "|"), editing := vars.cloneframes.editing, group := vars.cloneframes.list[editing].group

	original_value := vars.cloneframes.list[editing][check]
	value := V1InStr(v_hotkey, "wheel") ? vars.cloneframes.list[editing][check] + (V1InStr(v_hotkey, "WheelUp") ? 1 : -1) : LLK_ControlGet(cHWND), value := Blank(value) ? 0 : value
	If (check = "opacity")
		value := (value > 5) ? 5 : (value < 1) ? 1 : value, vars.cloneframes.list[editing][check] := value
	If V1InStr("width, height", check)
		value := (value < 8) ? 8 : value
	If V1InStr(check, "scale")
		value := (value < 20) ? 20 : value
	If V1InStr(v_hotkey, "wheel")
	{
		LLKGui.Control("", vars.hwnd.settings[check], value)
		If (check != "opacity")
			Return
	}
	Else vars.cloneframes.list[editing][check] := value

	If !Blank(group) && !GetKeyState("Shift", "P")
		For key, val in vars.cloneframes.list
			If (val.group = group) && (key != editing)
				If (check = "opacity")
					vars.cloneframes.list[key].opacity := value
				Else If V1InStr(check, "target")
					vars.cloneframes.list[key][check] -= (original_value - value)

	If vars.general.MultiThreading
	{
		v_object := V1Map((editing), vars.cloneframes.list[editing].Clone())
		If !Blank(group)
			For key, val in vars.cloneframes.list
				If (val.group = group) && (key != editing)
					v_object[key] := val.Clone()
		StringSend("clone-edit=" json.dump(v_object))
	}
}

Cloneframes_Show()
{
	global vars, settings

	pBitmap := width := height := hbmBitmap := hdcBitmap := obmBitmap := gBitmap := hwnd := ""
	remove := short_edge := ""
	For cloneframe, val in vars.cloneframes.list
	{
		If !(vars.cloneframes.editing && cloneframe = vars.cloneframes.editing) && (!val.enable || (cloneframe = "settings_cloneframe") || (val.inventory = 1) && vars.pixels.inventory || (val.inventory = 2) && !vars.pixels.inventory && !(val.gamescreen = 2 && vars.pixels.gamescreen) || (val.gamescreen = 1) && vars.pixels.gamescreen || (val.gamescreen = 2) && !vars.pixels.gamescreen && !(val.inventory = 2 && vars.pixels.inventory) || settings.cloneframes.closebutton_toggle && vars.pixels.close_button)
		{
			If WinExist("ahk_id " vars.hwnd.cloneframes[cloneframe])
				LLKGui.Hide("cloneframe_" V1StrReplace(cloneframe, " ", "_"))
			If vars.hwnd.cloneframe_borders.main && WinExist("ahk_id " vars.hwnd.cloneframe_borders.main) && !vars.cloneframes.editing
				LLKGui.Hide("cloneframe_border")
			If vars.hwnd.cloneframe_borders.second && WinExist("ahk_id " vars.hwnd.cloneframe_borders.second) && !vars.cloneframes.editing
				LLKGui.Hide("cloneframe_border2")
			Continue
		}

		If !WinExist("ahk_id " vars.hwnd.cloneframes[cloneframe])
			LLKGui.Show("cloneframe_" V1StrReplace(cloneframe, " ", "_"), "NA")
		pBitmap := Gdip_BitmapFromScreen(vars.monitor.x + val.xSource "|" vars.monitor.y + val.ySource "|" val.width "|" val.height)
		width := val.width* val.xScale/100, height := val.height* val.yScale/100
		hbmBitmap := CreateDIBSection(width, height), hdcBitmap := CreateCompatibleDC(), obmBitmap := SelectObject(hdcBitmap, hbmBitmap), gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
		Gdip_SetInterpolationMode(gBitmap, 0)
		Gdip_DrawImage(gBitmap, pBitmap, 0, 0, width, height, 0, 0, val.width, val.height, 0.2 + 0.16* val.opacity)
		If vars.cloneframes.editing && (cloneframe = vars.cloneframes.editing)
		{
			If !IsObject(vars.hwnd.cloneframe_borders)
				vars.hwnd.cloneframe_borders := V1Map()
			If !vars.hwnd.cloneframe_borders.main
			{
				hwnd := LLKGui.New("cloneframe_border", "-DPIScale -Caption +E0x20 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ", "LLK-UI: Clone-Frames Borders") ;source-frame with two colored corners
				LLKGui.Margin("cloneframe_border", 4, 4)
				LLKGui.Color("cloneframe_border", "Silver")
				EUI_Status(WinSetTransColor, "Black")
				For index, v_array in vars.GUI
					If !Blank(LLK_HasVal(v_array, vars.hwnd.cloneframe_borders.main)) || !Blank(LLK_HasVal(v_array, vars.hwnd.cloneframe_borders.second))
						remove .= index ";"
				Loop Parse remove, "`;"
					If IsNumber(A_LoopField)
						vars.GUI.RemoveAt(A_LoopField)
				vars.hwnd.cloneframe_borders.main := hwnd
				hwnd := LLKGui.Add("cloneframe_border", "Picture", "x0 y0 w" val.height/2 " h" val.height/2 " ", "img\GUI\cloneframe_corner1.png")
				vars.hwnd.cloneframe_borders.corner1 := hwnd
				hwnd := LLKGui.Add("cloneframe_border", "Picture", "x" 8 + val.width - val.height/2 " y" 8 + val.height/2 " w" val.height/2 " h" val.height/2 " ", "img\GUI\cloneframe_corner2.png")
				vars.hwnd.cloneframe_borders.corner2 := hwnd
				LLKGui.Margin("cloneframe_border", 0, 0)
				hwnd := LLKGui.Add("cloneframe_border", "Picture", "x4 y4 ", "img\GUI\square_black.png")
				vars.hwnd.cloneframe_borders.trans := hwnd

				hwnd := LLKGui.New("cloneframe_border2", "-DPIScale -Caption +E0x20 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ") ;GUI that highlights the top-left corner of the target-frame
				LLKGui.Margin("cloneframe_border2", 4, 4)
				LLKGui.Color("cloneframe_border2", "Black")
				EUI_Status(WinSetTransColor, "Black")
				vars.hwnd.cloneframe_borders.second := hwnd
				hwnd := LLKGui.Add("cloneframe_border2", "Progress", "x0 y0 w12 h12 BackgroundYellow Disabled ", 0)
				vars.hwnd.cloneframe_borders.corner3 := hwnd
			}
			short_edge := (val.height < val.width) ? val.height : val.width
			LLKGui.Control("Move", vars.hwnd.cloneframe_borders.trans, "w" val.width " h" val.height)
			LLKGui.Control("Move", vars.hwnd.cloneframe_borders.corner1, "w" short_edge/2 " h" short_edge/2)
			LLKGui.Control("Move", vars.hwnd.cloneframe_borders.corner2, "x" 9 + val.width - short_edge/2 " y" 9 + val.height -short_edge/2 " w" short_edge/2 " h" short_edge/2)
			If IsNumber(val.xSource) && IsNumber(val.ySource)
			{
				LLKGui.Show("cloneframe_border", "NA x" vars.monitor.x + val.xSource - 4 " y" vars.monitor.y + val.ySource - 4 " w" val.width + 8 " h" val.height + 8)
				LLKGui.Show("cloneframe_border2", "NA x" vars.monitor.x + val.xTarget - 12 " y" vars.monitor.y + val.yTarget - 12 " AutoSize")
			}
		}
		UpdateLayeredWindow(vars.hwnd.cloneframes[cloneframe], hdcBitmap, vars.monitor.x + val.xTarget, vars.monitor.y + val.yTarget, width, height)
		Gdip_DisposeImage(pBitmap)
		SelectObject(hdcBitmap, obmBitmap)
		DeleteObject(hbmBitmap)
		DeleteDC(hdcBitmap)
		Gdip_DeleteGraphics(gBitmap)
	}
}

Cloneframes_Snap(v_hotkey)
{
	global vars, settings

	name := vars.cloneframes.editing

	Switch v_hotkey
	{
		Case "LButton":
			LLKGui.Control("", vars.hwnd.settings.xSource, vars.general.xMouse - vars.monitor.x)
			LLKGui.Control("", vars.hwnd.settings.ySource, vars.general.yMouse - vars.monitor.y)
		Case "RButton":
			If (vars.general.xMouse - vars.monitor.x - vars.cloneframes.list[name].xSource <= 0) || (vars.general.yMouse - vars.monitor.y - vars.cloneframes.list[name].ySource <= 0) ;prevent negative widths/heights
			{
				LLK_ToolTip(Lang_Trans("m_clone_errorborders"),,,,, "red")
				Return
			}
			LLKGui.Control("", vars.hwnd.settings.width, vars.general.xMouse - vars.monitor.x - vars.cloneframes.list[name].xSource)
			LLKGui.Control("", vars.hwnd.settings.height, vars.general.yMouse - vars.monitor.y - vars.cloneframes.list[name].ySource)
		Case "MButton":
			LLKGui.Control("", vars.hwnd.settings.xTarget, vars.general.xMouse - vars.monitor.x)
			LLKGui.Control("", vars.hwnd.settings.yTarget, vars.general.yMouse - vars.monitor.y)
	}
	ErrorLevel := !KeyWait(v_hotkey)
}

Cloneframes_Thread(wParam := 0, lParam := 0)
{
	global vars

	If !vars.general.MultiThreading
		Return
	ErrorLevel := EUI_SendMessage(0x8001, wParam, lParam, , vars.general.bThread, , , , 1000)
}
