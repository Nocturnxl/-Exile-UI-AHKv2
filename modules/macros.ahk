Init_macros()
{
	global vars, settings

	ErrorLevel := check := height := width := ""
	If !FileExist("ini" vars.poe_version "\chat macros.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\chat macros.ini", "settings")

	If !IsObject(settings.macros)
		settings.macros := V1Map()
	ini := IniBatchRead("ini" vars.poe_version "\chat macros.ini")

	settings.macros.sMenu := !Blank(check := ini.settings["menu-widget size"]) ? check : Max(settings.general.fSize, 10)
	LLK_FontDimensions(settings.macros.sMenu, &height, &width), settings.macros.wMenu := width

	settings.macros.hotkey_fasttravel := hotkey_fasttravel := !Blank(check := ini.settings["fasttravel hotkey"]) ? check : ""
	If !Blank(hotkey_fasttravel) && Hotkeys_Convert(hotkey_fasttravel)
	{
		HotIfWinActive("ahk_group poe_ahk_window")
		EUI_Hotkey(Hotkeys_Convert(hotkey_fasttravel), "Macro_FastTravel", "On")
	}

	settings.macros.hotkey_custommacros := hotkey_custommacros := !Blank(check := ini.settings["custommacros hotkey"]) ? check : ""
	If !Blank(hotkey_custommacros) && Hotkeys_Convert(hotkey_custommacros)
	{
		HotIfWinActive("ahk_group poe_ahk_window")
		EUI_Hotkey(Hotkeys_Convert(hotkey_custommacros), "Macro_CustomMacros", "On")
	}

	settings.macros.label_0 := "", settings.macros.enable_0 := !Blank(check := ini.macros["enable 0"]) ? check : 1
	settings.macros.command_0 := !Blank(check := ini.macros["command 0"]) ? (check = "blank" ? "" : check) : "/exit"
	Loop 8
		settings.macros["command_" A_Index] := !Blank(check := ini.macros["command " A_Index]) ? (check = "blank" ? "" : check) : (A_Index = 1 ? "/dnd" : "") , settings.macros["label_" A_Index] := !Blank(check := ini.macros["label " A_Index]) ? (check = "blank" ? "" : check) : (A_Index = 1 ? "dnd" : "") , settings.macros["enable_" A_Index] := !Blank(check := ini.macros["enable " A_Index]) ? check : 1

	If !IsObject(vars.macros)
		vars.macros := V1Map()
	For index, val in (vars.macros.fasttravels := (!vars.poe_version ? V1Array("kingsmarch", "monastery", "menagerie", "heist", "sanctum", "delve", "guild") : V1Array("guild")))
		settings.macros[val] := !Blank(check := ini.settings["enable " val]) ? check : 1
}

Macro_CustomMacros(cHWND := "", mode := "", v_hotkey := 1)
{
	global vars, settings

	selection := added := ""
	ErrorLevel := !KeyWait(settings.macros.hotkey_custommacros, "T0.25")
	longpress := ErrorLevel

	If !IsObject(mode) && !longpress
		mode := (settings.macros.enable_0 ? V1Map("check", 0) : "")
	Else If !IsObject(mode)
	{
		selection := V1Map(5, "settings"), added := 1
		Loop 8
			If !settings.macros["enable_" A_Index] || Blank(settings.macros["label_" A_Index])
				Continue
			Else selection[vars.radial.order[added]] := A_Index, added += 1
		vars.radial.active := "custommacros", Gui_RadialMenu(selection)

		ErrorLevel := !KeyWait(settings.macros.hotkey_custommacros)
		ErrorLevel := !KeyWait(Hotkeys_Convert(settings.macros.hotkey_custommacros))
		Sleep(200)
		Return
	}

	ErrorLevel := !KeyWait("LButton")
	If (mode.check = "settings")
		Settings_menu("macros")
	Else If !Blank(mode.check)
	{
		A_Clipboard := settings.macros["command_" mode.check]
		ErrorLevel := !ClipWait(0.1)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
		If !ErrorLevel && !Blank(A_Clipboard)
			SendInput("{ENTER}^v{ENTER}")
	}
	Sleep(200)
}

Macro_FastTravel(cHWND := "", mode := "", v_hotkey := 1)
{
	global vars, settings

	selection := added := ""
	ErrorLevel := !KeyWait(settings.macros.hotkey_fasttravel, "T0.25")
	longpress := ErrorLevel

	If !IsObject(mode) && !longpress
		mode := V1Map("check", "hideout")
	Else If !IsObject(mode)
	{
		selection := V1Map(5, "settings"), added := 1
		For index, travel in vars.macros.fasttravels
			If !settings.macros[travel]
				Continue
			Else selection[vars.radial.order[added]] := travel, added += 1
		vars.radial.active := "fasttravel", Gui_RadialMenu(selection)

		ErrorLevel := !KeyWait(settings.macros.hotkey_fasttravel)
		ErrorLevel := !KeyWait(Hotkeys_Convert(settings.macros.hotkey_fasttravel))
		Sleep(200)
		Return
	}

	ErrorLevel := !KeyWait("LButton")
	If (mode.check = "settings")
		Settings_menu("macros")
	Else If mode.check
	{
		A_Clipboard := "/" mode.check
		ErrorLevel := !ClipWait(0.1)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
		If !ErrorLevel
			SendInput("{ENTER}^v{ENTER}")
	}
	Sleep(200)
}
