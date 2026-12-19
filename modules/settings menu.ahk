Settings_actdecoder()
{
	global vars, settings
	static fSize := "", wOpacity := ""

	changes := hwnd := hOpacity := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth
	enabled := settings.features.actdecoder

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_actdecoder2", " " Lang_Trans("global_enable") " ", "settings_actdecoder enable", "hwnd.settings.enable", slop,,, cButtons, enabled)

	If enabled && (changes := vars.help.settings["recentchanges act-decoder"].Count())
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges act-decoder",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, !enabled, 0, !enabled),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Act‐Decoder")

	If !enabled
		Return

	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",, V1Array(0, slop, 0, slop),,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"
	ErrorLevel := EUI_Status(FileDelete, "img\GUI\act-decoder\Exile-UI*")
	Loop Files "img\GUI\act-decoder\Exile-UI*", "D"
		ErrorLevel := EUI_Status(DirDelete, A_LoopFilePath, 1)

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_opacity",,, 1), Lang_Trans("global_zoom",,, 1)), fSize, &wOpacity, &hOpacity)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_actdecoder_download"))
	LLKGui.Font(v_GUI, "norm")

	If !vars.actdecoder.file_list.Count() || vars.actdecoder.updater.available
	{
		If FileExist("img\GUI\act-decoder\Exile-UI*")
		{
			LLKGui.Add(v_GUI, "Text", "Section xs cFF8000 BackgroundTrans", Lang_Trans("m_actdecoder_leftover"))
			Gui_Label(v_GUI, "Section xs gSettings_actdecoder2", " " Lang_Trans("global_openfolder") " ", "settings_actdecoder folder", "hwnd.settings.open_folder", slop,,, cButtons)
			Return
		}
		Else If !vars.actdecoder.file_list.Count()
			LLKGui.Add(v_GUI, "Text", "Section xs cFF8000 BackgroundTrans", Lang_Trans("m_actdecoder_download", 2))
		Else Gui_Label(v_GUI, "Section xs cLime", " " Lang_Trans("global_update", 2) " ",,, V1Array(slop, 0, slop, 0))

		If vars.actdecoder.updater.check.requires && (vars.actdecoder.updater.check.requires > vars.actdecoder.tool_version)
			LLKGui.Add(v_GUI, "Text", "Section xs y+0 hp cFF8000 BackgroundTrans", Lang_Trans("m_actdecoder_required"))
		Else Gui_Label(v_GUI, "ys x+0 gSettings_actdecoder2", " " Lang_Trans("global_download") " ",, "hwnd.settings.dload_layouts", V1Array(0, slop, 0, slop),,, cButtons)

		If !vars.actdecoder.file_list.Count()
			Return
	}
	Else If Blank(vars.actdecoder.updater.last) || (LLK_TimeElapsed(vars.actdecoder.updater.last, "seconds") >= 60)
		Gui_Label(v_GUI, "Section xs gSettings_actdecoder2", " " Lang_Trans("global_update", 3) " ",, "hwnd.settings.dload_check", slop,,, cButtons)
	Else
	{
		If (vars.actdecoder.updater.check = "failed")
			LLKGui.Add(v_GUI, "Text", "Section xs h" settings.general.fHeight " cFF8000 BackgroundTrans", Lang_Trans("m_actdecoder_failed"))
		Else If (vars.actdecoder.updater.check.version = vars.actdecoder.version)
			LLKGui.Add(v_GUI, "Text", "Section xs h" settings.general.fHeight " cLime BackgroundTrans", Lang_Trans("m_actdecoder_success"))
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_hotkey", 2,, 1) " ", "settings_actdecoder hotkey", V1Array("hwnd.settings.hotkey_label", "_bar"), V1Array(slop, slop, 0, 0))
	Gui_Label(v_GUI, "Hidden xp yp wp Center cRed gSettings_actdecoder2", Lang_Trans("global_save"),, V1Array("hwnd.settings.hotkey_save", "_bar"), V1Array(slop, slop, 0, 0),, "Push FF0000", cButtons)
	Gui_Label(v_GUI, "xs y+0 wp",, "settings_hotkeys formatting",, V1Array(0, 0, slop, slop),,, "0x01000000")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack Center gSettings_actdecoder2 ", settings.actdecoder.hotkey)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.hotkey := hwnd

	Gui_Label(v_GUI, "Section ys w" wOpacity " Right", Lang_Trans("global_opacity",,, 1) " ", "settings_actdecoder layouts opacity",, V1Array(slop, 0, 0, 0))
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center", settings.actdecoder.trans_zones, "settings_actdecoder layouts opacity|", "hwnd.settings.zonesopac_text",,,, 0)
	Gui_Label(v_GUI, "ys x+0 w" 2*fWidth " Center gSettings_actdecoder2", "–", "settings_actdecoder layouts opacity||", "hwnd.settings.zonesopac_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 2*fWidth " Center gSettings_actdecoder2", "+", "settings_actdecoder layouts opacity|||", "hwnd.settings.zonesopac_plus", V1Array(0, slop, 0, 0),,, cButtons)

	Gui_Label(v_GUI, "Section xs y+0 w" wOpacity " Right", Lang_Trans("global_zoom",,, 1) " ", "settings_actdecoder layouts locked zoom",, V1Array(0, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center", settings.actdecoder.sLayouts1, "settings_actdecoder layouts locked zoom|", "hwnd.settings.zoneszoom_text",,,, 0)
	Gui_Label(v_GUI, "ys x+0 w" 2*fWidth " Center gSettings_actdecoder2", "–", "settings_actdecoder layouts locked zoom||", "hwnd.settings.zoneszoom_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 2*fWidth " Center gSettings_actdecoder2", "+", "settings_actdecoder layouts locked zoom|||", "hwnd.settings.zoneszoom_plus", V1Array(0, 0, 0, slop),,, cButtons)

	If !Blank(settings.actdecoder.xLayouts . settings.actdecoder.yLayouts)
		Gui_Label(v_GUI, "Section xs x" x_anchor, " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0)) , Gui_Label(v_GUI, "ys x+0 gSettings_actdecoder2", " " Lang_Trans("global_reset", 3) " ", "settings_actdecoder position reset", "hwnd.settings.reset_position", V1Array(0, 1, 0, 1),,, cButtons)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_credits") . Lang_Trans("global_colon"))
	LLKGui.Font(v_GUI, "norm")

	If !vars.poe_version
	{
		LLKGui.Add(v_GUI, "Text", "Section xs BackgroundTrans", ">> CyclonDefinitiv's ")
		hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " layout guide ", "settings_website||",, slop,,, cButtons), vars.URLs[hwnd.text] := "https://www.definitivguide.com/"
		LLKGui.Add(v_GUI, "Text", "Section xs BackgroundTrans", ">> lailloken (compilation && editing)")
	}
	Else
	{
		LLKGui.Add(v_GUI, "Text", "Section xs BackgroundTrans", ">> poe 2 campaign codex discord")
		LLKGui.Add(v_GUI, "Text", "Section xs BackgroundTrans", ">> lailloken (compilation && editing)")
	}
}

Settings_actdecoder2(cHWND := "")
{
	global vars, settings
	static wait := ""

	check := ErrorLevel := failed := input := ""
	If wait
		Return
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "reset_position")
		ErrorLevel := !KeyWait("LButton")
	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.actdecoder := !settings.features.actdecoder), "ini" vars.poe_version "\config.ini", "Features", "enable act-decoder")
		HotIf("vars.actdecoder.zones[vars.log.areaID] && WinActive(`"ahk_group poe_ahk_window`")")
		If !settings.features.actdecoder
		{
			vars.actdecoder.layouts_lock := 0, LLK_Overlay(vars.hwnd.actdecoder.main, "destroy"), vars.hwnd.actdecoder.main := ""
			If !Blank(settings.actdecoder.hotkey)
				EUI_Hotkey(Hotkeys_Convert(settings.actdecoder.hotkey), "Actdecoder_Hotkey", "Off")
		}
		Else If !Blank(settings.actdecoder.hotkey)
			EUI_Hotkey(Hotkeys_Convert(settings.actdecoder.hotkey), "Actdecoder_Hotkey", "On")
		Settings_menu("actdecoder")
	}
	Else If (check = "open_folder")
	{
		Run("explore img\GUI\act-decoder\")
		Settings_menuClose()
	}
	Else If (check = "dload_check")
	{
		Actdecoder_UpdateCheck()
		Settings_menu("actdecoder")
	}
	Else If (check = "dload_layouts")
	{
		wait := 1, failed := 0
		LLK_ToolTip(Lang_Trans("global_downloading"), 0,,, "dload_layout", "Lime")
		ErrorLevel := EUI_Status(Download, "https://github.com/Lailloken/Exile-UI/archive/refs/heads/layouts" V1StrReplace(vars.poe_version, " ", "_") ".zip", "img\GUI\act-decoder\Exile-UI-layouts.zip")
		If ErrorLevel || !FileExist("img\GUI\act-decoder\Exile-UI*.zip")
			failed := 1
		LLK_Overlay(vars.hwnd.tooltip_dload_layout, "destroy")
		If !failed
		{
			LLK_ToolTip(Lang_Trans("global_extracting"), 0,,, "dload_layout", "Lime")
			ErrorLevel := EUI_Status(DirCopy, "img\GUI\act-decoder\Exile-UI-layouts.zip", "img\GUI\act-decoder\", 1)
			If ErrorLevel
				failed := 1
			LLK_Overlay(vars.hwnd.tooltip_dload_layout, "destroy")

			If !failed
			{
				LLK_ToolTip(Lang_Trans("global_copying"), 0,,, "dload_layout", "Lime")
				Loop Files "img\GUI\act-decoder\Exile-UI-layouts" V1StrReplace(vars.poe_version, " ", "_") "\*", "DF"
				{
					If V1InStr(A_LoopFilePath, ".json")
						ErrorLevel := EUI_Status(FileMove, A_LoopFilePath, "img\GUI\act-decoder\", 1)
					Else ErrorLevel := EUI_Status(DirMove, A_LoopFilePath, "img\GUI\act-decoder\zones" vars.poe_version, 2)

					If ErrorLevel
					{
						failed := 1
						ErrorLevel := EUI_Status(FileDelete, "img\GUI\act-decoder\*" vars.poe_version ".json")
						ErrorLevel := EUI_Status(DirDelete, "img\GUI\act-decoder\zones" vars.poe_version, 1)
						Break
					}
				}
				LLK_Overlay(vars.hwnd.tooltip_dload_layout, "destroy")
			}
		}
		Init_actdecoder(failed ? 2 : 1)
		wait := 0, vars.actdecoder.updater.last := A_NowUTC
		Settings_menu("actdecoder")
		If failed
			LLK_ToolTip(Lang_Trans("global_fail"), 3,,,, "Red")
	}
	Else If (check = "hotkey")
	{
		input := LLK_ControlGet(cHWND)
		LLKGui.Control("+c" (input != settings.actdecoder.hotkey ? "Red" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control((input != settings.actdecoder.hotkey ? "-" : "+") "Hidden", vars.hwnd.settings.hotkey_save)
		LLKGui.Control((input != settings.actdecoder.hotkey ? "-" : "+") "Hidden", vars.hwnd.settings.hotkey_save_bar)
		LLKGui.Control((input != settings.actdecoder.hotkey ? "+" : "-") "Hidden", vars.hwnd.settings.hotkey_label)
		LLKGui.Control((input != settings.actdecoder.hotkey ? "+" : "-") "Hidden", vars.hwnd.settings.hotkey_label_bar)
	}
	Else If (check = "hotkey_save")
	{
		input := LLK_ControlGet(vars.hwnd.settings.hotkey)
		If !(Blank(input) || GetKeyVK(input))
		{
			LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5,,,, "Red")
			Return
		}
		HotIf("vars.actdecoder.zones[vars.log.areaID] && WinActive(`"ahk_group poe_ahk_window`")")
		If !Blank(settings.actdecoder.hotkey)
			EUI_Hotkey(Hotkeys_Convert(settings.actdecoder.hotkey), "Actdecoder_Hotkey", "Off")
		If !Blank(input)
			EUI_Hotkey(Hotkeys_Convert(input), "Actdecoder_Hotkey", "On")
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.actdecoder.hotkey := input) "`"", "ini" vars.poe_version "\act-decoder.ini", "settings", "alternative hotkey")
		LLKGui.Control("+cBlack", vars.hwnd.settings.hotkey)
		LLKGui.Control("movedraw", vars.hwnd.settings.hotkey)
		LLKGui.Control("+Hidden", vars.hwnd.settings.hotkey_save)
		LLKGui.Control("+Hidden", vars.hwnd.settings.hotkey_save_bar)
		LLKGui.Control("-Hidden", vars.hwnd.settings.hotkey_label)
	}
	Else If V1InStr(check, "zonesopac_")
	{
		If (settings.actdecoder.trans_zones = 1) && (control = "minus") || (settings.actdecoder.trans_zones = 10) && (control = "plus")
			Return

		ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.trans_zones += (control = "plus") ? 1 : -1), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone transparency")
		If WinExist("ahk_id " vars.hwnd.actdecoder.main)
			EUI_Status(WinSetTransColor, "Green " (settings.actdecoder.trans_zones * 25), "ahk_id " vars.hwnd.actdecoder.main)

		LLKGui.Control("Text", vars.hwnd.settings["zonesopac_text"], settings.actdecoder.trans_zones)
		LLKGui.Control("movedraw", vars.hwnd.settings["zonesopac_text"])
	}
	Else If V1InStr(check, "zoneszoom_")
	{
		If (settings.actdecoder.sLayouts1 = 0) && (control = "minus") || (settings.actdecoder.sLayouts1 = 5) && (control = "plus")
			Return

		ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.sLayouts1 += (control = "plus") ? 1 : -1), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts locked size")
		If WinExist("ahk_id " vars.hwnd.actdecoder.main)
			Actdecoder_ZoneLayouts(2)

		LLKGui.Control("Text", vars.hwnd.settings["zoneszoom_text"], settings.actdecoder.sLayouts1)
		LLKGui.Control("movedraw", vars.hwnd.settings["zoneszoom_text"])
	}
	Else If (check = "reset_position")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.reset_position_bar, "LButton")
		{
			ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.xLayouts := ""), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts x")
			ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.yLayouts := ""), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts y")
			If WinExist("ahk_id " vars.hwnd.actdecoder.main)
				Actdecoder_ZoneLayouts()
		}
		Else Return
	}
	Else LLK_ToolTip("no action")

	If (check != "hotkey") && V1InStr("enable, generic, hotkey_save", check) && WinExist("ahk_id " vars.hwnd.leveltracker.main)
		Leveltracker_Progress()
}

Settings_addons(mode := 0)
{
	global vars, settings, db
	static fSize := "", wEnable := ""

	hwnd := hEnable := label := deleted := handle := hidden := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight
	cDisabled := settings.general.cDisabled

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_addons2", " " Lang_Trans("global_enable") " ", "settings_addons enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.addons)

	If settings.features.addons && vars.help.settings["recentchanges add-ons"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges add-ons",, 1)
	;Gui_Label(GUI, "ys", " " Lang_Trans("global_web") " ",,, [1, 0, 1, 0])
	;hwnd := Gui_Label(GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, slop,,, cButtons), vars.URLs := {(hwnd.text): "https://github.com/Lailloken/Exile-UI/wiki/Enchant-Finder"}

	If !settings.features.addons
	{
		hwnd := LLKGui.Add(v_Gui, "Text", "Hidden Section xs y+" vars.settings.spacing " w" settings.general.fWidth * vars.settings.min_width "  cRed", Lang_Trans("m_addons_failed"))
		vars.hwnd.settings.addons_failed := hwnd
		Return
	}

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_enable"), Lang_Trans("global_delete", 3)), fSize, &wEnable, &hEnable)
		For key, hbm in vars.pics.settings_addons
			DeleteObject(hbm)
		vars.pics.settings_addons := V1Map()
	}

	If !mode
		For key, val in vars.addons.list
			vars.addons.list[key].Delete("deleted")
	deletion := LLK_HasKey(vars.addons.list, "deleted",,,, 1)

	LLKGui.Add(v_GUI, "Text", "Section xs w" settings.general.fWidth * vars.settings.min_width " cFF8000 BackgroundTrans", Lang_Trans("m_addons_warning"))
	Gui_Label(v_GUI, "Section xs " (deletion ? "c" cDisabled : "gSettings_addons2"), " " Lang_Trans("global_import") " ", (!deletion ? "settings_addons import" : ""), "hwnd.settings.import", slop,,, (deletion ? 0 : cButtons))

	Gui_Label(v_GUI, (deletion ? "" : "Hidden ") "ys gSettings_addons2 cRed", " " Lang_Trans("global_restart") " ",, V1Array("hwnd.settings.restart", "_bar"), slop,, "push FF0000", cButtons)
	If vars.addons.list.Count()
	{
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_addons_list"))
		LLKGui.Font(v_GUI, "norm")
	}

	For key, val in vars.addons.list
	{
		vars.addons.list[key].enabled_provisional := val.enabled, label := ((deleted := val.deleted) ? Lang_Trans("global_delete", 3) : Lang_Trans("global_enable"))
		Gui_Label(v_GUI, "Section xs w" wEnable " Center c" (deleted ? "Red" : (val.enabled ? "Lime" : cDisabled) " gSettings_addons2"), label,, V1Array("hwnd.settings.enable_" key, "_bar"), V1Array(slop, 0, slop, 0),, (deleted ? "push FF0000" : ""), (deleted ? 0 : cButtons))
		LLKGui.Add(v_GUI, "Pic", "xp yp BackgroundTrans", "HBitmap:" Gui_BackgroundPanel(V1Array(vars.hwnd.settings["enable_" key "_bar"]), V1Array(slop, 0, slop, 0),, "push FF0000", cButtons))

		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center" (deleted ? "" : " gSettings_addons2"), "x", (deleted ? "" : "settings_addons delete" handle), V1Array("hwnd.settings.delete_" key, "_bar"),,, (deleted ? "push FF0000" : ""), (deleted ? 0 : cButtons))
		LLKGui.Add(v_GUI, "Pic", "xp yp BackgroundTrans", "HBitmap:" Gui_BackgroundPanel(V1Array(vars.hwnd.settings["delete_" key "_bar"]),,, "push FF0000", cButtons))

		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center" (deleted ? "" : " gSettings_addons2"), "?", (deleted ? "" : "settings_addons about" handle), V1Array("hwnd.settings.info_" key, "_bar"),,, (deleted ? "push FF0000" : ""), (deleted ? 0 : cButtons))
		LLKGui.Add(v_GUI, "Pic", "xp yp BackgroundTrans", "HBitmap:" Gui_BackgroundPanel(V1Array(vars.hwnd.settings["info_" key "_bar"]),,, "push FF0000", cButtons))

		If !vars.pics.settings_addons.settings
			vars.pics.settings_addons.settings := LLK_ImageCache("img\GUI\settings\general.png",, settings.general.fHeight - 2)

		hwnd := LLKGui.Add(v_GUI, "Pic", hidden "ys x+1 yp+1 BackgroundTrans ", "HBitmap:*" vars.pics.settings_addons.settings)
		Gui_Label(v_GUI, "xp-1 yp-1 w" fHeight (!deleted && val.enabled ? " gSettings_addons2" : ""),,, V1Array("hwnd.settings.settings_" key, "_bar"), V1Array(0, slop, 0, slop),, (deleted ? "push FF0000" : ""), (deleted ? 0 : cButtons))
		LLKGui.Add(v_GUI, "Pic", "xp yp BackgroundTrans", "HBitmap:" Gui_BackgroundPanel(V1Array(vars.hwnd.settings["settings_" key "_bar"]), V1Array(0, slop, 0, slop),, "push FF0000", cButtons))
		vars.hwnd.help_tooltips["settings_addons settings" handle] := (!deleted && val.enabled ? hwnd : ""), handle .= "|"
		LLKGui.Add(v_GUI, "Text", "ys hp BackgroundTrans c" (deleted ? "Red" : (val.enabled ? "White" : cDisabled)), LLK_StringCase(key))
	}
}

Settings_addons2(cHWND)
{
	global vars, settings, json

	check := ErrorLevel := delete := dump := v_file := folders := game := dload := ""
	info := info_json := v_error := found := toggle := modified := creators := text := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)info_|delete_")
		ErrorLevel := !KeyWait("LButton")

	Switch
	{
		Case (check = "enable"):
		If !settings.features.addons
		{
			If Gui_MsgBox("addon warning", "(color:Red)" Lang_Trans("global_warning"), V1Array(Lang_Trans("m_addons_warning2"), Lang_Trans("m_addons_warning2", 2), Lang_Trans("msg_proceed")),, V1Array("yes", "no"))
			{
				ErrorLevel := EUI_Status(DirCreate, "add-ons")
				Sleep(100)
				If !FileExist("add-ons")
				{
					LLKGui.Control("-Hidden", vars.hwnd.settings.addons_failed)
					Return
				}
			}
			Else Return
		}
		Else If vars.addons.enabled
		{
			If Gui_MsgBox("addons disable",, V1Array(Lang_Trans("m_addons_disable"), Lang_Trans("msg_proceed")),, V1Array("yes", "no"), "Center")
			{
				ErrorLevel := EUI_Status(FileDelete, "add-ons\loader" vars.poe_version)
				ErrorLevel := EUI_Status(IniWrite, (settings.features.addons := !settings.features.addons), "ini" vars.poe_version "\config.ini", "features", "enable add-ons")
				ErrorLevel := EUI_Status(IniWrite, "addons", "ini" vars.poe_version "\config.ini", "versions", "reload settings")
				LLK_Restart()
			}
			Else Return
		}
		ErrorLevel := EUI_Status(IniWrite, (settings.features.addons := !settings.features.addons), "ini" vars.poe_version "\config.ini", "features", "enable add-ons")
		Settings_menu()
		;######################################################
		Case (check = "restart"):
		ErrorLevel := EUI_Status(FileDelete, "add-ons\loader" vars.poe_version)
		ErrorLevel := EUI_Status(FileDelete, "add-ons\delete")
		For key, val in vars.addons.list
			If val.deleted
				delete .= (delete ? "`n" : "") val.info.name
			Else If val.enabled_provisional && FileExist("add-ons\" val.info.name "\" val.info.classname ".ahk")
				dump .= (dump ? "`n" : "") "#Include add-ons\" val.info.name "\" val.info.classname ".ahk"

		If dump
			v_file := FileOpen("add-ons\loader" vars.poe_version, "w", "UTF-8-RAW"), v_file.Write(dump), v_file.Close()
		If delete
			v_file := FileOpen("add-ons\delete", "w", "UTF-8-RAW"), v_file.Write(delete), v_file.Close()
		ErrorLevel := EUI_Status(IniWrite, "addons", "ini" vars.poe_version "\config.ini", "versions", "reload settings")
		LLK_Restart()
		;######################################################
		Case (check = "import"):
		If !V1InStr(A_Clipboard, "github.com/")
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),,,,, "Red")
			Return
		}
		ErrorLevel := EUI_Status(FileDelete, "add-ons\*.zip")
		If FileExist("add-ons\*.zip")
		{
			If Gui_MsgBox("addons leftovers",, V1Array(Lang_Trans("m_addons_leftover"), Lang_Trans("m_addons_leftover", 2)),, V1Array("yes", "no"))
				Run("explore add-ons\")
			Return
		}

		folders := V1Map(), game := (vars.poe_version ? 2 : 1)
		Loop Files "add-ons\*", "D"
			folders[A_LoopFileName] := 1
		If V1InStr(A_Clipboard, "/tree/")
			dload := V1StrReplace(A_Clipboard, "/tree/", "/archive/refs/heads/") ".zip", info := V1StrReplace(V1StrReplace(A_Clipboard, "github.com", "raw.githubusercontent.com"), "/tree/", "/refs/heads/") "/info.json"
		Else dload := A_Clipboard "/archive/refs/heads/main.zip", info := V1StrReplace(A_Clipboard, "github.com", "raw.githubusercontent.com") "/refs/heads/main/info.json"

		Try info_json := HTTPtoVar(info)
		Catch
			v_error := 1

		If !v_error
			If !V1InStr(info_json, "`"classname`":")
				v_error := 2
			Else If !V1InStr(info_json, "`"poe" game "`"")
				v_error := 3
			Else Try info_json := json.load(info_json)

		If !v_error
			If Blank(info_json.name)
				v_error := 4
			Else If vars.addons.list.HasKey(info_json.name)
				v_error := 5

		If v_error
		{
			Gui_MsgBox("addons import fail",, Lang_Trans("m_addons_importfail", v_error),,, "Center")
			Return
		}
		ErrorLevel := EUI_Status(Download, dload, "add-ons\addon.zip")
		If ErrorLevel || !FileExist("add-ons\addon.zip")
			v_error := 1
		If !v_error
		{
			ErrorLevel := EUI_Status(DirCopy, "add-ons\addon.zip", "add-ons", 1)
			v_error := (ErrorLevel ? 6 : 0)
			ErrorLevel := EUI_Status(FileDelete, "add-ons\addon.zip")
		}
		If !v_error
		{
			found := V1Array()
			Loop Files "add-ons\*", "D"
				If !folders[A_LoopFileName]
				{
					found.Push(A_LoopFileName)
					Break
				}
			If (found.Count() > 1)
				For index, folder in found
					ErrorLevel := EUI_Status(DirDelete, "add-ons\" folder, 1)
			v_error := (!found.Count() ? 6 : (found.Count() > 1 ? 7 : 0))
		}
		If v_error
		{
			Gui_MsgBox("addons download fail",, Lang_Trans("m_addons_importfail", v_error),,, "Center")
			Return
		}

		ErrorLevel := EUI_Status(DirMove, "add-ons\" found.1, "add-ons\" info_json.name, "R")
		If ErrorLevel
		{
			ErrorLevel := EUI_Status(DirDelete, "add-ons\" found.1, 1)
			ErrorLevel := EUI_Status(DirDelete, "add-ons\" info_json.name, 1)
			Gui_MsgBox("addons download fail",, Lang_Trans("m_addons_importfail", 8),,, "Center")
			Return
		}
		Init_addons(), Settings_menu()
		;######################################################
		Case V1InStr(check, "enable_"):
		vars.addons.list[control].enabled_provisional := !vars.addons.list[control].enabled_provisional, toggle := (vars.addons.list[control].enabled != vars.addons.list[control].enabled_provisional ? "+" : "-")
		LLKGui.Control("+c" (vars.addons.list[control].enabled_provisional ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control(toggle "Hidden", vars.hwnd.settings[check "_bar"])
		LLKGui.Control(toggle "Hidden", vars.hwnd.settings["delete_" control "_bar"])
		LLKGui.Control(toggle "Hidden", vars.hwnd.settings["info_" control "_bar"])
		LLKGui.Control(toggle "Hidden", vars.hwnd.settings["settings_" control "_bar"])

		For key, val in vars.addons.list
			If (val.enabled != val.enabled_provisional)
				modified := 1

		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.restart)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.restart_bar)
		;######################################################
		Case V1InStr(check, "delete_"):
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings[check "_progress"], "LButton")
		{
			If vars.addons.list[control].enabled
				vars.addons.list[control].deleted := 1
			Else
			{
				ErrorLevel := EUI_Status(DirDelete, "add-ons\" control, 1)
				vars.addons.list.Delete(control)
			}
			Settings_menu("addons", 1)
		}
		;######################################################
		Case V1InStr(check, "settings_"):
		Settings_menu("addons_" control)
		;######################################################
		Case V1InStr(check, "info_"):
		info := vars.addons.list[control].info
		For index, val in info.creators
			creators .= (creators ? ", " : "") . val.name
		text := LLK_StringCase(info.description) "`n`n" Lang_Trans("global_credits") . Lang_Trans("global_colon") "`n" creators
		LLK_ToolTip(text, 0,,, "addons_info",,,,, 1,, 1, settings.general.fWidth * 20)
		ErrorLevel := !KeyWait("LButton")
		LLK_Overlay(vars.hwnd.tooltip_addons_info, "destroy")
		;######################################################
		Default:
		LLK_ToolTip("no action")
	}
}

Settings_anoints()
{
	global vars, settings, db

	hwnd := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight, fWidth := settings.general.fWidth
	enabled := settings.features.anoints

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_anoints2", " " Lang_Trans("global_enable") " ", "settings_anoints enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.anoints)

	If settings.features.anoints && vars.help.settings["recentchanges enchant finder"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges enchant finder",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Enchant-Finder")

	If !enabled
		Return

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_anoints2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_anoints2", settings.anoints.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_anoints2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	If !IsObject(db.anoints)
		DB_Load("anoints")

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_databaseinfo") . Lang_Trans("global_colon"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_current") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0", " " vars.anoints.timestamp " ",,,,,, 0)

	hwnd := LLKGui.Add(v_GUI, "Pic", "ys x+3 yp+1 w" fHeight - 4 " h-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.reload)
	Gui_Label(v_GUI, "xp-3 yp-1 w" fHeight " gSettings_anoints2",, "settings_anoints update|", "hwnd.settings.update", V1Array(0, slop, 0, slop),,, settings.general.cButtons2), vars.hwnd.help_tooltips["settings_anoints update"] := hwnd
}

Settings_anoints2(cHWND)
{
	global vars, settings, db, json

	check := ErrorLevel := v_file := database := file_new := height := width := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.anoints := !settings.features.anoints), "ini" vars.poe_version "\config.ini", "features", "enable enchant finder")
		Settings_menu("anoints")
	}
	Else If (check = "update")
	{
		If vars.settings.anoint_timestamp && (A_TickCount < vars.settings.anoint_timestamp + 60000)
		{
			LLK_ToolTip(Lang_Trans("global_updatewait"), 2,,,, "Yellow")
			Return
		}
		vars.settings.anoint_timestamp := A_TickCount
		Try v_file := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/" (settings.general.dev_env ? "dev" : "main") "/data/english/anoints" V1StrReplace(vars.poe_version, " ", "%20") ".json")

		If v_file
			Try database := json.load(v_file)
		If !IsObject(database)
		{
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "Red")
			Return
		}
		file_new := FileOpen("data\english\anoints" vars.poe_version ".json", "w", "UTF-8-RAW")
		file_new.Write(v_file "`r`n"), file_new.Close(), db.anoints := ""
		Settings_menu("anoints"), LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.anoints.fSize := settings.general.fSize
			Else settings.anoints.fSize += (control = "minus") ? -1 : 1, settings.anoints.fSize := (settings.anoints.fSize < 6) ? 6 : settings.anoints.fSize
			LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.anoints.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.anoints.fSize, "ini" vars.poe_version "\anoints.ini", "settings", "font-size")
		LLK_FontDimensions(settings.anoints.fSize, &height, &width), settings.anoints.fWidth := width, settings.anoints.fHeight := height
		If WinExist("ahk_id " vars.hwnd.anoints.main)
			Anoints()
	}
}

Settings_betrayal()
{
	global vars, settings
	static fSize := "", wColumn := "", columns := "", columns2 := ""

	hwnd := handle := column := width := height := style := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_betrayal2", " " Lang_Trans("global_enable") " ", "settings_betrayal enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.betrayal)

	If settings.features.betrayal && vars.help.settings["recentchanges betrayal-info"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges betrayal-info",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Betrayal-Info")

	If !settings.features.betrayal
		Return

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_mode") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_betrayal2", " " Lang_Trans("global_league_normal") " ", "settings_betrayal mode", "hwnd.settings.ruthless0",,,, cButtons, V1Array(!settings.betrayal.ruthless, "White"))
	Gui_Label(v_GUI, "ys x+0 gSettings_betrayal2", " " Lang_Trans("global_league_ruthless") " ", "settings_betrayal mode|", "hwnd.settings.ruthless1", V1Array(0, slop, 0, slop),,, cButtons, V1Array(settings.betrayal.ruthless, "White"))

	Gui_Label(v_GUI, "ys gSettings_betrayal2", " " Lang_Trans("global_openfolder") " ", "settings_betrayal folder", "hwnd.settings.folder", slop,,, cButtons)

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " h" settings.general.fHeight " 0x200 BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_betrayal2", "–", "settings_font-size", "hwnd.settings.mFont",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_betrayal2", settings.betrayal.fSize, "settings_font-size|", "hwnd.settings.rFont",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_betrayal2", "+", "settings_font-size||", "hwnd.settings.pFont", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_color", 2,, 1) " ", "settings_betrayal colors",, V1Array(slop, 0, slop, 0))
	Loop 3
		Gui_Label(v_GUI, "ys x+0 gSettings_betrayal2 c" settings.betrayal.colors[A_Index], " t" A_Index " ", "settings_betrayal color" handle, "hwnd.settings.tier" A_Index, (A_Index = 3 ? V1Array(0, slop, 0, slop) : ""),,, cButtons) , handle .= "|"

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_databaseinfo") . Lang_Trans("global_colon"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_current") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0", " " vars.betrayal.timestamp " ",,,,,, 0)

	hwnd := LLKGui.Add(v_GUI, "Pic", "ys x+3 yp+1 w" fHeight - 4 " h-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.reload)
	Gui_Label(v_GUI, "xp-3 yp-1 w" fHeight " gSettings_betrayal2",, "settings_betrayal update|", "hwnd.settings.update", V1Array(0, slop, 0, slop)), vars.hwnd.help_tooltips["settings_betrayal update"] := hwnd

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_betrayal_rewards"))
	hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["settings_betrayal rewards"] := hwnd, wMembers := V1Array()
	LLKGui.Font(v_GUI, "norm")

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize, wColumn := V1Array(), columns := V1Array(V1Array(), V1Array(), V1Array(), V1Array(), V1Array()), columns2 := V1Array(V1Array(), V1Array(), V1Array(), V1Array(), V1Array()), column := 1
		For key, member in vars.betrayal.members_localized
			columns[column].Push(Lang_Trans("betrayal_" key)), columns2[column].Push(member), column += (columns[column].Count() = 5 ? 1 : 0)
		For index, val in columns
			LLK_PanelDimensions(val, fSize, &width, &height), wColumn[index] := width
	}

	For outer, v_array in columns
		For inner, val in v_array
			style := (inner = 1 ? "Section " (outer = 1 ? "xs" : "ys") : "") . (inner != 1 ? "xs y+0" : "") , Gui_Label(v_GUI, style " w" wColumn[outer] " gSettings_betrayal2", " " val,, "hwnd.settings." columns2[outer][inner], (inner = 1 ? V1Array(slop, slop, 0, 0) : (inner = 5 || inner = v_array.Count() ? V1Array(0, 0, slop, slop) : "")),,, cButtons)
}

Settings_betrayal2(cHWND := "")
{
	global vars, settings, json

	ErrorLevel := height := width := picked_rgb := color := v_file := database := file_new := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), divisions := V1Map("t", "transportation", "f", "fortification", "r", "research", "i", "intervention")
	If !V1InStr(check, "font") && !vars.betrayal.members.HasKey(check)
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.betrayal := !settings.features.betrayal), "ini\config.ini", "Features", "enable betrayal-info")
		Settings_menu("betrayal-info")
	}
	Else If V1InStr(check, "ruthless")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.betrayal.ruthless := V1SubStr(check, 0)), "ini\betrayal info.ini", "settings", "ruthless")
		Init_betrayal(), Settings_menu("betrayal-info")
	}
	Else If (check = "folder")
	{
		If FileExist("img\Recognition (" vars.client.h "p)\Betrayal\")
			Run("explore img\Recognition (" vars.client.h "p)\Betrayal\")
		Else LLK_ToolTip(Lang_Trans("cheat_filemissing"))
	}
	Else If V1InStr(check, "font")
	{
		While GetKeyState("LButton", "P")
		{
			If (V1SubStr(check, 1, 1) = "m") && (settings.betrayal.fSize > 6)
				settings.betrayal.fSize -= 1
			Else If (V1SubStr(check, 1, 1) = "r")
				settings.betrayal.fSize := settings.general.fSize
			Else If (V1SubStr(check, 1, 1) = "p")
				settings.betrayal.fSize += 1
			LLKGui.Control("text", vars.hwnd.settings.rFont, settings.betrayal.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.betrayal.fSize, "ini\betrayal info.ini", "settings", "font-size")
		LLK_FontDimensions(settings.betrayal.fSize, &height, &width), settings.betrayal.fWidth := width, settings.betrayal.fHeight := height
	}
	Else If V1InStr(check, "tier")
	{
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings.betrayal.colors[V1StrReplace(check, "tier")])
		If (vars.system.click = 1) && Blank(picked_rgb)
			Return
		Else color := (vars.system.click = 2) ? settings.betrayal.dColors[V1StrReplace(check, "tier")] : picked_rgb
		LLKGui.Control("+c" color, cHWND)
		LLKGui.Control("movedraw", cHWND)
		ErrorLevel := EUI_Status(IniWrite, color, "ini\betrayal info.ini", "settings", "rank " V1StrReplace(check, "tier") " color")
		settings.betrayal.colors[V1StrReplace(check, "tier")] := color
	}
	Else If vars.betrayal.members.HasKey(check)
	{
		Betrayal_Info(check)
		ErrorLevel := !KeyWait("LButton")
		vars.hwnd.betrayal_info.active := "", LLK_Overlay(vars.hwnd.betrayal_info.main, "destroy")
	}
	Else If (check = "update")
	{
		If vars.settings.betrayal_timestamp && (A_TickCount < vars.settings.betrayal_timestamp + 60000)
		{
			LLK_ToolTip(Lang_Trans("global_updatewait"), 2,,,, "Yellow")
			Return
		}
		vars.settings.betrayal_timestamp := A_TickCount
		Try v_file := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/" (settings.general.dev_env ? "dev" : "main") "/data/english/Betrayal.json")

		If v_file
			Try database := json.load(v_file)
		If !IsObject(database)
		{
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "Red")
			Return
		}
		file_new := FileOpen("data\english\Betrayal.json", "w", "UTF-8-RAW")
		file_new.Write(v_file "`r`n"), file_new.Close()
		Init_betrayal()
		Settings_menu("betrayal-info"), LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
	}
	Else LLK_ToolTip("no action")
}

Settings_cheatsheets()
{
	global vars, settings
	static fSize := "", wDDL := "", wAlt := ""

	hDDL := hAlt := handle := style := handle1 := name := valid_samples := wSample := ""
	hSample := handle_samples := wList := hList := color := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, Init_cheatsheets(), x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, ySelection := vars.settings.ySelection
	fHeight := settings.general.fHeight, fWidth := settings.general.fWidth

	Gui_Label(v_GUI, "Section x" x_anchor " y" ySelection " gSettings_cheatsheets2", " " Lang_Trans("global_enable") " ", "settings_cheatsheets enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.cheatsheets)

	If settings.features.cheatsheets && vars.help.settings["recentchanges cheat-sheets"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges cheat-sheets",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons)
	vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Cheat-sheet-Overlay-Toolkit")

	If !settings.features.cheatsheets
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_cheat_images"), Lang_Trans("m_cheat_app"), Lang_Trans("m_cheat_advanced")), fSize, &wDDL, &hDDL)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_alt"), Lang_Trans("global_ctrl")), settings.general.fSize, &wAlt, &hAlt)
	}

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_cheat_hotkeys"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_cheat_modifier",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	For index, val in V1Array("ctrl", "alt")
		Gui_Label(v_GUI, "ys x+0 w" wAlt " Center gSettings_cheatsheets2", Lang_Trans("global_" val), "settings_cheatsheets modifier-key" handle, "hwnd.settings.modifier_" val, (index = 1 ? 0 : V1Array(0, slop, 0, slop)),,, cButtons, V1Array((settings.cheatsheets.modifier = val), "White")) , handle .= "|"

	If vars.cheatsheets.count_advanced
	{
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "xs Section BackgroundTrans y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui") " " Lang_Trans("m_cheat_advance"))
		LLKGui.Font(v_GUI, "norm")

		Loop 4
			style := (A_Index = 1) ? "xs Section" : "ys x+" settings.general.fWidth/4, handle1 .= "|" , Gui_Label(v_GUI, style " gSettings_cheatsheets2 c" settings.cheatsheets.colors[A_Index], " " Lang_Trans("global_color") " " A_Index " ", "settings_cheatsheets color" handle1, "hwnd.settings.color" A_Index, slop,,, cButtons)

		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_cheatsheets2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_cheatsheets2", settings.cheatsheets.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_cheatsheets2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_cheat_create"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_type",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	DDL := V1Array(Lang_Trans("m_cheat_images"), Lang_Trans("m_cheat_app"), Lang_Trans("m_cheat_advanced"))
	Gui_Label(v_GUI, "ys x+0 w" wDDL " Center gSettings_cheatsheets2", DDL.1, "settings_cheatsheets types", "hwnd.settings.type", V1Array(0, slop, 0, slop),,, cButtons)
	vars.ddl.cheatsheet_type := V1Map("cHWND", vars.hwnd.settings.type, "current", Lang_Trans("m_cheat_images"), "list", DDL.Clone(), "fSize", fSize, "color", cButtons)
	hwnd2 := LLKGui.Add(v_GUI, "Button", "Hidden xp yp wp hp Default  gSettings_cheatsheets2", "ok")
	vars.hwnd.settings.add := hwnd2
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_name",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" 12*fWidth,, "settings_cheatsheets name",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack ", "")
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.name := hwnd

	For index, v_object in vars.cheatsheets.samples
	{
		name := V1SubStr(v_object.folder, V1InStr(v_object.folder, "]") + 2)
		If vars.cheatsheets.list[name] && (v_object.version = vars.cheatsheets.list[name].version)
			Continue
		If !valid_samples
		{
			LLK_PanelDimensions(V1Array(Lang_Trans("global_update"), Lang_Trans("global_enable")), settings.general.fSize, &wSample, &hSample)
			LLKGui.Font(v_GUI, "bold underline")
			LLKGui.Add(v_GUI, "Text", "Section xs BackgroundTrans y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_cheat_samples"))
			LLKGui.Font(v_GUI, "norm")
			valid_samples := 1
		}
		Gui_Label(v_GUI, "Section xs w" wSample " Center gSettings_cheatsheets2", Lang_Trans("global_" (vars.cheatsheets.list[name] ? "update" : "enable")) , "settings_cheatsheets samples " (vars.cheatsheets.list[name] ? "update" : "get") handle_samples, "hwnd.settings.sampleget_" index, slop,,, cButtons, V1Array(vars.cheatsheets.list[name], "White"))
		LLKGui.Add(v_GUI, "Text", "ys BackgroundTrans", name)
		handle_samples .= "|"
	}

	LLK_PanelDimensions(vars.cheatsheets.list, settings.general.fSize, &wList, &hList,,,,, 1), handle := ""
	For cheatsheet, val in vars.cheatsheets.list
	{
		If (A_Index = 1)
		{
			LLKGui.Font(v_GUI, "bold underline")
			LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_cheat_list"))
			LLKGui.Font(v_GUI, "norm")
		}
		Gui_Label(v_GUI, "Section xs w" wList " gSettings_cheatsheets2", " " cheatsheet, "settings_cheatsheets toggle" handle, "hwnd.settings.enable_" cheatsheet, V1Array(slop, 0, slop, 0),,, cButtons, val.enable)

		If !IsNumber(val.enable)
			vars.cheatsheets.list[cheatsheet].enable := LLK_IniRead("cheat-sheets" vars.poe_version "\" cheatsheet "\info.ini", "general", "enable", 1), val := vars.cheatsheets.list[cheatsheet]

		color := (!vars.cheatsheets.list[cheatsheet].enable ? " c" settings.general.cDisabled : (!FileExist("cheat-sheets" vars.poe_version "\" cheatsheet "\[check].*") ? " cRed" : ""))
		Gui_Label(v_GUI, "ys x+0 gSettings_cheatsheets2" color, " " Lang_Trans("global_calibrate") " ", (val.enable ? "settings_cheatsheets calibrate" handle : ""), "hwnd.settings.calibrate_" cheatsheet,,,, cButtons)

		color := (!vars.cheatsheets.list[cheatsheet].enable ? " c" settings.general.cDisabled : (!vars.cheatsheets.list[cheatsheet].x1 ? " cRed" : ""))
		Gui_Label(v_GUI, "ys x+0 gSettings_cheatsheets2" color, " " Lang_Trans("global_test") " ", (val.enable ? "settings_cheatsheets test" handle : ""), "hwnd.settings.test_" cheatsheet,,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 gSettings_cheatsheets2", " " Lang_Trans("global_edit") " ", "settings_cheatsheets edit" handle, "hwnd.settings.edit_" cheatsheet,,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_cheatsheets2", "x", "settings_cheatsheets info" handle, "hwnd.settings.delete_" cheatsheet,,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_cheatsheets2", "?", "settings_cheatsheets info" handle, "hwnd.settings.info_" cheatsheet, V1Array(0, slop, 0, slop),,, cButtons), handle .= "|"
	}
}

Settings_cheatsheets2(cHWND)
{
	global vars, settings

	check := ErrorLevel := input := picked_rgb := color := font_width := font_height := folder := ""
	name := ini := pBitmap := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "(font|delete|info)_")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
		ErrorLevel := !KeyWait("ENTER")
	}

	If (check = "enable") ;toggling the feature on/off
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.cheatsheets :=  !settings.features.cheatsheets), "ini" vars.poe_version "\config.ini", "features", "enable cheat-sheets")
		If !settings.features.cheatsheets
			LLK_Overlay(vars.hwnd.cheatsheet.main, "destroy"), LLK_Overlay(vars.hwnd.cheatsheet_menu.main, "destroy")
		Settings_menu("cheat-sheets")
	}
	Else If (check = "add") ;adding a new sheet
		Cheatsheet_Add(LLK_ControlGet(vars.hwnd.settings.name), LLK_ControlGet(vars.hwnd.settings.type))
	Else If (check = "type")
	{
		If Blank(input := Gui_DropDownList(vars.ddl.cheatsheet_type, LLK_WinGetPos(cHWND, "array"), "Center",, "Center"))
			Return
		vars.ddl.cheatsheet_type.current := input
	}
	Else If (check = "quick") ;toggling the quick-access feature
	{
		settings.cheatsheets.quick := LLK_ControlGet(cHWND)
		ErrorLevel := EUI_Status(IniWrite, settings.cheatsheets.quick, "ini" vars.poe_version "\cheat-sheets.ini", "settings", "quick access")
	}
	Else If V1InStr(check, "modifier_") ;setting the omni-key modifier
	{
		If (settings.cheatsheets.modifier = control)
			Return
		settings.cheatsheets.modifier := control
		ErrorLevel := EUI_Status(IniWrite, control, "ini" vars.poe_version "\cheat-sheets.ini", "settings", "modifier-key")
		LLKGui.Control("+cLime", cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("+cWhite", vars.hwnd.settings["modifier_" (control = "alt" ? "ctrl" : "alt")])
		LLKGui.Control("movedraw", vars.hwnd.settings["modifier_" (control = "alt" ? "ctrl" : "alt")])
	}
	Else If V1InStr(check, "color") ;applying a text-color
	{
		control := V1StrReplace(check, "color")
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings.cheatsheets.colors[control])
		If (vars.system.click = 1) && Blank(picked_rgb)
			Return
		Else color := (vars.system.click = 2) ? settings.cheatsheets.dColors[control] : picked_rgb
		LLKGui.Control("+c" color, cHWND)
		LLKGui.Control("movedraw", cHWND)
		ErrorLevel := EUI_Status(IniWrite, color, "ini" vars.poe_version "\cheat-sheets.ini", "UI", "rank " control " color")
		settings.cheatsheets.colors[control] := color
	}
	Else If V1InStr(check, "font_") ;resizing the font
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "minus") && (settings.cheatsheets.fSize > 6)
				settings.cheatsheets.fSize -= 1
			Else If (control = "reset")
				settings.cheatsheets.fSize := settings.general.fSize
			Else If (control = "plus")
				settings.cheatsheets.fSize += 1
			LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.cheatsheets.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.cheatsheets.fSize, "ini" vars.poe_version "\cheat-sheets.ini", "settings", "font-size")
		LLK_FontDimensions(settings.cheatsheets.fSize, &font_width, &font_height), settings.cheatsheets.fWidth := font_width, settings.cheatsheets.fHeight := font_height
		LLK_ToolTip("sample text:`nle toucan has arrived", 2, vars.general.xMouse, vars.general.yMouse,,, settings.cheatsheets.fSize, "center")
	}
	Else If V1InStr(check, "sampleget_")
	{
		ErrorLevel := !KeyWait("LButton")
		folder := vars.cheatsheets.samples[control].folder, name := V1SubStr(folder, V1InStr(folder, "]") + 2)
		If !vars.cheatsheets.list[name]
			ErrorLevel := EUI_Status(DirCopy, folder, "cheat-sheets" vars.poe_version "\" name)
		Else
		{
			Loop Files folder "\*"
				If (A_LoopFileName != "info.ini")
					ErrorLevel := EUI_Status(FileCopy, A_LoopFilePath, "cheat-sheets" vars.poe_version "\" name "\", 1)
			ini := IniBatchRead(folder "\info.ini"), vars.cheatsheets.list[name].version := ini.general.version
			ErrorLevel := EUI_Status(IniWrite, ini.general.version, "cheat-sheets" vars.poe_version "\" name "\info.ini", "general", "version")
		}
		Settings_menu("cheat-sheets")
	}
	Else If V1InStr(check, "calibrate_") ;clicking calibrate
	{
		pBitmap := Screenchecks_ImageRecalibrate()
		If (pBitmap > 0)
		{
			If vars.pics.cheatsheets_checks[control " [check].bmp"]
				DeleteObject(vars.pics.cheatsheets_checks[control " [check].bmp"])
			vars.pics.cheatsheets_checks[control " [check].bmp"] := Gdip_CreateHBITMAPFromBitmap(pBitmap, 0)
			Gdip_SaveBitmapToFile(pBitmap, "cheat-sheets" vars.poe_version "\" control "\[check].bmp", 100)
			Gdip_DisposeImage(pBitmap)
			ErrorLevel := EUI_Status(IniDelete, "cheat-sheets" vars.poe_version "\" control "\info.ini", "image search")
			Settings_menu("cheat-sheets")
		}
	}
	Else If V1InStr(check, "test_")
	{
		If Cheatsheet_Search(control)
		{
			;Settings_menu("cheat-sheets")
			LLKGui.Control("+cWhite", vars.hwnd.settings["test_" control])
			LLKGui.Control("movedraw", vars.hwnd.settings["test_" control])
			Init_cheatsheets()
			LLK_ToolTip(Lang_Trans("global_positive"),,,,, "Lime")
		}
	}
	Else If V1InStr(check, "info_")
		Cheatsheet_Info(control)
	Else If V1InStr(check, "edit_")
		Cheatsheet_Menu(control)
	Else If V1InStr(check, "delete_")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings["delbar_" control], "LButton", cHWND,, 500, "Red", vars.settings.cButtons)
		{
			ErrorLevel := EUI_Status(DirDelete, "cheat-sheets" vars.poe_version "\" control "\", 1)
			For key, hbm in vars.pics.cheatsheets_checks
				If V1InStr(key, control " [")
					DeleteObject(hbm), vars.pics.cheatsheets_checks.Delete(key)
			Settings_menu("cheat-sheets")
		}
		Else Return
	}
	Else If V1InStr(check, "enable_")
	{
		ErrorLevel := EUI_Status(IniWrite, (vars.cheatsheets.list[control].enable := !vars.cheatsheets.list[control].enable), "cheat-sheets" vars.poe_version "\" control "\info.ini", "general", "enable")
		Settings_menu("cheat-sheets")
	}
	Else LLK_ToolTip("no action")
}

Settings_client()
{
	global vars, settings
	static fSize := "", wDock := "", wDock2 := "", wResolution := "", wPosition := "", wFiller := "", wTaskbar := "", wSplit := "", wLanguage := "", wWindow := ""

	changes := hwnd := hResolution := hPosition := hDock := hDock2 := hFiller := hTaskbar := ""
	hSplit := hLanguage := hWindow := red := green := rgb := wCheck := hCheck := ""
	DDL := width := ClientFiller := taskbar := split := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, vars.settings.borderless_provisional := vars.client.borderless, vars.settings.blackbars_provisional := settings.general.blackbars
	cButtons := settings.general.cButtons, slop := settings.general.slop, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight, radius := settings.general.radius, xMargin := vars.settings.xMargin
	fullscreen := vars.client.fullscreen

	If (changes := vars.help.settings["recentchanges game-client"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges game-client",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " original wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki")

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_resolution", 2,, 1), (fullscreen = "false" ? Lang_Trans("m_general_borderless", 2) : "")), fSize, &wResolution, &hResolution)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_position"),,, 1), fSize, &wPosition, &hPosition)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_posleft"), Lang_Trans("m_general_poscenter"), Lang_Trans("m_general_posright")), fSize, &wDock, &hDock)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_postop"), Lang_Trans("m_general_poscenter"), Lang_Trans("m_general_posbottom"), Lang_Trans("m_general_postaskbar")), fSize, &wDock2, &hDock2)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_screenfiller")), fSize, &wFiller, &hFiller)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_postaskbar")), fSize, &wTaskbar, &hTaskbar)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_screenfiller", 2)), fSize, &wSplit, &hSplit)
		LLK_PanelDimensions(V1Array(" " Lang_Trans("m_general_language", 2,, 1), " " Lang_Trans("m_general_display", 1,, 1)), fSize, &wLanguage, &hLanguage,,, 0)
		LLK_PanelDimensions(V1Array((settings.general.lang_client = "unknown" ? Lang_Trans("m_general_language", 3) : settings.general.lang_client), Lang_Trans("m_general_display", (fullscreen = "true") ? 2 : !vars.client.borderless ? 3 : 4)), fSize, &wWindow, &hWindow)

		If (wResolution < settings.general.fWidth * 8)
			wResolution := settings.general.fWidth * 8
		Else While Mod(wResolution, 2)
			wResolution += 1

		If (wPosition < wDock + wDock2)
			wPosition := wDock + wDock2
		Else
		{
			wDock := wDock2 := Max(wDock, wDock2)
			While Mod(wPosition, 2) || (wPosition < wDock * 2)
				wPosition += 1
			While (wDock * 2 < wPosition)
				wDock := wDock2 := wDock + 1
		}
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_general_client", 2))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys cLime", " path of exile " (vars.poe_version ? 2 : 1) " ",,, slop)
	If vars.client.stream
		Return
	Gui_Label(v_GUI, "Section xs w" wLanguage, " " Lang_Trans("m_general_language", 2,, 1),,, V1Array(slop, 0, 0, 0))
	Gui_Label(v_GUI, "ys x+0 w" wWindow " c" (settings.general.lang_client = "unknown" ? "Red" : "Lime"), " " (settings.general.lang_client = "unknown" ? Lang_Trans("m_general_language", 3) : settings.general.lang_client), (!V1InStr("unknown,english", settings.general.lang_client) ? "settings_lang contributors" : ""),, V1Array(0, slop, 0, 0),,, 0)

	If (settings.general.lang_client = "unknown")
	{
		hwnd := LLKGui.Add(v_GUI, "Pic", "ys x+2 hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.global.help)
		vars.hwnd.help_tooltips["settings_lang unknown"] := hwnd
	}

	Gui_Label(v_GUI, "Section xs y+0 w" wLanguage, " " Lang_Trans("m_general_display", 1,, 1),,, V1Array(0, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wWindow " cLime", " " Lang_Trans("m_general_display", (fullscreen = "true") ? 2 : !vars.client.borderless ? 3 : 4),,, V1Array(0, 0, 0, slop),,, 0)

	If !vars.log.latest_location
	{
		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_general_logfile",,, 1) " ",,, V1Array(slop, 0, slop, 0))
		red := Min(255, Max(0, vars.log.file_size - 100)), green := 255 - red, rgb := (red < 10 ? "0" : "") . Format("{:X}", red) . (green < 10 ? "0" : "") . Format("{:X}", green) "00"
		Gui_Label(v_GUI, "ys x+0 c" rgb, " " vars.log.file_size " mb / " vars.log.access_time " ms ", "settings_logfile")
		Gui_Label(v_GUI, "ys x+0 gSettings_client2", " " Lang_Trans("global_folder") " ", "settings_logfolder", "hwnd.settings.logfolder", V1Array(0, slop, 0, slop),,, cButtons)
	}

	If !vars.general.safe_mode
	{
		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_general_input", 2,, 1) " ",,, V1Array(slop, 0, slop, 0))
		For index, val in V1Array("keyboard", "controller")
			Gui_Label(v_GUI, "ys x+0 gSettings_client2", " " Lang_Trans("global_" val) " ", "settings_input method " index, "hwnd.settings.inputmethod_" index, (index = 2 ? V1Array(0, slop, 0, slop) : ""),,, cButtons, V1Array((settings.general.input_method = index), "White"))
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_general_client"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Hidden ys cRed gSettings_client2", " " Lang_Trans("global_restart", 2) " ",, V1Array("hwnd.settings.apply", "_bar"), slop,, "push FF0000", cButtons)
	LLKGui.Add(v_GUI, "Text", "yp x+0 w1 hp BackgroundTrans")

	Gui_Label(v_GUI, "Section xs w" wResolution " Center", Lang_Trans("m_general_resolution", 2,, 1), "settings_force resolution",, V1Array(slop, (slop && fullscreen != "true"), 0, 0))
	If (fullscreen = "true")
		Gui_Label(v_GUI, "xp y+0 w" wResolution/2 " Center", vars.monitor.w, "settings_force resolution|", "hwnd.settings.custom_width", V1Array(0, 0, slop, 0),,, 0)
	Else
	{
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		Gui_Label(v_GUI, "xp y+0 w" wResolution/2 " h" settings.general.fHeight - 2,, "settings_force resolution|",, V1Array(0, 0, slop, 0),,, "0x50" cButtons)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Limit4 Number Center cBlack gSettings_client2 ", vars.client.w0)
		vars.hwnd.settings.custom_width := hwnd
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}

	If vars.general.safe_mode
		vars.general.available_resolutions := V1StrReplace(vars.general.available_resolutions, vars.monitor.h "|")
	Gui_Label(v_GUI, "x+0 yp wp h" settings.general.fHeight - 2 " Center gSettings_client2", vars.client.h, "settings_force resolution||", "hwnd.settings.custom_resolution", V1Array(0, 0, 0, (slop && fullscreen != "true")),,, cButtons)
	vars.ddl.custom_resolution := V1Map("cHWND", vars.hwnd.settings.custom_resolution, "current", vars.client.h, "list", V1Split(Trim(vars.general.available_resolutions, "|"), "|", " "), "fSize", fSize, "color", cButtons)

	If (fullscreen = "true")
		Gui_Label(v_GUI, "ys x+0 w" fWidth * (StrLen(Lang_Trans("global_reset", 2)) + 1) " h" 2*fHeight - 2 " Center 0x200 gSettings_client2", Lang_Trans("global_reset", 2), "settings_reset resolution", "hwnd.settings.reset_resolution", V1Array(0, slop, 0, slop), radius,, cButtons)
	Else Gui_Label(v_GUI, "xs w" wResolution " Center gSettings_client2", Lang_Trans("m_general_borderless", 2), "settings_window borders", "hwnd.settings.remove_borders", slop,,, cButtons, vars.client.borderless)

	If vars.general.safe_mode
		Return

	EUI_Position(WinGetPos, , , &wCheck, &hCheck, "ahk_group poe_window")
	If (wCheck < vars.monitor.w || hCheck < vars.monitor.h)
	{
		Gui_Label(v_GUI, "Section ys" (fullscreen = "true" ? " x+" xMargin - Max(vars.settings.line1, 6) : "") " w" wPosition " Center", Lang_Trans("m_general_position",,, 1),,, V1Array(slop, slop, 0, 0))
		If (wCheck < vars.monitor.w)
		{
			DDL := V1Array()
			For index, val in V1Array("left", "center", "right")
				DDL.Push(Lang_Trans("m_general_pos" val))
			Gui_Label(v_GUI, "xp y+0 w" wDock " Center gSettings_client2", DDL[vars.client.docked], "settings_window position", "hwnd.settings.dock", V1Array(0, 0, slop, 0),,, cButtons)
			vars.ddl.dock := V1Map("cHWND", vars.hwnd.settings.dock, "current", DDL[vars.client.docked], "list", DDL.Clone(), "fSize", fSize, "color", cButtons)
		}
		Else Gui_Label(v_GUI, "xp y+0 w" wDock " Center", Lang_Trans("m_general_poscenter"), "settings_window position",, V1Array(0, 0, slop, 0),,, 0)

		If (hCheck < vars.monitor.h)
		{
			DDL := V1Array()
			For index, val in V1Array("top", "center", "bottom", "taskbar")
				DDL.Push(Lang_Trans("m_general_pos" val))
			Gui_Label(v_GUI, "x+0 yp w" wDock2 " Center gSettings_client2", DDL[vars.client.docked2], "settings_window position|", "hwnd.settings.dock2", V1Array(0, 0, 0, slop),,, cButtons)
			vars.ddl.dock2 := V1Map("cHWND", vars.hwnd.settings.dock2, "current", DDL[vars.client.docked2], "list", DDL.Clone(), "fSize", fSize, "color", cButtons)
		}
		Else Gui_Label(v_GUI, "x+0 yp w" wDock2 " Center", Lang_Trans("m_general_poscenter"), "settings_window position|",, V1Array(0, 0, 0, slop),,, 0)
	}

	If settings.general.FillerAvailable
	{
		width := (settings.general.ClientFillerTaskbar && (vars.client.w < vars.monitor.w) ? Max(wFiller, wTaskbar + wSplit) : Max(wFiller, wTaskbar)), ClientFiller := settings.general.ClientFiller
		taskbar := settings.general.ClientFillerTaskbar, split := settings.general.ClientFillerSplit
		Gui_Label(v_GUI, "Section xs w" width " Center gSettings_client2", Lang_Trans("m_general_screenfiller"), "settings_client filler", "hwnd.settings.ClientFiller", (!ClientFiller ? slop : V1Array(slop, slop, 0, 0)),,, cButtons, ClientFiller)

		width := (taskbar && (vars.client.w < vars.monitor.w) ? "wp-" wSplit : "wp")
		Gui_Label(v_GUI, (ClientFiller ? "" : "Hidden ") "xp y+0 " width " Center gSettings_client2", Lang_Trans("m_general_postaskbar"), "settings_client filler taskbar", "hwnd.settings.ClientFillerTaskbar", V1Array(0, 0, slop, (slop && (!taskbar || vars.client.w >= vars.monitor.w))),,, cButtons, taskbar)

		If taskbar && (vars.client.w < vars.monitor.w)
			Gui_Label(v_GUI, "x+0 yp w" wSplit " Center gSettings_client2", Lang_Trans("m_general_screenfiller", 2), "settings_client filler split", "hwnd.settings.ClientFillerSplit", V1Array(0, 0, 0, slop),,, cButtons, split)
	}

	If (vars.client.h0 / vars.client.w0 < (5/12))
	{
		settings.general.blackbars := LLK_IniRead("ini" vars.poe_version "\config.ini", "Settings", "black-bar compensation", 0)
		Gui_Label(v_GUI, "Section xs Center gSettings_client2", " " Lang_Trans("m_general_ultrawidebars") " ", "settings_black bars", "hwnd.settings.blackbars", slop,,, cButtons, vars.settings.blackbars_provisional)
	}
}

Settings_client2(cHWND := "")
{
	global vars, settings
	static char_wait := ""

	check := ErrorLevel := index := width := height := horizontal := vertical := input := ""
	state := ddl_state := ddl := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), update := vars.update
	If !V1InStr(check, "reset_resolution")
		ErrorLevel := !KeyWait("LButton")

	Switch
	{
		Case (check = "logfolder"):
		Run("explore " V1SubStr(vars.log.file_location, 1, V1InStr(vars.log.file_location, "\",, 0) - 1))

		Case V1InStr(check, "inputmethod_"):
		ErrorLevel := EUI_Status(IniWrite, (settings.general.input_method := control), "ini" vars.poe_version "\config.ini", "settings", "input method")
		LLKGui.Control("+cLime", cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("+cWhite", vars.hwnd.settings["inputmethod_" (control = 1 ? 2 : 1)])
		LLKGui.Control("movedraw", vars.hwnd.settings["inputmethod_" (control = 1 ? 2 : 1)])
		index := LLK_HasVal(vars.imagesearch.search, "runeshaping", 1)
		If !Blank(index)
		{
			If (settings.general.input_method = 2)
				vars.imagesearch.search[index] := "runeshaping2"
			Else vars.imagesearch.search[index] := "runeshaping"
			Settings_menu()
		}

		Case (check = "apply"):
		width := (LLK_ControlGet(vars.hwnd.settings.custom_width) > vars.monitor.w) ? vars.monitor.w : LLK_ControlGet(vars.hwnd.settings.custom_width)
		height := LLK_ControlGet(vars.hwnd.settings.custom_resolution)
		If !IsNumber(height) || !IsNumber(width)
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),,,,, "red")
			Return
		}
		horizontal := V1Array(), vertical := V1Array()
		For index, val in V1Array("left", "center", "right")
			horizontal.Push(Lang_Trans("m_general_pos" val))
		For index, val in V1Array("top", "center", "bottom", "taskbar")
			vertical.Push(Lang_Trans("m_general_pos" val))
		horizontal := LLK_HasVal(horizontal, LLK_ControlGet(vars.hwnd.settings.dock)), vertical := LLK_HasVal(vertical, LLK_ControlGet(vars.hwnd.settings.dock2))
		ErrorLevel := EUI_Status(IniWrite, (IsNumber(horizontal) ? horizontal : 2), "ini" vars.poe_version "\config.ini", "Settings", "window-position")
		ErrorLevel := EUI_Status(IniWrite, (IsNumber(vertical) ? vertical : 1), "ini" vars.poe_version "\config.ini", "Settings", "window-position vertical")
		ErrorLevel := EUI_Status(IniWrite, height, "ini" vars.poe_version "\config.ini", "Settings", "custom-resolution")
		ErrorLevel := EUI_Status(IniWrite, width, "ini" vars.poe_version "\config.ini", "Settings", "custom-width")
		ErrorLevel := EUI_Status(IniWrite, vars.settings.borderless_provisional, "ini" vars.poe_version "\config.ini", "settings", "remove window-borders")
		ErrorLevel := EUI_Status(IniWrite, vars.settings.blackbars_provisional, "ini" vars.poe_version "\config.ini", "Settings", "black-bar compensation")
		ErrorLevel := EUI_Status(IniWrite, vars.settings.active, "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
		Reload()
		ExitApp()

		Case (check = "blackbars"):
		vars.settings.blackbars_provisional := !vars.settings.blackbars_provisional
		LLKGui.Control("+c" (vars.settings.blackbars_provisional ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply)
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply_bar)

		Case V1RegExMatch(check, "i)custom_(width|resolution)|dock2{0,1}$"):
		If V1InStr("custom_resolution,dock2", check)
			If Blank(input := Gui_DropDownList(vars.ddl[check], LLK_WinGetPos(cHWND, "array"), "Center"))
				Return
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply)
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply_bar)

		Case (check = "reset_resolution"):
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.reset_resolution_bar, "LButton")
		{
			ErrorLevel := EUI_Status(IniWrite, vars.monitor.h, "ini" vars.poe_version "\config.ini", "Settings", "custom-resolution")
			ErrorLevel := EUI_Status(IniWrite, vars.monitor.w, "ini" vars.poe_version "\config.ini", "Settings", "custom-width")
			ErrorLevel := EUI_Status(IniWrite, vars.settings.active, "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
			Reload()
			ExitApp()
		}

		Case (check = "remove_borders"):
		state := (vars.settings.borderless_provisional := !vars.settings.borderless_provisional), ddl_state := LLK_ControlGet(vars.hwnd.settings.custom_resolution), ddl := V1Array()
		For key in vars.general.supported_resolutions
			If state && (key <= vars.monitor.h) || !state && (key < vars.monitor.h)
				ddl.InsertAt(1, key)
		If !LLK_HasVal(ddl, ddl_state)
			ddl_state := ddl.1
		vars.ddl.custom_resolution.list := ddl.Clone()
		LLKGui.Control("Text", vars.hwnd.settings.custom_resolution, ddl_state)
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply)
		LLKGui.Control("-Hidden", vars.hwnd.settings.apply_bar)
		LLKGui.Control("+c" (state ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)

		Case (check = "ClientFiller"):
		ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFiller := !settings.general.ClientFiller), "ini" vars.poe_version "\config.ini", "Settings", "client background filler")
		If !settings.general.ClientFiller
		{
			LLKGui.Destroy("ClientFiller")
			ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFillerTaskbar := 0), "ini" vars.poe_version "\config.ini", "Settings", "cover taskbar")
			ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFillerSplit := 0), "ini" vars.poe_version "\config.ini", "Settings", "split-screen mode")
		}
		Else
		{
			Gui_ClientFiller()
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		}
		Settings_menu("client")

		Case (check = "ClientFillerTaskbar"):
		ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFillerTaskbar := !settings.general.ClientFillerTaskbar), "ini" vars.poe_version "\config.ini", "Settings", "cover taskbar")
		If !settings.general.ClientFillerTaskbar
			ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFillerSplit := 0), "ini" vars.poe_version "\config.ini", "Settings", "split-screen mode")
		Gui_ClientFiller()
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		Settings_menu("client")

		Case (check = "ClientFillerSplit"):
		ErrorLevel := EUI_Status(IniWrite, (settings.general.ClientFillerSplit := !settings.general.ClientFillersplit), "ini" vars.poe_version "\config.ini", "Settings", "split-screen mode")
		LLKGui.Control("+c" (settings.general.ClientFillerSplit ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		Gui_ClientFiller()
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)

		Case !Blank(check):
		LLK_ToolTip("no action")
	}
}

Settings_cloneframes()
{
	global vars, settings
	static fSize := "", wDDL := "", wCoords := ""

	fWidth := changes := hwnd := label := corners := handle := cPos := wHeaders := ""
	hHeaders := hDDL := hCoords := xHeader := yHeader := wHeader := hHeader := copy := ""
	wList := hList := wMax := hDivider := yLast := hLast := xHeader1 := yHeader1 := ""
	wHeader1 := hHeader1 := DDL := xLast1 := yLast1 := wLast1 := hLast1 := hwnd_info := ""
	xInfo := yInfo := wInfo := hInfo := ""
	Init_cloneframes()
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, xMargin := settings.general.fWidth * 0.75, slop := settings.general.slop, cButtons := settings.general.cButtons
	fWidth := settings.general.fWidth, fHeight := settings.general.fHeight, xMax := x_anchor + vars.settings.min_width * fWidth

	If (changes := vars.help.settings["recentchanges clone-frames"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges clone-frames",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Clone-frames")

	If vars.general.MultiThreading && (vars.cloneframes.list.Count() > 1)
	{
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_clone_performance"))
		LLKGui.Font(v_GUI, "norm")

		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_active",,, 1) " ",,, V1Array(slop, 0, slop, 0))
		For index, val in V1Array("low", "normal", "high", "max")
			label := (index = 3 ? 20 : (index = 4 ? 30 : index * 5)), corners := (index = 4 ? V1Array(0, slop, 0, slop) : 0), handle .= "|" , Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_cloneframes2", label, "settings_cloneframes performance" handle, "hwnd.settings.performance_" index, corners,,, cButtons, V1Array((index = settings.cloneframes.speed), "White"))

		Gui_Label(v_GUI, "ys", " " Lang_Trans("m_clone_performance", 2,, 1) " ",,, V1Array(slop, 0, slop, 0))
		hwnd := Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center", 100,, "hwnd.settings.fps", V1Array(0, slop, 0, slop),,, 0)
		cPos := LLK_ControlGetPos(hwnd.back), xMax := Max(xMax, cPos.xMax)
	}

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_inventory"), Lang_Trans("m_screen_gamescreen")), fSize, &wHeaders, &hHeaders,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_ignore"), Lang_Trans("global_hide"), Lang_Trans("global_show")), fSize - 2, &wDDL, &hDDL)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_coordinates",,, 1), Lang_Trans("global_width") "/" Lang_Trans("global_height")), settings.general.fSize, &wCoords, &hCoords)
		wDDL := Max(wDDL, wHeaders)
	}

	LLKGui.Font(v_GUI, "bold underline")
	hwnd := LLKGui.Add(v_GUI, "Text", "xs Section  y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_clone_list"))
	LLKGui.Font(v_GUI, "norm")
	EUI_Position(ControlGetPos, &xHeader, &yHeader, &wHeader, &hHeader, hwnd)

	hwnd := Gui_Label(v_GUI, "ys", " " Lang_Trans("global_new",,, 1) " ",,, V1Array(slop, 0, slop, 0)), addPos := LLK_ControlGetPos(hwnd.back)
	Gui_Label(v_GUI, "ys x+0 w" xMax - x_anchor - (addPos.x - x_anchor + addPos.w),, "settings_cloneframes new",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)

	LLKGui.Font(v_GUI, "norm s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack ")
	hwnd1 := LLKGui.Add(v_GUI, "Button", "xp yp wp hp Hidden Default gSettings_cloneframes2 ", "ok")
	vars.hwnd.settings.name := hwnd, vars.hwnd.settings.add := hwnd1
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	copy := vars.cloneframes.list.Clone(), copy.Delete("settings_cloneframe"), LLK_PanelDimensions(copy, fSize, &wList, &hList,,,,, 1), wList := Max(wList, 12*fWidth)
	For cloneframe, val in vars.cloneframes.list
	{
		If (cloneframe = "settings_cloneframe")
			Continue

		Gui_Label(v_GUI, "Section xs w" wList " gSettings_cloneframes2", " " cloneframe, "settings_cloneframes toggle" handle, "hwnd.settings.enable_" cloneframe, V1Array(slop, 0, slop, 0),,, cButtons, val.enable)
		Gui_Label(v_GUI, "ys x+0 gSettings_cloneframes2", " " Lang_Trans("global_edit") " ", "settings_cloneframes edit" handle, "hwnd.settings.edit_" cloneframe, 0,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_cloneframes2", "x", "settings_cloneframes delete" handle, "hwnd.settings.del_" cloneframe,,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 w" fHeight,, "settings_cloneframes groups" handle, "hwnd.settings.group_" cloneframe, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp gSettings_cloneframes2 cBlack Center Limit1 Number ", val.group)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings["group_" cloneframe] := hwnd, handle .= "|"
	}

	If (vars.cloneframes.list.Count() = 1)
		Return

	If (1 = 2)
	{
		LLKGui.Add(v_GUI, "Progress", "Disabled Section BackgroundWhite x" xHeader + Max(wMax, wHeader) + xMargin " y" yHeader - 1 " w2 h" (hDivider := yLast + hLast - yHeader), 0)
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "Section ys BackgroundTrans", Lang_Trans("m_clone_hide"))
		LLKGui.Font(v_GUI, "norm s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Text", "ys hp 0x200 Border BackgroundTrans cLime gSettings_cloneframes2 ", " " Lang_Trans("global_" (settings.cloneframes.toggle = 1 ? "global" : "custom")) " ")
		hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
		vars.hwnd.settings.toggle := hwnd, vars.hwnd.help_tooltips["settings_cloneframes toggle-info"] := hwnd1, handle := ""
		LLKGui.Font(v_GUI, "s" settings.general.fSize)

		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs  Center w" wDDL " BackgroundTrans", Lang_Trans("global_inventory"))
		EUI_Position(ControlGetPos, &xHeader1, &yHeader1, &wHeader1, &hHeader1, hwnd)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		For key, val in (settings.cloneframes.toggle = 2 ? vars.cloneframes.list : V1Map("global", V1Map("inventory", settings.cloneframes.inventory)))
		{
			If (key = "settings_cloneframe")
				Continue
			DDL := V1Array(Lang_Trans("global_ignore"), Lang_Trans("global_hide"), Lang_Trans("global_show"))
			hwnd := LLKGui.Add(v_GUI, "Text", "xs wp h" settings.general.fHeight " Center 0x200 Border BackgroundTrans  gSettings_cloneframes2 cLime", DDL[val.inventory + 1])
			hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
			vars.ddl["inventory_" key] := V1Map("cHWND", hwnd, "current", DDL[val.inventory + 1], "list", DDL.Clone(), "fSize", fSize - 2, "color", vars.settings.cButtons)
			EUI_Position(ControlGetPos, &xLast1, &yLast1, &wLast1, &hLast1, hwnd)
			vars.hwnd.settings["inventory_" key] := hwnd, vars.hwnd.help_tooltips["settings_cloneframes toggle-modes" handle] := hwnd1, handle .= "|"
		}
		LLKGui.Font(v_GUI, "s" settings.general.fSize)

		LLKGui.Add(v_GUI, "Progress", "Disabled Section ys BackgroundWhite w2 h" yLast1 + hLast1 - (yHeader + hHeader) - settings.general.fHeight/4, 0)
		hwnd_info := LLKGui.Add(v_GUI, "Text", "Section ys Center  w" wDDL " BackgroundTrans", Lang_Trans("m_screen_gamescreen"))
		EUI_Position(ControlGetPos, &xInfo, &yInfo, &wInfo, &hInfo, hwnd_info)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		For key, val in (settings.cloneframes.toggle = 2 ? vars.cloneframes.list : V1Map("global", V1Map("gamescreen", settings.cloneframes.gamescreen)))
		{
			If (key = "settings_cloneframe")
				Continue

			DDL := V1Array(Lang_Trans("global_ignore"), Lang_Trans("global_hide"), Lang_Trans("global_show"))
			hwnd := LLKGui.Add(v_GUI, "Text", "xs wp h" settings.general.fHeight " Center 0x200 Border BackgroundTrans  gSettings_cloneframes2 cLime", DDL[val.gamescreen + 1])
			hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
			vars.ddl["gamescreen_" key] := V1Map("cHWND", hwnd, "current", DDL[val.gamescreen + 1], "list", DDL.Clone(), "fSize", fSize - 2, "color", vars.settings.cButtons)
			handle .= "|", vars.hwnd.settings["gamescreen_" key] := hwnd, vars.hwnd.help_tooltips["settings_cloneframes toggle-modes" handle] := hwnd1
		}

		If vars.poe_version
		{
			LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
			hwnd := LLKGui.Add(v_GUI, "Text", "Section xs x" xHeader1 - 1 " y+" settings.general.fWidth/2 " w" xInfo + wInfo - xHeader1 " hp 0x200 Center Border BackgroundTrans  gSettings_cloneframes2" (settings.cloneframes.closebutton_toggle ? " cLime" : " c" settings.general.cDisabled), " " Lang_Trans("m_clone_closetoggle") " ")
			hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
			vars.hwnd.settings.closebutton_toggle := hwnd, vars.hwnd.help_tooltips["settings_cloneframes close button toggle"] := hwnd1
		}
	}

	LLKGui.Font(v_GUI, "cAqua bold s" settings.general.fSize - 2)
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " w" xMax - x_anchor " BackgroundTrans", Lang_Trans("m_clone_town"))
	LLKGui.Font(v_GUI, "cWhite norm s" settings.general.fSize)

	LLKGui.Font(v_GUI, "bold underline")
	hwnd := LLKGui.Add(v_GUI, "Text", "xs Section x" x_anchor "  y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_clone_editing"))
	LLKGui.Font(v_GUI, "norm")

	vars.hwnd.settings.edit_text := hwnd
	colors := V1Array("3399FF", "FFFF00", "DC3220"), labels := V1Array(Lang_Trans("global_coordinates"), Lang_Trans("global_coordinates"), Lang_Trans("global_width") "/" Lang_Trans("global_height")), handle := ""
	For index, val in vars.lang.global_mouse
		Gui_Label(v_GUI, "ys" (index != 1 ? " x+0" : "") " w" 3*fWidth " Center cBlack", val, "settings_cloneframes corners" handle,, (index = 1 ? V1Array(slop, 0, slop, 0) : (index = 3 ? V1Array(0, slop, 0, slop) : 0)),,, colors[index]) , handle .= "|"

	For index, val in V1Array(V1Array(V1Array(vars.client.x + 4 - vars.monitor.x, "xSource"), V1Array(vars.client.y + 4 - vars.monitor.y, "ySource")), V1Array(V1Array(V1Round(vars.client.xc - 100), "xTarget"), V1Array(vars.client.y + 13 - vars.monitor.y, "yTarget")), V1Array(V1Array(200, "width"), V1Array(200, "height")))
	{
		Gui_Label(v_GUI, (index = 1 ? "Section " : "") "xs w" wCoords " Center c" colors[index], " " labels[index],,, V1Array(slop, 0, slop, 0))

		Gui_Label(v_GUI, "yp x+0 w" 4*fWidth,, "settings_cloneframes scroll" handle, "cloneframes.scroll." val.1.2,,,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "Hidden xp yp wp hp cBlack Number Right Limit4 gCloneframes_SettingsApply ", val.1.1)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings[val.1.2] := vars.cloneframes.scroll[val.1.2 "|"] := hwnd, handle .= "|"

		Gui_Label(v_GUI, "yp x+0 w" 4*fWidth,, "settings_cloneframes scroll" handle, "cloneframes.scroll." val.2.2, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "Hidden xp yp wp hp cBlack Number Right Limit4 gCloneframes_SettingsApply ", val.2.1)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings[val.2.2] := vars.cloneframes.scroll[val.2.2 "|"] := hwnd, handle .= "|"
	}

	Gui_Label(v_GUI, "Section ys", " " Lang_Trans("m_clone_scale",,, 1) " ",,, V1Array(slop, 0, slop, 0))

	Gui_Label(v_GUI, "yp x+0 w" 3.5*fWidth,, "settings_cloneframes scroll" handle, "cloneframes.scroll.xScale", V1Array(0, 0, 0, 0),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "Hidden xp yp wp hp cBlack Number Center Limit3 gCloneframes_SettingsApply ", 100)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.xScale := vars.cloneframes.scroll["xScale|"] := hwnd, handle .= "|"

	Gui_Label(v_GUI, "yp x+0 w" 3.5*fWidth,, "settings_cloneframes scroll" handle, "cloneframes.scroll.yScale", V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "Hidden xp yp wp hp cBlack Number Center Limit3 gCloneframes_SettingsApply ", 100)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.yScale := vars.cloneframes.scroll["yScale|"] := hwnd, handle .= "|"

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_opacity",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 w" fHeight " Center", 5, "settings_cloneframes scroll" handle,, V1Array(0, slop, 0, slop),,, 0)
	vars.hwnd.settings.opacity := vars.cloneframes.scroll.opacity := hwnd.text

	Gui_Label(v_GUI, "Section xs c" settings.general.cDisabled, " " Lang_Trans("global_save") " ",, "hwnd.settings.save", V1Array(slop, 0, slop, 0),,, cButtons)
	Gui_Label(v_GUI, "ys x+0 c" settings.general.cDisabled, " " Lang_Trans("global_discard") " ",, "hwnd.settings.discard", V1Array(0, slop, 0, slop),,, cButtons)
}

Settings_cloneframes2(cHWND)
{
	global vars, settings, json

	check := ErrorLevel := speed := input := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), name := vars.cloneframes.editing
	If !V1InStr(check, "del_")
		ErrorLevel := !KeyWait("LButton")

	If V1InStr(check, "performance_")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.cloneframes.speed := speed := control), "ini" vars.poe_version "\clone frames.ini", "settings", "performance")
		Loop 4
		{
			LLKGui.Control("+c" (A_Index = speed ? "Lime" : "White"), vars.hwnd.settings["performance_" A_Index])
			LLKGui.Control("movedraw", vars.hwnd.settings["performance_" A_Index])
		}
		settings.cloneframes.fps := 1000//vars.cloneframes.intervals[speed], Cloneframes_Thread(1, control)
	}
	Else If (check = "add")
		Cloneframes_SettingsAdd()
	Else If V1InStr(check, "edit_")
	{
		Cloneframes_SettingsRefresh(control)
		For key, hwnd in vars.hwnd.settings
			If V1InStr(key, "group_")
				LLKGui.Control("+Hidden", hwnd)
	}
	Else If V1InStr(check, "del_")
	{
		If vars.cloneframes.editing
		{
			LLK_ToolTip(Lang_Trans("m_clone_exitedit"), 1.5,,,, "red")
			Return
		}
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings["delbar_" control], "LButton", cHWND,, 500, "Red", vars.settings.cButtons)
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\clone frames.ini", control)
			Settings_menu("clone-frames"), Cloneframes_Thread() ;, Settings_ScreenChecksValid()
		}
		Else Return
	}
	Else If V1InStr(check, "group_")
	{
		ErrorLevel := EUI_Status(IniWrite, (vars.cloneframes.list[control].group := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\clone frames.ini", control, "group")
		Cloneframes_Thread()
	}
	Else If V1InStr(check, "enable_")
	{
		If vars.cloneframes.editing
		{
			LLK_ToolTip(Lang_Trans("m_clone_exitedit"), 1.5,,,, "red")
			LLKGui.Control("", cHWND, vars.cloneframes.list[control].enable)
			Return
		}
		ErrorLevel := EUI_Status(IniWrite, (vars.cloneframes.list[control].enable := !vars.cloneframes.list[control].enable), "ini" vars.poe_version "\clone frames.ini", control, "enable")
		LLKGui.Control("+c" (vars.cloneframes.list[control].enable ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		Init_cloneframes(), Cloneframes_Thread() ;, Settings_ScreenChecksValid()
		LLKGui.Control("+c" (!vars.cloneframes.enabled ? settings.general.cDisabled : "White"), vars.hwnd.settings["clone-frames"])
		LLKGui.Control("movedraw", vars.hwnd.settings["clone-frames"])
	}
	Else If (check = "toggle")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.cloneframes.toggle := (settings.cloneframes.toggle = 1 ? 2 : 1)), "ini" vars.poe_version "\clone frames.ini", "settings", "toggle")
		Settings_menu("clone-frames"), Cloneframes_Thread() ;, Settings_ScreenChecksValid()
	}
	Else If V1RegExMatch(check, "i)inventory_|gamescreen_")
	{
		If Blank(input := Gui_DropDownList(vars.ddl[check], LLK_WinGetPos(cHWND, "array"), "Center", 1)) || IsObject(input) && Blank(input.1 . input.2)
			Return

		vars.ddl[check].current := input.1
		If (control = "global")
			ErrorLevel := EUI_Status(IniWrite, input.2 - 1, "ini" vars.poe_version "\clone frames.ini", "settings", (V1InStr(check, "inventory") ? "inventory" : "gamescreen") " toggle")
		Else ErrorLevel := EUI_Status(IniWrite, input.2 - 1, "ini" vars.poe_version "\clone frames.ini", control, (V1InStr(check, "inventory") ? "inventory" : "gamescreen") " toggle")
	}
	Else If (check = "closebutton_toggle")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.cloneframes.closebutton_toggle := !settings.cloneframes.closebutton_toggle), "ini" vars.poe_version "\clone frames.ini", "settings", "close button toggle")
		Cloneframes_SettingsRefresh()
	}
	Else If (check = "save")
		Cloneframes_SettingsSave()
	Else If (check = "discard")
		Cloneframes_SettingsRefresh()
	Else If (check = "opacity")
	{
		vars.cloneframes.list[name].opacity := LLK_ControlGet(cHWND)
		If vars.general.MultiThreading
			StringSend("clone-edit=" json.dump(vars.cloneframes.list[name]))
	}
	Else LLK_ToolTip("no action")

	If V1InStr(check, "inventory_") || V1InStr(check, "gamescreen_")
		Init_cloneframes(), Cloneframes_Thread() ;, Settings_ScreenChecksValid()
}

Settings_donations()
{
	global vars, settings, JSON
	static last_update := "", live_list := "", patterns := V1Array(V1Array("000000", "F99619"), V1Array("000000", "F05A23"), V1Array("FFFFFF", "F05A23"), V1Array("Red", "FFFFFF")), placeholder := "these are placeholders, not actual donations:`ncouldn't download the list"

	donations_new := new_key := width0 := height0 := width := height := pos := ""
	If !vars.settings.donations
		vars.settings.donations := V1Map("Le Toucan", V1Array(1, V1Array("june 17, 2024:`ni have arrived. caw, caw")), "Lightwoods", V1Array(4, V1Array("december 23, 2015:`ni can offer you 2 exalted orbs for your mirror", "december 23, 2015:`nsince i'm feeling happy today, i'll give you some maps on top", "december 23, 2015:`n<necropolis map> 5 of these?")), "Average Redditor", V1Array(1, V1Array("june 18, 2024:`nbruh, just enjoy the game")), "Sanest Redditor", V1Array(3, V1Array("august 5, 2023:`nyassss keep making more powerful and intrusive tools so ggg finally bans all ahk scripts")), "ILoveLootsy", V1Array(2, V1Array("february 1, 2016:`ndang yo")))

	If !last_update || (last_update + 120000 < A_TickCount)
	{
		Try donations_new := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/misc/donations.json")
		If (V1SubStr(donations_new, 1, 1) . V1SubStr(donations_new, 0) = "{}")
			vars.settings.donations := JSON.load(donations_new), live_list := 1
	}

	last_update := A_TickCount, dimensions := V1Array("`n"), rearrange := V1Array()
	For key, val in vars.settings.donations
		If !val.0
			new_key := LLK_PanelDimensions(V1Array(V1StrReplace(key, "|")), settings.general.fSize, &width0, &height0,,,, 1), dimensions.Push(new_key), rearrange.Push(V1Array(key, new_key))
		Else dimensions.Push(key)

	For index, val in rearrange
	{
		If (val.1 != val.2)
			vars.settings.donations[val.2] := vars.settings.donations[val.1].Clone(), vars.settings.donations.Delete(val.1)
		vars.settings.donations[val.2].0 := 1
	}

	LLK_PanelDimensions(dimensions, settings.general.fSize - 2, &width, &height), columns := 4, slop := settings.general.slop, cButtons := settings.general.cButtons
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection, " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " more info ", "settings_donations howto",,,,, cButtons)
	vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/discussions/407")

	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ko-fi.com ", "settings_donations kofi",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://ko-fi.com/lailloken"

	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", "special thanks to these exiles who help me stay sane:")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	For key, val in vars.settings.donations
	{
		pos := (A_Index = 1) || !Mod(A_Index - 1, columns) ? "xs Section" : "ys"
		hwnd := LLKGui.Add(v_GUI, "Text", pos " Center Border  BackgroundTrans w" width " h" height " c" patterns[val.1].1 . (!V1InStr(key, "`n") ? " 0x200" : ""), V1StrReplace(key, "|"))
		hwnd := LLKGui.Add(v_GUI, "Progress", "xp+3 yp+3 wp-6 hp-6 Disabled  Background" patterns[val.1].2, 0)
		LLKGui.Add(v_GUI, "Progress", "xp-3 yp-3 wp+6 hp+6 Disabled Background" patterns[val.1].1, 0)
		vars.hwnd.help_tooltips["donation_" key] := hwnd
	}
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	If !live_list
		LLKGui.Add(v_GUI, "Text", "xs Section cAqua y+" vars.settings.spacing, placeholder)
}

Settings_exchange()
{
	global vars, settings
	static fSize := "", wExchange := "", wFont := "", wEnable := "", wBalance := "", wAsync := "", wName := "", wChange := "", wPercent := ""

	h := target_width := changes := hwnd := count := count1 := label := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, xMargin := settings.general.fWidth * 0.75, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight
	fWidth := settings.general.fWidth, cDisabled := settings.general.cdisabled

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_exchange_currency")), fSize, &wExchange, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_font",,, 1) " "), fSize, &wFont, &h,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_enable")), fSize, &wEnable, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_exchange_balance")), fSize, &wBalance, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_async_trade")), fSize, &wAsync, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_async_fullname")), fSize, &wName, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_async_minchange")), fSize, &wChange, &h)

		target_width := Max(wEnable + wExchange, wFont + 2*fHeight + 3*fWidth + wBalance)
		If (wEnable + wExchange < target_width)
			wExchange := target_width - wEnable
		Else wBalance := target_width - (wFont + 2*fHeight + 3*fWidth)

		target_width := Max(wEnable + wAsync, wName + wChange + 4*fWidth)
		If (wEnable + wAsync < target_width)
			wAsync := target_width - wEnable, wPercent := 4*fWidth
		Else wPercent := target_width - (wName + wChange)
	}
	If (changes := vars.help.settings["recentchanges vaal street"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges vaal street",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Vaal-Street")

	Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" wEnable " Center gSettings_exchange2", Lang_Trans("global_enable"), "settings_exchange enable", "hwnd.settings.enable", V1Array(slop, 0, (slop && !settings.features.exchange), 0),,, cButtons, settings.features.exchange)
	Gui_Label(v_GUI, "ys x+0" (settings.features.exchange ? " w" wExchange : " c" cDisabled), " " Lang_Trans("m_exchange_currency") " ", "settings_exchange enable|",, V1Array(0, slop, 0, (slop && !settings.features.exchange)))

	If settings.features.exchange
	{
		Gui_Label(v_GUI, "Section xs y+0 w" wFont " Center", Lang_Trans("global_font",,, 1),,, V1Array(0, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_exchange2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_exchange2", settings.exchange.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_exchange2", "+", "settings_font-size||", "hwnd.settings.font_plus",,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 w" wBalance " Center gSettings_exchange2", Lang_Trans("m_exchange_balance"), "settings_exchange graphs", "hwnd.settings.graphs", V1Array(0, 0, 0, slop),,, cButtons, settings.exchange.graphs)

		count := vars.exchange.transactions.Count(), count1 := 0
		For date, v_array in vars.exchange.transactions
			count1 += v_array.Count()

		If (count * count1)
			label := " " Lang_Trans("maptracker_logs") " " count " " Lang_Trans("global_day", (count > 1 ? 2 : 1)) ", " count1 " " Lang_Trans("global_trade", (count1 > 1 ? 2 : 1)) " " , Gui_Label(v_GUI, "Section xs", " " Lang_Trans("maptracker_logs",,, 1) " ",,, V1Array(slop, 0, slop, 0)) , Gui_Label(v_GUI, "ys x+0", " " count " " Lang_Trans("global_day", (count > 1 ? 2 : 1)) ", " count1 " " Lang_Trans("global_trade", (count1 > 1 ? 2 : 1)) " ",,,,,, 0) , Gui_Label(v_GUI, "ys x+0 gSettings_exchange2", " " Lang_Trans("global_delete") " ", "settings_exchange delete logs", "hwnd.settings.logs_delete", V1Array(0, slop, 0, slop),,, cButtons)
	}

	Gui_Label(v_GUI, "Section xs y+" 2*vars.settings.spacing " w" wEnable " Center gSettings_exchange2", Lang_Trans("global_enable"), "settings_exchange async enable", "hwnd.settings.async_enable", V1Array(slop, 0, (slop && !settings.features.async), 0),,, cButtons, settings.features.async)

	Gui_Label(v_GUI, "ys x+0" (settings.features.async ? " w" wAsync : " c" cDisabled), " " Lang_Trans("m_async_trade") " ", "settings_exchange async enable|",, V1Array(0, slop, 0, (slop && !settings.features.async)))
	If settings.features.async
		Gui_Label(v_GUI, "Section xs y+0 gSettings_exchange2 w" wName " Center", Lang_Trans("m_async_fullname"), "settings_exchange async name", "hwnd.settings.async_name", V1Array(0, 0, slop, 0),,, cButtons, settings.async.show_name) , Gui_Label(v_GUI, "ys x+0 w" wChange " Center", Lang_Trans("m_async_minchange")) , Gui_Label(v_GUI, "ys x+0 w" wPercent " Center gSettings_exchange2", settings.async.minchange "%", "settings_exchange async minchange", "hwnd.settings.minchange", V1Array(0, 0, 0, slop),,, cButtons, 1)
}

Settings_exchange2(cHWND)
{
	global vars, settings

	check := ErrorLevel := height := width := input := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)font_|logs_delete|minchange")
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.exchange := !settings.features.exchange), "ini" vars.poe_version "\config.ini", "features", "enable vaal street")
		If WinExist("ahk_id " vars.hwnd.exchange.main)
			Exchange("close")
		Settings_menu("exchange")
	}
	Else If (check = "graphs")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.exchange.graphs := !settings.exchange.graphs), "ini" vars.poe_version "\vaal street.ini", "settings", "show graphs")
		If vars.pics.exchange_trades.graph_day
			DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
		If vars.pics.exchange_trades.graph_week
			DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""
		If WinExist("ahk_id " vars.hwnd.exchange.main)
			Exchange()
		LLKGui.Control("+c" (settings.exchange.graphs ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "logs_delete")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings[check "_bar"], "LButton",,, 500, "Red", vars.settings.cButtons)
		{
			For key, hbm in vars.pics.exchange_trades
				DeleteObject(hbm)
			ErrorLevel := EUI_Status(DirDelete, "img\GUI\vaal street" vars.poe_version, 1)
			vars.pics.exchange_trades := V1Map(), vars.exchange.transactions := V1Map(), vars.exchange.date := 0
			ErrorLevel := EUI_Status(FileDelete, "ini" vars.poe_version "\vaal street log.ini")
			If WinExist("ahk_id " vars.hwnd.exchange.main)
				Exchange()
			Settings_menu("exchange")
		}
		Else Return

		If vars.pics.exchange_trades.graph_day
			DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
		If vars.pics.exchange_trades.graph_week
			DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.exchange.fSize := settings.general.fSize
			Else settings.exchange.fSize += (control = "minus") ? -1 : 1, settings.exchange.fSize := (settings.exchange.fSize < 6) ? 6 : settings.exchange.fSize
			LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.exchange.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.exchange.fSize, "ini" vars.poe_version "\vaal street.ini", "settings", "font-size")
		LLK_FontDimensions(settings.exchange.fSize, &height, &width), settings.exchange.fWidth := width, settings.exchange.fHeight := height

		If WinExist("ahk_id " vars.hwnd.exchange.main)
			Exchange()
	}
	Else If (check = "async_enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.async := !settings.features.async), "ini" vars.poe_version "\config.ini", "features", "enable async trade")
		If WinExist("ahk_id " vars.hwnd.async.main)
			AsyncTrade("close")
		If WinExist("ahk_id " vars.hwnd.async_logs.main)
			AsyncTradeLogs("close")
		Settings_menu("exchange")
	}
	Else If (check = "async_name")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.async.show_name := !settings.async.show_name), "ini" vars.poe_version "\vaal street.ini", "settings async trade", "show full name")
		If WinExist("ahk_id " vars.hwnd.async.main)
			AsyncTrade()
		If WinExist("ahk_id " vars.hwnd.async_logs.main)
			AsyncTradeLogs()
		LLKGui.Control("+c" (settings.async.show_name ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "minchange")
	{
		input := Gui_Slider(cHWND, V1Array(5, settings.async.minchange, 50), 20, V1Array("", "%"), 5)
		ErrorLevel := EUI_Status(IniWrite, (settings.async.minchange := input), "ini" vars.poe_version "\vaal street.ini", "settings async trade", "minimum price change")
	}
	Else LLK_ToolTip("no action")
}

Settings_general()
{
	global vars, settings
	static fSize := "", wTheme := "", wBlue := "", wGray := "", wChoc := "", wCustom := "", wContrast := ""

	changes := hwnd := hTheme := hGray := hBlue := hChoc := hCustom := hAnimations := ""
	parse := wDDL := hDDL := yCoord := width := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, cButtons := settings.general.cButtons, cButtons2 := settings.general.cButtons2, slop := settings.general.slop, dev := settings.general.dev
	fWidth := settings.general.fWidth, fHeight := settings.general.fHeight

	If (changes := vars.help.settings["recentchanges major changes"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes", 2) " ", "settings_recentchanges major changes",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " original wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki")

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_theme") " ", Lang_Trans("global_design") " "), fSize, &wTheme, &hTheme,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_gray"), Lang_Trans("global_new")), fSize, &wGray, &hGray)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_blue"), Lang_Trans("global_old")), fSize, &wBlue, &hBlue)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_choc"), Lang_Trans("global_fill")), fSize, &wChoc, &hChoc)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_custom")), fSize, &wCustom, &hCustom)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_contrast")), fSize, &wContrast, &hAnimations)

		If (wContrast < wCustom + 2*fHeight)
			wContrast := wCustom + 2*fHeight
		Else wCustom := wContrast - 2*fHeight
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_general_settings"))
	LLKGui.Font(v_GUI, "norm")

	multi := vars.general.MultiThreading
	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_multithreading", 3,, 1) " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_general2" (!settings.general.multithread_off && !multi ? " cFF8000" : (multi ? " cLime" : "")), " " Lang_Trans("global_multithreading") " ", "settings_multi-threading multi" (!settings.general.multithread_off && !multi ? " failed" : ""), "hwnd.settings.threads_0",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 gSettings_general2" (settings.general.multithread_off ? " cLime" : ""), " " Lang_Trans("global_multithreading", 2) " ", "settings_multi-threading single", "hwnd.settings.threads_1", V1Array(0, 1, 0, 1),,, cButtons)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("m_general_autoclose",,, 1) " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 w" 3 * fWidth " Center gSettings_general2", settings.general.kill.2, "settings_kill time", "hwnd.settings.kill_timeout", V1Array(0, 1, 0, 1),,, cButtons, settings.general.kill.1)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	If !vars.poe_version
		Gui_Label(v_GUI, "ys x+0 gSettings_general2", " " Lang_Trans("m_general_browser") " ", "settings_browser features", "hwnd.settings.browser",,,, cButtons, settings.features.browser)
	Gui_Label(v_GUI, "ys x+0 gSettings_general2", " " Lang_Trans("m_general_capslock") " ", "settings_capslock toggling", "hwnd.settings.capslock", V1Array(0, 1, 0, 1),,, cButtons, settings.general.capslock)

	;If dev
	;	Gui_Label(GUI, "Section xs gSettings_general2", " dev branch ",, "hwnd.settings.dev_env", 1,,, cButtons, settings.general.dev_env)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section x" vars.settings.x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys gSettings_general2", " " Lang_Trans("global_animations") " ", "settings_animations", "hwnd.settings.animations", 1,,, cButtons, settings.general.animations.enable)

	DDL := V1Array()
	Loop Files "data\*", "R"
		If (A_LoopFileName = "client.txt")
			parse := V1StrReplace(V1StrReplace(A_LoopFilePath, "data\"), "\client.txt"), DDL.Push(parse)
	If (dev || DDL.Count() > 1)
		LLK_PanelDimensions(ddl, fSize, &wDDL, &hDDL) , Gui_Label(v_GUI, "ys", " " Lang_Trans("m_general_language", 5) " ", "settings_lang language",, V1Array(1, 0, 1, 0)) , Gui_Label(v_GUI, "ys x+0 w" wDDL " Center gSettings_general2 cLime", settings.general.lang, "settings_lang translators", "hwnd.settings.language", V1Array(0, 1, 0, 1),,, cButtons) , vars.ddl.lang_select := V1Map("cHWND", vars.hwnd.settings.language, "current", settings.general.lang, "list", DDL.Clone(), "fSize", settings.general.fSize, "color", cButtons)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_general2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3 * fWidth " Center gSettings_general2", settings.general.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_general2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, 1, 0, 1),,, cButtons)

	Gui_Label(v_GUI, "ys gSettings_general2", " " Lang_Trans("m_general_menuwidget",,, 1) " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_general2", "–", "settings_font-size|||", "hwnd.settings.toolbar_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3 * fWidth " Center gSettings_general2", settings.general.sMenu, "settings_font-size||||", "hwnd.settings.toolbar_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_general2", "+", "settings_font-size|||||", "hwnd.settings.toolbar_plus", V1Array(0, 1, 0, 1),,, cButtons)

	Gui_Label(v_GUI, "Section xs w" wTheme " Center", Lang_Trans("global_theme"),,, V1Array(slop, 0, 0, 0))
	Gui_Label(v_GUI, "ys x+0 w" wGray " Center gSettings_general2", Lang_Trans("global_gray"), "settings_themes", "hwnd.settings.theme_gray",,,, cButtons, V1Array((settings.general.theme = "gray"), "White"))
	Gui_Label(v_GUI, "ys x+0 w" wBlue " Center gSettings_general2", Lang_Trans("global_blue"), "settings_themes|", "hwnd.settings.theme_blue",,,, cButtons, V1Array((settings.general.theme = "blue"), "White"))
	Gui_Label(v_GUI, "ys x+0 w" wChoc " Center gSettings_general2", Lang_Trans("global_choc"), "settings_themes||", "hwnd.settings.theme_choc",,,, cButtons, V1Array((settings.general.theme = "choc"), "White"))
	Gui_Label(v_GUI, "ys x+0 w" wCustom " Center gSettings_general2", Lang_Trans("global_custom"), "settings_themes custom", "hwnd.settings.theme_custom",,,, cButtons, V1Array((settings.general.theme = "custom"), "White"))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_general2",, "settings_themes color1", "hwnd.settings.themecolor_1",,, "push 000000", settings.general.themecustom1)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_general2",, "settings_themes color2", "hwnd.settings.themecolor_2", V1Array(0, slop, 0, 0),, "push 000000", settings.general.themecustom2)

	Gui_Label(v_GUI, "Section xs y+0 w" wTheme " Center", Lang_Trans("global_design"),,, V1Array(0, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wGray " Center gSettings_general2", Lang_Trans("global_new"), "settings_themes new", "hwnd.settings.slop1",,,, cButtons, V1Array(slop, "White"))
	Gui_Label(v_GUI, "ys x+0 w" wBlue " Center gSettings_general2", Lang_Trans("global_old"), "settings_themes old", "hwnd.settings.slop0",,,, cButtons, V1Array(!slop, "White"))
	Gui_Label(v_GUI, "ys x+0 w" wChoc " Center gSettings_general2", Lang_Trans("global_fill"), "settings_fill", "hwnd.settings.fill",,,, cButtons, settings.general.fill)
	Gui_Label(v_GUI, "ys x+0 w" wContrast " Center gSettings_general2", Lang_Trans("global_contrast"), "settings_contrast", "hwnd.settings.contrast", V1Array(0, 0, 0, slop),,, cButtons, settings.general.contrast)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_general_charleague"))
	LLKGui.Font(v_GUI, "norm")

	Settings_LeagueSelection(&yCoord, &width)
	If vars.log.file_location
		Settings_CharTracking("general", width, yCoord)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor . (vars.log.file_location ? " y+" vars.settings.spacing : " y" yCoord + vars.settings.spacing) " BackgroundTrans", Lang_Trans("global_troubleshoot") . Lang_Trans("global_colon"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys gSettings_WriteTest", " " Lang_Trans("m_general_start") " ", "settings_write permissions",, slop,,, cButtons)
	hwnd0 := LLKGui.Add(v_GUI, "Progress", "Disabled ys x+0 w8 hp Vertical Range0-700 BackgroundBlack cGreen ", 0)
	vars.hwnd.settings.bar_writetest := hwnd0
}

Settings_general2(cHWND := "")
{
	global vars, settings
	static char_wait := ""

	check := ErrorLevel := xWin := yWin := wWin := hWin := xMouse := yMouse := ""
	xPos := yPos := w := h := input := refresh_guide := font_height := font_width := ""
	height := width := theme := rgb := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), update := vars.update
	If !V1RegExMatch(check, "i)winbar|font_|toolbar_|kill_timeout")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	Switch check
	{
		Case "winbar":
			While GetKeyState("LButton", "P") ;dragging the window
			{
				EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_id " vars.hwnd.settings.main)
				MouseGetPos(&xMouse, &yMouse)
				While GetKeyState("LButton", "P")
				{
					LLK_Drag(wWin, hWin, &xPos, &yPos, 1,,, xMouse - xWin, yMouse - yWin)
					Sleep(15)
				}
				EUI_Position(WinGetPos, &xPos, &yPos, &w, &h, "ahk_id " vars.hwnd.settings.main)
				vars.settings.x := xPos, vars.settings.y := yPos, vars.general.drag := 0
				Return
			}
		Case "dev_env":
			ErrorLevel := EUI_Status(IniWrite, (settings.general.dev_env := !settings.general.dev_env), "ini" vars.poe_version "\config.ini", "Settings", "dev env")
			LLKGui.Control("+c" (settings.general.dev_env ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "kill_timeout":
			input := Gui_Slider(cHWND, V1Array(0, settings.general.kill.2, 10), 20)
			ErrorLevel := EUI_Status(IniWrite, (settings.general.kill.1 := Blank(input) ? 0 : input), "ini\config.ini", "Settings", "kill script") ;these are still split into 2 for back-compat
			ErrorLevel := EUI_Status(IniWrite, (settings.general.kill.2 := Blank(input) ? 0 : input), "ini\config.ini", "Settings", "kill-timeout")
			LLKGui.Control("+c" (input ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "browser":
			settings.features.browser := !settings.features.browser
			ErrorLevel := EUI_Status(IniWrite, settings.features.browser, "ini" vars.poe_version "\config.ini", "settings", "enable browser features")
			LLKGui.Control("+c" (settings.features.browser ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "capslock":
			ErrorLevel := EUI_Status(IniWrite, !settings.general.capslock, "ini" vars.poe_version "\config.ini", "settings", "enable capslock-toggling")
			ErrorLevel := EUI_Status(IniWrite, "general", "ini" vars.poe_version "\config.ini", "versions", "reload settings")
			Reload()
			ExitApp()
		Case "animations":
			ErrorLevel := EUI_Status(IniWrite, (settings.general.animations.enable := !settings.general.animations.enable), "ini\config.ini", "settings", "animations")
			LLKGui.Control("+c" (settings.general.animations.enable ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "language":
			If Blank(input := Gui_DropDownList(vars.ddl.lang_select, LLK_WinGetPos(cHWND, "array"), "Center",, "Center"))
				Return
			ErrorLevel := EUI_Status(IniWrite, "`"" input "`"", "ini" vars.poe_version "\config.ini", "settings", "language")
			ErrorLevel := EUI_Status(IniWrite, vars.settings.active, "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
			Reload()
			ExitApp()
		Case "fill":
			ErrorLevel := EUI_Status(IniWrite, (settings.general.fill := !settings.general.fill), "ini\config.ini", "settings", "fill panels")
			Settings_menu()
		Case "contrast":
			ErrorLevel := EUI_Status(IniWrite, (settings.general.contrast := !settings.general.contrast), "ini\config.ini", "settings", "high contrast")
			Settings_menu(), refresh_guide := 1
		Default:
			If V1InStr(check, "slop")
			{
				ErrorLevel := EUI_Status(IniWrite, (settings.general.slop := V1SubStr(check, 0)), "ini\config.ini", "settings", "rounded corners") ;store it globally, for both games
				Settings_menu()
			}
			Else If V1InStr(check, "threads_")
			{
				If (settings.general.multithread_off = control)
					Return
				ErrorLevel := EUI_Status(IniWrite, control, "ini\config.ini", "Settings", "disable multi-threading")
				ErrorLevel := EUI_Status(IniWrite, "general", "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
				Reload()
				ExitApp()
			}
			Else If V1InStr(check, "font_")
			{
				While GetKeyState("LButton", "P")
				{
					If (control = "minus")
						settings.general.fSize -= (settings.general.fSize > 6) ? 1 : 0
					Else If (control = "reset")
						settings.general.fSize := LLK_FontDefault()
					Else settings.general.fSize += 1
					LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.general.fSize)
					Sleep(150)
				}
				LLK_FontDimensions(settings.general.fSize, &font_height, &font_width), settings.general.fheight := font_height, settings.general.fwidth := font_width, settings.general.radius := Ceil((font_height - 2)/3)
				LLK_FontDimensions(settings.general.fSize - 4, &font_height, &font_width), settings.general.fheight2 := font_height, settings.general.fwidth2 := font_width, settings.general.radius2 := Ceil((font_height - 2)/3)
				ErrorLevel := EUI_Status(IniWrite, settings.general.fSize, "ini" vars.poe_version "\config.ini", "Settings", "font-size")
				For key, hbm in vars.pics.settings_lootfilter
					DeleteObject(hbm)
				vars.pics.settings_lootfilter := V1Map()
				Settings_menu("general")
			}
			Else If V1InStr(check, "toolbar_")
			{
				While GetKeyState("LButton", "P")
				{
					If (control = "minus")
						settings.general.sMenu -= (settings.general.sMenu > 10) ? 1 : 0
					Else If (control = "reset")
						settings.general.sMenu := Max(settings.general.fSize, 10)
					Else settings.general.sMenu += 1
					LLKGui.Control("text", vars.hwnd.settings.toolbar_reset, settings.general.sMenu)
					Sleep(150)
				}
				ErrorLevel := EUI_Status(IniWrite, settings.general.sMenu, "ini" vars.poe_version "\config.ini", "Settings", "menu-widget size")
				LLK_FontDimensions(settings.general.sMenu, &height, &width), settings.general.wMenu := width
				For key, hbm in vars.pics.radial.menu
					DeleteObject(hbm)
				vars.pics.radial.menu := V1Map()
			}
			Else If V1InStr(check, "theme_")
			{
				If (vars.system.click = 2)
				{
					ErrorLevel := EUI_Status(IniWrite, (settings.general["themecustom1"] := settings.general.themes.custom.1 :=  settings.general.themes[control].1), "ini\config.ini", "settings", "custom color 1")
					ErrorLevel := EUI_Status(IniWrite, (settings.general["themecustom2"] := settings.general.themes.custom.2 :=  settings.general.themes[control].2), "ini\config.ini", "settings", "custom color 2")
				}
				Else ErrorLevel := EUI_Status(IniWrite, (settings.general.theme := theme := control), "ini\config.ini", "settings", "theme")
			}
			Else If V1InStr(check, "themecolor_")
			{
				If (vars.system.click = 2)
					rgb := settings.general["themecustom" control "_default"]
				Else If Blank(rgb := RGB_Picker(settings.general["themecustom" control]))
					Return
				ErrorLevel := EUI_Status(IniWrite, (settings.general.theme := "custom"), "ini\config.ini", "settings", "theme")
				ErrorLevel := EUI_Status(IniWrite, "`"" (settings.general["themecustom" control] := settings.general.themes.custom[control] := rgb) "`"", "ini\config.ini", "settings", "custom color " control)
			}
			Else LLK_ToolTip("no action")

			If V1InStr(check, "theme")
			{
				settings.general.cButtons := settings.general.themes[settings.general.theme].1, settings.general.cButtons2 := settings.general.themes[settings.general.theme].2
				settings.general.cDisabled := RGB_Middle(settings.general.cButtons,, 1), Settings_menu(), refresh_guide := 1
			}
	}
	If refresh_guide && LLK_Overlay(vars.hwnd.leveltracker.main, "check")
		Leveltracker_Progress(1)
}

Settings_hotkeys()
{
	global vars, settings
	static fSize := "", wHotkeys := "", wHotkeys2 := "", wMovekey := "", wCtrl := ""

	hHotkeys := hHotkeys2 := hMovekey := hCtrl := changes := hwnd := hwnd0 := movekey := ""
	handle := ""
	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_hotkeys_omnikey_new",,, 1), Lang_Trans("m_hotkeys_widget",,, 1), Lang_Trans("m_hotkeys_menukey",,, 1), Lang_Trans("m_hotkeys_restartkey",,, 1)), fSize, &wHotkeys, &hHotkeys)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_hotkeys_omnikey_new",,, 1) " 2"), fSize, &wHotkeys2, &hHotkeys2)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_hotkeys_movekey",,, 1)), fSize, &wMovekey, &hMovekey)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_ctrl"), Lang_Trans("global_alt")), fSize, &wCtrl, &hCtrl), wCtrl := Max(wCtrl, 4*settings.general.fWidth)
	}

	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, wEdits := 2*wCtrl, slop := settings.general.slop, cButtons := settings.general.cButtons, radius := settings.general.radius
	vars.settings.tabblock_provisional := settings.hotkeys.tabblock, vars.settings.emergencykey_ctrl_provisional := settings.hotkeys.emergencykey_ctrl, vars.settings.emergencykey_alt_provisional := settings.hotkeys.emergencykey_alt
	fWidth := settings.general.fWidth, fHeight := settings.general.fHeight, spacing := vars.settings.spacing, rebound_c := settings.hotkeys.rebound_c

	If (changes := vars.help.settings["recentchanges hotkeys"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges hotkeys",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website",,,,, cButtons), vars.URLs := V1Map((hwnd.text), "https://www.autohotkey.com/docs/v2/KeyList.htm")
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: format ", "settings_website|",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/Hotkeys.htm"

	If !vars.client.stream || settings.features.leveltracker
	{
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_hotkeys_settings"))
		hwnd0 := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
		LLKGui.Font(v_GUI, "norm")
		vars.hwnd.help_tooltips["settings_hotkeys ingame-keybinds"] := hwnd0
	}

	If !vars.client.stream
		Gui_Label(v_GUI, "Section xs gSettings_hotkeys2", " " Lang_Trans("m_hotkeys_ckey2") " ",, "hwnd.settings.rebound_c", slop,, (rebound_c ? "insert 00FFFF" : ""), cButtons, rebound_c)

	If (settings.features.leveltracker * settings.leveltracker.fade * settings.leveltracker.fade_hover)
	{
		Gui_Label(v_GUI, "Section xs w" Max(wMovekey, wHotkeys, (rebound_c ? wHotkeys2 : 0)) " Right", Lang_Trans("m_hotkeys_movekey",,, 1) " ", "settings_hotkeys movekey",, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_hotkeys formatting",, V1Array(0, slop, 0, slop),,, "0x01000000")
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp gSettings_hotkeys2  cBlack", settings.hotkeys.movekey)
		vars.hwnd.settings.movekey := hwnd, movekey := 1
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_hotkeys_settings", 2))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Hidden ys gSettings_hotkeys2 cRed", " " Lang_Trans("global_restart", 2) " ",, V1Array("hwnd.settings.apply", "_bar"), slop,, "push FF0000", cButtons)
	LLKGui.Add(v_GUI, "Text", "xp yp wp hp BackgroundTrans", "")
	width := (rebound_c ? Max(wHotkeys, wHotkeys2, (movekey ? wMovekey : 0)) : Max(wHotkeys, (movekey ? wMovekey : 0)))

	Gui_Label(v_GUI, "Section xs w" width " Right", Lang_Trans("m_hotkeys_omnikey_new",,, 1) " ", "settings_hotkeys omnikey-info",, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_hotkeys formatting|",,,,, "0x01000000")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_hotkeys2", settings.hotkeys.omnikey)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	Gui_Label(v_GUI, "ys x+0 cFF8000", " " Lang_Trans("m_hotkeys_exclusive") " ", "settings_hotkeys omniblock",, V1Array(0, slop, 0, slop),,, 0)
	vars.hwnd.settings.omnikey := hwnd

	If rebound_c
	{
		Gui_Label(v_GUI, "Section xs w" Max(wHotkeys, wHotkeys2, (movekey ? wMovekey : 0)) " Right", Lang_Trans("m_hotkeys_omnikey_new",,, 1) " 2 ", "settings_hotkeys omnikey2",, V1Array(slop, 0, slop, 0),, (rebound_c ? "insert 00FFFF" : ""))
		Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_hotkeys formatting||",,,, (rebound_c ? "insert 00FFFF" : ""), "0x01000000")
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_hotkeys2", settings.hotkeys.omnikey2)
		vars.hwnd.settings.omnikey2 := hwnd
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		Gui_Label(v_GUI, "ys x+0 cFF8000", " " Lang_Trans("m_hotkeys_exclusive") " ", "settings_hotkeys omniblock|",, V1Array(0, slop, 0, slop),, (rebound_c ? "insert 00FFFF" : ""), 0)
	}

	Gui_Label(v_GUI, "Section xs w" width " Right", Lang_Trans("m_hotkeys_widget",,, 1) " ", "settings_hotkeys tab",, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_hotkeys formatting|||",,,,, "0x01000000")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_hotkeys2", settings.hotkeys.tab)
	vars.hwnd.settings.tab := hwnd
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	Gui_Label(v_GUI, "ys x+0 gSettings_hotkeys2", " " Lang_Trans("m_hotkeys_exclusive") " ", "settings_hotkeys omniblock||", "hwnd.settings.tabblock", V1Array(0, slop, 0, slop),,, cButtons, vars.settings.tabblock_provisional)
	Gui_Label(v_GUI, "Section xs w" width " Right", Lang_Trans("m_hotkeys_menukey",,, 1) " ", "settings_hotkeys menu-widget alternative",, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_hotkeys formatting||||",, V1Array(0, slop, 0, slop),,, "0x01000000")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp  gSettings_hotkeys2 cBlack", settings.hotkeys.menuwidget)
	vars.hwnd.settings.menuwidget := hwnd
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	Gui_Label(v_GUI, "Section xs w" width " h" 2*settings.general.fHeight - 2 " Right 0x200", Lang_Trans("m_hotkeys_restartkey",,, 1) " ", "settings_hotkeys restart",, V1Array(slop, 0, slop, 0), radius)
	For index, val in V1Array("ctrl", "alt")
		Gui_Label(v_GUI, (index = 1 ? "Section " : "") "ys x+0 w" wCtrl " Center gSettings_hotkeys2", Lang_Trans("global_" val), "settings_hotkeys modifiers" handle, "hwnd.settings.emergencykey_" val, V1Array(0, (slop && index = 2), 0, 0),,, cButtons, settings.hotkeys["emergencykey_" val]), handle .= "|"
	Gui_Label(v_GUI, "xs y+0 w" wEdits,, "settings_hotkeys formatting|||||",, V1Array(0, 0, 0, slop),,, "0x01000000")
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp  gSettings_hotkeys2 cBlack", settings.hotkeys.emergencykey)
	vars.hwnd.settings.emergencykey := hwnd
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
}

Settings_hotkeys2(cHWND)
{
	global vars, settings

	xControl := yControl := wControl := hControl := v_hotkey := x := y := w := ""
	ErrorLevel := menuwidget := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), keycheck := V1Map()
	If (check = 0)
		check := A_GuiControl

	settings.hotkeys.omnikey := LLK_ControlGet(vars.hwnd.settings.omnikey)
	settings.hotkeys.omnikey2 := LLK_ControlGet(vars.hwnd.settings.omnikey2)
	settings.hotkeys.tab := LLK_ControlGet(vars.hwnd.settings.tab), settings.hotkeys.tabblock := vars.settings.tabblock_provisional
	settings.hotkeys.emergencykey := LLK_ControlGet(vars.hwnd.settings.emergencykey)
	settings.hotkeys.emergencykey_ctrl := vars.settings.emergencykey_ctrl_provisional, settings.hotkeys.emergencykey_alt := vars.settings.emergencykey_alt_provisional

	Switch check
	{
		Case "rebound_c":
			settings.hotkeys.rebound_c := !settings.hotkeys.rebound_c
			Settings_menu("hotkeys", 1)
		Case "tabblock":
			vars.settings.tabblock_provisional := !vars.settings.tabblock_provisional
			LLKGui.Control("+c" (vars.settings.tabblock_provisional ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "emergencykey_ctrl":
			vars.settings[check "_provisional"] := !vars.settings[check "_provisional"]
			LLKGui.Control("+c" (vars.settings[check "_provisional"] ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "emergencykey_alt":
			vars.settings[check "_provisional"] := !vars.settings[check "_provisional"]
			LLKGui.Control("+c" (vars.settings[check "_provisional"] ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "apply":
			If settings.hotkeys.rebound_c && Blank(LLK_ControlGet(vars.hwnd.settings.omnikey2))
			{
				EUI_Position(WinGetPos, &xControl, &yControl, &wControl, &hControl, "ahk_id " vars.hwnd.settings.omnikey2)
				LLK_ToolTip(Lang_Trans("m_hotkeys_error", 4), 3, xControl + wControl, yControl,, "red")
				Return
			}
			For index, val in V1Array("omnikey", "omnikey2", "tab", "emergencykey", "movekey", "menuwidget")
			{
				If !vars.hwnd.settings[val]
					Continue
				v_hotkey := LLK_ControlGet(vars.hwnd.settings[val])

				If !GetKeyVK(v_hotkey) && !(Blank(v_hotkey) && val = "menuwidget") || Blank(v_hotkey) && (val != "menuwidget")
				{
					EUI_Position(WinGetPos, &x, &y, &w, , "ahk_id " vars.hwnd.settings[val])
					LLK_ToolTip(Lang_Trans("m_hotkeys_error"),, x + w, y,, "red")
					Return
				}

				If keycheck[(LLK_ControlGet(vars.hwnd.settings[val "_ctrl"]) ? "^" : "") . (LLK_ControlGet(vars.hwnd.settings[val "_alt"]) ? "!" : "") . v_hotkey]
				{
					LLK_ToolTip(Lang_Trans("m_hotkeys_error", 2), 1.5,,,, "red")
					Return
				}
				If !Blank(v_hotkey)
					keycheck[(LLK_ControlGet(vars.hwnd.settings[val "_ctrl"]) ? "^" : "") . (LLK_ControlGet(vars.hwnd.settings[val "_alt"]) ? "!" : "") . v_hotkey] := 1
			}
			ErrorLevel := EUI_Status(IniWrite, "`"" settings.hotkeys.rebound_c "`"", "ini" vars.poe_version "\hotkeys.ini", "settings", "c-key rebound")

			ErrorLevel := EUI_Status(IniWrite, "`"" LLK_ControlGet(vars.hwnd.settings.omnikey) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "omni-hotkey")
			ErrorLevel := EUI_Status(IniWrite, "`"" LLK_ControlGet(vars.hwnd.settings.omnikey2) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "omni-hotkey2")

			ErrorLevel := EUI_Status(IniWrite, "`"" LLK_ControlGet(vars.hwnd.settings.tab) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "tab replacement")
			ErrorLevel := EUI_Status(IniWrite, "`"" vars.settings.tabblock_provisional "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "block tab-key's native function")

			If vars.hwnd.settings.movekey
				ErrorLevel := EUI_Status(IniWrite, "`"" LLK_ControlGet(vars.hwnd.settings.movekey) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "move-key")

			ErrorLevel := EUI_Status(IniWrite, "`"" LLK_ControlGet(vars.hwnd.settings.emergencykey) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "emergency hotkey")
			ErrorLevel := EUI_Status(IniWrite, "`"" vars.settings.emergencykey_ctrl_provisional "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "emergency key ctrl")
			ErrorLevel := EUI_Status(IniWrite, "`"" vars.settings.emergencykey_alt_provisional "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "emergency key alt")

			ErrorLevel := EUI_Status(IniWrite, "`"" ((menuwidget := LLK_ControlGet(vars.hwnd.settings.menuwidget)) = "" ? "blank" : menuwidget) "`"", "ini" vars.poe_version "\hotkeys.ini", "hotkeys", "menu-widget alternative")

			ErrorLevel := EUI_Status(IniWrite, "hotkeys", "ini" vars.poe_version "\config.ini", "versions", "reload settings")
			ErrorLevel := !KeyWait("LButton")
			Reload()
			ExitApp()
	}
	LLKGui.Control("-Hidden", vars.hwnd.settings.apply)
	LLKGui.Control("-Hidden", vars.hwnd.settings.apply_bar)
}

Settings_iteminfo()
{
	global vars, settings
	static fSize := "", wActive := "", wReset := "", wDesired := "", wUndesired := "", wActivation := "", wTier := ""

	hwnd := hActive := hReset := hDesired := hUndesired := hActivation := hTier := handle := ""
	stats := parse := color := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, profile := settings.iteminfo.profile, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons
	fHeight := settings.general.fHeight, fWidth := settings.general.fWidth

	If (settings.general.lang_client = "unknown")
	{
		Settings_unsupported()
		Return
	}

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_iteminfo2", " " Lang_Trans("global_enable") " ", "settings_iteminfo enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.iteminfo)

	If settings.features.iteminfo && vars.help.settings["recentchanges item-info"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges item-info",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Item-info")

	If !settings.features.iteminfo
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_active",,, 1), Lang_Trans("global_name",,, 1)), fSize, &wActive, &hActive)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_iteminfo_profiles", 3)), fSize, &wReset, &hReset)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_iteminfo_desired")), fSize, &wDesired, &hDesired)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_iteminfo_undesired")), fSize, &wUndesired, &hUndesired)
		If (wDesired + wUndesired > wReset)
			wReset := wDesired + wUndesired
		Else While (wDesired + wUndesired < wReset)
			wUndesired += 1

		LLK_PanelDimensions(V1Array(Lang_Trans("global_activation",,, 1), Lang_Trans("m_iteminfo_modbars",,, 1), Lang_Trans("m_iteminfo_affixinfo",,, 1)), fSize, &wActivation, &hActivation)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_tier"), Lang_Trans("global_ilvl")), settings.general.fSize, &wTier, &hTier)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_iteminfo_profiles"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs w" wActive " Center", Lang_Trans("global_active",,, 1),,, V1Array(slop, 0, 0, 0))
	Loop 5
		handle .= "|" , Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_iteminfo2", A_Index, "settings_iteminfo profiles" handle, "hwnd.settings.profile_" A_Index, V1Array(0, (A_Index = 5 && slop), 0, 0),,, cButtons, V1Array((settings.iteminfo.profile = A_Index), "White"))

	Gui_Label(v_GUI, "xs y+0 w" wActive " Center", Lang_Trans("global_name",,, 1),,, V1Array(0, 0, slop, 0))
	Gui_Label(v_GUI, "yp x+0 w" 5*fHeight,, "settings_iteminfo profile name",, V1Array(0, 0, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack gSettings_iteminfo2 ", settings.iteminfo["profile_name" profile])
	hwnd1 := LLKGui.Add(v_GUI, "Button", "Hidden xp yp wp hp Default  gSettings_iteminfo2", "ok")
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.profile_name := hwnd, vars.hwnd.settings.ok_button := hwnd1

	Gui_Label(v_GUI, "ys w" wReset " Center", Lang_Trans("m_iteminfo_profiles", 3,, 1),,, V1Array(slop, slop, 0, 0))
	Gui_Label(v_GUI, "xp y+0 w" wDesired " Center gSettings_iteminfo2", Lang_Trans("m_iteminfo_desired"), "settings_iteminfo reset", "hwnd.settings.desired", V1Array(0, 0, slop, 0),,, cButtons)
	Gui_Label(v_GUI, "yp x+0 w" wUndesired " Center gSettings_iteminfo2", Lang_Trans("m_iteminfo_undesired"), "settings_iteminfo reset|", "hwnd.settings.undesired", V1Array(0, 0, 0, slop),,, cButtons)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs y+" vars.settings.spacing " h" settings.general.fHeight " 0x200 Section Center BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs w" wActivation " Center", Lang_Trans("global_activation",,, 1),,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_toggle") " ", "settings_iteminfo toggle", "hwnd.settings.activation_toggle",,,, cButtons, V1Array((settings.iteminfo.activation = "toggle"), "White"))
	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_hold") " ", "settings_iteminfo hold", "hwnd.settings.activation_hold",,,, cButtons, V1Array((settings.iteminfo.activation = "hold"), "White"))
	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_shiftclick") " ", "settings_iteminfo shift-click", "hwnd.settings.trigger", V1Array(0, slop, 0, slop),,, cButtons, settings.iteminfo.trigger)

	Gui_Label(v_GUI, "Section xs w" wActivation " Center", Lang_Trans("m_iteminfo_modbars",,, 1),,, V1Array(slop, 0, slop, 0))

	If vars.poe_version
		For index, val in V1Array("tier", "global", "ilevel")
			Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_" (index = 3 ? "ilvl" : val)) " ", "settings_iteminfo modbars " val, "hwnd.settings.roll_range" index,,,, cButtons, V1Array((settings.iteminfo.roll_range = index), "White"))

	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_hide", 2) " ", "settings_iteminfo modrolls", "hwnd.settings.modrolls", V1Array(0, slop, 0, slop),,, cButtons, settings.iteminfo.modrolls)

	Gui_Label(v_GUI, "Section xs w" wActivation " Center", Lang_Trans("m_iteminfo_affixinfo",,, 1),,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_icon") " ", "settings_iteminfo affix-info icon", "hwnd.settings.affixinfo_1",,,, cButtons, V1Array((settings.iteminfo.affixinfo = 1), "White"))

	If vars.poe_version
		For key, val in V1Map(0, "", 2, "ilvl", 3, "maxtier")
			If key
				Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans((key = 2 ? "global_" : "m_iteminfo_") val) " ", "settings_iteminfo affix-info " (key = 3 ? "max tier" : val), "hwnd.settings.affixinfo_" key ,,,, cButtons, V1Array((settings.iteminfo.affixinfo = key), "White"))

	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_off") " ", "settings_iteminfo affix-info off", "hwnd.settings.affixinfo_0", V1Array(0, slop, 0, slop),,, cButtons, V1Array((settings.iteminfo.affixinfo = 0), "White"))

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	If !stats
		Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("m_iteminfo_basestats") " ", "settings_iteminfo base-info", "hwnd.settings.itembase",,,, cButtons, settings.iteminfo.itembase)

	If vars.poe_version
		Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("m_iteminfo_qualscaling") " ", "settings_iteminfo quality scaling", "hwnd.settings.qual_scaling", V1Array(0, 1, 0, 1),,, cButtons, settings.iteminfo.qual_scaling)
	Else Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("m_iteminfo_stattrack") " ", "settings_iteminfo league-start", "hwnd.settings.compare", V1Array(0, 1, 0, 1),,, cButtons, settings.iteminfo.compare)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center BackgroundTrans y+" vars.settings.spacing, Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_font") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_iteminfo2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_iteminfo2", settings.iteminfo.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_iteminfo2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Loop 2
		Gui_Label(v_GUI, (A_Index = 1 ? "Section xs" : "ys x+0"), " " (A_Index = 1 ? Lang_Trans("global_global") : Lang_Trans("m_iteminfo_iclass")) " ",,, V1Array((slop && A_Index = 1), 0, (slop && A_Index = 1), 0)) , Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_iteminfo2",, "settings_iteminfo marking " (A_Index = 1 ? "global" : "class"), "hwnd.settings.marking_desired" (A_Index = 1 ? "" : "_class"),,, "push 000000", settings.iteminfo.colors_marking[A_Index + A_Index//2]) , Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_iteminfo2",, "settings_iteminfo marking " (A_Index = 1 ? "global" : "class") "|", "hwnd.settings.marking_undesired" (A_Index = 1 ? "" : "_class"),,, "push 000000", settings.iteminfo.colors_marking[A_Index + A_Index//2 + 1])

	Gui_Label(v_GUI, "ys x+0 gSettings_iteminfo2", " " Lang_Trans("global_override") " ", "settings_iteminfo override", "hwnd.settings.override", V1Array(0, slop, 0, slop),,, cButtons, settings.iteminfo.override)

	Gui_Label(v_GUI, "Section xs w" wTier " Center", Lang_Trans("global_tier"), "settings_iteminfo item-tier",, V1Array(slop, 0, (settings.iteminfo.affixinfo != 2 && slop), 0)), handle := ""
	Loop 8
		parse := (A_Index = 1 ? 7 : A_Index - 2), handle .= "|" , Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center cBlack gSettings_iteminfo2", (A_Index = 1 ? Lang_Trans("m_iteminfo_fractured") : (A_Index = 2 ? "#" : parse)), "settings_iteminfo item-tier" handle, "hwnd.settings.tier_" parse, (A_Index = 8 ? V1Array(0, slop, 0, slop) : 0),, "push 000000", settings.iteminfo.colors_tier[parse])

	If (settings.iteminfo.affixinfo = 2)
	{
		Gui_Label(v_GUI, "Section xs y+0 w" wTier " Center", Lang_Trans("global_ilvl"), "settings_iteminfo item-level",, V1Array(0, 0, slop, 0)), handle := ""
		Loop 8
			color := (settings.iteminfo.colors_ilvl[A_Index] = "ffffff") && (A_Index = 1) ? "Red" : "Black", handle .= "|" , Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_iteminfo2 c" color, settings.iteminfo.ilevels[A_Index], "settings_iteminfo item-level" handle, "hwnd.settings.ilvl_" A_Index, (A_Index = 8 ? V1Array(0, 0, 0, slop) : 0),, "push 000000", settings.iteminfo.colors_ilvl[A_Index])
	}
}

Settings_iteminfo2(cHWND)
{
	global vars, settings

	check := ErrorLevel := profile := input := edited := parse := key := height := ""
	width := previous := v_type := picked_rgb := color := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "font_|^(un){0,1}desired$")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.iteminfo := !settings.features.iteminfo), "ini" vars.poe_version "\config.ini", "Features", "enable item-info")
		If WinExist("ahk_id " vars.hwnd.iteminfo.main)
			LLK_Overlay(vars.hwnd.iteminfo.main, "destroy")
		Settings_menu("item-info")
		If vars.general.MultiThreading
			StringSend("iteminfo=" settings.features.iteminfo)
		Return
	}
	Else If (check = "profile_name")
	{
		profile := settings.iteminfo.profile, input := LLK_ControlGet(cHWND), edited := (settings.iteminfo["profile_name" profile] != input)
		LLKGui.Control("+c" (edited ? "Red" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "ok_button")
	{
		profile := settings.iteminfo.profile
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.iteminfo["profile_name" profile] := LLK_ControlGet(vars.hwnd.settings.profile_name)) "`"", "ini" vars.poe_version "\item-checker.ini", "settings", "profile " profile " name")
		LLKGui.Control("+cBlack", vars.hwnd.settings.profile_name)
		LLKGui.Control("movedraw", vars.hwnd.settings.profile_name)
	}
	Else If V1InStr(check, "profile_")
	{
		LLKGui.Control("+cWhite", vars.hwnd.settings["profile_" settings.iteminfo.profile])
		LLKGui.Control("movedraw", vars.hwnd.settings["profile_" settings.iteminfo.profile])
		LLKGui.Control("+cLime", vars.hwnd.settings[check])
		LLKGui.Control("movedraw", vars.hwnd.settings[check])
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.profile := control), "ini" vars.poe_version "\item-checker.ini", "settings", "current profile")
		Init_iteminfo()
		LLKGui.Control("", vars.hwnd.settings.profile_name, settings.iteminfo["profile_name" settings.iteminfo.profile])
	}
	Else If (check = "desired")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.delbar_desired, "LButton", cHWND,, 500, "Red", vars.settings.cButtons)
		{
			parse := EUI_Value(EUI_ReadIni, "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile)
			Loop Parse parse, "`n"
			{
				key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1)
				If V1InStr(key, "highlight")
					ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, key)
			}
			Init_iteminfo()
		}
		Else Return
	}
	Else If (check = "undesired")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.delbar_undesired, "LButton", cHWND,, 500, "Red", vars.settings.cButtons)
		{
			parse := EUI_Value(EUI_ReadIni, "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile)
			Loop Parse parse, "`n"
			{
				key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1)
				If V1InStr(key, "blacklist")
					ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, key)
			}
			Init_iteminfo()
		}
		Else Return
	}
	Else If V1InStr(check, "activation_")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.activation := control), "ini" vars.poe_version "\item-checker.ini", "Settings", "activation")
		LLKGui.Control("+cLime", cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("+cWhite", vars.hwnd.settings["activation_" (control = "toggle" ? "hold" : "toggle")])
		LLKGui.Control("movedraw", vars.hwnd.settings["activation_" (control = "toggle" ? "hold" : "toggle")])
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "minus")
				settings.iteminfo.fSize -= (settings.iteminfo.fSize > 6) ? 1 : 0
			Else If (control = "reset")
				settings.iteminfo.fSize := settings.general.fSize
			Else settings.iteminfo.fSize += 1
			LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.iteminfo.fSize)
			Sleep(150)
		}
		LLK_FontDimensions(settings.iteminfo.fSize, &height, &width), settings.iteminfo.fWidth := width, settings.iteminfo.fHeight := height, vars.iteminfo.UI := V1Map()
		ErrorLevel := EUI_Status(IniWrite, settings.iteminfo.fSize, "ini" vars.poe_version "\item-checker.ini", "settings", "font-size")
	}
	Else If (check = "trigger")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.trigger := !settings.iteminfo.trigger), "ini" vars.poe_version "\item-checker.ini", "settings", "enable wisdom-scroll trigger")
		Settings_ScreenChecksValid()
		LLKGui.Control("+c" (settings.iteminfo.trigger ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "modrolls")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.modrolls := !settings.iteminfo.modrolls), "ini" vars.poe_version "\item-checker.ini", "settings", "hide roll-ranges")
		LLKGui.Control("+c" (settings.iteminfo.modrolls ? "Lime": settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "qual_scaling")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.qual_scaling := !settings.iteminfo.qual_scaling), "ini" vars.poe_version "\item-checker.ini", "settings", "quality scaling")
		LLKGui.Control("+c" (settings.iteminfo.qual_scaling ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If V1InStr(check, "roll_range")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.roll_range := V1SubStr(check, 0)), "ini" vars.poe_version "\item-checker.ini", "settings", "roll range")
		Loop 3
		{
			LLKGui.Control("+c" (A_Index = V1SubStr(check, 0) ? "Lime" : "White"), vars.hwnd.settings["roll_range" A_Index])
			LLKGui.Control("movedraw", vars.hwnd.settings["roll_range" A_Index])
		}
	}
	Else If (check = "compare")
	{
		If (settings.general.lang_client != "english")
			Return
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.compare := !settings.iteminfo.compare), "ini" vars.poe_version "\item-checker.ini", "settings", "enable gear-tracking")
		Init_iteminfo()
		If vars.general.MultiThreading
			StringSend("iteminfo-compare=" settings.iteminfo.compare)
		Settings_menu("item-info")
	}
	Else If (check = "itembase")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.itembase := !settings.iteminfo.itembase), "ini" vars.poe_version "\item-checker.ini", "settings", "enable base-info")
		LLKGui.Control("+c" (settings.iteminfo.itembase ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If V1InStr(check, "affixinfo_")
	{
		previous := settings.iteminfo.affixinfo
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.affixinfo := control), "ini" vars.poe_version "\item-checker.ini", "settings", "affix-info")
		If V1InStr(previous . control, 2)
			Settings_menu("item-info")
		Else For index, val in (vars.poe_version ? V1Array(0, 1, 2, 3) : V1Array(0, 1))
		{
			LLKGui.Control("+c" (val = control ? "Lime" : "White"), vars.hwnd.settings["affixinfo_" val])
			LLKGui.Control("movedraw", vars.hwnd.settings["affixinfo_" val])
		}
	}
	Else If V1InStr(check, "marking_")
	{
		v_type := (V1InStr(control, "class") ? (V1InStr(control, "undesired") ? 4 : 3) : (control = "desired" ? 1 : 2))
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings.iteminfo.colors_marking[v_type])
		Else picked_rgb := settings.iteminfo.dColors_marking[v_type]

		If Blank(picked_rgb)
			Return
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.iteminfo.colors_marking[v_type] := picked_rgb) "`"", "ini" vars.poe_version "\item-checker.ini", "UI", V1StrReplace(control, "_", " ") " highlighting")
		Settings_menu("item-info")
	}
	Else If V1InStr(check, "tier_")
	{
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings.iteminfo.colors_tier[control])
		If (vars.system.click = 1) && Blank(picked_rgb)
			Return
		Else color := (vars.system.click = 2) ? settings.iteminfo.dColors_tier[control] : picked_rgb
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.iteminfo.colors_tier[control] := color) "`"", "ini" vars.poe_version "\item-checker.ini", "UI", (control = 7) ? "fractured" : "tier " control)
		Settings_menu("item-info")
	}
	Else If V1InStr(check, "ilvl_")
	{
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings.iteminfo.Colors_ilvl[control])
		If (vars.system.click = 1) && Blank(picked_rgb)
			Return
		Else color := (vars.system.click = 2) ? settings.iteminfo.dColors_ilvl[control] : picked_rgb

		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.iteminfo.colors_ilvl[control] := color) "`"", "ini" vars.poe_version "\item-checker.ini", "UI", "ilvl tier " control)
		Settings_menu("item-info")
	}
	Else If (check = "override")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.iteminfo.override := !settings.iteminfo.override), "ini" vars.poe_version "\item-checker.ini", "settings", "enable blacklist-override")
		LLKGui.Control("+c" (settings.iteminfo.override ? "Lime" : settings.general.cDisabled), cHWND)
	}
	Else If V1InStr(check, "rule_")
	{
		If (settings.general.lang_client != "english")
		{
			LLKGui.Control("", cHWND, 0)
			Return
		}
		settings.iteminfo.rules[control] := LLK_ControlGet(cHWND)
		parse := (control = "res_weapons") ? "weapon res" : (control = "hitgain") ? "lifemana gain" : control
		ErrorLevel := EUI_Status(IniWrite, settings.iteminfo.rules[control], "ini" vars.poe_version "\item-checker.ini", "settings", parse " override")
	}
	Else LLK_ToolTip("no action")

	If WinExist("ahk_id " vars.hwnd.iteminfo.main)
		Iteminfo(1)
}

Settings_leveltracker()
{
	global vars, settings, db
	static fSize := "", wLeague := "", wChar := "", DDL := "", wDDL := "", wQuests := "", wManual := "", wPoB := "", wTrees := "", wHotkeys := "", wHotkeys2 := ""

	hwnd := hQuests := hManual := hPoB := hTrees := hDDL := h := hotkeys := ""
	hwnd1 := hwnd2 := index := color := profile := custom := pob := current_bandit := ""
	custom_gems := hidden := manual := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, margin := V1Round(settings.general.fWidth/4), slop := settings.general.slop, cButtons := settings.general.cButtons
	cButtons2 := settings.general.cButtons2, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight, xMargin := vars.settings.xMargin, radius := settings.general.radius
	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_leveltracker2", " " Lang_Trans("global_enable") " ", "settings_leveltracker enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.leveltracker)

	If settings.features.leveltracker && vars.help.settings["recentchanges act-tracker"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges act-tracker",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Act‐Tracker")
	If !settings.features.leveltracker
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_lvltracker_quests") " + " Lang_Trans("m_lvltracker_quests", 2), Lang_Trans("m_lvltracker_leaguestart"), Lang_Trans("m_lvltracker_optionals")), fSize, &wQuests, &hQuests), wQuests -= 2
		LLK_PanelDimensions(V1Array(Lang_Trans("global_manual"), Lang_Trans("global_menu")), fSize, &wManual, &hManual), LLK_PanelDimensions(V1Array(Lang_Trans("global_folder"), "pob hotkey"), fSize, &wPoB, &hPoB)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_tree", 2), Lang_Trans("global_save")), fSize, &wTrees, &hTrees)
		DDL := V1Array(Lang_Trans("global_none"), Lang_Trans("m_lvltracker_bandits"), Lang_Trans("m_lvltracker_bandits", 2), Lang_Trans("m_lvltracker_bandits", 3))
		LLK_PanelDimensions(DDL, fSize, &wDDL, &hDDL)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_lvltracker_pagehotkeys"), Lang_Trans("global_save")), fSize, &wHotkeys, &h), wHotkeys -= 2, wHotkeys2 := Max(wHotkeys, 16*fWidth)
		While Mod(wHotkeys2, 2)
			wHotkeys2 += 1
	}

	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")
	hwnd := LLKGui.Add(v_GUI, "Button", "ys Hidden hp Default gSettings_leveltracker2  w" settings.general.fWidth, "ok")
	vars.hwnd.settings.apply_button := hwnd, timer := settings.leveltracker.timer, fade := settings.leveltracker.fade

	Gui_Label(v_GUI, "Section xs gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_autotracking") " ", "settings_leveltracker auto tracking", "hwnd.settings.autotrack", slop,,, cButtons, settings.leveltracker.autotrack)

	If !vars.client.stream
	{
		Gui_Label(v_GUI, "ys gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_timer") " ", "settings_leveltracker timer", "hwnd.settings.timer", (!timer ? slop : V1Array(slop, 0, slop, 0)),,, cButtons, timer)
		If settings.leveltracker.timer
			Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_flash") " ", "settings_leveltracker timer flash", "hwnd.settings.timer_flash", V1Array(0, slop, 0, slop),,, cButtons, settings.leveltracker.timer_flash)
	}
	Gui_Label(v_GUI, "ys gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_fadeout") " ", "settings_leveltracker fade-timer", "hwnd.settings.fade", (!fade ? slop : V1Array(slop, 0, slop, 0)),,, cButtons, fade)

	If settings.leveltracker.fade
	{
		Gui_Label(v_GUI, "ys x+0 w" 2*fWidth,, "settings_leveltracker fade-timer|",,,,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack Center gSettings_leveltracker2 Limit1 Number ", !settings.leveltracker.fadetime ? 0 : V1Round(settings.leveltracker.fadetime/1000))
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings.fadetime := hwnd

		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_fadeout", 2) " ", "settings_leveltracker fade mouse", "hwnd.settings.fade_hover", V1Array(0, slop, 0, slop),,, cButtons, settings.leveltracker.fade_hover)
	}

	Gui_Label(v_GUI, (fade ? "Section xs" : "ys") " gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_lvltips") " ", "settings_leveltracker recommendation", "hwnd.settings.recommend", slop,,, cButtons, settings.leveltracker.recommend)

	If !vars.client.stream && !vars.poe_version
		Gui_Label(v_GUI, (!fade ? "Section xs" : "ys") " gSettings_leveltracker2", " " Lang_Trans("m_lvltracker_gear") " ", "settings_leveltracker geartracker", "hwnd.settings.geartracker", slop,,, cButtons, settings.leveltracker.geartracker)

	line_break := (vars.poe_version && !settings.leveltracker.fade), hotkeys := settings.leveltracker.hotkeys
	Gui_Label(v_GUI, "Hidden Section " (line_break ? "xs" : "ys") " w" (hotkeys ? wHotkeys2 : wHotkeys) " Center cRed gSettings_leveltracker2", Lang_Trans("global_save"),, V1Array("hwnd.settings.hotkeys_save", "_bar"), (!hotkeys ? 1 : V1Array(1, 1, 0, 0)),, "push FF0000", cButtons)
	Gui_Label(v_GUI, "xp yp w" (hotkeys ? wHotkeys2 : wHotkeys) " Center gSettings_leveltracker2", Lang_Trans("m_lvltracker_pagehotkeys"), "settings_leveltracker hotkeys enable", "hwnd.settings.hotkeys_enable", (!hotkeys ? 1 : V1Array(1, 1, 0, 0)),,, cButtons, hotkeys)

	If settings.leveltracker.hotkeys
	{
		Gui_Label(v_GUI, "xs y+0 w" wHotkeys2//2,, "settings_leveltracker hotkeys",, V1Array(0, 0, slop, 0),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack  gSettings_leveltracker2", settings.leveltracker.hotkey_1)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		Gui_Label(v_GUI, "yp x+0 w" wHotkeys2//2,, "settings_leveltracker hotkeys|",, V1Array(0, 0, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd2 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack  gSettings_leveltracker2", settings.leveltracker.hotkey_2)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings.hotkey_1 := hwnd1, vars.hwnd.settings.hotkey_2 := hwnd2
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " yp+" settings.general.fHeight + vars.settings.spacing " BackgroundTrans", Lang_Trans("m_lvltracker_guide"))
	LLKGui.Font(v_GUI, "norm")



	files := V1Array(0, 0, 0, 0, 0, 0, 0, 0, 0), max_index := 0, handle := ""
	Loop Files "ini" vars.poe_version "\leveling guide*.ini"
		index := V1SubStr(V1StrReplace(A_LoopFileName, ".ini"), 0), index := IsNumber(index) ? index : 1, files[index] := 1, max_index := (index > max_index ? index : max_index)

	If max_index
		Gui_Label(v_GUI, "ys", " " Lang_Trans("lvltracker_editor_slot") " ", "settings_leveltracker guide info",, V1Array(slop, 0, slop, 0))

	Loop max_index
	{
		color := (!files[A_Index] ? " cLime" : (settings.leveltracker.profile = (A_Index = 1 ? "" : A_Index) ? " cLime" : "")), index := (A_Index = 1 ? "" : A_Index)
		If !files[A_Index]
			LLKGui.Font(v_GUI, "bold s" settings.general.fSize + 6)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " h" fHeight - 2 " 0x200 Center gSettings_leveltracker2" color, files[A_Index] ? A_Index : "+", "settings_leveltracker profile " (files[A_Index] ? "select" : "create") . handle, "hwnd.settings.profile" index, (A_Index = 9 ? V1Array(0, slop, 0, slop) : 0),,, cButtons)
		If !files[A_Index]
			LLKGui.Font(v_GUI, "norm s" settings.general.fSize)
		handle .= "|"
	}

	If (max_index != 9)
	{
		If max_index
			LLKGui.Font(v_GUI, "bold s" settings.general.fSize + 6)
		Gui_Label(v_GUI, "ys x+" (max_index ? "0 w" fHeight : xMargin) " h" fHeight - 2 " 0x200 Center cLime gSettings_leveltracker2", (!max_index ? " " Lang_Trans("global_load") " " : "+"), "settings_leveltracker profile create" handle, "hwnd.settings.profile" max_index + 1, (!max_index ? slop : V1Array(0, slop, 0, slop)),,, cButtons)
		LLKGui.Font(v_GUI, "norm s" settings.general.fSize)
	}

	handle := "", bandits := V1Array("none", "alira", "kraityn", "oak"), profile := settings.leveltracker.profile, files := 0, info := settings.leveltracker["guide" profile].info
	If max_index
	{
		custom := settings.leveltracker["guide" profile].info.custom, pob := vars.leveltracker["pob" profile].Count()
		If !vars.poe_version
			Gui_Label(v_GUI, "Section xs gSettings_leveltracker2", " " Lang_Trans("global_import") " ", "settings_leveltracker import", "hwnd.settings.import", slop,,, cButtons)

		Gui_Label(v_GUI, (vars.poe_version ? "Section xs" : "ys"), " " Lang_Trans("m_lvltracker_guide", 2) " ",,, V1Array(slop, 0, slop, 0))
		If vars.poe_version
			Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_import") " ", "settings_leveltracker import", "hwnd.settings.import",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_edit") " ", "settings_leveltracker editor", "hwnd.settings.editprofile",,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_reset") " ", "settings_leveltracker reset" (custom ? " custom" : ""), "hwnd.settings.reset", V1Array(0, slop, 0, slop),, (custom ? "push FFFF00" : ""), cButtons)

		If !vars.poe_version
		{
			Gui_Label(v_GUI, "ys", " pob ", "settings_leveltracker pob info",, V1Array(slop, 0, slop, 0))
			Gui_Label(v_GUI, "ys x+0 " (pob ? "gSettings_leveltracker2" : "cYellow"), " " Lang_Trans("global_" (pob ? "show" : "none")) " ", "settings_leveltracker pob " (pob ? "preview" : "info|"), "hwnd.settings.pobpreview", V1Array(0, slop, 0, slop),,, (pob ? cButtons : cButtons2))

			current_bandit := LLK_HasVal(bandits, settings.leveltracker["guide" profile].info.bandit), current_bandit := Lang_Trans((current_bandit = 1 ? "global_none" : "m_lvltracker_bandits"), Max(1, current_bandit - 1))
			Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_lvltracker_bandit") " ",,, V1Array(slop, 0, slop, 0))
			Gui_Label(v_GUI, "ys x+0 w" wDDL " Center gSettings_leveltracker2 cLime", current_bandit, "settings_leveltracker bandit", "hwnd.settings.bandit", V1Array(0, slop, 0, slop),,, cButtons)
			vars.ddl.bandit := V1Map("cHWND", vars.hwnd.settings.bandit, "current", current_bandit, "list", DDL.Clone(), "fSize", settings.general.fSize, "color", cButtons)

			Gui_Label(v_GUI, "ys", " " Lang_Trans("m_lvltracker_gemquests") " ",,, V1Array(slop, 0, slop, 0))
			If vars.leveltracker["pob" profile].gems.Count()
				custom_gems := (settings.leveltracker["guide" profile].info.gems && vars.leveltracker["PoB" profile].vendors.Count()), hidden := (settings.leveltracker["guide" profile].info.gems ? "" : " Hidden") , Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_enable") " ", "settings_leveltracker gems", "hwnd.settings.gems", (info.gems ? "" : V1Array(0, slop, 0, slop)),, (custom_gems ? "push FFFF00" : ""), cButtons, info.gems) , Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2" hidden, " " Lang_Trans("global_all") " ", "settings_leveltracker gems all", V1Array("hwnd.settings.gems_all", "_bar"), V1Array(0, slop, 0, slop),,, cButtons, info.gems_all)
			Else Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_enable") " ", "settings_leveltracker gems all", "hwnd.settings.gems_all", V1Array(0, slop, 0, slop),,, cButtons, info.gems_all)
		}

		Gui_Label(v_GUI, "Section xs w" wQuests " Center", Lang_Trans("m_lvltracker_quests") " + " Lang_Trans("m_lvltracker_quests", 2),,, V1Array(1, 1, 0, 0), radius)
		Gui_Label(v_GUI, "xs y+0 w" wQuests " Center gSettings_leveltracker2", Lang_Trans("m_lvltracker_leaguestart"), "settings_leveltracker leaguestart", "hwnd.settings.leaguestart",,,, cButtons, info.leaguestart)
		Gui_Label(v_GUI, "xp y+0 w" wQuests " Center gSettings_leveltracker2", Lang_Trans("m_lvltracker_optionals"), "settings_leveltracker optionals", "hwnd.settings.optionals", V1Array(0, 0, 1, 1),,, cButtons, info.optionals)

		Settings_CharTracking("leveltracker")

		LLKGui.Font(v_GUI, "underline bold")
		LLKGui.Add(v_GUI, "Text", "xs x" x_anchor " y+" vars.settings.spacing " Section BackgroundTrans", Lang_Trans("global_ui"))
		LLKGui.Font(v_GUI, "norm")

		Gui_Label(v_GUI, "ys", " " Lang_Trans("global_design") " ",,, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_new") " ", "settings_themes new", "hwnd.settings.slop1",,,, cButtons, V1Array(settings.leveltracker.slop, "White"))
		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_old") " ", "settings_themes old", "hwnd.settings.slop0", V1Array(0, slop, 0, slop),,, cButtons, V1Array(!settings.leveltracker.slop, "White"))

		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_leveltracker2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_leveltracker2", settings.leveltracker.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_leveltracker2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

		Gui_Label(v_GUI, "ys", " " Lang_Trans("global_opacity",,, 1) " ",,, V1Array(slop, 0, slop, 0))
		Loop 5
			Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_leveltracker2", A_Index,, "hwnd.settings.opac_" A_Index, (A_Index = 5 ? V1Array(0, slop, 0, slop) : ""),,, cButtons, V1Array((A_Index = settings.leveltracker.trans), "White"))

		If vars.poe_version
			Return
		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "xs Section x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_lvltracker_poboverlays"))
		LLKGui.Font(v_GUI, "norm")

		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_gem", 2) " ", "settings_leveltracker pobgems info",, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_toggle") " ", "settings_leveltracker pob gems", "hwnd.settings.pobgems", V1Array(0, slop, 0, slop),,, cButtons, settings.leveltracker.gemlinksToggle)
		If !(manual := settings.leveltracker.pobmanual)
			Gui_Label(v_GUI, "Hidden ys w" wTrees " Center gSettings_leveltracker2 cRed", Lang_Trans("global_save"),, V1Array("hwnd.settings.tree_hotkey_save", "_bar"), V1Array(slop, 0, slop, 0),, "push FF0000", cButtons)

		Gui_Label(v_GUI, (manual ? "ys h" 2*fHeight - 2 " 0x200" : "xp yp w" wTrees " Center"), " " Lang_Trans("global_tree", 2) " ", "settings_leveltracker skilltree info",, V1Array(slop, 0, slop, 0), radius)
		If !manual
		{
			If FileExist("data\global\[leveltracker] tree" vars.poe_version " *.json")
				Gui_Label(v_GUI, "ys x+0 gSettings_leveltracker2", " " Lang_Trans("global_delete", 2) " ", "settings_leveltracker skilltree clear", "hwnd.settings.treeclear",,,, cButtons)
			Gui_Label(v_GUI, "ys x+0 w" 8*fWidth,, "settings_leveltracker tree hotkey",,,,, "0x50" cButtons)
			LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
			hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center gSettings_leveltracker2 cBlack ", settings.leveltracker.tree_hotkey)
			vars.hwnd.settings.tree_hotkey := hwnd
			LLKGui.Font(v_GUI, "s" settings.general.fSize)
		}
		Gui_Label(v_GUI, "ys x+0" (manual ? " w" wManual : "") " gSettings_leveltracker2", " " Lang_Trans("global_manual") " ", "settings_leveltracker pob manual", "hwnd.settings.pobmanual", (manual ? "" : V1Array(0, slop, 0, slop)),,, cButtons, manual)

		If manual
		{
			Gui_Label(v_GUI, "xp y+0 w" wManual " Center gSettings_leveltracker2", Lang_Trans("global_menu"), "settings_leveltracker screen-cap menu", "hwnd.settings.screencap",,,, cButtons)
			Gui_Label(v_GUI, "ys x+0 w" wPoB " Center gSettings_leveltracker2", "pob hotkey", "settings_leveltracker pob", "hwnd.settings.pob", V1Array(0, slop, 0, 0),,, cButtons, settings.leveltracker.pob)
			Gui_Label(v_GUI, "xp y+0 w" wPob " Center gSettings_leveltracker2", Lang_Trans("global_folder"), "settings_leveltracker folder", "hwnd.settings.folder", V1Array(0, 0, 0, slop),,, cButtons)
		}
	}
}

Settings_leveltracker2(cHWND := "")
{
	global vars, settings, JSON, db
	__dynamic := V1Map()
	check := ErrorLevel := timer := input := modified := x := y := w := ""
	h := target_profile := new_file := profile := info := ascendancy := text := bandits := ""
	height := width := ""
	If !IsObject(db.leveltracker)
		DB_Load("leveltracker")

	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)font_|pobpreview|^profile|treeclear|^reset$")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	If (check = "enable")
	{
		timer := vars.leveltracker.timer
		ErrorLevel := EUI_Status(IniWrite, (settings.features.leveltracker := !settings.features.leveltracker), "ini" vars.poe_version "\config.ini", "features", "enable leveling guide")
		If !settings.features.leveltracker && IsNumber(timer.current_split) && (timer.current_split != timer.current_split0) ;save current timer state
			ErrorLevel := EUI_Status(IniWrite, (timer.current_split0 := timer.current_split), "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
		Leveltracker_Toggle("destroy"), LLK_Overlay(vars.hwnd.geartracker.main, "destroy")
		vars.leveltracker := "", vars.hwnd.Delete("leveltracker"), vars.hwnd.Delete("geartracker")
		If settings.features.leveltracker
			Init_leveltracker()
		Settings_menu("leveling tracker")

		If WinExist("ahk_id " vars.hwnd.radial.main)
			LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
	}
	Else If V1InStr(check, "slop")
	{
		If (settings.leveltracker.slop = (input := V1SubStr(check, 0)))
			Return
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.slop := input), "ini" vars.poe_version "\leveling tracker.ini", "settings", "rounded corners")
		LLKGui.Control("+c" (settings.leveltracker.slop ? "Lime" : "White"), vars.hwnd.settings.slop1)
		LLKGui.Control("movedraw", vars.hwnd.settings.slop1)
		LLKGui.Control("+c" (settings.leveltracker.slop ? "White" : "Lime"), vars.hwnd.settings.slop0)
		LLKGui.Control("movedraw", vars.hwnd.settings.slop0)
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
	}
	Else If (check = "timer")
	{
		timer := vars.leveltracker.timer
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.timer := !settings.leveltracker.timer), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable timer")
		If !settings.leveltracker.timer && IsNumber(timer.current_split) && (timer.current_split != timer.current_split0)
			ErrorLevel := EUI_Status(IniWrite, (timer.current_split0 := timer.current_split), "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		vars.leveltracker.timer.pause := -1
		Settings_menu("leveling tracker")
	}
	Else If (check = "timer_flash")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.timer_flash := !settings.leveltracker.timer_flash), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable timer flashing")
		LLKGui.Control("+c" (settings.leveltracker.timer_flash ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "fade")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.fade := !settings.leveltracker.fade), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable fading")
		If !settings.leveltracker.fade && LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		Settings_menu("leveling tracker")
	}
	Else If (check = "fadetime")
	{
		input := LLK_ControlGet(cHWND)
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.fadetime := (!input ? 0 : V1Round(input * 1000))), "ini" vars.poe_version "\leveling tracker.ini", "settings", "fade-time")
	}
	Else If (check = "fade_hover")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.fade_hover := !settings.leveltracker.fade_hover), "ini" vars.poe_version "\leveling tracker.ini", "settings", "show on hover")
		LLKGui.Control("+c" (settings.leveltracker.fade_hover ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "geartracker")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.geartracker := !settings.leveltracker.geartracker), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable geartracker")
		If settings.leveltracker.geartracker
			Geartracker_GUI("refresh")
		If WinExist("ahk_id " vars.hwnd.leveltracker.main)
			Leveltracker_Progress(1)
		LLKGui.Control("+c" (settings.leveltracker.geartracker ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "recommend")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.recommend := !settings.leveltracker.recommend), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable level recommendations")
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		LLKGui.Control("+c" (settings.leveltracker.recommend ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "hotkeys_enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.hotkeys := !settings.leveltracker.hotkeys), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable page hotkeys")
		settings.leveltracker.hotkey_01 := settings.leveltracker.hotkey_1, settings.leveltracker.hotkey_02 := settings.leveltracker.hotkey_2
		Leveltracker_Hotkeys("refresh"), Settings_menu("leveling tracker")
	}
	Else If (check = "tree_hotkey")
	{
		input := LLK_ControlGet(cHWND)
		If Blank(input) && !Blank(settings.leveltracker.tree_hotkey) || (input != settings.leveltracker.tree_hotkey)
		{
			LLKGui.Control("-Hidden", vars.hwnd.settings.tree_hotkey_save)
			LLKGui.Control("-Hidden", vars.hwnd.settings.tree_hotkey_save_bar)
			LLKGui.Control("+cRed", cHWND)
			LLKGui.Control("movedraw", cHWND)
		}
		Else
		{
			LLKGui.Control("+Hidden", vars.hwnd.settings.tree_hotkey_save)
			LLKGui.Control("+Hidden", vars.hwnd.settings.tree_hotkey_save_bar)
			LLKGui.Control("+cBlack", cHWND)
			LLKGui.Control("movedraw", cHWND)
		}
	}
	Else If (check = "tree_hotkey_save")
	{
		input := LLK_ControlGet(vars.hwnd.settings.tree_hotkey)
		If !GetKeyVK(input) && !Blank(input)
		{
			LLK_ToolTip(Lang_Trans("m_hotkeys_error"),,,,, "Red")
			Return
		}
		HotIf("vars.leveltracker.skilltree_schematics.GUI && WinActive(`"ahk_group poe_ahk_window`")")
		If !Blank(settings.leveltracker.tree_hotkey)
			EUI_Hotkey("~" Hotkeys_Convert(settings.leveltracker.tree_hotkey), "Hotkeys_ESC", "Off")
		If !Blank(input)
			EUI_Hotkey("~" Hotkeys_Convert(input), "Hotkeys_ESC", "On")
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.leveltracker.tree_hotkey := input) "`"", "ini" vars.poe_version "\leveling tracker.ini", "settings", "tree hotkey")
		LLKGui.Control("+Hidden", vars.hwnd.settings.tree_hotkey_save)
		LLKGui.Control("movedraw", vars.hwnd.settings.tree_hotkey_save)
	}
	Else If (check = "autotrack")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.autotrack := !settings.leveltracker.autotrack), "ini" vars.poe_version "\leveling tracker.ini", "Settings", "autotrack")
		LLKGui.Control("+c" (settings.leveltracker.autotrack ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If V1InStr(check, "hotkey_")
	{
		LLKGui.Control("+c" (LLK_ControlGet(cHWND) != settings.leveltracker[check] ? "Red" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
		modified := (LLK_ControlGet(vars.hwnd.settings.hotkey_1) != settings.leveltracker.hotkey_1 || LLK_ControlGet(vars.hwnd.settings.hotkey_2) != settings.leveltracker.hotkey_2)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.hotkeys_save)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.hotkeys_save_bar)
	}
	Else If (check = "hotkeys_save")
	{
		For outer in V1Array(1, 2)
		{
			__dynamic["input" outer] := input := LLK_ControlGet(vars.hwnd.settings["hotkey_" outer])
			If (StrLen(__dynamic["input" outer]) > 1)
				Loop Parse "^!+#"
					input := (A_Index = 1 ? __dynamic["input" outer] : input), input := V1StrReplace(input, A_LoopField)

			If !GetKeyVK(input) || (__dynamic["input1"] = __dynamic["input2"])
			{
				EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.settings["hotkey_" outer])
				LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5, x, y + h - 1,, "Red")
				Return
			}
		}

		settings.leveltracker.hotkey_01 := settings.leveltracker.hotkey_1, settings.leveltracker.hotkey_02 := settings.leveltracker.hotkey_2
		Loop 2
			ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["hotkey_" A_Index] := __dynamic["input" A_Index]), "ini" vars.poe_version "\leveling tracker.ini", "settings", "hotkey " A_Index)
		Leveltracker_Hotkeys("refresh")

		LLKGui.Control("+cBlack", vars.hwnd.settings.hotkey_1)
		LLKGui.Control("+cBlack", vars.hwnd.settings.hotkey_2)
		LLKGui.Control("movedraw", vars.hwnd.settings.hotkey_1)
		LLKGui.Control("movedraw", vars.hwnd.settings.hotkey_2)
		LLKGui.Control("+Hidden", vars.hwnd.settings.hotkeys_save)
		LLKGui.Control("+Hidden", vars.hwnd.settings.hotkeys_save_bar)
	}
	Else If (check = "treeclear")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.treeclear_bar, "LButton",,, 500, "Red", vars.settings.cButtons)
		{
			For index, version in db.leveltracker.trees.supported
			{
				ErrorLevel := EUI_Status(FileDelete, "data\global\[leveltracker] tree" vars.poe_version " " version ".json")
				db.leveltracker.trees.Delete(version)
			}
			Settings_menu("leveling tracker")
			LLK_ToolTip(Lang_Trans("global_success"), 1,,,, "Lime")
			Return
		}
	}
	Else If (check = "pobgems")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.gemlinksToggle := !settings.leveltracker.gemlinksToggle), "ini" vars.poe_version "\leveling tracker.ini", "settings", "toggle gem-links")
		LLKGui.Control("+c" settings.general["c" (settings.leveltracker.gemlinksToggle ? "Enabled" : "Disabled")], cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "pobmanual")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.pobmanual := !settings.leveltracker.pobmanual), "ini" vars.poe_version "\leveling tracker.ini", "settings", "manual pob-screencap")
		Settings_menu("leveling tracker")
	}
	Else If (check = "pob")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.pob := !settings.leveltracker.pob), "ini" vars.poe_version "\leveling tracker.ini", "settings", "enable pob-screencap")
		LLKGui.Control("+c" settings.general["c" (settings.leveltracker.pob ? "Enabled" : "Disabled")], cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "screencap")
		LLK_Overlay(vars.hwnd.settings.main, "hide"), Leveltracker_ScreencapMenu()
	Else If (check = "folder")
		Run("explore img\GUI\skill-tree" settings.leveltracker.profile "\")
	Else If V1InStr(check, "editprofile")
		Leveltracker_GuideEditor("profile#" settings.leveltracker.profile), LLK_Overlay(vars.hwnd.settings.main, "hide")
	Else If V1InStr(check, "profile")
	{
		target_profile := IsNumber(V1SubStr(check, 0)) ? V1SubStr(check, 0) : ""
		; The initial Load button is profile1, but slot 1 uses the unsuffixed guide.
		If (target_profile = "1")
			target_profile := ""
		If (vars.system.click = 2) && FileExist("ini" vars.poe_version "\leveling guide" target_profile ".ini") && LLK_Progress(vars.hwnd.settings["profile" target_profile "_bar"], "RButton",,, 500, "Red", vars.settings.cButtons)
		{
			ErrorLevel := EUI_Status(FileDelete, "ini" vars.poe_version "\leveling guide" target_profile ".ini")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", "hideout lilly", "00-PoB gems: slot " (!target_profile ? "1" : target_profile))
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling tracker.ini", "current run" target_profile)
			If vars.searchstrings.list["hideout lilly"]
				Init_searchstrings()

			If (settings.leveltracker.profile = target_profile)
			{
				Leveltracker_Toggle("destroy"), vars.hwnd.leveltracker.main := ""
				vars.leveltracker.timer := V1Map()
				Loop Files "ini" vars.poe_version "\leveling guide*.ini"
				{
					new_file := V1SubStr(V1StrReplace(A_LoopFileName, ".ini"), 0), new_file := IsNumber(new_file) ? new_file : ""
					Break
				}
				ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker.profile := new_file), "ini" vars.poe_version "\leveling tracker.ini", "Settings", "profile")
				Init_leveltracker(), Leveltracker_Load()
			}
			Else vars.leveltracker.characters.Delete((target_profile ? target_profile : 1))
			Settings_menu("leveling tracker")
			Return
		}
		Else If (vars.system.click = 2)
			Return
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
		If (settings.leveltracker.profile = target_profile) && FileExist("ini" vars.poe_version "\leveling guide" target_profile ".ini")
			Return
		If !FileExist("ini" vars.poe_version "\leveling guide" target_profile ".ini")
		{
			Leveltracker_GuideEditor("default#" target_profile)
			Return
		}
		LLKGui.Control("+cWhite", vars.hwnd.settings["profile" settings.leveltracker.profile])
		LLKGui.Control("movedraw", vars.hwnd.settings["profile" settings.leveltracker.profile])
		timer := vars.leveltracker.timer
		If IsNumber(timer.current_split) && (timer.current_split != timer.current_split0)
			ErrorLevel := EUI_Status(IniWrite, (timer.current_split0 := timer.current_split), "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")
		settings.leveltracker.profile := target_profile, vars.leveltracker.timer.pause := -1
		ErrorLevel := EUI_Status(IniWrite, settings.leveltracker.profile, "ini" vars.poe_version "\leveling tracker.ini", "Settings", "profile")

		If vars.leveltracker.skilltree_schematics.GUI
			Leveltracker_PobSkilltree("close")
		Init_leveltracker(), Leveltracker_Load()

		If LLK_Overlay(vars.hwnd.leveltracker.main, "check") && vars.leveltracker.guide.import.Count()
			Leveltracker_Progress(1)
		Else Leveltracker_Toggle("destroy"), vars.hwnd.leveltracker.main := ""
		Settings_menu("leveling tracker")
	}
	Else If V1InStr(check, "import")
	{
		profile := settings.leveltracker.profile
		If vars.leveltracker.skilltree_schematics.GUI
			Leveltracker_PobSkilltree("close")
		If Leveltracker_Import(IsNumber(profile) ? profile : "")
			LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
	}
	Else If V1InStr(check, "loaddefault")
		Leveltracker_GuideEditor("default#" settings.leveltracker.profile)
	Else If V1InStr(check, "reset") && !V1InStr(check, "font")
	{
		profile := settings.leveltracker.profile
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.resetbar, "LButton",,, 500, "Red", vars.settings.cButtons,, (settings.leveltracker["guide" profile].info.custom ? "FF8000" : vars.settings.cButtons2))
			Leveltracker_ProgressReset(settings.leveltracker.profile)
		Else Return
	}
	Else If V1InStr(check, "pobpreview")
	{
		profile := settings.leveltracker.profile, info := vars.leveltracker["pob" profile]
		If (vars.system.click = 2) && LLK_Progress(vars.hwnd.settings[check "_bar"], "RButton",,, 500, "Red", vars.settings.cButtons)
		{
			If vars.leveltracker.skilltree_schematics.GUI
				Leveltracker_PobSkilltree("close")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "PoB")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "gems")
			ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
			Init_leveltracker(), Leveltracker_Load()
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", "hideout lilly", "00-PoB gems: slot " (!profile ? "1" : profile))
			Init_searchstrings()
			If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
				Leveltracker_Progress(1)
			Settings_menu("leveling tracker")
			Return
		}
		Else If (vars.system.click = 2)
			Return
		For index, val in info.ascendancies
			ascendancy .= (!ascendancy ? "" : ", ") val
		text := "class: " info.class "`nascendancy: " ascendancy (!vars.poe_version ? "`nbandit: " info.bandit : "") "`nskill-sets: " info.gems.Count() "`nskill-trees: " info.trees.Count()
		LLK_ToolTip(text, 0,,, "pobtooltip")
		ErrorLevel := !KeyWait("LButton")
		LLK_Overlay(vars.hwnd.tooltip_pobtooltip, "destroy")
	}
	Else If (check = "leaguestart")
	{
		profile := settings.leveltracker.profile
		ErrorLevel := EUI_Status(IniWrite, (input := settings.leveltracker["guide" profile].info.leaguestart := !settings.leveltracker["guide" profile].info.leaguestart), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "leaguestart")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")

		If input
			ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.gems := 1), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "gems")
		Settings_menu("leveling tracker")
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
	}
	Else If (check = "optionals")
	{
		profile := settings.leveltracker.profile
		ErrorLevel := EUI_Status(IniWrite, (input := settings.leveltracker["guide" profile].info.optionals := !settings.leveltracker["guide" profile].info.optionals), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "optionals")
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		LLKGui.Control("+c" (input ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "gems")
	{
		profile := settings.leveltracker.profile
		If (vars.system.click = 2)
		{
			If !settings.leveltracker["guide" profile].info.gems
				Return
			LLK_Overlay(vars.hwnd.settings.main, "hide")
			Leveltracker_GemPickups()
			Return
		}
		If settings.leveltracker["guide" profile].info.leaguestart
			Return
		ErrorLevel := EUI_Status(IniWrite, (input := settings.leveltracker["guide" profile].info.gems := !settings.leveltracker["guide" profile].info.gems), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "gems")
		If !input
			ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.gems_all := 0), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "gems_all")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		Settings_menu()
	}
	Else If (check = "gems_all")
	{
		profile := settings.leveltracker.profile
		ErrorLevel := EUI_Status(IniWrite, (input := settings.leveltracker["guide" profile].info.gems_all := !settings.leveltracker["guide" profile].info.gems_all), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "gems_all")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
		Leveltracker_Load()
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
		LLKGui.Control("+c" (input ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "bandit")
	{
		bandits := V1Array("none", "alira", "kraityn", "oak"), profile := settings.leveltracker.profile
		If Blank(input := Gui_DropDownList(vars.ddl.bandit, LLK_WinGetPos(cHWND, "array"), "Center", 1, "Center")) || IsObject(input) && Blank(input.1 . input.2)
			Return
		ErrorLevel := EUI_Status(IniWrite, (settings.leveltracker["guide" profile].info.bandit := bandits[input.2]), "ini" vars.poe_version "\leveling guide" profile ".ini", "Info", "bandit")
		ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\leveling guide" profile ".ini", "Progress", "pages")
		Leveltracker_Load(), vars.ddl.bandit.current := input.1
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress(1)
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "minus") && (settings.leveltracker.fSize > 6)
				settings.leveltracker.fSize -= 1
			Else If (control = "reset")
				settings.leveltracker.fSize := settings.general.fSize
			Else If (control = "plus")
				settings.leveltracker.fSize += 1
			LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.leveltracker.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.leveltracker.fSize, "ini" vars.poe_version "\leveling tracker.ini", "settings", "font-size")
		LLK_FontDimensions(settings.leveltracker.fSize, &height, &width), settings.leveltracker.fHeight := height, settings.leveltracker.fWidth := width, settings.leveltracker.radius := Ceil((height - 2)/3)
		LLK_FontDimensions(settings.leveltracker.fSize - 2, &height, &width), settings.leveltracker.fHeight2 := height, settings.leveltracker.fWidth2 := width, settings.leveltracker.radius2 := Ceil((height - 2)/3)
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker()
		If WinExist("ahk_id " vars.hwnd.geartracker.main)
			Geartracker_GUI()
	}
	Else If V1InStr(check, "opac_")
	{
		LLKGui.Control("+cWhite", vars.hwnd.settings["opac_" settings.leveltracker.trans])
		LLKGui.Control("movedraw", vars.hwnd.settings["opac_" settings.leveltracker.trans])
		settings.leveltracker.trans := control
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker()
		ErrorLevel := EUI_Status(IniWrite, settings.leveltracker.trans, "ini" vars.poe_version "\leveling tracker.ini", "settings", "transparency")
		LLKGui.Control("+cLime", vars.hwnd.settings["opac_" control])
		LLKGui.Control("movedraw", vars.hwnd.settings["opac_" control])
	}
	Else LLK_ToolTip("no action")
}

Settings_lootfilter()
{
	global vars, settings
	static fSize := "", wALT := "", wSize := ""

	hwnd := hALT := hSize := handle := handle2 := wDDL := hDDL := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, notify := settings.lootfilter.notify, fWidth := settings.general.fWidth
	fHeight := settings.general.fHeight

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_lootfilter2", " " Lang_Trans("global_enable") " ", "settings_lootfilter enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.lootfilter)

	If settings.features.lootfilter && vars.help.settings["recentchanges filterspoon"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges filterspoon",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/FilterSpoon")
	If !settings.features.lootfilter
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_ctrl"), Lang_Trans("global_alt")), fSize, &wALT, &hALT)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_size"), Lang_Trans("global_opacity",,, 1), Lang_Trans("global_volume"), Lang_Trans("global_sound", 2)), fSize, &wSize, &hSize)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_cheat_modifier",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	For index, val in V1Array("ctrl", "alt")
		Gui_Label(v_GUI, "ys x+0 w" wALT " Center gSettings_lootfilter2", Lang_Trans("global_" val), "settings_lootfilter modifier keys" (index = 2 ? "|" : ""), "hwnd.settings.modifierkey_" val , V1Array(0, (index = 2 && slop), 0, (index = 2 && slop)),,, cButtons, V1Array((settings.lootfilter.modifier_key = val), "White"))

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_lootfilter2", " " Lang_Trans("global_notification") " ", "settings_lootfilter notification", "hwnd.settings.notify", V1Array(0, !notify, 0, !notify),,, cButtons, notify)
	If notify
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_lootfilter2", notify, "settings_slider general", "hwnd.settings.notify_hours", V1Array(0, slop, 0, slop),,, cButtons)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_lootfilter2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_lootfilter2", settings.lootfilter.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_lootfilter2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("m_lootfilter_colors",,, 1) " ", "settings_lootfilter colors",, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_lootfilter2",, "settings_generic color", "hwnd.settings.color_background",,, "push 000000", settings.lootfilter.color_background)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_lootfilter2",, "settings_generic color|", "hwnd.settings.color_accent", V1Array(0, slop, 0, slop),, "push 000000", settings.lootfilter.color_accent)

	If !settings.lootfilter.active_filter || !vars.lootfilter.filters_list.Count()
	{
		vars.lootfilter.settings_waiting := 1
		Return
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_lootfilter_tester"))
	LLKGui.Font(v_GUI, "norm")
	hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["settings_lootfilter filter-tester"] := hwnd, dimensions := V1Array()

	For index, val in V1Array("wisdom", "transmute", "aug", "whetstone", "scrap")
	{
		If !vars.pics.settings_lootfilter[val]
			vars.pics.settings_lootfilter[val] :=LLK_ImageCache("img\GUI\currency\" val . vars.poe_version ".png",, settings.general.fHeight)
		LLKGui.Add(v_GUI, "Pic", (index = 1 ? "x+" vars.settings.spacing : "x+0") " ys BackgroundTrans", "HBitmap:*" vars.pics.settings_lootfilter[val])
	}

	If !vars.lootfilter_tester.Count()
		vars.lootfilter_tester := V1Map("opacity", "maximum", "size", "maximum", "volume", "maximum", "sound", 1)
	tester := vars.lootfilter_tester, types := V1Array("size", "opacity", "volume")

	For outer, v_type in types
	{
		Gui_Label(v_GUI, "Section xs w" wSize " Center", Lang_Trans("global_" v_type,,, 1),,, V1Array(slop, 0, slop, 0))
		For key, val in V1Map("i", "minimum", "ii", "medium", "iii", "maximum")
			Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_lootfilter2", key, "settings_lootfilter filter-tester presets" handle, "hwnd.settings." v_type "preset_" val,,,, cButtons, V1Array((val = vars.lootfilter_tester[v_type]), "White")) , handle .= "|"

		Gui_Label(v_GUI, "ys x+0 w" 4*fWidth " Center gSettings_lootfilter2", settings.lootfilter[v_type "_" tester[v_type]], "settings_slider general|" handle2, "hwnd.settings." v_type "value",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 gSettings_lootfilter2", " " Lang_Trans("global_reset") " ",, "hwnd.settings.reset_" v_type, V1Array(0, slop, 0, slop),,, cButtons), handle2 .= "|"
	}

	cReset := LLK_ControlGetPos(vars.hwnd.settings["reset_" v_type]), DDL := V1Array()
	If !settings.lootfilter.sound_tags.HasKey(tester.sound)
		vars.lootfilter_tester.sound := LLK_HasVal(settings.lootfilter.sound_tags, tester.sound)
	vars.lootfilter_tester.sound_index := settings.lootfilter.sound_tags[tester.sound]

	For outer in V1Array(1, 2)
		For key, val in settings.lootfilter.sound_tags
			If (outer = 1) && !IsNumber(key) || (outer = 2) && IsNumber(key)
				DDL.Push(key)

	Gui_Label(v_GUI, "Section xs w" wSize " Center", Lang_Trans("global_sound", 2),,, V1Array(slop, 0, slop, 0))
	LLK_PanelDimensions(DDL, fSize, &wDDL, &hDDL)

	Gui_Label(v_GUI, "ys x+0 w" wDDL " Center gSettings_lootfilter2 cLime", vars.lootfilter_tester.sound, "settings_lootfilter filter-tester sound pick", "hwnd.settings.sound_pick",,,, cButtons)
	vars.ddl.sound_pick := V1Map("cHWND", vars.hwnd.settings.sound_pick, "current", vars.lootfilter_tester.sound, "fSize", fSize, "list", DDL.Clone(), "color", cButtons), cDDL := LLK_ControlGetPos(vars.hwnd.settings.sound_pick)

	Gui_Label(v_GUI, "ys x+0 w" cReset.xMax - cDDL.xMax,, "settings_lootfilter filter-tester sound tags",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Limit16 cBlack gSettings_lootfilter2 ", (IsNumber(vars.lootfilter_tester.sound) ? "" : vars.lootfilter_tester.sound))
	hwnd2 := LLKGui.Add(v_GUI, "Button", "xp hp Hidden Default gSettings_lootfilter2 ", "a")
	vars.hwnd.settings.sound_tag := hwnd1, vars.hwnd.settings.sound_ok := hwnd2

	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " gSettings_lootfilter2", " " Lang_Trans("global_test") " ", "settings_lootfilter filter-tester apply", "hwnd.settings.tester_test", V1Array(slop, 0, slop, 0),,, cButtons)
	Gui_Label(v_GUI, "ys x+0 gSettings_lootfilter2", " " Lang_Trans("global_restore") " ", "settings_lootfilter filter-tester restore", "hwnd.settings.tester_restore", V1Array(0, slop, 0, slop),,, cButtons)

	vars.lootfilter.settings_waiting := 0
}

Settings_lootfilter2(cHWND := "")
{
	global vars, settings

	check := ErrorLevel := input := height := width := RGB := v_type := ranges := ""
	increments := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)font_|notify_hours|value$")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}
	If (check = "sound_pick")
	{
		If Blank(input := Gui_DropDownList(vars.ddl[check], LLK_WinGetPos(cHWND, "array")))
			Return
		vars.ddl.sound_pick.current := vars.lootfilter_tester.sound := input, vars.lootfilter_tester.sound_index := settings.lootfilter.sound_tags[input], check := "tester_test", control := "test"
		LLKGui.Control("", vars.hwnd.settings.sound_tag, (IsNumber(input) ? "" : input))
	}
	Switch
	{
		Case (check = "enable"):
		ErrorLevel := EUI_Status(IniWrite, (settings.features.lootfilter := !settings.features.lootfilter), "ini" vars.poe_version "\config.ini", "features", "enable filterspoon")
		If !settings.features.lootfilter && WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor("close")
		Settings_menu("filterspoon")
		;######################################################
		Case (check = "notify"):
		If (vars.system.click = 2)
		{
			Settings_menu("notifications")
			Return
		}
		ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter.notify := (settings.lootfilter.notify ? 0 : 8)), "ini" vars.poe_version "\lootfilter.ini", "settings", "sync notification")
		Settings_menu("filterspoon")
		;######################################################
		Case (check = "notify_hours"):
		input := Gui_Slider(cHWND, V1Array(4, settings.lootfilter.notify, 48), 10)
		ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter.notify := input), "ini" vars.poe_version "\lootfilter.ini", "settings", "sync notification")
		;######################################################
		Case V1InStr(check, "modifierkey_"):
		ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter.modifier_key := control), "ini" vars.poe_version "\lootfilter.ini", "settings", "modifier key")
		LLKGui.Control("+cLime", cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("+cWhite", vars.hwnd.settings["modifierkey_" (control = "ctrl" ? "alt" : "ctrl")])
		LLKGui.Control("movedraw", vars.hwnd.settings["modifierkey_" (control = "ctrl" ? "alt" : "ctrl")])
		;######################################################
		Case V1InStr(check, "font_"):
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.lootfilter.fSize := settings.general.fSize
			Else settings.lootfilter.fSize += (control = "minus" && settings.lootfilter.fSize > 6 ? -1 : (control = "plus" ? 1 : 0))
			LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.lootfilter.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.lootfilter.fSize, "ini" vars.poe_version "\lootfilter.ini", "settings", "font-size")
		LLK_FontDimensions(settings.lootfilter.fSize, &height, &width), settings.lootfilter.fWidth := width, settings.lootfilter.fHeight := height
		LLK_FontDimensions(settings.lootfilter.fSize - 2, &height, &width), settings.lootfilter.fWidth2 := width, settings.lootfilter.fHeight2 := height
		If WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor()
		;######################################################
		Case V1InStr(check, "color_"):
		If (vars.system.click = 2)
			RGB := settings.lootfilter["color_" control "_default"]
		Else RGB := RGB_Picker(settings.lootfilter["color_" control])

		If Blank(RGB)
			Return
		settings.lootfilter["color_" control] := RGB
		ErrorLevel := EUI_Status(IniWrite, "`"" (vars.system.click = 2 ? "" : RGB) "`"", "ini" vars.poe_version "\lootfilter.ini", "UI", control " color")
		Settings_menu("filterspoon")
		If WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor()
		;######################################################
		Case V1InStr(check, "preset_"):
		v_type := V1SubStr(check, 1, V1InStr(check, "preset_") - 1)
		For key, hwnd in vars.hwnd.settings
			If V1InStr(key, v_type "preset_")
			{
				LLKGui.Control("+c" (V1InStr(key, control) ? "Lime" : "White"), hwnd)
				LLKGui.Control("movedraw", hwnd)
			}
		vars.lootfilter_tester[v_type] := control
		LLKGui.Control("", vars.hwnd.settings[v_type "value"], settings.lootfilter[v_type "_" control])
		;######################################################
		Case V1InStr(check, "value"):
		v_type := V1SubStr(check, 1, V1InStr(check, "value") - 1), ranges := V1Map("size", V1Array(10, 45), "opacity", V1Array(50, 255), "volume", V1Array(0, 300)), ranges[v_type].InsertAt(2, settings.lootfilter[v_type "_" vars.lootfilter_tester[v_type]])
		increments := V1Map("size", 1, "opacity", 5, "volume", 10)
		input := Gui_Slider(cHWND, ranges[v_type], (v_type = "size" ? 10 : 15),, increments[v_type])
		If (input = settings.lootfilter[v_type "_" vars.lootfilter_tester[v_type]])
			Return
		ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter[v_type "_" vars.lootfilter_tester[v_type]] := input), "ini" vars.poe_version "\lootfilter.ini", "UI", vars.lootfilter_tester[v_type] " " v_type)
		If WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor()
		EUI_Status(ControlFocus, vars.hwnd.settings.enable)
		;######################################################
		Case V1InStr(check, "reset_"):
		For index, val in V1Array("minimum", "medium", "maximum")
			ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter[control "_" val] := settings.lootfilter.defaults[control][val]), "ini" vars.poe_version "\lootfilter.ini", "UI", val " " control)
		Settings_menu("filterspoon")
		;######################################################
		Case (check = "sound_tag"):
		input := LLK_ControlGet(cHWND)
		If !Blank(input)
		{
			LLKGui.Control("+c" (input != LLK_HasVal(settings.lootfilter.sound_tags, vars.lootfilter_tester.sound_index) ? "Red" : "Black"), vars.hwnd.settings.sound_tag)
			LLKGui.Control("movedraw", vars.hwnd.settings.sound_tag)
		}
		;######################################################
		Case (check = "sound_ok"):
		input := LLK_ControlGet(vars.hwnd.settings.sound_tag)
		If IsNumber(input)
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),,,,, "Red")
			Return
		}
		input := (Blank(input) ? vars.lootfilter_tester.sound_index : input)
		settings.lootfilter.sound_tags.Delete(vars.lootfilter_tester.sound), settings.lootfilter.sound_tags[input] := vars.lootfilter_tester.sound_index
		ErrorLevel := EUI_Status(IniWrite, "`"" input "`"", "ini" vars.poe_version "\lootfilter.ini", "sounds", vars.lootfilter_tester.sound_index)
		vars.lootfilter_tester.sound := input, Settings_menu("filterspoon")
		If vars.hwnd.lootfilter.main && WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor()
		;######################################################
		Case V1InStr(check, "tester_"):
			If (control = "test")
				Lootfilter_TesterDump(), vars.lootfilter.tester_applied := 1
			Else
			{
				vars.lootfilter.tester_applied := 0
				LLKGui.Control("+cWhite", vars.hwnd.settings.tester_restore)
				LLKGui.Control("+c" vars.settings.cButtons " +Background" vars.settings.cButtons2, vars.hwnd.settings.tester_restore_bar)
			}
			A_Clipboard := "/itemfilter " (control = "test" || vars.lootfilter.modifications["profile" settings.lootfilter.profile].Count() > 1 ? "FilterSpoon" (control = "test" ? "_tester" : "") : settings.lootfilter.active_filter)
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
			ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
			If ErrorLevel
			{
				LLK_ToolTip(Lang_Trans("global_errorpaste"), 2,,,, "Red")
				Return
			}
			SendInput("{ENTER}")
			Sleep(100)
			SendInput("^{a}^{v}{ENTER}")
		;######################################################
		Case check:
			LLK_ToolTip("no action")
			Return
	}
}

Settings_macros()
{
	global vars, settings
	static sMenu := "", fSize := "", wHotkey := "", wHeader := ""

	hHotkey := hHeader := changes := hwnd := handle := hwnd1 := ""
	If (fSize != settings.general.fSize) || (settings.macros.sMenu != sMenu)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_hotkey",,, 1), Lang_Trans("global_save")), fSize, &wHotkey, &hHotkey)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_macros_fasttravel"), Lang_Trans("m_macros_custom")), fSize, &wHeader, &hHeader,,, 0,,, "underline bold")
		For key, hbm in vars.pics.settings_macros
			DeleteObject(hbm)
		vars.pics.settings_macros := V1Map(), sMenu := settings.macros.sMenu
	}

	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, margin := vars.settings.xMargin, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth
	fHeight := settings.general.fHeight, radius := settings.general.radius

	If (changes := vars.help.settings["recentchanges chat macros"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges chat macros",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",,,,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Chat-Macros")
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",,,,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " poe.wiki ", "settings_website||",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://www.poe" V1StrReplace(vars.poe_version, " ") "wiki.net/wiki/Chat#Commands"

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys", " " Lang_Trans("m_general_menuwidget",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_macros2", "–", "settings_font-size", "hwnd.settings.widget_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_macros2", settings.macros.sMenu, "settings_font-size|", "hwnd.settings.widget_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_macros2", "+", "settings_font-size||", "hwnd.settings.widget_plus", V1Array(0, slop, 0, slop),,, cButtons)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " h" settings.general.fHeight " BackgroundTrans", Lang_Trans("m_macros_fasttravel"))
	LLKGui.Font(v_GUI, "norm")

	xPos := x_anchor + 2*settings.general.fWidth + Max(wHeader, 2*settings.general.fWidth + V1Round(settings.general.fWidth * 3.2 * 4.5))
	Gui_Label(v_GUI, "Hidden ys x" xPos " w" wHotkey " Center gSettings_macros2 cRed", Lang_Trans("global_save"),, V1Array("hwnd.settings.hotkeysave_fasttravel", "_bar"), V1Array(slop, 0, slop, 0),, "push FF0000", cButtons)
	Gui_Label(v_GUI, "xp yp w" wHotkey " Center", Lang_Trans("global_hotkey",,, 1), "settings_macros fast-travel",, V1Array(slop, 0, slop, 0))

	Gui_Label(v_GUI, "ys x+0 w" 6*fWidth,, "settings_macros hotkeys",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center  gSettings_macros2 cBlack", settings.macros.hotkey_fasttravel)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.hotkey_fasttravel := hwnd

	height := V1Round(settings.general.fWidth * 3.2) + 4
	For index, travel in vars.macros.fasttravels
	{
		If !vars.pics.settings_macros[travel]
			vars.pics.settings_macros[travel] := LLK_ImageCache("img\GUI\radial menu\" travel ".png",, height)
		LLKGui.Add(v_GUI, "Pic", (index = 1 ? "Section xs" : "ys x+" fWidth/2) " BackgroundTrans", "HBitmap:*" vars.pics.settings_macros[travel])
		hwnd := Gui_Label(v_GUI, "xp yp wp hp-2 gSettings_macros2",, "settings_macros " travel, V1Array("hwnd.settings.fasttravel_" travel, "_bar", "_toggle"), slop, radius, "push FFFF00", cButtons)

		If !settings.macros[travel]
			LLKGui.Control("+Hidden", hwnd.back)
	}

	LLKGui.Font(v_GUI, "bold underline")
	hwnd := LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " h" settings.general.fHeight "  BackgroundTrans", Lang_Trans("m_macros_custom"))
	vars.hwnd.settings.header_custom := hwnd
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Hidden xp yp wp Center gSettings_macros2 cRed", " " Lang_Trans("global_save") " ",, V1Array("hwnd.settings.custommacros_save", "_bar"), slop,, "push FF0000")

	Gui_Label(v_GUI, "Hidden ys x" xPos " w" wHotkey " Center gSettings_macros2 cRed", Lang_Trans("global_save"),, V1Array("hwnd.settings.hotkeysave_custommacros", "_bar"), V1Array(slop, 0, slop, 0),, "push FF0000", cButtons)
	Gui_Label(v_GUI, "xp yp w" wHotkey " Center", Lang_Trans("global_hotkey",,, 1), "settings_macros custom",, V1Array(slop, 0, slop, 0))

	Gui_Label(v_GUI, "ys x+0 w" 6*fWidth,, "settings_macros hotkeys|",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center  gSettings_macros2 cBlack", settings.macros.hotkey_custommacros)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.hotkey_custommacros := hwnd

	wEdit := Max(wHeader, 2*settings.general.fWidth + V1Round(settings.general.fWidth * 3.2 * 4.5)) + wHotkey - settings.general.fHeight + 4*settings.general.fWidth
	Loop 9
	{
		Gui_Label(v_GUI, "Section xs w" fHeight " Center gSettings_macros2", A_Index - 1, "settings_macros enable" handle, V1Array("hwnd.settings.enable_" A_Index - 1, "_bar", "_toggle"), V1Array(slop, 0, slop, 0),, "push FFFF00", cButtons)
		If !(settings.macros["enable_" A_Index - 1] && (!Blank(settings.macros["label_" A_Index - 1]) || A_Index = 1) && !Blank(settings.macros["command_" A_Index - 1]))
			LLKGui.Control("+Hidden", vars.hwnd.settings["enable_" A_Index - 1 "_bar"])
		Gui_Label(v_GUI, "ys x+0 w" 4*fWidth,, (A_Index != 1 ? "settings_macros label" handle : ""),,,,, (A_Index != 1 ? "0x50" cButtons : 0))
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack  Limit3 gSettings_macros2" (A_Index = 1 ? " Hidden" : ""), settings.macros["label_" A_Index - 1])
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		Gui_Label(v_GUI, "ys x+0 w" wEdit,, (A_Index != 1 ? "settings_macros command" handle : ""),, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_macros2", settings.macros["command_" A_Index - 1])
		LLKGui.Font(v_GUI, "s" settings.general.fSize)

		If (A_Index != 1)
			vars.hwnd.settings["label_" A_Index - 1] := hwnd
		vars.hwnd.settings["command_" A_Index - 1] := hwnd1, handle .= "|"
	}
}

Settings_macros2(cHWND)
{
	global vars, settings

	check := ErrorLevel := height := width := input := label := command := xControl := ""
	yControl := wControl := hControl := modified := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "widget_")
		ErrorLevel := !KeyWait("LButton")

	Switch
	{
		Case V1InStr(check, "widget_"):
			While GetKeyState("LButton", "P")
			{
				If (control = "minus")
					settings.macros.sMenu -= (settings.macros.sMenu > 10 ? 1 : 0)
				Else If (control = "reset")
					settings.macros.sMenu := Max(settings.general.fSize, 10)
				Else settings.macros.sMenu += 1
				LLKGui.Control("Text", vars.hwnd.settings.widget_reset, settings.macros.sMenu)
				Sleep(150)
			}
			ErrorLevel := EUI_Status(IniWrite, settings.macros.sMenu, "ini" vars.poe_version "\chat macros.ini", "settings", "menu-widget size")
			LLK_FontDimensions(settings.macros.sMenu, &height, &width), settings.macros.wMenu := width
			For key, hbm in vars.pics.radial.macros
				DeleteObject(hbm)
			vars.pics.radial.macros := V1Map(), Settings_menu("macros")

		Case V1InStr(check, "fasttravel_"):
			ErrorLevel := EUI_Status(IniWrite, (settings.macros[control] := !settings.macros[control]), "ini" vars.poe_version "\chat macros.ini", "settings", "enable " control)
			LLKGui.Control((settings.macros[control] ? "-" : "+") "Hidden", vars.hwnd.settings["fasttravel_" control "_bar"])

		Case V1InStr(check, "hotkey_"):
			input := LLK_ControlGet(cHWND)
			LLKGui.Control((input != settings.macros["hotkey_" control] ? "-" : "+") "Hidden", vars.hwnd.settings["hotkeysave_" control])
			LLKGui.Control((input != settings.macros["hotkey_" control] ? "-" : "+") "Hidden", vars.hwnd.settings["hotkeysave_" control "_bar"])

		Case V1InStr(check, "hotkeysave_"):
			input := LLK_ControlGet(vars.hwnd.settings["hotkey_" control])
			If Blank(input) || GetKeyVK(input)
			{
				HotIfWinActive("ahk_group poe_ahk_window")
				If !Blank(settings.macros["hotkey_" control])
					EUI_Hotkey(Hotkeys_Convert(settings.macros["hotkey_" control]), "Macro_" control, "Off")
				If !Blank(input)
					EUI_Hotkey(Hotkeys_Convert(input), "Macro_" control, "On")
				ErrorLevel := EUI_Status(IniWrite, "`"" (settings.macros["hotkey_" control] := input) "`"", "ini" vars.poe_version "\chat macros.ini", "settings", control " hotkey")
				Settings_menu("macros")
			}
			Else LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5,,,, "Red")

		Case V1InStr(check, "enable_"):
			If Blank(LLK_ControlGet(vars.hwnd.settings["label_" control])) && (control != 0) || Blank(LLK_ControlGet(vars.hwnd.settings["command_" control]))
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.macros["enable_" control] := !settings.macros["enable_" control]), "ini" vars.poe_version "\chat macros.ini", "macros", "enable " control)
			LLKGui.Control((settings.macros["enable_" control] ? "-" : "+") "Hidden", vars.hwnd.settings["enable_" control "_bar"])

		Case V1InStr(check, "command_"):
			input := LLK_ControlGet(cHWND)
			LLKGui.Control("+c" (input != settings.macros["command_" control] ? "Red" : "Black"), cHWND)
			LLKGui.Control("movedraw", cHWND)

		Case V1InStr(check, "label_"):
			input := LLK_ControlGet(cHWND)
			LLKGui.Control("+c" (input != settings.macros["label_" control] ? "Red" : "Black"), cHWND)
			LLKGui.Control("movedraw", cHWND)

		Case (check = "custommacros_save"):
			Loop 9
			{
				label := LLK_ControlGet(vars.hwnd.settings["label_" A_Index - 1]), command := LLK_ControlGet(vars.hwnd.settings["command_" A_Index - 1])
				If !Blank(label) && Blank(command) || Blank(label) && !Blank(command) && (A_Index != 1)
				{
					EUI_Position(WinGetPos, &xControl, &yControl, &wControl, &hControl, "ahk_id " vars.hwnd.settings[(Blank(label) ? "label" : "command") "_" A_Index - 1])
					LLK_ToolTip(Lang_Trans("global_errorname"), 2, xControl, yControl + hControl,, "Red")
					Return
				}
				If (label != settings.macros["label_" A_Index - 1])
					ErrorLevel := EUI_Status(IniWrite, "`"" (settings.macros["label_" A_Index - 1] := label) . (Blank(label) ? "blank" : "") "`"", "ini" vars.poe_version "\chat macros.ini", "macros", "label " A_Index - 1)
				If (command != settings.macros["command_" A_Index - 1])
					ErrorLevel := EUI_Status(IniWrite, "`"" (settings.macros["command_" A_Index - 1] := command) . (Blank(command) ? "blank" : "") "`"", "ini" vars.poe_version "\chat macros.ini", "macros", "command " A_Index - 1)
			}
			Settings_menu("macros")
	}

	If V1InStr(check, "command_") || V1InStr(check, "label_")
	{
		Loop 9
			If (LLK_ControlGet(vars.hwnd.settings["label_" A_Index - 1]) != settings.macros["label_" A_Index - 1]) || (LLK_ControlGet(vars.hwnd.settings["command_" A_Index - 1]) != settings.macros["command_" A_Index - 1])
			{
				modified := 1
				Break
			}
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.custommacros_save)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.custommacros_save_bar)
		LLKGui.Control((modified ? "+" : "-") "Hidden", vars.hwnd.settings.header_custom)
	}
}

Settings_mapinfo()
{
	global vars, settings, db
	static fSize := "", wDDL := "", wMapRolls := ""

	hwnd := hDDL := h := DDL := label := hwnd1 := ini := check := ""
	text := color := style := show := v_tooltip := x1 := y1 := w1 := ""
	h1 := search := added := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, margin := vars.settings.xMargin, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight
	fWidth := settings.general.fWidth

	If (settings.general.lang_client = "unknown")
	{
		Settings_unsupported()
		Return
	}

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_mapinfo2", " " Lang_Trans("global_enable") " ", "settings_mapinfo enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.mapinfo)

	If settings.features.mapinfo && vars.help.settings["recentchanges map-info"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges map-info",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Map-info-panel")

	If !settings.features.mapinfo
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_posleft"), Lang_Trans("m_general_posright"), Lang_Trans("m_general_postop"), Lang_Trans("m_general_posbottom")), fSize, &wDDL, &hDDL)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_mapinfo_maprolls")), fSize, &wMapRolls, &h), wMapRolls := Max(wMapRolls, 5*fWidth + 2*fHeight)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_activation",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_mapinfo2", " " Lang_Trans("global_toggle") " ", "settings_mapinfo toggle", "hwnd.settings.activation_toggle",,,, cButtons, V1Array((settings.mapinfo.activation = "toggle"), "White"))
	Gui_Label(v_GUI, "ys x+0 gSettings_mapinfo2", " " Lang_Trans("global_hold") " ", "settings_mapinfo hold", "hwnd.settings.activation_hold",,,, cButtons, V1Array((settings.mapinfo.activation = "hold"), "White"))
	Gui_Label(v_GUI, "ys x+0 gSettings_mapinfo2", " " Lang_Trans("global_shiftclick") " ", "settings_mapinfo shift-click", "hwnd.settings.shiftclick", V1Array(0, slop, 0, slop),,, cButtons, settings.mapinfo.trigger)
	xMax := Max(x_anchor + 32*fWidth, LLK_ControlGetPos(vars.hwnd.settings.shiftclick).xMax)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_position") " ",,, V1Array(slop, 0, slop, 0))
	DDL := V1Array(Lang_Trans("m_general_postop"), Lang_Trans("m_general_posbottom"), Lang_Trans("m_general_posleft"), Lang_Trans("m_general_posright")), current := DDL[settings.mapinfo.position]
	Gui_Label(v_GUI, "ys x+0 w" wDDL " Center gSettings_mapinfo2 cLime", current, "settings_mapinfo position", "hwnd.settings.position", V1Array(0, slop, 0, slop),,, cButtons)
	vars.ddl.mapinfo_position := V1Map("current", current, "cHWND", vars.hwnd.settings.position, "list", DDL.Clone(), "color", vars.settings.cButtons, "fSize", fSize)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_mapinfo2", " " Lang_Trans("m_mapinfo_sidepanel") " ", "settings_mapinfo tab", "hwnd.settings.tabtoggle", V1Array(0, 1, 0, 1),,, cButtons, settings.mapinfo.tabtoggle)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_mapinfo2", settings.mapinfo.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_maps") " ", "settings_mapinfo mapmod colors",, V1Array(slop, 0, slop, 0)), handle := "", highlight := settings.mapinfo.roll_highlight
	Loop 4
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2 c" settings.mapinfo.color[A_Index], A_Index, "settings_mapinfo colors" handle, "hwnd.settings.color_" A_Index, (A_Index = 4 ? V1Array(0, slop, 0, slop) : 0),,, cButtons), handle .= "|"

	If !vars.poe_version
	{
		Gui_Label(v_GUI, "ys", " " Lang_Trans("m_mapinfo_logbooks",,, 1) " ", "settings_mapinfo mapmod colors|",, V1Array(slop, 0, slop, 0))
		Loop 4
			Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2 c" settings.mapinfo.eColor[A_Index], A_Index, "settings_mapinfo colors" handle, "hwnd.settings.colorlogbook_" A_Index, (A_Index = 4 ? V1Array(0, slop, 0, slop) : 0),,, cButtons), handle .= "|"
		xMax := Max(xMax, LLK_ControlGetPos(vars.hwnd.settings.colorlogbook_4).xMax)
	}

	count := settings.mapinfo.roll_types.Count()
	Gui_Label(v_GUI, "Section xs gSettings_mapinfo2" (highlight ? " w" wMapRolls " Center" : ""), " " Lang_Trans("m_mapinfo_maprolls") " ", "settings_mapinfo roll highlight", "hwnd.settings.roll_highlight", V1Array(1, !highlight,!highlight, !highlight),,, cButtons, highlight)
	If settings.mapinfo.roll_highlight
	{
		Gui_Label(v_GUI, "xs y+0 w" 5*fWidth " Center c" settings.mapinfo.roll_colors.1, "117" Lang_Trans("maps_stats", 2), "settings_mapinfo roll colors",, V1Array(0, 0, 1, 0),,, settings.mapinfo.roll_colors.2)
		Gui_Label(v_GUI, "yp x+0 w" fHeight " gSettings_mapinfo2",, "settings_mapinfo roll colors|", "hwnd.settings.rollcolor_1",,, "push 000000", settings.mapinfo.roll_colors.1)
		Gui_Label(v_GUI, "yp x+0 w" fHeight " gSettings_mapinfo2",, "settings_mapinfo roll colors||", "hwnd.settings.rollcolor_2",,, "push 000000", settings.mapinfo.roll_colors.2)
		handle := "", xMax := Max(xMax, LLK_ControlGetPos(vars.hwnd.settings.rollcolor_2).xMax)

		For index, val in settings.mapinfo.roll_types
		{
			label := (val ? Lang_Trans("maps_stats" . V1StrReplace(vars.poe_version, " "), A_Index + 1) : "")
			Gui_Label(v_GUI, (V1InStr("14", A_Index) ? "Section " (A_Index = 1 ? "ys x+0" : "xs y+0") : "ys x+0") " w" fHeight " Center", label, "settings_mapinfo requirements" handle,,,,, (val ? "" : settings.general.cButtons2))
			Gui_Label(v_GUI, "ys x+0 w" 3*fWidth,, "settings_mapinfo requirements|" handle,, V1Array(0, (A_Index = 3), 0, (A_Index = 6)),,, (val ? "0x50" cButtons : settings.general.cButtons2)), handle .= "||"
			LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
			If val
			{
				hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack Number  Limit3 gSettings_mapinfo2", settings.mapinfo.roll_requirements[val])
				vars.hwnd.settings["thresh_" val] := hwnd1
			}
			LLKGui.Font(v_GUI, "s" settings.general.fSize)
		}
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section x" x_anchor " y+" vars.settings.spacing " h" settings.general.fHeight " BackgroundTrans", Lang_Trans("m_mapinfo_modsettings"))
	LLKGui.Font(v_GUI, "norm")
	hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["settings_mapinfo mod settings"] := hwnd

	Gui_Label(v_GUI, "ys gSettings_mapinfo2", " " Lang_Trans("m_mapinfo_reset") " ", "settings_mapinfo reset tiers", "hwnd.settings.reset_tiers", slop,,, cButtons)
	xMax := Max(xMax, LLK_ControlGetPos(vars.hwnd.settings.reset_tiers).xMax)

	If !IsObject(db.mapinfo)
		DB_Load("mapinfo")

	xLast := wLast := 0
	For ID, val in settings.mapinfo.pinned
	{
		If (A_Index = 1)
			Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_mapinfo_pinned",,, 1) " ",,, slop), ini := settings.mapinfo.IDs
		If !(check := LLK_HasVal(db.mapinfo.mods, ID,,,, 1)) || !val
			Continue

		ID := Format("{:03}", ID), text := db.mapinfo.mods[check].text, text := V1InStr(text, ":") ? V1SubStr(text, 1, V1InStr(text, ":") - 1) : text, color := settings.mapinfo.color[!Blank(check := ini[ID].rank) ? check : 0]
		style := (xLast + wLast + StrLen(" " text " ") * settings.general.fWidth + fHeight >= xMax) ? "xs Section" : "ys", show := !Blank(check := ini[ID].show) ? check : 1
		If !show
			LLKGui.Font(v_GUI, "strike")
		Gui_Label(v_GUI, style " c" color, " " text " ",, "hwnd.settings.mapmod_" ID, V1Array(slop, 0, slop, 0),,, 0)
		LLKGui.Font(v_GUI, "Norm Bold")
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2 cRed", "–",, "hwnd.settings.unpin_" ID, V1Array(0, slop, 0, slop),,, cButtons)
		EUI_Position(ControlGetPos, &xLast, , &wLast, , vars.hwnd.settings["unpin_" ID])
		LLKGui.Font(v_GUI, "Norm")
	}

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("m_mapinfo_modsearch",,, 1) " ", v_tooltip,, V1Array(slop, 0, slop, 0))
	hwnd1 := LLKGui.Add(v_GUI, "Button", "xp yp wp hp Hidden Default  gSettings_mapinfo2", "OK")
	EUI_Position(ControlGetPos, &x1, &y1, &w1, &h1, hwnd1)
	Gui_Label(v_GUI, "ys x+0 w" (settings.general.fWidth * vars.settings.min_width) - w1,, "settings_mapinfo modsearch",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "norm s" settings.general.fSize - 4)
	hwnd2 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_mapinfo2", vars.settings.mapinfo_search)
	vars.hwnd.settings.modsearch := hwnd2, vars.hwnd.settings.modsearch_ok := hwnd1
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	If (search := vars.settings.mapinfo_search)
	{
		For outer in V1Array("", "")
		{
			If (outer = 2) && (added.Count() > 10)
			{
				LLKGui.Add(v_GUI, "Text", "xs Section cRed BackgroundTrans", " " Lang_Trans("global_match", 2))
				Return
			}
			added := V1Map()
			For v_mod, v_object in db.mapinfo.mods
			{
				If !V1InStr(v_mod, search) || added[v_object.ID] || settings.mapinfo.pinned[v_object.ID]
					Continue
				style := !added.Count() || (xLast + wLast + StrLen(" " text " ") * settings.general.fWidth + fHeight >= xMax) ? "xs Section" : "ys", added[v_object.ID] := 1
				If (outer = 1)
					Continue
				ID := Format("{:03}", v_object.ID), color := settings.mapinfo.color[!Blank(check := ini[ID].rank) ? check : 0]
				show := !Blank(check := ini[ID].show) ? check : 1, text := V1InStr(v_object.text, ":") ? V1SubStr(v_object.text, 1, V1InStr(v_object.text, ":") - 1) : v_object.text
				If !show
					LLKGui.Font(v_GUI, "strike")
				hwnd := Gui_Label(v_GUI, style " c" color, " " text " ",, "hwnd.settings.mapmod_" ID, V1Array(slop, 0, slop, 0),,, 0).back
				LLKGui.Font(v_GUI, "Norm Bold")
				EUI_Position(ControlGetPos, &xLast, , &wLast, , hwnd)

				Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_mapinfo2 cLime", "+",, "hwnd.settings.pin_" ID, V1Array(0, slop, 0, slop),,, cButtons)
				LLKGui.Font(v_GUI, "Norm")
			}
		}
	}
}

Settings_mapinfo2(cHWND)
{
	global vars, settings

	check := ErrorLevel := input := height := width := color := picked_rgb := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)font_|reset_tiers")
		ErrorLevel := !KeyWait("LButton")

	Switch check
	{
		Case "enable":
			ErrorLevel := EUI_Status(IniWrite, (settings.features.mapinfo := !settings.features.mapinfo), "ini" vars.poe_version "\config.ini", "features", "enable map-info panel")
			Settings_menu("map-info")
			LLK_Overlay(vars.hwnd.mapinfo.main, "destroy")
		Case "activation_toggle":
			ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.activation := "toggle"), "ini" vars.poe_version "\map info.ini", "settings", "activation")
			LLKGui.Control("+cLime", cHWND)
			LLKGui.Control("movedraw", cHWND)
			LLKGui.Control("+cWhite", vars.hwnd.settings.activation_hold)
			LLKGui.Control("movedraw", vars.hwnd.settings.activation_hold)
		Case "activation_hold":
			ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.activation := "hold"), "ini" vars.poe_version "\map info.ini", "settings", "activation")
			LLKGui.Control("+cLime", cHWND)
			LLKGui.Control("movedraw", cHWND)
			LLKGui.Control("+cWhite", vars.hwnd.settings.activation_toggle)
			LLKGui.Control("movedraw", vars.hwnd.settings.activation_toggle)
		Case "shiftclick":
			settings.mapinfo.trigger := !settings.mapinfo.trigger, Settings_ScreenChecksValid()
			ErrorLevel := EUI_Status(IniWrite, settings.mapinfo.trigger, "ini" vars.poe_version "\map info.ini", "settings", "enable shift-clicking")
			LLKGui.Control("+c" (settings.mapinfo.trigger ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "position":
			input := Gui_DropDownList(vars.ddl.mapinfo_position, LLK_WinGetPos(cHWND, "array"), "Center", 1)
			If Blank(input) || IsObject(input) && Blank(input.1 . input.2)
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.position := input.2), "ini" vars.poe_version "\map info.ini", "settings", "position")
			vars.ddl.mapinfo_position.current := input.1
		Case "tabtoggle":
			ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.tabtoggle := !settings.mapinfo.tabtoggle), "ini" vars.poe_version "\map info.ini", "settings", "show panel while holding tab")
			LLKGui.Control("+c" (settings.mapinfo.tabtoggle ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "modsearch":
			LLKGui.Control("+cBlack", cHWND)
		Case "modsearch_ok":
			vars.settings.mapinfo_search := LLK_ControlGet(cHWND := vars.hwnd.settings.modsearch), Settings_menu("map-info",, 0)
			Return
		Case "reset_tiers":
			If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings.reset_tiers_bar, "LButton",,, 500, "Red", vars.settings.cButtons)
			{
				For key, val in IniBatchRead("ini" vars.poe_version "\map info.ini")
					If !IsNumber(key)
						Continue
					Else
					{
						key := (key < 100 ? "0" : "") . (key < 10 ? "0" : "") . key
						ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\map info.ini", key)
					}
				Init_mapinfo(), Settings_menu("map-info")
			}
			Else Return
		Default:
			If V1InStr(check, "font_")
			{
				While GetKeyState("LButton", "P")
				{
					If (control = "reset")
						settings.mapinfo.fSize := settings.general.fSize
					Else settings.mapinfo.fSize += (control = "minus") ? -1 : 1, settings.mapinfo.fSize := (settings.mapinfo.fSize < 6) ? 6 : settings.mapinfo.fSize
					LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.mapinfo.fSize)
					Sleep(150)
				}
				ErrorLevel := EUI_Status(IniWrite, settings.mapinfo.fSize, "ini" vars.poe_version "\map info.ini", "settings", "font-size")
				LLK_FontDimensions(settings.mapinfo.fSize, &height, &width), settings.mapinfo.fWidth := width, settings.mapinfo.fHeight := height
			}
			Else If (check = "roll_highlight")
			{
				ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.roll_highlight := !settings.mapinfo.roll_highlight), "ini" vars.poe_version "\map info.ini", "settings", "highlight map rolls")
				Settings_menu("map-info")
			}
			Else If V1InStr(check, "thresh_")
			{
				ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.roll_requirements[control] := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\map info.ini", "UI", control " requirement")
				Return
			}
			Else If V1InStr(check, "rollcolor")
			{
				ErrorLevel := !KeyWait("LButton")
				ErrorLevel := !KeyWait("RButton")
				color := (vars.system.click = 1) ? RGB_Picker(settings.mapinfo.roll_colors[control]) : (control = 1 ? "000000" : "FFFF00")
				If Blank(color)
					Return
				ErrorLevel := EUI_Status(IniWrite, "`"" (settings.mapinfo.roll_colors[control] := color) "`"", "ini" vars.poe_version "\map info.ini", "UI", "map rolls " (control = 1 ? "text" : "back") " color")
				Settings_menu("map-info")
			}
			Else If V1InStr(check, "color")
			{
				key := V1InStr(check, "color_") ? "color" : "eColor"
				If (vars.system.click = 1)
					picked_rgb := RGB_Picker(settings.mapinfo[key][control])
				If (vars.system.click = 1) && Blank(picked_rgb)
					Return
				Else settings.mapinfo[key][control] := (vars.system.click = 1) ? picked_rgb : settings.mapinfo[V1InStr(check, "color_") ? "dColor" : "eColor_default"][control]

				ErrorLevel := EUI_Status(IniWrite, settings.mapinfo[key][control], "ini" vars.poe_version "\map info.ini", "UI", V1InStr(check, "color_") ? (control = 5 ? "header" : "difficulty " control) " color" : "logbook " control " color")
				Settings_menu()
			}
			Else If V1InStr(check, "pin_")
			{
				ErrorLevel := !KeyWait("LButton")
				If V1InStr(check, "unpin_")
				{
					settings.mapinfo.pinned.Delete(control)
					ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\map info.ini", "pinned", control)
				}
				Else ErrorLevel := EUI_Status(IniWrite, (settings.mapinfo.pinned[control] := 1), "ini" vars.poe_version "\map info.ini", "pinned", control)
				Settings_menu("map-info",, 0)
				Return
			}
			Else LLK_ToolTip("no action")

			If WinExist("ahk_id " vars.hwnd.mapinfo.main)
				Mapinfo_Parse(0, vars.poe_version), Mapinfo_GUI(GetKeyState(vars.hotkeys.tab, "P") ? 2 : 0)
	}
}

Settings_maptracker()
{
	global vars, settings
	static fSize := "", wMaps := "", wOn := "", wKills := "", wContent := "", wMapinfo := "", wSideArea := "", wLoot := "", wColumns := "", wContentHeader := ""

	hwnd := columns := column := column2 := hMaps := hOn := hKills := hContent := ""
	hMapinfo := hSideArea := hLoot := h := wContentHeader2 := w := style := added := ""
	general_mechanics := color := hwnd1 := handle := ingame_dialogs := dialogs := width := screens := ""
	hwnd2 := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight, fWidth := settings.general.fWidth
	radius := settings.general.radius, kills := settings.maptracker.kills, mechanics := settings.maptracker.mechanics, cButtons2 := settings.general.cButtons2, enabled := settings.features.maptracker
	If (settings.general.lang_client = "unknown")
	{
		Settings_unsupported()
		Return
	}

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_maptracker2", " " Lang_Trans("global_enable") " ", "settings_maptracker enable", "hwnd.settings.enable", slop,,, cButtons, enabled)

	If settings.features.maptracker && vars.help.settings["recentchanges map-tracker"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges map-tracker",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, !enabled, 0, !enabled),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Map‐Tracker")

	If !settings.features.maptracker
		Return

	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"
	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize, columns := V1Array(V1Array(), V1Array(), V1Array(), V1Array()), column := 1, wColumns := V1Array(), column2 := 1
		LLK_PanelDimensions(V1Array(Lang_Trans("global_maps"), Lang_Trans("global_meta",,, 1)), fSize, &wMaps, &hMaps)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_on"), Lang_Trans("global_off")), fSize, &wOn, &hOn)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_maptracker_kills"), Lang_Trans("global_omnikey", 2)), fSize, &wKills, &hKills)
		LLK_PanelDimensions(V1Array(Lang_Trans("maptracker_content")), fSize, &wContent, &hContent)
		LLK_PanelDimensions(V1Array(Lang_Trans("ms_map-info")), fSize, &wMapinfo, &hMapinfo)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_maptracker_sidearea"), (vars.poe_version ? "" : Lang_Trans("m_maptracker_loot"))), fSize, &wSideArea, &hSideArea)
		If !vars.poe_version
			LLK_PanelDimensions(V1Array(Lang_Trans("m_maptracker_loot")), fSize, &wLoot, &hLoot)
		Else wLoot := 0

		LLK_PanelDimensions(V1Array(Lang_Trans("maptracker_content") . Lang_Trans("global_colon") " " Lang_Trans("m_maptracker_dialogue",,, 1)), fSize, &wContentHeader, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("maptracker_content") . Lang_Trans("global_colon") " " Lang_Trans("m_maptracker_screen",,, 1)), fSize, &wContentHeader2, &h)
		For mechanic, v_type in vars.maptracker.mechanics
			If (v_type != 1)
				Continue
			Else columns[column].Push(Lang_Trans("mechanic_" mechanic)), column := (column != 4 ? column + 1 : 1)

		For mechanic, v_type in vars.maptracker.mechanics
			If (v_type != 2)
				Continue
			Else columns[column2].Push(Lang_Trans("mechanic_" mechanic)), column2 := (column2 != 4 ? column2 + 1 : 1)

		For index, val in columns
			LLK_PanelDimensions(val, fSize, &w, &h), wColumns[index] := w

		wContentHeader := Max(wContentHeader, wContentHeader2)
		If (wContentHeader < wColumns.1 + wColumns.2 + wColumns.3 + wColumns.4)
			wContentHeader := wColumns.1 + wColumns.2 + wColumns.3 + wColumns.4
		Else wColumns.4 := wContentHeader - (wColumns.1 + wColumns.2 + wColumns.3)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_panelsize") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_maptracker2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_maptracker2", settings.maptracker.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_maptracker2", "+", "setings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_maptracker2", " " Lang_Trans("m_maptracker_bosstags") " ", "settings_maptracker rename", "hwnd.settings.rename",,,, cButtons, settings.maptracker.rename)
	Gui_Label(v_GUI, "ys x+0 gSettings_maptracker2", " " Lang_Trans("m_maptracker_pausehide") " ", "settings_maptracker hide", "hwnd.settings.hide", V1Array(0, 1, 0, 1),,, cButtons, settings.maptracker.hide)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_maptracker_tracking"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs w" wMaps " Center", Lang_Trans("global_meta",,, 1),,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_maptracker2", " " Lang_Trans("m_maptracker_notes") " ", "settings_maptracker notes", "hwnd.settings.notes",,,, cButtons, settings.maptracker.notes)

	Gui_Label(v_GUI, "ys x+0 gSettings_maptracker2", " " Lang_Trans("m_maptracker_character") " ", "settings_maptracker character", "hwnd.settings.character",,,, cButtons, settings.maptracker.character)

	Gui_Label(v_GUI, "ys x+0 gSettings_maptracker2", " " Lang_Trans("m_maptracker_league") " ", "settings_maptracker league", "hwnd.settings.league", V1Array(0, slop, 0, slop),,, cButtons, settings.maptracker.league)

	Gui_Label(v_GUI, "Section xs w" wMaps " h" 2*fHeight - 2 " Center 0x200", Lang_Trans("global_maps"),,, V1Array(slop, 0, slop, 0), radius)

	Gui_Label(v_GUI, "Section ys x+0 w" (kills ? wKills : wContent) " Center gSettings_maptracker2", Lang_Trans("m_maptracker_kills"), "settings_maptracker kill-tracker", "hwnd.settings.kills",,, (kills ? "push FFFF00" : ""), cButtons, kills)

	Gui_Label(v_GUI, "ys x+0 w" Max(wMapinfo, (kills ? wContent : wLoot)) " Center gSettings_maptracker2", Lang_Trans("ms_map-info"), "settings_maptracker mapinfo", "hwnd.settings.mapinfo",,,, cButtons, V1Array((settings.maptracker.mapinfo && settings.features.mapinfo), (!settings.features.mapinfo ? "FF8000" : settings.general.cDisabled)))

	Gui_Label(v_GUI, "ys x+0 w" Max(wSideArea, (kills ? wLoot : 0)) " Center gSettings_maptracker2", Lang_Trans("m_maptracker_sidearea"), "settings_maptracker side-content", "hwnd.settings.sidecontent", V1Array(0, slop, 0, 0),,, cButtons, settings.maptracker.sidecontent)

	If kills
		Gui_Label(v_GUI, "Section xs y+0 w" wKills " Center gSettings_maptracker2", Lang_Trans("global_omnikey", 2), "settings_maptracker kill-tracker omni-key", "hwnd.settings.kills_omnikey",,, "push FFFF00", cButtons, settings.maptracker.kills_omnikey), style := "ys x+0 w" Max(wContent, wMapinfo)
	Else style := "Section xs y+0 w" Max(wKills, wContent)

	Gui_Label(v_GUI, style " Center gSettings_maptracker2", Lang_Trans("maptracker_content"), "settings_maptracker mechanics", "hwnd.settings.mechanics",,,, cButtons, mechanics)
	If !vars.poe_version
		Gui_Label(v_GUI, "ys x+0 w" Max(wLoot, (kills ? wSideArea : wMapinfo)) " Center gSettings_maptracker2", Lang_Trans("m_maptracker_loot"), "settings_maptracker loot-tracker", "hwnd.settings.loot", V1Array(0, 0, 0, (kills && slop)),,, cButtons, settings.maptracker.loot)
	Else Gui_Label(v_GUI, "ys x+0 w" (kills ? wSideArea : wMapinfo),,,, V1Array(0, 0, 0, (kills && slop)),,, cButtons2)

	If !kills
		Gui_Label(v_GUI, "ys x+0 w" wSideArea,,,, V1Array(0, 0, 0, slop),,, cButtons2)

	If settings.maptracker.mechanics
	{
		added := 0
		If (general_mechanics := LLK_HasVal(vars.maptracker.mechanics, 0)) ; note: section currently empty -- keep it in case content such as nameless seer and reflecting mist returns
			For mechanic, v_type in vars.maptracker.mechanics
			{
				If v_type
					Continue
				added += 1, color := (settings.maptracker[mechanic] ? " cLime" : settings.general.cDisabled)
				hwnd := LLKGui.Add(v_GUI, "Text", (added = 1 ? "Section xs x+" vars.settings.xMargin " y+-1" : "ys") " Border BackgroundTrans gSettings_maptracker2 " color, " " Lang_Trans("mechanic_" mechanic) " ")
				hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  Background" vars.settings.cButtons2 " c" vars.settings.cButtons, 100)
				vars.hwnd.settings["mechanic_" mechanic] := hwnd, vars.hwnd.help_tooltips["settings_maptracker dialoguemechanic" handle] := hwnd1, handle .= "|"
			}

		Gui_Label(v_GUI, "Section xs" (!added ? " x" x_anchor : "") " w" wContentHeader, " " Lang_Trans("maptracker_content") . Lang_Trans("global_colon") " " Lang_Trans("m_maptracker_dialogue",,, 1), "settings_maptracker dialogue tracking",, V1Array(slop, slop, 0, 0))

		added := 0, ingame_dialogs := vars.maptracker.dialog := V1InStr(LLK_FileRead(vars.system.config), "output_all_dialogue_to_chat=true") ? 1 : 0, dialogs := LLK_HasVal(vars.maptracker.mechanics, 1,,, 1), column := 1
		For mechanic, v_type in vars.maptracker.mechanics
		{
			If (v_type != 1)
				Continue
			added += 1, color := (!ingame_dialogs ? " cRed" : settings.maptracker[mechanic] ? " cLime" : " c" settings.general.cDisabled)
			hwnd := Gui_Label(v_GUI, (V1RegExMatch(added, "^(1|5|9)$") ? "Section xs y+0" : "ys x+0") " w" wColumns[column] " Center gSettings_maptracker2" color, Lang_Trans("mechanic_" mechanic), "settings_maptracker dialoguemechanic" handle, "hwnd.settings.mechanic_" mechanic, V1Array(0, 0, (slop && !dialogs[added + 4] && V1RegExMatch(added, "^(1|5|9)$")), (slop && !Mod(added, 4) && added = dialogs[dialogs.MaxIndex()])),,, cButtons)
			handle .= "|", column := (column != 4 ? column + 1 : 1)
		}

		If Mod(added, 4)
			width := wContentHeader - (LLK_ControlGetPos(hwnd.back).xMax - x_anchor), Gui_Label(v_GUI, "ys x+0 w" width,,,, V1Array(0, 0, 0, slop),,, cButtons2)

		Gui_Label(v_GUI, "Section xs w" wContentHeader, " " Lang_Trans("maptracker_content") . Lang_Trans("global_colon") " " Lang_Trans("m_maptracker_screen",,, 1), "settings_maptracker screen tracking",, V1Array(slop, slop, 0, 0))
		handle := "", added := 0, screens := LLK_HasVal(vars.maptracker.mechanics, 2,,, 1), column := 1
		For mechanic, v_type in vars.maptracker.mechanics
		{
			If (v_type != 2)
				Continue
			added += 1, color := !FileExist("img\Recognition (" vars.client.h "p)\Mapping Tracker\" mechanic . vars.poe_version ".bmp") ? " cRed" : settings.maptracker[mechanic] ? " cLime" : " c" settings.general.cDisabled
			hwnd := Gui_Label(v_GUI, (V1RegExMatch(added, "^(1|5|9)$") ? "Section xs y+0" : "ys x+0") " w" wColumns[column] " Center gSettings_maptracker2" color, Lang_Trans("mechanic_" mechanic), "settings_maptracker screenmechanic" handle, "hwnd.settings.screenmechanic_" mechanic, V1Array(0, 0, (slop && !screens[added + 4] && V1RegExMatch(added, "^(1|5|9)$")), (slop && !Mod(added, 4) && added = screens[screens.MaxIndex()])),,, cButtons)
			handle .= "|", column := (column != 4 ? column + 1 : 1)
		}

		If Mod(added, 4)
			width := wContentHeader - (LLK_ControlGetPos(hwnd.back).xMax - x_anchor), Gui_Label(v_GUI, "ys x+0 w" width,,,, V1Array(0, 0, 0, slop),,, cButtons2)

		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("maptracker_content") . Lang_Trans("global_colon") " " Lang_Trans("m_maptracker_portalreminder",,, 1) " ",,, V1Array(slop, 0, (slop && !settings.maptracker.portal_reminder), 0))
		hwnd := Gui_Label(v_GUI, "ys x+0 w" wOn " Center gSettings_maptracker2", Lang_Trans("global_" (settings.maptracker.portal_reminder ? "on" : "off")), "settings_maptracker portal reminder", "hwnd.settings.portal_reminder", V1Array(0, slop, 0, (slop && !settings.maptracker.portal_reminder)),,, cButtons, settings.maptracker.portal_reminder)

		If settings.maptracker.portal_reminder
		{
			hwnd2 := Gui_Label(v_GUI, "Section xs y+0" (Blank(settings.maptracker.portal_hotkey) ? " cRed" : ""), " " Lang_Trans("global_hotkey") " ",, "hwnd.settings.portal_hotkey_label", V1Array(0, 0, slop, 0))
			Gui_Label(v_GUI, "ys x+0 w" LLK_ControlGetPos(hwnd.back).xMax - LLK_ControlGetPos(hwnd2.back).xMax,, "settings_maptracker portal hotkey",, V1Array(0, 0, 0, slop),,, "0x50" cButtons)
			LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
			hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack gSettings_maptracker2 ", settings.maptracker.portal_hotkey)
			LLKGui.Font(v_GUI, "s" settings.general.fSize)
			vars.hwnd.settings.portal_hotkey := hwnd
		}
	}
}

Settings_maptracker2(cHWND)
{
	global vars, settings

	check := ErrorLevel := input := height := width := pClipboard := picked_rgb := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
		ErrorLevel := !KeyWait("LButton")

	Switch check
	{
		Case "enable":
			ErrorLevel := EUI_Status(IniWrite, (settings.features.maptracker := !settings.features.maptracker), "ini" vars.poe_version "\config.ini", "features", "enable map tracker")
			If !settings.features.maptracker
				vars.maptracker.Delete("map"), LLK_Overlay(vars.hwnd.maptracker.main, "destroy")
			Settings_menu("mapping tracker")

			If WinExist("ahk_id " vars.hwnd.radial.main)
				LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
		Case "hide":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.hide := ! settings.maptracker.hide), "ini" vars.poe_version "\map tracker.ini", "settings", "hide panel when paused")
			If LLK_Overlay(vars.hwnd.maptracker.main, "check")
				Maptracker_GUI()
			LLKGui.Control("+c" (settings.maptracker.hide ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "loot":
			settings.maptracker.loot := !settings.maptracker.loot, Settings_ScreenChecksValid()
			ErrorLevel := EUI_Status(IniWrite, settings.maptracker.loot, "ini" vars.poe_version "\map tracker.ini", "settings", "enable loot tracker")
			LLKGui.Control("+c" (settings.maptracker.loot ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "kills":
			vars.maptracker.refresh_kills := ""
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.kills := !settings.maptracker.kills), "ini" vars.poe_version "\map tracker.ini", "settings", "enable kill tracker")
			LLKGui.Control("+c" (settings.maptracker.kills ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			Settings_menu()
		Case "kills_omnikey":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.kills_omnikey := !settings.maptracker.kills_omnikey), "ini" vars.poe_version "\map tracker.ini", "settings", "omni-key refreshes kills")
			LLKGui.Control("+c" (settings.maptracker.kills_omnikey ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "mapinfo":
			If !settings.features.mapinfo
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.mapinfo := !settings.maptracker.mapinfo), "ini" vars.poe_version "\map tracker.ini", "settings", "log mods from map-info panel")
			LLKGui.Control("+c" (settings.maptracker.mapinfo ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "notes":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.notes := !settings.maptracker.notes), "ini" vars.poe_version "\map tracker.ini", "settings", "enable notes")
			LLKGui.Control("+c" (settings.maptracker.notes ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			Maptracker_GUI()
		Case "sidecontent":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.sidecontent := !settings.maptracker.sidecontent), "ini" vars.poe_version "\map tracker.ini", "settings", "track side-areas")
			LLKGui.Control("+c" (settings.maptracker.sidecontent ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "rename":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.rename := !settings.maptracker.rename), "ini" vars.poe_version "\map tracker.ini", "settings", "rename boss maps")
			LLKGui.Control("+c" (settings.maptracker.rename ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
		Case "character":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.character := !settings.maptracker.character), "ini" vars.poe_version "\map tracker.ini", "settings", "log character info")
			LLKGui.Control("+c" (settings.maptracker.character ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			Maptracker_GUI()
		Case "league":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.league := !settings.maptracker.league), "ini" vars.poe_version "\map tracker.ini", "settings", "log league info")
			LLKGui.Control("+c" (settings.maptracker.league ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			Maptracker_GUI()
		Case "mechanics":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.mechanics := !settings.maptracker.mechanics), "ini" vars.poe_version "\map tracker.ini", "settings", "track league mechanics")
			Settings_menu("mapping tracker")
		Case "portal_reminder":
			ErrorLevel := EUI_Status(IniWrite, (settings.maptracker.portal_reminder := !settings.maptracker.portal_reminder), "ini" vars.poe_version "\map tracker.ini", "settings", "portal-scroll reminder")
			Settings_menu("mapping tracker")
		Case "portal_hotkey":
			input := LLK_ControlGet(cHWND)
			If (StrLen(input) != 1)
				Loop Parse "#!^+"
					input := V1StrReplace(input, A_LoopField)
			If !Blank(input) && GetKeyVK(input)
			{
				settings.maptracker.portal_hotkey := LLK_ControlGet(cHWND)
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker.portal_hotkey, "ini" vars.poe_version "\map tracker.ini", "settings", "portal-scroll hotkey")
				LLKGui.Control("+cBlack", cHWND)
				LLKGui.Control("movedraw", cHWND)
				LLKGui.Control("+cWhite", vars.hwnd.settings.portal_hotkey_label)
				LLKGui.Control("movedraw", vars.hwnd.settings.portal_hotkey_label)
				Init_maptracker()
			}
			Else
			{
				LLKGui.Control("+cRed", cHWND)
				LLKGui.Control("movedraw", cHWND)
				LLKGui.Control("+cRed", vars.hwnd.settings.portal_hotkey_label)
				LLKGui.Control("movedraw", vars.hwnd.settings.portal_hotkey_label)
			}
		Default:
			If V1InStr(check, "font_")
			{
				While GetKeyState("LButton", "P")
				{
					If (control = "minus")
						settings.maptracker.fSize -= (settings.maptracker.fSize > 6) ? 1 : 0
					Else If (control = "reset")
						settings.maptracker.fSize := settings.general.fSize
					Else If (control = "plus")
						settings.maptracker.fSize += 1
					LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.maptracker.fSize)
					Sleep(150)
				}
				LLK_FontDimensions(settings.maptracker.fSize, &height, &width), settings.maptracker.fWidth := width, settings.maptracker.fHeight := height
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker.fSize, "ini" vars.poe_version "\map tracker.ini", "settings", "font-size")
				If WinExist("ahk_id " vars.hwnd.maptracker.main)
					Maptracker_GUI()
				If WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
					Maptracker_Logs()
			}
			Else If V1InStr(check, "mechanic_")
			{
				If V1InStr(check, "screen") && (vars.system.click = 2)
				{
					pClipboard := Screenchecks_ImageRecalibrate()
					If (pClipboard <= 0)
						Return

					If vars.pics.maptracker_checks[control]
						DeleteObject(vars.pics.maptracker_checks[control])
					vars.pics.maptracker_checks[control] := Gdip_CreateHBITMAPFromBitmap(pClipboard, 0)
					Gdip_SaveBitmapToFile(pClipboard, "img\Recognition (" vars.client.h "p)\Mapping Tracker\" control . vars.poe_version ".bmp", 100), Gdip_DisposeImage(pClipboard)
					LLKGui.Control("+c" . (settings.maptracker[control] ? "Lime" : settings.general.cDisabled), vars.hwnd.settings["screenmechanic_" control])
					LLKGui.Control("movedraw", vars.hwnd.settings["screenmechanic_" control])
					Return
				}
				If V1InStr(check, "screen") && !FileExist("img\Recognition (" vars.client.h "p)\Mapping Tracker\" control . vars.poe_version ".bmp")
					Return
				If !V1RegExMatch(check, "i)screen|seer|mist") && !vars.maptracker.dialog
				{
					LLK_ToolTip(Lang_Trans("maptracker_dialogue"), 3,,,, "red")
					Return
				}
				settings.maptracker[control] := !settings.maptracker[control]
				ErrorLevel := EUI_Status(IniWrite, settings.maptracker[control], "ini" vars.poe_version "\map tracker.ini", "mechanics", control)
				LLKGui.Control("+c" . (settings.maptracker[control] ? "Lime" : settings.general.cDisabled), cHWND)
				LLKGui.Control("movedraw", cHWND)
			}
			Else If V1InStr(check, "color_")
			{
				If (vars.system.click = 1)
				{
					picked_rgb := RGB_Picker(settings.maptracker.colors[control])
					If Blank(picked_rgb)
						Return
				}
				settings.maptracker.colors[control] := (vars.system.click = 1) ? picked_rgb : settings.maptracker.dColors[control]
				ErrorLevel := EUI_Status(IniWrite, "`"" settings.maptracker.colors[control] "`"", "ini" vars.poe_version "\map tracker.ini", "UI", control " color")
				LLKGui.Control("+c" settings.maptracker.colors[control], vars.hwnd.settings[check "_bar"])
				If V1InStr(check, "selected")
					If WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
						Maptracker_Logs()
					Else LLK_Overlay(vars.hwnd.maptracker_logs.main, "destroy")
			}
			Else LLK_ToolTip("no action")

			If WinExist("ahk_id " vars.hwnd.maptracker_logs.main)
				LLK_Overlay(vars.hwnd.settings.main, "show", 0)
	}
}

Settings_menu(section := "", mode := 0, NA := 1) ;mode parameter is used when manually calling this function to refresh the window
{
	global vars, settings, json
	static toggle := 0, fSize := "", section_width := "", dIcon := "", fHeight := "", wHeader := "", cBorder := "", cBorder_check := ""

	animate := ErrorLevel := sub_section := xPos := yPos := hWinbar := height := x := ""
	y := h := color := sheet_check := main_section := slop2 := hwnd2 := yLast_section := ""
	w := hLast_section := ""
	If !IsObject(vars.updater.changelog)
		vars.updater.changelog := json.Load(LLK_FileRead("data\changelog.json")) , UpdateSort()

	If !IsObject(vars.hwnd.settings)
		animate := 1

	If vars.settings.wait
		Return
	Else If !settings.general.dev && (WinExist("ahk_id " vars.hwnd.cheatsheet_menu.main) || WinExist("ahk_id " vars.hwnd.searchstrings_menu.main) || WinExist("ahk_id " vars.hwnd.leveltracker_screencap.main) || WinExist("ahk_id " vars.hwnd.leveltracker_editor.main) || WinExist("ahk_id " vars.hwnd.leveltracker_gempickups.main))
	{
		LLK_ToolTip(Lang_Trans("global_configwindow"), 2,,,, "yellow")
		Return
	}

	If !section || (NA = "tray")
		section := (vars.settings.active_last ? vars.settings.active_last : "general")

	If (NA = "tray")
		If !WinExist("ahk_group poe_window")
			Return
		Else
		{
			EUI_Status(WinActivate, "ahk_group poe_window")
			ErrorLevel := !WinWaitActive("ahk_group poe_window", , 3)
			If ErrorLevel
				Return
		}

	If !IsObject(vars.settings)
	{
		If !vars.poe_version
			vars.settings := V1Map("sections", V1Array("general", "client", "hotkeys", "screen-checks", "notifications", "updater", "addons", "donations", "actdecoder", "leveling tracker", "betrayal-info", "macros", "cheat-sheets", "clone-frames", "anoints", "filterspoon", "item-info", "map-info", "mapping tracker", "minor qol tools", "sanctum", "search-strings", "stash-ninja", "tldr-tooltips", "exchange"), "sections2", V1Array())
		Else vars.settings := V1Map("sections", V1Array("general", "client", "hotkeys", "screen-checks", "notifications", "updater", "addons", "donations", "actdecoder", "leveling tracker", "macros", "cheat-sheets", "clone-frames", "anoints", "filterspoon", "item-info", "map-info", "mapping tracker", "minor qol tools", "runeshaping", "search-strings", "sanctum", "stash-ninja", "statlas", "exchange"), "sections2", V1Array())
		For index, val in vars.settings.sections
			vars.settings.sections2.Push(Lang_Trans("ms_" val, (vars.poe_version && val = "sanctum") ? 2 : 1))
		If Blank(settings.general.theme) ;Gui_MsgBox during startup may be called before general/global settings have been loaded, so use placeholder defaults for now
		{
			If !IsObject(settings)
				settings := V1Map("general", V1Map())
			Else If !IsObject(settings.general)
				settings.general := V1Map()
			settings.general.cButtons := "404040", settings.general.cButtons2 := "646464", settings.general.fSize := 16, settings.general.fWidth := 11, settings.general.fHeight := 26
		}
		vars.settings.cButtons := "171750", vars.settings.cButtons2 := "252580", vars.settings.cButtons3 := "3030CC", vars.settings.min_width := 30, vars.settings.cEnabled := "Lime", vars.settings.cDisabled := "Gray"
	}

	If (section = "init")
		Return

	If V1InStr(section, "addons_")
		sub_section := V1SubStr(section, V1InStr(section, "_") + 1), section := "addons"

	If !Blank(LLK_HasVal(vars.hwnd.settings, section))
	{
		section := LLK_HasVal(vars.hwnd.settings, section)
		ErrorLevel := !KeyWait("LButton")
	}

	If (mode != 1) && (vars.settings.active = "hotkeys") && (section != "hotkeys")
		Init_hotkeys()

	xMargin := vars.settings.xMargin := V1Round(settings.general.fWidth*0.75), vars.settings.line1 := Ceil(settings.general.fHeight/8)
	vars.settings.spacing := Ceil(settings.general.fHeight/3), vars.settings.wait := 1, vars.settings.last_refresh := A_TickCount, slop := settings.general.slop, radius := settings.general.radius

	If !IsNumber(mode)
		mode := 0
	vars.settings.active := vars.settings.active_last := section ;which section of the settings menu is currently active (for purposes of reloading the correct section after restarting)

	If WinExist("ahk_id " vars.hwnd.settings.main)
	{
		EUI_Position(WinGetPos, &xPos, &yPos, , , "ahk_id " vars.hwnd.settings.main)
		vars.settings.x := xPos, vars.settings.y := yPos
	}

	vars.settings.GUI_toggle := toggle := !toggle, v_GUI_name := "settings_menu" toggle, animations := settings.general.animations
	v_settings_menu := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ", "LLK-UI: Settings Menu (" section ")")
	LLKGui.Color(v_GUI_name, "Black")
	EUI_Status(WinSetTransColor, "Purple" (animate && animations.enable ? " " animations.trans : ""))
	LLKGui.Margin(v_GUI_name, vars.settings.xMargin, vars.settings.line1)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.settings.main, vars.hwnd.settings := V1Map("main", v_settings_menu, "GUI_name", v_GUI_name)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x0 y0 w" settings.general.fWidth*2 " h" settings.general.fHeight " 0x200 Center BackgroundTrans gSettings_menuClose ", "x")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "Section x0 y0 hp Center BackgroundTrans 0x200 gSettings_general2 ", "exile ui: " Lang_Trans("global_window"))
	vars.hwnd.settings.winx := hwnd, vars.hwnd.settings.winbar := hwnd1, active := (vars.settings.active = "general"), cButtons := settings.general.cButtons, cButtons2 := settings.general.cButtons2
	EUI_Position(ControlGetPos, , , , &hWinbar, hwnd1)

	If (fSize != settings.general.fSize)
	{
		fHeight := settings.general.fHeight - 2, LLK_PanelDimensions(vars.settings.sections2, settings.general.fSize, &section_width, &height)
		For key, hbm in vars.pics.settings
			DeleteObject(hbm)
		dIcon := V1Round((fHeight + 2) * 2), wHeader := dIcon * (FileExist("add-ons") ? 8 : 7)
		vars.pics.settings := V1Map(), fSize := settings.general.fSize, vars.pics.settings.selection_general := LLK_ImageCache("img\GUI\settings\general.png", dIcon)
	}

	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2)
	Gui_Label(v_GUI_name, (vars.general.safe_mode ? "Hidden " : "") "Section xs x" xMargin " y+" vars.settings.line1 " w" section_width " Center", Lang_Trans("ms_header"),,, V1Array(slop, 0, 0, 0), radius, -2)
	Gui_Label(v_GUI_name, (vars.general.safe_mode ? "Hidden " : "") "Section ys x+0 w" wHeader " Center", Lang_Trans("ms_header2"),,, V1Array(0, slop, 0, 0), radius, - 2)
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize)
	hwnd := LLKGui.Add(v_GUI_name, "Pic", (vars.general.safe_mode ? "Hidden " : "") "Section xs y+0 BackgroundTrans  gSettings_menu", "HBitmap:*" vars.pics.settings.selection_general)
	hwnd1 := LLKGui.Add(v_GUI_name, "Pic", (vars.general.safe_mode ? "Hidden " : "") "xp yp BackgroundTrans ", "HBitmap:" Gui_BackgroundPanel(V1Array(hwnd),, radius, (active ? "push FFFF00" : ""), cButtons))
	EUI_Position(ControlGetPos, &x, &y, , &h, hwnd)
	vars.hwnd.settings.general := hwnd, vars.settings.xSelection := x, vars.settings.ySelection := y + h + vars.settings.xMargin, vars.settings.wSelection := section_width
	vars.hwnd.settings["background_general"] := vars.hwnd.help_tooltips["settings_selection general"] := hwnd1, vars.settings.x_anchor := vars.settings.wSelection + 2*vars.settings.xMargin
	feature_check := V1Map("actdecoder", "actdecoder", "betrayal-info", "betrayal", "cheat-sheets", "cheatsheets", "leveling tracker", "leveltracker", "mapping tracker", "maptracker", "map-info", "mapinfo", "tldr-tooltips", "TLDR", "sanctum", "sanctum", "stash-ninja", "stash", "filterspoon" , "lootfilter", "item-info", "iteminfo", "statlas", "statlas", "anoints", "anoints", "addons", "addons", "runeshaping", "runeshaping")
	feature_check2 := V1Map("item-info", 1, "mapping tracker", 1, "map-info", 1, "statlas", 1, "runeshaping", 1), cDisabled := settings.general.cDisabled

	If vars.general.safe_mode
		vars.settings.x_anchor := vars.settings.xMargin, vars.settings.ySelection := fHeight + xMargin
	Else For index, val in vars.settings.sections
	{
		If (val = "general") || (val = "screen-checks") && !IsNumber(vars.pixelsearch.gamescreen.x1) || !vars.log.file_location && V1InStr("mapping tracker, actdecoder", val) || vars.client.stream && V1InStr("item-info, map-info, filterspoon", val) || (val = "addons") && !FileExist("add-ons")
			Continue
		color := (val = "updater" && IsNumber(vars.update.1) && vars.update.1 < 0) ? " cRed" : (val = "updater" && IsNumber(vars.update.1) && vars.update.1 > 0) ? " cLime" : ""
		color := feature_check[val] && !settings.features[feature_check[val]] || (val = "clone-frames") && !vars.cloneframes.enabled || (val = "search-strings") && !vars.searchstrings.enabled || (val = "minor qol tools") && !LLK_HasVal(settings.qol, 1) ? " c" cDisabled : color, color := feature_check2[val] && (settings.general.lang_client = "unknown") ? " c" cDisabled : color
		color := (val = "donations" ? " cFFFF00" : (val = "news" && vars.news.unread ? " cLime" : color))
		color := (val = "macros" ? (!Blank(settings.macros.hotkey_fasttravel) || !Blank(settings.macros.hotkey_custommacros) ? " cWhite" : " c" cDisabled) : color)
		color := (val = "exchange" && !(settings.features.exchange + settings.features.async) ? " c" cDisabled : color), active := (val = vars.settings.active || val = "updater" && vars.settings.active = "news")
		If (val = "cheat-sheets")
			For sheet, v_object in vars.cheatsheets.list
				If v_object.version && (sheet_check := LLK_HasVal(vars.cheatsheets.samples, sheet, 1,,, 1)) && (v_object.version < vars.cheatsheets.samples[sheet_check].version)
					color := " cLime"

		If !main_section && FileExist("img\GUI\settings\" val "*")
		{
			If !vars.pics.settings[val]
				vars.pics.settings[val] := LLK_ImageCache("img\GUI\settings\" val . (val = "client" ? vars.poe_version : "") ".png", dIcon)
			hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys x+0 BackgroundTrans gSettings_menu ", "HBitmap:*" vars.pics.settings[val])
		}
		Else hwnd := LLKGui.Add(v_GUI_name, "Text", (main_section = 1 ? "Section x" vars.settings.xMargin " yp" : "xs y+0") " w" section_width " h" fHeight " BackgroundTrans gSettings_menu " color, " " Lang_Trans("ms_" val, (vars.poe_version && val = "sanctum") ? 2 : 1))

		If slop
			slop2 := (val = "donations" ? V1Array(0, 0, 0, 1) : (index = vars.settings.sections.Count() ? V1Array(0, 0, 1, 1) : 0))
		Else slop2 := 0
		hwnd1 := LLKGui.Add(v_GUI_name, "Pic", "xp yp BackgroundTrans ", "HBitmap:" Gui_BackgroundPanel((!main_section ? V1Array(hwnd) : hwnd), slop2, radius, (active ? "push FFFF00" : ""), cButtons))
		If V1RegExMatch(val, "client|screen-checks|updater")
			hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "xp yp BackgroundTrans ", "HBitmap:" Gui_BackgroundPanel(V1Array(hwnd), slop2, radius, (active ? "push FFFF00" : ""), (V1InStr("client,screen-checks", val) || (val = "updater" && IsNumber(vars.update.1) && vars.update.1 < 0) ? "700000" : "006000")))
		Else hwnd2 := ""

		vars.hwnd.settings[val] := hwnd, vars.hwnd.settings["background_" val] := hwnd1, main_section := main_section ? main_section + 1 : 0
		If !main_section
		{
			vars.hwnd.help_tooltips["settings_selection " val] := hwnd1
			If hwnd2
				vars.hwnd.help_tooltips["settings_selection " val "|"] := hwnd2
		}

		If (index = vars.settings.sections.Count())
			LLKGui.Add(v_GUI_name, "Text", "xs y+0 wp h" fHeight + vars.settings.line1 " BackgroundTrans")
		If (val = "donations")
			main_section := 1
	}
	EUI_Position(ControlGetPos, &x, &yLast_section, &w, &hLast_section, hwnd)
	LLKGui.Font(v_GUI_name, "norm")

	;if aspect-ratio is wider than officially supported by PoE, show message and force-open the general section
	If !vars.general.safe_mode && !settings.general.warning_ultrawide && (vars.client.h0/vars.client.w0 < (5/12))
	{
		ErrorLevel := EUI_Status(IniWrite, 1, "ini" vars.poe_version "\config.ini", "Versions", "ultrawide warning")
		settings.general.warning_ultrawide := 1
		If Gui_MsgBox("utrawide warning",, V1Array(Lang_Trans("global_ultrawide"), Lang_Trans("global_ultrawide", 2), Lang_Trans("global_ultrawide", 3)),, V1Array("yes", "no"))
		{
			ErrorLevel := EUI_Status(IniWrite, 1, "ini" vars.poe_version "\config.ini", "Settings", "black-bar compensation")
			ErrorLevel := EUI_Status(IniWrite, "general", "ini" vars.poe_version "\config.ini", "versions", "reload settings")
			ErrorLevel := !KeyWait("LButton")
			Reload()
			ExitApp()
		}
	}

	If vars.settings.restart
		section := vars.settings.restart

	vars.settings.active0 := section
	Settings_ScreenChecksValid() ;check if 'screen-checks' section needs to be highlighted red

	Settings_menu2(section, mode, sub_section)
	LLKGui.Margin(v_GUI_name, vars.settings.xMargin, 0)
	LLKGui.Add(v_GUI_name, "Text", "Section xs x" vars.settings.x_anchor " y+0 w" settings.general.fWidth * vars.settings.min_width " h" vars.settings.spacing " BackgroundTrans")
	LLKGui.Show(v_GUI_name, "NA AutoSize x10000 y10000")
	EUI_Status(ControlFocus, vars.hwnd.settings.general)
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.settings.main)

	If WinExist("ahk_id " vars.hwnd.help_tooltips.main)
		LLKGui.Configure(Gui_Name(vars.hwnd.help_tooltips.main) ":+Owner" vars.hwnd.settings.main)

	LLKGui.Control("Move", vars.hwnd.settings.winbar, "w" w)
	LLKGui.Control("Move", vars.hwnd.settings.winx, "x" w - settings.general.fWidth * 2.5)
	LLKGui.Margin(v_GUI_name, 0, 0)

	If (cBorder_check != cButtons "|" cButtons2)
		cBorder_check := cButtons "|" cButtons2, cBorder := RGB_Max(cButtons, cButtons2)

	LLKGui.Add(v_GUI_name, "Pic", "x0 y0", "HBitmap:" Gui_BackgroundPanel(vars.hwnd.settings.main, slop, 2*settings.general.radius))
	EUI_Status(WinRedraw, "ahk_id " vars.hwnd.settings.main)
	Sleep(50)

	If (vars.settings.x != "") && (vars.settings.y != "")
		vars.settings.x := (vars.settings.x + w > vars.monitor.x + vars.monitor.w) ? vars.monitor.x + vars.monitor.w - w - 1 : vars.settings.x , vars.settings.y := (vars.settings.y + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : vars.settings.y
	Else vars.settings.x := vars.monitor.x + vars.monitor.w/2 - w/2, vars.settings.y := vars.monitor.y + vars.monitor.h/8

	LLKGui.Show(v_GUI_name, "NA x" vars.settings.x " y" vars.settings.y)
	LLK_Overlay(vars.hwnd.settings.main, "show", NA, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	vars.settings.w := w, vars.settings.h := h, vars.settings.restart := vars.settings.wait := ""

	If animate && settings.general.animations.enable
		Gui_Animate("open", vars.hwnd.settings.main)
}

Settings_menu2(section, mode := 0, sub_section := "") ;mode parameter used when manually calling this function to refresh the window
{
	global vars, settings

	Switch section
	{
		Case "anoints":
			Settings_anoints()
		Case "general":
			Settings_general()
		Case "actdecoder":
			Settings_actdecoder()
		Case "addons":
			If sub_section
				vars.addons.list[sub_section].func.Settings_Open()
			Else Settings_addons(mode)
		Case "betrayal-info":
			Settings_betrayal()
		Case "cheat-sheets":
			Settings_cheatsheets()
		Case "client":
			Settings_client()
		Case "clone-frames":
			Settings_cloneframes()
		Case "donations":
			Settings_donations()
		Case "notifications":
			Settings_notifications()
		Case "exchange":
			Settings_exchange()
		Case "tldr-tooltips":
			Settings_TLDR()
		Case "filterspoon":
			Settings_lootfilter()
		Case "hotkeys":
			If !mode
				Init_hotkeys() ;reload settings from ini when accessing this section (makes it easier to discard unsaved settings if apply-button wasn't clicked)
			Settings_hotkeys()
		Case "item-info":
			Settings_iteminfo()
		Case "leveling tracker":
			Settings_leveltracker()
		Case "macros":
			Settings_macros()
		Case "mapping tracker":
			Settings_maptracker()
		Case "map-info":
			Settings_mapinfo()
		Case "minor qol tools":
			Settings_qol()
		Case "news":
			Settings_news()
		Case "runeshaping":
			Settings_runeshaping()
		Case "sanctum":
			Settings_sanctum()
		Case "screen-checks":
			Settings_screenchecks()
		Case "search-strings":
			Init_searchstrings()
			Settings_searchstrings()
		Case "stash-ninja":
			Settings_stash()
		Case "statlas":
			Settings_statlas()
		Case "updater":
			Settings_updater()
	}
}

Settings_menuClose(activate := 1)
{
	global vars, settings

	ErrorLevel := !KeyWait("LButton")
	If (vars.settings.active = "hotkeys")
		Init_hotkeys()
	If settings.general.animations.enable
		Gui_Animate("close", vars.hwnd.settings.main)

	LLK_Overlay(vars.hwnd.settings.main, "destroy"), vars.settings.active := "", vars.hwnd.Delete("settings"), vars.settings.mapinfo_search := ""
	If !settings.general.dev && activate
		EUI_Status(WinActivate, "ahk_group poe_window")
}

Settings_news()
{
	global vars, settings, db, json
	static fSize := "", colors := V1Array(" cYellow", " cFF8000", " cRed")

	timestamp := topic := color := now := days := hours := ErrorLevel := ""
	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		For key, val in vars.pics.news
			DeleteObject(val)
		vars.pics.news := V1Map("bullet", LLK_ImageCache("img\GUI\bullet_diamond.png",, settings.general.fHeight - 2))
	}

	If settings.general.dev
		vars.news.file := json.Load(LLK_FileRead("data\announcements.json"))
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, margin := settings.general.fWidth//2, v_news := vars.news
	LLKGui.Add(v_GUI, "Text", "Section x" x_anchor " y" vars.settings.ySelection " BackgroundTrans", Lang_Trans("m_news_recent"))
	For index, v_array in v_news.file.messages
	{
		timestamp := V1StrReplace(V1StrReplace(V1StrReplace(v_array.1.stamp, "-"), " "), ":"), topic := v_array.1.topic, color := colors[v_array.1.priority]
		now := A_NowUTC, days := hours := 0
		now := EUI_Value(DateDiff, now, timestamp, "minutes")
		While (now >= 1440)
			now -= 1440, days += 1
		While (now >= 60)
			now -= 60, hours += 1

		LLKGui.Font(v_GUI, "bold underline")
		LLKGui.Add(v_GUI, "Text", "Section xs y+" margin * 2 . color  " BackgroundTrans", Trim((days ? days "d, " : "") . (hours ? hours "h" : "") . (days ? "" : (hours ? ", " : "") . (now ? now "m" : "")), " ,") " ago: " topic)
		LLKGui.Font(v_GUI, "norm")

		For index, line in v_array
			If (index != 1)
			{
				LLKGui.Add(v_GUI, "Pic", "Section xs y+" margin " BackgroundTrans", "HBitmap:*" vars.pics.news.bullet)
				LLKGui.Add(v_GUI, "Text", "ys x+0 w" settings.general.fWidth * 35 " BackgroundTrans", line)
			}
	}

	If vars.news.unread
	{
		ErrorLevel := EUI_Status(IniWrite, "`"" (vars.news.last_read := vars.news.file.timestamp) "`"", "ini\config.ini", "versions", "announcement")
		vars.news.unread := 0

		If WinExist("ahk_id " vars.hwnd.radial.main)
			LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
	}
	LLKGui.Control("+cWhite", vars.hwnd.settings.news)
}

Settings_notifications()
{
	global vars, settings
	static fSize := "", wDuration := "", wList := "", wHideout := "", wTiers := "", wFont := "", DDL := "", wDDL := ""

	hDuration := hFont := dimensions := hList := hHideout := hTiers := hDDL := changes := ""
	handle := handle_tiers := v_tooltip := handle_disabled := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight
	cDisabled := settings.general.cDisabled
	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_duration") " ", Lang_Trans("global_opacity",,, 1) " "), fSize, &wDuration, &hDuration,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_font",,, 1) " ", Lang_Trans("global_position") " "), fSize, &wFont, &hFont,,, 0)

		dimensions := V1Array()
		For i, v in V1Array("", 2)
			For index, val in settings.notifications["event_list" v]
				If (val != "hideout")
					dimensions.Push(Lang_Trans(i = 1 ? "mechanic_" val : "notification_" val))

		LLK_PanelDimensions(dimensions, fSize, &wList, &hList)
		LLK_PanelDimensions(V1Array(Lang_Trans("mechanic_hideout")), fSize, &wHideout, &hHideout)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_tiers", 1), Lang_Trans("global_tiers", 2), Lang_Trans("global_tiers", 3)), fSize, &wTiers, &hTiers)
		wList := Max(wList, wHideout + 3 * wTiers), DDL := V1Array()

		For index, val in V1Array("top", "bottom", "left", "right")
			DDL.Push(Lang_Trans("m_general_pos" val))
		LLK_PanelDimensions(DDL, fSize, &wDDL, &hDDL), wDDL := Max(wDDL, 2*fHeight + 3*fWidth)
	}

	If (changes := vars.help.settings["recentchanges notifications"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges notifications",, 1)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section " (changes ? "xs y+" vars.settings.spacing : "x" x_anchor " y" vars.settings.ySelection) " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs w" wFont " Center", Lang_Trans("global_font",,, 1),,, V1Array(slop, 0, 0, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_notifications2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" wDDL - 2*fHeight " Center gSettings_notifications2", settings.notifications.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_notifications2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, 0),,, cButtons)

	Gui_Label(v_GUI, "xs y+0 w" wFont " Center", Lang_Trans("global_position"),,, V1Array(0, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 yp w" wDDL " Center gSettings_notifications2", DDL[settings.notifications.position], "settings_map-events position", "hwnd.settings.position_notifications", V1Array(0, 0, 0, slop),,, cButtons)
	vars.ddl.position_notifications := V1Map("cHWND", vars.hwnd.settings.position_notifications, "current", DDL[settings.notifications.position], "list", DDL.Clone(), "color", cButtons, "fSize", fSize)

	For index, val in V1Array("duration", "opacity")
		Gui_Label(v_GUI, (index = 1 ? "Section ys" : "xs y+0") " w" wDuration " Center", Lang_Trans("global_" val,,, 1),,, V1Array((slop && A_Index = 1), 0, (slop && A_Index = 2), 0)) , Gui_Label(v_GUI, "ys yp x+0 w" 3*fWidth " Center gSettings_notifications2", settings.notifications[val], "settings_slider general" handle, "hwnd.settings." val, V1Array(0, (slop && A_Index = 1), 0, (slop && A_Index = 2)),,, cButtons), handle .= "|"

	mechanics := V1Map(), handle := ""
	For index, val in settings.notifications.event_list
		mechanics[Lang_Trans("mechanic_" val)] := val

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_notifications_label"))
	LLKGui.Font(v_GUI, "norm")
	hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["settings_notifications events about"] := hwnd

	If vars.poe_version
		LLKGui.Add(v_GUI, "Text", "Section xs w" settings.general.fWidth * vars.settings.min_width " cYellow BackgroundTrans", "poe 2 doesn't have notable in-game events (as far as i know)")
	For key, val in mechanics
	{
		Gui_Label(v_GUI, "Section xs w" (val = "hideout" ? wHideout : wList) " gSettings_notifications2", " " key, "settings_map-events enable event" handle, "hwnd.settings.enable_" val, V1Array(slop, 0, slop, 0),,, cButtons, settings.notifications.events[val])
		If (val = "hideout")
			Loop 3
				Gui_Label(v_GUI, "ys x+0 w" wTiers " Center gSettings_notifications2", Lang_Trans("global_tiers", A_Index), "settings_map-events hideout tiers" handle_tiers, "hwnd.settings.hideouttier_" A_Index,,,, cButtons, (settings.notifications.events.hideout && settings.notifications.events["hideout_t" A_Index])), handle_tiers .= "|"

		For i, v in V1Array("", 1)
			Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_notifications2",, "settings_generic color double" v . handle, "hwnd.settings.color" v "_" val, (i = 1 ? 0 : V1Array(0, slop, 0, slop)),, "push 000000", settings.notifications["color" v "_" val]), handle .= "|"
	}

	features := V1Map(), names := V1Map("lootfilter", Lang_Trans("ms_filterspoon"), "updater", Lang_Trans("ms_updater")), enabled := 0
	For index, val in settings.notifications.event_list2
		features[Lang_Trans("notification_" val)] := val, enabled += (settings.features[val] ? 1 : 0)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_notifications_label2"))
	LLKGui.Font(v_GUI, "norm")
	hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1  BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["settings_notifications features about"] := hwnd

	For key, val in features
	{
		enabled := (settings.features[val] || val = "updater" && (settings.updater.update_check || settings.general.dev))
		v_tooltip := (enabled ? "settings_map-events enable notification" handle : "settings_notifications disabled" handle_disabled)
		Gui_Label(v_GUI, "Section xs w" wList " c" (enabled ? (settings[val].notify ? "Lime" : cDisabled) " gSettings_notifications2" : cDisabled), " " key, v_tooltip, "hwnd.settings.feature_" val, V1Array(slop, 0, slop, 0),,, cButtons)

		v_tooltip := (enabled ? "settings_generic color double" handle : "settings_notifications disabled" handle_disabled "|")
		Gui_Label(v_GUI, "ys x+0 w" fHeight . (enabled ? " gSettings_notifications2" : ""),, v_tooltip, "hwnd.settings.color_" val,,, "push 000000", (enabled ? settings.notifications["color_" val] : ""))

		v_tooltip := (enabled ? "settings_generic color double1" handle : "settings_notifications disabled" handle_disabled "||")
		Gui_Label(v_GUI, "ys x+0 w" fHeight . (enabled ? " gSettings_notifications2" : ""),, v_tooltip, "hwnd.settings.color1_" val, V1Array(0, slop, 0, slop),, "push 000000", (enabled ? settings.notifications["color1_" val] : ""))
		handle .= "|", handle_disabled := handle_disabled . (enabled ? "" : "|||")

		LLKGui.Add(v_GUI, "Text", "ys hp BackgroundTrans" (enabled ? "" : " c" cDisabled), names[val])
	}
}

Settings_notifications2(cHWND)
{
	global vars, settings

	check := ErrorLevel := v_type := enabled := rgb := input := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1RegExMatch(check, "i)font_|duration|opacity")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}
	Switch
	{
		Case V1InStr(check, "font_"):
			While GetKeyState("LButton", "P")
			{
				settings.notifications.fSize := (control = "reset" ? settings.general.fSize * 2 : settings.notifications.fSize + (control = "minus" && settings.notifications.fSize > 6 ? - 1 : 1))
				LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.notifications.fSize)
				Sleep(100)
			}
			ErrorLevel := EUI_Status(IniWrite, settings.notifications.fSize, "ini" vars.poe_version "\notifications.ini", "settings", "font-size")

		Case V1InStr(check, "enable_"):
			If (vars.system.click = 2)
			{
				Notification(control)
				Return
			}
			If !(v_type := (LLK_HasVal(settings.notifications.event_list, control) ? "events" : (LLK_HasVal(settings.notifications.event_list2, control) ? "features" : "")))
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.notifications[v_type][control] := !settings.notifications[v_type][control]), "ini" vars.poe_version "\notifications.ini", v_type, control)
			LLKGui.Control("+c" (settings.notifications[v_type][control] ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			If (control != "hideout")
				Return
			If settings.notifications.events.hideout && !(settings.notifications.events.hideout_t1 + settings.notifications.events.hideout_t2 + settings.notifications.events.hideout_t3)
				ErrorLevel := EUI_Status(IniWrite, (settings.notifications.events.hideout_t1 := 1), "ini" vars.poe_version "\notifications.ini", "events", "hideout T1")
			Loop 3
			{
				LLKGui.Control("+c" (settings.notifications.events.hideout && settings.notifications.events["hideout_t" A_Index] ? "Lime" : settings.general.cDisabled), vars.hwnd.settings["hideouttier_" A_Index])
				LLKGui.Control("movedraw", vars.hwnd.settings["hideouttier_" A_Index])
			}

		Case V1InStr(check, "feature_"):
			If (vars.system.click = 2)
			{
				Notification(control)
				Return
			}
			Else
			{
				If (control = "lootfilter")
					ErrorLevel := EUI_Status(IniWrite, (enabled := settings.lootfilter.notify := (!settings.lootfilter.notify ? 4 : 0)), "ini" vars.poe_version "\lootfilter.ini", "settings", "sync notification")
				Else If (control = "updater")
					ErrorLevel := EUI_Status(IniWrite, (enabled := settings.updater.notify := !settings.updater.notify), "ini\config.ini", "settings", "update notification")
				LLKGui.Control("+c" (enabled ? "Lime" : settings.general.cDisabled), cHWND)
				LLKGui.Control("movedraw", cHWND)
			}

		Case V1InStr(check, "hideouttier_"):
			If !settings.notifications.events.hideout
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.notifications.events["hideout_t" control] := !settings.notifications.events["hideout_t" control]), "ini" vars.poe_version "\notifications.ini", "events", "hideout T" control)
			LLKGui.Control("+c" (settings.notifications.events["hideout_t" control] ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)
			If !(settings.notifications.events.hideout_t1 + settings.notifications.events.hideout_t2 + settings.notifications.events.hideout_t3)
			{
				ErrorLevel := EUI_Status(IniWrite, (settings.notifications.events.hideout := 0), "ini" vars.poe_version "\notifications.ini", "events", "hideout")
				LLKGui.Control("+c" settings.general.cDisabled, vars.hwnd.settings["enable_hideout"])
				LLKGui.Control("movedraw", vars.hwnd.settings["enable_hideout"])
			}

		Case V1RegExMatch(check, "^color"):
			If (vars.system.click = 1)
				rgb := RGB_Picker(settings.notifications["color" (V1InStr(check, "1") ? "1" : "") "_" control])
			If (vars.system.click = 1) && Blank(rgb)
				Return
			Else If (vars.system.click = 2)
				rgb := (V1InStr(check, "1") ? "FFFFFF" : (LLK_HasVal(settings.notifications.event_list, control) ? "FF0000" : "0000FF"))

			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.notifications["color" (V1InStr(check, "1") ? "1" : "") "_" control] := rgb) "`"", "ini" vars.poe_version "\notifications.ini", "settings", (V1InStr(check, "1") ? "background-color " : "text-color ") . control)
			Settings_menu()

		Case V1RegExMatch(check, "i)(duration|opacity)"):
			input := Gui_Slider(cHWND, V1Array((check = "duration" ? 3 : 1), settings.notifications[check], (check = "duration" ? 10 : 5)), 20)
			If (settings.notifications[check] != input)
				ErrorLevel := EUI_Status(IniWrite, (settings.notifications[check] := input), "ini" vars.poe_version "\notifications.ini", "settings", check)

		Case V1InStr(check, "position_"):
			If Blank(input := Gui_DropDownList(vars.ddl[check], LLK_WinGetPos(cHWND, "array"), "Center", 1)) || IsObject(input) && Blank(input.1 . input.2)
				Return
			vars.ddl[check].current := input.1
			ErrorLevel := EUI_Status(IniWrite, (settings.notifications.position := input.2), "ini" vars.poe_version "\notifications.ini", "settings", "position")

		Default:
			LLK_ToolTip("no action")
	}
}

Settings_qol()
{
	global vars, settings
	static fSize := "", wFont := "", wDuration := "", wPosition := "", wTiers := "", wHotkey := "", wControl := "", wEnable := "", wAlarm := "", wColor := "", wNotepad := "", features := "", wFiller := "", wFiller2 := "", wFiller3 := "", wFiller4 := "", wFiller5 := "", wQuickPob := "", wMode := "", wPath := "", wCalibrate := ""

	h := target_width := changes := v_quickpob := hwnd := handle := hwnd1 := path := ""
	label := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, yMax := 0, slop := settings.general.slop, cButtons := settings.general.cButtons, cDisabled := settings.general.cDisabled
	fHeight := settings.general.fHeight, fWidth := settings.general.fWidth, cButtons2 := settings.general.cButtons2, radius := settings.general.radius
	vars.settings.quickpob_alt_provisional := settings.quickpob.hotkey_alt, vars.settings.quickpob_ctrl_provisional := settings.quickpob.hotkey_ctrl

	If (fSize != settings.general.fSize) || (features != settings.qol.alarm "|" settings.qol.notepad)
	{
		fSize := settings.general.fSize, features := settings.qol.alarm "|" settings.qol.notepad
		LLK_PanelDimensions(V1Array(Lang_Trans("global_enable")), fSize, &wEnable, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_hotkey",,, 1) " ", Lang_Trans("global_save") " ", Lang_Trans("global_mode") " ", Lang_Trans("global_folder") " ", Lang_Trans("global_scan", 3) " "), fSize, &wHotkey, &h,,, 0), wHotkey := Max(wHotkey, wEnable)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_ctrl"), Lang_Trans("global_alt")), fSize, &wControl, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_qol_alarm",,, 1)), fSize, &wAlarm, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_font",,, 1) " ", (settings.qol.notepad ? Lang_Trans("global_opacity",,, 1) " " : "")), fSize, &wFont, &h,,, 0), wFont := Max(wFont, wEnable)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_color", 2,, 1) " "), fSize, &wColor, &h,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_qol_notepad",,, 1)), fSize, &wNotepad, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_qol_quickpob")), fSize, &wQuickPob, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_full"), Lang_Trans("global_compact")), fSize, &wMode, &h)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_calibrate", 3)), fSize, &wCalibrate, &h)

		target_width := Max((settings.qol.notepad ? wEnable + wNotepad : 0), (settings.qol.alarm ? wEnable + wAlarm : 0), wFont + 4*fHeight + 3*fWidth + wColor, (settings.qol.notepad ? wFont + 6*fHeight : 0))
		If (wEnable + wAlarm < target_width)
			wAlarm := target_width - wEnable

		If (wFont + 4*fHeight + 3*fWidth + wColor < target_width)
			wFiller := target_width - (wFont + 4*fHeight + 3*fWidth + wColor)
		Else wFiller := 0

		If (wEnable + wNotepad < target_width)
			wNotepad := target_width - wEnable

		If (wFont + 6*fHeight < target_width)
			wFiller2 := target_width - (wFont + 6*fHeight)
		Else wFiller2 := 0

		target_width := Max(wEnable + wQuickPob, wHotkey + 4.5*wControl, wHotkey + 2*wMode)
		If (wEnable + wQuickPob < target_width)
			wQuickPob := target_width - wEnable

		If (wHotkey + 4.5*wControl < target_width)
			wFiller3 := target_width - (wHotkey + 4.5*wControl)
		Else wFiller3 := 0

		If (wHotkey + 2*wMode < target_width)
			wFiller4 := target_width - (wHotkey + 2*wMode)
		Else wFiller4 := 0

		If (wHotkey + wCalibrate < target_width)
			wFiller5 := target_width - (wHotkey + wCalibrate)
		Else wFiller5 := 0

		wPath := target_width - wHotkey
	}

	If (changes := vars.help.settings["recentchanges minor qol"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges minor qol",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0)), v_quickpob := settings.qol.quickpob
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, !v_quickpob, 0, !v_quickpob),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Minor-Features")

	If v_quickpob
		hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"

	hwnd := Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" wEnable " Center gSettings_qol2", Lang_Trans("global_enable"), "settings_alarm enable", "hwnd.settings.enable_alarm", V1Array(slop, 0, (slop && !settings.qol.alarm), 0),,, cButtons, settings.qol.alarm).text
	Gui_Label(v_GUI, "ys x+0" (settings.qol.alarm ? " w" wAlarm : " c" cDisabled), " " Lang_Trans("m_qol_alarm",,, 1) " ", "settings_alarm enable|",, V1Array(0, slop, 0, (slop && !settings.qol.alarm)))

	If settings.qol.alarm
	{
		Gui_Label(v_GUI, "Section xs y+0 w" wFont " Center", Lang_Trans("global_font",,, 1),,, V1Array(0, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_qol2", "–", "settings_font-size", "hwnd.settings.alarmfont_minus",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_qol2", settings.alarm.fSize, "settings_font-size|", "hwnd.settings.alarmfont_reset",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_qol2", "+", "settings_font-size||", "hwnd.settings.alarmfont_plus",,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 w" wColor " Center", Lang_Trans("global_color", 2,, 1))

		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_qol2",, "settings_generic color double", "hwnd.settings.color_alarm",,, "push 000000", settings.alarm.color)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_qol2",, "settings_generic color double1", "hwnd.settings.color_alarm1", V1Array(0, 0, 0, (slop && !wFiller)),, "push 000000", settings.alarm.color1)

		If wFiller
			Gui_Label(v_GUI, "ys x+0 w" wFiller,,,,,,, cButtons2)
	}

	Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" wEnable " Center gSettings_qol2", Lang_Trans("global_enable"), "settings_notepad enable", "hwnd.settings.enable_notepad", V1Array(slop, 0, (slop && !settings.qol.notepad), 0),,, cButtons, settings.qol.notepad)
	Gui_Label(v_GUI, "ys x+0" (settings.qol.notepad ? " w" wNotepad : " c" cDisabled), " " Lang_Trans("m_qol_notepad",,, 1) " ", "settings_notepad enable|",, V1Array(0, slop, 0, (slop && !settings.qol.notepad)))

	If settings.qol.notepad
	{
		Gui_Label(v_GUI, "Section xs y+0 w" wFont " Center", Lang_Trans("global_font",,, 1))
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center", "–", "settings_font-size|||", "hwnd.settings.notepadfont_minus",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_qol2", settings.notepad.fSize, "settings_font-size||||", "hwnd.settings.notepadfont_reset",,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center", "+", "settings_font-size|||||", "hwnd.settings.notepadfont_plus",,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 w" wColor " Center", Lang_Trans("global_color", 2,, 1), "settings_notepad default color")
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_qol2",, "settings_generic color double|", "hwnd.settings.color_notepad",,, "push 000000", settings.notepad.color)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_qol2",, "settings_generic color double1|", "hwnd.settings.color_notepad1",,, "push 000000", settings.notepad.color1)

		If wFiller
			Gui_Label(v_GUI, "ys x+0 w" wFiller,,,,,,, cButtons2)

		Gui_Label(v_GUI, "Section xs y+0 w" wFont " Center", Lang_Trans("global_opacity",,, 1), "settings_notepad opacity",, V1Array(0, 0, slop, 0)), handle := "|"
		Loop 6
			Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_qol2", A_Index - 1, "settings_notepad opacity" handle, "hwnd.settings.notepadopac_" A_Index - 1, V1Array(0, 0, 0, (slop && A_Index = 6 && !wFiller2)),,, cButtons, V1Array((settings.notepad.trans = A_Index - 1), "White")) , handle .= "|"

		If wFiller2
			Gui_Label(v_GUI, "ys x+0 w" wFiller2,,,, V1Array(0, 0, 0, slop),,, cButtons2)
	}

	If vars.client.stream
		Return

	If !vars.poe_version
		Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" wEnable " Center gSettings_qol2", Lang_Trans("global_enable"), "settings_lab enable", "hwnd.settings.enable_lab", V1Array(slop, 0, slop, 0),,, cButtons, settings.qol.lab) , Gui_Label(v_GUI, "ys x+0" (!settings.qol.lab ? " c" cDisabled : ""), " " Lang_Trans("m_qol_lab",,, 1) " ", "settings_lab enable|",, V1Array(0, slop, 0, slop))

	Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" wEnable " Center gSettings_qol2", Lang_Trans("global_enable"), "settings_quickpob enable", "hwnd.settings.enable_quickpob", V1Array(slop, 0, (slop && !settings.qol.quickpob), 0),,, cButtons, settings.qol.quickpob)
	Gui_Label(v_GUI, "ys x+0" (settings.qol.quickpob ? " w" wQuickPob : " c" cDisabled), " " Lang_Trans("m_qol_quickpob") " ", "settings_quickpob enable|",, V1Array(0, slop, 0, (slop && !settings.qol.quickpob)))

	If settings.qol.quickpob
	{
		Gui_Label(v_GUI, "Hidden Section xs y+0 w" wHotkey " Center cRed gSettings_qol2", Lang_Trans("global_save"),, V1Array("hwnd.settings.quickpob_save", "_bar"),,, "push FF0000", cButtons)
		Gui_Label(v_GUI, "xp yp w" wHotkey " Center", Lang_Trans("global_hotkey",,, 1))

		For index, val in V1Array("ctrl", "alt")
			Gui_Label(v_GUI, "ys x+0 w" wControl " Center gSettings_qol2", Lang_Trans("global_" val),, "hwnd.settings.quickpob_" val,,,, cButtons, settings.quickpob["hotkey_" val])

		Gui_Label(v_GUI, "ys x+0 w" 2.5*wControl,, "settings_hotkeys formatting",,,,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
		hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center cBlack gSettings_qol2 ", settings.quickpob.hotkey)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings.quickpob_hotkey := hwnd1

		If wFiller3
			Gui_Label(v_GUI, "ys x+0 w" wFiller3 " h" 2*fHeight - 2,,,,,,, cButtons2)

		Gui_Label(v_GUI, "Section xs y+0 w" wHotkey " Center", Lang_Trans("global_scan", 3),, "hwnd.settings.quickpob_snip_label",,,,, V1Array(settings.quickpob.snip_offset, "FFFF00"))
		Gui_Label(v_GUI, "ys x+0 w" wCalibrate " Center gSettings_qol2", Lang_Trans("global_calibrate", 3), "settings_quickpob snip offset", "hwnd.settings.quickpob_snip",,,, cButtons)

		If wFiller5
			Gui_Label(v_GUI, "ys x+0 w" wFiller5,,,,,,, cButtons2)

		Gui_Label(v_GUI, "Section xs y+0 w" wHotkey " Center", Lang_Trans("global_mode"))
		For index, val in V1Array("full", "compact")
			Gui_Label(v_GUI, "ys x+0 w" wMode " Center gSettings_qol2", Lang_Trans("global_" val), "settings_quickpob mode " val, "hwnd.settings.quickpob_" val,,,, cButtons, V1Array((settings.quickpob.mode = val), "White"))

		If wFiller4
			Gui_Label(v_GUI, "ys x+0 w" wFiller4,,,,,,, cButtons2)

		Gui_Label(v_GUI, "Section xs y+0 w" wHotkey " Center", Lang_Trans("global_folder"),,, V1Array(0, 0, slop, 0),,,, V1Array(settings.quickpob.exe.1, "FFFF00"))

		LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
		path := V1SubStr(settings.quickpob.exe.1, 1, V1InStr(settings.quickpob.exe.1, "\",, 0) - 1), path := (StrLen(path) > 30 ? V1SubStr(path, 1, 30) "..." : path)
		label := (settings.quickpob.exe.1 ? LLK_StringCase(path) : Lang_Trans("global_setup", 2))
		Gui_Label(v_GUI, "ys x+0 w" wPath " hp-2 Center 0x200 gSettings_qol2", label, "settings_quickpob locate install", "hwnd.settings.locate_install", V1Array(0, 0, 0, slop),,, cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}
}

Settings_qol2(cHWND)
{
	global vars, settings

	check := ErrorLevel := picked_rgb := height := width := pob_windows := pob_path := input := ""
	modifiers := modifiers_new := modified := hwnd_snip := zoom := pBitmap := hbmBitmap := hdcBitmap := ""
	obmBitmap := gBitmap := xPob := yPob := wPob := hPob := xSnip := ySnip := ""
	wSnip := hSnip := other := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), control1 := V1SubStr(check, 1, V1InStr(check, "_") - 1)
	If !V1RegExMatch(check, "i)font_|quickpob_snip")
		ErrorLevel := !KeyWait("LButton")

	If V1InStr(check, "enable_")
	{
		If (control = "lab" && settings.general.lang_client = "unknown")
			Return
		ErrorLevel := EUI_Status(IniWrite, (settings.qol[control] := !settings.qol[control]), "ini" vars.poe_version "\qol tools.ini", "features", control)
		If (control = "alarm") && !settings.qol.alarm
			vars.alarm.timestamp := "", LLK_Overlay(vars.hwnd.alarm.main, "destroy")
		If (control = "notepad") && WinExist("ahk_id " vars.hwnd.radial.main)
			LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""
		If (control = "notepad") && !settings.qol.notepad
		{
			LLK_Overlay(vars.hwnd.notepad.main, "destroy"), vars.hwnd.notepad.main := ""
			For key, val in vars.hwnd.notepad_widgets
				LLK_Overlay(val, "destroy")
			vars.hwnd.notepad_widgets := V1Map(), vars.notepad_widgets := V1Map()
		}
		If (control = "quickpob") && !Blank(settings.quickpob.hotkey)
		{
			HotIfWinActive("ahk_group poe_window")
			EUI_Hotkey(Hotkeys_Convert((settings.quickpob.hotkey_alt ? "!" : "") . (settings.quickpob.hotkey_ctrl ? "^" : "") . settings.quickpob.hotkey), "QuickPob", (settings.qol[control] ? "On" : "Off"))
		}
		Settings_menu("minor qol tools")
	}
	Else If V1InStr(check, "color_")
	{
		If (vars.system.click = 1)
			picked_rgb := RGB_Picker(settings[(V1SubStr(control, 0) = "1") ? V1SubStr(control, 1, -1) : control]["color" (V1InStr(control, "1") ? "1" : "")])
		If (vars.system.click = 1) && Blank(picked_rgb)
			Return
		Else
		{
			If V1InStr(check, "1")
				control := V1StrReplace(control, "1"), settings[control].color1 := (vars.system.click = 1) ? picked_rgb : "000000"
			Else settings[control].color := (vars.system.click = 1) ? picked_rgb : "FFFFFF"
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" settings[control]["color" (V1InStr(check, "1") ? "1" : "")] "`"", "ini" vars.poe_version "\qol tools.ini", control, (V1InStr(check, "1") ? "background " : "font-") "color")
		Settings_menu("minor qol tools")
		If (control = "notepad")
		{
			Notepad_Reload()
			For key, val in vars.hwnd.notepad_widgets
					Notepad_Widget(key)
			If WinExist("ahk_id " vars.hwnd.notepad.main)
				Notepad("save"), Notepad()
		}
		If (control = "alarm") && vars.alarm.toggle
			Alarm()
	}
	Else If V1InStr(check, "font_")
	{
		control1 := V1StrReplace(control1, "font")
		While GetKeyState("LButton")
		{
			If (control = "minus") && (settings[control1].fSize > 6)
				settings[control1].fSize -= 1
			Else If (control = "reset")
				settings[control1].fSize := V1Round(settings.general.fSize * 1.5)
			Else If (control = "plus")
				settings[control1].fSize += 1
			LLKGui.Control("text", vars.hwnd.settings[control1 "font_reset"], settings[control1].fSize)
			If (control = "reset")
				Break
			Sleep(100)
		}
		LLK_FontDimensions(settings[control1].fSize, &height, &width), settings[control1].fWidth := width, settings[control1].fHeight := height
		ErrorLevel := EUI_Status(IniWrite, settings[control1].fSize, "ini" vars.poe_version "\qol tools.ini", control1, "font-size")
		If (control1 = "notepad") && WinExist("ahk_id " vars.hwnd.notepad.main)
			Notepad("save"), Notepad()
		If (control1 = "notepad") && vars.hwnd.notepad_widgets.Count()
			For key, val in vars.hwnd.notepad_widgets
				Notepad_Widget(key)
		If (control1 = "alarm") && vars.alarm.toggle
			Alarm()
	}
	Else If V1InStr(check, "opac_")
	{
		control1 := V1SubStr(control1, 1, V1InStr(control1, "opac") - 1)
		LLKGui.Control("+cWhite", vars.hwnd.settings[control1 "opac_" settings[control1].trans])
		LLKGui.Control("movedraw", vars.hwnd.settings[control1 "opac_" settings[control1].trans])
		settings[control1].trans := control
		ErrorLevel := EUI_Status(IniWrite, settings[control1].trans, "ini" vars.poe_version "\qol tools.ini", control1, "transparency")
		LLKGui.Control("+cLime", vars.hwnd.settings[control1 "opac_" settings[control1].trans])
		LLKGui.Control("movedraw", vars.hwnd.settings[control1 "opac_" settings[control1].trans])
		If (control1 = "notepad") && vars.hwnd.notepad_widgets.Count()
			For key, val in vars.hwnd.notepad_widgets
				EUI_Status(WinSetTransparent, (key = "notepad_reminder_feature") ? 250 : 50 * settings.notepad.trans, "ahk_id " val)
	}
	Else If (check = "locate_install")
	{
		pob_windows := EUI_Value(WinGetCount, "ahk_exe " settings.quickpob.exe.2)
		If (pob_windows > 1)
		{
			LLK_ToolTip(Lang_Trans("quickpob_multi"), 2,,,, "Red")
			Return
		}
		pob_path := EUI_Value(EUI_ProcessPath, "ahk_exe " settings.quickpob.exe.2)
		If !pob_path
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "FF8000")
		Else If Gui_MsgBox("pob path", Lang_Trans("m_qol_findpob"), V1Array(Lang_Trans("m_qol_findpob", 2), "(color:aqua)" LLK_StringCase(pob_path)),, V1Array("yes", "no"), "Center")
		{
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.quickpob.exe.1 := pob_path) "`"", "ini" vars.poe_version "\qol tools.ini", "quickpob", "install folder")
			Settings_menu("minor qol tools")
		}
	}
	Else If (check = "quickpob_save")
	{
		input := LLK_ControlGet(vars.hwnd.settings.quickpob_hotkey)
		If !Blank(input) && !Hotkeys_Convert(input)
		{
			LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5,,,, "Red")
			Return
		}
		HotIfWinActive("ahk_group poe_window")
		modifiers := (settings.quickpob.hotkey_alt ? "!" : "") . (settings.quickpob.hotkey_ctrl ? "^" : "")
		modifiers_new := (vars.settings.quickpob_alt_provisional ? "!" : "") . (vars.settings.quickpob_ctrl_provisional ? "^" : "")
		If !Blank(settings.quickpob.hotkey)
			EUI_Hotkey(Hotkeys_Convert(modifiers . settings.quickpob.hotkey), "QuickPob", "Off")
		If !Blank(input)
			EUI_Hotkey(Hotkeys_Convert(modifiers_new . input), "QuickPob", "On")
		Else
		{
			vars.settings.quickpob_alt_provisional := vars.settings.quickpob_ctrl_provisional := 0
			LLKGui.Control("+c" settings.general.cDisabled, vars.hwnd.settings.quickpob_alt)
			LLKGui.Control("movedraw", vars.hwnd.settings.quickpob_alt)
			LLKGui.Control("+c" settings.general.cDisabled, vars.hwnd.settings.quickpob_ctrl)
			LLKGui.Control("movedraw", vars.hwnd.settings.quickpob_ctrl)
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.quickpob.hotkey := input) "`"", "ini" vars.poe_version "\qol tools.ini", "quickpob", "hotkey")
		ErrorLevel := EUI_Status(IniWrite, (settings.quickpob.hotkey_alt := vars.settings.quickpob_alt_provisional), "ini" vars.poe_version "\qol tools.ini", "quickpob", "alt modifier")
		ErrorLevel := EUI_Status(IniWrite, (settings.quickpob.hotkey_ctrl := vars.settings.quickpob_ctrl_provisional), "ini" vars.poe_version "\qol tools.ini", "quickpob", "ctrl modifier")
		LLKGui.Control("+Hidden", vars.hwnd.settings.quickpob_save)
		LLKGui.Control("+Hidden", vars.hwnd.settings.quickpob_save_bar)
		LLKGui.Control("+cBlack", vars.hwnd.settings.quickpob_hotkey)
		LLKGui.Control("movedraw", vars.hwnd.settings.quickpob_hotkey)
	}
	Else If (check = "quickpob_hotkey")
	{
		input := LLK_ControlGet(cHWND), modified := (input != settings.quickpob.hotkey)
		LLKGui.Control("+c" (modified ? "Red" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.quickpob_save)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.quickpob_save_bar)
	}
	Else If (check = "quickpob_snip")
	{
		If !WinExist("ahk_exe " settings.quickpob.exe.2)
		{
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "FF8000")
			ErrorLevel := !KeyWait("LButton")
			Return
		}
		EUI_Status(WinActivate, "ahk_exe " settings.quickpob.exe.2)
		ErrorLevel := !WinWaitActive("ahk_exe " settings.quickpob.exe.2)
		SendEvent("{Control down}")
		SendEvent("{3}")
		SendEvent("{Control up}")
		hwnd_snip := LLKGui.New("snip", "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
		LLKGui.Color("snip", "Aqua")
		EUI_Status(WinSetTransparent, 100)
		LLKGui.Show("snip", "NA w23 h23")

		zoom := LLKGui.New("zoom", "-Caption +E0x80000 +E0x20 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs +Border ")
		LLKGui.Show("zoom", "NA")

		While GetKeyState("LButton", "P")
		{
			pBitmap := Gdip_BitmapFromScreen(vars.general.xMouse - 9 "|" vars.general.yMouse - 9 "|15|15" )
			hbmBitmap := CreateDIBSection(120, 120), hdcBitmap := CreateCompatibleDC(), obmBitmap := SelectObject(hdcBitmap, hbmBitmap), gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
			Gdip_SetInterpolationMode(gBitmap, 5), Gdip_DrawImage(gBitmap, pBitmap, 0, 0, 120, 120, 0, 0, 15, 15), UpdateLayeredWindow(zoom, hdcBitmap, vars.general.xMouse + 64, vars.general.yMouse + 64, 120, 120)
			Gdip_DisposeImage(pBitmap), SelectObject(hdcBitmap, obmBitmap), DeleteObject(hbmBitmap), DeleteDC(hdcBitmap), Gdip_DeleteGraphics(gBitmap)

			LLKGui.Show("snip", "NA x" vars.general.xMouse - 7 " y" vars.general.yMouse - 7)
			Sleep(50)
		}
		EUI_Position(WinGetPos, &xPob, &yPob, &wPob, &hPob, "ahk_exe " settings.quickpob.exe.2)
		EUI_Position(WinGetPos, &xSnip, &ySnip, &wSnip, &hSnip, "ahk_id " hwnd_snip)
		ErrorLevel := EUI_Status(IniWrite, (settings.quickpob.snip_offset := xSnip - (xPob + vars.system.xborder)), "ini" vars.poe_version "\qol tools.ini", "quickpob", "snip offset")
		LLKGui.Destroy("snip")
		LLKGui.Destroy("zoom")
		QuickPob_Gui("flush")
		LLKGui.Control("+cLime", vars.hwnd.settings.quickpob_snip_label)
		LLKGui.Control("movedraw", vars.hwnd.settings.quickpob_snip_label)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
	}
	Else If V1RegExMatch(check, "i)quickpob_(alt|ctrl)")
	{
		input := vars.settings["quickpob_" control "_provisional"] := !vars.settings["quickpob_" control "_provisional"], other := (control = "alt" ? "ctrl" : "alt")
		modified := (input . vars.settings["quickpob_" other "_provisional"] != settings.quickpob["hotkey_" control] . settings.quickpob["hotkey_" other])
		LLKGui.Control("+c" (input ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.quickpob_save)
		LLKGui.Control((modified ? "-" : "+") "Hidden", vars.hwnd.settings.quickpob_save_bar)
	}
	Else If V1RegExMatch(check, "i)quickpob_(full|compact)")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.quickpob.mode := control), "ini" vars.poe_version "\qol tools.ini", "quickpob", "mode")
		other := (control = "full" ? "compact" : "full")
		LLKGui.Control("+cLime", cHWND)
		LLKGui.Control("movedraw", cHWND)
		LLKGui.Control("+cWhite", vars.hwnd.settings["quickpob_" other])
		LLKGui.Control("movedraw", vars.hwnd.settings["quickpob_" other])
	}
	Else LLK_ToolTip("no action")
}

Settings_runeshaping()
{
	global vars, settings
	static fSize := "", wOnOff := ""

	hwnd := hOnOff := count := hwnd1 := ac_handle := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight, fWidth := settings.general.fWidth

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_runeshaping2", " " Lang_Trans("global_enable") " ", "settings_runeshaping enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.runeshaping)

	If settings.features.runeshaping && vars.help.settings["recentchanges rune-ninja"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges rune-ninja",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Rune‐Ninja")

	If !settings.features.runeshaping
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("global_on"), Lang_Trans("global_off")), fSize, &wOnOff, &hOnOff)
	}

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_league") " ",,, V1Array(slop, 0, slop, 0))
	league := " " Lang_Trans("global_league_" settings.general.league.1) " " Lang_Trans("global_league_" settings.general.league[vars.poe_version ? 3 : 4]) " "
	Gui_Label(v_GUI, "ys x+0 cLime gSettings_runeshaping2", league, "settings_league selection other", "hwnd.settings.league_select", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_hold_ctrl") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" wOnOff " Center gSettings_runeshaping2", Lang_Trans("global_" (settings.runeshaping.hold_ctrl ? "on" : "off")), "settings_runeshaping hold ctrl", "hwnd.settings.hold_ctrl", V1Array(0, slop, 0, slop),,, cButtons, settings.runeshaping.hold_ctrl)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_runeshaping2", " " Lang_Trans("global_troubleshoot") " ", "settings_runeshaping debug", "hwnd.settings.debug", V1Array(0, 1, 0, 1),,, cButtons, settings.runeshaping.debug)
	If settings.runeshaping.debug
	{
		Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing " w" fHeight + 30*fWidth - 2 " Center", Lang_Trans("m_runeshaping_correction",,, 1), "settings_runeshaping dictionary",, V1Array(slop, slop, 0, 0))
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)

		hwnd := LLKGui.Add(v_GUI, "Button", "Hidden ys hp Default  gSettings_runeshaping2", "ok")
		vars.hwnd.settings.ok := hwnd, count := 0

		For index, v_array in (settings.runeshaping.autocorrect.Count() ? settings.runeshaping.autocorrect : V1Array(V1Array("", "")))
			Loop (index = settings.runeshaping.autocorrect.MaxIndex() && settings.runeshaping.autocorrect.Count() ? 2 : 1)
			{
				Gui_Label(v_GUI, "Section xs y+0 w" fHeight " h" fHeight - 2 " Center 0x200", count + 1,,, V1Array(0, 0, (slop && A_Index = 2), 0),,, 0)
				LLKGui.Add(v_GUI, "Text", "ys x+-1 w" settings.general.fWidth * 15 " hp Border BackgroundTrans")
				hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Border cBlack  Lowercase gSettings_runeshaping2", (A_Index = 1 ? v_array.1 : ""))
				LLKGui.Add(v_GUI, "Text", "ys x+-1 wp hp Border BackgroundTrans")
				hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Border cBlack  gSettings_runeshaping2", (A_Index = 1 ? v_array.2 : ""))
				vars.hwnd.settings["acInput_" index + (A_Index - 1)] := vars.hwnd.help_tooltips["settings_runeshaping auto-correct input" ac_handle] := hwnd
				vars.hwnd.settings["acOutput_" index + (A_Index - 1)] := vars.hwnd.help_tooltips["settings_runeshaping auto-correct output" ac_handle] := hwnd1
				ac_handle .= "|", count += 1
			}
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_runeshaping2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_runeshaping2", settings.runeshaping.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_runeshaping2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_color", 2) " ",,, V1Array(slop, 0, slop, 0))
	For index, val in V1Array("high", "stack", "unknown")
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_runeshaping2",, "settings_runeshaping color " val, "hwnd.settings.pricecolor_" val, V1Array(0, (slop && index = 3), 0, (slop && index = 3)),, "push 000000", settings.runeshaping["color_" val])
}

Settings_runeshaping2(cHWND := "")
{
	global vars, settings

	check := ErrorLevel := index := input := output := xPos := yPos := width := ""
	height := edited := v_type := RGB := fHeight := fWidth := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
		ErrorLevel := !KeyWait("Enter")
	}

	Switch
	{
		Case (check = "enable"):
		ErrorLevel := EUI_Status(IniWrite, (settings.features.runeshaping := !settings.features.runeshaping), "ini" vars.poe_version "\config.ini", "features", "enable rune-ninja")
		Settings_menu("runeshaping")
		;######################################################
		Case (check = "debug"):
		ErrorLevel := EUI_Status(IniWrite, (settings.runeshaping.debug := !settings.runeshaping.debug), "ini" vars.poe_version "\rune-ninja.ini", "settings", "enable trouble-shooting")
		If !settings.runeshaping.debug && WinExist("OCR debug")
			EUI_Status(WinClose, "OCR debug")
		Settings_menu("runeshaping")
		;######################################################
		Case (check = "ok"):
		For outer in V1Array(1, 2)
			For key, hwnd in vars.hwnd.settings
				If V1InStr(key, "acInput_")
				{
					index := V1SubStr(key, V1InStr(key, "_") + 1), input := LLK_ControlGet(hwnd), output := LLK_ControlGet(vars.hwnd.settings["acOutput_" index])
					If (Blank(input) + Blank(output) = 1)
					{
						EUI_Position(WinGetPos, &xPos, &yPos, &width, &height, "ahk_id " vars.hwnd.settings["acOutput_" index])
						LLK_ToolTip("<- " Lang_Trans("global_errorname", 2),, xPos + width, yPos,, "FF8000")
						Return
					}
					Else If (outer = 1)
						Continue
					If Blank(input . output) && !Blank(settings.runeshaping.autocorrect[index].1 . settings.runeshaping.autocorrect[index].2)
					{
						ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\rune-ninja.ini", "autocorrect", index)
						settings.runeshaping.autocorrect.Delete(index), edited := 1
					}
					Else If (input != settings.runeshaping.autocorrect[index].1 || output != settings.runeshaping.autocorrect[index].2)
					{
						If !IsObject(settings.runeshaping.autocorrect[index])
							settings.runeshaping.autocorrect[index] := V1Array()
						ErrorLevel := EUI_Status(IniWrite, "`"" (settings.runeshaping.autocorrect[index].1 := input) "§" (settings.runeshaping.autocorrect[index].2 := output) "`"", "ini" vars.poe_version "\rune-ninja.ini", "autocorrect", index)
						edited := 1
					}
				}
		If edited
			Settings_menu("runeshaping")
		;######################################################
		Case V1RegExMatch(check, "i)ac(in|out)put_"):
		input := LLK_ControlGet(cHWND), index := V1SubStr(check, V1InStr(check, "_") + 1), v_type := (V1InStr(check, "in") ? 1 : 2)
		LLKGui.Control("+c" (input != settings.runeshaping.autocorrect[index][v_type] ? "Red" : "Black"), cHWND)
		LLKGui.Control("movedraw", cHWND)
		;######################################################
		Case (check = "league_select"):
		Settings_menu("general")
		;######################################################
		Case (check = "hold_ctrl"):
		ErrorLevel := EUI_Status(IniWrite, (settings.runeshaping.hold_ctrl := !settings.runeshaping.hold_ctrl), "ini" vars.poe_version "\rune-ninja.ini", "settings", "hold down ctrl-key")
		LLKGui.Control("+c" (settings.runeshaping.hold_ctrl ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("Text", cHWND, Lang_Trans("global_" (settings.runeshaping.hold_ctrl ? "on" : "off")))
		LLKGui.Control("movedraw", cHWND)
		;######################################################
		Case V1InStr(check, "pricecolor_"):
		RGB := (vars.system.click = 2 ? settings.runeshaping.colors_default[control] : RGB_Picker(settings.runeshaping["color_" control]))
		If Blank(RGB)
			Return
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.runeshaping["color_" control] := RGB) "`"", "ini" vars.poe_version "\rune-ninja.ini", "settings", "color " control)
		LLKGui.Control("+c" RGB, vars.hwnd.settings["pricecolor_" control "_bar"])
		;######################################################
		Case V1InStr(check, "font_"):
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.runeshaping.fSize := settings.general.fSize
			Else settings.runeshaping.fSize += (control = "plus") ? 1 : (settings.runeshaping.fSize > 6 ? -1 : 0)
			LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.runeshaping.fSize)
			Sleep(200)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.runeshaping.fSize, "ini" vars.poe_version "\rune-ninja.ini", "settings", "font-size")
		LLK_FontDimensions(settings.runeshaping.fSize, &fHeight, &fWidth), settings.runeshaping.fWidth := fWidth, settings.runeshaping.fHeight := fHeight
		;######################################################
		Case check:
		LLK_ToolTip("no action")
	}
}

Settings_sanctum()
{
	global vars, settings

	hwnd := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight, fWidth := settings.general.fWidth

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_sanctum2", " " Lang_Trans("global_enable") " ", "settings_sanctum enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.sanctum)

	If settings.features.sanctum && vars.help.settings["recentchanges sanctum/sekhema"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges sanctum/sekhema",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Sanctum-and-Sekhema-Planner")

	If !settings.features.sanctum
		Return

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_sanctum2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_sanctum2", settings.sanctum.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_sanctum2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys gSettings_sanctum2", " " Lang_Trans("m_sanctum_relicmanager") " ", "settings_sanctum relics", "hwnd.settings.relics", slop,,, cButtons, settings.sanctum.relics)
	If !vars.poe_version
		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0)) , Gui_Label(v_GUI, "ys x+0 gSettings_sanctum2", " " Lang_Trans("m_sanctum_cheatsheet") " ", "settings_sanctum cheatsheet", "hwnd.settings.cheatsheet", V1Array(0, 1, 0, 1),,, cButtons, settings.sanctum.cheatsheet)
}

Settings_sanctum2(cHWND := "")
{
	global vars, settings

	check := ErrorLevel := fHeight := fWidth := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.sanctum := !settings.features.sanctum), "ini" vars.poe_version "\config.ini", "features", "enable sanctum planner")
		Settings_menu("sanctum")
	}
	Else If (check = "cheatsheet")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.sanctum.cheatsheet := !settings.sanctum.cheatsheet), "ini" vars.poe_version "\sanctum.ini", "settings", "enable cheat-sheet")
		vars.hwnd.sanctum.uptodate := 0
		LLKGui.Control("+c" (settings.sanctum.cheatsheet ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		If WinExist("ahk_id " vars.hwnd.sanctum.second)
			Sanctum()
	}
	Else If (check = "relics")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.sanctum.relics := !settings.sanctum.relics), "ini" vars.poe_version "\sanctum.ini", "settings", "enable relic management")
		If !settings.sanctum.relics && WinExist("ahk_id " vars.hwnd.sanctum_relics.main)
			Sanctum_Relics("close")
		LLKGui.Control("+c" (settings.sanctum.relics ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.sanctum.fSize := settings.general.fSize
			Else settings.sanctum.fSize += (control = "plus") ? 1 : (settings.sanctum.fSize > 6 ? -1 : 0)
			LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.sanctum.fSize)
			Sleep(200)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.sanctum.fSize, "ini" vars.poe_version "\sanctum.ini", "settings", "font-size")
		LLK_FontDimensions(settings.sanctum.fSize, &fHeight, &fWidth), settings.sanctum.fWidth := fWidth, settings.sanctum.fHeight := fHeight
		vars.hwnd.sanctum.uptodate := 0
		If WinExist("ahk_id " vars.hwnd.sanctum.second)
			Sanctum()
		If WinExist("ahk_id " vars.hwnd.sanctum_relics.main)
			Sanctum_Relics()
	}
	Else LLK_ToolTip("no action")

	If !settings.features.sanctum && WinExist("ahk_id " vars.hwnd.sanctum.second)
		LLK_Overlay(vars.hwnd.sanctum.main, "destroy"), LLK_Overlay(vars.hwnd.sanctum.second, "destroy"), vars.sanctum.lock := vars.sanctum.active := vars.hwnd.sanctum := vars.sanctum.scanning := ""
}

Settings_screenchecks()
{
	global vars, settings

	changes := hwnd := active_pixel := header_pixel := handle := active_image := header_image := color := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth

	If (changes := vars.help.settings["recentchanges screen-checks"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges screen-checks",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Screen-checks")

	For key in (active_pixel := Settings_ScreenChecksValid("pixel").1)
	{
		If !header_pixel
		{
			LLKGui.Font(v_GUI, "underline bold")
			LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_screen_pixel"))
			hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
			LLKGui.Font(v_GUI, "norm")
			vars.hwnd.help_tooltips["settings_screenchecks pixel-about"] := hwnd, header_pixel := 1
		}
		Gui_Label(v_GUI, "Section xs gSettings_screenchecks2", " " Lang_Trans("global_info") " ", "settings_screenchecks pixel-info" handle, "hwnd.settings.info_" key, V1Array(slop, 0, slop, 0),,, cButtons)
		Gui_Label(v_GUI, "ys x+0 gSettings_screenchecks2" (!vars.pixelsearch[key].color1 ? " cRed" : ""), " " Lang_Trans("global_calibrate") " ", "settings_screenchecks pixel-calibration" handle, "hwnd.settings.cPixel_" key,,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 gSettings_screenchecks2", " " Lang_Trans("global_test") " ", "settings_screenchecks pixel-test" handle, "hwnd.settings.tPixel_" key, V1Array(0, slop, 0, slop),,, cButtons), handle .= "|"
		LLKGui.Add(v_GUI, "Text", "ys BackgroundTrans", Lang_Trans((key = "inventory" ? "global_" : "m_screen_") key))
	}

	If vars.client.stream && active_pixel.Count()
	{
		Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_variance") " ", "settings_screenchecks variance",, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" 4*fWidth,, "settings_screenchecks variance input",, V1Array(0, slop, 0, slop),,, "0x01000000")
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center Border Number Limit3 cBlack gSettings_screenchecks2 ", vars.pixelsearch.variation)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}

	For key in (active_image := Settings_ScreenChecksValid("image").1)
	{
		If !header_image
		{
			LLKGui.Font(v_GUI, "bold underline")
			LLKGui.Add(v_GUI, "Text", "xs Section BackgroundTrans y+" vars.settings.spacing, Lang_Trans("m_screen_image"))
			hwnd := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
			LLKGui.Font(v_GUI, "norm")
			vars.hwnd.help_tooltips["settings_screenchecks image-about"] := hwnd, handle := "", header_image := 1
		}
		Gui_Label(v_GUI, "Section xs gSettings_screenchecks2", " " Lang_Trans("global_info") " ", "settings_screenchecks image-info" handle, "hwnd.settings.info_" key, V1Array(slop, 0, slop, 0),,, cButtons)
		color := (!FileExist("img\Recognition (" vars.client.h "p)\GUI\" key . vars.poe_version ".bmp") ? " cRed" : "")
		Gui_Label(v_GUI, "ys x+0 gSettings_screenchecks2" color, " " Lang_Trans("global_calibrate") " ", "settings_screenchecks image-calibration" handle, "hwnd.settings.cImage_" key,,,, cButtons)
		Gui_Label(v_GUI, "ys x+0 gSettings_screenchecks2" (Blank(vars.imagesearch[key].x1) ? " cRed" : ""), " " Lang_Trans("global_test") " ", "settings_screenchecks image-test" handle, "hwnd.settings.tImage_" key, V1Array(0, slop, 0, slop),,, cButtons), handle .= "|"
		LLKGui.Add(v_GUI, "Text", "ys hp 0x200 BackgroundTrans", Lang_Trans((V1RegExMatch(key, "i)sanctum|async|runeshaping|tradesearch") ? "m_screen_" : (key = "betrayal" ? "mechanic_" : "global_")) key, (key = "sanctum" ? vars.poe_version : "")))
	}

	If active_image.Count()
	{
		Gui_Label(v_GUI, "Section xs gSettings_screenchecks2", " " Lang_Trans("global_imgfolder") " ", "settings_screenchecks folder", "hwnd.settings.folder", slop,,, cButtons)
		If vars.client.stream
		{
			Gui_Label(v_GUI, "ys", " " Lang_Trans("global_variance") " ", "settings_screenchecks variance|",, V1Array(slop, 0, slop, 0))
			Gui_Label(v_GUI, "ys x+0 w" 4*fWidth " Center",, "settings_screenchecks variance input|",, V1Array(0, slop, 0, slop),,, "0x01000000")
			LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
			hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center Number Limit3 cBlack gSettings_screenchecks2 ", vars.imagesearch.variation)
			LLKGui.Font(v_GUI, "s" settings.general.fSize)
			vars.hwnd.settings.variance_image := hwnd
		}
	}
	Else If !(active_pixel.Count() + active_image.Count())
		LLKGui.Add(v_GUI, "Text", "Section xs cLime y+" vars.settings.spacing " w" settings.general.fWidth * vars.settings.min_width " BackgroundTrans", Lang_Trans("m_screen_inactive"))
}

Settings_screenchecks2(cHWND := "")
{
	global vars, settings

	check := ErrorLevel := input := start := longpress := result := pClipboard := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If (check = 0)
		check := A_GuiControl

	If !V1InStr(check, "info_") && !V1RegExMatch(check, "i)cPixel_(gamescreen|close_button)")
		ErrorLevel := !KeyWait("LButton")

	Switch check
	{
		Case "folder":
			If FileExist("img\Recognition (" vars.client.h "p)\GUI")
				Run("explore img\Recognition (" vars.client.h "p)\GUI\")
			Else LLK_ToolTip(Lang_Trans("cheat_filemissing"),,,,, "red")
		Default:
			If V1InStr(check, "variance_")
			{
				input := LLK_ControlGet(cHWND), input := (input > 255) ? 255 : Blank(input) ? 0 : input
				ErrorLevel := EUI_Status(IniWrite, (vars[control "search"].variation := input), "ini" vars.poe_version "\geforce now.ini", "settings", control "-check variation")
			}
			Else If V1InStr(check, "Pixel")
			{
				Switch V1SubStr(check, 1, 1)
				{
					Case "t":
						If Screenchecks_PixelSearch(control)
							LLK_ToolTip(Lang_Trans("global_positive"),,,,, "lime")
						Else LLK_ToolTip(Lang_Trans("global_negative"),,,,, "red")
					Case "c":
						start := A_TickCount
						While vars.poe_version && V1InStr("gamescreen, close_button", control) && !longpress && GetKeyState("LButton", "P")
							If (A_TickCount >= start + 250)
								longpress := 1

						If vars.poe_version && V1InStr("gamescreen, close_button", control)
						{
							If longpress
								result := Screenchecks_PixelRecalibrate2(control)
							Else
							{
								LLK_ToolTip(Lang_Trans("m_screen_instructions"), 2,,,, "Red")
								Return
							}
						}
						Else result := Screenchecks_PixelRecalibrate(control)
						LLK_ToolTip(Lang_Trans("global_" (result ? "success" : "fail")),,,,, (result ? "lime" : "red")), Settings_ScreenChecksValid()
						LLKGui.Control("+cWhite", cHWND)
						LLKGui.Control("movedraw", cHWND)
				}
			}
			Else If V1InStr(check, "Image")
			{
				Switch V1SubStr(check, 1, 1)
				{
					Case "t":
						If (Screenchecks_ImageSearch(control) > 0)
						{
							LLK_ToolTip(Lang_Trans("global_positive"),,,,, "lime"), Settings_ScreenChecksValid()
							LLKGui.Control("+cWhite", cHWND)
							LLKGui.Control("movedraw", cHWND)
						}
						Else LLK_ToolTip(Lang_Trans("global_negative"),,,,, "red")
					Case "c":
						pClipboard := Screenchecks_ImageRecalibrate("", control)
						If (pClipboard <= 0)
							Return
						Else
						{
							If vars.pics.screen_checks[control]
								DeleteObject(vars.pics.screen_checks[control])
							vars.pics.screen_checks[control] := Gdip_CreateHBITMAPFromBitmap(pClipboard, 0)
							Gdip_SaveBitmapToFile(pClipboard, "img\Recognition (" vars.client.h "p)\GUI\" control . vars.poe_version ".bmp", 100), Gdip_DisposeImage(pClipboard)
							For key in vars.imagesearch[control]
							{
								If (V1SubStr(key, 1, 1) = "x" || V1SubStr(key, 1, 1) = "y") && IsNumber(V1SubStr(key, 2, 1))
									vars.imagesearch[control][key] := ""
							}
							ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", control, "last coordinates")
							Settings_ScreenChecksValid()
							LLKGui.Control("+cWhite", vars.hwnd.settings["cImage_" control])
							LLKGui.Control("movedraw", vars.hwnd.settings["cImage_" control])
							LLKGui.Control("+cRed", vars.hwnd.settings["tImage_" control])
							LLKGui.Control("movedraw", vars.hwnd.settings["tImage_" control])
						}
				}
			}
			Else If V1InStr(check, "info_")
				Screenchecks_Info(control)
			Else LLK_ToolTip("no action")
	}
}

Settings_ScreenChecksValid(v_type := "")
{
	global vars, settings

	valid := 1, active_pixel := V1Map(), active_image := V1Map()
	For key, val in vars.pixelsearch.list
		If (key = "inventory") && !(settings.features.iteminfo * settings.iteminfo.trigger) || (key = "gamescreen" || key = "close_button")
		;If (key = "gamescreen") && !vars.cloneframes.gamescreen
		;|| (key = "close_button") && !(vars.cloneframes.enabled && settings.cloneframes.closebutton_toggle)
		;|| (key = "inventory") && !(vars.cloneframes.inventory || settings.features.iteminfo * (settings.iteminfo.compare + settings.iteminfo.trigger) || settings.features.exchange || settings.features.sanctum * settings.sanctum.relics || settings.features.mapinfo * settings.mapinfo.trigger)
			Continue
		Else valid *= vars.pixelsearch[key].color1 ? 1 : 0, active_pixel[key] := 1

	If (v_type = "pixel")
		Return V1Array(active_pixel, valid)

	For key, val in vars.imagesearch.list
		If (key = "skilltree" && (vars.poe_version || !settings.features.leveltracker)) || (key = "stash" && !(settings.features.maptracker * settings.maptracker.loot)) || (key = "atlas") && !settings.features.statlas || V1RegExMatch(key, "i)betrayal|exchange|sanctum") && !settings.features[key] || V1InStr(key, "async") && !settings.features.async || V1InStr(key, "runeshaping") && (!settings.features.runeshaping || V1InStr(key, "2") && (settings.general.input_method = 1) || !V1InStr(key, "2") && (settings.general.input_method = 2)) || (key = "tradesearch") && !settings.qol.quickpob
			Continue
		Else valid *= !Blank(vars.imagesearch[key].x1) && FileExist("img\Recognition (" vars.client.h "p)\GUI\" key . vars.poe_version ".bmp") ? 1 : 0, active_image[key] := 1

	If (v_type = "image")
		Return V1Array(active_image, valid)

	LLKGui.Control((!valid ? "+" : "-") "Hidden", vars.hwnd.settings["background_screen-checks"])
}

Settings_searchstrings()
{
	global vars, settings
	static fSize := "", wList := "", listcount := "", wHotkey := ""

	dimensions := hList := hHotkey := changes := hwnd := hwnd_last := hwnd69 := var := ""
	v_tooltip := handle := color := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, cDisabled := settings.general.cDisabled, fHeight := settings.general.fHeight
	If (fSize != settings.general.fSize || listcount != vars.searchstrings.list.Count())
	{
		fSize := settings.general.fSize, dimensions := V1Array(), listcount := vars.searchstrings.list.Count()
		For v_string, val in vars.searchstrings.list
			If !V1InStr(v_string, "_")
				dimensions.Push(Lang_Trans("m_search_" v_string) ? Lang_Trans("m_search_" v_string) : v_string)
		LLK_PanelDimensions(dimensions, fSize, &wList, &hList)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_hotkey",,, 1) " ", Lang_Trans("global_save") " "), fSize, &wHotkey, &hHotkey,,, 0)
	}

	If (changes := vars.help.settings["recentchanges search-strings"].Count())
		Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges search-strings",, 1)

	Gui_Label(v_GUI, (changes ? "ys" : "Section x" x_anchor " y" vars.settings.ySelection), " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",,,,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Search-strings")
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " poe.re ", "settings_searchstrings poe-regex",,,,, cButtons), vars.URLs[hwnd.text] := "https://poe" V1StrReplace(vars.poe_version, " ") ".re"
	hwnd_last := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd_last.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"

	For v_string, val in vars.searchstrings.list
	{
		If V1InStr(v_string, "_")
			Continue
		If (A_Index = 1)
		{
			LLKGui.Font(v_GUI, "bold underline")
			LLKGui.Add(v_GUI, "Text", "xs Section BackgroundTrans y+" vars.settings.spacing, Lang_Trans("m_search_usecases"))
			hwnd69 := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
			LLKGui.Font(v_GUI, "norm")
			vars.hwnd.help_tooltips["settings_searchstrings about"] := hwnd69
		}
		var := vars.searchstrings.list[v_string], v_tooltip := "settings_searchstrings enable" (v_string = "hideout lilly" ? "-lilly" : (v_string = "beast crafting" ? "-beastcrafting" : "")) handle
		Gui_Label(v_GUI, "Section xs w" wList " gSettings_searchstrings2", " " (Lang_Trans("m_search_" v_string) ? Lang_Trans("m_search_" v_string) : v_string), v_tooltip, "hwnd.settings.enable_" v_string, V1Array(slop, 0, slop,0),,, cButtons, var.enable)

		color := (!var.enable ? cDisabled : (!FileExist("img\Recognition (" vars.client.h "p)\GUI\[search-strings" vars.poe_version "] " v_string ".bmp") ? "Red" : "White"))
		Gui_Label(v_GUI, "ys x+0" (var.enable ? " gSettings_searchstrings2" : "") " c" color, " " Lang_Trans("global_calibrate") " ", "settings_searchstrings calibrate" handle, "hwnd.settings.cal_" v_string,,,, cButtons)

		color := !var.enable ? cDisabled : !var.x1 ? "Red" : "White"
		Gui_Label(v_GUI, "ys x+0" (var.enable ? " gSettings_searchstrings2" : "") " c" color, " " Lang_Trans("global_test") " ", "settings_searchstrings test" handle, "hwnd.settings.test_" v_string,,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 gSettings_searchstrings2", " " Lang_Trans("global_edit") " ", "settings_searchstrings edit" handle, "hwnd.settings.edit_" v_string,,,, cButtons)

		Gui_Label(v_GUI, "ys x+0 w" fHeight " Center" (v_string = "beast crafting" ? " c" cDisabled : " gSettings_searchstrings2"), "x", "settings_searchstrings delete" handle, "hwnd.settings.del_" v_string,,,, cButtons)

		hwnd_last := Gui_Label(v_GUI, "ys x+0 gSettings_searchstrings2", " " Lang_Trans("global_copy") " ", "settings_searchstrings copy" handle, "hwnd.settings.copy_" v_string, V1Array(0, slop, 0, slop),,, cButtons), handle .= "|"
	}

	hwnd_add := Gui_Label(v_GUI, "Section xs y+" vars.settings.spacing, " " Lang_Trans("m_search_add",,, 1) " ", "settings_searchstrings about",, V1Array(slop, 0, slop, 0))
	hwnd := LLKGui.Add(v_GUI, "Button", "xp yp wp hp Hidden default  gSettings_searchstrings2", "ok")
	vars.hwnd.settings.add := hwnd, width := (xMax := LLK_ControlGetPos(hwnd_last.text).xMax) - LLK_ControlGetPos(hwnd_add.text).xMax

	Gui_Label(v_GUI, "ys x+0 w" width,, "settings_searchstrings add",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack ")
	vars.hwnd.settings.name := hwnd
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	LLKGui.Control("+c" (!vars.searchstrings.enabled ? cDisabled : "White"), vars.hwnd.settings["search-strings"])
	LLKGui.Control("movedraw", vars.hwnd.settings["search-strings"])

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_search_universal"))
	hwnd_pic := LLKGui.Add(v_GUI, "Pic", "ys hp w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs gSettings_searchstrings2", " " Lang_Trans("m_search_edit") " ", "settings_searchstrings edit" handle, "hwnd.settings.edit_universal_search-strings", slop,,, cButtons)

	Gui_Label(v_GUI, "Hidden ys w" wHotkey " Center cRed gSettings_searchstrings2", Lang_Trans("global_save"),, V1Array("hwnd.settings.universal_save", "_bar"), V1Array(slop, 0, slop, 0),, "push FF0000", cButtons)
	hwnd := Gui_Label(v_GUI, "xp yp w" wHotkey " Center", Lang_Trans("global_hotkey",,, 1),,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" xMax - LLK_ControlGetPos(hwnd.text).xMax,, "settings_hotkeys formatting",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
	hwnd2 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  gSettings_searchstrings2", settings.searchstrings.universal_hotkey)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.help_tooltips["settings_searchstrings universal"] := hwnd_pic, vars.hwnd.settings.universal_bind := hwnd2
}

Settings_searchstrings2(cHWND)
{
	global vars, settings

	check := ErrorLevel := pBitmap := name := x := y := w := h := ""
	v_error := read := write := input := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "del_")
		ErrorLevel := !KeyWait("LButton")

	If V1InStr(check, "cal_")
	{
		pBitmap := Screenchecks_ImageRecalibrate()
		If (pBitmap > 0)
		{
			If vars.pics.search_strings[control]
				DeleteObject(vars.pics.search_strings[control])
			vars.pics.search_strings[control] := Gdip_CreateHBITMAPFromBitmap(pBitmap, 0)
			Gdip_SaveBitmapToFile(pBitmap, "img\Recognition (" vars.client.h "p)\GUI\[search-strings" vars.poe_version "] " control ".bmp", 100)
			Gdip_DisposeImage(pBitmap)
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", control, "last coordinates")
			Settings_menu("search-strings")
		}
	}
	Else If V1InStr(check, "test_")
	{
		If String_Search(control)
		{
			LLKGui.Control("+cWhite", vars.hwnd.settings["test_" control])
			LLKGui.Control("movedraw", vars.hwnd.settings["test_" control])
			Init_searchstrings()
		}
	}
	Else If V1InStr(check, "edit_")
		String_Menu(control)
	Else If V1InStr(check, "del_")
	{
		If (vars.system.click = 1) && LLK_Progress(vars.hwnd.settings["delbar_" control], "LButton",,, 500, "Red", vars.settings.cButtons)
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", "searches", control)
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\search-strings.ini", control)
			ErrorLevel := EUI_Status(FileDelete, "img\Recognition (" vars.client.h "p)\GUI\[search-strings" vars.poe_version "] " control ".bmp")
			Settings_menu("search-strings")
		}
		Else Return
	}
	Else If V1InStr(check, "enable_")
	{
		ErrorLevel := EUI_Status(IniWrite, (vars.searchstrings.list[control].enable := !vars.searchstrings.list[control].enable), "ini" vars.poe_version "\search-strings.ini", "searches", control)
		Settings_menu("search-strings")
	}
	Else If (check = "add") || V1InStr(check, "copy_")
	{
		name := Trim(LLK_ControlGet(vars.hwnd.settings.name), " ")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.settings.name)
		If (name = "searches")
			v_error := V1Array("invalid name", 1)
		If vars.searchstrings.list.HasKey(name)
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

		If V1InStr(check, "copy_")
		{
			read := LLK_IniRead("ini" vars.poe_version "\search-strings.ini", control)
			write := "last coordinates="
			Loop Parse read, "`n", " `r"
				If !V1InStr(A_LoopField, "last coordinates")
					write .= "`n" A_LoopField
			ErrorLevel := EUI_Status(IniWrite, write, "ini" vars.poe_version "\search-strings.ini", name)
		}
		Else ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\search-strings.ini", name, "last coordinates")

		ErrorLevel := EUI_Status(IniWrite, 1, "ini" vars.poe_version "\search-strings.ini", "searches", name)
		Settings_menu("search-strings")
	}
	Else If (check = "universal_bind")
	{
		input := LLK_ControlGet(cHWND)
		LLKGui.Control((input != settings.searchstrings.universal_hotkey ? "-" : "+") "Hidden", vars.hwnd.settings.universal_save)
		LLKGui.Control((input != settings.searchstrings.universal_hotkey ? "-" : "+") "Hidden", vars.hwnd.settings.universal_save_bar)
	}
	Else If (check = "universal_save")
	{
		input := Trim(LLK_ControlGet(vars.hwnd.settings.universal_bind), " ")
		If !Blank(input) && !Hotkeys_Convert(input)
		{
			LLK_ToolTip(Lang_Trans("m_hotkeys_error"),,,,, "Red")
			Return
		}
		HotIfWinActive("ahk_group poe_ahk_window")
		If !Blank(settings.searchstrings.universal_hotkey)
			EUI_Hotkey(Hotkeys_Convert(settings.searchstrings.universal_hotkey), "String_Universal", "Off")
		If !Blank(input)
			EUI_Hotkey(Hotkeys_Convert(settings.searchstrings.universal_hotkey := input), "String_Universal", "On")
		ErrorLevel := EUI_Status(IniWrite, "`"" input "`"", "ini" vars.poe_version "\search-strings.ini", "universal_search-strings", "hotkey_")
		LLKGui.Control("+Hidden", vars.hwnd.settings.universal_save)
		LLKGui.Control("+Hidden", vars.hwnd.settings.universal_save_bar)
	}
	Else LLK_ToolTip("no action")
}

Settings_stash()
{
	global vars, settings
	static fSize := "", wActiveTab := ""

	hwnd := h := bookmarks_enabled := color1 := color2 := handle := tab := width := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fWidth := settings.general.fWidth, fHeight := settings.general.fHeight

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_stash2", " " Lang_Trans("global_enable") " ", "settings_stash enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.stash)

	If settings.features.stash && vars.help.settings["recentchanges stash-ninja"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges stash-ninja",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Stash‐Ninja")

	If !settings.features.stash
		Return

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_stash_active",,, 1), Lang_Trans("m_stash_infolder")), fSize, &wActiveTab, &h)
	}

	LLKGui.Font(v_GUI, "underline bold")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " 0x200 BackgroundTrans", Lang_Trans("global_general"))
	hwnd := LLKGui.Add(v_GUI, "Button", "xp yp wp hp Hidden Default  gSettings_stash2", "OK")
	LLKGui.Font(v_GUI, "norm")
	vars.hwnd.settings.apply_button := hwnd, league := Lang_Trans("global_league_" settings.general.league.1) " " Lang_Trans("global_league_" settings.general.league[vars.poe_version ? 3 : 4])

	If vars.client.stream
	{
		Gui_Label(v_GUI, "ys", " " Lang_Trans("global_hotkey") " ",,, V1Array(slop, 0, slop, 0))
		Gui_Label(v_GUI, "ys x+0 w" 6*fWidth,, "settings_stash hotkey",, V1Array(0, slop, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 4)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp  cBlack gSettings_stash2", settings.stash.hotkey)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings.hotkey := hwnd
	}

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_league") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_stash2 cLime", " " league " ", "settings_league selection other", "hwnd.settings.league_select", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_stash2", " " Lang_Trans("m_stash_globalprofiles") " ", "settings_stash global profiles", "hwnd.settings.use_global",,,, cButtons, settings.stash.use_global)
	Gui_Label(v_GUI, "ys x+0 gSettings_stash2", " " Lang_Trans("m_stash_pricehistory") " ", "settings_stash history", "hwnd.settings.history", V1Array(0, 1, 0, 1),,, cButtons, settings.stash.history)
	If settings.stash.use_global
		Settings_stash_profiles(v_GUI, "global")

	LLKGui.Font(v_GUI, "bold underline cWhite s" settings.general.fSize)
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_font",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_stash2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_stash2", settings.stash.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_stash2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	For key, val in settings.stash
		If IsObject(val) && val.bookmarking
		{
			bookmarks_enabled := 1
			Break
		}

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("stash_pricetags",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	colors := settings.stash.colors.Clone()

	Loop 3
	{
		If (A_Index = 2) || (A_Index = 3) && !bookmarks_enabled
			Continue
		color1 := colors[A_Index * 2 - 1], color2 := colors[A_Index * 2]
		Gui_Label(v_GUI, "Section ys x+0 c" color1, " 69.42 ", "settings_stash color tag" A_Index,,,, "push 000000", color2)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_stash2",, "settings_generic color double" handle, "hwnd.settings.color_" 2*A_Index - 1,,, "push 000000", color1)
		Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_stash2",, "settings_generic color double1" handle, "hwnd.settings.color_" 2*A_Index, V1Array(0, (slop && (!bookmarks_enabled || A_Index = 3)), 0, (slop && (!bookmarks_enabled || A_Index = 3))),, "push 000000", color2)
		handle .= "|"
	}

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs x" x_anchor " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_stash_tabs"))
	LLKGui.Font(v_GUI, "norm")

	If WinExist("ahk_id " vars.hwnd.stash.main) && vars.stash.active
		tab := vars.settings.selected_tab := vars.stash.active
	Else tab := 0

	tab_name := (tab ? Lang_Trans("m_stash_" tab) : Lang_Trans("global_none"))
	Gui_Label(v_GUI, "Section xs w" wActiveTab " Center", Lang_Trans("m_stash_active",,, 1), "settings_stash config",, V1Array(slop, 0, (slop && !tab), 0))

	If tab
		LLK_PanelDimensions(V1Array(tab_name, Lang_Trans("m_stash_bookmarking")), fSize, &width, &h)
	Gui_Label(v_GUI, "ys x+0" (tab ? " w" width : "") " Center", " " tab_name " ", "settings_stash config|",, V1Array(0, slop, 0, (slop && !tab)),,, 0, V1Array(tab, "FFFF00"))

	If !tab
		Return

	Gui_Label(v_GUI, "ys", " " Lang_Trans("m_stash_grid",,, 1) " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_stash2", "–", "settings_stash gap", "hwnd.settings.gap-_" tab,,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_stash2", settings.stash[tab].gap, "settings_stash gap|", "hwnd.settings.gap0_" tab,,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_stash2", "+", "settings_stash gap||", "hwnd.settings.gap+_" tab, V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "Section xs y+0 w" wActiveTab " Center gSettings_stash2", Lang_Trans("m_stash_infolder"), "settings_stash in folder", "hwnd.settings.infolder_" tab, V1Array(0, 0, slop, 0),,, cButtons, settings.stash[tab].in_folder)
	Gui_Label(v_GUI, "ys x+0 w" width " Center gSettings_stash2", Lang_Trans("m_stash_bookmarking"), "settings_stash bookmarking", "hwnd.settings.bookmarking_" tab, V1Array(0, 0, 0, slop),,, cButtons, settings.stash[tab].bookmarking)

	If !settings.stash.use_global
		Settings_stash_profiles(v_GUI, tab)
}

Settings_stash2(cHWND)
{
	global vars, settings
	static in_progress := ""

	check := ErrorLevel := hwnd := input := input0 := x := y := w := ""
	h := color := groups := gCheck := prev := types := lIndex := lType := ""
	currencies := v_array := lTop := lBot := valid := ""
	If in_progress
		Return
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), in_progress := 1
	If !V1InStr(check, "test") && !V1InStr(check, "font_")
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.stash := !settings.features.stash), "ini" vars.poe_version "\config.ini", "features", "enable stash-ninja")
		If !settings.features.stash
			Stash_Close()
		Settings_menu("stash-ninja")
	}
	Else If (check = "league_select")
		Settings_menu("general")
	Else If (check = "hotkey")
	{
		LLKGui.Control("+cRed", cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "apply_button")
	{
		hwnd := EUI_Value(ControlGetFocus, "ahk_id " vars.hwnd.settings.main)
		If !V1InStr(vars.hwnd.settings.hotkey, hwnd)
		{
			in_progress := 0
			Return
		}
		If (hwnd = vars.hwnd.settings.min_trade)
		{
			input := LLK_ControlGet(vars.hwnd.settings.min_trade)
			ErrorLevel := EUI_Status(IniWrite, (settings.stash.min_trade := !input ? "" : input), "ini" vars.poe_version "\stash-ninja.ini", "settings", "minimum trade value")
			Init_stash("bulk_trade"), Settings_menu("stash-ninja"), in_progress := 0
			Return
		}
		Else If (hwnd = vars.hwnd.settings.hotkey)
		{
			If (StrLen(input0 := LLK_ControlGet(vars.hwnd.settings.hotkey)) > 1)
				Loop Parse "^!#+"
					input := (A_Index = 1) ? input0 : input, input := V1StrReplace(input, A_LoopField)
			If !GetKeyVK(input)
			{
				EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.settings.hotkey)
				LLK_ToolTip(Lang_Trans("m_hotkeys_error"), 1.5, x + w - 1, y,, "Red")
			}
			Else
			{
				HotIfWinActive("ahk_group poe_window")
				EUI_Hotkey("~" Hotkeys_Convert(settings.stash.hotkey), "Stash_Selection", "Off")
				EUI_Hotkey("~" Hotkeys_Convert(settings.stash.hotkey := input0), "Stash_Selection", "On")
				ErrorLevel := EUI_Status(IniWrite, "`"" input0 "`"", "ini" vars.poe_version "\stash-ninja.ini", "settings", "hotkey")
				LLKGui.Control("+cBlack", vars.hwnd.settings.hotkey)
				LLKGui.Control("movedraw", vars.hwnd.settings.hotkey)
			}
			in_progress := 0
			Return
		}
	}
	Else If V1InStr(check, "enable_")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.stash[control].enable := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\stash-ninja.ini", control, "enable")
		If !settings.stash[control].enable && WinExist("ahk_id " vars.hwnd.stash.main)
			Stash_Close()
		Settings_menu("stash-ninja")
	}
	Else If (check = "history")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.history := !settings.stash.history), "ini" vars.poe_version "\stash-ninja.ini", "settings", "enable price history")
		LLKGui.Control("+c" (settings.stash.history ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "use_global")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.use_global := !settings.stash.use_global), "ini" vars.poe_version "\stash-ninja.ini", "settings", "use global profiles")
		Settings_menu()
		If WinExist("ahk_id " vars.hwnd.stash.main)
			Stash(vars.stash.active)
	}
	Else If (check = "exalt")
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.show_exalt := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\stash-ninja.ini", "settings", "show exalt conversion")
	Else If (check = "min_trade")
	{
		LLKGui.Control("+cRed", cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If (check = "autoprofiles")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.autoprofiles := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\stash-ninja.ini", "settings", "enable trade-value profiles")
		Init_stash("bulk_trade"), Settings_menu("stash-ninja")
	}
	Else If V1InStr(check, "font_")
	{
		If (control = "minus") && (settings.stash.fSize <= 6)
		{
			in_progress := 0
			Return
		}
		While GetKeyState("LButton", "P") ;&& !InStr(check, "reset")
		{
			If (control = "reset")
				settings.stash.fSize := settings.general.fSize
			Else settings.stash.fSize += (control = "minus" && settings.stash.fSize > 6) ? -1 : (control = "plus" ? 1 : 0)
			LLKGui.Control("Text", vars.hwnd.settings.font_reset, settings.stash.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.stash.fSize, "ini" vars.poe_version "\stash-ninja.ini", "settings", "font-size")
		Init_stash("font")
	}
	Else If V1InStr(check, "color_")
	{
		color := (vars.system.click = 1) ? RGB_Picker(settings.stash.colors[control]) : (V1InStr("135", control) ? "000000" : (control = 2) ? "00CC00" : (control = 4) ? "FF8000" : "00CCCC")
		If Blank(color)
		{
			in_progress := 0
			Return
		}
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.colors[control] := color), "ini" vars.poe_version "\stash-ninja.ini", "UI", (V1InStr("135", control) ? "text" : "background") " color" (control > 2 ? Ceil(control/2) : ""))
		Settings_menu("stash-ninja")
	}
	Else If V1InStr(check, "gap")
	{
		If V1InStr(check, "-") && (settings.stash[control].gap = 0)
		{
			in_progress := 0
			Return
		}
		If V1InStr(check, "0")
			settings.stash[control].gap := vars.stash.tabs[control].2
		Else settings.stash[control].gap += V1InStr(check, "-") ? -1 : 1
		ErrorLevel := EUI_Status(IniWrite, settings.stash[control].gap, "ini" vars.poe_version "\stash-ninja.ini", control, "gap")
		LLKGui.Control("Text", vars.hwnd.settings["gap0_" control], settings.stash[control].gap)
		Init_stash("gap")
	}
	Else If V1InStr(check, "infolder_")
	{
		groups := (vars.poe_version ? V1Array(V1Array("currency1"), V1Array("delirium"), V1Array("essences"), V1Array("ritual"), V1Array("runes1", "runes2", "soulcores", "idols"), V1Array("fragments"), V1Array("abyss"), V1Array("expedition"), V1Array("breach")) : V1Array(V1Array("fragments", "threads"), V1Array("currency1", "currency2", "currency3"), V1Array("delve"), V1Array("blight"), V1Array("delirium"), V1Array("essences"), V1Array("ultimatum")))
		gCheck := LLK_HasVal(groups, control,,,, 1)

		prev := settings.stash[control].in_folder
		For index, tab in groups[gCheck]
			ErrorLevel := EUI_Status(IniWrite, (settings.stash[tab].in_folder := !prev), "ini" vars.poe_version "\stash-ninja.ini", tab, "tab is in folder")
		LLKGui.Control("+c" (settings.stash[control].in_folder ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
		Init_stash(1)
	}
	Else If V1InStr(check, "bookmarking")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.stash[vars.stash.active].bookmarking := !settings.stash[vars.stash.active].bookmarking), "ini" vars.poe_version "\stash-ninja.ini", vars.stash.active, "bookmarking")
		Settings_menu()
	}
	Else If V1InStr(check, "limits")
	{
		types := V1Map("bot", 1, "top", 2, "cur", 3)
		input := V1StrReplace(LLK_ControlGet(cHWND), ",", "."), lIndex := V1SubStr(check, 7, 1), lType := types[V1SubStr(check, 8, 3)], tab := control, currencies := V1Array("c", "e", "d", "%")
		If (V1SubStr(input, 1, 1) = "." || V1SubStr(input, 0) = ".") || V1InStr(input, "+")
			input := "invalid"
		v_array := (tab = "global" ? settings.stash.global_profile : settings.stash[tab].limits)
		If Blank(input)
			settings.stash[tab].limits0[lIndex][lType] := v_array[lIndex][lType] := "", input := "null"
		Else
		{
			lTop := v_array[lIndex].2, lBot := v_array[lIndex].1
			If (lType < 3) && !IsNumber(input) || (lType = 1 && !Blank(lTop) && input > lTop) || (lType = 2 && !Blank(lBot) && input < lBot) || (lType = 3) && !V1InStr("c" (vars.poe_version ? "e" : "") "d%", input)
				valid := 0
			Else valid := 1
			LLKGui.Control("+c" (!valid ? "Red" : "Black"), cHWND)
			LLKGui.Control("movedraw", cHWND)
			If !valid
			{
				in_progress := 0
				Return
			}
			If (lType = 3)
				input := V1InStr("ced%", input)
			settings.stash[tab].limits0[lIndex][lType] := v_array[lIndex][lType] := input
			While V1InStr(v_array[lIndex][lType], ".") && V1InStr(".0", V1SubStr(v_array[lIndex][lType], 0))
				input := settings.stash[tab].limits0[lIndex][lType] := v_array[lIndex][lType] := V1SubStr(v_array[lIndex][lType], 1, -1)
		}
		ErrorLevel := EUI_Status(IniWrite, input, "ini" vars.poe_version "\stash-ninja.ini", (tab = "global" ? "global profiles" : tab), "limit " lIndex " " V1SubStr(check, 8, 3))
	}
	Else If V1InStr(check, "test")
		Stash(vars.settings.selected_stash, 1)
	Else LLK_ToolTip("no action")

	For index, val in V1Array("limits", "gap", "color_", "font_", "history", "folder", "bookmarking_")
		If V1InStr(check, val) && WinExist("ahk_id " vars.hwnd.stash.main)
			Stash("refresh", (val = "gap") ? 1 : 0)
	in_progress := 0
}

Settings_stash_profiles(v_GUI_name, tab)
{
	global vars, settings

	handle := v_array := hwnd2 := hwnd := style := hwnd1 := ""
	fHeight := settings.general.fHeight, cButtons := settings.general.cButtons, slop := settings.general.slop, fWidth := settings.general.fWidth
	currencies := V1Array("c", "e", "d", "%")
	Gui_Label(v_GUI_name, "Section xs y+" vars.settings.spacing " w" 5*fHeight + 20*fWidth " Center", " " Lang_Trans("m_stash_limits",,, 1) " ", "settings_stash limits",, V1Array(slop, slop, 0, 0))
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize - 2 " cBlack")

	Loop 5
	{
		Gui_Label(v_GUI_name, "Section " (A_Index = 1 ? "xs y+0" : "ys x+0") " w" fHeight " h" fHeight - 2 " Center 0x200 cWhite", A_Index, "settings_stash profiles" handle,,,,, 0)

		v_array := (tab = "global" ? settings.stash.global_profile[A_Index] : settings.stash[tab].limits[A_Index])
		Gui_Label(v_GUI_name, "xs y+0 w" fHeight " h" fHeight - 2,, "settings_stash currencies" handle,, V1Array(0, 0, (slop && A_Index = 1), 0),,, "0x50" cButtons)
		hwnd2 := LLKGui.Add(v_GUI_name, "Edit", "xp yp wp hp Center  gSettings_stash2 Limit1", currencies[v_array.3])

		Gui_Label(v_GUI_name, "Section ys x+0 w" 4*fWidth " h" fHeight - 2,, "settings_stash top" handle,,,,, "0x50" cButtons)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "xp yp wp hp Center  gSettings_stash2 Limit" style, v_array.2)

		Gui_Label(v_GUI_name, "xs y+0 w" 4*fWidth " h" fHeight - 2,, "settings_stash bot" handle,, V1Array(0, 0, 0, (slop && A_Index = 5)),,, "0x50" cButtons)
		hwnd1 := LLKGui.Add(v_GUI_name, "Edit", "xp yp wp hp Border Center  Limit gSettings_stash2 wp hp" style, v_array.1)
		vars.hwnd.settings["limits" A_Index "top_" tab] := hwnd, vars.hwnd.settings["limits" A_Index "bot_" tab] := hwnd1, vars.hwnd.settings["limits" A_Index "cur_" tab] := hwnd2, handle .= "|"
	}
}

Settings_statlas()
{
	global vars, settings

	hwnd := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, slop := settings.general.slop, cButtons := settings.general.cButtons, fHeight := settings.general.fHeight, fWidth := settings.general.fWidth

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection " gSettings_statlas2", " " Lang_Trans("global_enable") " ", "settings_statlas enable", "hwnd.settings.enable", slop,,, cButtons, settings.features.statlas)

	If settings.features.statlas && vars.help.settings["recentchanges statlas"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges statlas",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/Statlas")

	If !settings.features.statlas
		Return

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs Center y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_statlas2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_statlas2", settings.statlas.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_statlas2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "ys gSettings_statlas2", " " Lang_Trans("ms_mapping tracker") " ", "settings_statlas maptracker", "hwnd.settings.maptracker", slop,,, cButtons, settings.statlas.maptracker)

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_statlas2", " " Lang_Trans("global_troubleshoot") " ", "settings_statlas troubleshoot", "hwnd.settings.debug", V1Array(0, 1, 0, 1),,, cButtons, settings.statlas.debug)
}

Settings_statlas2(cHWND)
{
	global vars, settings

	check := ErrorLevel := height := width := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
		ErrorLevel := !KeyWait("LButton")

	If (check = "enable")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.features.statlas := !settings.features.statlas), "ini" vars.poe_version "\config.ini", "features", "enable statlas")
		Settings_menu("statlas")
	}
	Else If (check = "maptracker")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.statlas.maptracker := !settings.statlas.maptracker), "ini" vars.poe_version "\statlas.ini", "settings", "include map-tracker data")
		LLKGui.Control("+c" (settings.statlas.maptracker ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.statlas.fSize := settings.general.fSize
			Else settings.statlas.fSize += (control = "minus") ? -1 : 1, settings.statlas.fSize := (settings.statlas.fSize < 6) ? 6 : settings.statlas.fSize
			LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.statlas.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.statlas.fSize, "ini" vars.poe_version "\statlas.ini", "settings", "font-size")
		LLK_FontDimensions(settings.statlas.fSize, &height, &width), settings.statlas.fWidth := width, settings.statlas.fHeight := height
	}
	Else If (check = "debug")
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.statlas.debug := !settings.statlas.debug), "ini" vars.poe_version "\statlas.ini", "settings", "enable trouble-shooting")
		LLKGui.Control("+c" (settings.statlas.debug ? "Lime" : settings.general.cDisabled), cHWND)
		LLKGui.Control("movedraw", cHWND)
	}
	Else LLK_ToolTip("no action")
}

Settings_TLDR()
{
	global vars, settings
	static fSize := "", wHotkey := "", wShared := "", wExclusive := "", wStyle := ""

	hwnd := hHotkey := hShared := hExclusive := hStyle := wHotkey1 := handle := ""
	v_GUI := "settings_menu" vars.settings.GUI_toggle, x_anchor := vars.settings.x_anchor, margin := vars.settings.line1, shared := settings.TLDR.hotkey_shared, slop := settings.general.slop, cButtons := settings.general.cButtons
	fHeight := settings.general.fHeight, radius := settings.general.radius, fWidth := settings.general.fWidth, enabled := settings.features.TLDR

	Gui_Label(v_GUI, "Section x" x_anchor " y" vars.settings.ySelection . (vars.client.h <= 720 ? "" : " gSettings_TLDR2"), " " Lang_Trans("global_enable") " ", "settings_TLDR enable", "hwnd.settings.enable", slop,,, cButtons, enabled)

	If settings.features.TLDR && vars.help.settings["recentchanges tldr-tooltips"].Count()
		Gui_Label(v_GUI, "ys cFFFF00", " " Lang_Trans("global_changes") " ", "settings_recentchanges tldr-tooltips",, 1)

	Gui_Label(v_GUI, "ys", " " Lang_Trans("global_web") " ",,, V1Array(1, 0, 1, 0))
	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " wiki ", "settings_website",, V1Array(0, !enabled, 0, !enabled),,, cButtons), vars.URLs := V1Map((hwnd.text), "https://github.com/Lailloken/Exile-UI/wiki/TLDR‐Tooltips")

	If (vars.client.h <= 720)
	{
		LLKGui.Add(v_GUI, "Text", "xs Section cRed w" settings.general.fWidth * vars.settings.min_width " y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("m_ocr_unsupported"))
		Return
	}
	If !enabled
		Return

	hwnd := Gui_Label(v_GUI, "ys x+0 gURL cAqua", " ahk: keys ", "settings_website|",, V1Array(0, 1, 0, 1),,, cButtons), vars.URLs[hwnd.text] := "https://www.autohotkey.com/docs/v2/KeyList.htm"
	If (settings.general.lang_client != "english") && !vars.client.stream
	{
		Settings_unsupported()
		Return
	}

	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("ms_hotkeys"), Lang_Trans("global_save")), fSize, &wHotkey, &hHotkey), wHotkey -= 2
		LLK_PanelDimensions(V1Array(Lang_Trans("global_shared"), Lang_Trans("global_separate")), fSize, &wShared, &hShared), wShared := Max(wShared - 2, 8*settings.general.fWidth)
		LLK_PanelDimensions(V1Array(Lang_Trans("m_hotkeys_exclusive")), fSize, &wExclusive, &hExclusive), wExclusive -= 2
		LLK_PanelDimensions(V1Array(Lang_Trans("global_style") " 7", Lang_Trans("global_regular")), fSize, &wStyle, &hStyle), wStyle -= 2
	}
	If !settings.TLDR.hotkey_shared && !Blank(settings.TLDR.hotkey)
		wHotkey1 := Max(wHotkey, wExclusive)
	Else wHotkey1 := wHotkey

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_general"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Hidden Section xs w" wHotkey1 . (shared || Blank(settings.TLDR.hotkey) ? " h" 2*fHeight - 2 " 0x200" : "") " Center cRed gSettings_TLDR2", Lang_Trans("global_save"),, V1Array("hwnd.settings.hotkey_save", "_bar"), V1Array(slop, 0, (slop && (shared || Blank(settings.TLDR.hotkey))), 0), radius, "push FF0000", cButtons)
	Gui_Label(v_GUI, "xp yp w" wHotkey1 . (shared || Blank(settings.TLDR.hotkey) ? " h" 2*fHeight - 2 " 0x200" : "") " Center", Lang_Trans("ms_hotkeys"),,, V1Array(slop, 0, (slop && (shared || Blank(settings.TLDR.hotkey))), 0), radius)

	If !shared && !Blank(settings.TLDR.hotkey)
		Gui_Label(v_GUI, "xp y+0 w" wHotkey1 " Center gSettings_TLDR2", Lang_Trans("m_hotkeys_exclusive"), "settings_hotkeys omniblock", "hwnd.settings.hotkey_block", V1Array(0, 0, slop, 0),,, cButtons, settings.TLDR.hotkey_block)

	Gui_Label(v_GUI, "ys x+0 w" wShared " Center gSettings_TLDR2", Lang_Trans("global_shared"), "settings_TLDR hotkey shared", "hwnd.settings.hotkey_shared",,,, cButtons, V1Array(shared, "White"))
	Gui_Label(v_GUI, "xp y+0 w" (shared ? 2*wShared : wShared),, "settings_TLDR " (shared ? "z " : "") "hotkey",, V1Array(0, 0, 0, (slop && shared)),,, "0x50" cButtons)
	LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
	hwnd2 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center  cBlack gSettings_TLDR2", (shared ? settings.TLDR.z_hotkey : settings.TLDR.hotkey))
	vars.hwnd.settings.hotkey := hwnd2
	LLKGui.Font(v_GUI, "s" settings.general.fSize)

	Gui_Label(v_GUI, "ys " (shared ? "xp+" wShared : "x+0") " w" wShared " Center gSettings_TLDR2", Lang_Trans("global_separate"), "settings_TLDR hotkey separate", "hwnd.settings.hotkey_separate", V1Array(0, slop, 0, 0),,, cButtons, V1Array(!shared, "White"))

	If !shared
	{
		Gui_Label(v_GUI, "xp y+0 w" wShared,, "settings_TLDR z hotkey",, V1Array(0, 0, 0, slop),,, "0x50" cButtons)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp Center  cBlack gSettings_TLDR2", settings.TLDR.z_hotkey)
		vars.hwnd.settings.z_hotkey := hwnd
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
	}

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_misc") " ",,, V1Array(1, 0, 1, 0))
	Gui_Label(v_GUI, "ys x+0 gSettings_TLDR2", " " Lang_Trans("global_troubleshoot") " ", "settings_TLDR debug", "hwnd.settings.debug", V1Array(0, 1, 0, 1),,, cButtons, settings.TLDR.debug)

	LLKGui.Font(v_GUI, "bold underline")
	LLKGui.Add(v_GUI, "Text", "Section xs y+" vars.settings.spacing " BackgroundTrans", Lang_Trans("global_ui"))
	LLKGui.Font(v_GUI, "norm")

	Gui_Label(v_GUI, "Section xs", " " Lang_Trans("global_font") " ",,, V1Array(slop, 0, slop, 0))
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_TLDR2", "–", "settings_font-size", "hwnd.settings.font_minus",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" 3*fWidth " Center gSettings_TLDR2", settings.TLDR.fSize, "settings_font-size|", "hwnd.settings.font_reset",,,, cButtons)
	Gui_Label(v_GUI, "ys x+0 w" fHeight " Center gSettings_TLDR2", "+", "settings_font-size||", "hwnd.settings.font_plus", V1Array(0, slop, 0, slop),,, cButtons)

	Gui_Label(v_GUI, "Section xs w" 2*wStyle + 4*fHeight " Center", Lang_Trans("m_iteminfo_highlight",,, 1), "settings_TLDR colors",, V1Array(slop, slop, 0, 0))
	For index, v_array in settings.TLDR.colors
		Gui_Label(v_GUI, (V1InStr("135", A_Index) ? "Section xs y+0" : "ys x+0") " w" wStyle " Center c" v_array.1, (index = 0 ? Lang_Trans("global_regular") : Lang_Trans("global_style") " " index),,, V1Array(0, 0, (slop && A_Index = 5), 0),, "push 000000", v_array.2) , Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_TLDR2",, "settings_generic color double" handle, "hwnd.settings.color_" index "1",,, "push 000000", v_array.1) , Gui_Label(v_GUI, "ys x+0 w" fHeight " gSettings_TLDR2",, "settings_generic color double1" handle, "hwnd.settings.color_" index "2", V1Array(0, 0, 0, (slop && A_Index = 6)),, "push 000000", v_array.2), handle .= "|"
}

Settings_TLDR2(cHWND)
{
	global vars, settings
	static compat_text := ""

	check := ErrorLevel := input := setting := input_check := x := y := w := ""
	h := shared := v_type := height := width := pattern := color := mode := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If !V1InStr(check, "font_")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("ENTER")
	}

	Switch check
	{
		Case "enable":
			ErrorLevel := EUI_Status(IniWrite, (settings.features.TLDR := !settings.features.TLDR), "ini\config.ini", "Features", "enable tldr-tooltips")
			If !Blank(settings.TLDR.hotkey)
			{
				HotIfWinActive("ahk_group poe_ahk_window")
				EUI_Hotkey("*" (settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR.hotkey), "TLDR", (settings.features.TLDR ? "On" : "Off"))
			}
			If WinExist("ahk_id " vars.hwnd.TLDR.main)
				TLDR_Close()
			Settings_menu("tldr-tooltips")

		Case "debug":
			ErrorLevel := EUI_Status(IniWrite, (settings.TLDR.debug := !settings.TLDR.debug), "ini\TLDR.ini", "settings", "enable debug")
			LLKGui.Control("+c" (settings.TLDR.debug ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)

		Case "hotkey":
			input := LLK_ControlGet(cHWND), setting := settings.TLDR[settings.TLDR.hotkey_shared ? "z_hotkey" : "hotkey"]
			LLKGui.Control((input != setting ? "-" : "+") "Hidden", vars.hwnd.settings.hotkey_save)
			LLKGui.Control((input != setting ? "-" : "+") "Hidden", vars.hwnd.settings.hotkey_save_bar)

		Case "z_hotkey":
			input := LLK_ControlGet(cHWND)
			If (StrLen(input) != 1)
				Loop Parse "+!^#"
					input := V1StrReplace(input, A_LoopField)

			If Blank(input)
				ErrorLevel := EUI_Status(IniWrite, "`"`"", "ini" vars.poe_version "\TLDR.ini", "settings", "toggle highlighting hotkey")
			Else If GetKeyVK(input)
			{
				settings.TLDR.z_hotkey := input
				ErrorLevel := EUI_Status(IniWrite, input, "ini\TLDR.ini", "settings", "toggle highlighting hotkey")
				LLKGui.Control("+cBlack", cHWND)
			}
			Else LLKGui.Control("+cRed", cHWND)

			LLKGui.Control("movedraw", cHWND)

		Case "hotkey_save":
			input := LLK_ControlGet(vars.hwnd.settings.hotkey), input_check := input
			If (StrLen(input) != 1)
				Loop Parse "+!^#"
					input_check := V1StrReplace(input_check, A_LoopField)

			If Blank(input_check) || !GetKeyVK(input_check)
			{
				EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.settings.hotkey)
				LLK_ToolTip(Lang_Trans("m_hotkeys_error"),, x, y + h,, "red")
				Return
			}

			shared := settings.TLDR.hotkey_shared
			HotIf("WinActive(`"ahk_id `" vars.hwnd.poe_client) || WinActive(`"ahk_id `" vars.hwnd.TLDR.main)")
			If (shared && !Blank(settings.TLDR.z_hotkey) || !shared && !Blank(settings.TLDR.hotkey))
				EUI_Hotkey("*" (!shared && settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR[shared ? "z_hotkey" : "hotkey"]), "TLDR_Hotkey", "Off")

			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.TLDR[shared ? "z_hotkey" : "hotkey"] := input) "`"", "ini\TLDR.ini", "settings", (shared ? "toggle highlighting hotkey" : "hotkey"))
			settings.TLDR[(shared ? "z_hotkey" : "hotkey") "_single"] := input_check
			EUI_Hotkey("*" (!shared && settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR[shared ? "z_hotkey" : "hotkey"]), "TLDR_Hotkey")
			Settings_menu("tldr-tooltips")

		Case "hotkey_block":
			HotIf("WinActive(`"ahk_id `" vars.hwnd.poe_client) || WinActive(`"ahk_id `" vars.hwnd.TLDR.main)")
			EUI_Hotkey("*" (settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR.hotkey), "TLDR_Hotkey", "Off")
			ErrorLevel := EUI_Status(IniWrite, (settings.TLDR.hotkey_block := !settings.TLDR.hotkey_block), "ini\TLDR.ini", "settings", "block native key-function")
			EUI_Hotkey("*" (settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR.hotkey), "TLDR_Hotkey", "On")
			LLKGui.Control("+c" (settings.TLDR.hotkey_block ? "Lime" : settings.general.cDisabled), cHWND)
			LLKGui.Control("movedraw", cHWND)

		Default:
			If V1RegExMatch(check, "i)hotkey_(shared|separate)")
			{
				v_type := (V1InStr(check, "shared") ? "shared" : "separate")
				If (v_type = "shared") && settings.TLDR.hotkey_shared || (v_type = "separate") && !settings.TLDR.hotkey_shared
					Return
				If !Blank(settings.TLDR.hotkey) || !Blank(settings.TLDR.z_hotkey)
					HotIf("WinActive(`"ahk_id `" vars.hwnd.poe_client) || WinActive(`"ahk_id `" vars.hwnd.TLDR.main)")

				If !Blank(settings.TLDR.hotkey)
					EUI_Hotkey("*" (settings.TLDR.hotkey_block ? "" : "~") . Hotkeys_Convert(settings.TLDR.hotkey), "TLDR_Hotkey", (v_type = "shared" ? "Off" : "On"))
				If !Blank(settings.TLDR.z_hotkey)
					EUI_Hotkey("*~" . Hotkeys_Convert(settings.TLDR.z_hotkey), "TLDR_Hotkey", (v_type = "shared" ? "On" : "Off"))

				ErrorLevel := EUI_Status(IniWrite, (settings.TLDR.hotkey_shared := (V1InStr(check, "shared") ? 1 : 0)), "ini" vars.poe_version "\TLDR.ini", "settings", "shared hotkeys")
				Settings_menu("tldr-tooltips")
			}
			Else If V1InStr(check, "font")
			{
				While GetKeyState("LButton", "P")
				{
					If (control = "reset")
						settings.TLDR.fSize := settings.general.fSize
					Else settings.TLDR.fSize += (control = "minus") ? -1 : 1, settings.TLDR.fSize := (settings.TLDR.fSize < 6) ? 6 : settings.TLDR.fSize
					LLKGui.Control("text", vars.hwnd.settings.font_reset, settings.TLDR.fSize)
					Sleep(150)
				}
				ErrorLevel := EUI_Status(IniWrite, settings.TLDR.fSize, "ini\TLDR.ini", "settings", "font-size")
				LLK_FontDimensions(settings.TLDR.fSize, &height, &width), settings.TLDR.fWidth := width, settings.TLDR.fHeight := height
			}
			Else If V1InStr(check, "color_")
			{
				pattern := V1SubStr(control, 1, 1), v_type := V1SubStr(control, 2, 1)
				color := (vars.system.click = 1) ? RGB_Picker(settings.TLDR.colors[pattern][v_type]) : settings.TLDR.dColors[pattern][v_type]
				If !Blank(color)
				{
					settings.TLDR.colors[pattern][v_type] := color
					ErrorLevel := EUI_Status(IniWrite, settings.TLDR.colors[pattern].1 "," settings.TLDR.colors[pattern].2, "ini\TLDR.ini", "UI", "pattern " pattern)
					Settings_menu("tldr-tooltips")
				}
			}
			Else LLK_ToolTip("no action: " check)

			If (V1InStr(check, "color_") || V1InStr(check, "font")) && vars.hwnd.TLDR.main && WinExist("ahk_id " vars.hwnd.TLDR.main)
				mode := vars.TLDR.last, %("TLDR" mode)%()
	}
}

Settings_unsupported()
{
	global vars, settings

	v_GUI := "settings_menu" vars.settings.GUI_toggle
	LLKGui.Font(v_GUI, "norm")
	LLKGui.Add(v_GUI, "Text", "xs Section y+" vars.settings.spacing " BackgroundTrans", "this feature is not available on clients`nwith an unsupported language.`n`nit will be available once a language-`npack for the current language has been`ninstalled.`n`nthese packs have to be created by the`ncommunity. to find out if there are any`nfor your language or how to`ncreate one, click the link below.`n")
	LLKGui.Font(v_GUI, "norm")
	LLKGui.Add(v_GUI, "Link", "Section xs BackgroundTrans", "<a href=`"https://github.com/Lailloken/Exile-UI/discussions/categories/translations-localization`">exile ui discussions: translations</a>")
}

Settings_updater()
{
	global vars
	name := "settings_menu" vars.settings.GUI_toggle
	LLKGui.Add(name, "Text", "ys Section cWhite", "AutoHotkey " A_AhkVersion " (64-bit)")
	LLKGui.Add(name, "Text", "xs cWhite", "Install code updates manually from the v2 fork.")
	LLKGui.Add(name, "Text", "xs cAqua gSettings_updater2", "Open the fork on GitHub")
}

Settings_updater2(*)
{
	Run("https://github.com/Nocturnxl/-Exile-UI-AHKv2")
}

Settings_CharTracking(mode, wEdits := "", yCoord := 0)
{
	global vars, settings
	static fSize := "", wChar := "", wChar2 := ""

	hChar := hChar2 := color := valid_char := wClass := hClass := build_text := ""
	If (fSize != settings.general.fSize)
	{
		fSize := settings.general.fSize
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_character") " ", Lang_Trans("global_info") " ", " " Lang_Trans("global_update") " "), fSize, &wChar, &hChar,,, 0), wChar -= 2
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_character") " ", Lang_Trans("global_league") " ", Lang_Trans("global_info") " ", " " Lang_Trans("global_update") " "), fSize, &wChar2, &hChar2,,, 0), wChar2 -= 2
	}

	v_GUI := "settings_menu" vars.settings.GUI_toggle, margin := settings.general.fWidth/4, profile := settings.leveltracker.profile, x_anchor := vars.settings.x_anchor, line1 := vars.settings.line1
	char := settings.leveltracker["guide" profile].info.character, fHeight := settings.general.fHeight, slop := settings.general.slop, build := settings.maptracker.character, radius := settings.general.radius
	cButtons := settings.general.cButtons, cButtons2 := settings.general.cButtons2, level := (mode = "general" || mode = "leveltracker" && settings.general.character = char ? vars.log.level : "")
	If (mode = "general")
		color := " " (vars.log.level ? "cLime" : (settings.general.character ? "cYellow" : "c" settings.general.cDisabled))
	Else color := " " (vars.log.level && settings.general.character = char ? "cLime" : (char ? "cYellow" : "c" settings.general.cDisabled))

	wEdits := (!wEdits ? settings.general.fWidth2 * 18 : wEdits - (mode = "general" ? wChar2 : wChar))
	If (valid_char := (mode = "general" && settings.general.character || mode = "leveltracker" && vars.log.level && settings.general.character && settings.general.character = char))
		LLK_PanelDimensions(V1Array(vars.log.character_class " (" vars.log.level ")"), settings.general.fSize - 4, &wClass, &hClass), wEdits := Max(wEdits, wClass)

	style := (mode = "general" ? "xs x" x_anchor . (yCoord ? " y" yCoord + line1 : " y+" line1) : "ys")
	Gui_Label(v_GUI, "Section " style " w" (mode = "general" ? wChar2 : wChar) " Center" color , Lang_Trans("m_general_character"), "settings_" (mode = "general" ? "active character status" : "leveltracker character status"),, V1Array(1, 0, (mode = "general" && !settings.general.character), 0), radius)
	hwnd := LLKGui.Add(v_GUI, "Button", "Hidden xp yp wp hp Default  gSettings_CharTracking2", "ok")
	vars.hwnd.settings.save_buildinfo := hwnd

	If (mode = "general" && settings.general.character || mode = "leveltracker")
		Gui_Label(v_GUI, (mode = "leveltracker" && !char ? "Hidden " : "") "xp y+0 w" (mode = "general" ? wChar2 : wChar) " Center gSettings_CharTracking2", Lang_Trans("global_update"), "settings_active character whois", V1Array("hwnd.settings.refresh_class", "_bar"), V1Array(0, 0, (mode = "general" && !build), 0),,, cButtons) , Gui_Label(v_GUI, (mode = "leveltracker" && !char ? "" : "Hidden ") "xp yp wp",,, V1Array("hwnd.settings.filler", "_bar"))

	Gui_Label(v_GUI, "ys x+0 w" wEdits,, "settings_" (mode = "general" ? "active character" : "leveltracker character info"),, V1Array(0, 1, 0, (mode = "general" && !settings.general.character)),,, "0x50" cButtons2)

	LLKGui.Font(v_GUI, "s" settings.general.fSize - (mode = "general" ? 2 : 4))
	char_text := (mode = "general" ? settings.general.character : settings.leveltracker["guide" profile].info.character)
	hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  LowerCase gSettings_CharTracking2", char_text)

	If (mode = "general" && settings.general.character || mode = "leveltracker")
		Gui_Label(v_GUI, "xs xp y+0 wp h" fHeight - 2 " 0x200", " " Lang_Trans("system_parenthesis",, V1Array((level ? level : "00"))) " " (level ? vars.log.character_class : Lang_Trans("m_permission_unknown")), "settings_ascendancy",, V1Array(0, 0, 0, (mode = "general" && !build)),,, 0)
	LLKGui.Font(v_GUI, "s" settings.general.fSize)
	vars.hwnd.settings.charinfo := hwnd1

	If vars.log.level && settings.features.maptracker && settings.maptracker.character || (mode = "leveltracker")
	{
		Gui_Label(v_GUI, "Section xs y+0 w" (mode = "leveltracker" ? wChar : wChar2) " Center", Lang_Trans("global_info"),,, V1Array(0, 0, slop, 0), radius)
		LLKGui.Font(v_GUI, "s" settings.general.fSize - 2)
		build_text := (mode = "general" ? settings.general.build : settings.leveltracker["guide" profile].info.name)
		Gui_Label(v_GUI, "ys x+0 w" wEdits " h" fHeight - 2,, "settings_" (mode = "general" ? "active build" : "leveltracker profile name"),, V1Array(0, 0, 0, slop),,, "0x50" cButtons2)
		hwnd1 := LLKGui.Add(v_GUI, "Edit", "xp yp wp hp cBlack  LowerCase gSettings_CharTracking2", build_text)
		LLKGui.Font(v_GUI, "s" settings.general.fSize)
		vars.hwnd.settings.buildinfo := hwnd1
	}
}

Settings_CharTracking2(cHWND)
{
	global vars, settings
	static char_wait := ""

	check := ErrorLevel := char := charinfo := buildinfo := profile := bla := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If char_wait
		Return
	char_wait := 1, active := vars.settings.active

	If (check = "refresh_class")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
		If !(char := LLK_ControlGet(vars.hwnd.settings.charinfo))
			Return (char_wait := 0)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
		A_Clipboard := "/whois " char
		ErrorLevel := !ClipWait(0.1)
		SendInput("{Enter}")
		Sleep(100)
		SendInput("^{a}^{v}{Enter}")
		Sleep(100)
		A_Clipboard := ""
	}
	Else If (check = "charinfo" || check = "buildinfo")
	{
		charinfo := LLK_ControlGet(vars.hwnd.settings.charinfo), buildinfo := LLK_ControlGet(vars.hwnd.settings.buildinfo), profile := settings.leveltracker.profile
		If (active = "leveling tracker" && charinfo . buildinfo != settings.leveltracker["guide" profile].info.character . settings.leveltracker["guide" profile].info.name) || (active = "general" && charinfo . buildinfo != settings.general.character . settings.general.build)
		{
			LLKGui.Control("-Hidden", vars.hwnd.settings.filler)
			LLKGui.Control("-Hidden", vars.hwnd.settings.filler_bar)
			LLKGui.Control("+Hidden", vars.hwnd.settings.refresh_class)
			LLKGui.Control("+Hidden", vars.hwnd.settings.refresh_class_bar)
		}
		Else
		{
			LLKGui.Control("+Hidden", vars.hwnd.settings.filler)
			LLKGui.Control("+Hidden", vars.hwnd.settings.filler_bar)
			LLKGui.Control("-Hidden", vars.hwnd.settings.refresh_class)
			LLKGui.Control("-Hidden", vars.hwnd.settings.refresh_class_bar)
		}
	}
	Else If (check = "save_buildinfo" || cHWND = "refresh")
		bla := 1
	Else LLK_ToolTip("no action")

	If (check = "save_buildinfo" || check = "refresh_class")
	{
		charinfo := Trim(LLK_ControlGet(vars.hwnd.settings.charinfo), " "), buildinfo := Trim(LLK_ControlGet(vars.hwnd.settings.buildinfo), " "), profile := settings.leveltracker.profile
		If (active = "leveling tracker")
		{
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.leveltracker["guide" profile].info.character := charinfo) "`"", "ini" vars.poe_version "\leveling guide" profile ".ini", "info", "character")
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.leveltracker["guide" profile].info.name := buildinfo) "`"", "ini" vars.poe_version "\leveling guide" profile ".ini", "info", "name")
			vars.leveltracker.characters[(profile ? profile : 1)] := V1Map("character", charinfo, "build", buildinfo)
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.general.character := charinfo) "`"", "ini" vars.poe_version "\config.ini", "settings", "active character")
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.general.build := (Blank(charinfo) ? "" : buildinfo)) "`"", "ini" vars.poe_version "\config.ini", "settings", "active build")
	}

	If (check = "save_buildinfo" || cHWND = "refresh" || check = "refresh_class")
	{
		Init_log("refresh")
		If WinExist("ahk_id " vars.hwnd.geartracker.main)
			Geartracker_GUI()
		Else If settings.leveltracker.geartracker && vars.hwnd.geartracker.main
			Geartracker_GUI("refresh")
		If LLK_Overlay(vars.hwnd.leveltracker.main, "check")
			Leveltracker_Progress()
		If settings.features.maptracker && settings.maptracker.character
			Maptracker_GUI()
		If (check != "refresh_class")
			Settings_menu(active)
	}
	char_wait := 0
}

Settings_LeagueSelection(&yCoord, &width)
{
	global vars, settings
	static fSize := "", wLeague := "", widths := "", widths_count := ""

	hLeague := xFirst := yFirst := wFirst := hFirst := loops := outer := dimensions := ""
	height := count_prev := count := ""
	leagues := vars.leagues, league := settings.general.league, slop := settings.general.slop, radius := settings.general.radius, x_anchor := vars.settings.x_anchor, cButtons := settings.general.cButtons
	objects := V1Array(leagues, leagues[league.1], leagues[league.1][league.2], leagues[league.1][league.2][league.3], leagues[league.1][league.2][league.3][league.4]), cButtons2 := settings.general.cButtons2
	fHeight := settings.general.fHeight

	If (fSize != settings.general.fSize) || (widths_count != objects[(vars.poe_version ? 3 : 4)].Count())
	{
		fSize := settings.general.fSize, widths := V1Array()
		LLK_PanelDimensions(V1Array(Lang_Trans("m_general_character") " ", Lang_Trans("global_league") " ", " " Lang_Trans("global_update") " "), fSize, &wLeague, &hLeague,,, 0)
	}
	widths_count := objects[(vars.poe_version ? 3 : 4)].Count()

	v_GUI := "settings_menu" vars.settings.GUI_toggle, margin := settings.general.fWidth/4
	hwnd := Gui_Label(v_GUI, "Section xs x" x_anchor " w" wLeague " Center", Lang_Trans("global_league"), "settings_league selection",, V1Array(1, 0, 0, 0), radius)
	Gui_Label(v_GUI, "xp y+0 w" wLeague " Center gSettings_LeagueSelection2", Lang_Trans("global_update"), "settings_league update", "hwnd.settings.league_update", V1Array(0, 0, 1, 0),,, cButtons)
	handle := "|"
	EUI_Position(ControlGetPos, &xFirst, &yFirst, &wFirst, &hFirst, hwnd.back)

	LLKGui.Font(v_GUI, "s" fSize - (vars.poe_version ? 0 : 2))
	Loop (loops := (vars.poe_version ? 3 : 4))
	{
		outer := A_Index
		If Blank(widths[outer])
		{
			dimensions := V1Array()
			For key in objects[outer]
				dimensions.Push(Lang_Trans("global_league_" key))
			LLK_PanelDimensions(dimensions, fSize - (vars.poe_version ? 0 : 2), &width, &height), widths[outer] := width
		}
		For key in objects[outer]
			hwnd := Gui_Label(v_GUI, (A_Index = 1 ? "Section ys x+0" : "xs y+0") " w" widths[outer] " h" settings.general.fHeight - 2 " 0x200 Center gSettings_LeagueSelection2" (key = league[outer] ? " cLime" : "") , Lang_Trans("global_league_" key), "settings_league selection" handle, "hwnd.settings.leagueselect_" outer "|" key, V1Array(0, (outer = loops && A_Index = 1), (count_prev && A_Index = objects[outer].Count() && A_Index > count_prev ? 1 : 0) , ((objects[outer + 1].Count() && objects[outer].Count() > objects[outer + 1].Count() || !objects[outer + 1].Count()) && A_Index = objects[outer].Count())),,, cButtons) , handle .= "|", count := A_Index
		count_prev := count
	}

	height := settings.general.fHeight * count
	yCoord := yFirst + Max(2*hFirst, height), width := LLK_ControlGetPos(hwnd.back).xMax - xFirst
	LLKGui.Font(v_GUI, "s" fSize)
}

Settings_LeagueSelection2(cHWND := "")
{
	global vars, settings, json

	check := league := target := v_string := file_check := ""
	check := LLK_HasVal(vars.hwnd.settings, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	ErrorLevel := !KeyWait("LButton")
	If V1InStr(check, "leagueselect_")
	{
		control := V1Split(control, "|"), settings.general.league[control.1] := control.2, league := settings.general.league
		target := (vars.poe_version ? vars.leagues[league.1][league.2][league.3] : vars.leagues[league.1][league.2][league.3][league.4])
		If !target
			Loop (vars.poe_version ? 3 : 4)
				If (A_Index != control.1)
					settings.general.league[A_Index] := settings.general.league0[A_Index]

		For index, val in settings.general.league
			v_string .= (v_string ? "|" : "") val
		ErrorLevel := EUI_Status(IniWrite, "`"" v_string "`"", "ini" vars.poe_version "\config.ini", "settings", "league")
		Stash_PriceFetch("flush"), vars.economy := V1Map()
		If WinExist("ahk_id " vars.hwnd.stash.main)
			Stash("refresh")
		If WinExist("ahk_id " vars.hwnd.async.main)
			AsyncTrade()
		If WinExist("ahk_id " vars.hwnd.exchange.main)
			Exchange()
		If WinExist("ahk_id " vars.hwnd.lootfilter.main)
			Lootfilter_Editor()
		Settings_menu()
	}
	Else If (check = "league_update")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := EUI_Status(FileDelete, "data\global\league update.json")
		ErrorLevel := EUI_Status(Download, "https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/misc/leagues" V1StrReplace(vars.poe_version, " ", "%20") ".json", "data\global\league update.json")
		If ErrorLevel || !FileExist("data\global\league update.json")
		{
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "Red")
			Return
		}
		Try file_check := json.Load(LLK_FileRead("data\global\league update.json", 1))

		If !IsObject(file_check)
		{
			LLK_ToolTip(Lang_Trans("global_fail"),,,,, "Red")
			ErrorLevel := EUI_Status(FileDelete, "data\global\league update.json")
			Return
		}
		ErrorLevel := EUI_Status(FileMove, "data\global\league update.json", "data\global\leagues" vars.poe_version ".json", 1)
		vars.leagues := json.Load(LLK_FileRead("data\global\leagues" vars.poe_version ".json", 1))
		league := settings.general.league
		If vars.poe_version && !vars.leagues[league.1][league.2][league.3] || !vars.poe_version && !vars.leagues[league.1][league.2][league.3][league.4]
			settings.general.league := settings.general.league0.Clone(), Stash_PriceFetch("flush")
		Settings_menu(), LLK_ToolTip(Lang_Trans("global_success"),,,,, "Lime")
	}
	Else LLK_ToolTip("no action")
}

Settings_WriteTest(cHWND := "")
{
	global vars, settings
	static running := ""

	status := folder_creation := ini_creation := pWriteTest := img_creation := ""
	If running
		Return
	running := 1, HWND_bar := vars.hwnd.settings.bar_writetest, yes := Lang_Trans("m_permission_yes"), no := Lang_Trans("m_permission_no"), unknown := Lang_Trans("m_permission_unknown")
	LLKGui.Control("+cGreen", HWND_bar)
	ErrorLevel := EUI_Status(DirDelete, "data\write-test\", 1)
	If FileExist("data\write-test\")
	{
		running := 0
		Gui_MsgBox("write-test error",, V1Array(Lang_Trans("m_permission_error"), Lang_Trans("m_permission_error", 2)))
		Run("explore " A_WorkingDir "\data\")
		Return
	}
	status .= Lang_Trans("m_permission_admin") " " (A_IsAdmin ? yes : no) "`n"
	ErrorLevel := EUI_Status(DirCreate, "data\write-test\")
	LLKGui.Control("", HWND_bar, 100)
	Sleep(250)
	status .= Lang_Trans("m_permission_folder", 1) " " (FileExist("data\write-test\") ? yes : no) "`n", folder_creation := FileExist("data\write-test\") ? 1 : 0

	ErrorLevel := EUI_Status(FileAppend, "", "data\write-test.ini")
	LLKGui.Control("", HWND_bar, 200)
	Sleep(250)
	status .= Lang_Trans("m_permission_ini", 1) " " (FileExist("data\write-test.ini") ? yes : no) "`n", ini_creation := FileExist("data\write-test.ini") ? 1 : 0

	ErrorLevel := EUI_Status(IniWrite, 1, "data\write-test.ini", "write-test", "test")
	LLKGui.Control("", HWND_bar, 300)
	Sleep(250)
	ini_test := EUI_Value(EUI_ReadIni, "data\write-test.ini", "write-test", "test", 0)
	status .= Lang_Trans("m_permission_ini", 2) " " (ini_test ? yes : no) "`n"

	pWriteTest := Gdip_BitmapFromScreen("0|0|100|100"), Gdip_SaveBitmapToFile(pWriteTest, "data\write-test.bmp", 100), Gdip_DisposeImage(pWriteTest)
	LLKGui.Control("", HWND_bar, 400)
	Sleep(250)
	status .= Lang_Trans("m_permission_image", 1) " " (FileExist("data\write-test.bmp") ? yes : no) "`n", img_creation := FileExist("data\write-test.bmp") ? 1 : 0

	If folder_creation
	{
		ErrorLevel := EUI_Status(DirDelete, "data\write-test\")
		Sleep(250)
		status .= Lang_Trans("m_permission_folder", 2) " " (!FileExist("data\write-test\") ? yes : no) "`n"
	}
	Else status .= Lang_Trans("m_permission_folder", 2) " " unknown "`n"
	LLKGui.Control("", HWND_bar, 500)

	If ini_creation
	{
		ErrorLevel := EUI_Status(FileDelete, "data\write-test.ini")
		Sleep(250)
		status .= Lang_Trans("m_permission_ini", 3) " " (!FileExist("data\write-test.ini") ? yes : no) "`n"
	}
	Else status .= Lang_Trans("m_permission_ini", 3) " " unknown "`n"
	LLKGui.Control("", HWND_bar, 600)

	If img_creation
	{
		ErrorLevel := EUI_Status(FileDelete, "data\write-test.bmp")
		Sleep(250)
		status .= Lang_Trans("m_permission_image", 2) " " (!FileExist("data\write-test.bmp") ? yes : no)
	}
	Else status .= Lang_Trans("m_permission_image", 2) " " unknown
	LLKGui.Control("", HWND_bar, 700)

	If !A_IsAdmin
		status .= "`n(color:aqua)" Lang_Trans("m_permission_restart")

	If Gui_MsgBox("write-test results", Lang_Trans("m_permission_header"), V1Split(status, "`n", " "),, (!A_IsAdmin ? V1Array("yes", "no") : "")) && !A_IsAdmin
	{
		ErrorLevel := EUI_Status(IniWrite, vars.settings.active, "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
		Run("*RunAs `"" A_AhkPath "`" /restart `"" A_ScriptFullPath "`"")
		ExitApp()
	}
	LLKGui.Control("", HWND_bar, (running := 0))
}
