#NoTrayIcon
#SingleInstance Force
#Requires AutoHotkey v2.0.34 64-bit
#Include %A_ScriptDir%\..
#Include data\V2Objects.ahk
#Include data\V2Strings.ahk
#Include data\V2Commands.ahk
#Include data\V2Gui.ahk
#Include data\V2Runtime.ahk
SetWorkingDir(A_ScriptDir "\..")
#MaxThreads 255
#Include data\External Functions.ahk
#Include data\JSON.ahk
Persistent()
ListLines(false)

db := V1Map()
vars := V1Map("cloneframes", V1Map("intervals", V1Array(200, 100, 50, 33), "scroll", V1Map()), "general", V1Map(), "hwnd", V1Map(), "log", V1Map(), "pixels", V1Map(), "sanctum", V1Map(), "settings", V1Map(), "exchange", V1Map())
settings := V1Map("features", V1Map(), "general", V1Map(), "iteminfo", V1Map())
If !(vars.general.Gdip := Gdip_Startup(1))
	ExitApp()

DllCall("SetThreadDpiAwarenessContext", "ptr", -3, "ptr")
SetKeyDelay(100)
CoordMode("Mouse", "Screen")
CoordMode("Pixel", "Screen")
CoordMode("ToolTip", "Screen")
SendMode("Input")
SetTitleMatchMode(2)
OnMessage(0x004A, StringReceive)
OnMessage(0x8000, EUI_Exit)
OnMessage(0x8001, Cloneframes_Thread2)

hwnd_comms := LLKGui.New("comms_window", "-Caption +ToolWindow +LastFound +AlwaysOnTop ", "LLK-UI: B-Thread")
EUI_Status(WinSetTransparent, 0)
hwnd := LLKGui.Add("comms_window", "Text", "cBlack  w200 h200")
vars.hwnd.comms := hwnd
LLKGui.Show("comms_window", "NA x10000 y10000")

vars.poe_version := CheckClient()
SetTimer(EUI_Tick, 200)
Cloneframes_Thread2(1, LLK_IniRead("ini" vars.poe_version "\clone frames.ini", "settings", "performance", 2))
settings.features.iteminfo := LLK_IniRead("ini" vars.poe_version "\config.ini", "features", "enable item-info")
settings.iteminfo.compare := LLK_IniRead("ini" vars.poe_version "\item-checker.ini", "settings", "enable gear-tracking")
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

Cloneframes_Thread2(wParam, lParam, *)
{
	global vars
	static intervals := V1Array(200, 100, 50, 33)

	vars.cloneframes.wait := 1
	If (wParam + lParam = 0)
		Init_cloneframes()
	If (wParam = 1)
		SetTimer(Loop_clone, V1Round(intervals[lParam] - 10))
	vars.cloneframes.wait := 0
}

EUI_Exit(*)
{
	global vars

	Gdip_Shutdown(vars.general.Gdip)
	ExitApp()
}

EUI_Tick()
{
	global vars, settings, json
	static tick := 0, comms_last := ""

	title := ErrorLevel := check := ""
	Critical()
	tick += 1
	If LLK_StringCompare(vars.log.areaID, V1Array("Sanctum")) && WinExist("LLK-UI: Sanctum Overlay")
		vars.sanctum.active := 1
	Else vars.sanctum.active := 0

	If WinExist("LLK-UI: relic manager")
		vars.sanctum.active_relics := 1
	Else vars.sanctum.active_relics := 0

	If WinExist("LLK-UI: Settings Menu (")
	{
		title := EUI_Value(WinGetTitle, "LLK-UI: Settings Menu (")
		title := V1SubStr(title, V1InStr(title, "(") + 1), vars.settings.active := V1SubStr(title, 1, -1)
	}
	Else vars.settings.active := ""

	If WinExist("LLK-UI: vaal street")
		vars.exchange.active := 1
	Else vars.exchange.active := 0

	If (tick >= 5) && vars.PID ;in case the main thread crashes without sending the 0x8000 message
	{
		tick := 0
		ErrorLevel := ProcessExist(vars.PID)
		If !ErrorLevel
			ExitApp()
	}

	If !vars.pixelsearch.wait
		For pixel in vars.pixelsearch.list
			vars.pixels[pixel] := 0
			;If (pixel = "close_button") && settings.cloneframes.closebutton_toggle && vars.cloneframes.enabled
			;|| (pixel = "gamescreen") && vars.cloneframes.gamescreen
			;|| (pixel = "inventory") && (vars.cloneframes.inventory || settings.features.iteminfo * settings.iteminfo.compare || vars.exchange.active || vars.sanctum.active_relics)
			;	vars.pixels[pixel] := Screenchecks_PixelSearch(pixel)
			;Else vars.pixels[pixel] := 0

	If vars.pixels.Count() && ((check := json.dump(V1Map("clone-speed", V1Round(1000 / Max(1, vars.cloneframes.ms ? vars.cloneframes.ms : 1)), "pixels", vars.pixels.Clone()))) != comms_last)
	{
		LLKGui.Control("Text", vars.hwnd.comms, V1StrReplace(V1StrReplace(check, "{`"", "{`n`""), "`",`"", "`",`n`""))
		comms_last := check
	}
}

Loop_clone()
{
	global vars, settings
	static cloneframes_hidden := "", last := 0

	Critical()
	vars.cloneframes.ms := A_TickCount - last, last := A_TickCount
	If !vars.cloneframes.wait && IsObject(vars.cloneframes) && !vars.wait
		Cloneframes_Check(), cloneframes_hidden := 0
	If vars.wait && !cloneframes_hidden
		Cloneframes_Hide(), cloneframes_hidden := 1
}

StringReceive(wParam, v_string, *) ;based on example #4 on https://www.autohotkey.com/docs/v1/lib/OnMessage.htm
{
	global vars, settings, json

	StringAddress := name := ""
	StringAddress := NumGet(v_string, 2*A_PtrSize, "Ptr"), v_string := StrGet(StringAddress), editing := vars.cloneframes.editing
	If (V1SubStr(v_string, 1, 1) . V1SubStr(v_string, 0) = "{}")
	{
		For key, val in json.load(v_string)
			vars[key] := IsObject(val) ? val.Clone() : val
	}
	Else If V1InStr(v_string, "wait=")
		vars.wait := V1SubStr(v_string, V1InStr(v_string, "=") + 1)
	Else If V1InStr(v_string, "areaID=")
		vars.log.areaID := V1SubStr(v_string, V1InStr(v_string, "=") + 1)
	Else If V1InStr(v_string, "clone-edit=")
	{
		vars.cloneframes.wait := 1
		If V1RegExMatch(v_string, "\{.*\}")
		{
			For key, val in json.load(V1SubStr(v_string, V1InStr(v_string, "=") + 1))
				vars.cloneframes.list[key] := val.Clone()
		}
		Else vars.cloneframes.editing := V1SubStr(v_string, V1InStr(v_string, "=") + 1)
		vars.cloneframes.wait := 0
	}
	Else If V1InStr(v_string, "pixel-")
	{
		vars.pixelsearch.wait := 1
		name := V1SubStr(v_string, V1InStr(v_string, "-") + 1), name := V1SubStr(name, 1, V1InStr(name, "=") - 1)
		For key, val in json.Load(V1SubStr(v_string, V1InStr(v_string, "=") + 1))
			vars.pixelsearch[name][key] := val
		vars.pixelsearch.wait := 0
	}
	Else If V1InStr(v_string, "iteminfo-compare=")
		settings.iteminfo.compare := V1SubStr(v_string, V1InStr(v_string, "=") + 1)
	Else If V1InStr(v_string, "iteminfo=")
		settings.features.iteminfo := V1SubStr(v_string, V1InStr(v_string, "=") + 1)
	;ToolTip, %A_ScriptName%`nReceived the following string:`n%string%`n%A_TickCount%, 0, 0

	If V1InStr(v_string, "`"client`":")
		Init_cloneframes(), Init_screenchecks()
	Return true
}

;dummy-hotkeys #############################################################
#HotIf settings.maptracker.kills && settings.features.maptracker && (vars.maptracker.refresh_kills = 1) ;pre-defined context for hotkey command
#HotIf WinExist("ahk_id " vars.hwnd.horizons.main) ;pre-defined context for hotkey command
#HotIf vars.hwnd.leveltracker.main && WinActive("ahk_group poe_ahk_window") && WinExist("ahk_id " vars.hwnd.leveltracker.main) ;pre-defined context for hotkey command
#HotIf vars.leveltracker.skilltree_schematics.GUI && WinActive("ahk_group poe_ahk_window")
#HotIf vars.actdecoder.zones[vars.log.areaID] && WinActive("ahk_group poe_ahk_window")
#HotIf (vars.log.areaID = vars.maptracker.map.id) && settings.features.maptracker && settings.maptracker.mechanics && settings.maptracker.portal_reminder && vars.maptracker.map.content.Count() && WinActive("ahk_id " vars.hwnd.poe_client) ;pre-defined context for hotkey command
#HotIf vars.hwnd.stash.main && WinExist("ahk_id " vars.hwnd.stash.main) && V1InStr(vars.stash.hover, "tab_")
#HotIf vars.hwnd.stash.main && WinExist("ahk_id " vars.hwnd.stash.main) && IsObject(vars.stash.regex) && LLK_IsBetween(vars.general.xMouse, vars.client.x + vars.stash.regex.x, vars.client.x + vars.stash.regex.x + vars.stash.regex.w) && LLK_IsBetween(vars.general.yMouse, vars.client.y + vars.stash.regex.y, vars.client.y + vars.stash.regex.y + vars.stash.regex.h)
#HotIf vars.leveltracker.skilltree_schematics.GUI && WinExist("ahk_id " vars.hwnd.skilltree_schematics.main)
#HotIf settings.features.sanctum && vars.sanctum.active && WinExist("ahk_id " vars.hwnd.sanctum.second) && !vars.sanctum.lock ;last condition needed to make the space-key usable again after initial lock
#HotIf settings.features.sanctum && vars.sanctum.active && WinExist("ahk_id " vars.hwnd.sanctum.second)
#HotIf settings.features.sanctum && vars.sanctum.active && WinExist("ahk_id " vars.hwnd.sanctum.main) && (vars.general.wMouse = vars.hwnd.sanctum.main) && vars.general.cMouse && (check := LLK_HasVal(vars.hwnd.sanctum, vars.general.cMouse))
#HotIf vars.hwnd.stash_picker.main && vars.general.cMouse && WinExist("ahk_id " vars.hwnd.stash_picker.main) && LLK_PatternMatch(LLK_HasVal(vars.hwnd.stash_picker, vars.general.cMouse), "", V1Array("confirm_", "bulk"))
#HotIf vars.hwnd.stash.main && WinActive("ahk_id " vars.hwnd.poe_client) && WinExist("ahk_id " vars.hwnd.stash.main)
#HotIf vars.general.wMouse && (vars.general.wMouse = vars.hwnd.ClientFiller) ;prevent clicking and activating the filler GUI
#HotIf vars.TLDR.GUI ;sending inputs for screen-reading
#HotIf vars.hwnd.TLDR.main && vars.general.wMouse && (vars.general.wMouse = vars.hwnd.TLDR.main) ;hovering over the TLDR tooltip
#HotIf vars.snipping_tool.GUI && WinActive("ahk_id " vars.hwnd.snipping_tool.main)
#HotIf vars.hwnd.TLDR.main && WinExist("ahk_id " vars.hwnd.TLDR.main)
#HotIf !vars.mapinfo.toggle && (vars.system.timeout = 0) && (vars.general.wMouse = vars.hwnd.poe_client) && WinExist("ahk_id " vars.hwnd.mapinfo.main) ;clicking the client to hide the map-info tooltip
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && !Blank(LLK_HasVal(vars.hwnd.lab, vars.general.wMouse)) && vars.general.cMouse && !Blank(LLK_HasVal(vars.hwnd.lab, vars.general.cMouse)) ;hovering the lab-layout button and clicking a room
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && (LLK_HasVal(vars.hwnd.lab, vars.general.wMouse) = "button") ;hovering the lab-layout button and clicking it
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && !Blank(LLK_HasVal(vars.hwnd.lab, vars.general.wMouse)) && vars.general.cMouse && Blank(LLK_HasVal(vars.hwnd.lab, vars.general.cMouse))
#HotIf vars.hwnd.notepad.main && (vars.general.cMouse = vars.hwnd.notepad.note) && WinActive("ahk_id " vars.hwnd.notepad.main)
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && !Blank(LLK_HasVal(vars.hwnd.notepad_widgets, vars.general.wMouse)) ;hovering a notepad-widget and dragging or deleting it
#HotIf (vars.system.timeout = 0) && vars.general.cMouse && !Blank(LLK_HasVal(vars.hwnd.actdecoder, vars.general.cMouse)) ;hovering the leveling-guide layouts and dragging them
#HotIf (vars.system.timeout = 0) && (vars.general.wMouse = vars.hwnd.maptracker.main) && !Blank(LLK_HasVal(vars.hwnd.maptracker, vars.general.cMouse)) ;hovering the maptracker-panel and clicking valid elements
#HotIf (vars.system.timeout = 0) && (vars.general.wMouse = vars.hwnd.maptracker.main) ;prevent clicking the maptracker-panel (and losing focus of the game-client) if not hovering valid elements
#HotIf (vars.system.timeout = 0) && (vars.general.wMouse = vars.hwnd.leveltracker.controls) && !Blank(LLK_HasVal(vars.hwnd.leveltracker, vars.general.cMouse)) ;hovering the leveltracker-controls and clicking
#HotIf (vars.system.timeout = 0) && (vars.general.wMouse = vars.hwnd.alarm.main) && !Blank(LLK_HasVal(vars.hwnd.alarm, vars.general.cMouse)) ;hovering the alarm-timer and clicking
#HotIf (vars.system.timeout = 0) && ((vars.general.wMouse = vars.hwnd.mapinfo.main) && !Blank(LLK_HasVal(vars.hwnd.mapinfo, vars.general.cMouse)) || (vars.general.wMouse = vars.hwnd.settings.main) && V1InStr(LLK_HasVal(vars.hwnd.settings, vars.general.cMouse), "mapmod_")) ;ranking map-mods
#HotIf (vars.system.timeout = 0) && settings.maptracker.loot && (vars.general.xMouse > vars.monitor.x + vars.monitor.w/2) ;ctrl-clicking loot into stash and logging it
#HotIf !(vars.general.wMouse && !Blank(LLK_HasVal(vars.hwnd.notepad_widgets, vars.general.wMouse))) && vars.actdecoder.tab ;resizing zone-layout images
#HotIf settings.leveltracker.pobmanual && settings.leveltracker.pob && WinActive("ahk_exe Path of Building.exe") && !WinExist("ahk_id " vars.hwnd.leveltracker_screencap.main) ;opening the screen-cap menu via m-clicking in PoB
#HotIf (vars.tooltip_mouse.name = "searchstring") ;scrolling through sub-strings in search-strings
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && (vars.general.wMouse = vars.hwnd.iteminfo.main) && WinActive("ahk_group poe_ahk_window") ;applying highlighting to item-mods in the item-info tooltip
#HotIf (settings.iteminfo.trigger || settings.mapinfo.trigger) && vars.general.shift_trigger && (vars.general.wMouse = vars.hwnd.poe_client) ;shift-clicking currency onto items and triggering certain features
#HotIf (settings.iteminfo.trigger || settings.mapinfo.trigger) && !vars.general.shift_trigger && (vars.general.wMouse = vars.hwnd.poe_client) && Screenchecks_PixelSearch("inventory")
;shift-right-clicking currency to shift-click items after
#HotIf vars.hwnd.searchstrings_context && WinExist("ahk_id " vars.hwnd.searchstrings_context) && (vars.general.wMouse = vars.hwnd.poe_client) ;closing the search-strings context menu when clicking into the client
#HotIf vars.hwnd.omni_context.main && WinExist("ahk_id " vars.hwnd.omni_context.main) && (vars.general.wMouse = vars.hwnd.poe_client) ;closing the omni-key context menu when clicking into the client
#HotIf (vars.hwnd.iteminfo.main && WinExist("ahk_id " vars.hwnd.iteminfo.main) || vars.hwnd.iteminfo_markers.1 && WinExist("ahk_id " vars.hwnd.iteminfo_markers.1)) && (vars.general.wMouse = vars.hwnd.poe_client)
;closing the item-info tooltip and its markers when clicking into the client
#HotIf (vars.system.timeout = 0) && vars.general.wMouse && !Blank(LLK_HasVal(vars.hwnd.iteminfo_comparison, vars.general.wMouse)) ;long-clicking the gear-update buttons on gear-slots in the inventory to update/remove selected gear
#HotIf vars.cloneframes.editing && vars.general.cMouse && !Blank(LLK_HasVal(vars.cloneframes.scroll, vars.general.cMouse))
#HotIf (vars.general.wMouse != vars.hwnd.settings.main) && WinExist("LLK-UI: Clone-Frames Borders") ;moving clone-frame borders via clicks
#HotIf WinActive("ahk_id " vars.hwnd.snip.main) ;moving the snip-widget via arrow keys
#HotIf vars.cheatsheets.tab && vars.hwnd.cheatsheet.main && WinExist("ahk_id " vars.hwnd.cheatsheet.main) ;clearing the cheatsheet quick-access (unused atm)
#HotIf vars.general.wMouse && vars.hwnd.cheatsheet.main && (vars.general.wMouse = vars.hwnd.cheatsheet.main) && (vars.cheatsheets.active.type = "advanced") ;ranking things in advanced cheatsheets
#HotIf vars.general.wMouse && vars.hwnd.betrayal_info.main && (vars.general.wMouse = vars.hwnd.betrayal_info.main) ;ranking betrayal rewards
#HotIf (vars.cheatsheets.active.type = "image") && vars.hwnd.cheatsheet.main && !vars.cheatsheets.tab && WinExist("ahk_id " vars.hwnd.cheatsheet.main) ;image-cheatsheet hotkeys
#HotIf WinActive("ahk_id " vars.hwnd.poe_client) || WinActive("ahk_id " vars.hwnd.TLDR.main)
#HotIf WinActive("ahk_group poe_window")
#HotIf WinActive("ahk_group poe_ahk_window")
#HotIf

;dummy-functions ################################################
Hotkeys_RemoveModifiers(a := "", b := "", c := "", d := "")
{
	Return
}

Hotkeys_Convert(a := "", b := "", c := "", d := "")
{
	Return
}

Hotkeys_ESC(a := "", b := "", c := "", d := "")
{
	Return
}

Init_hotkeys(a := "", b := "", c := "", d := "")
{
	Return
}

News(mode := "")
{
	Return
}

Economy_Update(v_type := "", force := "")
{
	Return
}

Init_addons()
{
	Return
}
