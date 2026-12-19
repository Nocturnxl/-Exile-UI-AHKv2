#SingleInstance Force
#Requires AutoHotkey v2.0.34 64-bit
; Static #HotIf expressions can run on a desktop click before a client exists.
Suspend(true)
#Include %A_ScriptDir%
#Include data\V2Objects.ahk
#Include data\V2Strings.ahk
#Include data\V2Commands.ahk
#Include data\V2Gui.ahk
#Include data\V2Runtime.ahk
#Hotstring NoMouse
#UseHook
#MaxThreads 255
#Include data\Class_CustomFont.ahk
#Include data\External Functions.ahk
#Include data\JSON.ahk

ListLines(false)
SetWorkingDir(A_ScriptDir)
DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
SetKeyDelay(100)
CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")
CoordMode("ToolTip", "Screen")
SendMode("Input")
SetTitleMatchMode(2)
A_IconTip := "Exile UI - Waiting for Path of Exile"
TraySetIcon("img\GUI\tray.ico")

win_not_exist := moved := 0
settings := V1Map()
vars := V1Map("general", V1Map("runcheck", A_TickCount), "logging", FileExist("data\log.txt"), "MainThread", 1, "news", V1Map(), "update", V1Array(0)), LLK_Log("waiting for valid game-clients...")
OnExit(EUI_Exit)
timeout := V1Array(LLK_IniRead("ini\config.ini", "settings", "kill script", 1), LLK_IniRead("ini\config.ini", "settings", "kill-timeout", 1))
While !WinExist("ahk_class POEWindowClass") && !WinExist("ahk_exe GeForceNOW.exe") ;wait for game-client window
{
	If timeout.1 && (A_TickCount >= vars.general.runcheck + 60000 * timeout.2)
		ExitApp()
	win_not_exist := 1
	Sleep(500)
}

;band-aid fix for situations in which the client was launched after the script, and the script detected an unsupported resolution because the PoE-client window was being resized during window-detection
If win_not_exist && (WinExist("ahk_class POEWindowClass") || WinExist("ahk_exe GeForceNOW.exe"))
	Sleep(5000)
LLK_Log("found game-client")
vars.poe_version := CheckClient(), LLK_Log("--- tool launched" (vars.poe_version ? " (PoE 2)" : "") " ---")

If FileExist("add-ons")
{
	other_version := (vars.poe_version ? "" : " 2")
	If FileExist("add-ons\loader" other_version)
		ErrorLevel := EUI_Status(FileMove, "add-ons\loader" other_version, "add-ons\loader" other_version " (inactive)", (moved := 1))
	If FileExist("add-ons\loader" vars.poe_version " (inactive)")
		ErrorLevel := EUI_Status(FileMove, "add-ons\loader" vars.poe_version " (inactive)", "add-ons\loader" vars.poe_version, (moved := 1))

	If moved
	{
		Sleep(500)
		Reload()
		ExitApp()
	}
}

Init_vars()
OnMessage(0x0204, RightClick)
OnMessage(0x004A, StringReceive)
Startup()
Init_screenchecks(), LLK_Log("initialized screenchecks settings")
Init_general(), LLK_Log("initialized general settings")
Init_anoints(), LLK_Log("initialized anoints settings")
Init_betrayal(), LLK_Log("initialized betrayal settings")
Init_cheatsheets(), LLK_Log("initialized cheat-sheet settings")
Init_cloneframes(), LLK_Log("initialized clone-frames settings")
Init_exchange(), LLK_Log("initialized vaal street settings")
If WinExist("ahk_exe GeForceNOW.exe")
	Init_geforce(), LLK_Log("initialized geforce now settings")
Init_iteminfo(), LLK_Log("initialized item-info settings")
Init_legion(), LLK_Log("initialized seed-explorer settings")
Init_Lootfilter(), LLK_Log("initialized FilterSpoon settings")
Init_macros(), LLK_Log("initialized chat-macro settings")
Init_mapinfo(), LLK_Log("initialized map-info settings")
Init_TLDR(), LLK_Log("initialized TLDR-tooltip settings")
Init_searchstrings(), LLK_Log("initialized search-strings settings")
Init_leveltracker(), LLK_Log("initialized act-tracker settings")
Init_actdecoder(), LLK_Log("initialized act-decoder settings")
Init_maptracker(), LLK_Log("initialized map-tracker settings")
Init_qol(), LLK_Log("initialized minor qol settings")
Init_notifications(), LLK_Log("initialized notification settings")
Init_recombination(), LLK_Log("initialized recombination settings")
Init_sanctum(), LLK_Log("initialized sanctum planner settings")
Init_stash(), LLK_Log("initialized stash-ninja settings")
Init_statlas(), LLK_Log("initialized statlas settings")
Init_Runeshape(), LLK_Log("initialized rune-ninja settings")
Init_hotkeys(), LLK_Log("initialized hotkey settings")
Resolution_check()
Settings_menu("init")

; Make the tray usable even while the game is waiting to regain focus.
A_TrayMenu.Add()
A_TrayMenu.Add("Settings", EUI_TraySettings)
A_TrayMenu.Default := "Settings"

SetTimer(EUI_Tick, 1000)
SetTimer(Loop_main, 50)

vars.system.timeout := 0
A_IconTip := "Exile UI - Double-click for Settings"
Suspend(false)
LLK_Log("waiting for focus on client-window...")
If !settings.general.dev
	ErrorLevel := !WinWaitActive("ahk_group poe_window")
Else
{
	ErrorLevel := !WinWaitActive("ahk_group poe_ahk_window")
	SoundBeep(100)
}
LLK_Log("client is focused")

SetTimer(Log_Loop, 1000)

If (check := LLK_IniRead("ini" vars.poe_version "\config.ini", "versions", "reload settings"))
{
	Settings_menu(check,, 0)
	ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "Versions", "reload settings")
}
LLK_Log("+++ tool is running +++")

For key, val in vars.addons.list
	v_func := val.info.classname, vars.addons.list[key].func := %v_func%(val.info.name)
Return

#Include modules\_functions.ahk
#Include modules\act-decoder.ahk
#Include modules\anoints.ahk
#Include modules\betrayal-info.ahk
#Include modules\cheat sheets.ahk
#Include modules\client log.ahk
#Include modules\clone-frames.ahk
#Include modules\exchange.ahk
#Include modules\GUI.ahk
#Include modules\hotkeys.ahk
#Include *i modules\hotkeys custom.ahk
#Include modules\item-checker.ahk
#Include modules\languages.ahk
#Include modules\leveling tracker.ahk
#Include modules\lootfilter.ahk
#Include modules\macros.ahk
#Include modules\map-info.ahk
#Include modules\map tracker.ahk
#Include modules\omni-key.ahk
#Include modules\notifications.ahk
#Include modules\qol tools.ahk
#Include modules\recombination.ahk
#Include modules\rune-ninja.ahk
#Include modules\sanctum.ahk
#Include modules\screen-checks.ahk
#Include modules\search-strings.ahk
#Include modules\seed-explorer.ahk
#Include modules\settings menu.ahk
#Include modules\stash-ninja.ahk
#Include modules\statlas.ahk
#Include modules\TLDR tooltips.ahk
#Include *i add-ons\loader
#Include *i add-ons\loader 2

EUI_TraySettings(*)
{
	; v1 passed the tray menu name as argument three. v2 passes the menu object.
	Settings_menu("", 0, "tray")
}

EUI_Exit(*)
{
	global vars, settings, Json

	ErrorLevel := ""
	Gdip_Shutdown(vars.general.Gdip)
	if IsObject(vars.log.file)
		vars.log.file.Close()

	If vars.general.MultiThreading
		ErrorLevel := EUI_Status(PostMessage, 0x8000, 0, 0, , vars.general.bThread)

	If (vars.system.timeout != 0) ;script exited before completing startup routines: return here to prevent storing corrupt/incomplete data in ini-files
		Return
	If !vars.poe_version && IsObject(vars.betrayal.board) && (vars.betrayal.board0 != Json.Dump(vars.betrayal.board))
		ErrorLevel := EUI_Status(IniWrite, "`"" Json.Dump(vars.betrayal.board) "`"", "ini\betrayal info.ini", "settings", "board")
	timer := vars.leveltracker.timer
	If IsNumber(timer.current_split) && (timer.current_split != timer.current_split0)
		ErrorLevel := EUI_Status(IniWrite, vars.leveltracker.timer.current_split, "ini" vars.poe_version "\leveling tracker.ini", "current run" settings.leveltracker.profile, "time")

	If vars.maptracker.map.date_time
		Maptracker_Save()

	If vars.quickpob.style && WinExist("ahk_id " vars.quickpob.hwnd_pob)
		EUI_Status(WinSetExStyle, "-0x80", "ahk_id " vars.quickpob.hwnd_pob)
}

Economy_Update(v_type := "currency", minutes := 60)
{
	global vars, settings

	league := success := ini := ErrorLevel := ""
	timestamp := vars.economy[v_type].timestamp, league := settings.general.league.Clone(), league := (vars.poe_version ? vars.leagues[league.1].trade[league.3] : vars.leagues[league.1].trade.normal[league.4])
	If (timestamp.2 != "failed" && (!IsNumber(timestamp) || LLK_TimeElapsed(timestamp) > minutes)) || (timestamp.2 = "failed" && LLK_TimeElapsed(timestamp.1) > 10)
	{
		If !IsNumber(vars.stash[v_type].timestamp) || (vars.stash[v_type].league != league) || (LLK_TimeElapsed(vars.stash[v_type].timestamp) > minutes)
		{
			LLK_ToolTip(Lang_Trans("stash_update"), 0,,, "stashprices", "lime")
			success := Stash_PriceFetch(v_type)
			LLK_Overlay(vars.hwnd.tooltip_stashprices, "destroy")
		}
		If success || IsNumber(vars.stash[v_type].timestamp) && (LLK_TimeElapsed(vars.stash[v_type].timestamp) <= minutes)
		{
			vars.economy[v_type] := V1Map("timestamp", A_NowUTC), ini := IniBatchRead("data\global\[stash-ninja] prices" vars.poe_version ".ini", v_type)
			For key, val in ini[v_type]
				If !V1InStr(key, "_trend")
					vars.economy[v_type][key] := V1Split(val, ",", " ")[(vars.poe_version ? 2 : 1)]
			If (v_type = "currency")
			{
				If vars.poe_version
					vars.economy.currency.exalted := 1
				Else vars.economy.currency.chaos := 1

				ErrorLevel := EUI_Status(IniWrite, (settings.exchange.chaos_div := V1Round(V1Split(ini.currency.divine, ",", " ").1)), "ini" vars.poe_version "\vaal street.ini", "settings", "chaos-div ratio")
				ErrorLevel := EUI_Status(IniWrite, (settings.exchange.exalt_div := V1Round(V1Split(ini.currency.divine, ",", " ").2)), "ini" vars.poe_version "\vaal street.ini", "settings", "exalt-div ratio")
			}
			If !IsObject(vars.economy.names)
				vars.economy.names := V1Map()
			ini := IniBatchRead("data\global\[stash-ninja] prices" vars.poe_version ".ini", v_type " names")
			For key, val in ini[v_type " names"]
				vars.economy.names[key] := val
		}
		Else If !success
			vars.economy[v_type] := V1Map("timestamp", V1Array(A_NowUTC, "failed"))
	}
}

Init_addons()
{
	global vars, settings, json
	static loaded := "", version := ""

	ErrorLevel := v_file := info := ""
	If !IsObject(vars.addons)
		vars.addons := V1Map("enabled", 0, "list", V1Map()), loaded := LLK_FileRead("add-ons\loader" vars.poe_version), version := (vars.poe_version ? 2 : 1)
	If FileExist("add-ons\delete")
	{
		Loop Read "add-ons\delete"
			ErrorLevel := EUI_Status(DirDelete, "add-ons\" Trim(A_LoopReadLine, " `n`r`t"), 1)
		ErrorLevel := EUI_Status(FileDelete, "add-ons\delete")
	}

	Loop Files "add-ons\*", "D"
		If vars.addons.list.HasKey(A_LoopFileName)
			Continue
		Else If FileExist(A_LoopFilePath "\*.ahk") && V1InStr((v_file := LLK_FileRead(A_LoopFilePath "\info.json", 1)), "`"poe" version "`"")
		{
			Try info := json.Load(v_file)
			Catch
				Continue
			vars.addons.list[A_LoopFileName] := V1Map("info", info.Clone(), "enabled", (V1InStr(loaded, "\" A_LoopFileName "\") ? 1 : 0)), vars.addons.enabled += (V1InStr(loaded, "\" A_LoopFileName "\") ? 1 : 0)
		}
}

Init_client()
{
	global vars, settings

	ErrorLevel := ini := poe_config_file := check := poe_config_check := game_config := minmax := x := ""
	y := w := h := xScreenOffset_monitor := yScreenOffSet_monitor := width_native := height_native := font_height := ""
	font_width := x_client := y_client := hTaskbar := ""
	If !FileExist("ini\config.ini") ;ini\config.ini is required regardless of which PoE-version is being played
		ErrorLevel := EUI_Status(IniWrite, "", "ini\config.ini", "settings")

	If !FileExist("ini" vars.poe_version "\config.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\config.ini", "settings")

	If !WinExist("ahk_exe GeForceNOW.exe") ;if client is not a streaming client
	{
		LLK_Log("game-client is local client")
		;load client-config location and double-check
		ini := IniBatchRead("ini" vars.poe_version "\config.ini")

		If vars.system.config_prelim && FileExist(vars.system.config_prelim . (vars.poe_version ? "poe2_" : "") "production_Config.ini")
			poe_config_file := vars.system.config_prelim . (vars.poe_version ? "poe2_" : "") "production_Config.ini"
		Else poe_config_file := !Blank(check := ini.settings["poe config-file"]) ? check : A_MyDocuments "\My Games\Path of Exile" (vars.poe_version ? " 2\poe2_" : "\") "production_Config.ini"

		If !FileExist(poe_config_file)
		{
			poe_config_file := FileSelect(3, A_MyDocuments "\My Games\\production_Config.ini", "Please locate the '" (vars.poe_version ? "poe2_" : "") "production_Config.ini' file which is stored in the same folder as loot-filters", "config files (*.ini)"), ErrorLevel := (poe_config_file = "")
			If (ErrorLevel = 1) || !V1InStr(poe_config_file, "production_Config")
			{
				Reload()
				ExitApp()
			}
			poe_config_check := EUI_Value(EUI_ReadFile, poe_config_file)
			If !V1InStr(poe_config_check, "[Display]")
			{
				Reload()
				ExitApp()
			}
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" poe_config_file "`"", "ini" vars.poe_version "\config.ini", "Settings", "PoE config-file")
		vars.system.config := poe_config_file, vars.system.config_folder := V1SubStr(poe_config_file, 1, V1InStr(poe_config_file, "\",, 0) - 1), vars.client.stream := 0
		LLK_Log("found game's config-file")

		;check the contents of the client-config
		game_config := IniBatchRead(poe_config_file,, "blank")
		If !game_config.Count()
			LLK_Error("Cannot read the PoE config-file. Please restart the game-client and then the script. If you get this error repeatedly, please report the issue.`n`nError-message (for reporting): PoE-config returns empty")

		;check if the client is currently running in exclusive-fullscreen mode
		If !game_config.display.fullscreen
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "Settings", "PoE config-file")
			LLK_Error("Cannot read the PoE config-file.`n`nThe script will restart and reset the first-time setup. If you still get this error repeatedly, please report the issue.`n`nError-message (for reporting): Cannot read state of exclusive fullscreen", 1)
		}
		Else If (game_config.display.fullscreen = "true")
			LLK_Error("The game-client is set to exclusive fullscreen.`nPlease set it to windowed fullscreen.")

		;check if the client is currently running in fullscreen or windowed mode
		vars.client.fullscreen := game_config.display.borderless_windowed_fullscreen
		If (vars.client.fullscreen = "")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "Settings", "PoE config-file")
			LLK_Error("Cannot read the PoE config-file.`n`nThe script will restart and reset the first-time setup. If you still get this error repeatedly, please report the issue.`n`nError-message (for reporting): Cannot read state of borderless fullscreen", 1)
		}
		LLK_Log("recognized current window settings")

		;check if client's window settings have changed since the previous session
		If ini.settings.fullscreen && (ini.settings.fullscreen != vars.client.fullscreen)
		{
			ErrorLevel := EUI_Status(IniWrite, vars.client.fullscreen, "ini" vars.poe_version "\config.ini", "Settings", "fullscreen")
			ErrorLevel := EUI_Status(IniWrite, 0, "ini" vars.poe_version "\config.ini", "Settings", "remove window-borders")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "Settings", "custom-resolution")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "Settings", "custom-width")
			ini.settings["custom-width"] := ini.settings["custom-resolution"] := "", ini.settings["remove window-borders"] := 0
		}
		Else ErrorLevel := EUI_Status(IniWrite, vars.client.fullscreen, "ini" vars.poe_version "\config.ini", "Settings", "fullscreen")

		If !game_config.language.language || (game_config.language.language = "en")
			settings.general.lang_client0 := (!game_config.language.language && V1InStr(vars.log.file_location, "kakao") ? "ko-kr" : "english")
		Else settings.general.lang_client0 := game_config.language.language
	}
	Else vars.client.stream := 1, vars.client.fullscreen := "true"

	monitor_override := V1Split(LLK_IniRead("ini\config.ini", "settings", "monitor override"), ",", " ")
	If (monitor_override.Count() != 2)
		monitor_override := ""
	Else
		For index, val in monitor_override
			If !IsNumber(val)
				monitor_override := ""

	If !monitor_override
	{
		;restore game-client to locate the active monitor
		minmax := EUI_Value(WinGetMinMax, "ahk_group poe_window")
		If (minmax = -1)
		{
			EUI_Status(WinRestore, "ahk_group poe_window")
			Sleep(2000)
		}
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_group poe_window")
	}
	Else x := monitor_override.1, y := monitor_override.2, w := 1280, h := 720

	LLKGui.New("Screen_Test", "-DPIScale +LastFound +AlwaysOnTop +ToolWindow -Caption")
	EUI_Status(WinSetTransparent, 0)
	LLKGui.Show("Screen_Test", "NA x" x + w//2 " y" y + h//2 " Maximize")
	EUI_Position(WinGetPos, &xScreenOffset_monitor, &yScreenOffSet_monitor, &width_native, &height_native)
	LLKGui.Destroy("Screen_Test")
	vars.monitor := V1Map("x", xScreenOffset_monitor, "y", yScreenOffSet_monitor, "w", width_native, "h", height_native, "xc", xScreenOffset_monitor + width_native / 2, "yc", yScreenOffSet_monitor + height_native / 2)
	LLK_Log("measured monitor resolution and position: " width_native "x" height_native ", " xScreenOffset_monitor ", " yScreenOffSet_monitor)

	Init_Lang()
	settings.general.fSize := !Blank(check := ini.settings["font-size"]) ? check : LLK_FontDefault()
	If (settings.general.fSize < 6)
		settings.general.fSize := 6
	LLK_FontDimensions(settings.general.fSize, &font_height, &font_width), settings.general.fHeight := font_height, settings.general.fWidth := font_width, settings.general.radius := Ceil((font_height - 2)/3)
	LLK_FontDimensions((settings.general.fSize2 := settings.general.fSize - 4), &font_height, &font_width), settings.general.fHeight2 := font_height, settings.general.fWidth2 := font_width, settings.general.radius2 := Ceil((font_height - 2)/3)

	If monitor_override
		While (x_client "," y_client != vars.monitor.x "," vars.monitor.y)
		{
			EUI_Position(WinGetPos, &x_client, &y_client, , , "ahk_group poe_window")
			Sleep(500)
		}

	If !vars.client.stream
	{
		vars.client.docked := !Blank(check := ini.settings["window-position"]) ? check : 2, vars.client.docked2 := !Blank(check := ini.settings["window-position vertical"]) ? check : 1
		For index, val in V1Array("", "2")
			If !IsNumber(vars.client["docked" val])
				For index2, val2 in (!val ? V1Array("left", "center", "right") : V1Array("top", "center", "bottom", "taskbar"))
					If (vars.client["docked" val] = val2)
						vars.client["docked" val] := index2
		If !IsNumber(vars.client.docked)
			vars.client.docked := 2
		If !IsNumber(vars.client.docked2)
			vars.client.docked2 := 1
		vars.client.borderless := (vars.client.fullscreen = "true") ? 1 : !Blank(check := ini.settings["remove window-borders"]) ? check : 0
		vars.client.customres := V1Array(ini.settings["custom-width"], ini.settings["custom-resolution"])
	}

	If IsNumber(vars.client.customres.1) && IsNumber(vars.client.customres.2)
	{
		If (vars.client.customres.1 > vars.monitor.w) || (vars.client.customres.2 > vars.monitor.h) ;check resolution in case of manual .ini edit
		{
			Gui_MsgBox("invalid custom res",, V1Array("Incorrect settings for forced resolution detected.", "The tool will reset the settings and restart."))
			ErrorLevel := EUI_Status(IniWrite, vars.monitor.h, "ini" vars.poe_version "\config.ini", "Settings", "custom-resolution")
			ErrorLevel := EUI_Status(IniWrite, vars.monitor.w, "ini" vars.poe_version "\config.ini", "Settings", "custom-width")
			Reload()
			ExitApp()
		}

		If (vars.client.fullscreen = "true")
			EUI_Status(WinMove, vars.monitor.x, vars.monitor.y, vars.client.customres.1, vars.client.customres.2, "ahk_group poe_window")
		Else
		{
			EUI_Status(WinSetStyle, (vars.client.borderless ? "-" : "+") "0x40000", "ahk_group poe_window") ;add resize-borders
			EUI_Status(WinSetStyle, (vars.client.borderless ? "-" : "+") "0xC00000", "ahk_group poe_window") ;add caption
			If !vars.client.borderless
				EUI_Status(WinMove, , , vars.client.customres.1 + 2* vars.system.xborder, vars.client.customres.2 + vars.system.caption + 2* vars.system.yborder, "ahk_group poe_window")
			Else EUI_Status(WinMove, , , vars.client.customres.1, vars.client.customres.2, "ahk_group poe_window")
		}
		LLK_Log("applied custom resolution")
	}

	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_group poe_window")
	If (vars.client.docked2 = 4)
	{
		EUI_Position(WinGetPos, , , , &hTaskbar, "ahk_class Shell_TrayWnd")
		If !IsNumber(hTaskbar) || (h + hTaskbar > vars.monitor.h)
			vars.client.docked2 := 1
	}
	vars.client.x_offset := (vars.client.fullscreen = "false" && !vars.client.borderless) ? vars.system.xborder : 0
	xTarget := (vars.client.docked = 1) ? vars.monitor.x - vars.client.x_offset : (vars.client.docked = 2) ? vars.monitor.x + (vars.monitor.w - w) / 2 : vars.monitor.x + vars.monitor.w - (w - vars.client.x_offset)
	yTarget := (vars.client.docked2 = 1) ? vars.monitor.y : (vars.client.docked2 = 2) ? vars.monitor.y + (vars.monitor.h - h)/2 : vars.monitor.y + vars.monitor.h - (h - (vars.client.borderless ? 0 : vars.system.yBorder))

	If !vars.client.stream && ((vars.client.fullscreen = "false") || (w < vars.monitor.w) || (h < vars.monitor.h))
	{
		EUI_Status(WinMove, xTarget, yTarget - (vars.client.docked2 = 4 ? hTaskbar : 0), , , "ahk_group poe_window")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_group poe_window")
		LLK_Log("repositioned game-client")
	}
	vars.client.x := vars.client.x0 := x, vars.client.y := vars.client.y0 := y
	vars.client.w := vars.client.w0 := w, vars.client.h := vars.client.h0 := h

	;apply overlay offsets if client is running in bordered windowed mode
	If (vars.client.fullscreen = "false") && !vars.client.borderless
	{
		vars.client.w0 := vars.client.w -= 2* vars.system.xborder
		vars.client.h0 := vars.client.h := vars.client.h - vars.system.caption - 2* vars.system.yborder
		vars.client.x0 := vars.client.x += vars.system.xborder
		vars.client.y0 := vars.client.y += vars.system.caption + vars.system.yborder
		LLK_Log("applied offsets for windowed mode")
	}
	vars.client.xc := vars.client.x - vars.monitor.x + vars.client.w/2, vars.client.yc := vars.client.y - vars.monitor.y + vars.client.h/2 ;client's horizontal and vertical centers (RELATIVE TO monitor.x and monitor.y)
	settings.general.FillerAvailable := (vars.client.fullscreen = "false" && vars.client.borderless || vars.client.fullscreen = "true" && vars.client.h < vars.monitor.h) ? 1 : 0

	v_iniread := EUI_Value(EUI_ReadIni, "data\Resolutions.ini")
	Loop Parse v_iniread, "`n"
	{
		If (A_Index = 1)
			vars.general.supported_resolutions := V1Map(), vars.general.available_resolutions := ""
		vars.general.supported_resolutions[V1StrReplace(A_LoopField, "p")] := 1
		If (V1StrReplace(A_Loopfield, "p") <= vars.monitor.h && (vars.client.fullscreen = "true" || vars.client.borderless)) || (V1StrReplace(A_LoopField, "p") < vars.monitor.h && (vars.client.fullscreen = "false") && !vars.client.borderless)
			vars.general.available_resolutions := !vars.general.available_resolutions ? V1StrReplace(A_Loopfield, "p") : V1StrReplace(A_Loopfield, "p") "|" vars.general.available_resolutions
	}
	vars.general.available_resolutions .= "|"

	If (!IsNumber(vars.client.customres.1) || !IsNumber(vars.client.customres.2)) && vars.general.supported_resolutions.HasKey(vars.client.h)
	{
		ErrorLevel := EUI_Status(IniWrite, vars.client.w, "ini" vars.poe_version "\config.ini", "settings", "custom-width")
		ErrorLevel := EUI_Status(IniWrite, vars.client.h, "ini" vars.poe_version "\config.ini", "settings", "custom-resolution")
	}

	If vars.general.supported_resolutions.HasKey(vars.client.h)
	{
		Loop Parse "GUI, Betrayal, Mapping Tracker", "`,", A_Space
			If !FileExist("img\Recognition (" vars.client.h "p)\" A_LoopField "\")
				ErrorLevel := EUI_Status(DirCreate, "img\Recognition (" vars.client.h "p)\" A_LoopField "\")
		If !FileExist("img\Recognition (" vars.client.h "p)\")
			LLK_FilePermissionError("create", A_ScriptDir "\img\Recognition (" vars.client.h "p)")
	}
}

Init_geforce()
{
	global vars, settings

	ErrorLevel := ""
	If !FileExist("ini" vars.poe_version "\geforce now.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\geforce now.ini", "settings")
	vars.pixelsearch.variation := LLK_IniRead("ini" vars.poe_version "\geforce now.ini", "Settings", "pixel-check variation", 10)
	vars.imagesearch.variation := LLK_IniRead("ini" vars.poe_version "\geforce now.ini", "Settings", "image-check variation", 25)
}

Init_general()
{
	global vars, settings, json

	ini2 := ErrorLevel := backup := ini_check := check := height := width := ""
	ini := IniBatchRead("ini" vars.poe_version "\config.ini"), target := V1StrReplace(vars.poe_version, " ")
	If vars.poe_version
		ini2 := IniBatchRead("ini\config.ini")
	ini_version := (Blank((target ? ini2 : ini).versions.ini) ? 0 : (target ? ini2 : ini).versions.ini)

	If (ini_version < 15303)
	{
		ErrorLevel := EUI_Status(FileDelete, "img\Recognition (" vars.client.h "p)\GUI\betrayal.bmp")
		If ini.features["enable betrayal-info"]
			Gui_MsgBox("betrayal update",, "The betrayal image-check was changed in v1.53.3 and needs to be recalibrated.")
	}
	If (ini_version < 15304)
		ErrorLevel := EUI_Status(FileDelete, "data\global\[stash-ninja] prices.ini")

	If (ini_version < 15703)
	{
		For index, poe_version in V1Array("", " 2")
		{
			If FileExist("ini" poe_version "\leveling tracker.ini")
			{
				backup := EUI_Value(EUI_ReadIni, "ini" poe_version "\leveling tracker.ini", "Settings")
				ErrorLevel := EUI_Status(FileDelete, "ini" poe_version "\leveling tracker.ini")
				ErrorLevel := EUI_Status(IniWrite, backup, "ini" poe_version "\leveling tracker.ini", "Settings")
				ErrorLevel := EUI_Status(IniWrite, "", "ini" poe_version "\leveling tracker.ini", "Settings", "profile")
			}

			For index, val in V1Array("", 2, 3)
				ErrorLevel := EUI_Status(FileDelete, "ini" poe_version "\leveling guide" val ".ini")
		}
	}

	If (ini_version < 15707)
	{
		For index, poe_version in V1Array("", " 2")
		{
			ini_check := IniBatchRead("ini" poe_version "\item-checker.ini")
			If ini_check.settings.Count() || ini_check.UI.Count()
			{
				If (poe_version = vars.poe_version)
					ini.features["enable item-info"] := 1
				ErrorLevel := EUI_Status(IniWrite, 1, "ini" poe_version "\config.ini", "Features", "enable item-info")
			}
		}

		If FileExist("data\global\[leveltracker] tree 2 0_2.json")
			ErrorLevel := EUI_Status(FileDelete, "data\global\[leveltracker] tree 2 0_2.json")
	}

	If (ini_version < 15708)
	{
		For index, poe_version in V1Array("", " 2")
			If FileExist("ini" poe_version "\leveling tracker.ini")
				ErrorLevel := EUI_Status(IniWrite, 1, "ini" poe_version "\leveling tracker.ini", "settings", "zone-layouts size")
	}

	If (ini_version < 15805)
	{
		Loop Files "img\GUI\act-decoder\zones\*.png"
			If !V1RegExMatch(A_LoopFileName, "i)(_y|y_)")
				ErrorLevel := EUI_Status(FileDelete, A_LoopFileFullPath)
	}

	If (ini_version < 16402)
	{
		If FileExist("ini\lootfilter.ini")
			ErrorLevel := EUI_Status(IniDelete, "ini\lootfilter.ini", "settings", "active filter")
		If FileExist("ini 2\lootfilter.ini")
			ErrorLevel := EUI_Status(IniDelete, "ini 2\lootfilter.ini", "settings", "active filter")
	}

	ErrorLevel := EUI_Status(IniWrite, 16402, "ini\config.ini", "versions", "ini")
	If !Blank(ini.features["enable ocr"])
	{
		ErrorLevel := EUI_Status(IniWrite, ini.features["enable ocr"], "ini" vars.poe_version "\config.ini", "features", "enable tldr-tooltips")
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\config.ini", "features", "enable ocr")
	}
	settings.general.character := ini.settings["active character"]
	settings.general.build := !Blank(settings.general.character) ? ini.settings["active build"] : ""
	settings.general.dev := !Blank(check := ini.settings["dev"]) ? check : 0
	settings.general.dev_env := settings.general.dev * (!Blank(check := ini.settings["dev env"]) ? check : 0)
	settings.general.warning_ultrawide := !Blank(check := ini.versions["ultrawide warning"]) ? check : 0
	settings.general.ClientFiller := (!settings.general.FillerAvailable ? 0 : (!Blank(check := ini.settings["client background filler"]) ? check : 0))
	settings.general.ClientFillerTaskbar := (!Blank(check := ini.settings["cover taskbar"]) ? check : 0)
	settings.general.ClientFillerSplit := (!settings.general.ClientFillerTaskbar ? 0 : (!Blank(check := ini.settings["split-screen mode"]) ? check : 0))
	settings.general.input_method := !Blank(check := ini.settings["input method"]) ? check : 1

	settings.general.slop := (!Blank(check := (target ? ini2 : ini).settings["rounded corners"]) ? check : 1)
	settings.general.theme := theme := (!Blank(check := (target ? ini2 : ini).settings.theme) ? check : "gray")
	settings.general.themecustom1 := custom1 := (!Blank(check := (target ? ini2 : ini).settings["custom color 1"]) ? check : "306000"), settings.general.themecustom1_default := "306000"
	settings.general.themecustom2 := custom2 := (!Blank(check := (target ? ini2 : ini).settings["custom color 2"]) ? check : "183000"), settings.general.themecustom2_default := "183000"
	settings.general.themes := themes := V1Map("blue", V1Array("1919B4", "151560"), "choc", V1Array("5A411E", "252015"), "gray", V1Array("484848", "282828"), "custom", V1Array(custom1, custom2))
	settings.general.cButtons := themes[theme].1, settings.general.cButtons2 := themes[theme].2, settings.general.cEnabled := "Lime", settings.general.cDisabled := RGB_Middle(settings.general.cButtons,, 1)
	settings.general.fill := (!Blank(check := (target ? ini2 : ini).settings["fill panels"]) ? check : 1)
	settings.general.contrast := (!Blank(check := (target ? ini2 : ini).settings["high contrast"]) ? check : 1)

	settings.general.sMenu := !Blank(check := ini.settings["menu-widget size"]) ? check : Max(settings.general.fSize, 10)
	LLK_FontDimensions(settings.general.sMenu, &height, &width), settings.general.wMenu := width
	settings.general.animations := V1Map("enable", (!Blank(check := (target ? ini2 : ini).settings.animations) ? check : 1), "trans", 55)
	settings.features.browser := !Blank(check := ini.settings["enable browser features"]) ? check : 1
	settings.features.runeshaping := !Blank(check := ini.features["enable rune-ninja"]) ? check : 0
	settings.features.sanctum := !Blank(check := ini.features["enable sanctum planner"]) ? check : 0
	settings.features.anoints := !Blank(check := ini.features["enable enchant finder"]) ? check : 0
	settings.features.addons := !Blank(check := ini.features["enable add-ons"]) ? check : 0
	settings.features.lootfilter := !Blank(check := ini.features["enable filterspoon"]) ? check : 0
	settings.features.betrayal := !vars.poe_version && !Blank(check := ini.features["enable betrayal-info"]) ? check : 0
	settings.features.cheatsheets := !Blank(check := ini.features["enable cheat-sheets"]) ? check : 0
	settings.features.iteminfo := !Blank(check := ini.features["enable item-info"]) ? check : 0
	settings.features.leveltracker := !Blank(check := ini.features["enable leveling guide"]) ? check : 0
	settings.features.actdecoder := !Blank(check := ini.features["enable act-decoder"]) ? check : 0
	settings.features.maptracker := !Blank(check := ini.features["enable map tracker"]) ? check : 0
	settings.features.mapinfo := (settings.general.lang_client != "unknown") && !Blank(check := ini.features["enable map-info panel"]) ? check : 0
	settings.features.TLDR := !vars.poe_version && !Blank(check := ini.features["enable tldr-tooltips"]) ? check : 0
	settings.features.stash := !Blank(check := ini.features["enable stash-ninja"]) ? check : 0
	settings.features.statlas := vars.poe_version && !Blank(check := ini.features["enable statlas"]) ? check : 0
	settings.features.exchange := !Blank(check := ini.features["enable vaal street"]) ? check : 0
	settings.features.async := !Blank(check := ini.features["enable async trade"]) ? check : 0
	settings.updater := V1Map("update_check", 0, "notify", (target ? ini2 : ini).settings["update notification"])

	vars.pics := V1Map("global", V1Map("close", LLK_ImageCache("img\GUI\close.png"), "help", LLK_ImageCache("img\GUI\help.png"), "home", LLK_ImageCache("img\GUI\home.png"), "reload", LLK_ImageCache("img\GUI\restart.png"), "revert", LLK_ImageCache("img\GUI\revert.png"), "revert_all", LLK_ImageCache("img\GUI\revert_all.png"), "black_trans", LLK_ImageCache("img\GUI\square_black_trans.png"), "collapse", LLK_ImageCache("img\GUI\toggle_collapse.png"), "expand", LLK_ImageCache("img\GUI\toggle_expand.png"), "checkmark", LLK_ImageCache("img\GUI\checkmark.png"), "arrow_right", LLK_ImageCache("img\GUI\arrow_right.png")) , "anoints", V1Map(), "betrayal_checks", V1Map(), "cheatsheets_checks", V1Map(), "iteminfo", V1Map(), "legion", V1Map(), "leveltracker", V1Map(), "mapinfo", V1Map(), "maptracker", V1Map(), "maptracker_checks", V1Map(), "radial", V1Map("macros", V1Map(), "menu", V1Map()), "runeshaping", V1Map(), "screen_checks", V1Map(), "search_strings", V1Map(), "settings_lootfilter", V1Map(), "settings", V1Map(), "stashninja", V1Map(), "statlas", V1Map(), "zone_layouts", V1Map())

	If FileExist("data\global\leagues" vars.poe_version ".json")
		vars.leagues := json.Load(LLK_FileRead("data\global\leagues" vars.poe_version ".json", 1))
	Else If !vars.poe_version
		vars.leagues := V1Map("sc",V1Map("ssf",V1Map("normal",V1Map("standard","Solo Self-Found"),"ruthless",V1Map("standard","SSF Ruthless")),"trade",V1Map("normal",V1Map("standard","Standard"),"ruthless",V1Map("standard","Ruthless"))),"hc",V1Map("ssf",V1Map("normal",V1Map("standard","Hardcore SSF"),"ruthless",V1Map("standard","Hardcore SSF Ruthless")),"trade",V1Map("normal",V1Map("standard","Hardcore"),"ruthless",V1Map("standard","Hardcore Ruthless"))))
	Else vars.leagues := V1Map("sc",V1Map("ssf",V1Map("standard","Solo Self-Found"),"trade",V1Map("standard","Standard")),"hc",V1Map("ssf",V1Map("standard","Hardcore SSF"),"trade",V1Map("standard","Hardcore")))

	settings.general.league0 := V1Split("sc|trade" (vars.poe_version ? "" : "|normal") "|standard", "|")
	settings.general.league := league := !Blank(check := ini.settings.league) ? V1Split(check, "|", " ", 4) : settings.general.league0.Clone()
	If !vars.poe_version && !vars.leagues[league.1][league.2][league.3][league.4] || vars.poe_version && !vars.leagues[league.1][league.2][league.3]
		settings.general.league := settings.general.league0.Clone()

	Gui_ClientFiller()
}

Init_vars()
{
	global vars, settings, CustomFont, db, Json

	alt_font := version := ""
	db := V1Map()

	settings.features := V1Map()
	settings.geforce := V1Map()

	If FileExist("add-ons\")
		Init_addons()
	vars.betrayal := V1Map()
	vars.cheatsheets := V1Map()
	vars.client := V1Map()
	vars.ddl := V1Map()
	vars.economy := V1Map()
	vars.GUI := V1Array()
	vars.omnikey := V1Map()
	vars.omnikey.poedb := V1Map("Claws", 1, "Daggers", 1, "Wands", 1, "One Hand Swords", 1, "One Hand Axes", 1, "One Hand Maces", 1, "Sceptres", 1, "Spears", 1, "Flails", 1 , "Bows", 1, "Staves", 1, "Two Hand Swords", 1, "Two Hand Axes", 1, "Two Hand Maces", 1, "Quarterstaves", 1, "Crossbows", 1, "Traps", 1, "Talismans", 1 , "Amulets", 1, "Rings", 1, "Belts", 1, "Gloves", 2, "Boots", 2, "Body Armours", 2, "Helmets", 2 , "Quivers", 1, "Foci", 1, "Shields", 2, "Bucklers", 1, "Jewels", 1, "Life Flasks", 1, "Mana Flasks", 1, "Charms", 1)

	vars.lang := V1Map(), vars.lang2 := V1Map()
	vars.log := V1Map() ;store data related to the game's log here
	vars.mapinfo := V1Map()
	vars.hwnd := V1Map("help_tooltips", V1Map()), vars.radial := V1Map("last", 0, "order", V1Array(4, 6, 2, 8, 1, 3, 7, 9))
	vars.help := Json.Load(LLK_FileRead("data\english\help tooltips.json",, "65001"))
	vars.pixels := V1Map()
	vars.recombination := V1Map("classes", V1Array("shield", "sword", "quiver", "bow", "claw", "dagger", "mace", "ring", "amulet", "helmet", "glove", "boot", "belt", "wand", "staves", "axe", "sceptre", "body"))
	vars.snip := V1Map()
	Loop Files "data\alt_font*"
		alt_font := A_LoopFileName
	vars.system := V1Map("timeout", 1, "font1", CustomFont("data\" (!Blank(alt_font) ? alt_font : "Fontin-SmallCaps.ttf")), "click", 1)
	vars.tooltip := V1Map()
	vars.general := V1Map("inactive", 0, "startup", A_TickCount, "updatetick", 0)
	If !IsObject(vars.updater)
	{
		version := Json.Load(LLK_FileRead("data\versions.json")), version := version._release.1 . (version.hotfix ? "." (version.hotfix < 10 ? "0" : "") version.hotfix : "")
		vars.updater := V1Map("version", V1Array(version, UpdateParseVersion(version)))
	}

	LLK_Log("initialized global objects")
}

LLK_FileCheck() ;delete old files (or ones that have been moved elsewhere)
{
	ErrorLevel := ""
	For index, val in V1Array("Atlas.ini", "Betrayal.json", "essences.json", "help tooltips.json", "lang_english.txt", "Map mods.ini", "Betrayal.ini", "timeless jewels\", "item info\", "leveling tracker\" , "english\eldritch altars.json", "english\[leveltracker] default guide 2.txt", "english\[leveltracker] quests.json", "english\[leveltracker] gem regex 2.json", "global\[leveltracker] gem regex.json")
		If FileExist("data\" val)
		{
			ErrorLevel := EUI_Status(FileDelete, "data\" val)
			ErrorLevel := EUI_Status(DirDelete, "data\" val, 1)
		}

	If FileExist("lailloken ui.ahk")
		ErrorLevel := EUI_Status(FileDelete, "lailloken ui.ahk")

	If FileExist("img\GUI\leveling tracker\zones\") || FileExist("img\GUI\leveling tracker\zones 2\")
	{
		ErrorLevel := EUI_Status(DirDelete, "img\GUI\leveling tracker\zones\", 1)
		ErrorLevel := EUI_Status(DirDelete, "img\GUI\leveling tracker\zones 2\", 1)
	}

	For index, val in V1Array("6) wall", "encampment_entrance", "petrified_soldiers", "access_with_nearby_switch", "follow_the_single_wagon", "road_opposite_the", "touching_the_road", "pillars_near_the", "same_direction_as_the", "for_the_broken", "between_2_pillars_nearby", "side_of_road_opposite_the", "single_wagon_at_the_fork", "up_to_the_broken", "single_flower-pot_at_the_fork", "corridor_with_hanged_karui", "dead_guards", "torch_on_the_road", "circle_of_pillars", "bend_on_the_right")
		If FileExist("img\GUI\leveling tracker\hints\" val ".jpg")
			ErrorLevel := EUI_Status(FileDelete, "img\GUI\leveling tracker\hints\" val ".jpg")

	For index, val in V1Array("the_wall_with_notes", "a_large_spiral", "form_a_triangle", "but_you_have_to_loop_around", "altar-locked_room_with_stairs", "the_plaza_and_the", "follow_the_road_straight", "diamond-shaped", "follow_road_straight", "the_wall_with_paper_talismans", "locked_room_with_stairs", "the_plaza_and", "check_the_surroundings", "follow_this_edge", "check_surroundings", "crescent-shaped", "diamond-shape", "paper_talismans", "pillar_structures", "the_wall_with_paper_talismans - Copy", "tower_structures", "swirls_that_point_to_missing_ones", "road_leads_straight", "use_world-map_for_guidance")
		If FileExist("img\GUI\leveling tracker\hints 2\" val ".jpg")
			ErrorLevel := EUI_Status(FileDelete, "img\GUI\leveling tracker\hints 2\" val ".jpg")

	For index, val in V1Array("megalith bosses", "morwyn")
		If FileExist("img\GUI\statlas\" val ".jpg")
			ErrorLevel := EUI_Status(FileDelete, "img\GUI\statlas\" val ".jpg")

	For index, val in V1Array("necropolis.ahk", "ocr.ahk")
		If FileExist("modules\" val)
			ErrorLevel := EUI_Status(FileDelete, "modules\" val)

	If FileExist("data\global\default guide 2.txt")
		ErrorLevel := EUI_Status(FileDelete, "data\global\default guide 2.txt")
	If FileExist("img\GUI\screen-checks\necro_lantern.jpg")
		ErrorLevel := EUI_Status(FileDelete, "img\GUI\screen-checks\necro_lantern.jpg")
	If FileExist("data\english\necropolis.json")
		ErrorLevel := EUI_Status(FileDelete, "data\english\necropolis.json")
	If FileExist("ini\altars.ini")
		ErrorLevel := EUI_Status(FileMove, "ini\altars.ini", "ini\ocr - altars.ini", 1)
	Loop Files "ini" vars.poe_version "\ocr*.ini"
		ErrorLevel := EUI_Status(FileMove, "ini" vars.poe_version "\" A_LoopFileName, "ini" vars.poe_version "\" V1StrReplace(A_LoopFileName, "ocr", "TLDR"), 1)

	If !FileExist("data\") || !FileExist("data\global\") || !FileExist("data\english\") || !FileExist("data\english\UI.txt") || !FileExist("data\english\client.txt")
		Return 0
	Else Return 1
}

EUI_Tick()
{
	global vars, settings
	static news_tick := 0, tick := 0, timer_flash := "", client_tick := 0

	ErrorLevel := ""
	If !WinExist("ahk_group poe_window")
	{
		vars.client.closed := 1, vars.hwnd.poe_client := ""
		If !vars.log.file_wait && vars.log.latest_location
			vars.log.file_wait := 1, vars.log.file.Close()
		If settings.general.kill.1 && (A_TickCount >= vars.general.runcheck + settings.general.kill.2 * 60000)
			ExitApp()
	}
	Else
	{
		vars.general.runcheck := A_TickCount, tick := !tick
		If !vars.hwnd.poe_client
			If (client_tick = 5)
			{
				If Gui_MsgBox("switch client", "exile ui: " Lang_Trans("msg_clientswitch"), V1Array(Lang_Trans("msg_clientswitch", 2), Lang_Trans("msg_clientswitch", 3)),, V1Array("yes", "no"), "Center")
					LLK_Restart()
				Else
				{
					client_tick := 0
					Return
				}
			}
			Else If (vars.poe_version != CheckClient())
			{
				client_tick += 1
				Return
			}
			Else vars.hwnd.poe_client := WinExist("ahk_class POEWindowClass"), client_tick := 0

		If vars.client.closed
		{
			ErrorLevel := !WinWaitActive("ahk_group poe_window")
			Sleep(5000)
			Init_client(), Init_screenchecks()
			If vars.log.latest_location
				vars.log.file := FileOpen(vars.log.latest_location, "a", "UTF-8"), vars.log.file_wait := 0
		}
		vars.client.closed := 0

		If vars.general.MultiThreading && !WinExist(vars.general.bThread)
			LLK_Error("Secondary thread has crashed, the tool needs to be restarted`n`nIf this is a recurring issue, disable multi-threading in the <general> settings", 1)

		If (vars.news.unread || vars.update.1 || vars.actdecoder.updater.available) && (WinExist("ahk_id " vars.hwnd.radial.main) || WinExist("ahk_id " vars.hwnd.settings.main) || vars.actdecoder.tab && WinExist("ahk_id " vars.hwnd.actdecoder.main))
		{
			news_tick += 1
			If (Blank(vars.radial.click_select) || vars.radial.click_select = "settings") && WinExist("ahk_id " vars.hwnd.radial.main)
				LLKGui.Control("+c" (Mod(news_tick, 2) ? "Black" : (vars.update.1 < 0 ? "Red" : "Lime")), vars.hwnd.radial.settings)
			If WinExist("ahk_id " vars.hwnd.settings.main)
			{
				If vars.update.1 || vars.news.unread
					LLKGui.Control((Mod(news_tick, 2) ? "+" : "-") "Hidden", vars.hwnd.settings.background_updater)
				If vars.hwnd.settings.news_latest && vars.news.unread
				{
					LLKGui.Control("+c" (Mod(news_tick, 2) ? "Lime" : "White"), vars.hwnd.settings.news_latest)
					LLKGui.Control("movedraw", vars.hwnd.settings.news_latest)
				}
				If vars.actdecoder.updater.available
				{
					LLKGui.Control("+c" (Mod(news_tick, 2) ? "Lime" : "White"), vars.hwnd.settings.actdecoder)
					LLKGui.Control("movedraw", vars.hwnd.settings.actdecoder)
				}
			}
			If vars.actdecoder.updater.available && vars.actdecoder.tab && WinExist("ahk_id " vars.hwnd.actdecoder.main)
				LLKGui.Control("+Background" (Mod(news_tick, 2) ? "Black" : "Lime"), vars.hwnd.actdecoder.helppanel_bar)
		}

		If settings.features.leveltracker && settings.leveltracker.timer && (settings.leveltracker.timer_flash || timer_flash) && vars.hwnd.leveltracker.main && WinExist("ahk_id " vars.hwnd.leveltracker.main)
			If ((vars.leveltracker.timer.total_time + vars.leveltracker.timer.current_split) && (vars.leveltracker.timer.current_act != 11) || V1RegExMatch(vars.log.areaID, "i)^(1_1_1|g1_1)$")) && (vars.leveltracker.timer.pause != 0) && settings.leveltracker.timer_flash && (vars.log.areaID != "login")
			{
				LLKGui.Control("+c" (tick ? "Yellow" : "Gray"), vars.hwnd.leveltracker.timer_total)
				LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_total)
				LLKGui.Control("+c" (tick ? "Yellow" : "Gray"), vars.hwnd.leveltracker.timer_act)
				LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_act)
				timer_flash := 1
			}
			Else If timer_flash
			{
				LLKGui.Control("+c" (vars.leveltracker.timer.pause = 0 ? "White" : "Gray"), vars.hwnd.leveltracker.timer_total)
				LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_total)
				LLKGui.Control("+c" (vars.leveltracker.timer.pause = 0 ? "White" : "Gray"), vars.hwnd.leveltracker.timer_act)
				LLKGui.Control("movedraw", vars.hwnd.leveltracker.timer_act)
				timer_flash := 0
			}
	}

	If settings.qol.quickpob && vars.quickpob.style && !vars.quickpob.in_progress && WinActive("ahk_id " vars.quickpob.hwnd_pob)
	{
		vars.quickpob.style := ""
		EUI_Status(WinSetExStyle, "-0x80", "ahk_id " vars.quickpob.hwnd_pob)
	}
}

Loop_main()
{
	global vars, settings, json
	static tick_helptooltips := 0, ClientFiller_count := 0, priceindex_count := 0, tick_recombination := 0, stashhover := V1Map(), tick := 0

	ErrorLevel := comms_text := comms_object := fps := hover := tab := box := exception1 := ""
	exception2 := x1 := x2 := y1 := y2 := check_help := check := control := ""
	database := remove_tooltips := ""
	Critical()
	tick += 1

	MouseHover()
	If Mod(tick, 2)
		Return

	If !Mod(tick, 10) && !vars.radial.wait && vars.hwnd.radial.main && !vars.radial.click_select && WinExist("ahk_id " vars.hwnd.radial.main) && !(LLK_IsBetween(vars.general.xMouse, vars.radial.window.x1, vars.radial.window.x2) && LLK_IsBetween(vars.general.yMouse, vars.radial.window.y1, vars.radial.window.y2))
		LLK_Overlay(vars.hwnd.radial.main, "destroy"), vars.hwnd.radial.main := ""

	If vars.general.MultiThreading
	{
		ErrorLevel := EUI_WindowText(&comms_text, vars.general.bThread)
		If !(Blank(comms_text) || ErrorLevel)
		{
			comms_object := json.Load(comms_text), vars.pixels := comms_object.pixels.Clone()
			If !Mod(tick, 10) && (vars.settings.active = "clone-frames") && vars.hwnd.settings.fps && (vars.cloneframes.list.Count() > 1)
			{
				LLKGui.Control("Text", vars.hwnd.settings.fps, (fps := V1Round(comms_object["clone-speed"])))
				LLKGui.Control("+c" (fps <= settings.cloneframes.fps * 0.75 ? "Red" : fps < settings.cloneframes.fps ? "Yellow" : "lime"), vars.hwnd.settings.fps)
				LLKGui.Control("movedraw", vars.hwnd.settings.fps)
			}
		}
	}
	Else If (1 = 2) ; !Mod(tick, 4)
	{
		If vars.cloneframes.enabled && vars.cloneframes.gamescreen
			vars.pixels.gamescreen := Screenchecks_PixelSearch("gamescreen")
		Else vars.pixels.gamescreen := 0

		If settings.cloneframes.closebutton_toggle && vars.cloneframes.enabled
			vars.pixels.close_button := Screenchecks_PixelSearch("close_button")
		Else vars.pixels.close_button := 0

		If vars.cloneframes.enabled && vars.cloneframes.inventory || settings.features.iteminfo * settings.iteminfo.compare || vars.hwnd.exchange.main || vars.hwnd.sanctum_relics.main
			vars.pixels.inventory := Screenchecks_PixelSearch("inventory")
		Else vars.pixels.inventory := 0
	}

	If vars.cloneframes.editing && (vars.settings.active != "clone-frames") ;in case the user closes the settings menu without saving changes, reset clone-frames settings to previous state
	{
		vars.cloneframes.editing := ""
		Cloneframes_Thread(), Init_cloneframes()
	}

	If vars.hwnd.exchange.main && (vars.pixels.inventory != vars.exchange.inventory) && WinActive("ahk_id " vars.hwnd.poe_client)
		Exchange()

	If vars.hwnd.sanctum_relics.main && (vars.pixels.inventory != vars.sanctum.relics.inventory) && WinActive("ahk_id " vars.hwnd.poe_client)
		Sanctum_Relics()

	If vars.hwnd.recombination.main && WinActive("ahk_id " vars.hwnd.recombination.main) && (vars.general.wMouse = vars.hwnd.poe_client)
	{
		tick_recombination += 1
		If (tick_recombination >= 3)
		{
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
			tick_recombination := 0
		}
	}

	If vars.hwnd.stash_index.main && WinExist("ahk_id " vars.hwnd.stash_index.main) && !WinActive("ahk_id " vars.hwnd.stash_index.main) && !WinActive("ahk_id " vars.hwnd.stash_picker.main)
	{
		priceindex_count += 1
		If (priceindex_count >= 3)
			Stash_PriceIndex("destroy"), priceindex_count := 0
	}
	Else priceindex_count := 0

	If !vars.quickpob.in_progress && settings.general.ClientFiller
	{
		If vars.hwnd.ClientFiller && !WinExist("ahk_id " vars.hwnd.ClientFiller) && !WinActive("ahk_exe code.exe") && WinActive("ahk_group poe_window") && !WinActive("ahk_id " vars.hwnd.leveltracker_editor.main) && !WinActive("ahk_id " vars.hwnd.leveltracker_gempickups.main)
			Gui_ClientFiller("show"), ClientFiller_count := 0
		Else If (ClientFiller_count = 3)
			LLKGui.Hide("ClientFiller")
		Else If vars.hwnd.ClientFiller && WinExist("ahk_id " vars.hwnd.ClientFiller) && (!WinActive("ahk_group poe_ahk_window") || !WinExist("ahk_group poe_window")) && !WinActive("ahk_group snipping_tools")
			ClientFiller_count += 1
		Else ClientFiller_count := 0

		If vars.hwnd.poe_client && WinExist("ahk_id " vars.hwnd.poe_client) && WinActive("ahk_id " vars.hwnd.ClientFiller)
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
	}

	If vars.hwnd.anoints.main && WinActive("ahk_id " vars.hwnd.anoints.main) && (vars.general.wMouse = vars.hwnd.poe_client)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)

	If vars.hwnd.maptracker_logs.sum_tooltip && WinExist("ahk_id " vars.hwnd.maptracker_logs.sum_tooltip) && !WinActive("ahk_id " vars.hwnd.maptracker_logs.sum_tooltip)
	{
		LLKGui.Destroy("maptracker_tooltip")
		vars.hwnd.maptracker_logs.sum_tooltip := ""
	}

	If vars.hwnd.maptrackernotes_edit.main && WinExist("ahk_id " vars.hwnd.maptrackernotes_edit.main) && (WinActive("ahk_id " vars.hwnd.maptracker_logs.main) || WinActive("ahk_id " vars.hwnd.maptracker_dates.main))
		LLK_Overlay(vars.hwnd.maptrackernotes_edit.main, "destroy"), vars.hwnd.maptrackernotes_edit.main := ""

	If vars.hwnd.searchstrings_context && WinExist("ahk_id " vars.hwnd.searchstrings_context) && !WinActive("ahk_group poe_window") && !WinActive("ahk_id " vars.hwnd.searchstrings_context)
	{
		LLKGui.Destroy("searchstrings_context")
		vars.hwnd.Delete("searchstrings_context")
	}
	If vars.hwnd.omni_context.main && WinExist("ahk_id " vars.hwnd.omni_context.main) && !WinActive("ahk_group poe_window") && !WinActive("ahk_id " vars.hwnd.omni_context.main)
	{
		LLKGui.Destroy("omni_context")
		vars.hwnd.Delete("omni_context")
	}

	If vars.hwnd.leveltracker_gempickups.main && WinExist("ahk_id " vars.hwnd.leveltracker_gempickups.main)
	{
		hover := LLK_HasVal(vars.hwnd.leveltracker_gempickups, vars.general.cMouse)
		If vars.leveltracker_gempickups.hover && !V1RegExMatch(hover, "i)_panel|_bar")
		{
			For index, val in vars.leveltracker.skillsets
				LLKGui.Control("+Background" vars.settings.cButtons2, vars.hwnd.leveltracker_gempickups["skillset_" index "_bar"])
			vars.leveltracker_gempickups.hover := ""
		}
		Else If vars.general.cMouse && V1RegExMatch(hover, "i)_panel|_bar") && (hover != vars.leveltracker_gempickups.hover)
		{
			For index, val in vars.leveltracker.skillsets
				LLKGui.Control("+Background" (val[V1StrReplace(V1StrReplace(hover, "_bar"), "_panel")] ? "Yellow" : vars.settings.cButtons2), vars.hwnd.leveltracker_gempickups["skillset_" index "_bar"])
			vars.leveltracker_gempickups.hover := hover
		}
	}
	Else If vars.leveltracker_gempickups.hover
		vars.leveltracker_gempickups.hover := ""

	If !vars.quickpob.in_progress && !WinActive("ahk_group poe_ahk_window") && !(settings.general.dev && WinActive("ahk_exe code.exe"))
	{
		vars.general.inactive += 1
		If (vars.general.inactive = 3)
		{
			LLKGui.Destroy("omni_context")
			vars.hwnd.Delete("omni_context"), LLK_Overlay("hide"), LLK_Overlay(vars.hwnd.maptracker.main, "destroy")
			If !vars.general.MultiThreading
				Cloneframes_Hide()
			Else StringSend("wait=1") ;Cloneframes_Thread(0, 1)
		}
	}

	If (settings.features.iteminfo * settings.iteminfo.compare)
		Iteminfo_Overlays()

	If vars.client.stream && !vars.radial.wait && !vars.general.drag && !WinExist("LLK-UI: notepad reminder") && !WinExist("LLK-UI: alarm set") && !WinExist("ahk_id " vars.hwnd.betrayal_setup.main) && WinActive("ahk_group poe_ahk_window") && vars.general.wMouse && LLK_HasVal(vars.hwnd, vars.general.wMouse,,,, 1) && !WinActive("ahk_id " vars.general.wMouse)
		EUI_Status(WinActivate, "ahk_id " vars.general.wMouse)

	offsets := settings.stash.offsets[settings.general.input_method]
	If !vars.general.drag && (vars.general.wMouse != vars.hwnd.settings.main) && vars.hwnd.stash.main && !vars.stash.wait && !vars.stash.enter && (vars.stash.GUI || WinExist("ahk_id " vars.hwnd.stash.main)) && WinActive("ahk_group poe_ahk_window") && LLK_IsBetween(vars.general.xMouse, vars.client.x + offsets.1, vars.client.x + vars.stash.width + offsets.1) && LLK_IsBetween(vars.general.yMouse, vars.client.y + offsets.2, vars.client.y + vars.client.h + offsets.2)
	{
		tab := vars.stash.active
		If !stashhover.exact || (vars.general.xMouse "," vars.general.yMouse != stashhover.exact) && !(LLK_IsBetween(vars.general.xMouse, stashhover.x1, stashhover.x2) && LLK_IsBetween(vars.general.yMouse, stashhover.y1, stashhover.y2))
		{
			stashhover := V1Map()
			For item, val in vars.stash[tab]
			{
				If !IsObject(val)
					Continue
				box := V1InStr(item, "tab_") ? vars.stash.buttons : vars.stash[tab].box
				If !vars.poe_version
					exception1 := LLK_PatternMatch(item, "", V1Array("potent", "powerful", "prime")) ? 1 : 0, exception2 := LLK_PatternMatch(item, "", V1Array("powerful", "prime")) ? 1 : 0
				x1 := vars.client.x + val.coords.1 + offsets.1, x2 := vars.client.x + val.coords.1 + offsets.1 + (exception2 ? vars.client.h * (1/12) : box * (!vars.poe_version && V1InStr(item, "tab_") ? 4.5 : 1))
				y1 := vars.client.y + val.coords.2 + offsets.2, y2 := vars.client.y + val.coords.2 + offsets.2 + (exception1 ? vars.client.h * (1/12) : box)
				If LLK_IsBetween(vars.general.xMouse, x1, x2) && LLK_IsBetween(vars.general.yMouse, y1, y2)
				{
					stashhover := V1Map("x1", x1, "x2", x2, "y1", y1, "y2", y2)
					vars.stash.hover := item, Stash("refresh")
					Break
				}
			}
			If Blank(stashhover.x1) && vars.stash.hover
				vars.stash.hover := "", Stash("refresh")
			stashhover.exact := vars.general.xMouse "," vars.general.yMouse
		}
	}
	Else If IsObject(stashhover) && !vars.hwnd.stash.main
		stashhover := ""
	Else If WinActive("ahk_group poe_ahk_window") && vars.stash.hover && !vars.stash.enter && !LLK_IsBetween(vars.general.xMouse, vars.client.x, vars.client.x + vars.stash.width)
		vars.stash.hover := "", Stash("refresh")

	If vars.general.cMouse
		check_help := LLK_HasVal(vars.hwnd.help_tooltips, vars.general.cMouse), check := (V1SubStr(check_help, 1, V1InStr(check_help, "_") - 1)), control := V1StrReplace(V1SubStr(check_help, V1InStr(check_help, "_") + 1), "|"), database := IsObject(vars.help[check][control]) ? vars.help : vars.help2

	If !vars.radial.wait && (check_help || vars.hwnd.help_tooltips.main && WinExist("ahk_id " vars.hwnd.help_tooltips.main))
	{
		If check_help && (vars.general.active_tooltip != vars.general.cMouse) && (database[check][control].Count() || (check = "lootfilter") && (V1InStr(control, "dummy") || V1InStr(control, "tier")) || V1InStr(control, "updater changelog") || check = "lab" && !(vars.lab.mismatch || vars.lab.outdated) && V1InStr(control, "square") || check = "donation" && vars.settings.donations[control].2.Count() || check = "lootfilter" && V1InStr(control, "tooltip") || check = "leveltrackergems" && V1InStr(control, "gem ")) && !WinExist("ahk_id " vars.hwnd.screencheck_info.main)
			Gui_HelpToolTip(check_help), tick_helptooltips := 0
		Else If (tick_helptooltips = 3)
			LLK_Overlay(vars.hwnd.help_tooltips.main, "destroy"), vars.general.active_tooltip := "", vars.hwnd.help_tooltips.main := "", tick_helptooltips := 0
		Else If (vars.general.drag || !check_help || WinExist("ahk_id " vars.hwnd.screencheck_info.main)) && WinExist("ahk_id " vars.hwnd.help_tooltips.main)
			tick_helptooltips += 1
		Else tick_helptooltips := 0
	}

	If WinExist("ahk_id " vars.hwnd.legion.main)
		Legion_Hover()
	Else If !WinExist("ahk_id " vars.hwnd.legion.main) && WinExist("ahk_id " vars.hwnd.legion.tooltip)
		LLK_Overlay(vars.hwnd.legion.tooltip, "destroy"), vars.legion.tooltip := ""

	If !vars.tooltip.wait
	{
		For key, val in vars.tooltip ;timed tooltips are stored in this object and destroyed via this loop
			If val && (val <= A_TickCount)
				LLK_Overlay(key, "destroy"), remove_tooltips .= !remove_tooltips ? key : ";" key

		Loop Parse remove_tooltips, "`;" ;separate loop to delete entries from the vars.tooltip object without interfering with the for-loop above
			vars.tooltip.Delete(A_LoopField)
		remove_tooltips := ""
	}

	If !vars.general.gui_hide && (WinActive("ahk_group poe_ahk_window") || (settings.general.dev && WinActive("ahk_exe code.exe"))) && !vars.client.closed && !WinActive("ahk_id " vars.hwnd.leveltracker_screencap.main) && !WinActive("ahk_id " vars.hwnd.snip.main) && !WinActive("ahk_id " vars.hwnd.cheatsheet_menu.main) && !WinActive("ahk_id " vars.hwnd.searchstrings_menu.main) && !WinActive("ahk_id " vars.hwnd.notepad.main) && !WinActive("ahk_id " vars.hwnd.alarm.main) && !(vars.general.inactive && WinActive("ahk_id " vars.hwnd.settings.main)) && !WinActive("ahk_id " vars.hwnd.leveltracker_editor.main) && !WinActive("ahk_id " vars.hwnd.leveltracker_gempickups.main)
	{
		If vars.general.inactive
		{
			vars.general.inactive := 0
			LLK_Overlay("show")
			If vars.general.MultiThreading
				StringSend("wait=0") ;Cloneframes_Thread(0, 2)
		}
		If settings.features.leveltracker
			Leveltracker_Fade(), Leveltracker_Hover()

		If !vars.general.MultiThreading
			Cloneframes_Check()
	}

	If (tick = 10)
		tick := 0
}

MouseHover()
{
	global vars, settings

	xPos := yPos := win_hover := control_hover := ""
	MouseGetPos(&xPos, &yPos, &win_hover, &control_hover, 2)
	vars.general.xMouse := xPos, vars.general.yMouse := yPos
	vars.general.wMouse := Blank(win_hover) ? 0 : win_hover, vars.general.cMouse := Blank(control_hover) ? 0 : control_hover
}

News(mode := "")
{
	global vars, settings, json

	v_string := v_object := file_new := ""
	If !IsObject(vars.news.file)
		vars.news.file := json.Load(LLK_FileRead("data\announcements.json")), vars.news.last_read := LLK_IniRead("ini\config.ini", "versions", "announcement", 0)
	vars.news.wait := 1
	If !settings.general.dev
	{
		Try v_string := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/" (settings.general.dev_env ? "dev" : "main") "/data/announcements.json")
		Try v_object := json.Load(v_string)

		If !Blank(v_object.timestamp) && (v_object.timestamp != vars.news.file.timestamp)
		{
			vars.news.file := json.Load(LLK_StringCase(v_string))
			file_new := FileOpen("data\announcements.json", "w", "UTF-8-RAW")
			file_new.Write(v_string), file_new.Close()
		}
	}
	now := A_NowUTC, timestamp := V1StrReplace(V1StrReplace(V1StrReplace(vars.news.file.timestamp, " "), ":"), "-")
	now := EUI_Value(DateDiff, now, timestamp, "Days")

	If !vars.news.unread && (IsNumber(now) && now < 7) && vars.news.file.timestamp && (vars.news.file.timestamp != vars.news.last_read)
		vars.news.unread := 1
	vars.news.wait := 0

	If WinExist("ahk_id " vars.hwnd.settings.main) && (vars.settings.active = "updater")
		Settings_menu("updater")
}

Resolution_check()
{
	global vars, settings

	If !vars.general.supported_resolutions.HasKey(vars.client.h)
	{
		Gui_MsgBox("bad resolution", Lang_Trans("msg_badresolution", 1), V1Array(Lang_Trans("msg_badresolution", 2) " " vars.client.h "p", Lang_Trans("msg_badresolution", 3)))
		vars.general.safe_mode := 1
		Settings_menu("client")
		Sleep(2000)
		Loop
		{
			If !WinExist("ahk_id " vars.hwnd.settings.main)
			{
				Gui_MsgBox("bad resolution",, V1Array(Lang_Trans("msg_shutdown")),,, "Center")
				ExitApp()
			}
			Sleep(100)
		}
	}
}

RightClick(*)
{
	global vars, settings

	If GetKeyState("LButton", "P")
		Return
	vars.system.click := 2
	SendInput("{LButton}")
	ErrorLevel := !KeyWait("RButton")
	vars.system.click := 1
}

Startup()
{
	global vars, settings, json

	check := ErrorLevel := Parse := file_error := PID := v_string := ""
	ini := IniBatchRead("ini" vars.poe_version "\config.ini", "settings")
	settings.general := V1Map("kill", V1Array(LLK_IniRead("ini\config.ini", "settings", "kill script", 1), LLK_IniRead("ini\config.ini", "settings", "kill-timeout", 1)))
	If !settings.general.kill.1
		settings.general.kill.2 := 0
	settings.general.dev := !Blank(check := ini.settings["dev"]) ? check : 0, settings.general.capslock := !Blank(check := ini.settings["enable capslock-toggling"]) ? check : 1
	SetStoreCapsLockMode(settings.general.capslock) ;for people who have something bound to CapsLock
	If !(vars.general.Gdip := Gdip_Startup(1))
	{
		MsgBox("Gdiplus failed to start. Please ensure you have gdiplus on your system", "gdiplus error!", 48)
		ExitApp()
	}
	LLK_Log("initialized GDI+")

	;get widths/heights of window-borders to correctly offset overlays in windowed mode
	xborder := SysGet(32)
	yborder := SysGet(33)
	caption := SysGet(4)
	vars.system.xborder := xborder, vars.system.yborder := yborder, vars.system.caption := caption

	;create window-groups for easier window detection
	GroupAdd("snipping_tools", "ahk_exe ScreenClippingHost.exe")
	GroupAdd("snipping_tools", "ahk_exe ShellExperienceHost.exe")
	GroupAdd("snipping_tools", "ahk_exe SnippingTool.exe")

	GroupAdd("poe_window", "ahk_class POEWindowClass")
	GroupAdd("poe_window", "ahk_exe GeForceNOW.exe")

	GroupAdd("poe_ahk_window", "ahk_class POEWindowClass")
	GroupAdd("poe_ahk_window", "ahk_class AutoHotkeyGUI")
	GroupAdd("poe_ahk_window", "ahk_exe GeForceNOW.exe")

	If settings.general.dev
		GroupAdd("poe_ahk_window", "ahk_exe code.exe") ;treat VS Code's window as a client

	LLK_Log("set up window-groups, measured window-borders: " xborder ", " yborder ", " caption)

	If !LLK_FileCheck() ;check if important files are missing
		LLK_Error("Critical files are missing. Make sure you have installed the script correctly.")

	If !FileExist("ini\") ;ini-folder is required regardless of which PoE-version is being played
		ErrorLevel := EUI_Status(DirCreate, "ini\")

	Loop Parse "ini" vars.poe_version ", exports, img\GUI\skill-tree, cheat-sheets" vars.poe_version, "`,", A_Space
	{
		If !FileExist(A_LoopField "\") ;create folder
			ErrorLevel := EUI_Status(DirCreate, A_LoopField "\")
		If !FileExist(A_LoopField "\") && !file_error ;check if the folder was created successfully
			file_error := 1, LLK_FilePermissionError("create", A_ScriptDir "\" A_LoopField)
	}

	;get the location of the client.txt file
	poe_log_file := EUI_Value(EUI_ProcessPath, "ahk_group poe_window")
	logs_folder := V1SubStr(poe_log_file, 1, V1InStr(poe_log_file, "\",, 0))
	If FileExist(logs_folder "logs\Client.txt")
		poe_log_file := logs_folder "logs\Client.txt"
	Else poe_log_file := logs_folder "logs\Kakaoclient.txt"
	LLK_Log("game's log-file: " poe_log_file)

	If FileExist(poe_log_file)
	{
		vars.log.file_location := poe_log_file, LLK_Log("found game's log-file")
		If FileExist(logs_folder "logs\LatestClient.txt")
		{
			vars.log.latest_location := logs_folder "logs\LatestClient.txt", LLK_Log("found game's alternative log-file")
			Loop Parse LLK_FileRead(vars.log.latest_location), "`n", " `r"
				If (check := V1InStr(A_LoopField, "settings directory:"))
					parse := V1SubStr(A_LoopField, check + 19), vars.system.config_prelim := Trim(parse, " `t`n`r.")
		}
	}
	Else vars.log.file_location := 0, LLK_Log("couldn't find game's log-file")

	Init_client()

	;start secondary thread for multi-threading
	If (settings.general.multithread_off := LLK_IniRead("ini\config.ini", "settings", "disable multi-threading", 0))
		vars.general.MultiThreading := 0
	Else
	{
		ErrorLevel := EUI_Status(Run, "`"" A_AhkPath "`" `"" A_ScriptDir "\modules\_secondary thread.ahk`"", A_ScriptDir, , &PID)
		If PID
			ErrorLevel := !WinWait("ahk_pid " PID, , 1.5)
		vars.general.MultiThreading := ErrorLevel ? 0 : 1, vars.general.bThread := "LLK-UI: B-Thread"
		v_string := json.dump(V1Map("PID", DllCall("GetCurrentProcessId"), "monitor", vars.monitor.Clone(), "client", vars.client.Clone()))
		If vars.general.MultiThreading && !StringSend(v_string)
		{
			vars.general.MultiThreading := 0
			If PID
				ErrorLevel := EUI_Status(PostMessage, 0x8000, 0, 0, , vars.general.bThread)
		}
		LLK_Log("launch of secondary thread: " (vars.general.MultiThreading ? "successful" : "failed"))
	}

	vars.hwnd.poe_client := WinExist("ahk_group poe_window") ;save the client's handle
	vars.general.runcheck := A_TickCount ;save when the client was last running (for purposes of killing the script after X minutes)

	If vars.log.file_location
		Init_log(), LLK_Log("accessed required information from log-file")
}

StringReceive(wParam, v_string, *) ;based on example #4 on https://www.autohotkey.com/docs/v1/lib/OnMessage.htm
{
	global vars, settings

	StringAddress := ""
	StringAddress := NumGet(v_string, 2*A_PtrSize, "Ptr"), v_string := StrGet(StringAddress)
	If V1RegExMatch(v_string, "i)(OCR|JSON)\s")
		vars.ocr_comms.text := LLK_StringCase(v_string)
	Return true
}
