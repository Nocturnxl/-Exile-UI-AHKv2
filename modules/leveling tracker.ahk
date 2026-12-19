Init_leveltracker()
{
	global vars, settings, db, Json

	ErrorLevel := check := slot := read := v_string := font_height := font_width := check2 := ""
	If !FileExist("ini" vars.poe_version "\leveling tracker.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling tracker.ini", "settings")

	If !IsObject(vars.hwnd.leveltracker)
		vars.hwnd.leveltracker := V1Map()
	If !IsObject(vars.leveltracker)
	{
		vars.leveltracker := V1Map("starter_gems", V1Map("witch", V1Array("fireball", "arcane surge"), "shadow", V1Array("viper strike", "chance to poison"), "ranger", V1Array("burning arrow", "momentum"), "duelist", V1Array("double strike", "chance to bleed") , "marauder", V1Array("heavy strike", "ruthless"), "templar", V1Array("holy strike", "hallow"), "scion", V1Array("spectral throw", "prismatic burst")), "layouts_lock", 0)
	}

	settings.leveltracker := V1Map(), ini := IniBatchRead("ini" vars.poe_version "\leveling tracker.ini")
	profile := settings.leveltracker.profile := !Blank(check := ini.settings["profile"]) ? check : ""

	If !LLK_HasKey(ini, "current run" profile)
	{
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling tracker.ini", "current run" profile, "name")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling tracker.ini", "current run" profile, "time")
		Loop vars.poe_version ? 6 : 10
			ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling tracker.ini", "current run" profile, "act " A_Index)
	}

	vars.leveltracker.characters := V1Array()
	Loop Files "ini" vars.poe_version "\leveling guide*.ini"
	{
		; Windows short names (LEVELI~2.INI, etc.) need not match the guide slot.
		slot := V1StrReplace(A_LoopFileName, ".ini"), slot := (IsNumber(V1SubStr(slot, 0)) ? V1SubStr(slot, 0) : 1)
		read := IniBatchRead(A_LoopFilePath, "info")
		vars.leveltracker.characters[slot] := V1Map("character", read.info.character, "build", read.info.name)
	}

	vars.leveltracker.acts := V1Array()
	If vars.poe_version
	{
		For index, val in V1Array(1, 2, 3, 4, 5, 6, 0)
			vars.leveltracker.acts.Push(Lang_Trans("lvltracker_format_act") . val)
		vars.leveltracker.acts.7 := Lang_Trans("lvltracker_format_epilogue")
	}
	Else
	{
		Loop 11
			vars.leveltracker.acts.Push(Lang_Trans("lvltracker_format_act") . A_Index)
		vars.leveltracker.acts.11 := Lang_Trans("lvltracker_format_epilogue")
	}

	If !vars.leveltracker.hints
	{
		vars.leveltracker.hints := V1Map()
		Loop Files "img\GUI\leveling tracker\hints" vars.poe_version "\*.jpg"
			vars.leveltracker.hints[V1StrReplace(V1StrReplace(A_LoopFileName, "_", " "), ".jpg")] := 1
	}

	ini2 := IniBatchRead("ini" vars.poe_version "\leveling guide" profile ".ini")
	If !vars.poe_version
	{
		vars.leveltracker["PoB" profile] := V1Map()
		For index, category in V1Array("class", "ascendancies", (!vars.poe_version ? "bandit" : ""), "gems", "trees", "active tree", (!vars.poe_version ? "vendors" : ""), (!vars.poe_version ? "active skillsets" : ""))
		{
			If !category
				Continue
			v_string := ini2.PoB[category]
			If StrLen(v_string)
				vars.leveltracker["pob" profile][category] := (V1InStr("{}[]", V1SubStr(v_string, 1, 1) . V1SubStr(v_string, 0)) ? json.Load(v_string) : v_string)
			Else If (category = "active tree") && vars.leveltracker["pob" profile].Count() && !StrLen(v_string)
				vars.leveltracker["pob" profile][category] := 1
		}
	}

	If IsObject(ini2.info)
		settings.leveltracker["guide" profile] := V1Map("info", ini2.info.Clone())
	Else settings.leveltracker["guide" profile] := V1Map("info", V1Map("custom", 0))

	If (settings.leveltracker["guide" profile].info.bandit = "eramir")
		settings.leveltracker["guide" profile].info.bandit := "none"
	settings.leveltracker["guide" profile].info.leaguestart .= Blank(settings.leveltracker["guide" profile].info.leaguestart) ? 0 : ""
	settings.leveltracker["guide" profile].info.bandit .= Blank(settings.leveltracker["guide" profile].info.bandit) ? "none" : ""
	settings.leveltracker["guide" profile].info.optionals .= Blank(settings.leveltracker["guide" profile].info.optionals) ? 0 : ""

	If settings.leveltracker["guide" profile].info.leaguestart
		settings.leveltracker["guide" profile].info.gems := 1
	Else settings.leveltracker["guide" profile].info.gems .= Blank(settings.leveltracker["guide" profile].info.gems) ? 1 : ""

	settings.leveltracker["guide" profile].info.gems_all .= Blank(settings.leveltracker["guide" profile].info.gems_all) ? 0 : ""

	vars.leveltracker.gearfilter := 1, vars.leveltracker.gear := V1Array()
	For key in ini2["Tracker - Gear"]
		vars.leveltracker.gear.Push(key)
	For key in ini2["Tracker - Gems"]
		vars.leveltracker.gear.Push(key)
	vars.leveltracker.gear := LLK_ArraySort(vars.leveltracker.gear)

	If !vars.poe_version && !FileExist("img\GUI\skill-tree" profile)
		ErrorLevel := EUI_Status(DirCreate, "img\GUI\skill-tree" profile)

	;If vars.poe_version && !FileExist("img\GUI\skill-tree" profile "\PoE 2\")
	;	FileCreateDir, % "img\GUI\skill-tree" profile "\PoE 2\"

	settings.leveltracker.timer := vars.client.stream ? 0 : !Blank(check := ini.settings["enable timer"]) ? check : 0
	settings.leveltracker.timer_flash := vars.client.stream ? 0 : !Blank(check := ini.settings["enable timer flashing"]) ? check : 1
	settings.leveltracker.fade := !Blank(check := ini.settings["enable fading"]) ? check : 0
	settings.leveltracker.fadetime := !Blank(check := ini.settings["fade-time"]) ? check : 5000
	settings.leveltracker.fade_hover := !Blank(check := ini.settings["show on hover"]) ? check : 1
	settings.leveltracker.geartracker := vars.client.stream || vars.poe_version ? 0 : !Blank(check := ini.settings["enable geartracker"]) ? check : 0
	settings.leveltracker.recommend := !Blank(check := ini.settings["enable level recommendations"]) ? check : 0
	settings.leveltracker.hotkeys := !Blank(check := ini.settings["enable page hotkeys"]) ? check : vars.client.stream
	settings.leveltracker.hotkey_1 := !Blank(check := ini.settings["hotkey 1"]) ? check : "f3"
	settings.leveltracker.hotkey_2 := !Blank(check := ini.settings["hotkey 2"]) ? check : "f4"
	settings.leveltracker.tree_hotkey := tree_hotkey := !Blank(check := ini.settings["tree hotkey"]) ? check : "space"
	settings.leveltracker.autotrack := !Blank(check := ini.settings.autotrack) ? check : 0
	settings.leveltracker.slop := !Blank(check := ini.settings["rounded corners"]) ? check : 1

	tree_hotkey := (!GetKeyVK(tree_hotkey) ? "" : tree_hotkey)
	If !Blank(tree_hotkey)
	{
		HotIf("vars.leveltracker.skilltree_schematics.GUI && WinActive(`"ahk_group poe_ahk_window`")")
		EUI_Hotkey("~" Hotkeys_Convert(tree_hotkey), "Hotkeys_ESC", "On")
	}

	settings.leveltracker.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.leveltracker.fSize, &font_height, &font_width), settings.leveltracker.fHeight := font_height, settings.leveltracker.fWidth := font_width, settings.leveltracker.radius := Ceil((font_height - 2)/3)
	LLK_FontDimensions(settings.leveltracker.fSize - 2, &font_height, &font_width), settings.leveltracker.fHeight2 := font_height, settings.leveltracker.fWidth2 := font_width, settings.leveltracker.radius2 := Ceil((font_height - 2)/3)

	settings.leveltracker.fSize_editor := !Blank(check := ini.settings["font-size editor"]) ? check : settings.leveltracker.fSize
	LLK_FontDimensions(settings.leveltracker.fSize_editor, &font_height, &font_width), settings.leveltracker.fHeight_editor := font_height, settings.leveltracker.fWidth_editor := font_width

	settings.leveltracker.fSize_editor1 := !Blank(check := ini.settings["font-size editor text"]) ? check : settings.leveltracker.fSize
	settings.leveltracker.fSize_editor2 := settings.leveltracker.fSize_editor - 2
	LLK_FontDimensions(settings.leveltracker.fSize_editor2, &font_height, &font_width), settings.leveltracker.fHeight_editor2 := font_height, settings.leveltracker.fWidth_editor2 := font_width

	settings.leveltracker.pobmanual := (vars.poe_version ? 0 : (!Blank(check := ini.settings["manual pob-screencap"]) ? check : 0))
	settings.leveltracker.pob := (vars.poe_version ? 0 : (!Blank(check := ini.settings["enable pob-screencap"]) ? check : 0))
	settings.leveltracker.trans := !Blank(check := ini.settings["transparency"]) ? check : 5
	settings.leveltracker.trans := (settings.leveltracker.trans > 5) ? 5 : settings.leveltracker.trans
	settings.leveltracker.xCoord := !Blank(check := ini.settings["x-coordinate"]) ? check : ""
	settings.leveltracker.yCoord := !Blank(check := ini.settings["y-coordinate"]) ? check : ""
	settings.leveltracker.gemlinksToggle := !Blank(check := ini.settings["toggle gem-links"]) ? check : 0
	settings.leveltracker.pobtree_color1 := !Blank(check := ini.settings["pob-tree color spec"]) ? (check = "800080" ? "810081" : check) : "00CC00"
	settings.leveltracker.pobtree_color2 := !Blank(check := ini.settings["pob-tree color unspec"]) ? (check = "800080" ? "810081" : check) : "FF0000"
	settings.leveltracker.pobtree_opacity := !Blank(check := ini.settings["pob-tree opacity"]) ? check : 100

	settings.leveltracker_gemcutting := V1Map()
	settings.leveltracker_gemcutting.fSize := !Blank(check := ini.gemcutting["font-size"]) ? check : settings.leveltracker.fSize

	If settings.leveltracker.hotkeys
	{
		HotIf("vars.hwnd.leveltracker.main && WinActive(`"ahk_group poe_ahk_window`") && WinExist(`"ahk_id `" vars.hwnd.leveltracker.main)")
		EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_1), "Leveltracker_Hotkeys", "On")
		EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_2), "Leveltracker_Hotkeys", "On")
	}

	If settings.leveltracker.geartracker
		Geartracker_GUI("refresh")

	If !IsObject(vars.leveltracker.guide)
		vars.leveltracker.guide := V1Map()

	vars.leveltracker.timer := V1Map("name", ini["current run" profile].name, "current_split", !Blank(check := ini["current run" profile].time) ? check : 0, "current_act", 1, "total_time", 0, "pause", -1)
	vars.leveltracker.timer.current_split0 := vars.leveltracker.timer.current_split
	Loop vars.poe_version ? 7 : 11
	{
		vars.leveltracker.timer.current_act := A_Index
		If Blank(check := ini["current run" profile]["act " A_Index])
		{
			If vars.poe_version && (A_Index = 7)
				vars.leveltracker.timer.current_act := 11
			Break
		}
		vars.leveltracker.timer.total_time += check
	}
	vars.leveltracker.skilltree := V1Map("active", !Blank(check := ini.settings["last skilltree-image" profile]) ? check : "00")
	vars.leveltracker.skilltree_schematics := V1Map("active", !Blank(check := ini.settings["last skilltree-schematic" profile]) ? check : "1" , "scale", !Blank(check2 := ini.settings["schematic scaling"]) ? check2 : 0)
}

Geartracker(mode := "")
{
	global vars, settings

	check := count := gear := index := ErrorLevel := regex := ""
	If (mode = "toggle")
	{
		Geartracker_GUI("toggle")
		EUI_Status(WinActivate, "ahk_group poe_window")
		Return
	}
	check := LLK_HasVal(vars.hwnd.geartracker, mode), control := V1SubStr(check, V1InStr(check, "_") + 1), profile := settings.leveltracker.profile

	If (check = "filter")
		vars.leveltracker.gearfilter := LLK_ControlGet(mode)
	Else If (check = "clear")
	{
		If LLK_Progress(vars.hwnd.geartracker.delbar_clear, "LButton")
		{
			Loop (count := vars.leveltracker.gear.Count())
				If !Blank(gear := vars.leveltracker.gear[(index := count - (A_Index - 1))]) && (V1SubStr(gear, 2, 2) <= vars.log.level)
				{
					ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gear", vars.leveltracker.gear[index])
					ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gems", vars.leveltracker.gear[index])
					vars.leveltracker.gear.RemoveAt(index)
				}
		}
		Else Return
	}
	Else If (check = "clear_gems")
	{
		If LLK_Progress(vars.hwnd.geartracker.delbar_gems, "LButton")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gems")
			Loop (count := vars.leveltracker.gear.Count()) + 1
				If !Blank(gear := vars.leveltracker.gear[(index := count - (A_Index - 1))]) && V1InStr(gear, "gem:")
					vars.leveltracker.gear.RemoveAt(index)
		}
		Else Return
	}
	Else If V1InStr(check, "select_")
	{
		If (vars.system.click = 1)
		{
			ErrorLevel := !KeyWait("LButton")
			regex := V1SubStr(check, (V1InStr(check, ":") ? V1InStr(check, ": ") + 2 : V1InStr(check, " ") + 1)), regex := (StrLen(regex) > 248) ? V1SubStr(regex, 1, 248) : regex, A_Clipboard := "`"" regex "`""
			EUI_Status(WinActivate, "ahk_group poe_window")
			ErrorLevel := !WinWaitActive("ahk_group poe_window")
			SendInput("^{f}")
			Sleep(100)
			SendInput("{DEL}^{v}{Enter}")
			Return
		}
		Else If (vars.system.click = 2) && LLK_Progress(vars.hwnd.geartracker["delbar_" control], "RButton")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gear", control)
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gems", control)
			vars.leveltracker.gear.RemoveAt(LLK_HasVal(vars.leveltracker.gear, control))
		}
		Else Return
	}
	Else LLK_ToolTip("no action")

	Geartracker_GUI()
}

Geartracker_Add()
{
	global vars, settings

	v_class := v_error := ""
	item := vars.omnikey.item, profile := settings.leveltracker.profile
	If (item.rarity != Lang_Trans("items_unique")) && !V1InStr(item.name, "Flask", 1)
		v_class := V1SubStr(vars.omnikey.item.class_copy, V1InStr(vars.omnikey.item.class_copy, " ",,, LLK_InStrCount(vars.omnikey.item.class_copy, " ")) + 1), v_class := (settings.general.lang_client = "english") ? (V1InStr("boots,gloves", v_class) ? v_class : V1SubStr(v_class, 1, -1)) : v_class, v_class := LLK_StringCase(v_class)

	If !vars.omnikey.item.lvl_req
		v_error := V1Array(Lang_Trans("lvltracker_gearadd", 4), 2, "red")
	Else If (vars.omnikey.item.lvl_req < vars.log.level)
		v_error := V1Array(Lang_Trans("lvltracker_gearadd", 3), 2, "yellow")
	Else If !Blank(LLK_HasVal(vars.leveltracker.gear, "(" vars.omnikey.item.lvl_req ") " (v_class ? v_class ": " : "") vars.omnikey.item.name_copy))
		v_error := V1Array(Lang_Trans("lvltracker_gearadd", 2), 1.5, "red")

	If v_error
	{
		LLK_ToolTip(v_error.1, v_error.2,,,, v_error.3)
		Return
	}
	Else LLK_ToolTip(Lang_Trans("lvltracker_gearadd"), 1,,,, "lime")
	vars.leveltracker.gear.Push(LLK_StringCase("(" vars.omnikey.item.lvl_req ") " . (v_class ? v_class ": " : "") vars.omnikey.item.name_copy))
	vars.leveltracker.gear := LLK_ArraySort(vars.leveltracker.gear)
	ErrorLevel := EUI_Status(IniWrite, 1, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gear", LLK_StringCase("(" vars.omnikey.item.lvl_req ") " . (v_class ? v_class ": " : "") vars.omnikey.item.name_copy))
	Geartracker_GUI()
}

Geartracker_GUI(mode := "")
{
	global vars, settings
	static toggle := 0

	v_geartracker := hwnd_old := hwnd0 := hwnd := x0 := y0 := w0 := h0 := ""
	color := y := h := ellipsis := x := w := hwnd1 := ""
	gems := count := 0
	toggle := !toggle, v_GUI_name := "geartracker" toggle
	If (mode = "toggle") && WinExist("ahk_id " vars.hwnd.geartracker.main)
		LLK_Overlay(vars.hwnd.geartracker.main, "destroy")
	Else
	{
		v_geartracker := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ", "geartracker")
		LLKGui.Color(v_GUI_name, "Black")
		LLKGui.Margin(v_GUI_name, settings.general.fWidth/2, settings.general.fHeight/8)
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize " cWhite", vars.system.font)
		hwnd_old := vars.hwnd.geartracker.main, vars.hwnd.geartracker := V1Map("main", v_geartracker)

		LLKGui.Add(v_GUI_name, "Text", "Section" . (Blank(settings.general.character) || !vars.log.level ? " cRed" : ""), Lang_Trans("lvltracker_gearlist") " " (Blank(settings.general.character) ? "unknown" : settings.general.character) " (" vars.log.level ")")
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize - 2)
		hwnd0 := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1 ", "HBitmap:*" vars.pics.global.help)
		hwnd := LLKGui.Add(v_GUI_name, "Checkbox", "xs Section gGeartracker  checked" vars.leveltracker.gearfilter, Lang_Trans("lvltracker_gear5levels"))
		vars.hwnd.geartracker.filter := hwnd, vars.hwnd.help_tooltips["geartracker_about"] := hwnd0
		EUI_Position(ControlGetPos, &x0, &y0, &w0, &h0, hwnd)
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize)

		;If !Blank(settings.general.character)
			For index, item in vars.leveltracker.gear
			{
				gems += (V1InStr(item, "gem:") ? 1 : 0)
				If vars.leveltracker.gearfilter && (V1SubStr(item, 2, 2) > vars.log.level + 5)
					Continue
				color := (V1SubStr(item, 2, 2) <= vars.log.level) ? " cLime" : ""
				count += (color ? 1 : 0)
				If (y + h >= vars.client.h*0.75)
				{
					If !ellipsis
					{
						LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans", "[...]")
						ellipsis := 1
					}
					Continue
				}
				hwnd := LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans gGeartracker  Section" . (A_Index = 1 ? " y+" settings.leveltracker.fHeight*0.25 : "") color, (StrLen(item) > 35) ? V1SubStr(item, 1, 35) : item)
				vars.hwnd.geartracker["select_" item] := hwnd
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp BackgroundBlack cRed Disabled  Vertical range0-500", 0)
				vars.hwnd.geartracker["delbar_" item] := hwnd
				If (StrLen(item) > 35)
					LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans" color, "[...]")
				EUI_Position(ControlGetPos, &x, &y, &w, &h, hwnd)
			}
		count := !count ? 0 : count, vars.leveltracker.gear_ready := count
		If count
		{
			LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize - 2)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs Border BackgroundTrans gGeartracker  cLime", " " Lang_Trans("lvltracker_clearequip") " ")
			hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack cRed Vertical Disabled  range0-500", 0)
			vars.hwnd.geartracker["clear"] := hwnd, vars.hwnd.geartracker["delbar_clear"] := vars.hwnd.help_tooltips["geartracker_clear highlighted"] := hwnd1
		}
		If gems
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section " (count ? "ys" : "xs") " Border BackgroundTrans gGeartracker ", " " Lang_Trans("lvltracker_cleargems") " ")
			hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack cRed Vertical Disabled  range0-500", 0)
			vars.hwnd.geartracker["clear_gems"] := hwnd, vars.hwnd.geartracker["delbar_gems"] := vars.hwnd.help_tooltips["geartracker_clear gems"] := hwnd1
		}
		LLKGui.Show(v_GUI_name, "NA x10000 y10000")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.geartracker.main)
		LLKGui.Show(v_GUI_name, (mode = "refresh" ? "Hide" : "NA") " x" vars.monitor.x + vars.client.xc - w//2 " y" vars.monitor.y + vars.client.yc - h / 2)
		LLK_Overlay(vars.hwnd.geartracker.main, (mode = "refresh") ? "hide" : "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")

		If WinExist("ahk_id " vars.hwnd.leveltracker.main)
			Leveltracker_Progress()
	}
}

Leveltracker(cHWND := "", v_hotkey := "")
{
	global vars, settings, Json, db
	static yesno := V1Map("0", "no", "1", "yes"), bandits := V1Array("none", "alira", "kraityn", "oak")

	bandit := condition := yTooltip := guide := wPreview := hPreview := hwnd_oldPreview := xPos := ""
	yPos := ErrorLevel := progress_check := start := v_loop := leaguestart := area_check := target_area := ""
	write := dummy_gui := xDummy := yDummy := ""
	If (cHWND = "condition")
	{
		bandit := settings.leveltracker["guide" settings.leveltracker.profile].info.bandit
		If !(condition := vars.leveltracker.guide.import[v_hotkey].condition) || condition && ((condition.1 = "league-start") && (LLK_HasVal(yesno, condition.2) = settings.leveltracker["guide" settings.leveltracker.profile].info.leaguestart) || (condition.1 = "bandit") && LLK_HasVal(condition.2, bandit))
			Return 1
		Else Return 0
	}

	If vars.leveltracker.fast ;block any input during fast-forwarding
		Return

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	check := LLK_HasVal(vars.hwnd.leveltracker, cHWND), profile := settings.leveltracker.profile
	If V1InStr(check, "dummy")
		Return

	If (check = "gear_ready")
	{
		Geartracker("toggle")
		Return
	}
	Else If V1InStr("+-", cHWND) || check || V1InStr(A_Gui, "settings_menu")
	{
		yTooltip := vars.leveltracker.coords.y1 - settings.general.fHeight + 1, yTooltip := (yTooltip < vars.monitor.y) ? vars.leveltracker.coords.y2 - 1 : yTooltip
		guide := vars.leveltracker.guide
		If (check = "?")
		{
			Leveltracker_PageDraw("guidepreview_main", 2, &wPreview, &hPreview, &hwnd_oldPreview), xPos := vars.general.xMouse - wPreview, yPos := vars.general.yMouse - hPreview
			Gui_CheckBounds(&xPos, &yPos, wPreview, hPreview)
			LLKGui.Show("guidepreview_main", "NA x" xPos " y" yPos)
			ErrorLevel := !KeyWait("LButton")
			vars.leveltracker.wait := 0
			Sleep(100)
			LLKGui.Destroy("guidepreview_main")
			Return
		}
		Else If (v_hotkey = 1 && check = "+") || (cHWND = "+") ;clicking the forward button
		{
			progress_check := guide.progress + 1
			While !Leveltracker("condition", progress_check + 1)
				progress_check += 1

			If (progress_check = guide.import.Count()) || (guide.group1[guide.group1.Count()] = guide.import[guide.import.Count()][guide.import[guide.import.Count()].Count()]) ;end-of-guide reached, can't go further
			{
				LLK_ToolTip(Lang_Trans("lvltracker_endreached"),, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, "yellow",,,, 1)
				ErrorLevel := !KeyWait("LButton")
				Return
			}
			start := A_TickCount, v_loop := 1, leaguestart := settings.leveltracker["guide" settings.leveltracker.profile].info.leaguestart
			While (v_loop = 1) && (GetKeyState("LButton", "P") && (cHWND = vars.hwnd.leveltracker["+"]) || settings.leveltracker.hotkeys && settings.leveltracker.hotkey_2 && GetKeyState(settings.leveltracker.hotkey_2, "P"))
				If (A_TickCount >= start + 1000)
					v_loop := 1000, vars.leveltracker.fast := 1, area_check := db.leveltracker.areaIDs.HasKey(vars.log.areaID)

			If (v_loop = 1000) && area_check ;check the remainder of the guide to see if there's a step involving the current location
			{
				area_check := 0
				For index, val in vars.leveltracker.guide.import
				{
					If (index <= vars.leveltracker.guide.progress) || val.condition && !Leveltracker("condition", index)
						Continue
					For index, line in (val.condition ? val.lines : val)
						If leaguestart && V1InStr(line, Lang_Trans("lvltracker_format_twink")) || !leaguestart && V1InStr(line, Lang_Trans("lvltracker_format_league"))
							Continue
						Else
							Loop Parse line, A_Space
								If V1InStr(A_LoopField, "areaid")
									target_area := V1StrReplace(A_LoopField, "areaid")
					If (target_area = vars.log.areaID)
					{
						area_check := 1
						Break
					}
				}
			}

			If (v_loop = 1000) && !area_check
			{
				LLK_ToolTip(Lang_Trans("lvltracker_fastforwarderror"), 3, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, "red",,,, 1)
				vars.leveltracker.fast := 0
				ErrorLevel := !KeyWait("LButton")
				Return
			}

			Loop v_loop
			{
				guide.progress += 1
				While !Leveltracker("condition", guide.progress + 1) && (guide.progress + 1 != guide.import.Count())
					guide.progress += 1

				Leveltracker_Progress(1)
				If LLK_HasVal(guide.group1, "an_end_to_hunger", 1) || LLK_HasVal(guide.group1, "act-tracker", 1) || (guide.target_area = vars.log.areaID)
					Break
			}
			ErrorLevel := EUI_Status(IniWrite, guide.progress, "ini" vars.poe_version "\leveling guide" settings.leveltracker.profile ".ini", "progress", "pages")
			vars.leveltracker.fast := 0, vars.leveltracker.last_manual := A_TickCount
			If (v_loop = 1000) ;band-aid fix to override the grace-period from manually switching guide pages
				vars.leveltracker.last_manual := A_TickCount - 30000
			ErrorLevel := !KeyWait("LButton")
			Return
		}
		If (v_hotkey = 1 && check = "-") || (cHWND = "-") ;clicking the backward button
		{
			If !guide.progress ;guide-start reached, can't to further
			{
				LLK_ToolTip(Lang_Trans("lvltracker_endreached"),, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, "yellow",,,, 1)
				ErrorLevel := !KeyWait("LButton")
				Return
			}
			start := A_TickCount, v_loop := 0
			While !v_loop && (GetKeyState("LButton", "P") && (cHWND = vars.hwnd.leveltracker["-"]) || settings.leveltracker.hotkeys && settings.leveltracker.hotkey_1 && GetKeyState(settings.leveltracker.hotkey_1, "P"))
				If (A_TickCount >= start + 1000)
					v_loop := 1

			If v_loop
			{
				Leveltracker_ProgressReset(settings.leveltracker.profile)
				Return
			}

			While !Leveltracker("condition", guide.progress) && guide.progress
				guide.progress -= 1

			ErrorLevel := EUI_Status(IniWrite, (vars.leveltracker.guide.progress := Max(vars.leveltracker.guide.progress - 1, 0)), "ini" vars.poe_version "\leveling guide" settings.leveltracker.profile ".ini", "progress", "pages")
			If !guide.progress && !Leveltracker("condition", 1)
				LLK_ToolTip(Lang_Trans("lvltracker_endreached"),, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, "yellow",,,, 1)
			Else Leveltracker_Progress(1)
			vars.leveltracker.last_manual := A_TickCount
			ErrorLevel := !KeyWait("LButton")
			Return
		}
		If (check = "drag")
		{
			If (v_hotkey = 2)
			{
				settings.leveltracker.xCoord := "", settings.leveltracker.yCoord := "", write := 1
				ErrorLevel := !KeyWait("RButton")
			}

			While (v_hotkey = 1) && GetKeyState("LButton", "P")
			{
				If !dummy_gui
				{
					LLKGui.New("dummy_gui", "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +E0x20")
					LLKGui.Margin("dummy_gui", 0, 0)
					LLKGui.Color("dummy_gui", "Black")
					EUI_Status(WinSetTransparent, 100 + settings.leveltracker.trans * 30)
					LLKGui.Add("dummy_gui", "Text", "Border w" vars.leveltracker.coords.w " h" vars.leveltracker.coords.h)
					LLKGui.Show("dummy_gui", "NA x10000 y10000")
					vars.leveltracker.drag := dummy_gui := 1, vars.leveltracker.fade := 0
				}
				LLK_Drag(vars.leveltracker.coords.w, vars.leveltracker.coords.h, &xDummy, &yDummy, 0, "dummy_gui", 1)
				Sleep(15)
			}
			vars.leveltracker.drag := 0, vars.general.drag := 0
			If !Blank(xDummy) || !Blank(yDummy)
			{
				settings.leveltracker.xCoord := xDummy, settings.leveltracker.yCoord := yDummy + (yDummy >= vars.monitor.h / 2 ? 2 : 0), write := 1
				LLKGui.Destroy("dummy_gui")
			}
			If write
			{
				ErrorLevel := EUI_Status(IniWrite, settings.leveltracker.xCoord, "ini" vars.poe_version "\leveling tracker.ini", "Settings", "x-coordinate")
				ErrorLevel := EUI_Status(IniWrite, settings.leveltracker.yCoord, "ini" vars.poe_version "\leveling tracker.ini", "Settings", "y-coordinate")
			}
		}
		If (check = "reset")
		{
			If (v_hotkey = 1)
				Leveltracker_Timer("pause")
			Else Leveltracker_Timer("reset")
		}
		Else Leveltracker_Progress(1)
	}

	If !V1InStr(vars.hwnd.radial.leveltracker ", " vars.hwnd.radial.leveltracker_text, cHWND) || V1InStr(A_Gui, "settings_menu")
		Return

	If settings.leveltracker.geartracker && Blank(vars.leveltracker.gear_ready)
		Geartracker_GUI("refresh")

	If !vars.hwnd.leveltracker.main
	{
		If !vars.leveltracker.guide.import.Count()
			Leveltracker_Load()
		If !vars.leveltracker.guide.import.Count()
		{
			LLK_ToolTip(Lang_Trans("lvltracker_guidemissing"), 2,,,, "red")
			vars.leveltracker.Delete("guide")
			Return
		}
		Leveltracker_Progress("init")
	}
	Else If !WinExist("ahk_id " vars.hwnd.leveltracker.main) && !vars.leveltracker.toggle
		Leveltracker_Progress("init")
	Else Leveltracker_Toggle("hide")
	;WinActivate, ahk_group poe_window
}

Leveltracker_Experience(arealevel := "", safe := 0, feature := "")
{
	global vars, settings

	exp_penalty := hideout := safezone := safezone_max := effective_difference := exp_multi := text := ""
	If !vars.log.level
		Return
	Else If vars.poe_version && (feature != "act-tracker")
		Return "???"

	arealevel := !arealevel ? vars.log.arealevel : arealevel, exp_penalty := V1Map(95, 1.069518717, 96, 1.129943503, 97, 1.2300123, 98, 1.393728223, 99, 1.666666667)
	If !vars.poe_version && (vars.log.level > 94)
		exp_penalty := (1/(1 + 0.1 * (vars.log.level - 94))) * (1/exp_penalty[vars.log.level])
	Else exp_penalty := 1

	If !vars.poe_version && (arealevel > 70)
		arealevel := (-0.03) * (arealevel**2) + (5.17 * arealevel) - 144.9
	If (feature != "horizon") && (V1InStr(vars.log.areaID, "_town") || (V1SubStr(vars.log.areaID, 1, 7) = "hideout"))
		arealevel := vars.log.level, hideout := 1

	overleveled := (vars.poe_version && vars.log.level > arealevel)
	safezone := Floor(3 + (vars.log.level/16)), safezone_min := vars.log.level - (vars.poe_version ? 0 : safezone), safezone_max := vars.log.level + safezone
	safezone_diff := LLK_IsBetween(arealevel, safezone_min, safezone_max) ? 0 : arealevel - (vars.log.level + safezone * (arealevel > vars.log.level ? 1 : (overleveled ? 0 : -1)))
	effective_difference := Max(Abs(vars.log.level - arealevel) - (overleveled ? 0 : safezone), 0), effective_difference := effective_difference**2.5
	exp_multi := (vars.log.level + 5) / (vars.log.level + 5 + effective_difference), exp_multi := exp_multi**(vars.poe_version ? 1.3 : 1.5)
	exp_multi := Max(exp_multi * exp_penalty, 0.01)
	text := (safe || exp_multi = 1 ? V1Round(exp_multi*100) : V1Round(exp_multi * 100, 1)) "%", text := hideout ? "100%" : text
	If safe
		text .= safezone_diff ? " (" (safezone_diff > 0 ? "+" : "") safezone_diff ")" : !safezone_diff ? Max(safezone_min, 1) " | " arealevel " | " safezone_max : ""
	Return text
}

Leveltracker_Fade()
{
	global vars, settings

	If !settings.leveltracker.fade || vars.leveltracker.tabfade || vars.leveltracker.drag || !vars.hwnd.leveltracker.main || (vars.leveltracker.last > A_TickCount) || !LLK_Overlay(vars.hwnd.leveltracker.main, "check") || !vars.leveltracker.toggle
		Return
	If (vars.leveltracker.last + settings.leveltracker.fadetime <= A_TickCount) && WinExist("ahk_id " vars.hwnd.leveltracker.main) && !(settings.leveltracker.fade_hover && LLK_IsBetween(vars.general.xMouse, vars.leveltracker.coords.x1, vars.leveltracker.coords.x2) && LLK_IsBetween(vars.general.yMouse, vars.leveltracker.coords.y1, vars.leveltracker.coords.y2)) && !vars.leveltracker.overlays && !V1InStr(vars.log.areaID, "_town")
		vars.leveltracker.fade := 1, Leveltracker_Toggle("hide", 0)
	Else If vars.hwnd.leveltracker.main && !WinExist("ahk_id " vars.hwnd.leveltracker.main) && ((settings.leveltracker.fade_hover && LLK_IsBetween(vars.general.xMouse, vars.leveltracker.coords.x1, vars.leveltracker.coords.x2) && LLK_IsBetween(vars.general.yMouse, vars.leveltracker.coords.y1, vars.leveltracker.coords.y2) && !GetKeyState(settings.hotkeys.movekey, "P")) || vars.leveltracker.overlays || V1InStr(vars.log.areaID, "_town"))
		vars.leveltracker.fade := 0, Leveltracker_Toggle("show")
}

Leveltracker_GemPickups(cHWND := "")
{
	global vars, settings, db, json
	static toggle := 0, colors := V1Array("CC0000", "00CC00", "0080FF"), wait := "", default_acts := "", skillsets_provisional := "", fSize := "", wDDL := ""

	check := ErrorLevel := start := width := xMouse := yMouse := xWin := yWin := ""
	height := xPos := yPos := index := input := pick := gem_name := hDDL := ""
	wList := hList := single_set := state := color := hwnd := wSkillsets := hwnd1 := ""
	handle := hSkillsets := hwnd_divider := divider := xSkillsets := ySkillsets := acts := DDL := ""
	quest_check := current := modified := v_break := yLast := hLast := hwnd_break := attribute := ""
	xLast := wLast := xLastDDL := wWin := hWin := ""
	If wait
		Return

	If !IsObject(vars.leveltracker_gempickups)
		vars.leveltracker_gempickups := V1Map()
	check := LLK_HasVal(vars.hwnd.leveltracker_gempickups, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	profile := settings.leveltracker.profile
	If !V1InStr(check, "winbar")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	If (check = "xbutton")
	{
		LLK_Overlay(vars.hwnd.leveltracker_gempickups.main, "destroy"), vars.hwnd.Delete("leveltracker_gempickups")
		Sleep(500)
		If WinActive("ahk_id " vars.hwnd.poe_client) || settings.general.dev && WinActive("ahk_exe Code.exe")
			Settings_menu("leveling tracker")
		Return
	}
	Else If (check = "winbar")
	{
		start := A_TickCount
		While GetKeyState("LButton", "P")
			If (A_TickCount >= start + 100)
			{
				If !width
				{
					MouseGetPos(&xMouse, &yMouse)
					EUI_Position(WinGetPos, &xWin, &yWin, &width, &height, "ahk_id " vars.hwnd.leveltracker_gempickups.main)
				}
				LLK_Drag(width, height, &xPos, &yPos, 1,,, xMouse - xWin, yMouse - yWin, 1)
				Sleep(10)
			}
		vars.general.drag := 0
		If !Blank(xPos)
			vars.leveltracker_gempickups.xPos := xPos, vars.leveltracker_gempickups.yPos := yPos
		Return
	}
	Else If V1InStr(check, "skillset_")
	{
		If (vars.system.click = 2) && !skillsets_provisional[control]
			Return
		Else If (vars.system.click = 1)
		{
			skillsets_provisional[control] := !skillsets_provisional[control]
			LLKGui.Control("+c" (skillsets_provisional[control] ? "Lime" : "Gray"), cHWND)
			LLKGui.Control("movedraw", cHWND)
		}

		For gem in vars.leveltracker.skillsets[control]
		{
			If (vars.system.click = 1) && skillsets_provisional[control]
			{
				LLKGui.Control("Text", vars.hwnd.leveltracker_gempickups[gem "_ddl"], Lang_Trans("global_act") " " default_acts[gem])
				LLKGui.Control("movedraw", vars.hwnd.leveltracker_gempickups[gem "_ddl"])
				LLKGui.Control("+Background" vars.settings.cButtons2, vars.hwnd.leveltracker_gempickups[gem "_bar"])
				Continue
			}
			Else For index, skillset in vars.leveltracker.skillsets
				If (index = control)
					Continue
				Else If vars.leveltracker.skillsets[index][gem] && skillsets_provisional[index]
					Continue 2

			LLKGui.Control("Text", vars.hwnd.leveltracker_gempickups[gem "_ddl"], (vars.system.click = 1 ? Lang_Trans("m_updater_skip") : Lang_Trans("global_act") " 6"))
			LLKGui.Control("movedraw", vars.hwnd.leveltracker_gempickups[gem "_ddl"])
			LLKGui.Control("+Background" (vars.system.click = 1 ? "Red" : "Yellow"), vars.hwnd.leveltracker_gempickups[gem "_bar"])
		}
		Return
	}
	Else If V1InStr(check, "_ddl")
	{
		gem := V1StrReplace(check, "_ddl")
		If Blank(input := Gui_DropDownList(vars.ddl.gempickups[gem], LLK_WinGetPos(cHWND, "array"), "Center"))
			Return
		Loop Parse input
			pick .= (IsNumber(A_LoopField) ? A_LoopField : "")

		LLKGui.Control("+Background" (default_acts[gem] != pick ? (!pick ? "Red" : "Yellow") : vars.settings.cButtons2), vars.hwnd.leveltracker_gempickups[gem "_bar"])
		vars.ddl.gempickups[gem].current := input
		Return
	}
	Else If (check = "save")
	{
		vars.leveltracker["PoB" profile].vendors := V1Map(), vars.leveltracker["PoB" profile]["active skillsets"] := V1Array()
		For kControl, vControl in vars.hwnd.leveltracker_gempickups
			If V1InStr(kControl, "_ddl")
			{
				gem_name := V1StrReplace(kControl, "_ddl"), input := LLK_ControlGet(vControl), pick := ""
				Loop Parse input
					pick .= (IsNumber(A_LoopField) ? A_LoopField : "")
				vars.leveltracker["PoB" profile].vendors[gem_name] := (IsNumber(pick) ? pick : 0)
			}
		ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(vars.leveltracker["PoB" profile].vendors) "`"", "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "vendors")
		ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(skillsets_provisional) "`"", "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active skillsets")
		For index, val in skillsets_provisional
			vars.leveltracker["PoB" profile]["active skillsets"][index] := val
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress()
		LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
		Return
	}
	Else If (check = "reset")
	{
		wait := 1, vars.leveltracker["PoB" profile].vendors := V1Map(), vars.leveltracker["PoB" profile]["active skillsets"] := V1Array()
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "vendors")
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active skillsets")
		For index in skillsets_provisional
			skillsets_provisional[index] := vars.leveltracker["PoB" profile]["active skillsets"][index] := 1
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress()
	}
	Else If check
	{
		LLK_ToolTip("no action")
		Return
	}

	If (fSize != settings.leveltracker.fSize)
	{
		fSize := settings.leveltracker.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_act") " 1", Lang_Trans("global_act") " 2", Lang_Trans("global_act") " 3", Lang_Trans("global_act") " 4", Lang_Trans("global_act") " 6", Lang_Trans("m_updater_skip")), fSize, &wDDL, &hDDL)
	}

	toggle := !toggle, v_GUI_name := "leveltracker_gempickups" toggle, margin := settings.general.fWidth//2
	While Mod(margin, 2)
		margin += 1
	hwnd_manager := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, -1, -1)
	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_gempickups.main, vars.hwnd.leveltracker_gempickups := V1Map("main", hwnd_manager)

	hwnd_winbar := LLKGui.Add(v_GUI_name, "Text", "Section x-1 y-1 Center Border gLeveltracker_GemPickups ", " exile ui: " Lang_Trans("lvltracker_gempickups") " (" Lang_Trans("lvltracker_editor_slot") " " (!profile ? 1 : profile) ") ")
	hwnd_help := LLKGui.Add(v_GUI_name, "Pic", " ys BackgroundTrans Border hp-2 w-1 ", "HBitmap:*" vars.pics.global.help)
	hwnd_xbutton := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gLeveltracker_GemPickups  w" settings.leveltracker.fWidth * 2, "x")
	vars.hwnd.leveltracker_gempickups.xbutton := hwnd_xbutton, vars.hwnd.leveltracker_gempickups.winbar := hwnd_winbar
	vars.hwnd.help_tooltips.leveltrackergems_general := hwnd_help

	If !vars.leveltracker.guide.import.Count()
		Leveltracker_Load()

	dimensions := V1Array(), gems := V1Map(), character_class := vars.leveltracker["PoB" profile].class, default_acts := V1Map()
	For index, gem in vars.leveltracker.guide.gems_initial
		If !V1InStr(gem, "quicksilver")
			gem_name := (db.leveltracker.gems[gem].name ? db.leveltracker.gems[gem].name : gem) , gems[gem] := 1, dimensions.Push(" " . (gem_name != "barrage support" ? V1StrReplace(gem_name, " support") : gem_name))
	LLK_PanelDimensions(dimensions, settings.leveltracker.fSize, &wList, &hList,,, 0)

	dimensions := V1Array(), skillsets_provisional := V1Array()

	If (single_set := (vars.leveltracker["PoB" profile].gems.Count() = 1))
		LLKGui.Add(v_GUI_name, "Text", "Hidden Section x" margin " y+" margin " w10", " ")
	Else If (vars.leveltracker["PoB" profile].gems.Count() > 1)
		For outer in V1Array(1, 2)
		{
			For index, val in vars.leveltracker["PoB" profile].gems
				If (outer = 1)
					dimensions.Push(val.title), skillsets_provisional[index] := (Blank(state := vars.leveltracker["PoB" profile]["active skillsets"][index]) ? 1 : state)
				Else
				{
					color := (skillsets_provisional[index] = 0 ? "Gray" : "Lime")
					hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "Section x" margin " y+" margin : "xs y+" margin) " w" wSkillsets " c" color " Border BackgroundTrans gLeveltracker_GemPickups ", " " val.title)
					hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
					vars.hwnd.leveltracker_gempickups["skillset_" index] := hwnd
					vars.hwnd.leveltracker_gempickups["skillset_" index "_bar"] := vars.hwnd.help_tooltips["leveltrackergems_skillsets" handle] := hwnd1, handle .= "|"
				}
			If (outer = 1)
				LLK_PanelDimensions(dimensions, settings.leveltracker.fSize, &wSkillsets, &hSkillsets)
			Else
			{
				hwnd_divider := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " w2 h5 Border ")
				divider := LLK_ControlGetPos(hwnd_divider)
			}
		}

	If vars.hwnd.leveltracker_gempickups.skillset_1
		EUI_Position(ControlGetPos, &xSkillsets, &ySkillsets, &wSkillsets, &hSkillsets, hwnd)

	vars.ddl.gempickups := V1Map(), xMax := 0
	For gem in gems
	{
		If !db.leveltracker.gems[gem]
			Continue
		acts := V1Array(), DDL := V1Array(), gem_name := (db.leveltracker.gems[gem].name ? db.leveltracker.gems[gem].name : gem), gem_name := (gem_name != "barrage support" ? V1StrReplace(gem_name, " support") : gem_name)
		quest_check := V1Map()
		For Quest, oQuest in db.leveltracker.gems[gem].quests
			If oQuest.vendor && (!oQuest.vendor.Count() || LLK_HasVal(oQuest.vendor, character_class)) || oQuest.quest && (!oQuest.quest.Count() || LLK_HasVal(oQuest.quest, character_class))
				acts[db.leveltracker.gems._quests[Quest].act] := 1, quest_check[quest] := 1
		default_acts[gem] := acts.MinIndex(), acts.0 := 1, acts.6 := 1

		For act in acts
			DDL.Push(!act ? Lang_Trans("m_updater_skip") : Lang_Trans("global_act") " " act)
		act := vars.leveltracker["PoB" profile].vendors[gem], act := (!IsNumber(act) ? default_acts[gem] : act), current := (!act ? Lang_Trans("m_updater_skip") : Lang_Trans("global_act") " " act)
		modified := (!Blank(vars.leveltracker["PoB" profile].vendors[gem]) && (default_acts[gem] != vars.leveltracker["PoB" profile].vendors[gem]) ? (vars.leveltracker["PoB" profile].vendors[gem] = 0 ? 2 : 1) : 0)

		If (v_break := (yLast + hLast >= Max(vars.monitor.h * 0.6, (xSkillsets ? ySkillsets + hSkillsets : 0))) ? 1 : 0)
		{
			hwnd_break := LLKGui.Add(v_GUI_name, "Progress", "Hidden Disabled  xs xp y+0 w2 h" margin, 0)
			If !single_set
				LLKGui.Control("movedraw", hwnd_divider, "h" yLast + hLast - divider.y)
		}

		hwnd := LLKGui.Add(v_GUI_name, "Text", (!vars.ddl.gempickups.Count() ? (single_set ? "Section xp yp" : "Section ys x+" margin) : (v_break ? "Section ys x" xMax + margin : "xs y+" margin)) " w" wDDL " Center Border BackgroundTrans  gLeveltracker_GemPickups", current)
		hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  Background" (modified ? (modified = 2 ? "Red" : "Yellow") : vars.settings.cButtons2) " c" vars.settings.cButtons, 100)
		vars.ddl.gempickups[gem] := V1Map("cHWND", hwnd, "color", "Black", "current", current, "fSize", fSize, "list", DDL.Clone())
		vars.hwnd.leveltracker_gempickups[gem "_ddl"] := hwnd, vars.hwnd.leveltracker_gempickups[gem "_bar"] := hwnd1
		LLKGui.Font(v_GUI_name, (quest_check.Count() < 3 && quest_check["a fixture of fate"] ? "underline" : "norm"))

		color := ((attribute := db.leveltracker.gems[gem].attribute) ? colors[attribute] : "White")
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin/2 " yp hp 0x200  c" color, gem_name)
		EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd)
		vars.hwnd.leveltracker_gempickups[gem "_panel"] := hwnd, xMax := Max(xMax, xLast + wLast)
		LLKGui.Font(v_GUI_name, "norm")
	}
	EUI_Position(ControlGetPos, &xLastDDL, , , , hwnd1)

	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize + 12)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin " Border BackgroundTrans gLeveltracker_GemPickups  cLime", " " Lang_Trans("global_save") " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
	vars.hwnd.leveltracker_gempickups.save := hwnd, vars.hwnd.help_tooltips["leveltrackergems_save-reset"] := hwnd1

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border BackgroundTrans gLeveltracker_GemPickups  cRed", " " Lang_Trans("global_reset") " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
	LLKGui.Add(v_GUI_name, "Progress", "Hidden Disabled xs y+0 w" xMax - xLastDDL + margin + 1 " h" margin, 0)
	vars.hwnd.leveltracker_gempickups.reset := hwnd, vars.hwnd.help_tooltips["leveltrackergems_save-reset|"] := hwnd1

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Status(ControlFocus, vars.hwnd.leveltracker_gempickups.xbutton)
	EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " hwnd_manager)
	EUI_Status(ControlMove, , , wWin - settings.leveltracker.fWidth * 2 - settings.leveltracker.fHeight + 2, , vars.hwnd.leveltracker_gempickups.winbar)
	EUI_Status(ControlMove, wWin - settings.leveltracker.fWidth * 2 - settings.leveltracker.fHeight + 1, , , , vars.hwnd.help_tooltips.leveltrackergems_general)
	EUI_Status(ControlMove, wWin - settings.leveltracker.fWidth * 2, , , , vars.hwnd.leveltracker_gempickups.xbutton)

	xPos := (Blank(vars.leveltracker_gempickups.xPos) ? vars.monitor.x + vars.monitor.w/2 - wWin/2 : vars.leveltracker_gempickups.xPos)
	yPos := (Blank(vars.leveltracker_gempickups.yPos) ? vars.monitor.y + vars.monitor.h/2 - hWin/2 : vars.leveltracker_gempickups.yPos)

	LLKGui.Show(v_GUI_name, "x" xPos " y" yPos)
	LLK_Overlay(hwnd_manager, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy"), wait := 0

	If (check = "reset")
		LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
}

Leveltracker_GuideEditor(cHWND)
{
	global vars, settings, db, json
	static wait := "", toggle := 0, profile := 0, icons := "", bandits := V1Array("none", "alira", "kraityn", "oak"), fSize := "", wPanels := "", wAreaHeader := "", wAreas := V1Array(), wOak := "", open_pages := ""

	check := new_profile := ini := ErrorLevel := targetProfile := xMouse := yMouse := xWin := ""
	yWin := width := height := xPos := yPos := v_type := fHeight := fWidth := ""
	count := outer := index := dump := check_cHWND := text := v_array := areaID := ""
	modified := types := options := input := page_content := wPreview0 := hPreview0 := hwnd_oldPreview := ""
	hwnd := focus := picked_rgb := search := match := guide_snapshot := hPanels := hAreaHeader := ""
	dimensions := wArea := hArea := xSize := ySize := wSize := hSize := xEdit := ""
	yEdit := hEdit := yPage := hPage := style := xPage := xPage0 := yPage0 := ""
	wPage0 := hPage0 := i := offset := page1 := panel := color := line_count := ""
	xCheck := yCheck := wCheck := hCheck := xDel := yDel := wDel := hDel := ""
	xPreview := yPreview := wPreview := hPreview := xAdd := yAdd := wAdd := hAdd := ""
	xCondition := yCondition := wCondition := option := xNone := yNone := wNone := hNone := ""
	xKraityn := yKraityn := wKraityn := hKraityn := wWin := hWin := ""
	If wait
		Return

	If !icons
		If vars.poe_version
			icons := V1Array(0, 1, 2, 3, 4, 5, 6, 7, "checkpoint", "waypoint", "portal", "arena", "quest_2", "help", "in-out2", "ring", "rune", "artificer", "jeweller", "gcp", "exa", "regal", "skill", "spirit", "support" , "trans", "aug", "alch")
		Else icons := V1Array(0, 1, 2, 3, 4, 5, 6, 7, "waypoint", "portal", "arena", "quest", "help", "craft", "lab", "in-out2")

	If !vars.leveltracker_editor.act
		vars.leveltracker_editor := V1Map("act", 1, "default_guide", json.load(LLK_FileRead("data\" settings.general.lang "\[leveltracker] default guide" vars.poe_version ".json")), "page", V1Array(1)) , vars.leveltracker_editor.default_guide := json.dump(vars.leveltracker_editor.default_guide)

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	act := vars.leveltracker_editor.act, page := vars.leveltracker_editor.page, guide := vars.leveltracker_editor.guide, guide_last := vars.leveltracker_editor.guide_last
	check := LLK_HasVal(vars.hwnd.leveltracker_editor, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If V1InStr(cHWND, "profile#")
	{
		new_profile := IsNumber(V1SubStr(cHWND, 0)) ? V1SubStr(cHWND, 0) : ""
		If (new_profile != profile)
		{
			vars.leveltracker_editor.act := 1, page := vars.leveltracker_editor.page := V1Array(1), vars.leveltracker_editor.guide := V1Array(), vars.leveltracker_editor.guide_last := V1Array()
			ini := IniBatchRead("ini" vars.poe_version "\leveling guide" new_profile ".ini")
			Loop vars.poe_version ? 6 : 10
				vars.leveltracker_editor.guide.Push(json.Load(ini.guide["act" A_Index])), vars.leveltracker_editor.guide_last.Push(json.Load(ini.guide["act" A_Index]))
			vars.leveltracker_editor.guide_last_json := json.dump(vars.leveltracker_editor.guide), profile := new_profile
		}
	}
	Else If V1InStr(cHWND, "default#") || (check = "reset")
	{
		If (check = "reset") && LLK_Progress(vars.hwnd.leveltracker_editor.reset_bar, "LButton")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress")
		Else If (check = "reset")
			Return
		vars.leveltracker_editor.guide := json.Load(vars.leveltracker_editor.default_guide), vars.leveltracker_editor.guide_last := json.Load(vars.leveltracker_editor.default_guide)
		vars.leveltracker_editor.guide_last_json := json.dump(vars.leveltracker_editor.guide), targetProfile := (check = "reset" ? profile : (IsNumber(V1SubStr(cHWND, 0)) ? V1SubStr(cHWND, 0) : ""))
		Leveltracker_GuideEditor("save#" targetProfile)
		If FileExist("ini" vars.poe_version "\leveling guide" targetProfile ".ini")
			ErrorLevel := EUI_Status(IniWrite, (V1Ensure(settings.leveltracker, "guide" targetProfile, "info").custom := 0), "ini" vars.poe_version "\leveling guide" targetProfile ".ini", "Info", "custom")
		vars.leveltracker_editor.guide_updated := 1

		If V1InStr(cHWND, "default")
		{
			profile := 0
			If !vars.poe_version && !settings.leveltracker["guide" targetProfile].info.bandit
				If !IsObject(settings.leveltracker["guide" targetProfile].info)
					settings.leveltracker["guide" targetProfile].info := V1Map("bandit", "none")
				Else settings.leveltracker["guide" targetProfile].info.bandit := "none"
			If (vars.settings.active = "leveling tracker")
				Settings_menu("leveling tracker")
			Return
		}
		Else If (targetProfile = settings.leveltracker.profile)
		{
			Leveltracker_Load()
			If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
				Leveltracker_Progress(1)
		}
	}
	Else
	{
		If (check = "xbutton")
		{
			ErrorLevel := !KeyWait("LButton")
			LLK_Overlay(vars.hwnd.leveltracker_editor.main, "destroy"), vars.hwnd.leveltracker_editor.main := ""
			Sleep(500)
			If WinActive("ahk_id " vars.hwnd.poe_client) || settings.general.dev && WinActive("ahk_exe Code.exe")
				If vars.leveltracker_editor.guide_updated
					Settings_menu(), vars.leveltracker_editor.guide_updated := 0
				Else LLK_Overlay(vars.hwnd.settings.main, "show")
			Return
		}
		Else If V1InStr(cHWND, "Wheel")
		{
			If V1InStr(cHWND, "up") && (vars.leveltracker_editor.page[act] = 1) || V1InStr(cHWND, "down") && open_pages[vars.leveltracker_editor.guide[act].Count()]
				Return
			vars.leveltracker_editor.page[act] += V1InStr(cHWND, "up") ? -1 : 1
		}
		Else If (check = "winbar")
		{
			MouseGetPos(&xMouse, &yMouse)
			EUI_Position(WinGetPos, &xWin, &yWin, &width, &height, "ahk_id " vars.hwnd.leveltracker_editor.main)
			While GetKeyState("LButton", "P")
			{
				LLK_Drag(width, height, &xPos, &yPos, 1,,, xMouse - xWin, yMouse - yWin, 1)
				Sleep(15)
			}
			vars.general.drag := 0
			If !Blank(xPos)
				vars.leveltracker_editor.xPos := xPos, vars.leveltracker_editor.yPos := yPos
			Return
		}
		Else If V1InStr(check, "act_")
			vars.leveltracker_editor.act := act := control, vars.leveltracker_editor.page[act] := !vars.leveltracker_editor.page[act] ? 1 : vars.leveltracker_editor.page[act]
		Else If V1InStr(check, "page_")
			vars.leveltracker_editor.page[act] := control
		Else If V1InStr(check, "font_")
		{
			If IsNumber(V1SubStr(control, 1, 1))
				v_type := V1SubStr(control, 1, 1), control := V1SubStr(control, 2)

			If (control = "plus")
				settings.leveltracker["fSize_editor" v_type] += 1
			Else If (control = "reset")
				settings.leveltracker["fSize_editor" v_type] := settings.leveltracker.fSize
			Else If (control = "minus") && (settings.leveltracker["fSize_editor" v_type] > 10)
				settings.leveltracker["fSize_editor" v_type] -= 1
			Else Return

			ErrorLevel := EUI_Status(IniWrite, settings.leveltracker["fSize_editor" v_type], "ini" vars.poe_version "\leveling tracker.ini", "settings", "font-size editor" . (v_type ? " text" : ""))
			If !v_type
			{
				LLK_FontDimensions(settings.leveltracker.fSize_editor, &fHeight, &fWidth), settings.leveltracker.fWidth_editor := fWidth, settings.leveltracker.fHeight_editor := fHeight
				settings.leveltracker.fSize_editor2 := settings.leveltracker.fSize_editor - 2
				LLK_FontDimensions(settings.leveltracker.fSize_editor2, &fHeight, &fWidth), settings.leveltracker.fWidth_editor2 := fWidth, settings.leveltracker.fHeight_editor2 := fHeight
			}
		}
		Else If (check = "save") || V1InStr(cHWND, "save#") ;clicking "save changes", or manually calling the function to save the default guide into a specific slot-#
		{
			If !V1InStr(cHWND, "#") && !LLK_Progress(vars.hwnd.leveltracker_editor.savebar, "LButton")
				Return

			targetProfile := (V1InStr(cHWND, "#") ? (IsNumber(V1SubStr(cHWND, 0)) ? V1SubStr(cHWND, 0) : "") : profile)
			Loop vars.poe_version ? 6 : 10
			{
				Loop (count := guide[(outer := A_Index)].Count()) ;remove blank pages
				{
					index := count - (A_Index - 1)
					If !guide[outer][index].Count()
						guide[outer].RemoveAt(index)
				}
				dump .= (!dump ? "" : "`n") "act" A_Index "=`"" json.dump(guide[A_Index]) "`""
			}

			If FileExist("ini" vars.poe_version "\leveling guide" targetProfile ".ini")
			{
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" targetProfile ".ini", "Guide")
				If !settings.general.dev
					ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" targetProfile ".ini", "Progress", "pages")
			}
			Else ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling guide" targetProfile ".ini", "Info")

			ErrorLevel := EUI_Status(IniWrite, dump, "ini" vars.poe_version "\leveling guide" targetProfile ".ini", "Guide")
			If V1InStr(cHWND, "#")
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.custom := (vars.leveltracker_editor.default_guide != json.dump(guide))), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "custom")
			vars.leveltracker_editor.guide_updated := 1

			If (profile = settings.leveltracker.profile)
			{
				Leveltracker_Load()
				If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
					Leveltracker_Progress(1)
			}
			guide_last := vars.leveltracker_editor.guide_last := LLK_CloneObject(vars.leveltracker_editor.guide), vars.leveltracker_editor.guide_last_json := json.dump(guide_last)
		}
		Else If (check = "discard")
		{
			If !LLK_Progress(vars.hwnd.leveltracker_editor.discardbar, "LButton")
				Return
			guide := vars.leveltracker_editor.guide := LLK_CloneObject(vars.leveltracker_editor.guide_last)
		}
		Else If V1InStr(check, "textfield_") || (check_cHWND := V1InStr(cHWND, "textfield_"))
		{
			control := check_cHWND ? V1SubStr(cHWND, V1InStr(cHWND, "_") + 1) : control
			text := LLK_ControlGet(check_cHWND ? vars.hwnd.leveltracker_editor[cHWND] : cHWND), text := Trim(text, " `r`n"), v_array := V1Array()
			Loop Parse text, "`n", A_Space
				v_array.Push(A_LoopField), areaID := V1InStr(A_LoopField, "areaid") && !V1InStr(A_LoopField, "(hint)_") ? 1 : areaID

			If guide[act][control].condition.1
				vars.leveltracker_editor.guide[act][control].lines := v_array.Clone()
			Else vars.leveltracker_editor.guide[act][control] := v_array.Clone()

			modified := (vars.leveltracker_editor.guide_last_json != json.dump(vars.leveltracker_editor.guide))
			LLKGui.Control("+c" (!areaID && !V1InStr(text, "act-tracker") && !(act = guide.Count() && control = guide[act].Count()) ? "Red" : (json.dump(guide_last[act][control]) != json.dump(guide[act][control]) ? "Blue" : "Black")), cHWND)
			LLKGui.Control("movedraw", cHWND)
			LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.save_text)
			LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.save)
			LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.savebar)
			LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.discard)
			LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.discardbar)
			LLKGui.Control((!modified ? "-" : "+") "Hidden", vars.hwnd.leveltracker_editor.export)
		}
		Else If V1InStr(check, "conditiontype_")
		{
			types := V1Array("", "league-start", "bandit"), options := V1Array("", V1Array("yes", "no"), bandits), v_type := LLK_ControlGet(cHWND)
			vars.leveltracker_editor.guide[act][control] := V1Map("condition", V1Array(types[v_type], (v_type = 3) ? V1Array(options[v_type].1) : options[v_type].1))
			Leveltracker_GuideEditor("textfield_" control)
		}
		Else If V1InStr(check, "leaguestart_")
			vars.leveltracker_editor.guide[act][control].condition.2 := (LLK_ControlGet(cHWND) = 1 ? "yes" : "no")
		Else If V1InStr(check, "bandit")
		{
			input := V1SubStr(check, V1InStr(check, "_") - 1, 1)
			If (check := LLK_HasVal(vars.leveltracker_editor.guide[act][control].condition.2, bandits[input]))
				vars.leveltracker_editor.guide[act][control].condition.2.RemoveAt(check)
			Else vars.leveltracker_editor.guide[act][control].condition.2.Push(bandits[input])

			If V1InStr("40", vars.leveltracker_editor.guide[act][control].condition.2.Count())
				vars.leveltracker_editor.guide[act][control] := vars.leveltracker_editor.guide[act][control].lines.Clone()
		}
		Else If V1InStr(check, "preview_")
		{
			page_content := Trim(LLK_ControlGet(vars.hwnd.leveltracker_editor["textfield_" control]), " `r`n"), page_content := V1Split(page_content, "`n", " ")
			vars.leveltracker_editor.dummy_guide := V1Map("group1", page_content.Clone())
			Leveltracker_PageDraw("guidepreview_main", 1, &wPreview0, &hPreview0, &hwnd_oldPreview)
			LLKGui.Show("guidepreview_main", "NA x" vars.general.xMouse - wPreview0 " y" vars.general.yMouse - hPreview0 " w" wPreview0 " h" hPreview0)
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
			vars.leveltracker.wait := 0
			LLKGui.Destroy("guidepreview_main")
			Return
		}
		Else If V1InStr(check, "addpanel_")
			vars.leveltracker_editor.guide[act].InsertAt(control, V1Array())
		Else If V1InStr(check, "removepanel_")
		{
			If (guide[act].Count() < 2)
			{
				LLK_ToolTip(Lang_Trans("global_error"),,,,, "Red")
				Return
			}
			If LLK_Progress(vars.hwnd.leveltracker_editor["removepanelbar_" control], "LButton")
				vars.leveltracker_editor.guide[act].RemoveAt(control)
			Else Return
		}
		Else If V1InStr(check, "pastearea_") || V1InStr(check, "pasteicon_")
		{
			ErrorLevel := !KeyWait("LButton")
			hwnd := EUI_Value(ControlGetFocus, "ahk_id " vars.hwnd.leveltracker_editor.main)
			If !(focus := LLK_HasVal(vars.hwnd.leveltracker_editor, hwnd)) || !V1InStr(focus, "textfield_")
				Return
			Sleep(50)
			If V1InStr(check, "pastearea_")
				A_Clipboard := "areaid" control (V1InStr(control, "_town") ? " (img:town" V1StrReplace(vars.poe_version, " ") ")" : "") " `;`; " db.leveltracker.areaIDs[control].name
			Else A_Clipboard := "(img:" control ")"
			SendInput("^{v}")
			Return
		}
		Else If V1InStr(check, "highlight_")
		{
			A_Clipboard := ""
			ErrorLevel := !KeyWait("LButton")
			Sleep(50)
			SendInput("^{c}")
			ErrorLevel := !ClipWait(0.1)
			If Blank(A_Clipboard)
			{
				LLK_ToolTip("no text selected", 1,,,, "Red")
				Return
			}
			If (control = "hint")
				A_Clipboard := "(hint)__ " . A_Clipboard
			Else If V1InStr(control, "quest")
				A_Clipboard := (control = "quest-name" ? "<" : "(quest:") . V1StrReplace(A_Clipboard, " ", "_") . (control = "quest-name" ? ">" : ")")
			Else
			{
				picked_rgb := RGB_Picker()
				If Blank(picked_rgb)
					Return
				A_Clipboard := "(color:" picked_rgb ")" . V1StrReplace(A_Clipboard, " ", "_")
			}
			SendInput("^{v}")
			Return
		}
		Else If (check = "export")
		{
			A_Clipboard := json.dump(vars.leveltracker_editor.guide,, "  ")
			LLK_ToolTip("guide data copied`nto clipboard", 2,,,, "Lime")
			Return
		}
		Else If (check != "search")
		{
			LLK_ToolTip("no action")
			Return
		}

		If (check = "search") || V1InStr(check, "textfield_") || check_cHWND
		{
			If (check = "search")
				search := vars.leveltracker_editor.search := LLK_ControlGet(cHWND)

			For index, val in vars.leveltracker_editor.guide[act]
			{
				match := 0
				If vars.leveltracker_editor.search && (StrLen(vars.leveltracker_editor.search) >= 3)
					For iLine, vLine in (val.lines ? val.lines : val)
						If (match := V1RegExMatch(vLine, "i)" V1StrReplace(vars.leveltracker_editor.search, " ", ".")))
							Break

				LLKGui.Control("+c" (match ? "Lime" : (!vars.poe_version && vars.leveltracker_editor.guide[act][A_Index].condition.1 = "bandit" ? "Yellow" : "White")), vars.hwnd.leveltracker_editor["page_" index])
				LLKGui.Control("movedraw", vars.hwnd.leveltracker_editor["page_" index])
			}
			Return
		}
	}

	guide := vars.leveltracker_editor.guide, guide_last := vars.leveltracker_editor.guide_last, act := vars.leveltracker_editor.act, page := vars.leveltracker_editor.page, wait := 1
	guide_snapshot := vars.leveltracker_editor.guide_snapshot := json.dump(guide), modified := (vars.leveltracker_editor.guide_last_json != guide_snapshot)
	If (page[act] > guide[act].Count())
		vars.leveltracker_editor.page[act] := guide[act].Count()
	toggle := !toggle, v_GUI_name := "leveltracker_editor" toggle, margin := settings.general.fWidth//2
	hwnd_editor := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, -1, -1)
	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_editor.main, vars.hwnd.leveltracker_editor := V1Map("main", hwnd_editor)

	hwnd_winbar := LLKGui.Add(v_GUI_name, "Text", "Section x-1 y-1 Center Border gLeveltracker_GuideEditor ", " exile ui: " Lang_Trans("lvltracker_editor") " (" Lang_Trans("lvltracker_editor_slot") " " (!profile ? 1 : profile) ") ")
	hwnd_xbutton := LLKGui.Add(v_GUI_name, "Text", "ys Center Border gLeveltracker_GuideEditor  w" settings.leveltracker.fWidth_editor * 2, "x")
	vars.hwnd.leveltracker_editor.xbutton := hwnd_xbutton, vars.hwnd.leveltracker_editor.winbar := hwnd_winbar

	If (fSize != settings.leveltracker.fSize_editor)
	{
		fSize := settings.leveltracker.fSize_editor, wOak := "", wAreas := V1Array()
		LLK_PanelDimensions(V1Array(Lang_Trans("global_uisize"), Lang_Trans("global_search")), fSize, &wPanels, &hPanels,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("lvltracker_editor_areas")), fSize, &wAreaHeader, &hAreaHeader,,, 0)
	}

	If !wAreas[act]
	{
		dimensions := V1Array()
		For index, highlight in V1Array("hint", "quest-name", "quest-item", "color")
			dimensions.Push(Lang_Trans("lvltracker_editor_" highlight))
		For index, v_object in db.leveltracker.areas[act]
			dimensions.Push(v_object.name)
		dimensions.Push(db.leveltracker.areas[act + 1].1.name)
		LLK_PanelDimensions(dimensions, settings.leveltracker.fSize_editor, &wArea, &hArea), wAreas[act] := Max(wArea, wAreaHeader)
	}

	LLKGui.Font(v_GUI_name, "underline")
	LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans x" margin " y+" margin, Lang_Trans("lvltracker_editor_areas"))
	LLKGui.Font(v_GUI_name, "norm")
	LLKGui.Add(v_GUI_name, "Progress", "Disabled Hidden ys hp w" margin + 1)

	For index, v_object in db.leveltracker.areas[act]
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "y+" margin : "") " Section xs Border  gLeveltracker_GuideEditor w" wAreas[act] . (v_object.id = "labyrinth_airlock" ? " c569777" : ""), " " v_object.name)
		vars.hwnd.leveltracker_editor["pastearea_" v_object.id] := hwnd
	}

	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs Border  gLeveltracker_GuideEditor cYellow w" wAreas[act], " " db.leveltracker.areas[act + 1].1.name)
	vars.hwnd.leveltracker_editor["pastearea_" db.leveltracker.areas[act + 1].1.id] := hwnd

	LLKGui.Add(v_GUI_name, "Progress", "Disabled Hidden ys hp w" margin + 1)

	LLKGui.Font(v_GUI_name, "underline")
	LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin*2, Lang_Trans("lvltracker_editor_highlight"))
	LLKGui.Font(v_GUI_name, "norm")
	For index, highlight in V1Array("hint", "quest-name", "quest-item", "color")
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "y+" margin : "") " Section xs Border  gLeveltracker_GuideEditor w" wAreas[act], " " Lang_Trans("lvltracker_editor_" highlight))
		vars.hwnd.leveltracker_editor["highlight_" highlight] := hwnd
	}

	LLKGui.Font(v_GUI_name, "underline")
	LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin*2, Lang_Trans("lvltracker_editor_icons"))
	LLKGui.Font(v_GUI_name, "norm")
	For index, icon in icons
	{
		If (icon != "help") && !vars.pics.leveltracker[icon]
			vars.pics.leveltracker[icon] := LLK_ImageCache("img\GUI\leveling tracker\" icon ".png",, settings.leveltracker.fHeight - 2)
		hwnd := LLKGui.Add(v_GUI_name, "Pic", (index = 1 || index = 9 || vars.poe_version && (index = 16 || index = 26) ? "Section xs y+" (index = 4 ? -1 : margin) : "ys") " Border hp" (index = 1 ? "" : "-2") " w-1 gLeveltracker_GuideEditor ", "HBitmap:*" (icon = "help" ? vars.pics.global.help : vars.pics.leveltracker[icon]))
		vars.hwnd.leveltracker_editor["pasteicon_" icon] := hwnd
	}

	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section ys x" margin * 3 + wAreas[act] " y" settings.leveltracker.fHeight_editor + margin "  w" wPanels, Lang_Trans("global_uisize") " ")
	EUI_Position(ControlGetPos, &xSize, &ySize, &wSize, &hSize, hwnd)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+0 Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "–")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "r")
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "+")
	vars.hwnd.leveltracker_editor["font_minus"] := hwnd, vars.hwnd.leveltracker_editor["font_reset"] := hwnd1, vars.hwnd.leveltracker_editor["font_plus"] := hwnd2

	LLKGui.Add(v_GUI_name, "Text", "ys x+" margin, Lang_Trans("global_font") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+0 Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "–")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "r")
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys Border  gLeveltracker_GuideEditor Center w" settings.leveltracker.fWidth_editor * 2, "+")
	vars.hwnd.leveltracker_editor["font_1minus"] := hwnd, vars.hwnd.leveltracker_editor["font_1reset"] := hwnd1, vars.hwnd.leveltracker_editor["font_1plus"] := hwnd2

	LLKGui.Add(v_GUI_name, "Text", "ys x+" margin, Lang_Trans("lvltracker_editor_acts") " ")
	For index, vAct in (vars.poe_version ? V1Array(1, 2, 3, 4, 5, 6) : V1Array(1, 2, 3, 4, 5, 6, 7, 8, 9, 10))
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border Center BackgroundTrans gLeveltracker_GuideEditor " (index = 1 ? " x+0" : "") " w" settings.leveltracker.fWidth_editor * 2.5, vAct)
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" (vars.leveltracker_editor.act = index ? "202060" : "Black"), 100)
		vars.hwnd.leveltracker_editor["act_" index] := hwnd
	}

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center" (modified ? "" : " Hidden") " cRed  x+" margin*2, Lang_Trans("lvltracker_editor_save"))
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys Center Border" (modified ? "" : " Hidden") "  BackgroundTrans gLeveltracker_GuideEditor x+" margin, " " Lang_Trans("global_save") " ")
	hwnd21 := LLKGui.Add(v_GUI_name, "Progress", "Disabled" (modified ? "" : " Hidden") " xp yp wp hp BackgroundBlack cGreen Vertical  Range0-500", 0)
	hwnd3 := LLKGui.Add(v_GUI_name, "Text", "ys Center Border" (modified ? "" : " Hidden") "  BackgroundTrans gLeveltracker_GuideEditor x+" margin, " " Lang_Trans("global_discard") " ")
	hwnd31 := LLKGui.Add(v_GUI_name, "Progress", "Disabled" (modified ? "" : " Hidden") " xp yp wp hp BackgroundBlack cRed Vertical  Range0-500", 0)
	vars.hwnd.leveltracker_editor.save_text := hwnd, vars.hwnd.leveltracker_editor.save := hwnd2, vars.hwnd.leveltracker_editor.discard := hwnd3
	vars.hwnd.leveltracker_editor.savebar := vars.hwnd.help_tooltips["leveltrackereditor_save"] := hwnd21
	vars.hwnd.leveltracker_editor.discardbar := vars.hwnd.help_tooltips["leveltrackereditor_discard"] := hwnd31
	EUI_Position(ControlGetPos, &xEdit, &yEdit, , &hEdit, hwnd)
	wEdit := settings.leveltracker.fWidth_editor * 90, yEdit := yEdit + hEdit - 1, wPage := 0

	LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin - 1 " w" wPanels, Lang_Trans("global_search"))
	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor - 4)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys x+0 hp  cBlack gLeveltracker_GuideEditor w" settings.leveltracker.fWidth_editor * 12, vars.leveltracker_editor.search)
	vars.hwnd.leveltracker_editor.search := vars.hwnd.help_tooltips["leveltrackereditor_search"] := hwnd

	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " hp Border 0x200 BackgroundTrans Center  gLeveltracker_GuideEditor", " " Lang_Trans("lvltracker_editor_load") " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border Range0-500 Vertical  BackgroundBlack cRed", 0)
	vars.hwnd.leveltracker_editor.reset := hwnd, vars.hwnd.leveltracker_editor.reset_bar := vars.hwnd.help_tooltips["leveltrackereditor_guide reset"] := hwnd1
	If vars.leveltracker_editor.guide.Count() && !modified && (vars.leveltracker_editor.default_guide != guide_snapshot)
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " hp Border 0x200 BackgroundTrans Center  gLeveltracker_GuideEditor", " " Lang_Trans("lvltracker_editor_export") " ")
		vars.hwnd.leveltracker_editor.export := vars.hwnd.help_tooltips["leveltrackereditor_export"] := hwnd
	}

	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor2)
	hwnd_page := LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin " Center Border  w" (wPages := V1Round(settings.leveltracker.fWidth_editor2 * 2.5)), "#")

	Loop Max(vars.leveltracker_editor.guide[act].Count(), 1)
	{
		If (yPage + hPage >= vars.monitor.h * 0.80)
		{
			EUI_Status(ControlMove, , , wPages * 2 - 1, , hwnd_page)
			LLKGui.Control("movedraw", hwnd_page)
			style := "Section ys x+-1"
		}
		Else style := "xs y+-1"

		If (search := vars.leveltracker_editor.search)
		{
			match := 0, val := vars.leveltracker_editor.guide[act][A_Index]
			For iLine, vLine in (val.lines ? val.lines : val)
				If (match := V1RegExMatch(vLine, "i)" V1StrReplace(search, " ", ".")))
					Break
		}

		hwnd := LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? "Section xs y+-1" : style) " Border  BackgroundTrans gLeveltracker_GuideEditor Center" . " w" wPages . (match ? " cLime" : (!vars.poe_version && vars.leveltracker_editor.guide[act][A_Index].condition.1 = "bandit" ? " cYellow" : " cWhite")), A_Index)
		;If (A_Index = page[act] || LLK_IsBetween(A_Index, page[act] - 1, page[act] + 1))
		hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack cBlack", 100)
		vars.hwnd.leveltracker_editor["page_" A_Index] := hwnd, vars.hwnd.leveltracker_editor["page_" A_Index "_bar"] := hwnd1
		EUI_Position(ControlGetPos, &xPage, &yPage, &wPage, &hPage, hwnd)
	}
	EUI_Position(ControlGetPos, &xPage0, &yPage0, &wPage0, &hPage0, hwnd_page)
	types := V1Array("none", "league-start", "bandit"), options := V1Array("none", V1Array("yes", "no")), handle := "", open_pages := V1Array()

	Loop
	{
		i := A_Index, offset := A_Index - 1
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor1)
		page1 := page[act] + offset, v_array := vars.leveltracker_editor.guide[act][page1], panel := areaID := ""

		If !IsObject(v_array)
			Break

		For index, line in (v_array.HasKey("condition") ? v_array.lines : v_array)
			panel .= (!panel ? "" : "`n") line, areaID := V1InStr(line, "areaid") && !V1InStr(line, "(hint)_") ? 1 : areaID
		color := !areaID && !V1InStr(panel, "act-tracker") && !(act = guide.Count() && page1 = guide[act].Count()) ? "Red" : (json.dump(v_array) != json.dump(guide_last[act][page1]) ? "Blue" : "Black")

		line_count := (v_array.HasKey("condition") ? v_array.lines : v_array).Count()
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "Section xs" (i = 1 ? " x" xPage0 + wPage0 - 2 " y" yPage0 - 1 : "") " -Wrap c" color "  Hidden Lowercase gLeveltracker_GuideEditor w" wEdit " r" Max(3, line_count), panel)
		vars.hwnd.leveltracker_editor["textfield_" page1] := hwnd
		EUI_Position(ControlGetPos, &xCheck, &yCheck, &wCheck, &hCheck, hwnd)

		If (yCheck + hCheck >= vars.monitor.h * 0.8)
			Break

		LLKGui.Control("-Hidden", hwnd)
		LLKGui.Control("+c" (page1 = page[act] ? "505090" : "202060"), vars.hwnd.leveltracker_editor["page_" page1 "_bar"])
		open_pages[page1] := 1
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "x+0 yp Border Center  gLeveltracker_GuideEditor", " " Lang_Trans("global_preview") " ")
		vars.hwnd.leveltracker_editor["preview_" page1] := vars.hwnd.help_tooltips["leveltrackereditor_preview" handle] := hwnd

		hwnd := LLKGui.Add(v_GUI_name, "Text", "x+-1 yp Border BackgroundTrans  gLeveltracker_GuideEditor", " " Lang_Trans("global_delete", 2) " ")
		hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp cRed BackgroundBlack Vertical Range0-500 ", 0)
		vars.hwnd.leveltracker_editor["removepanel_" page1] := hwnd
		vars.hwnd.leveltracker_editor["removepanelbar_" page1] := vars.hwnd.help_tooltips["leveltrackereditor_remove panel" handle] := hwnd2

		hwnd := LLKGui.Add(v_GUI_name, "Text", "x+-1 yp Center Border gLeveltracker_GuideEditor ", " " Lang_Trans("global_add") " ")
		vars.hwnd.leveltracker_editor["addpanel_" page1 + 1] := vars.hwnd.help_tooltips["leveltrackereditor_add page" handle] := hwnd

		If (i = 1)
			LLKGui.Add(v_GUI_name, "Progress", "Disabled x+0 yp hp w" margin " BackgroundBlack", 0)

		EUI_Position(ControlGetPos, &xDel, &yDel, &wDel, &hDel, vars.hwnd.leveltracker_editor["removepanel_" page1])
		EUI_Position(ControlGetPos, &xPreview, &yPreview, &wPreview, &hPreview, vars.hwnd.leveltracker_editor["preview_" page1])
		EUI_Position(ControlGetPos, &xAdd, &yAdd, &wAdd, &hAdd, vars.hwnd.leveltracker_editor["addpanel_" page1 + 1])
		xCondition := xPreview - 1, yCondition := yDel + hDel - 1, wCondition := wDel + wPreview + wAdd - 2

		;Gui, %GUI_name%: Add, Text, % "ys hp x+" margin, % " " Lang_Trans("global_condition")
		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor - 4)
		hwnd := LLKGui.Add(v_GUI_name, "DDL", "x" xCondition " y" yCondition " hp r" (vars.poe_version ? 2 : 3) " gLeveltracker_GuideEditor AltSubmit  Choose" (option := !v_array.condition.1 ? 1 : LLK_HasVal(types, v_array.condition.1)) . " w" wCondition, Lang_Trans("lvltracker_editor_condition") "|" Lang_Trans("m_lvltracker_leaguestart") . (!vars.poe_version ? "|" Lang_Trans("m_lvltracker_bandit") : ""))
		vars.hwnd.leveltracker_editor["conditiontype_" page1] := vars.hwnd.help_tooltips["leveltrackereditor_conditions" handle] := hwnd

		If (option = 2)
		{
			hwnd := LLKGui.Add(v_GUI_name, "DDL", "xp y+0 wp hp r2 gLeveltracker_GuideEditor AltSubmit  Choose" LLK_HasVal(options[option], v_array.condition.2), Lang_Trans("global_yes") "|" Lang_Trans("global_no"))
			vars.hwnd.leveltracker_editor["leaguestart_" page1] := hwnd
		}
		Else If (option = 3)
		{
			LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor)
			For index, val in V1Array("none", "alira", "kraityn", "oak")
			{
				;Gui, %GUI_name%: Add, Checkbox, % (index = 1 ? "xp y+0" : "x+0 yp") " HWNDhwnd gLeveltracker_GuideEditor Checked" (LLK_HasVal(array.condition.2, val) ? 1 : 0), % Lang_Trans((index = 1) ? "global_none" : "m_lvltracker_bandits", (index = 1) ? 1 : index - 1)
				If !wOak && (index = 2)
					EUI_Position(ControlGetPos, &xNone, &yNone, &wNone, &hNone, hwnd)
				If !wOak && (index = 4)
				{
					EUI_Position(ControlGetPos, &xKraityn, &yKraityn, &wKraityn, &hKraityn, hwnd)
					wOak := " w" wCondition - (xKraityn + wKraityn - xNone) + 1
				}
				width := wOak

				hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "xp y+0" : "x+-1 yp") "  Border gLeveltracker_GuideEditor" (LLK_HasVal(v_array.condition.2, val) ? " cLime" : "") . (index = 4 ? width : ""), " " (index = 1 ? Lang_Trans("global_none") : V1SubStr(Lang_Trans("m_lvltracker_bandits", index - 1), 1, (index = 4 ? 3 : 2))) " ")
				vars.hwnd.leveltracker_editor["bandit" index "_" page1] := hwnd
			}
		}

		LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize_editor)
		handle .= "|"
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000 h" vars.monitor.h * 0.82)
	EUI_Status(ControlFocus, vars.hwnd.leveltracker_editor.xbutton)
	EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " hwnd_editor)
	EUI_Status(ControlMove, , , wWin - settings.leveltracker.fWidth_editor*2 + 1, , vars.hwnd.leveltracker_editor.winbar)
	EUI_Status(ControlMove, wWin - settings.leveltracker.fWidth_editor*2, , , , vars.hwnd.leveltracker_editor.xbutton)

	If Blank(vars.leveltracker_editor.xPos)
		xPos := vars.monitor.x + vars.client.xc - wWin//2, yPos := vars.monitor.y + vars.monitor.h/2 - hWin/2
	Else xPos := vars.leveltracker_editor.xPos, yPos := vars.leveltracker_editor.yPos
	;Gui_CheckBounds(xPos, yPos, wWin, hWin)
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(hwnd_editor, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy"), wait := 0
}

Leveltracker_Hints()
{
	global vars, settings, db

	pic := craft := pBitmap := pBitmap_resize := hbmBitmap := w := h := ""
	For key in vars.leveltracker.hints
		If LLK_HasVal(vars.leveltracker.guide.group1, key, 1)
		{
			pic := V1StrReplace(key, " ", "_")
			Break
		}

	If LLK_HasVal(vars.leveltracker.guide.group1, "(img:craft)", 1,,, 1) && db.leveltracker.areaIDs[vars.log.areaID].craft
		craft := db.leveltracker.areaIDs[vars.log.areaID].craft

	If !pic && !craft
		Return
	v_leveltracker_hints := LLKGui.New("leveltracker_hints", "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +Border +E0x20 +E0x02000000 +E0x00080000 ")
	LLKGui.Color("leveltracker_hints", "Black")
	LLKGui.Margin("leveltracker_hints", -1, -1)
	LLKGui.Font("leveltracker_hints", "s" settings.general.fSize " cWhite", vars.system.font)

	If pic && (settings.features.actdecoder && !Blank(settings.actdecoder.hotkey) || !settings.features.actdecoder || V1InStr(vars.log.areaid, "_town"))
	{
		pBitmap := Gdip_CreateBitmapFromFile("img\GUI\leveling tracker\hints" vars.poe_version "\" pic ".jpg")
		pBitmap_resize := Gdip_ResizeBitmap(pBitmap, vars.leveltracker.coords.w - 2 + 4*settings.general.fHeight, 10000, 1,, 1), Gdip_DisposeBitmap(pBitmap)
		hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap_resize, 0), Gdip_DisposeBitmap(pBitmap_resize)
		LLKGui.Add("leveltracker_hints", "Pic", "Section Border", "HBitmap:" hbmBitmap)
	}
	If craft
	{
		If !vars.pics.leveltracker.craft
			vars.pics.leveltracker.craft := LLK_ImageCache("img\GUI\leveling tracker\craft.png")
		LLKGui.Add("leveltracker_hints", "Pic", (pic ? "Section xs y+-1 " : "") "Border h" settings.general.fHeight - 2 " w-1", "HBitmap:*" vars.pics.leveltracker.craft)
		LLKGui.Add("leveltracker_hints", "Text", "ys x+-1 Center Border w" vars.leveltracker.coords.w + 2*settings.general.fHeight + 2, craft)
		LLKGui.Add("leveltracker_hints", "Pic", "ys x+-1 Border h" settings.general.fHeight - 2 " w-1", "HBitmap:*" vars.pics.leveltracker.craft)
	}

	LLKGui.Show("leveltracker_hints", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " v_leveltracker_hints)
	yPos := (Blank(settings.leveltracker.yCoord) || settings.leveltracker.yCoord >= vars.monitor.h / 2) ? vars.leveltracker.coords.y1 - h + settings.leveltracker.fWidth/2 : vars.leveltracker.coords.y2 - 1
	LLKGui.Show("leveltracker_hints", "NA x" vars.monitor.x + vars.leveltracker.coords.x1 - 2*settings.general.fHeight " y" yPos)

	ErrorLevel := !KeyWait(vars.hotkeys.tab)
	LLKGui.Destroy("leveltracker_hints")
}

Leveltracker_Hotkeys(mode := "")
{
	global vars, settings

	v_hotkey := ""
	Loop Parse "^!+~#"
		v_hotkey := (A_Index = 1) ? A_ThisHotkey : v_hotkey, v_hotkey := V1StrReplace(v_hotkey, A_LoopField)
	If (mode = "refresh")
	{
		HotIf("vars.hwnd.leveltracker.main && WinActive(`"ahk_group poe_ahk_window`") && WinExist(`"ahk_id `" vars.hwnd.leveltracker.main)")
		EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_01), "Leveltracker_Hotkeys", "Off")
		EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_02), "Leveltracker_Hotkeys", "Off")
		If settings.leveltracker.hotkeys
		{
			EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_1), "Leveltracker_Hotkeys", "On")
			EUI_Hotkey(Hotkeys_Convert(settings.leveltracker.hotkey_2), "Leveltracker_Hotkeys", "On")
		}
		Return
	}
	button := (GetKeyName(v_hotkey) = settings.leveltracker.hotkey_1) ? "-" : "+"
	Leveltracker(button)
	ErrorLevel := !KeyWait(v_hotkey)
}

Leveltracker_Hover()
{
	global vars, settings

	If vars.leveltracker.drag || !vars.hwnd.leveltracker.main || !IsObject(vars.leveltracker.coords) || vars.leveltracker.wait || !WinExist("ahk_id " vars.hwnd.leveltracker.main)
		Return
	coords := vars.leveltracker.coords
	If !vars.leveltracker.hover && LLK_IsBetween(vars.general.xMouse, coords.xControls1, coords.xControls2) && LLK_IsBetween(vars.general.yMouse, coords.yControls1, coords.yControls2)
	{
		LLKGui.Configure(Gui_Name(vars.hwnd.leveltracker.controls) ": -E0x20")
		vars.leveltracker.hover := 1
	}
	Else If vars.leveltracker.hover && !(LLK_IsBetween(vars.general.xMouse, coords.xControls1, coords.xControls2) && LLK_IsBetween(vars.general.yMouse, coords.yControls1, coords.yControls2))
	{
		LLKGui.Configure(Gui_Name(vars.hwnd.leveltracker.controls) ": +E0x20")
		vars.leveltracker.hover := 0
	}
}

Leveltracker_Import(profile := "")
{
	global vars, settings, Json, db

	v_object := pobbin := PoB := dump := ""
	ErrorLevel := !KeyWait("LButton")
	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	If V1InStr(A_Clipboard, " areaid")
	{
		Try v_object := json.load(A_Clipboard)
	}
	Else If !vars.poe_version
	{
		If V1InStr(A_Clipboard, "pobb.in")
			Try pobbin := HTTPtoVar(A_Clipboard "/raw")
			Catch
			{
				LLK_ToolTip("pobb.in error",,,,, "Red")
				Return
			}

		Try PoB := Leveltracker_PobImport(pobbin ? pobbin : A_Clipboard, profile)
		If !IsObject(PoB)
		{
			LLK_ToolTip(pobbin ? "pobb.in error" : Lang_Trans("lvltracker_importerror", 2), 1.5,,,, "red")
			Return
		}
		Else
		{
			Init_leveltracker(), Leveltracker_ProgressReset(profile)
			If (vars.settings.last_refresh <= A_TickCount - 1000)
				Settings_menu("leveling tracker")
			A_Clipboard := ""
			Return 1
		}
	}

	If !IsObject(v_object)
	{
		LLK_ToolTip(Lang_Trans("lvltracker_importerror", 2), 1.5,,,, "red")
		Return
	}
	Else
		Loop vars.poe_version ? 6 : 10
			dump .= (!dump ? "" : "`n") "act" A_Index "=`"" json.dump(v_object[A_Index]) "`""

	If FileExist("ini" vars.poe_version "\leveling guide" profile ".ini")
	{
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Guide")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
	}
	ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.custom := 1), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "custom")
	ErrorLevel := EUI_Status(IniWrite, dump, "ini" vars.poe_version "\leveling guide" profile ".ini", "Guide")
	Init_leveltracker(), Settings_menu("leveling tracker")
	If (profile = settings.leveltracker.profile)
	{
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
	}
	A_Clipboard := ""
	Return 1
}

Leveltracker_Load(profile := "")
{
	global vars, settings, JSON, db

	current_profile := check := gem_name := exclusive_reward := new_group := quests_page := delete := reward_available := ""
	vendor_available := quest_check := quests_line := v_loop := quest := gem_check := last_quest_line := count := ""
	quest_count := no_reward_count := npc_check := npc := act := lilly_check := new_line := ""
	If !IsObject(vars.leveltracker.guide)
		vars.leveltracker.guide := V1Map()

	current_profile := settings.leveltracker.profile, gems := db.leveltracker.gems, v_class := vars.leveltracker["PoB" current_profile].class
	import := V1Array(), ini := IniBatchRead("ini" vars.poe_version "\leveling guide" (profile ? profile : current_profile) ".ini")
	leaguestart := settings.leveltracker["guide" current_profile].info.leaguestart

	If !profile
		vars.leveltracker.guide.progress := !Blank(check := ini.progress.pages) ? check : 0

	Loop vars.poe_version ? 6 : 10
		For iPage, oPage in json.load(ini.guide["act" A_Index])
			import.Push(oPage)
	vars.leveltracker.guide.import := LLK_CloneObject(import)

	reward_gems := V1Map(), vendor_gems := V1Map(), gems_all := V1Map(), vars.leveltracker.skillsets := V1Array()
	vars.leveltracker.guide.gems := (settings.leveltracker["guide" (profile ? profile : current_profile)].info.leaguestart ? V1Array("quicksilver flask") : V1Array())
	For iSkillset, oSkillset in vars.leveltracker["PoB" current_profile].gems
	{
		vars.leveltracker.skillsets[iSkillset] := V1Map()
		For iGroup, oGroup in oSkillset.groups
			For iGem, vGem in oGroup.gems
				If !LLK_PatternMatch(vGem, "", V1Array("empower", "enhance", "enlighten"),,, 0) && !LLK_HasVal(vars.leveltracker.starter_gems[v_class], V1StrReplace(vGem, " |–"))
					gem_name := LLK_StringRemove(vGem, " |–,vaal ,awakened ") . (V1InStr(vGem, "|") && !V1InStr(vGem, "support") ? " support" : ""), gems_all[gem_name] := 1 , vars.leveltracker.skillsets[iSkillset][gem_name] := 1
	}

	For key in gems_all
	{
		exclusive_reward := 0
		For kQuest, oQuest in gems[key].quests
			If gems._quests[kQuest].npc && LLK_HasVal(oQuest.quest, v_class) && oQuest.vendor.Count() && !LLK_HasVal(oQuest.vendor, v_class)
				exclusive_reward += 1
		If exclusive_reward
			reward_gems[key] := 1
		Else vendor_gems[key] := 1
	}

	For key in reward_gems
		vars.leveltracker.guide.gems.Push(key)
	For key in vendor_gems
		vars.leveltracker.guide.gems.Push(key)

	stat_colors := V1Array("D81C1C", "00BF40", "0077FF"), remove := V1Array(), array_offset := 0, vars.leveltracker.guide.gems_initial := vars.leveltracker.guide.gems.Clone()
	skipped_quests := V1Array(), lilly_regex := "(" Lang_Trans("quest_mercy") "|" Lang_Trans("quest_fixture") "|" Lang_Trans("quest_fallen") ")"
	For iPage, aPage in vars.leveltracker.guide.import
	{
		If !Leveltracker("condition", iPage) || !LLK_HasVal(aPage, ": <", 1,,, 1)
			Continue

		new_group := V1Array(), quests_page := V1Map(), delete := V1Array(), reward_available := V1Map(), vendor_available := V1Map(), quest_check := 0
		For index, line in (aPage.condition ? aPage.lines : aPage)
		{
			If !V1InStr(line, "<")
			{
				new_group.Push(line)
				Continue
			}
			Else If leaguestart && V1InStr(line, Lang_Trans("lvltracker_format_twink")) || !leaguestart && V1InStr(line, Lang_Trans("lvltracker_format_league"))
				Continue

			quests_line := V1Array(), v_loop := 1
			While V1InStr(line, "<",,, v_loop)
				quest := V1SubStr(line, V1InStr(line, "<",,, v_loop) + 1), quest := V1SubStr(quest, 1, V1InStr(quest, ">") - 1), quests_line.Push(V1StrReplace(quest, "_", " ")) , quests_page[V1StrReplace(quest, "_", " ")] := 1, v_loop += 1

			If V1InStr(line, "quest-check")
			{
				quest_check := 1
				Continue
			}

			new_group.Push(line)
			If settings.leveltracker["guide" (profile ? profile : current_profile)].info.gems && !V1RegExMatch(line, "i)lilly.*" V1StrReplace(lilly_regex, " ", "."))
				For index, quest in quests_line
					For index, gem in vars.leveltracker.guide.gems
						If gem && gems[gem].quests[quest] && gems[gem].quests[quest].quest && (!gems[gem].quests[quest].quest.Count() || LLK_HasVal(gems[gem].quests[quest].quest, v_class)) && (Blank(gem_check := vars.leveltracker["PoB" (profile ? profile : current_profile)].vendors[gem]) || (gem_check = db.leveltracker.gems._quests[quest].act))
						{
							gem_name := (db.leveltracker.gems[gem].name ? db.leveltracker.gems[gem].name : gem)
							new_group.Push("(hint)__ " Lang_Trans("lvltracker_gemreward") " " ((check := gems[gem].attribute) ? "(color:" stat_colors[check] ")" : "") V1StrReplace(V1StrReplace(gem_name, " support"), " ", "_"))
							vars.leveltracker.guide.gems[index] := "", reward_available[quest] := 1
							If (gem = "quicksilver flask")
								Continue
							Else Continue 2
						}
		}

		If quests_page.Count() && settings.leveltracker["guide" (profile ? profile : current_profile)].info.gems
			For index, gem in vars.leveltracker.guide.gems
				If gem
					For kQuest, oQuest in db.leveltracker.gems[gem].quests
						If quests_page[kQuest] && (IsObject(oQuest.vendor) && !oQuest.vendor.Count() || LLK_HasVal(oQuest.vendor, v_class,,,, 1)) && (Blank(gem_check := vars.leveltracker["PoB" (profile ? profile : current_profile)].vendors[gem]) || (gem_check = db.leveltracker.gems._quests[kQuest].act))
						{
							vendor_available[kQuest] := 1
							If quest_check && (json.dump(vars.leveltracker.guide.import[iPage].condition) = json.dump(vars.leveltracker.guide.import[iPage + 1].condition)) && LLK_HasVal(vars.leveltracker.guide.import[iPage + 1], "quest-check", 1,,, 1)
								Break 2
							vars.leveltracker.guide.gems[index] := "", last_quest_line := LLK_HasVal(new_group, ": <", 1,, 1), last_quest_line := last_quest_line[last_quest_line.MaxIndex()] + 1

							While V1RegExMatch(new_group[last_quest_line], "i)\(hint\)|\(img\:quest\)")
								last_quest_line += 1
							new_group.InsertAt(last_quest_line, "buy gem: " gem)
							Continue 2
						}

		Loop (count := vars.leveltracker.guide.gems.Count())
			If !vars.leveltracker.guide.gems[count - (A_Index - 1)]
				vars.leveltracker.guide.gems.RemoveAt(count - (A_Index - 1))

		Loop (count := new_group.Count())
		{
			index := count - (A_Index - 1), line := new_group[index], quest_count := LLK_InStrCount(line, "<"), no_reward_count := 0
			If (npc_check := V1RegExMatch(line, "i)" Lang_Trans("global_colon") ".{0,1}<")) ;InStr(line, Lang_Trans("global_colon") " <")
				npc := V1SubStr(line, 1, npc_check - 1), npc := (V1InStr(npc, Lang_Trans("quest_lilly")) && V1InStr(line, V1StrReplace(Lang_Trans("quest_breaking"), " ", "_")) ? Lang_Trans("quest_tarkleigh") : npc)
			Else npc := ""

			For quest, oQuest in db.leveltracker.gems._quests
				If V1InStr(line, V1StrReplace(quest, " ", "_"))
				{
					act := oQuest.act
					If !reward_available[quest]
					{
						If !(V1InStr(line, Lang_Trans("quest_lilly") . Lang_Trans("global_colon")) && (settings.leveltracker["guide" current_profile].info.leaguestart && V1InStr(line, V1StrReplace(Lang_Trans("quest_fallen"), " ", "_")) || vendor_available.Count()))
							no_reward_count += 1
						If !(V1InStr(line, Lang_Trans("quest_lilly") . Lang_Trans("global_colon")) && V1RegExMatch(quest, "i)" V1StrReplace(lilly_regex, " ", ".")))
						{
							If !IsObject(skipped_quests[oQuest.act])
								skipped_quests[oQuest.act] := V1Map()
							If !IsObject(skipped_quests[oQuest.act][oQuest.npc])
								skipped_quests[oQuest.act][oQuest.npc] := V1Array()
							skipped_quests[oQuest.act][oQuest.npc].Push(V1StrReplace(quest, " ", "_"))
						}
					}
				}
			If (lilly_check := V1InStr(line, " || " Lang_Trans("quest_lilly") . Lang_Trans("global_colon")))
				new_group[index] := V1SubStr(line, 1, lilly_check - 1)

			If quest_count && (no_reward_count = quest_count)
			{
				If !settings.leveltracker["guide" current_profile].info.gems_all || lilly_check && settings.leveltracker["guide" current_profile].info.gems_all
					new_group.RemoveAt(index)
			}
			Else If !V1InStr(line, Lang_Trans("quest_lilly") . Lang_Trans("global_colon") " <") && npc && skipped_quests[act][npc].Count()
			{
				new_line := ""
				For iQuest, quest in skipped_quests[act][npc]
				{
					If V1InStr(line, quest)
						line := V1StrReplace(line, "<" quest ">", "(img:skip)")
					Else new_line .= (!new_line ? "" : ", ") . "(img:skip)"
				}
				new_group[index] := (new_line ? V1StrReplace(line, ": ", ": " new_line ", ") : line)
				skipped_quests[act].Delete(npc)
			}
		}

		If quest_check && !(reward_available.Count() || vendor_available.Count())
			remove.Push(iPage)

		If aPage.condition
			vars.leveltracker.guide.import[iPage].lines := new_group.Clone()
		Else vars.leveltracker.guide.import[iPage] := new_group.Clone()
	}

	For index, page in remove
		vars.leveltracker.guide.import.RemoveAt(page - array_offset), array_offset += 1
}

Leveltracker_ScreencapMenu()
{
	global vars, settings
	static toggle := 0

	xPos := yPos := Width := Height := index := wButtons := color := handle := ""
	hwnd0 := wButtons2 := check := caption := ok := x := y := w := ""
	h := ""
	active := vars.leveltracker.screencap_active
	If WinExist("ahk_id " vars.hwnd.leveltracker_screencap.main)
		EUI_Position(WinGetPos, &xPos, &yPos, &Width, &Height, "ahk_id " vars.hwnd.leveltracker_screencap.main)
	If !Blank(vars.hwnd.settings.main)
		LLK_Overlay(vars.hwnd.settings.main, "hide")

	toggle := !toggle, v_GUI_name := "leveltracker_screencap" toggle
	leveltracker_screencap := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.general.fWidth/2, settings.general.fHeight/8)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_screencap.main, vars.hwnd.leveltracker_screencap := V1Map("main", leveltracker_screencap)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Border Hidden Center Section gLeveltracker_ScreencapMenu2 ", Lang_Trans("lvltracker_header"))
	vars.hwnd.leveltracker_screencap.winbar := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border Hidden Center gLeveltracker_ScreencapMenuClose  w" settings.general.fWidth*2, "x")
	vars.hwnd.leveltracker_screencap.winx := hwnd

	files := 0
	Loop 99
	{
		If FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[0" A_Index "]*") || FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" A_Index "]*")
			files := (A_Index < 10 ? "0" : "") A_Index
	}

	LLKGui.Font(v_GUI_name, "bold underline s" settings.general.fSize)
	anchor := LLKGui.Add(v_GUI_name, "Text", "xs Section  x" settings.general.fWidth/2, Lang_Trans("global_skilltree"))
	LLKGui.Font(v_GUI_name, "norm")
	hwnd := LLKGui.Add(v_GUI_name, "Picture", "ys hp w-1 ", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["leveltracker_skilltree-cap about"] := hwnd

	Loop files + 1
	{
		index := (A_Index < 10) ? "0" . A_Index : A_Index, wButtons := (A_Index = active) ? 0 : wButtons
		color := (index = vars.leveltracker.screencap_active) ? " cFuchsia" : !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" index "]*") ? " cGray" : ""
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs" (!FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" index "]*") ? "" : " Border gLeveltracker_ScreencapMenu2 ") " Center w" settings.general.fWidth*3 (A_Index = files + 1 ? " cLime" : color), index)
		vars.hwnd.leveltracker_screencap["select_" index] := hwnd
		If FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" index "]*")
			vars.hwnd.help_tooltips["leveltracker_skilltree-cap index" handle] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 " . (A_Index = files + 1 ? " cLime" : ""), " " Lang_Trans("global_paste") " ")
		vars.hwnd.leveltracker_screencap["paste_" index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap paste" handle] := hwnd
		wButtons += (A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 " . (A_Index = files + 1 ? " cLime" : ""), " " Lang_Trans("global_snip") " ")
		vars.hwnd.leveltracker_screencap["snip_" index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap snip" handle] := hwnd
		wButtons += (A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		If (A_Index = files + 1) && (A_Index != 1)
		{
			hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans  gLeveltracker_ScreencapMenu2 Center w" wButtons2 + settings.general.fWidth/4, " " Lang_Trans("lvltracker_deleteall") " ")
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled range0-500 BackgroundBlack cRed ", 0)
			vars.hwnd.leveltracker_screencap.delall := hwnd0, vars.hwnd.leveltracker_screencap.delbarall := vars.hwnd.help_tooltips["leveltracker_skilltree-cap delete-all"] := hwnd
		}

		If !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" index "]*")
			Continue
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 ", " " Lang_Trans("global_show") " ")
		vars.hwnd.leveltracker_screencap["preview_" index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap show" handle] := hwnd
		wButtons += (A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0, wButtons2 := LLK_ControlGetPos(hwnd, "w")
		hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans  gLeveltracker_ScreencapMenu2", " " Lang_Trans("global_delete", 2) " ")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled range0-500 BackgroundBlack cRed ", 0)
		vars.hwnd.leveltracker_screencap["del_" index] := hwnd0, vars.hwnd.leveltracker_screencap["delbar_" index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap delete" handle] := hwnd
		wButtons += (A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0, wButtons2 += LLK_ControlGetPos(hwnd, "w"), handle .= "|"
		If (active = index)
		{
			check := V1InStr(active, "-") ? "lab" V1StrReplace(active, "-") : active
			Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" check "]*"
				caption := V1StrReplace(V1SubStr(A_LoopFileName, V1InStr(A_LoopFileName, "]") + (V1InStr(A_LoopFileName, check "] ") ? 2 : 1)), "." A_LoopFileExt)
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
			hwnd := LLKGui.Add(v_GUI_name, "Edit", "xs Section r1 cBlack  gLeveltracker_ScreencapMenu2 w" wButtons + settings.general.fWidth*4, caption)
			vars.hwnd.leveltracker_screencap.caption := vars.hwnd.help_tooltips["leveltracker_skilltree-cap caption"] := hwnd
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
		}
	}

	LLKGui.Font(v_GUI_name, "bold underline")
	LLKGui.Add(v_GUI_name, "Text", "xs Section y+" settings.general.fHeight*0.8, Lang_Trans("global_ascendancy"))
	hwnd69 := LLKGui.Add(v_GUI_name, "Picture", "ys hp w-1 ", "HBitmap:*" vars.pics.global.help)
	LLKGui.Font(v_GUI_name, "norm")
	Loop 5
	{
		vars.hwnd.help_tooltips["leveltracker_skilltree-cap ascend"] := hwnd69, index := "0" A_Index, color := (active = -A_Index) ? " cFuchsia" : !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab" A_Index "]*") ? " cGray" : "", wButtons := (-A_Index = active) ? 0 : wButtons
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs" (!FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab" A_Index "]*") ? " " : " Border gLeveltracker_ScreencapMenu2 ") " Center w" settings.general.fWidth*3 color, index)
		vars.hwnd.leveltracker_screencap["select_-" A_Index] := hwnd, handle .= "|"
		If FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab" A_Index "]*")
			vars.hwnd.help_tooltips["leveltracker_skilltree-cap index" handle] := hwnd
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 ", " " Lang_Trans("global_paste") " ")
		vars.hwnd.leveltracker_screencap["paste_-" A_Index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap paste" handle] := hwnd
		wButtons += (-A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 ", " " Lang_Trans("global_snip") " ")
		vars.hwnd.leveltracker_screencap["snip_-" A_Index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap snip" handle] := hwnd
		wButtons += (-A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		If !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab" A_Index "]*")
			Continue
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border gLeveltracker_ScreencapMenu2 ", " " Lang_Trans("global_show") " ")
		vars.hwnd.leveltracker_screencap["preview_-" A_Index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap show" handle] := hwnd
		wButtons += (-A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.general.fWidth/4 " Border BackgroundTrans  gLeveltracker_ScreencapMenu2", " " Lang_Trans("global_delete", 2) " ")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled range0-500 BackgroundBlack cRed ", 0)
		vars.hwnd.leveltracker_screencap["del_-" A_Index] := hwnd0, vars.hwnd.leveltracker_screencap["delbar_-" A_Index] := vars.hwnd.help_tooltips["leveltracker_skilltree-cap delete" handle] := hwnd
		wButtons += (-A_Index = active) ? LLK_ControlGetPos(hwnd, "w") : 0
		If (active = -A_Index)
		{
			check := V1InStr(active, "-") ? "lab" V1StrReplace(active, "-") : active
			Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" check "]*"
				caption := V1StrReplace(V1SubStr(A_LoopFileName, V1InStr(A_LoopFileName, "]") + (V1InStr(A_LoopFileName, check "] ") ? 2 : 1)), "." A_LoopFileExt)
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 4)
			hwnd := LLKGui.Add(v_GUI_name, "Edit", "xs Section r1 cBlack  gLeveltracker_ScreencapMenu2 w" wButtons + settings.general.fWidth*4, caption)
			vars.hwnd.leveltracker_screencap.caption := vars.hwnd.help_tooltips["leveltracker_skilltree-cap caption"] := hwnd
			LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
		}
	}
	hwnd := LLKGui.Add(v_GUI_name, "Button", "x0 y0 wp hp " . (Blank(active) ? "" : " gLeveltracker_ScreencapMenu2") " Hidden Default ", ok)
	vars.hwnd.leveltracker_screencap.add := hwnd
	EUI_Status(ControlFocus, anchor)
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_screencap.main)
	EUI_Status(ControlMove, , , w - settings.general.fWidth*2 + 1, , vars.hwnd.leveltracker_screencap.winbar)
	LLKGui.Control("-Hidden", vars.hwnd.leveltracker_screencap.winbar)
	EUI_Status(ControlMove, w - settings.general.fWidth*2, , , , vars.hwnd.leveltracker_screencap.winx)
	LLKGui.Control("-Hidden", vars.hwnd.leveltracker_screencap.winx)
	Sleep(50)
	If !Blank(xPos)
		xPos := (xPos + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w : xPos, yPos := (yPos + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : yPos
	LLKGui.Show(v_GUI_name, "x" . (Blank(xPos) ? (A_Gui ? vars.client.x : vars.monitor.x) : xPos) " y" . (Blank(xPos) ? vars.monitor.y + vars.client.yc - h//2 : yPos))
	LLK_Overlay(leveltracker_screencap, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	ErrorLevel := !KeyWait("MButton")
}

Leveltracker_ScreencapMenu2(cHWND)
{
	global vars, settings

	check := pBitmap := ErrorLevel := x := y := w := h := caption := ""
	start := xWin := yWin := wWin := hWin := xMouse := yMouse := xPos := ""
	yPos := ""
	check := LLK_HasVal(vars.hwnd.leveltracker_screencap, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), active := vars.leveltracker.screencap_active
	If V1InStr(check, "select_")
	{
		vars.leveltracker.screencap_active := control
		Leveltracker_ScreencapMenu()
		Return
	}
	Else If V1InStr(check, "paste_")
	{
		If !Leveltracker_ScreencapPaste(control)
			Return
	}
	Else If V1InStr(check, "snip_")
	{
		pBitmap := SnippingTool(1)
		If (pBitmap <= 0)
			Return
		vars.leveltracker.screencap_active := control
		ErrorLevel := EUI_Status(FileDelete, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(control, "-") ? "lab" : "") V1StrReplace(control, "-") "]*")
		Gdip_SaveBitmapToFile(pBitmap, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(control, "-") ? "lab" : "") V1StrReplace(control, "-") "].png", 100)
		Gdip_DisposeImage(pBitmap)
		;SnipGuiClose()
	}
	Else If V1InStr(check, "preview_")
	{
		Leveltracker_Skilltree(V1StrReplace(control, "-", "lab"))
		Return
	}
	Else If V1InStr(check, "del_")
	{
		If LLK_Progress(vars.hwnd.leveltracker_screencap["delbar_" control], "LButton")
		{
			ErrorLevel := EUI_Status(FileDelete, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(control, "-") ? "lab" : "") V1StrReplace(control, "-") "]*")
			vars.leveltracker.screencap_active := (vars.leveltracker.screencap_active = control) ? "" : vars.leveltracker.screencap_active
		}
		Else Return
	}
	Else If (check = "delall")
	{
		If LLK_Progress(vars.hwnd.leveltracker_screencap.delbarall, "LButton")
		{
			Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[*"
				If (V1SubStr(A_LoopFileName, 1, 1) = "[" && V1SubStr(A_LoopFileName, 4, 1) = "]" && IsNumber(V1SubStr(A_LoopFileName, 2, 2)))
					ErrorLevel := EUI_Status(FileDelete, A_LoopFilePath)
			vars.leveltracker.screencap_active := !V1InStr(vars.leveltracker.screencap_active, "-") ? "" : vars.leveltracker.screencap_active
		}
		Else Return
	}
	Else If (check = "caption")
	{
		LLKGui.Control("+cRed", vars.hwnd.leveltracker_screencap.caption)
		LLKGui.Control("movedraw", vars.hwnd.leveltracker_screencap.caption)
		Return
	}
	Else If (check = "add") && !Blank(vars.leveltracker.screencap_active)
	{
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_screencap.caption)
		caption := LLK_ControlGet(vars.hwnd.leveltracker_screencap.caption)
		While (V1SubStr(caption, 1, 1) = " ")
			caption := V1SubStr(caption, 2)
		While (V1SubStr(caption, 0) = " ")
			caption := V1SubStr(caption, 1, -1)
		Loop Parse "\/:*?`"<>|"
			If V1InStr(caption, A_LoopField)
			{
				LLK_ToolTip(Lang_Trans("global_errorname", 5) A_LoopField, 2, x, y + h,, "red")
				Return
			}
		LLKGui.Control("+cBlack", vars.hwnd.leveltracker_screencap.caption)
		LLKGui.Control("movedraw", vars.hwnd.leveltracker_screencap.caption)
		ErrorLevel := EUI_Status(FileMove, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(active, "-") ? "lab" : "") V1StrReplace(active, "-") "]*", "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(active, "-") ? "lab" : "") V1StrReplace(active, "-") "]" . (Blank(caption) ? "" : " ") caption ".*", 1)
	}
	Else If (check = "winbar")
	{
		start := A_TickCount
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.leveltracker_screencap.main)
		MouseGetPos(&xMouse, &yMouse)
		While GetKeyState("LButton", "P")
		{
			LLK_Drag(wWin, hWin, &xPos, &yPos, 1, A_Gui,, xMouse - xWin, yMouse - yWin)
			Sleep(1)
		}
		vars.general.drag := 0
		Return
	}
	Else LLK_ToolTip("no action")
	Leveltracker_ScreencapMenu()
}

Leveltracker_ScreencapMenuClose()
{
	global vars, settings

	LLK_Overlay(vars.hwnd.leveltracker_screencap.main, "destroy"), vars.leveltracker.Delete("screencap_active")
	If !Blank(vars.hwnd.settings.main)
		LLK_Overlay(vars.hwnd.settings.main, "show")
	If WinExist("ahk_id " vars.hwnd.snip.main)
		SnipGuiClose()
}

Leveltracker_PageDraw(name_main, preview, &width, &height, &hwnd_old)
{
	global vars, settings, db
	static fSize := ""

	trace_optional := hardcoded_buy := lilly_check := line := hint := optional := style := kill := ""
	text_parts := check := add := buy_prompt := spacing_check := text := area := act := ""
	replace := item := color := hint_img := x := y := ""
	guide := preview ? (preview = 1 ? vars.leveltracker_editor.dummy_guide : V1Map("group1", vars.help.settings["leveltracker guide format info" vars.poe_version].Clone())) : vars.leveltracker.guide
	If (preview = 2 && vars.log.level)
		For index, val in vars.help.settings["leveltracker guide format info levels"]
			guide.group1.Push(val)
	areas := db.leveltracker.areas, areaIDs := db.leveltracker.areaIDs, gems := db.leveltracker.gems, profile := settings.leveltracker.profile, bullets := 0

	If (fSize != settings.leveltracker.fSize)
	{
		For img, pHBM in vars.pics.leveltracker
			DeleteObject(pHBM)
		vars.pics.leveltracker := V1Map(), fSize := settings.leveltracker.fSize
	}

	For index_raw, step in guide.group1
	{
		trace_optional := 0
		While V1InStr(guide.group1[index_raw - trace_optional], "(hint)_")
			trace_optional += 1

		If !preview
			If !settings.leveltracker["guide" profile].info.optionals && (V1InStr(step, Lang_Trans("lvltracker_format_optional")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_optional"))) || !settings.leveltracker["guide" profile].info.leaguestart && (V1InStr(step, Lang_Trans("lvltracker_format_league")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_league"))) || settings.leveltracker["guide" profile].info.leaguestart && (V1InStr(step, Lang_Trans("lvltracker_format_twink")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_twink")))
			Continue
		bullets += (V1InStr(step, "(hint)_") ? 0 : 1)
	}
	bullets := (bullets > 1 ? 1 : 0), vars.leveltracker.wait := 1

	leveltracker_main := LLKGui.New(name_main, "-DPIScale +E0x20 +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 " (preview ? " +Border" : ""))
	LLKGui.Color(name_main, "Black")
	LLKGui.Margin(name_main, settings.leveltracker.fWidth, 0)
	If !preview
		EUI_Status(WinSetTransColor, "Black")
	LLKGui.Font(name_main, "s" settings.leveltracker.fSize " cWhite", vars.system.font)
	If !preview
		hwnd_old := V1Array(vars.hwnd.leveltracker.main, vars.hwnd.leveltracker.controls), vars.hwnd.leveltracker := V1Map("main", leveltracker_main)

	LLKGui.Add(name_main, "Text", "Section w1 h" settings.leveltracker.fWidth//2 " BackgroundTrans")
	guide.gemList := V1Array(), guide.itemList := V1Array()
	For index_raw, step in guide.group1
	{
		If !preview && !vars.poe_version && LLK_PatternMatch(step, "", V1Array(Lang_Trans("lvltracker_recommended"), Lang_Trans("lvltracker_recommended", 2))) && !settings.leveltracker.recommend
			Continue
		If V1InStr(step, "quest-check")
			Continue

		trace_optional := 0
		While V1InStr(guide.group1[index_raw - trace_optional], "(hint)_")
			trace_optional += 1

		If !preview
			If !settings.leveltracker["guide" profile].info.optionals && (V1InStr(step, Lang_Trans("lvltracker_format_optional")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_optional"))) || !settings.leveltracker["guide" profile].info.leaguestart && (V1InStr(step, Lang_Trans("lvltracker_format_league")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_league"))) || settings.leveltracker["guide" profile].info.leaguestart && (V1InStr(step, Lang_Trans("lvltracker_format_twink")) || trace_optional && V1InStr(guide.group1[index_raw - trace_optional], Lang_Trans("lvltracker_format_twink")))
			Continue

		If V1RegExMatch(step, "i)\(.*\)" V1StrReplace(Lang_Trans("lvltracker_gembuy"), " ", "."))
			hardcoded_buy := 1

		If V1InStr(step, "<" V1StrReplace(Lang_Trans("quest_breaking"), " ", "_") "1>") && V1InStr(step, "<" V1StrReplace(Lang_Trans("quest_breaking"), " ", "_") "2>")
			step := V1StrReplace(step, ", <" V1StrReplace(Lang_Trans("quest_breaking"), " ", "_") "2>")

		If (lilly_check := V1InStr(step, "|| " Lang_Trans("quest_lilly") . Lang_Trans("global_colon")))
			step := V1SubStr(step, 1, lilly_check - 2)

		line := step, hint := V1InStr(step, "(hint)_"), optional := V1InStr(step, Lang_Trans("lvltracker_format_optional"))
		step := LLK_StringRemove(step, Lang_Trans("lvltracker_format_optional") " ," Lang_Trans("lvltracker_format_league") " ," Lang_Trans("lvltracker_format_twink") " ")
		style := "Section xs", step := V1StrReplace(V1StrReplace(V1StrReplace(step, ": ", " : "), ". ", " . "), ", ", " , "), kill := 0, text_parts := V1Array()
		If (check := V1InStr(step, " `;"))
			step := V1SubStr(step, 1, check - 1)

		For key in vars.leveltracker.hints
			If V1InStr(step, key)
				step := V1StrReplace(step, key, V1StrReplace(key, " ", "_"))

		Loop Parse step, A_Space
		{
			If !A_LoopField || (A_Index = 1 && A_LoopField = ",")
				Continue
			If (V1SubStr(A_LoopField, 1, 1) != "(") && (V1SubStr(A_LoopField, 0) = ")")
				text_parts.Push(V1SubStr(A_LoopField, 1, -1)), text_parts.Push(V1SubStr(A_LoopField, 0))
			Else text_parts.Push(A_LoopField) ;push parts into an array so the next and previous parts can be checked/predicted
		}

		If (V1InStr(line, "buy gem:") || V1InStr(line, "buy item:")) && !guide.gemList.Count() && !guide.itemList.Count()
		{
			add := V1SubStr(line, V1InStr(line, ":") + 2), add := V1InStr(add, "(") ? V1SubStr(add, V1InStr(add, ")") + 1) : add, add := V1StrReplace(add, "_", " ")
			guide[V1InStr(line, "buy item:") ? "itemList" : "gemList"].Push(add)
			buy_prompt := 1
			Continue
		}
		Else If (V1InStr(line, "buy gem:") || V1InStr(line, "buy item:")) && (guide.gemList.Count() || guide.itemList.Count())
		{
			add := V1SubStr(line, V1InStr(line, ":") + 2), add := V1InStr(add, "(") ? V1SubStr(add, V1InStr(add, ")") + 1) : add, add := V1StrReplace(add, "_", " ")
			guide[V1InStr(line, "buy item:") ? "itemList" : "gemList"].Push(add)
			Continue
		}

		If !vars.pics.leveltracker.bullet_diamond
			vars.pics.leveltracker.bullet_diamond := LLK_ImageCache("img\GUI\bullet_diamond.png",, settings.leveltracker.fHeight - 2) , 	vars.pics.leveltracker.bullet_plus := LLK_ImageCache("img\GUI\bullet_plus.png",, settings.leveltracker.fHeight - 2)

		If buy_prompt && !hardcoded_buy
		{
			LLKGui.Add(name_main, "Pic", "Section xs", "HBitmap:*" vars.pics.leveltracker.bullet_diamond)
			LLKGui.Add(name_main, "Text", "ys x+0 cCC99FF", Lang_Trans("lvltracker_" (LLK_HasVal(guide.group1, "buy item", 1) ? "item" : "gem") "buy") . " " Lang_Trans("lvltracker_gembuy", 2))
			buy_prompt := 0
		}

		If bullets
			If !hint
				LLKGui.Add(name_main, "Pic", "Section xs", "HBitmap:*" vars.pics.leveltracker[optional ? "bullet_plus" : "bullet_diamond"])
			Else LLKGui.Add(name_main, "Text", "Section xs w" (settings.leveltracker.fHeight2 - 2)/2 " h" settings.leveltracker.fHeight2 - 2 " BackgroundTrans")

		For index, part in text_parts
		{
			spacing_check := !Blank(V1SubStr(text_parts[index + 1], 1, 1)) && V1InStr(",.:)", V1SubStr(text_parts[index + 1], 1, 1)) ? 1 : 0
			If V1InStr(part, "(lvl:")
				If (settings.leveltracker.recommend || preview)
					part := V1StrReplace(part, "lvl:")
				Else Continue

			If V1InStr(part, "(img:")
			{
				img := V1SubStr(part, V1InStr(part, "(img:") + 5), img := V1SubStr(img, 1, V1InStr(img, ")") - 1), img := V1StrReplace(img, " ", "_")
				If (img != "help") && !vars.pics.leveltracker[img]
					vars.pics.leveltracker[img] := LLK_ImageCache("img\GUI\leveling tracker\" img ".png",, settings.leveltracker.fHeight - 2)
				LLKGui.Add(name_main, "Picture", (index = 1 && bullets ? "ys x+0" : style) . (A_Index = 1 ? "" : " x+" . (settings.leveltracker.fWidth/(V1InStr(step, "(hint)_") ? 3 : 2))) . " BackgroundTrans h" settings.leveltracker["fHeight" (hint ? "2" : "")] - 2 " w-1", "HBitmap:*" (img = "help" ? vars.pics.global.help : vars.pics.leveltracker[img]))
			}
			Else
			{
				text := LLK_StringRemove(V1StrReplace(V1StrReplace(part, "&&", "&"), "&", "&&"), (preview != 2 ? "<,>," : "") "arena:,(hint)"), area := V1StrReplace(text, "areaid"), act := LLK_HasVal(areas, area,,,, 1)
				area := areaIDs[area][V1InStr(line, "img:waypoint") && areaIDs[area].mapname ? "mapname" : "name"], area := (vars.poe_version && V1InStr(area, "(") ? V1SubStr(area, 1, V1InStr(area, "(") - 2) : area)
				If V1InStr(text, "areaid") ;translate ID to location-name (and add potential act-clarification)
					text := (!preview && ((act != vars.log.act) && !V1InStr(text, "labyrinth") || V1InStr(vars.log.areaID, "hideout")) ? vars.leveltracker.acts[act] " | " : "") . area
				text := V1StrReplace(text, "_", " "), text := V1StrReplace(text, "(a11)", "(epilogue)")
				If V1InStr(part, "(quest:")
					replace := V1SubStr(text, V1InStr(text, "(quest:")), replace := V1SubStr(replace, 1, V1InStr(replace, ")")), item := V1StrReplace(V1SubStr(replace, V1InStr(replace, ":") + 1), ")"), text := V1StrReplace(text, replace, item)
				If V1RegExMatch(text_parts[index - 1], "i)img\:(arena|in-out2)") && (part != ",")
					color := "CC99FF"
				Else color := V1InStr(part, "areaid") ? "FEC076" : kill && !V1InStr("everything, it", part) || V1InStr(part, "arena:") ? "FF8111" : V1InStr(part, "<") && V1InStr(part, ">") ? "FFDB1F" : V1InStr(part, "(quest:") ? "Lime" : !vars.poe_version && V1InStr(part, "trial") || V1InStr(part, "_lab") ? "569777" : "White"
				If V1InStr(part, "(color:")
					color := V1SubStr(part, V1InStr(part, "(color:") + 7), color := V1SubStr(color, 1, V1InStr(color, ")") - 1), text := V1StrReplace(text, "(color:" color ")")
				If V1InStr(step, "(hint)_")
					LLKGui.Font(name_main, "s" settings.leveltracker.fSize - 2)

				hint_img := 0
				For key in vars.leveltracker.hints
					If V1InStr(V1StrReplace(part, "_", " "), key)
						text := IsNumber(V1SubStr(text, 0)) ? V1SubStr(text, 1, -1) : text, hint_img := 1
				If hint_img && (preview || settings.features.actdecoder && !Blank(settings.actdecoder.hotkey) || !settings.features.actdecoder || V1InStr(vars.log.areaid, "_town"))
					color := "Aqua"
				Else If (color = "Aqua") && !(preview || settings.features.actdecoder && !Blank(settings.actdecoder.hotkey) || !settings.features.actdecoder || V1InStr(vars.log.areaid, "_town"))
					color := "White"

				If V1InStr(part, "<" V1StrReplace(text, " ", "_") ">") && IsNumber(V1SubStr(text, 0))
					text := V1SubStr(text, 1, -1)
				LLKGui.Add(name_main, "Text", (index = 1 && bullets ? "ys x+0" : style) " c" color, (index = text_parts.MaxIndex()) || spacing_check || V1InStr(text_parts[index + 1], "(img:") ? text : text " ")
				LLKGui.Font(name_main, "norm s" settings.leveltracker.fSize)
				kill := (part = Lang_Trans("lvltracker_format_kill")) ? 1 : 0
			}
			style := V1InStr(part, "(img:") && !spacing_check ? "ys x+" settings.leveltracker.fWidth/3 : "ys x+0", spacing_check := 0
		}
	}
	If !preview && (guide.gemList.Count() || guide.itemList.Count())
		Leveltracker_Strings()
	LLKGui.Add(name_main, "Text", "Section xs x0 w" settings.leveltracker.fWidth//2 " h" settings.leveltracker.fWidth//2)

	LLKGui.Show(name_main, "NA x10000 y10000")
	EUI_Position(WinGetPos, &x, &y, &width, &height, "ahk_id " leveltracker_main)
}

Leveltracker_PobGemCutting(cHWND := "")
{
	global vars, settings, db
	static toggle := 0, profile0 := 0, skillset0 := 0, fSize := 0, stat_colors := V1Array("d81c1c", "00bf40", "0077FF", "White")

	profile := hwnd := ErrorLevel := check := control := skillset := gem_type := fSize0 := ""
	height := width := dimensions := gem_trimmed := renamed := translated := margin := xLast := ""
	wLast := hLast := handle := regex := v_type := color := xFirst := yFirst := ""
	yLast := regex_all := ""
	profile := settings.leveltracker.profile, pob := vars.leveltracker["pob" profile]
	If !pob.gems.Count()
	{
		LLK_ToolTip(Lang_Trans("lvltracker_gemfail"), 1,,,, "Red")
		Return
	}
	Else If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.leveltracker_gemcutting.main, "destroy"), vars.hwnd.leveltracker_gemcutting := ""
		Return
	}
	Else If (cHWND = "hide")
	{
		EUI_Status(WinSetTransColor, "Purple 0", "ahk_id " (hwnd := vars.hwnd.leveltracker_gemcutting.main))
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		vars.hwnd.leveltracker_gemcutting.main := ""
		ErrorLevel := !KeyWait("ALT")
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
		vars.hwnd.leveltracker_gemcutting.main := hwnd
		EUI_Status(WinSetTransColor, "Purple 255", "ahk_id " vars.hwnd.leveltracker_gemcutting.main)
		Return
	}

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	If !IsObject(vars.leveltracker_gemcutting)
		vars.leveltracker_gemcutting := V1Map("skillset", 1)

	If cHWND
		check := LLK_HasVal(vars.hwnd.leveltracker_gemcutting, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)

	If V1InStr(check, "skillset_")
		skillset := vars.leveltracker_gemcutting.skillset := control
	Else If V1InStr(check, "skillgroup_")
	{
		A_Clipboard := "^(" vars.leveltracker_gemcutting.regex[control] ")$"
		ErrorLevel := !KeyWait("LButton")
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
		SendInput("^{f}")
		Sleep(100)
		SendInput("{DEL}^{v}{Enter}")
		Return
	}
	Else If V1InStr(check, "font_")
	{
		fSize := settings.leveltracker_gemcutting.fSize
		If (control = "reset")
			settings.leveltracker_gemcutting.fSize := settings.leveltracker.fSize
		Else settings.leveltracker_gemcutting.fSize += (control = "minus" && fSize > 6 ? -1 : (control = "plus" ? 1 : 0))

		ErrorLevel := EUI_Status(IniWrite, settings.leveltracker_gemcutting.fSize, "ini" vars.poe_version "\leveling tracker.ini", "gemcutting", "font-size")
	}
	Else If check
	{
		LLK_ToolTip("no action")
		Return
	}

	skillset := vars.leveltracker_gemcutting.skillset, fSize := settings.leveltracker_gemcutting.fSize
	For index, val in V1Array("skill", "support", "spirit")
		If V1InStr(vars.omnikey.item.name, val)
			gem_type := val

	If (profile0 != profile) || (skillset0 != skillset) || (fSize0 != fSize)
	{
		LLK_FontDimensions(settings.leveltracker_gemcutting.fSize, &height, &width), settings.leveltracker_gemcutting.fWidth := width, settings.leveltracker_gemcutting.fHeight := height
		dimensions := V1Array("all skill gems", "all support gems", "all spirit gems"), profile0 := profile, skillset0 := skillset
		For index, group in pob.gems[vars.leveltracker_gemcutting.skillset].groups
			For index1, gem in group.gems
			{
				gem_trimmed := Trim(gem, " |–"), renamed := db.leveltracker.renamed_gems[gem_trimmed], gem_type := LLK_HasKey(db.leveltracker.gems, gem_trimmed,,,, 1)
				translated := db.leveltracker.gems[gem_type][gem_trimmed].3, dimensions.Push(renamed ? V1StrReplace(gem, gem_trimmed, renamed) : (translated ? (V1InStr(gem, "|") ? " |–" : "") translated : gem))
			}
		LLK_PanelDimensions(dimensions, settings.leveltracker_gemcutting.fSize, &width, &height)
		vars.leveltracker_gemcutting.wSelection := width, vars.leveltracker_gemcutting.regex := V1Array()
	}

	toggle := !toggle, v_GUI_name := "leveltracker_gemcutting" toggle, wSelection := vars.leveltracker_gemcutting.wSelection
	leveltracker_gemcutting := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.leveltracker_gemcutting.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_gemcutting.main, vars.hwnd.leveltracker_gemcutting := V1Map("main", leveltracker_gemcutting)

	LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Border", " " Lang_Trans("global_font") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Center BackgroundTrans gLeveltracker_PobGemCutting Border  w" settings.leveltracker_gemcutting.fWidth*2, "–")
	vars.hwnd.leveltracker_gemcutting.font_minus := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Center BackgroundTrans gLeveltracker_PobGemCutting Border  w" settings.leveltracker_gemcutting.fWidth*3, settings.leveltracker_gemcutting.fSize)
	vars.hwnd.leveltracker_gemcutting.font_reset := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Center BackgroundTrans gLeveltracker_PobGemCutting Border  w" settings.leveltracker_gemcutting.fWidth*2, "+")
	vars.hwnd.leveltracker_gemcutting.font_plus := hwnd

	EUI_Position(ControlGetPos, &xLast, , &wLast, &hLast, hwnd)
	LLKGui.Add(v_GUI_name, "Progress", "Disabled x0 y0 w" xLast + wLast " hp BackgroundBlack", 0)

	For index, set in pob.gems
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 Border BackgroundTrans  gLeveltracker_PobGemCutting w" width, " " set.title)
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border c404040 BackgroundBlack", (index = vars.leveltracker_gemcutting.skillset ? 100 : 0))
		vars.hwnd.leveltracker_gemcutting["skillset_" index] := hwnd
		If (index = 1)
		{
			LLKGui.Add(v_GUI_name, "Pic", "ys x+-1 hp-2 w-1 Border BackgroundTrans", "HBitmap:*" vars.pics.global.help)
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack ", 0)
			vars.hwnd.help_tooltips["leveltrackergemcutting_general"] := hwnd
		}
	}

	If gem_type
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs y+" settings.leveltracker_gemcutting.fHeight//4 " Border Center BackgroundTrans  gLeveltracker_PobGemCutting cYellow w" width, "all " gem_type " gems")
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border c404040 BackgroundBlack", 0)
		vars.hwnd.leveltracker_gemcutting["skillgroup_0"] := hwnd
	}

	groups := V1Map()
	For index, group in pob.gems[skillset].groups
	{
		handle := "", gem := Trim(group.gems.1, " |–")
		If (gem_type != "support") && !db.leveltracker.gems[gem_type].HasKey(gem) || (gem_type = "support") && !LLK_HasVal(group.gems, "|", 1)
			If (group.gems.Count() > 1)
				Continue

		renamed := db.leveltracker.renamed_gems[gem], gem_type := LLK_HasKey(db.leveltracker.gems, gem,,,, 1), translated := db.leveltracker.gems[gem_type][gem].3
		While groups[(renamed ? renamed : (translated ? translated : gem)) . handle]
			handle .= "|"
		groups[(renamed ? renamed : (translated ? translated : gem)) . handle] := LLK_CloneObject(group)
	}

	For key, group in groups
	{
		regex := "", index := A_Index
		For index1, gem in group.gems
		{
			gem_trimmed := Trim(gem, " |–"), gem_type := LLK_HasKey(db.leveltracker.gems, gem_trimmed,,,, 1), translated := db.leveltracker.gems[gem_type][gem_trimmed].3
			v_type := LLK_HasKey(db.leveltracker.gems, gem_trimmed,,,, 1), color := (IsNumber(db.leveltracker.gems[v_type][gem_trimmed].2) ? stat_colors[db.leveltracker.gems[v_type][gem_trimmed].2] : "White")
			renamed := db.leveltracker.renamed_gems[gem_trimmed]
			hwnd := LLKGui.Add(v_GUI_name, "Text", (index1 = 1 ? "y+" settings.leveltracker_gemcutting.fHeight//4 + 1 " " : "y+-" Ceil(settings.leveltracker_gemcutting.fHeight/5)) "xs x1 BackgroundTrans  w" width - 2 " c" color, " " (renamed ? V1StrReplace(gem, gem_trimmed, renamed) : (translated ? (V1InStr(gem, "|") ? " |–" : "") translated : gem)))
			LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)
			If (index1 = 1)
				EUI_Position(ControlGetPos, &xFirst, &yFirst, , , hwnd)
			EUI_Position(ControlGetPos, &xLast, &yLast, , &hLast, hwnd)
			regex .= (regex ? "|" : "") . V1StrReplace(renamed ? renamed : gem_trimmed, " ", ".")
			If (v_type = gem_type)
				regex_all .= (regex_all ? "|" : "") . V1StrReplace(renamed ? renamed : gem_trimmed, " ", ".")
		}
		vars.leveltracker_gemcutting.regex.Push(regex)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section Border x0  gLeveltracker_PobGemCutting y" yFirst - 1 " w" width " h" (yLast + hLast) - yFirst + 2)
		vars.hwnd.leveltracker_gemcutting["skillgroup_" index] := hwnd
	}
	vars.leveltracker_gemcutting.regex.0 := regex_all

	;Gui, %GUI_name%: Show, NA x10000 y10000
	;WinGetPos, xWin, yWin, wWin, hWin, % "ahk_id " leveltracker_gemcutting
	LLKGui.Show(v_GUI_name, "NA x" vars.client.x + vars.client.w/2 - Ceil(vars.client.h * 0.535) - wSelection " y" vars.client.y + vars.client.h * 0.1125 - settings.leveltracker_gemcutting.fHeight)
	LLK_Overlay(leveltracker_gemcutting, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Leveltracker_PobGemLinks(gem_name := "", hover := "", xPos := "", yPos := "", regex := 0)
{
	global vars, settings, db
	static toggle := 0, last_gem := "", stat_colors := V1Array("d81c1c", "00bf40", "0077FF", "White"), last_xPos := "", last_yPos := "", last_hover := V1Map(), orientation := ""

	start := longclick := ErrorLevel := v_omnikey := check2 := regex_string := v_type := v_string := ""
	dimensions := english := gem0 := wLinks := hLinks := gem_type := gem_level := gem_lookup := ""
	style := color := hwnd := xLast := yLast := wLast := hLast := wWin := ""
	hWin := ""
	If V1InStr(A_Gui, "leveltracker_gemlinks")
	{
		start := A_TickCount, vars.general.drag := vars.leveltracker.gemlinks.drag := 1
		While GetKeyState("LButton", "P")
		{
			If (A_TickCount >= start + 250)
				LLK_Drag(vars.leveltracker.gemlinks.w, vars.leveltracker.gemlinks.h, &xPos, &yPos, 1, A_Gui,, -10), longclick := 1
			Sleep(10)
		}
		If longclick
			last_xPos := xPos, last_yPos := yPos
		vars.general.drag := 0
		ErrorLevel := !KeyWait("LButton")
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		If !longclick
		{
			regex := Trim(A_GuiControl, " |–"), regex := V1SubStr(regex, 1, vars.poe_version ? V1InStr(regex, "(") - 2 : StrLen(regex))
			A_Clipboard := "^" V1StrReplace(regex, " ", ".") . (!vars.poe_version && V1InStr(A_GuiControl, "|") ? ".support" : "") "$"
			ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
			SendInput("^{f}")
			Sleep(100)
			SendInput("{DEL}^{v}")
		}
		Return
	}

	If !regex && (!gem_name && !last_gem || Blank(xPos) && Blank(last_xPos) || Blank(yPos) && Blank(last_yPos))
		Return

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	profile := settings.leveltracker.profile
	pob := vars.leveltracker["pob" profile], item := vars.omnikey.item, wHover := settings.leveltracker.fWidth * 15
	If !IsObject(vars.leveltracker.gemlinks)
		vars.leveltracker.gemlinks := V1Map()

	v_hotkey := V1InStr(gem_name, "hotkey") ? V1SubStr(gem_name, 0) : "", v_omnikey := !gem_name || V1InStr(gem_name, "hotkey") ? 0 : 1
	If V1InStr(gem_name, " of ") && LLK_HasVal(pob.gems, V1SubStr(gem_name, 1, V1InStr(gem_name, " of ") - 1),,,, 1)
		gem_name := V1SubStr(gem_name, 1, V1InStr(gem_name, " of ") - 1)
	If gem_name && !v_hotkey
		last_gem := gem_name
	Else gem_name := last_gem

	If !Blank(xPos)
		last_xPos := xPos
	Else xPos := last_xPos

	If !Blank(yPos)
		last_yPos := yPos
	Else yPos := last_yPos

	support := V1InStr(gem_name, " support") || (item.class = Lang_Trans("items_gem", 2)) ? 1 : 0, gem_name := (gem_name != "barrage support" ? V1StrReplace(gem_name, " support") : gem_name)
	check := LLK_HasVal(pob.gems, (support ? " |–" : "") . gem_name,,, 1, 1)
	If !vars.leveltracker.gemlinks.drag
		orientation := (xPos - vars.monitor.x <= vars.monitor.x + vars.client.w//2) ? "right" : "left"

	If !check.Count()
	{
		check := V1Array(), check2 := V1Array(), regex_string := V1Map()
		If vars.poe_version
		{
			For index, val in V1Array("skill", "support", "spirit")
				If val && V1InStr(item.name, Lang_Trans("items_uncut_gem", index))
					v_type := val

			For index, skillset in pob.gems
				For index2, group in skillset.groups
					For index3, gem in group.gems
						If db.leveltracker.gems[v_type][V1StrReplace(gem, " |–")]
						{
							If regex
								regex_string[V1StrReplace(gem, " |–")] := 1
							If !LLK_HasVal(check, index)
								check.Push(index)
							If !IsObject(check2[index])
								check2[index] := V1Array(index2)
							Else If !LLK_HasVal(check2[index], index2)
								check2[index].Push(index2)
						}

			If regex
				If !regex_string.Count()
				{
					LLK_ToolTip(Lang_Trans("lvltracker_gemregex", 2), 1.5,,,, "Red")
					Return
				}
				Else
				{
					For key in regex_string
						v_string .= key "|"
					A_Clipboard := "^(" Trim(V1StrReplace(v_string, " ", "."), "|") ")$"
					LLK_ToolTip(Lang_Trans("lvltracker_gemregex"), 1.5,,,, "Lime")
					Return
				}
		}
		If !check.Count()
		{
			LLK_ToolTip(Lang_Trans("lvltracker_gemnotes"), 1.5,,,, "Red")
			Return
		}
	}

	toggle := !toggle, v_GUI_name := "leveltracker_gemlinks" toggle
	leveltracker_gemlinks := LLKGui.New(v_GUI_name, "-DPIScale +LastFound +AlwaysOnTop -Caption +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_gemlinks.main, vars.hwnd.leveltracker_gemlinks := V1Map("main", leveltracker_gemlinks)

	If !hover && last_hover[gem_name] && LLK_HasVal(check, last_hover[gem_name])
		hover := vars.leveltracker.gemlinks.hover := last_hover[gem_name]
	Else hover := vars.leveltracker.gemlinks.hover := LLK_HasVal(check, hover) ? hover : check.1

	If v_hotkey && check[LLK_HasVal(check, hover) + (v_hotkey = 1 ? -1 : 1)]
		hover := vars.leveltracker.gemlinks.hover := check[LLK_HasVal(check, hover) + (v_hotkey = 1 ? -1 : 1)]

	last_hover[gem_name] := hover
	For index, val in (vars.poe_version && v_type ? check2[hover] : LLK_HasVal(pob.gems[hover].groups, (support ? " |–" : "") gem_name,,, 1, 1))
	{
		If !vars.poe_version
		{
			dimensions := V1Array(), english := V1Array()
			For iGem, vGem in pob.gems[hover].groups[val].gems
				gem0 := vGem . (V1InStr(vGem, "|") && !V1InStr(vGem, " support") ? " support" : ""), gem0 := V1StrReplace(gem0, " |–"), english.Push(gem0) , gem0 := (db.leveltracker.gems[gem0].name ? db.leveltracker.gems[gem0].name : vGem), dimensions.Push((V1InStr(vGem, "|") && !V1InStr(gem0, "|") ? " |–" : "") . gem0)
			LLK_PanelDimensions(dimensions, settings.leveltracker.fSize, &wLinks, &hLinks)
		}
		Else
		{
			dimensions := V1Array(), english := V1Array()
			For iGem, vGem in pob.gems[hover].groups[val].gems
			{
				gem0 := V1StrReplace(vGem, " |–")
				gem_type := LLK_HasKey(db.leveltracker.gems, gem0,,,, 1), gem_level := db.leveltracker.gems[gem_type][gem0].1, gem_level := !gem_level ? 0 : gem_level
				If gem_type
					gem0 := db.leveltracker.gems[gem_type][gem0].3 ? db.leveltracker.gems[gem_type][gem0].3 : gem0
				dimensions.Push((V1InStr(vGem, "|") ? " |–" : "") . gem0 " (" gem_level ")"), english.Push(V1StrReplace(vGem, " |–"))
			}
			LLK_PanelDimensions(dimensions, settings.leveltracker.fSize, &wLinks, &hLinks)
		}

		For link, gem in dimensions
		{
			gem0 := english[link]
			gem_lookup := V1InStr(gem0, "|") ? V1StrReplace(gem0, " |–") . (vars.poe_version || V1InStr(gem0, "support") ? "" : " support") : gem0, gem_lookup := V1StrReplace(V1StrReplace(gem_lookup, "vaal "), "awakened ")
			gem_lookup := V1InStr(gem_lookup, "(") ? V1SubStr(gem_lookup, 1, V1InStr(gem_lookup, "(") - 2) : gem_lookup
			style := (index = 1 && link = 1) ? (orientation = "left" ? "x0" : "x" wHover - 1) " y1" : (link = 1 ? "ys x+-1 y1" : "xs y+-" Floor(settings.leveltracker.fHeight/5))
			color := vars.poe_version ? stat_colors[db.leveltracker.gems[LLK_HasKey(db.leveltracker.gems, gem_lookup,,,, 1)][gem_lookup].2] : stat_colors[db.leveltracker.gems[gem_lookup].attribute]

			hwnd := LLKGui.Add(v_GUI_name, "Text", style " Section BackgroundTrans  w" wLinks " h" hLinks - 2 " c" color . (settings.leveltracker.gemlinksToggle ? " gLeveltracker_PobGemLinks" : ""), " " gem)
			gem := V1InStr(gem, "(") ? V1SubStr(gem, 1, V1InStr(gem, "(") - 2) : gem, gem := V1StrReplace(gem, " |–")
			LLKGui.Add(v_GUI_name, "Progress", "xp+1 yp wp-2 hp Disabled Background" (V1InStr(gem_name, gem) || v_type && db.leveltracker.gems[v_type][gem] ? "303030" : "Black"), 0)
			EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd)
		}
		If !Blank(pob.gems[hover].groups[val].label)
		{
			LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize - 2)
			LLKGui.Add(v_GUI_name, "Text", "xs Center Border BackgroundTrans w" wLinks, pob.gems[hover].groups[val].label)
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack", 0)
			LLKGui.Font(v_GUI_name, "s" settings.leveltracker.fSize)
		}
		LLKGui.Add(v_GUI_name, "Text", "x" xLast " y0 BackgroundTrans Border w" wLinks " h" yLast + hLast + 1, "") ; draw a border around gem-group
	}

	For index, val in check
	{
		LLKGui.Add(v_GUI_name, "Text", (index = 1 ? (orientation = "left" ? "ys x+-1" : "x0") " y0" : "xs y+-1") " Section BackgroundTrans Border Center w" wHover, " " pob.gems[val].title)
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  Background" (val = hover ? "303030" : "Black"), 0)
		vars.hwnd.leveltracker_gemlinks["skillset" val] := hwnd
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &wWin, &hWin, "ahk_id " leveltracker_gemlinks)
	If !vars.leveltracker.gemlinks.drag
		xPos -= (orientation = "left") ? wWin - wHover//2 : wHover//2
	Gui_CheckBounds(&xPos, &yPos, wWin, hWin), vars.leveltracker.gemlinks.w := wWin, vars.leveltracker.gemlinks.h := hWin
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(leveltracker_gemlinks, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	If v_hotkey
	{
		ErrorLevel := !KeyWait("SC010")
		ErrorLevel := !KeyWait("SC012")
	}
}

Leveltracker_PobImport(b64, profile)
{
	global vars, db, settings, JSON
	static classes := "", replace := V1Map("&lt;", "<", "&gt;", ">", "&quot;", "`"", "&amp;", "&&", "&apos;", "'")

	pobString := compressed := v_buffer := decompressed := xml := v_class := tree := build := ""
	ascendancies := trees0 := trees := failed_versions := treeDB := gems := bandit := geartracker_gems := ""
	searchstrings_gems := Parse := ascendancy := version := nodes := count := title := masteries := ""
	mastery := inverted := skills := skillsets := skillsets_final := groups := group := support := ""
	name := level := name0 := attribute := ErrorLevel := gem_dump := regex := regex_dump := ""
	If !classes
		If vars.poe_version
			classes := V1Map("mercenary", V1Array("tactician", "witchhunter", "gemling legionnaire"), "monk", V1Array("invoker", "acolyte of chayula", "martial artist"), "ranger", V1Array("deadeye", "pathfinder"), "sorceress", V1Array("stormweaver", "chronomancer", "disciple of varashta"), "warrior", V1Array("titan", "warbringer", "smith of kitava"), "witch", V1Array("infernalist", "blood mage", "lich", "abyssal lich"), "huntress", V1Array("amazon", "ritualist", "spirit walker"), "druid", V1Array("oracle", "shaman"))
		Else classes := V1Map("scion", V1Array("ascendant", "reliquarian", "luminary"), "marauder", V1Array("juggernaut", "berserker", "chieftain"), "ranger", V1Array("warden", "deadeye", "pathfinder"), "witch", V1Array("occultist", "elementalist", "necromancer") , "duelist", V1Array("slayer", "gladiator", "champion"), "templar", V1Array("inquisitor", "hierophant", "guardian"), "shadow", V1Array("assassin", "trickster", "saboteur"))

	If !Base64Dec((pobString := RTrim(b64, "=")), &compressed) || !(v_buffer := zlib_Decompress(&decompressed, compressed, compressed.Size))
		Return
	xml := V1StrReplace(StrGet(decompressed, v_buffer, "UTF-8"), "`t"), xml := LLK_StringCase(xml)

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	If !vars.poe_version && V1InStr(xml, "<PathOfBuilding>") && V1InStr(xml, "</PathOfBuilding>") || vars.poe_version && V1InStr(xml, "<PathOfBuilding2>") && V1InStr(xml, "</PathOfBuilding2>")
	{
		For text, replacement in replace
			xml := V1StrReplace(xml, text, replacement)

		v_class := V1SubStr(xml, V1InStr(xml, " classname=`"") + 12), v_class := V1SubStr(v_class, 1, V1InStr(v_class, "`"") - 1)
		tree := V1SubStr(xml, V1InStr(xml, "<tree ")), tree := V1SubStr(tree, 1, V1InStr(tree, "</tree>") - 2)
		build := V1SubStr(xml, V1InStr(xml, "<build ")), build := V1SubStr(build, 1, V1InStr(build, "`n"))
		ascendancies := V1Array(), trees0 := V1Array(), trees := V1Array(), failed_versions := V1Map()
		treeDB := db.leveltracker.trees, gems := db.leveltracker.gems
		bandit := V1SubStr(build, V1InStr(build, "bandit=`"") + 8), bandit := V1SubStr(bandit, 1, V1InStr(bandit, "`"") - 1)
		geartracker_gems := V1Map(), searchstrings_gems := V1Array(V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()))

		Loop Parse tree, "`n", "`r"
			If V1InStr(A_LoopField, "<spec")
			{
				ascendancy := V1SubStr(A_LoopField, V1InStr(A_LoopField, " ascendclassid=`"") + 16), ascendancy := V1SubStr(ascendancy, 1, V1InStr(ascendancy, "`"") - 1)
				If ascendancy && !LLK_HasVal(ascendancies, classes[v_class][ascendancy])
					ascendancies.Push(classes[v_class][ascendancy])

				version := V1SubStr(A_LoopField, V1InStr(A_LoopField, " treeVersion=`"") + 14), version := V1SubStr(version, 1, V1InStr(version, "`"") - 1)
				nodes := V1SubStr(A_LoopField, V1InStr(A_LoopField, " nodes=`"") + 8), nodes := V1SubStr(nodes, 1, V1InStr(nodes, "`"") - 1), nodes := V1Split(nodes, ",")
				If Blank(version) || failed_versions[version] || !LLK_HasVal(treeDB.supported, version) || !Leveltracker_PobSkilltree("init " version, &failed_versions)
					Continue

				count := 0
				For index, node in nodes ; check for filler-trees that don't have allocated nodes
					count += (treeDB[version].nodes[node].ascendancyname || !Blank(treeDB[version].nodes[node][vars.poe_version ? "classesstart" : "classstartindex"])) ? 0 : 1
				If !count
					Continue

				If V1InStr(A_LoopField, " title=`"")
					title := V1SubStr(A_LoopField, V1InStr(A_LoopField, " title=`"") + 8), title := V1SubStr(title, 1, V1InStr(title, "`"") - 1), title := Leveltracker_PobRemoveTags(title)
				Else title := "untitled tree"

				masteries := V1Map()
				If !vars.poe_version && V1InStr(A_LoopField, "masteryEffects=`"")
				{
					parse := V1SubStr(A_LoopField, V1InStr(A_LoopField, "masteryEffects=`"") + 16), parse := V1SubStr(parse, 1, V1InStr(parse, "`"") - 1)
					Loop Parse parse, "`,", "{}"
						If Mod(A_Index, 2)
							mastery := A_LoopField
						Else masteries[mastery] := A_LoopField
				}
				trees0.Push(V1Map("title", title, "nodes", nodes, "masteries", masteries, "version", version))
			}

		If !ascendancies.Count()
			ascendancies := V1Array("none")

		inverted := (trees0.1.nodes.Count() > trees0[trees0.MaxIndex()].nodes.Count())
		For index, v_object in trees0
			If inverted
				trees.InsertAt(1, v_object)
			Else trees.Push(v_object)

		skills := V1SubStr(xml, V1InStr(xml, "<skills ")), skills := V1SubStr(skills, V1InStr(skills, "`n") + 1)
		skills := V1SubStr(skills, 1, V1InStr(skills, "</skills>") - 2), skills := V1StrReplace(skills, "<skillset ", "§")
		skillsets := V1Split(skills, "§")
		While skillsets.Count() && (Blank(skillsets.1) || !V1InStr(skillsets.1, "`n"))
			skillsets.RemoveAt(1)
		skillsets_final := V1Array()
		For index, skillset in skillsets
		{
			groups := V1Array(), group := ""
			Loop Parse skillset, "`n", "`r"
			{
				If !IsObject(group)
					group := V1Map("label", "", "gems", V1Array())
				If (A_Index = 1) && V1InStr(A_LoopField, "title=`"")
					title := V1SubStr(A_LoopField, V1InStr(A_LoopField, "title=`"") + 7), title := Leveltracker_PobRemoveTags(V1SubStr(title, 1, V1InStr(title, "`"") - 1))
				Else If (A_Index = 1) && !V1InStr(A_LoopField, "title=`"")
					title := "default"
				If V1RegExMatch(A_LoopField, "<Skill.*/>")
					Continue
				If V1InStr(A_LoopField, "<skill ") && V1InStr(A_LoopField, "label=") && !V1InStr(A_LoopField, "label=`"`"")
					group.label := V1SubStr(A_LoopField, V1InStr(A_LoopField, "label=`"") + 7), group.label := Leveltracker_PobRemoveTags(V1SubStr(group.label, 1, V1InStr(group.label, "`"") - 1))
				If V1InStr(A_LoopField, "<Gem ") && !V1InStr(A_LoopField, "namespec=`"`"")
				{
					support := V1InStr(A_LoopField, "/supportgem")
					name := V1SubStr(A_LoopField, V1InStr(A_LoopField, "namespec=`"") + 10), name := V1SubStr(name, 1, V1InStr(name, "`"") - 1), name := V1StrReplace(V1StrReplace(name, "vaal "), "awakened ")
					If V1InStr(name, ":")
						name := V1SubStr(name, 1, V1InStr(name, ":") - 1)
					If !support && V1InStr(name, " of ") && gems[V1SubStr(name, 1, V1InStr(name, " of ") - 1)]
						name := V1SubStr(name, 1, V1InStr(name, " of ") - 1)

					If !Blank(name)
					{
						group.gems.Push((support ? " |–" : "") . name)
						If !vars.poe_version && gems[name . (support && !V1InStr(name, "support") ? " support" : "")] && !LLK_PatternMatch(name, "", V1Array("enlighten", "empower", "enhance"),,, 0) && !LLK_HasVal(vars.leveltracker.starter_gems[v_class], name)
						{
							geartracker_gems["(" ((level := gems[name (support && !V1InStr(name, "support") ? " support" : "")].level) < 10 ? "0" : "") . level ") gem: " name] := 1
							name0 := name . (support && !V1InStr(name, "support") ? " support" : ""), attribute := gems[name0].attribute ? gems[name0].attribute : 4
							searchstrings_gems[attribute][support ? 2 : 1][name0] := 1
						}
					}
				}
				If V1InStr(A_LoopField, "</skill>")
				{
					If group.gems.Count()
						groups.Push(group)
					group := ""
				}
			}
			If groups.Count()
				skillsets_final.Push(V1Map("title", title, "groups", groups))
			title := ""
		}

		If !vars.poe_version
		{
			v_object := V1Map("class", v_class, "ascendancies", ascendancies, "bandit", bandit, "gems", skillsets_final, "trees", trees, "active tree", 1, "vendors", "")
			ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.bandit := bandit), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "bandit")

			For key in geartracker_gems
				gem_dump .= (!gem_dump ? "" : "`n") key "=1"
			If gem_dump
				ErrorLevel := EUI_Status(IniWrite, gem_dump, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gems")
			Else ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Tracker - Gems")

			For index, v_array in searchstrings_gems
				For index, oGems in v_array
				{
					For gem in oGems
					{
						If (StrLen(regex "|" gem) > 246)
							regex_dump .= (!regex_dump ? "" : " `;`;`; ") "^(" regex ")$", regex := ""
						regex .= (!regex ? "" : "|") V1StrReplace(V1StrReplace(gem, " support", ".*t"), " ", ".")
					}
				}

			If regex
				regex_dump .= (!regex_dump ? "" : " `;`;`; ") "^(" regex ")$", regex := ""
			If regex_dump
			{
				ErrorLevel := EUI_Status(IniWrite, "`"" regex_dump "`"", "ini\search-strings.ini", "hideout lilly", "00-PoB gems: slot " (!profile ? "1" : profile))
				If !vars.searchstrings.list["hideout lilly"]
				{
					ErrorLevel := EUI_Status(IniWrite, 0, "ini\search-strings.ini", "Searches", "hideout lilly")
					vars.searchstrings.list["hideout lilly"] := V1Map()
				}
			}
			Else ErrorLevel := EUI_Status(IniDelete, "ini\search-strings.ini", "hideout lilly", "00-PoB gems: slot " (!profile ? "1" : profile))

			If vars.searchstrings.list["hideout lilly"]
				Init_searchstrings()
		}
		Else v_object := V1Map("class", v_class, "ascendancies", ascendancies, "gems", skillsets_final, "trees", trees, "active tree", 1)

		For key, val in v_object
			ErrorLevel := EUI_Status(IniWrite, "`"" (IsObject(val) ? json.dump(val) : val) "`"", "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", key)
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active skillsets")
		Return v_object
	}
}

Leveltracker_PobRemoveTags(v_string)
{
	return RegExReplace(v_string, "i)\^(?:x[0-9a-f]{6}|[0-9])|&(?:#[0-9]+|#x[0-9a-f]+|[a-z]+);")
}

Leveltracker_PobSkilltree(mode := "", &failed_versions := "")
{
	global vars, settings, JSON, db
	static angles := "", pen := "", brush := "", wait := "", radii := "", toggle := 0, color1 := "", color2 := "", opacity := ""

	check := color_pick := ErrorLevel := version := dev := v_file := v_download := file_new := ""
	profile := xPos := yPos := reset_pos := ascendancy := ascendancy_trees := ascendancy_points := ascendant_points := ""
	v_lab := group := orbit := orbitIndex := x_coord := y_coord := margin := angle := ""
	radius := horizontal := wPen := x := y := v_type := new_node := rNode := ""
	offsets := rAttr := xAttr := yAttr := connection_array := group2 := x_coord2 := y_coord2 := ""
	orbit2 := orbitIndex2 := angle2 := radius2 := x2 := y2 := rConnection := cX := ""
	cY := angleCheck1 := angleCheck2 := xCheck := yCheck := v_min := iOuter := path1 := ""
	angle1 := path2 := start := end := points := new_connection := divisor := wPanel := ""
	hPanel := ""
	check := LLK_HasVal(vars.hwnd.skilltree_schematics, mode), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If V1InStr(check, "color_")
	{
		If (vars.system.click = 1)
			color_pick := RGB_Picker((control = 1 ? color1 : color2))
		Else color_pick := (control = 1) ? "00CC00" : "FF0000"

		If Blank(color_pick)
			Return
		color_pick := (color_pick = "800080") ? "810081" : color_pick
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.leveltracker["pobtree_color" control] := color_pick) "`"", "ini" vars.poe_version "\leveling tracker.ini", "settings", "pob-tree color " (control = 1 ? "spec" : "unspec"))
		For key, pBrush in brush
			Gdip_DeleteBrush(pBrush)
		For key, pPen in pen
			Gdip_DeletePen(pPen)
		angles := ""
	}
	Else If (check = "opacity")
	{
		For key, pBrush in brush
			Gdip_DeleteBrush(pBrush)
		For key, pPen in pen
			Gdip_DeletePen(pPen)
		angles := ""
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.pobtree_opacity := LLK_ControlGet(mode)), "ini" vars.poe_version "\leveling tracker.ini", "settings", "pob-tree opacity")
	}
	Else If !Blank(check)
	{
		LLK_ToolTip("no action")
		Return
	}

	If !angles
	{
		angles := V1Array(V1Array(30, 45, 60, 90, 120, 135, 150, 180, 210, 225, 240, 270, 300, 315, 330) , V1Array(10, 20, 30, 40, 45, 50, 60, 70, 80, 90, 100, 110, 120, 130, 135, 140, 150, 160, 170, 180, 190, 200, 210, 220, 225, 230, 240, 250, 260, 270, 280, 290, 300, 310, 315, 320, 330, 340, 350))
		angles.1.0 := 0, angles.2.0 := 0
		radii := V1Map("classstart", 200, "mastery", 100, "keystone", 100, "notable", 60, "normal", 40, "line", 10)
		color1 := settings.leveltracker.pobtree_color1, color2 := settings.leveltracker.pobtree_color2, opacity := Format("{:#x}", settings.leveltracker.pobtree_opacity)

		brush := V1Map("white", Gdip_BrushCreateSolid(opacity "ffffff"), "white2", Gdip_BrushCreateSolid(Format("{:#x}", Max(0x99, opacity)) . "ffffff"), "white3", Gdip_BrushCreateSolid(0xffffffff) , "red0", Gdip_BrushCreateSolid(opacity "ff0000"), "red", Gdip_BrushCreateSolid(opacity . color2), "red2", Gdip_BrushCreateSolid(Format("{:#x}", Max(0x99, opacity)) . color2), "red3", Gdip_BrushCreateSolid("0xff" . color2), "red4", Gdip_BrushCreateSolid(0xffff0000) , "green0", Gdip_BrushCreateSolid(opacity "00cc00"), "green", Gdip_BrushCreateSolid(opacity . color1), "green2", Gdip_BrushCreateSolid(Format("{:#x}", Max(0x99, opacity)) . color1), "green3", Gdip_BrushCreateSolid("0xff" . color1), "green4", Gdip_BrushCreateSolid(0xff00cc00) , "blue0", Gdip_BrushCreateSolid(opacity "0000ff"), "blue4", Gdip_BrushCreateSolid(0xff0000ff) , "black", Gdip_BrushCreateSolid(0xff000000), "gray", Gdip_BrushCreateSolid(0xff606060), "yellow", Gdip_BrushCreateSolid(opacity "ffff00"))
		pen := ""
	}

	If (mode = "close")
	{
		vars.leveltracker.skilltree_schematics.GUI := 0, LLK_Overlay(vars.hwnd.skilltree_schematics.info, "destroy")
		LLKGui.Destroy("skilltree_schematics")
		Return
	}
	Else If (mode = "hide")
	{
		LLK_Overlay(vars.hwnd.skilltree_schematics.main, "hide")
		ErrorLevel := !KeyWait("ALT")
		LLK_Overlay(vars.hwnd.skilltree_schematics.main, "show")
		Return
	}

	If wait && !V1InStr(mode, "init ")
		Return

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	If V1InStr(mode, "init ")
	{
		version := V1SubStr(mode, V1InStr(mode, " ") + 1), dev := settings.general.dev_env
		If !FileExist(v_file := "data\global\[leveltracker] tree" vars.poe_version " " version ".json")
		{
			LLK_ToolTip(Lang_Trans("global_downloading"), 2,,,, "Yellow")
			Try v_download := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/" (dev ? "dev" : "main") "/data/global/%5Bleveltracker%5D%20tree" vars.poe_version "%20" version ".json")
			If (V1SubStr(v_download, 1, 1) . V1SubStr(v_download, 0) != "{}")
			{
				failed_versions[version] := 1
				Return
			}
			file_new := FileOpen(v_file, "w", "UTF-8-RAW")
			file_new.Write(v_download), file_new.Close()
			Sleep(500)
			If !FileExist(v_file)
			{
				LLK_FilePermissionError("create", v_file), failed_versions[version] := 1
				Return
			}
		}
		If !db.leveltracker.trees[version].Count()
			db.leveltracker.trees[version] := json.Load(LLK_FileRead(v_file)), db.leveltracker.trees[version].constants.orbitradii.RemoveAt(0), db.leveltracker.trees[version].constants.skillsperorbit.RemoveAt(0)
		Return db.leveltracker.trees[version].Count()
	}
	wait := 1
	profile := settings.leveltracker.profile, active := vars.leveltracker["PoB" profile]["active tree"]
	If (active > vars.leveltracker["PoB" profile].trees.Count())
		ErrorLevel := EUI_Status(IniWrite, (active := vars.leveltracker["PoB" profile]["active tree"] := 1), "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active tree")
	version := vars.leveltracker["PoB" profile].trees[active].version
	scale := "0." (StrLen(vars.client.h) < 4 ? "0" : "") vars.client.h

	If (mode = "drag")
	{
		EUI_Position(WinGetPos, &xPos, &yPos, , , "ahk_id " vars.hwnd.skilltree_schematics.main)
		vars.leveltracker.skilltree_schematics.offsets := V1Array(vars.general.xMouse - xPos, vars.general.yMouse - yPos)
		SetTimer(Leveltracker_PobSkilltreeMove, 15)
		ErrorLevel := !KeyWait("RButton")
		SetTimer(Leveltracker_PobSkilltreeMove, 0)
		vars.leveltracker.skilltree_schematics.offsets := wait := 0
		Return
	}
	Else If mode && V1InStr("prev, next", mode)
	{
		If (mode = "prev") && (active > 1)
			ErrorLevel := EUI_Status(IniWrite, (active := vars.leveltracker["PoB" profile]["active tree"] -= 1), "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active tree")
		Else If (mode = "next") && (vars.leveltracker["PoB" profile].trees.Count() > active)
			ErrorLevel := EUI_Status(IniWrite, (active := vars.leveltracker["PoB" profile]["active tree"] += 1), "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB", "active tree")
		Else LLK_ToolTip(Lang_Trans("lvltracker_endreached"), 1,,,, "Yellow")
		reset_pos := 1
	}
	Else If V1InStr(mode, "ascendancy ")
		ascendancy := V1SubStr(mode, 0), ascendancy_trees := V1Array(V1Array(), V1Array(), V1Array(), V1Array()), ascendancy_points := V1Array()
	Else If (mode = "reset")
		vars.leveltracker.skilltree_schematics.xPos := "reset"

	If !version || !Leveltracker_PobSkilltree("init " version) || !vars.leveltracker["PoB" profile].trees.Count()
	{
		LLK_ToolTip(Lang_Trans("lvltracker_" (!vars.leveltracker["PoB" profile].trees.Count() ? "treenone" : "treeerror")), 2,,,, "Red")
		wait := 0
		Return
	}
	tree := db.leveltracker.trees[version]

	If ascendancy
	{
		For iTree, vTree in vars.leveltracker["PoB" profile].trees
		{
			ascendant_points := 0
			For iNode, vNode in vTree.nodes
				If tree.nodes[vNode].ascendancyname && !tree.nodes[vNode].isBloodline
					If tree.nodes[vNode].isascendancystart
						ascendancy_points.InsertAt(1, vNode)
					Else ascendancy_points.Push(vNode), ascendant_points += tree.nodes[vNode].ismultiplechoiceoption || tree.nodes[vNode].isfreeallocate ? 1 : 0
			v_lab := (ascendancy_points.Count() - ascendant_points) // 2

			If ascendancy_points.Count() && !ascendancy_trees[v_lab].Count()
				ascendancy_trees[v_lab] := ascendancy_points.Clone()
			If (v_lab = ascendancy)
				Break
			Else ascendancy_points := V1Array()
		}
	}

	allocated_previous := vars.leveltracker["PoB" profile].trees[active - 1].nodes.Clone()
	tree_title := vars.leveltracker["PoB" profile].trees[active].title, tree_count := vars.leveltracker["PoB" profile].trees.Count()
	If !allocated_previous.Count()
		allocated_previous := V1Array()
	allocated_overlap := V1Map()
	allocated := V1Array()
	For index, node in vars.leveltracker["PoB" profile].trees[active].nodes
	{
		If tree.nodes[node].ismastery || tree.nodes[node].isascendancystart
			allocated.InsertAt(tree.nodes[node].ismastery ? 1 : 0, node)
		Else allocated.Push(node)
		allocated_overlap[node] := 1
	}
	For index, node in allocated_previous
		allocated_overlap[node] := 1
	For index, node in ascendancy_points
		allocated_overlap[node] := 1, allocated.Push(node), allocated_previous.Push(node)

	x_coords := V1Array("", ""), y_coords := V1Array("", "")

	For node in allocated_overlap
	{
		If tree.nodes[node].ismastery || tree.nodes[node].expansionjewel.parent || tree.nodes[node].ascendancyname && !ascendancy
			Continue
		group := tree.nodes[node].group, orbit := tree.nodes[node].orbit, orbitIndex := tree.nodes[node].orbitIndex
		x_coord := tree.groups[group].x, y_coord := tree.groups[group].y
		margin := 500

		If ascendancy && tree.nodes[node].HasKey(vars.poe_version ? "classesstart" : "classstartindex")
			ascendancy_points.Push(node)

		If Blank(orbit) || Blank(orbitindex)
			Continue

		If (tree.constants.skillsperorbit[orbit] = 16)
			angle := angles.1[orbitIndex]
		Else If (tree.constants.skillsperorbit[orbit] = 40)
			angle := angles.2[orbitIndex]
		Else angle := (360/tree.constants.skillsperorbit[orbit]) * orbitIndex

		radius := tree.constants.orbitradii[orbit]
		x_coord := radius * cos((angle - 90) * 0.017453293252) + x_coord
		y_coord := radius * sin((angle - 90) * 0.017453293252) + y_coord

		If Blank(x_coords.1) || (x_coord - margin < x_coords.1)
			x_coords.1 := x_coord - margin
		If Blank(x_coords.2) || (x_coord + margin > x_coords.2)
			x_coords.2 := x_coord + margin
		If Blank(y_coords.1) || (y_coord - margin < y_coords.1)
			y_coords.1 := y_coord - margin
		If Blank(y_coords.2) || (y_coord + margin > y_coords.2)
			y_coords.2 := y_coord + margin
	}

	mWidth := Abs(x_coords.2 - x_coords.1), mHeight := Abs(y_coords.2 - y_coords.1)
	If (mode = "overview")
	{
		If (mWidth / mHeight >= 1.25)
			horizontal := 1, scale := V1Round(vars.monitor.w / 2 / mWidth, 4)
		Else
		{
			If (mHeight > vars.monitor.h * 0.90)
				scale := V1Round(vars.monitor.h * 0.90 / mHeight, 4)
			If (mWidth * scale > vars.monitor.w / 3)
				scale := V1Round(vars.monitor.w / 3 / mWidth, 4)
		}
		For kPens, vPen in pen
			Gdip_DeletePen(vPen)
		wPen := Max(2, Ceil(radii.line * scale)), pen := V1Map("white", Gdip_CreatePen(0xffffffff, wPen), "green", Gdip_CreatePen("0xff" . color1, wPen), "red", Gdip_CreatePen("0xff" . color2, wPen))
	}
	mWidth := V1Round(mWidth * scale), mHeight := V1Round(mHeight * scale), xOffset := x_coords.1, yOffset := y_coords.1

	If !pen
		wPen := Max(2, Ceil(radii.line * scale)), pen := V1Map("white", Gdip_CreatePen(opacity "ffffff", wPen), "green", Gdip_CreatePen(opacity . color1, wPen), "red", Gdip_CreatePen(opacity . color2, wPen))

	hwnd_skilltree_schematics := LLKGui.Configure("skilltree_schematics: -DPIScale -Caption +E0x80000 +E0x20 +ToolWindow +LastFound +OwnDialogs +AlwaysOnTop ")
	LLKGui.Show("skilltree_schematics", "NA")

	hbmBitmap := CreateDIBSection(mWidth, mHeight)
	hdcBitmap := CreateCompatibleDC()
	obmBitmap := SelectObject(hdcBitmap, hbmBitmap)
	gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
	If (mode = "overview")
	{
		Gdip_FillRectangle(gBitmap, brush.gray, 0, 0, mWidth, mHeight)
		Gdip_FillRectangle(gBitmap, brush.black, 2, 2, mWidth - 4, mHeight - 4)
	}
	Gdip_SetSmoothingMode(gBitmap, 4)
	masteries := vars.leveltracker["PoB" profile].trees[active].masteries
	masteries_previous := vars.leveltracker["PoB" profile].trees[active - 1].masteries

	For index, outer in (ascendancy ? V1Array(2) : V1Array(1, 2))
		For index, node in (ascendancy ? ascendancy_points : (outer = 2 ? allocated : allocated_previous))
		{
			If tree.nodes[node].expansionjewel.parent || (outer = 1 && !ascendancy) && LLK_HasVal(allocated, node) || tree.nodes[node].ascendancyname && !LLK_HasVal(ascendancy_points, node)
				Continue

			group := tree.nodes[node].group
			x_coord := (tree.groups[group].x - xOffset) * scale, y_coord := (tree.groups[group].y - yOffset) * scale

			orbit := tree.nodes[node].orbit, orbitIndex := tree.nodes[node].orbitIndex
			If Blank(orbit) || Blank(orbitindex)
				Continue
			If (tree.constants.skillsperorbit[orbit] = 16)
				angle := angles.1[orbitIndex]
			Else If (tree.constants.skillsperorbit[orbit] = 40)
				angle := angles.2[orbitIndex]
			Else angle := (360/tree.constants.skillsperorbit[orbit]) * orbitIndex

			radius := tree.constants.orbitradii[orbit] * scale
			x := radius * cos((angle - 90) * 0.017453293252) + x_coord
			y := radius * sin((angle - 90) * 0.017453293252) + y_coord

			v_type := tree.nodes[node].isnotable || tree.nodes[node].isjewelsocket ? "notable" : tree.nodes[node].ismastery ? "mastery" : tree.nodes[node].HasKey(vars.poe_version ? "classesstart" : "classstartindex") ? (vars.poe_version ? "keystone" : "classstart") : tree.nodes[node].iskeystone ? "keystone" : "normal"
			new_node := !LLK_HasVal(ascendancy ? ascendancy_trees[ascendancy - 1] : allocated_previous, node) || (masteries[node] != masteries_previous[node]) ? 1 : 0
			pBrush := (outer = 1) ? "red" : tree.nodes[node].HasKey(vars.poe_version ? "classesstart" : "classstartindex") ? (vars.poe_version ? "yellow" : "white") : new_node ? "green" : "white"
			pBrush .= (mode = "overview") ? "3" : (v_type = "mastery") ? "2" : ""
			Gdip_FillEllipseC(gBitmap, brush[pBrush], x, y, rNode := Ceil(radii[v_type] * scale), rNode)

			If tree.nodes[node].HasKey(vars.poe_version ? "classesstart" : "classstartindex")
			{
				If !Blank(vars.leveltracker.skilltree_schematics.classOrigin.1)
					offsets := V1Array(V1Round(x) - vars.leveltracker.skilltree_schematics.classOrigin.1, V1Round(y) - vars.leveltracker.skilltree_schematics.classOrigin.2)
				vars.leveltracker.skilltree_schematics.classOrigin := V1Array(V1Round(x), V1Round(y))
				If IsNumber(vars.leveltracker.skilltree_schematics.xPos)
					vars.leveltracker.skilltree_schematics.xPos -= offsets.1, vars.leveltracker.skilltree_schematics.yPos -= offsets.2

				If !vars.poe_version
					For kAttr, vAttr in V1Map("blue", 0, "green", 120, "red", 240)
					{
						rAttr := 130 * scale
						xAttr := rAttr * cos((vAttr - 90) * 0.017453293252) + x_coord
						yAttr := rAttr * sin((vAttr - 90) * 0.017453293252) + y_coord
						kAttr .= (mode = "overview") ? "4" : "0"
						Gdip_FillEllipseC(gBitmap, brush[kAttr], xAttr, yAttr, radii.normal * scale, radii.normal * scale)
					}
				Continue
			}

			If (v_type = "mastery")
			{
				For iMastery, vMastery in tree.nodes[node].masteryEffects
					If (vMastery = masteries[node])
						Gdip_TextToGraphics(gBitmap, iMastery, "x" x - V1Round(rNode * 0.65) " y" y - rNode * 0.8 " s" Floor(rNode * 1.8))
			}
			For inner in (outer = 1 && !vars.poe_version ? V1Array(1, 2) : V1Array(1))
				For index2, connection in (vars.poe_version ? tree.nodes[node].connections : tree.nodes[node][(inner = 1) ? "out" : "in"])
				{
					If vars.poe_version
						connection_array := connection.Clone(), connection := connection.id

					If !vars.poe_version && !LLK_HasVal((outer = 2) ? allocated : allocated_previous, connection) || vars.poe_version && !LLK_HasVal(allocated_previous, connection) && !LLK_HasVal(allocated, connection) || tree.nodes[connection].ismastery || tree.nodes[connection].HasKey(vars.poe_version ? "classesstart" : "classstartindex") || tree.nodes[connection].expansionjewel.parent || tree.nodes[connection].ascendancyname && !LLK_HasVal(ascendancy_points, connection) || (tree.nodes[node].ascendancyname = "ascendant") && V1InStr(tree.nodes[node].name, "Path of the ") || (inner = 2) && tree.nodes[node].ismastery
						Continue
					group2 := tree.nodes[connection].group
					x_coord2 := (tree.groups[group2].x - xOffset) * scale, y_coord2 := (tree.groups[group2].y - yOffset) * scale
					orbit2 := tree.nodes[connection].orbit, orbitIndex2 := tree.nodes[connection].orbitIndex

					If (tree.constants.skillsperorbit[orbit2] = 16)
						angle2 := angles.1[orbitIndex2]
					Else If (tree.constants.skillsperorbit[orbit2] = 40)
						angle2 := angles.2[orbitIndex2]
					Else angle2 := (360/tree.constants.skillsperorbit[orbit2]) * orbitIndex2

					radius2 := tree.constants.orbitradii[orbit2] * scale
					x2 := radius2 * cos((angle2 - 90) * 0.017453293252) + x_coord2
					y2 := radius2 * sin((angle2 - 90) * 0.017453293252) + y_coord2

					rConnection := tree.constants.orbitradii[Abs(connection_array.orbit)] * (connection_array.orbit < 0 ? -1 : 1) * scale
					rConnection := !rConnection ? 0 : rConnection
					If vars.poe_version && rConnection
					{
						cX := (x + x2)/2 + (y2 - y) * (rConnection > 0 ? 1 : -1) * Sqrt((rConnection**2 / ((x - x2)**2 + (y - y2)**2)) - 0.25)
						cY := (y + y2)/2 + (x - x2) * (rConnection > 0 ? 1 : -1) * Sqrt((rConnection**2 / ((x - x2)**2 + (y - y2)**2)) - 0.25)
						angleCheck1 := V1Array(), angleCheck2 := V1Array()

						Loop
						{
							If (A_Index > 360)
								Break
							xCheck := Abs(rConnection) * cos((A_Index - 90) * 0.017453293252) + cX
							yCheck := Abs(rConnection) * sin((A_Index - 90) * 0.017453293252) + cY
							angleCheck1[A_Index] := V1Array(x - xCheck, y - yCheck)
							angleCheck2[A_Index] := V1Array(x2 - xCheck, y2 - yCheck)
						}
						Loop 2
						{
							v_min := 1000000, iOuter := A_Index
							For index, val in (iOuter = 1 ? angleCheck1 : angleCheck2)
								If (Abs(val.1) + Abs(val.2) < v_min)
									%("angle" iOuter)% := index, v_min := Abs(val.1) + Abs(val.2)
						}
						x_coord2 := cX, y_coord2 := cY, radius2 := Abs(rConnection)
					}

					path1 := (360 - Max(rConnection ? angle1 : angle, angle2)) + Min(rConnection ? angle1 : angle, angle2), path2 := Max(rConnection ? angle1 : angle, angle2) - Min(rConnection ? angle1 : angle, angle2)

					If (path1 <= path2)
						start := Max(rConnection ? angle1 : angle, angle2), end := Min(rConnection ? angle1 : angle, angle2) + 360
					Else start := Min(rConnection ? angle1 : angle, angle2), end := Max(rConnection ? angle1 : angle, angle2)
					points := V1Array()

					If vars.poe_version && rConnection || (orbit = orbit2) && (group = group2) && (!vars.poe_version || tree.constants.orbitradii[Abs(connection_array.orbit)] = 0)
					{
						Loop
						{
							If (start + A_Index - 1 > end) || (A_Index > 360)
								Break
							points.Push(radius2 * cos((start - 90 + A_Index - 1) * 0.017453293252) + x_coord2)
							points.Push(radius2 * sin((start - 90 + A_Index - 1) * 0.017453293252) + y_coord2)
						}
					}
					Else points := V1Array(x, y), points.Push(radius2 * cos((angle2 - 90) * 0.017453293252) + x_coord2), points.Push(radius2 * sin((angle2 - 90) * 0.017453293252) + y_coord2)

					new_connection := !LLK_HasVal(ascendancy ? ascendancy_trees[ascendancy - 1] : allocated_previous, connection) || new_node && LLK_HasVal(allocated, connection) ? 1 : 0
					Gdip_DrawCurve(gBitmap, pen[(outer = 1) || vars.poe_version && LLK_HasVal(allocated_previous, connection) && !LLK_HasVal(allocated, connection) ? "red" : new_connection ? "green" : "white"], points, 0.5)
					v_type := tree.nodes[connection].isnotable || tree.nodes[node].isjewelsocket ? "notable" : tree.nodes[connection].ismastery ? "mastery" : tree.nodes[connection].iskeystone ? "keystone" : "normal"
				}
		}

	If !IsNumber(xPos := vars.leveltracker.skilltree_schematics.xPos)
		vars.leveltracker.skilltree_schematics.xPos := (Blank(xPos) ? vars.monitor.x + vars.client.xc : vars.general.xMouse) - vars.leveltracker.skilltree_schematics.classOrigin.1 , vars.leveltracker.skilltree_schematics.yPos := (Blank(xPos) ? vars.monitor.y + vars.client.yc : vars.general.yMouse) - vars.leveltracker.skilltree_schematics.classOrigin.2
	xPos := (mode = "overview") ? vars.monitor.x + (horizontal ? vars.monitor.w//2 - mWidth//2 : 0) : vars.leveltracker.skilltree_schematics.xPos
	yPos := (mode = "overview") ? vars.monitor.y + vars.monitor.h//(divisor := horizontal ? 1 : 2) - mHeight//divisor : vars.leveltracker.skilltree_schematics.yPos
	UpdateLayeredWindow(hwnd_skilltree_schematics, hdcBitmap, xPos, yPos, mWidth, mHeight)
	SelectObject(hdcBitmap, obmBitmap), DeleteObject(hbmBitmap), DeleteDC(hdcBitmap), Gdip_DeleteGraphics(gBitmap)

	toggle := !toggle, v_GUI_name := "skilltree_schematics_info" toggle, label := "tree " active "/" tree_count
	hwnd_skilltree_schematics_info := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000  +Ownerskilltree_schematics")
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Font(v_GUI_name, "s" (fSize := settings.leveltracker.fSize + 4) " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI_name, 0, 0)

	LLK_PanelDimensions(V1Array(label ": " tree_title), fSize, &wPanel, &hPanel)
	hwnd_old := vars.hwnd.skilltree_schematics.info, vars.hwnd.skilltree_schematics := V1Map("main", hwnd_skilltree_schematics, "info", hwnd_skilltree_schematics_info)
	LLKGui.Add(v_GUI_name, "Text", "Section x" vars.client.w/2 - wPanel/2 " Border Center BackgroundTrans", " " label ": " tree_title " ")
	LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack", 0)

	LLKGui.Add(v_GUI_name, "Pic", "Section xs y+-1 x" vars.client.w/2 - settings.leveltracker.fHeight*3 " h" settings.leveltracker.fHeight - 2 " w-1 Border BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack ", 0)
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 h" settings.leveltracker.fHeight " w" settings.leveltracker.fHeight " Border BackgroundTrans gLeveltracker_PobSkilltree ")
	hwnd01 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack  c" color1, 100)
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 h" settings.leveltracker.fHeight " w" settings.leveltracker.fHeight " Border BackgroundTrans gLeveltracker_PobSkilltree ")
	hwnd21 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack  c" color2, 100)
	hwnd3 := LLKGui.Add(v_GUI_name, "Slider", "ys x+-1 hp w" settings.leveltracker.fHeight*3 " Center NoTicks Range50-255 Line5 ToolTip BackgroundBlack gLeveltracker_PobSkilltree ", settings.leveltracker.pobtree_opacity)
	vars.hwnd.skilltree_schematics.color_1 := hwnd, vars.hwnd.skilltree_schematics.color_1bar := vars.hwnd.help_tooltips["leveltrackerschematics_color spec"] := hwnd01
	vars.hwnd.skilltree_schematics.color_2 := hwnd2, vars.hwnd.skilltree_schematics.color_2bar := vars.hwnd.help_tooltips["leveltrackerschematics_color unspec"] := hwnd21
	vars.hwnd.help_tooltips["leveltrackerschematics_how-to"] := hwnd1, vars.hwnd.skilltree_schematics.opacity := vars.hwnd.help_tooltips["leveltrackerschematics_opacity"] := hwnd3

	LLKGui.Show(v_GUI_name, "NA x" vars.client.x " y" vars.client.y)
	LLK_Overlay(hwnd_skilltree_schematics_info, "show",, v_GUI_name), LLK_Overlay(hwnd_skilltree_schematics, "show",, "skilltree_schematics"), LLK_Overlay(hwnd_old, "destroy")

	If ascendancy || (mode = "overview")
	{
		If ascendancy && (ascendancy_points.Count() < 2)
			LLK_ToolTip(Lang_Trans("lvltracker_treeascendancy"), 1,,,, "Red")
		ErrorLevel := !KeyWait(A_ThisHotkey)
		wait := 0
		If (mode = "overview")
		{
			For kPens, vPen in pen
				Gdip_DeletePen(vPen)
			pen := ""
		}
		Leveltracker_PobSkilltree()
		Return
	}
	If mode && V1InStr("reset, prev, next", mode)
		ErrorLevel := !KeyWait(A_ThisHotkey)
	wait := 0, vars.leveltracker.skilltree_schematics.GUI := 1
	Return
}

Leveltracker_PobSkilltreeMove()
{
	global vars, settings

	xPos := yPos := ""
	MouseGetPos(&xPos, &yPos)
	LLKGui.Show("skilltree_schematics", "NA x" (vars.leveltracker.skilltree_schematics.xPos := xPos - vars.leveltracker.skilltree_schematics.offsets.1) . " y" (vars.leveltracker.skilltree_schematics.yPos := yPos - vars.leveltracker.skilltree_schematics.offsets.2))
}

Leveltracker_Progress(mode := 0) ;advances the guide and redraws the overlay
{
	global vars, settings, db
	static in_progress := "", toggle := 0, prev_settings := "", wExp := ""

	profile := check := width := height := hwnd_old := v_exp := gear_rdy := wExtra := ""
	h := hExp := wExp2 := time := hwnd := act := exp_info := color := ""
	target_lvl := iArea := recommendation := wControls := hControls := xPos := yPos := cControls2 := ""
	If in_progress
		Return

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	import := vars.leveltracker.guide.import, in_progress := 1, vars.leveltracker.last := A_TickCount*100 ;dummy-value to prevent Loop_main() from prematurely fading the overlay
	guide := vars.leveltracker.guide, areas := db.leveltracker.areas, areaIDs := db.leveltracker.areaIDs, timer := vars.leveltracker.timer ;short-cut variables
	vars.leveltracker.fade := mode ? 0 : vars.leveltracker.fade, vars.leveltracker.toggle := mode ? 1 : vars.leveltracker.toggle
	profile := settings.leveltracker.profile, leaguestart := settings.leveltracker["guide" profile].info.leaguestart, fHeight := settings.leveltracker.fHeight, fWidth := settings.leveltracker.fWidth
	cButtons := settings.general.cButtons

	If !vars.log.act || (vars.log.act = "c")
		vars.log.act := LLK_HasVal(areas, vars.log.areaID,,,, 1), vars.log.act := (vars.poe_version && !vars.log.act && V1RegExMatch(vars.log.areaID, "i)^g\d_") ? V1SubStr(vars.log.areaID, 2, 1) : vars.log.act)

	While !Leveltracker("condition", guide.progress + 1)
		guide.progress += 1

	guide.group1 := import[guide.progress + 1].Clone()
	If guide.group1.condition
		guide.group1 := guide.group1.lines.Clone()

	For index, val in guide.group1
		If (check := V1InStr(val, " `;"))
			guide.group1[index] := V1SubStr(val, 1, check - 1)

	guide.target_area := ""
	For index, val in guide.group1
		If leaguestart && V1InStr(val, Lang_Trans("lvltracker_format_twink")) || !leaguestart && V1InStr(val, Lang_Trans("lvltracker_format_league"))
			Continue
		Else If V1InStr(val, "areaid") && !V1InStr(val, "(hint)_")
			Loop Parse val, A_Space
				If V1InStr(A_LoopField, "areaid")
					guide.target_area := V1StrReplace(A_LoopField, "areaid")

	If vars.leveltracker.fast ;skip redrawing the GUIs during fast-forwarding
	{
		in_progress := 0
		Return
	}

	toggle := !toggle, GUI_name_main := "leveltracker_main" toggle
	Leveltracker_PageDraw(GUI_name_main, 0, &width, &height, &hwnd_old)

	While Mod(width, 2)
		width += 1
	v_exp := Leveltracker_Experience("", 1, "act-tracker"), v_exp := (V1InStr(v_exp, "100%") && V1InStr(v_exp, "|") ? V1StrReplace(v_exp, "100%") : v_exp), gear_rdy := (settings.leveltracker.geartracker && vars.leveltracker.gear_ready)

	If (prev_settings != settings.leveltracker.fSize "|" v_exp "|" gear_rdy "|" (vars.poe_version && settings.leveltracker.recommend) "|" settings.leveltracker.timer)
	{
		LLK_PanelDimensions(V1Array((gear_rdy ? Lang_Trans("lvltracker_gearready") : (vars.poe_version && settings.leveltracker.recommend ? "99 | 99 | 99.5" : "")), (Blank(v_exp) ? "1" : v_exp)), settings.leveltracker.fSize - 2, &wExtra, &h)
		LLK_PanelDimensions(V1Array((settings.leveltracker.timer ? "99:59:59" : "1")), settings.leveltracker.fSize, &wExp, &hExp), wExp := Max(wExp - 2, wExtra - 2)
		While Mod(wExp, 2)
			wExp += 1
		prev_settings := settings.leveltracker.fSize "|" v_exp "|" gear_rdy "|" (vars.poe_version && settings.leveltracker.recommend) "|" settings.leveltracker.timer
	}

	wButtons := V1Round(settings.leveltracker.fWidth*2)
	While Mod(wButtons, 2)
		wButtons += 1

	GUI_back := "leveltracker_controls1" toggle
	If settings.leveltracker.slop && (width - settings.leveltracker.fWidth <= 3*wButtons + 2*wExp - 4)
	{
		width := 3*wButtons + 2*wExp - 4 + 2*V1Round(1.5*settings.leveltracker.radius), wExp2 := wExp
		While Mod(width, 2)
			width += 1
	}
	Else If !settings.leveltracker.slop && LLK_IsBetween(3*wButtons + 2*wExp - 4, 0.9*width, width)
		wExp2 := (width - 3*wButtons + 4)/2
	Else wExp2 := wExp

	width := Max(width, 3*wButtons + 2*wExp2 - 4), offset := width - (3*wButtons + 2*wExp2 - 4)

	If (time := settings.leveltracker.timer)
	{
		hwnd := LLKGui.Add(GUI_name_main, "Text", "Section xs x" (offset > 0 ? offset//2 : 0) " h" fHeight " BackgroundTrans  Center w" wExp2 . (timer.current_act = 11 ? " cLime" : (timer.pause = -1) ? " cGray" : ""), FormatSeconds(timer.total_time + (timer.current_act = 11 ? 0 : timer.current_split), 0))
		vars.hwnd.leveltracker.timer_total := hwnd, act := (timer.current_act = 11 ? (vars.poe_version ? 6 : 10) : timer.current_act), act := vars.leveltracker.acts[act]
		hwnd := LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans  Center w" wButtons * 3 - 2, act)
		vars.hwnd.leveltracker.timer_button := hwnd
		hwnd := LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans  Center w" wExp2 . (timer.current_act = 11 ? " cLime" : (timer.pause = -1) ? " cGray" : ""), FormatSeconds(timer.current_split, 0))
		vars.hwnd.leveltracker.timer_act := hwnd
	}

	If vars.log.level
	{
		exp_info := Leveltracker_Experience("", 1, "act-tracker")
		color := " c" (!V1InStr(exp_info, "100%") ? (V1InStr(exp_info, "+") && IsNumber(target_lvl := db.leveltracker.arealvls[vars.leveltracker.guide.target_area]) && target_lvl > vars.log.arealevel ? "Fuchsia" : "FF8000") : "Lime")
	}

	If vars.poe_version && settings.leveltracker.recommend
		iArea := LLK_HasVal(db.leveltracker.areas[vars.log.act], vars.log.areaID,,,, 1), recommendation := db.leveltracker.areas[vars.log.act][iArea].recommendation

	LLKGui.Font(GUI_name_main, "s" settings.leveltracker.fSize - 2)
	hwnd_leftpanel := LLKGui.Add(GUI_name_main, "Text", "Section xs w" wExp2 . (time ? " y+-1" : (offset > 0 ? " x" offset//2 : "") " y+-2") " h" fHeight " 0x200 BackgroundTrans  Center" (recommendation ? "" : " cLime"), (recommendation ? V1StrReplace(recommendation, "|", "| " vars.log.level " |") : (gear_rdy ? Lang_Trans("lvltracker_gearready") : "")))
	LLKGui.Font(GUI_name_main, "s" settings.leveltracker.fSize)
	LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans Center w" wButtons, "<")
	LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans Center w" wButtons, "?")
	LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans Center w" wButtons, ">")
	LLKGui.Font(GUI_name_main, "s" settings.leveltracker.fSize - 2)
	hwnd := LLKGui.Add(GUI_name_main, "Text", "ys x+-1 hp BackgroundTrans  Center w" wExp2 " h" fHeight " 0x200" . color, V1StrReplace(exp_info, (exp_info = "100%" ? "" : "100%")))
	LLKGui.Font(GUI_name_main, "s" settings.leveltracker.fSize)
	vars.hwnd.leveltracker.experience := hwnd

	LLKGui.Show(GUI_name_main, "NA x10000 y10000 AutoSize")
	LLKGui.Show(GUI_name_main, "NA w" width)

	leveltracker_back := LLKGui.New(GUI_back, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 " (vars.leveltracker.hover ? "" : " +E0x20"))
	LLKGui.Color(GUI_back, "Black")
	LLKGui.Margin(GUI_back, 0, 0)
	EUI_Status(WinSetTransColor, "Purple" (settings.leveltracker.trans = 5 ? "" : " " 100 + settings.leveltracker.trans * 31))
	LLKGui.Font(GUI_back, "s" settings.leveltracker.fSize " cWhite", vars.system.font)
	vars.hwnd.leveltracker.controls := leveltracker_back, slop := settings.leveltracker.slop

	LLKGui.Add(GUI_back, "Text", "Section x0 y0 w" width " h" height " BackgroundTrans")
	If time
	{
		Gui_Label(GUI_back, "Section xs" (offset > 0 ? " x" offset//2 : "") " w" wExp2,,, "hwnd.leveltracker.dummy01", V1Array(slop, 0, 0, 0, "override"),,, 0)
		Gui_Label(GUI_back, "ys x+-1 w" 3*wButtons - 2,,, "hwnd.leveltracker.reset", V1Array(0, 0, 0, 0, "override"),,, 0)
		Gui_Label(GUI_back, "ys x+-1 w" wExp2,,, "hwnd.leveltracker.dummy02", V1Array(0, slop, 0, 0, "override"),,, 0)
	}
	hwnd0 := LLKGui.Add(GUI_back, "Progress", "xs x" wExp2 - 2 - fWidth/2 + (offset > 0 ? offset//2 : 0) . (time ? " y+1" : "") " BackgroundWhite  w" fWidth/2 " h" fWidth/2, 0)
	vars.hwnd.leveltracker.drag := hwnd0
	Gui_Label(GUI_back, "Section xs" (offset > 0 ? " x" offset//2 : "") " yp-2 w" wExp2,,, "hwnd.leveltracker." (gear_rdy ? "gear_ready" : "dummy1"), V1Array((!time && slop), 0, 0, 0, "override"),,, 0)
	Gui_Label(GUI_back, "ys x+-1 w" wButtons,,, "hwnd.leveltracker.-", V1Array(0, 0, 0, 0, "override"),,, 0)
	Gui_Label(GUI_back, "ys x+-1 wp",,, "hwnd.leveltracker.?", V1Array(0, 0, 0, 0, "override"),,, 0)
	Gui_Label(GUI_back, "ys x+-1 wp",,, "hwnd.leveltracker.+", V1Array(0, 0, 0, 0, "override"),,, 0)
	Gui_Label(GUI_back, "ys x+-1 w" wExp2,,, "hwnd.leveltracker.dummy2", V1Array(0, (!time && slop), 0, 0, "override"),,, 0)

	LLKGui.Show(GUI_back, "NA x10000 y10000")
	LLKGui.Add(GUI_back, "Pic", "x0 y0 BackgroundTrans", "HBitmap:" Gui_BackgroundPanel(leveltracker_back, V1Array(slop, slop, slop, slop, "override"), V1Round(1.5*settings.leveltracker.radius)))
	EUI_Status(WinRedraw, "ahk_id " leveltracker_back)
	EUI_Position(WinGetPos, , , &wControls, &hControls, "ahk_id " vars.hwnd.leveltracker.controls)

	xPos := Blank(settings.leveltracker.xCoord) ? vars.client.xc - width/2 : settings.leveltracker.xCoord, xPos := (xPos >= vars.monitor.w / 2) ? xPos - width + 1 : xPos
	xPos := (xPos >= vars.monitor.w) ? vars.monitor.w - width - 2 : xPos
	yPos := Blank(settings.leveltracker.yCoord) ? vars.client.y - vars.monitor.y + vars.client.h : settings.leveltracker.yCoord, yPos := (yPos >= vars.monitor.h / 2) ? yPos - hControls : yPos
	yPos := (yPos >= vars.monitor.h) ? vars.monitor.h - height + 1 : yPos

	LLKGui.Configure(GUI_name_main ": +Owner" leveltracker_back)
	LLKGui.Show(GUI_name_main, (vars.leveltracker.fade ? "Hide" : "NA") " x" vars.monitor.x + xPos " y" vars.monitor.y + yPos)
	LLKGui.Show(GUI_back, (vars.leveltracker.fade ? "Hide" : "NA") " AutoSize x" vars.monitor.x + xPos " y" vars.monitor.y + yPos)

	cControls := LLK_WinGetPos(time ? vars.hwnd.leveltracker.timer_total : hwnd_leftpanel), cControls2 := LLK_WinGetPos(vars.hwnd.leveltracker.experience)
	vars.leveltracker.coords := V1Map("x1", xPos, "x2", xPos + width, "y1", yPos, "y2", yPos + hControls - 1, "w", width, "h", hControls, "xControls1", cControls.x, "xControls2", cControls2.xMax, "yControls1", cControls.y, "yControls2", cControls2.yMax)
	LLK_Overlay(vars.hwnd.leveltracker.main, vars.leveltracker.fade ? "hide" : "show",, GUI_name_main)
	LLK_Overlay(hwnd_old.1, "destroy")

	LLK_Overlay(vars.hwnd.leveltracker.controls, vars.leveltracker.fade ? "hide" : "show",, GUI_back)
	LLK_Overlay(hwnd_old.2, "destroy")
	vars.leveltracker.last := A_TickCount, vars.leveltracker.wait := 0, in_progress := 0
}

Leveltracker_ProgressReset(profile := "")
{
	global vars, settings

	custom := ""
	ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
	If !(custom := settings.leveltracker["guide" profile].info.custom) ;if the guide is not custom, reload the default guide in case it has been updated since last used
		Leveltracker_GuideEditor("default#" profile)

	If (settings.leveltracker.profile = profile)
	{
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
	}
	ErrorLevel := !KeyWait("LButton")
}

Leveltracker_ScreencapPaste(index)
{
	global vars, settings

	check := ErrorLevel := pBitmap := ""
	active := vars.leveltracker.screencap_active
	If V1InStr(A_Clipboard, ":\")
	{
		check := 0
		Loop Parse A_Clipboard, "`n", "`r"
			check += V1InStr(".jpg.png.bmp", V1SubStr(A_LoopField, -3)) ? 0 : 1
		If !check
		{
			LLK_ToolTip(Lang_Trans("lvltracker_multipaste"), 2,,,, "red")
			Return
		}
		If V1InStr(A_Clipboard, ":\",,, 2)
		{
			If V1InStr(index, "-")
			{
				LLK_ToolTip(Lang_Trans("lvltracker_multipaste", 2), 2,,,, "red")
				Return
			}
			If !Gui_MsgBox("multi-paste warning",, Lang_Trans("lvltracker_multipaste", 3, V1Array(LLK_InStrCount(A_Clipboard, ":"), index)),, V1Array("yes", "no"))
				Return
		}
		Loop Parse A_Clipboard, "`n", "`r"
			ErrorLevel := EUI_Status(FileCopy, A_LoopField, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (index + A_Index - 1 < 10 ? "0" : "") index + A_Index - 1 "].*", 1)
	}
	Else
	{
		pBitmap := Gdip_CreateBitmapFromClipboard()
		If (pBitmap < 0)
		{
			LLK_ToolTip(Lang_Trans("global_imageinvalid"), 1.5,,,, "red")
			Return
		}
		Gdip_SaveBitmapToFile(pBitmap, "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" . (V1InStr(index, "-") ? "lab" : "") V1StrReplace(index, "-") "].png", 100)
		Gdip_DisposeImage(pBitmap)
	}
	Return 1
}

Leveltracker_Skilltree(index := 0)
{
	global vars, settings
	static toggle := 0

	GUI_name_skilltree := v_leveltracker_skilltree := hwnd_old := hwnd_old1 := count := img := caption := hwnd := ""
	x := y := w := h := GUI_name_labs := leveltracker_skilltree_labs := parse := ErrorLevel := ""
	skilltree := vars.leveltracker.skilltree ;short-cut variable
	If !IsNumber(skilltree.active) || !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" skilltree.active "]*")
		skilltree.active := "00"
	index := index ? index : skilltree.active, skilltree.files := V1Array(), skilltree.files_lab := V1Array()

	Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[*]*"
	{
		If (V1SubStr(A_LoopFileName, 1, 4) = "[lab")
			skilltree.files_lab.Push(V1SubStr(A_LoopFileName, 1, 5))
		Else If (V1SubStr(A_LoopFileName, 1, 1) = "[" && V1SubStr(A_LoopFileName, 4, 1) = "]" && IsNumber(V1SubStr(A_LoopFileName, 2, 2)))
			skilltree.files.Push(V1SubStr(A_LoopFileName, 1, 4))
		If !V1InStr("jpg,bmp,png", A_LoopFileExt) || (A_LoopFileExt = "")
			continue
	}

	If skilltree.files.Count() || skilltree.files_lab.Count()
	{
		toggle := !toggle, GUI_name_skilltree := "leveltracker_skilltree" toggle
		v_leveltracker_skilltree := LLKGui.New(GUI_name_skilltree, "-DPIScale +E0x20 -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
		LLKGui.Margin(GUI_name_skilltree, 0, 0)
		LLKGui.Color(GUI_name_skilltree, "Black")
		LLKGui.Font(GUI_name_skilltree, "s" settings.general.fSize " cWhite", vars.system.font)
		hwnd_old := vars.hwnd.leveltracker_skilltree.main, hwnd_old1 := vars.hwnd.leveltracker_skilltree.labs
		vars.hwnd.leveltracker_skilltree := V1Map("main", v_leveltracker_skilltree), count := 0

		Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[*]*"
		{
			If V1InStr(A_LoopFileName, "[lab") && !V1InStr(index, "lab")
				Continue
			count += 1
			If (index = "00" || V1SubStr(A_LoopFileName, 2, StrLen(index)) = index) && V1InStr("jpg,png,bmp", A_LoopFileExt) && (!V1InStr(A_LoopFileName, "[lab") || V1InStr(index, "lab"))
			{
				img := A_LoopFilePath, caption := V1StrReplace(A_LoopFileName, "." A_LoopFileExt), caption := V1SubStr(caption, V1InStr(caption, "]") + (V1InStr(caption, "] ") ? 2 : 1))
				caption := V1StrReplace(caption, "&", "&&")
				skilltree.active := V1SubStr(A_LoopFileName, 2, (V1SubStr(A_LoopFileName, 1, 4) = "[lab") ? 4 : 2)
				Break
			}
		}

		If img
			hwnd := LLKGui.Add(GUI_name_skilltree, "Picture", "Border Section ", img)
		Else hwnd := LLKGui.Add(GUI_name_skilltree, "Text", "Section Center Border  w" vars.monitor.h/4 " h" vars.monitor.h/4, "couldn't find skill tree image-files")
		LLKGui.Add(GUI_name_skilltree, "Text", "xs Section y+-1 wp Border BackgroundTrans Center" . (!caption ? " h" settings.general.fHeight//2 : ""), caption)
		LLKGui.Add(GUI_name_skilltree, "Progress", "xp yp wp hp Disabled Border BackgroundBlack c404040 Center range0-" skilltree.files.Count(), count)
		LLKGui.Show(GUI_name_skilltree, "NA x10000 y10000")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_skilltree.main)
		LLKGui.Show(GUI_name_skilltree, "NA x" vars.client.x " y" vars.monitor.y + vars.client.yc - h//2)
		skilltree.x := x, skilltree.y := y, skilltree.w := w, skilltree.h := h
		LLK_Overlay(v_leveltracker_skilltree, "show",, GUI_name_skilltree), LLK_Overlay(hwnd_old, "destroy")

		If Blank(A_Gui) && skilltree.files_lab.Count()
		{
			GUI_name_labs := "leveltracker_skilltree_labs" toggle
			leveltracker_skilltree_labs := LLKGui.New(GUI_name_labs, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
			LLKGui.Margin(GUI_name_labs, 0, 0)
			LLKGui.Color(GUI_name_labs, "Black")
			vars.hwnd.leveltracker_skilltree.labs := leveltracker_skilltree_labs
			Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab*]*"
			{
				parse := V1SubStr(A_LoopFileName, V1InStr(A_LoopFileName, "[lab") + 4, 1)
				hwnd := LLKGui.Add(GUI_name_labs, "Picture", (A_Index = 1 ? "Section" : "xs") " BackgroundTrans w" vars.monitor.h//25 " h-1 ", "img\GUI\lab" parse ".png")
				vars.hwnd.leveltracker_skilltree["lab" parse] := hwnd
			}
			If skilltree.files_lab.Count()
			{
				;Gui, %GUI_name_labs%: Show, % "NA x"vars.client.x + vars.client.w//2 - (skilltree.files_lab.Count()* vars.monitor.h//25)//2 " y"vars.client.y + vars.client.h - vars.monitor.h//25 - vars.client.h*0.0215
				LLKGui.Show(GUI_name_labs, "NA x10000 y10000")
				EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_skilltree.labs)
				LLKGui.Show(GUI_name_labs, "NA x" vars.client.x + skilltree.w + vars.client.w//250 " y" vars.monitor.y + vars.client.yc - h//2)
				LLK_Overlay(leveltracker_skilltree_labs, "show",, GUI_name_labs), LLK_Overlay(hwnd_old1, "destroy")
			}
		}
		If Blank(A_Gui) && !Leveltracker_SkilltreeHover()
			Return
		If !Blank(A_Gui)
			ErrorLevel := !KeyWait("LButton")
		Omni_Release()
		LLK_Overlay(v_leveltracker_skilltree, "destroy"), LLK_Overlay(leveltracker_skilltree_labs, "destroy"), vars.hwnd.leveltracker_skilltree.main := ""
	}
	Else LLK_ToolTip(Lang_Trans("lvltracker_noimages"), 1.5,,,, "red")
	vars.hwnd.Delete("leveltracker_skilltree")
}

Leveltracker_SkilltreeHover()
{
	global vars, settings

	check := x := y := w := h := HWNDcheck := lab_active := ""
	skilltree := vars.leveltracker.skilltree
	ErrorLevel := !KeyWait("RButton")
	While GetKeyState(vars.omnikey.hotkey, "P")
	{
		If !Blank(vars.leveltracker.skilltree.active1) && ((check := vars.leveltracker.skilltree.active1) != vars.leveltracker.skilltree.active)
		{
			check := (check < 10 ? "0" : "") . check
			If !FileExist("img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[" check "]*")
			{
				EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_skilltree.main)
				LLK_ToolTip(Lang_Trans("lvltracker_endreached"),, x, y,, "yellow")
				check := vars.leveltracker.skilltree.active1 := ""
				Continue
			}
			Else Break
		}
		Else check := ""

		If WinExist("ahk_id " vars.hwnd.leveltracker_skilltree.labs) && WinExist("ahk_id " vars.hwnd.leveltracker_skilltree.lab) && (vars.general.wMouse != Gui_Dummy(vars.hwnd.leveltracker_skilltree.labs))
			LLK_Overlay(vars.hwnd.leveltracker_skilltree.lab, "destroy")
		HWNDcheck := LLK_HasVal(vars.hwnd.leveltracker_skilltree, vars.general.cMouse)
		If HWNDcheck && (!WinExist("ahk_id " vars.hwnd.leveltracker_skilltree.lab) || lab_active != HWNDcheck)
		{
			Leveltracker_SkilltreeLab(HWNDcheck)
			lab_active := HWNDcheck
		}
		Sleep(250)
	}
	LLK_Overlay(vars.hwnd.leveltracker_skilltree.lab, "destroy"), vars.leveltracker.skilltree.active1 := ""
	If !Blank(check)
	{
		ErrorLevel := EUI_Status(IniWrite, (skilltree.active := check), "ini" vars.poe_version "\leveling tracker.ini", "settings", "last skilltree-image" settings.leveltracker.profile)
		SetTimer(Leveltracker_Skilltree, -100)
		Return 0
	}
	Return 1
}

Leveltracker_SkilltreeLab(v_file)
{
	global vars, settings
	static toggle := 0

	image := caption := x := y := w := h := ""
	skilltree := vars.leveltracker.skilltree, toggle := !toggle, v_GUI_name := "leveltracker_skilltree_lab" toggle
	leveltracker_skilltree_lab := LLKGui.New(v_GUI_name, "-DPIScale +E0x20 -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.leveltracker_skilltree.lab, vars.hwnd.leveltracker_skilltree.lab := leveltracker_skilltree_lab

	Loop Files "img\GUI\skill-tree" settings.leveltracker.profile (vars.poe_version ? "\PoE 2" : "") "\[lab*]*"
		If (V1SubStr(A_LoopFileName, 2, 4) = v_file)
			image := A_LoopFilePath, caption := V1SubStr(V1StrReplace(A_LoopFileName, "." A_LoopFileExt), V1InStr(A_LoopFileName, "]") + 1), caption := V1StrReplace(V1StrReplace(caption, " ",,, 1), "&", "&&")
	LLKGui.Add(v_GUI_name, "Picture", "Section BackgroundTrans Border", image)
	LLKGui.Add(v_GUI_name, "Text", "xs y+-1 wp Center BackgroundTrans Border" . (!caption ? " h" settings.general.fHeight/2 : ""), caption)
	LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp BackgroundBlack c404040 Border", 0)
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.leveltracker_skilltree.lab)
	LLKGui.Show(v_GUI_name, "NA x" vars.client.x + skilltree.w + 2*vars.client.w//250 + vars.monitor.h//25 " y" vars.monitor.y + vars.client.yc - h//2)
	LLK_Overlay(leveltracker_skilltree_lab, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Leveltracker_Strings()
{
	global vars, settings, db
	__dynamic := V1Map()
	strings_gems := attr := v_type := gem_regex := ""
	strings := V1Array(), v_string := ""
	For key, val in vars.leveltracker.guide.itemList
	{
		If (StrLen(v_string "|" V1StrReplace(val, " ", "\s")) > 246)
			strings.Push(v_string), v_string := V1StrReplace(val, " ", "\s")
		Else v_string .= (Blank(v_string) ? "" : "|") V1StrReplace(val, " ", "\s")
	}
	If !Blank(v_string)
		strings.Push(v_string)

	Loop Parse "str,str_supp,dex,dex_supp,int,int_supp,none", "`,"
		__dynamic["strings_" A_LoopField] := V1Array(), strings_gems := V1Array()

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	strings_all := V1Array(V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()), V1Array(V1Map(), V1Map()))
	For key, val in vars.leveltracker.guide.gemList
	{
		attr := db.leveltracker.gems[val].attribute, attr := (!attr ? 4 : attr), v_type := (V1InStr(val, " support") ? 2 : 1)
		strings_all[attr][v_type][val] := 1
	}

	vars.leveltracker.string := V1Array()
	For key, val in strings
		vars.leveltracker.string.Push("^(" val ")$")

	regex := ""
	For iAttr, vAttr in strings_all
		For iType, vType in vAttr
			For gem in vType
			{
				gem_regex := V1StrReplace(V1StrReplace(gem, " support", ".*t"), " ", ".")
				If (StrLen(regex "|" gem_regex) > 246)
					vars.leveltracker.string.Push("^(" regex ")$"), regex := ""
				regex .= (!regex ? "" : "|") . gem_regex
			}

	If regex
		vars.leveltracker.string.Push("^(" regex ")$")
}

Leveltracker_Timer(mode := "")
{
	global vars, settings, db

	v_error := yTooltip := ErrorLevel := date := time := new_run := act := ""
	timer := vars.leveltracker.timer
	If mode && V1InStr("pause,reset", mode)
	{
		If (mode = "pause") && (timer.current_act = 11)
			v_error := V1Array(Lang_Trans("lvltracker_timererror", 1), 1.5, "yellow")
		Else If (mode = "reset") && !V1RegExMatch(vars.log.areaID, "i)^(1_1_1|1_1_town|g1_1|g1_town)$")
			v_error := V1Array(Lang_Trans("lvltracker_timererror", 2), 2, "red")
		Else If (mode = "reset") && !timer.pause
			v_error := V1Array(Lang_Trans("lvltracker_timererror", 3), 1, "red")

		yTooltip := vars.leveltracker.coords.y1 - settings.general.fHeight + 1, yTooltip := (yTooltip < vars.monitor.y) ? vars.leveltracker.coords.y2 - 1 : yTooltip
		If v_error
		{
			LLK_ToolTip(v_error.1, v_error.2, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, v_error.3,,,, 1)
			EUI_Status(WinActivate, "ahk_group poe_window")
			Return
		}

		If (mode = "reset")
		{
			If LLK_Progress(vars.hwnd.leveltracker.reset_bar, "RButton")
			{
				Leveltracker_ProgressReset(settings.leveltracker.profile)
				ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "name")
				ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
				Loop vars.poe_version ? 6 : 10
					ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "act " A_Index)
				vars.leveltracker.Delete("timer")
				Init_leveltracker(), Leveltracker_Progress(1)
				Return
			}
			Else Return
		}
		Else If (mode = "pause") && (timer.current_act != 11)
		{
			If !V1InStr(timer.name, ",") && V1RegExMatch(vars.log.areaID, "i)^(1_1_1|1_1_town|g1_1|g1_town)$")
			{
				date := EUI_Value(FormatTime, , "ShortDate")
				time := EUI_Value(FormatTime, , "Time")
				timer.name := date ", " time
				ErrorLevel := EUI_Status(IniWrite, "`"" timer.name "`"", "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "name")
				new_run := 1
			}
			LLK_ToolTip(new_run ? Lang_Trans("lvltracker_timermessage", 1) : (timer.pause != 0) ? Lang_Trans("lvltracker_timermessage", 2) : Lang_Trans("lvltracker_timermessage", 3),, vars.leveltracker.coords.x1 + vars.leveltracker.coords.w / 2, yTooltip,, "lime",,,, 1)
			timer.pause := !timer.pause ? -1 : 0 ;-1 specifies a manual pause by the user (as opposed to automatic pause after logging in or -- if set up this way -- entering a hideout)
			LLKGui.Control("+c" (timer.pause ? "Gray" : "White"), vars.hwnd.leveltracker.timer_total)
			LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_total)
			LLKGui.Control("+c" (timer.pause ? "Gray" : "White"), vars.hwnd.leveltracker.timer_act)
			LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_act)
		}
		Return
	}

	If !settings.leveltracker.timer || (A_TimeIdle >= 10000)
		Return

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	If vars.hwnd.leveltracker.main && (timer.pause = 1) && (LLK_HasVal(db.leveltracker.areas, vars.log.areaID,,,, 1) || V1InStr(vars.log.areaID, "labyrinth")) && (timer.current_act != 11) ;resume the timer after leaving a hideout (if it wasn't paused manually by the user)
		timer.pause := 0

	If vars.hwnd.leveltracker.main && (timer.pause = 0) ;advance the timer
	{
		timer.current_split += (timer.current_act = 11) ? 0 : 1, timer.pause := (timer.current_act = 11) ? 1 : 0
		If vars.log.act && (timer.current_act + 1 = vars.log.act) ;player enters the next act: save previous act's time, add it to total time, then reset it
		{
			ErrorLevel := EUI_Status(IniWrite, timer.current_split, "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "act " timer.current_act)
			If !V1InStr(timer.name, ",") && (timer.current_act = 1)
			{
				date := EUI_Value(FormatTime, , "ShortDate")
				time := EUI_Value(FormatTime, , "Time")
				ErrorLevel := EUI_Status(IniWrite, "`"" (timer.name := date ", " time) "`"", "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "name")
				timer.late_start := 1
			}
			If V1InStr(timer.name, ",")
				Leveltracker_TimerCSV()
			timer.total_time += timer.current_split, timer.current_act += 1, timer.current_act := (vars.poe_version && timer.current_act = 7) ? 11 : timer.current_act
			timer.current_split := (timer.current_act = 11) ? timer.current_split : 0
			act := (timer.current_act = 11 ? (vars.poe_version ? 6 : 10) : timer.current_act), act := vars.leveltracker.acts[act]
			LLKGui.Control("Text", vars.hwnd.leveltracker.timer_button, act)
			ErrorLevel := EUI_Status(IniWrite, timer.current_split, "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
			If (timer.current_act = 11)
				Leveltracker_Progress(1)
		}
		Else If timer.current_split && !Mod(timer.current_split, 60) && (timer.current_split != timer.current_split0) ;save current time every minute as backup for potential crashes
			ErrorLevel := EUI_Status(IniWrite, (timer.current_split0 := timer.current_split), "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
		If !vars.leveltracker.wait ;update the timer every cycle
		{
			LLKGui.Control("Text", vars.hwnd.leveltracker.timer_total, FormatSeconds(timer.total_time + (timer.current_act = 11 ? 0 : timer.current_split), 0))
			LLKGui.Control("Text", vars.hwnd.leveltracker.timer_act, FormatSeconds(timer.current_split, 0))
		}
	}
}

Leveltracker_TimerCSV()
{
	global vars, settings
	static csv := ""

	ErrorLevel := append := ""
	timer := vars.leveltracker.timer
	If !FileExist("exports\campaign runs" (vars.poe_version ? " (PoE 2)" : "") ".csv")
		ErrorLevel := EUI_Status(FileAppend, "`"date, time`",act 1,act 2,act 3,act 4,act 5,act 6" (!vars.poe_version ? ",act 7,act 8,act 9,act 10" : ""), "exports\campaign runs" (vars.poe_version ? " (PoE 2)" : "") ".csv")

	If !csv
		csv := EUI_Value(EUI_ReadFile, "exports\campaign runs" (vars.poe_version ? " (PoE 2)" : "") ".csv")
	If V1InStr(csv, timer.name)
		ErrorLevel := EUI_Status(FileAppend, (append := ",`"" FormatSeconds(timer.current_split) ".00`""), "exports\campaign runs" (vars.poe_version ? " (PoE 2)" : "") ".csv")
	Else ErrorLevel := EUI_Status(FileAppend, (append := "`n`"" timer.name "`",`"" FormatSeconds(timer.current_split) ".00" (timer.late_start ? "*" : "") "`""), "exports\campaign runs" (vars.poe_version ? " (PoE 2)" : "") ".csv")
	csv .= append, vars.leveltracker.timer.late_start := 0
}

Leveltracker_Toggle(mode, toggle := 1)
{
	global vars

	LLK_Overlay(vars.hwnd.leveltracker.main, mode), LLK_Overlay(vars.hwnd.leveltracker.controls, mode)
	If toggle
		vars.leveltracker.toggle := (mode = "show" ? 1 : 0)
}
