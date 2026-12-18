Omnikey()
{
	global vars, settings, db

	ErrorLevel := context := essence_last := text := xMouse := yMouse := ""
	If vars.omnikey.last ;when the omni-key was last pressed ;for certain hotkeys, AHK keeps firing whatever is bound to it while holding down the key
		Return ;there is a separate function activated when releasing the omni-key that clears this variable again
	vars.omnikey.last := A_TickCount
	String_Scroll("ESC") ;close searchstring-scrolling

	If vars.client.stream
	{
		Omnikey2()
		Return
	}

	guide := vars.leveltracker.guide, A_Clipboard := ""
	If (vars.general.wMouse = vars.hwnd.poe_client) && !WinActive("ahk_id " vars.hwnd.poe_client)
	{
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
	}

	If settings.maptracker.kills_omnikey && (vars.maptracker.refresh_kills = 2) && Maptracker_Towncheck() && WinExist("ahk_id " vars.hwnd.maptracker.main) && !vars.maptracker.pause
	{
		A_Clipboard := "/kills"
		SendInput("{ENTER}")
		Sleep(50)
		SendInput("^{a}^{v}{ENTER}")
		Omni_Release()
		Return
	}

	If WinExist("ahk_id " vars.hwnd.maptrackernotes_edit.main)
	{
		Maptracker_NoteAdd(), Omni_Release()
		Return
	}

	SendInput("^{c}")
	ErrorLevel := !ClipWait(0.1)

	If A_Clipboard
	{
		If (settings.general.lang_client = "unknown")
		{
			LLK_ToolTip(Lang_Trans("omnikey_language"), 3,,,, "red"), Omni_Release()
			Return
		}

		vars.omnikey.start := A_TickCount, vars.omnikey.item := V1Map() ;store data about the clicked item here
		Omni_ItemInfo()

		If V1InStr(A_Clipboard, "note: ~b/o") && WinExist("ahk_id " vars.hwnd.async.main)
		{
			AsyncTradeReprice(vars.async.mode), Omni_Release()
			Return
		}

		Switch (context := Omni_Context())
		{
			Case "essences":
				While GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")
				{
					If (A_TickCount >= essence_last + 100)
						EssenceTooltip(vars.general.cMouse), essence_last := A_TickCount
					Sleep(1)
				}
				LLK_Overlay(vars.hwnd.essences.main, "destroy")
			Case "iteminfo":
				Iteminfo()
			Case "gemnotepad":
				text := V1StrReplace(LLK_ControlGet(vars.hwnd.notepad.note), "`n", "(n)"), text .= (Blank(text) ? "" : "(n)") vars.omnikey.item.name_copy
				While (V1SubStr(text, 1, 1) = " ") || (V1SubStr(text, 1, 3) = "(n)")
					text := (V1SubStr(text, 1, 1) = " ") ? V1SubStr(text, 2) : V1SubStr(text, 4)
				If V1InStr(LLK_IniRead("ini\qol tools.ini", "notepad", "gems"), vars.omnikey.item.name_copy)
					LLK_ToolTip(Lang_Trans("notepad_addgems", 2),,,,, "red")
				Else
				{
					ErrorLevel := EUI_Status(IniWrite, LLK_StringCase(text), "ini\qol tools.ini", "notepad", "gems")
					Notepad(), LLK_ToolTip(Lang_Trans("notepad_addgems"),,,,, "lime")
				}
			Case "gemnotes":
				MouseGetPos(&xMouse, &yMouse)
				vars.leveltracker.gemlinks.drag := 0, Leveltracker_PobGemLinks(vars.omnikey.item.name,, xMouse, yMouse + 10)
				Omni_Release()
				If !settings.leveltracker.gemlinksToggle
					LLK_Overlay(vars.hwnd.leveltracker_gemlinks.main, "destroy"), vars.hwnd.leveltracker_gemlinks.main := ""
			Case "geartracker":
				Geartracker_Add()
			Case "legion":
				Legion_Parse(), Legion_GUI()
			Case "context_menu":
				Omni_ContextMenu()
			Case "lootfilter":
				Lootfilter_Clipboard()
			Case "mapinfo":
				If Mapinfo_Parse(1, vars.poe_version)
					Mapinfo_GUI()
			Case "recombination":
				Recombination()
			Case "anoints":
				Anoints()
			Case "anoints_stock":
				Anoints("stock")
			Case "relics":
				Sanctum_Relics()
			Default:
				If V1RegExMatch(context, "i)^addon ")
					vars.addons.list[V1StrReplace(context, "addon ")].func.Omni_OnItem()
		}
	}
	Else If Blank(vars.omnikey.hotkey2) || !Blank(vars.omnikey.hotkey2) && !V1InStr(A_ThisHotkey, Hotkeys_Convert(vars.omnikey.hotkey2)) ;prevent item-only omni-key from executing non-item features
		Omnikey2()
	Omni_Release()
}

Omnikey2()
{
	global vars, settings

	cheatsheet_on := active := ErrorLevel := start := v_stash := ""
	If vars.omnikey.last2
		Return
	vars.omnikey.last2 := A_TickCount
	String_Scroll("ESC") ;close searchstring-scrolling
	If !IsObject(vars.omnikey)
		vars.omnikey := V1Map()

	guide := vars.leveltracker.guide
	If settings.features.cheatsheets && GetKeyState(settings.cheatsheets.modifier, "P")
	{
		vars.cheatsheets.pHaystack := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)
		For cheatsheet in vars.cheatsheets.list
		{
			If !vars.cheatsheets.list[cheatsheet].enable
				continue
			If Cheatsheet_Search(cheatsheet)
			{
				Cheatsheet_Activate(cheatsheet), cheatsheet_on := 1
				Break
			}
		}
		Gdip_DisposeImage(vars.cheatsheets.pHaystack)
		If cheatsheet_on
		{
			Omni_Release()
			Return
		}
	}

	Screenchecks_ImageSearch()
	If settings.features.betrayal && vars.imagesearch.betrayal.check
		Betrayal(), active := 1
	Else If !vars.poe_version && settings.features.leveltracker && vars.imagesearch.skilltree.check
	{
		If settings.leveltracker.pobmanual
			Leveltracker_Skilltree()
		Else
			If !vars.leveltracker.skilltree_schematics.GUI
				Leveltracker_PobSkilltree()
			Else Leveltracker_PobSkilltree("close")
		active := 1
	}
	Else If settings.features.sanctum && V1InStr(vars.log.areaID, "sanctum") && !V1InStr(vars.log.areaID, "fellshrine") && vars.imagesearch.sanctum.check
		vars.sanctum.lock := 0, Sanctum(), active := 1
	Else If settings.features.exchange && vars.imagesearch.exchange.check
	{
		If !vars.hwnd.exchange.main
			Exchange()
		Else Exchange("close")
		active := 1
	}
	Else If settings.features.async && (vars.imagesearch.async1.check || vars.imagesearch.async2.check)
	{
		If !vars.hwnd.async.main
			AsyncTrade(vars.imagesearch.async1.check ? "sell" : "buy")
		Else AsyncTrade("close")
		active := 1
	}
	Else If settings.features.statlas && vars.imagesearch.atlas.check
	{
		If !WinExist("OCR debug") && Statlas()
			Statlas_GUI()

		Omni_Release(), active := 1
		LLKGui.Destroy("ocr_comms")
		LLK_Overlay(vars.hwnd.statlas.main, "destroy"), vars.hwnd.statlas.main := ""
		If (settings.statlas.tier0 != settings.statlas.tier)
			ErrorLevel := EUI_Status(IniWrite, (settings.statlas.tier0 := settings.statlas.tier), "ini" vars.poe_version "\statlas.ini", "settings", "filter tier")
		If (settings.statlas.zoom0 != settings.statlas.zoom)
			ErrorLevel := EUI_Status(IniWrite, (settings.statlas.zoom0 := settings.statlas.zoom), "ini" vars.poe_version "\statlas.ini", "settings", "zoom")
	}
	Else If settings.features.runeshaping && vars.imagesearch["runeshaping" (settings.general.input_method = 2 ? "2" : "")].check
	{
		If !WinExist("OCR debug")
			Runeshape_OCR()

		If settings.runeshaping.hold_ctrl
			SendInput("{LControl down}")
		Omni_Release(), active := 1
		If settings.runeshaping.hold_ctrl
			SendInput("{LControl up}")
		LLK_Overlay(vars.hwnd.runeshaping.main, "destroy"), vars.hwnd.runeshaping := ""
		LLKGui.Destroy("ocr_comms")
	}
	Else If (V1InStr(vars.log.areaID, "_town") || LLK_StringCompare(vars.log.areaID, V1Array("hideout")) || (vars.log.areaID = "1_3_17_1") || vars.client.stream) && vars.leveltracker.toggle && (guide.gemList.Count() || guide.itemList.Count())
	{
		start := A_TickCount
		While GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")
		{
			If (A_TickCount >= start + 200)
			{
				String_ContextMenu("exile-leveling"), active := 1
				Break
			}
		}
	}
	Else If vars.addons.enabled
		For key, val in vars.addons.list
			If (active := val.func.Omni_OnBlank())
				Break

	If active
	{
		Omni_Release()
		Return
	}

	If !v_stash && vars.searchstrings.enabled
	{
		If WinExist("ahk_id " vars.hwnd.searchstrings_menu.main)
			String_MenuSave()
		vars.searchstrings.pHaystack := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)
		For v_string, val in vars.searchstrings.list
		{
			If !val.enable || V1InStr(v_string, "_")
				Continue
			If String_Search(v_string)
			{
				String_ContextMenu(v_string)
				Break
			}
		}
		Gdip_DisposeImage(vars.searchstrings.pHaystack)
	}
	Omni_Release()
}

Omni_Release()
{
	global vars, settings

	ErrorLevel := !KeyWait(vars.omnikey.hotkey)
	ErrorLevel := !KeyWait(vars.omnikey.hotkey2)
	If IsObject(vars.omnikey)
		vars.omnikey.last := "", vars.omnikey.last2 := ""
	If (vars.omnikey.hotkey = "capslock")
		SetCapsLockState(false)
	Else SendInput("{" settings.hotkeys.omnikey " UP}")

	If (settings.iteminfo.activation = "hold") && WinExist("ahk_id " vars.hwnd.iteminfo.main)
		LLK_Overlay(vars.hwnd.iteminfo.main, "destroy")
	If (settings.mapinfo.activation = "hold") && WinExist("ahk_id " vars.hwnd.mapinfo.main)
		LLK_Overlay(vars.hwnd.mapinfo.main, "destroy")
	If (settings.features.sanctum) && !vars.sanctum.lock && !vars.sanctum.scanning && WinExist("ahk_id " vars.hwnd.sanctum.main)
		Sanctum("close")
	Sleep(200) ;to prevent another omni-key trigger when releasing the key after a long-press
}

Omni_Context(mode := 0)
{
	global vars, settings

	item := check := start := ""
	If mode
		Iteminfo(2)
	clip := !mode ? vars.omnikey.clipboard : A_Clipboard, item := vars.omnikey.item

	If !vars.poe_version
		While (!settings.features.stash || GetKeyState("ALT", "P")) && (GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")) && V1InStr(item.name, "Essence of ", 1) || (item.name = "remnant of corruption")
			If (A_TickCount >= vars.omnikey.start + 200)
				Return "essences"

	If vars.hwnd.anoints.main && V1RegExMatch(vars.omnikey.item.name, "^(Potent\s){0,1}(Diluted|Liquid|Concentrated)\s.*|.*\sOil$")
		Return "anoints_stock"

	If settings.features.lootfilter && (item.name || item.itembase) && (vars.hwnd.lootfilter.main && WinExist("ahk_id " vars.hwnd.lootfilter.main) || GetKeyState(settings.lootfilter.modifier_key, "P"))
		Return "lootfilter"
	;If WinExist("ahk_id " vars.hwnd.recombination.main) && LLK_PatternMatch(item.class, "", vars.recombination.classes,,, 0)
	;	Return "recombination"
	If WinExist("ahk_id " vars.hwnd.legion.main) && (item.itembase = "Timeless Jewel")
		Return "legion"
	If WinExist("ahk_id " vars.hwnd.notepad.main) && (vars.notepad.selected_entry = "gems") && (item.rarity = Lang_Trans("items_gem"))
		Return "gemnotepad"

	While !vars.poe_version && settings.features.leveltracker && (GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")) && (item.rarity = Lang_Trans("items_gem"))
		If (A_TickCount >= vars.omnikey.start + 200)
			Return "gemnotes"

	If settings.features.sanctum && settings.sanctum.relics && (item.class = Lang_Trans("items_relics")) && V1RegExMatch(vars.log.areaID, "i)sanctumfoyer_fellshrine|g2_13")
		While GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")
			If (A_TickCount >= vars.omnikey.start + 200)
				Return "relics"

	If (!vars.poe_version && !LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Doryani", "Maple")) && LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Map", "Chart", "Invitation", "Blueprint:", "Contract:", "Expedition Logbook")) || vars.poe_version && LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array(Lang_Trans("items_waystone")))) && (item.rarity != Lang_Trans("items_unique"))
	{
		If V1InStr(clip, Lang_Trans("items_mapreward"))
			Return "context_menu"

		If settings.features.mapinfo
			Return "mapinfo"
	}
	If settings.features.stash
	{
		check := LLK_HasKey(vars.stash, item.name,,,, 1), start := A_TickCount
		While check && (Blank(item.itembase) || item.name = item.itembase) && (GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P"))
			If (A_TickCount >= start + 150)
			{
				Stash(check)
				Return
			}
	}

	If settings.features.iteminfo
	{
		If WinExist("ahk_id " vars.hwnd.iteminfo.main)
			Return "iteminfo"
		While GetKeyState(vars.omnikey.hotkey, "P") || !Blank(vars.omnikey.hotkey2) && GetKeyState(vars.omnikey.hotkey2, "P")
			If (A_TickCount >= vars.omnikey.start + 200)
				Return "iteminfo"
	}

	If WinExist("ahk_id " vars.hwnd.geartracker.main)
		Return "geartracker"

	If vars.addons.enabled
		For key, val in vars.addons.list
			If val.func.Omni_ItemContext()
				Return "addon " key

	If !LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Map", "Waystone", "Invitation", "Blueprint:", "Contract:", "Expedition Logbook")) || LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Doryani", "Maple")) || (item.rarity = Lang_Trans("items_unique"))
		Return "context_menu"
}

Omni_ContextMenu()
{
	global vars, settings, db

	hwnd0 := item := style := width := hwnd := clip := check := reward := ""
	w1 := sacrifice := w2 := v_class := hwnd1 := w3 := hwnd2 := w4 := ""
	hwnd4 := w := w5 := w6 := cluster_type := w7 := w8 := w12 := ""
	w10 := w11 := w9 := mouseX := mouseY := h := xTarget := yTarget := ""
	If !IsObject(db.item_bases)
		DB_Load("item_bases")

	Loop 2
	{
		hwnd0 := LLKGui.New("omni_context", "-Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
		LLKGui.Margin("omni_context", settings.general.fWidth, settings.general.fWidth//2)
		LLKGui.Color("omni_context", "Black")
		LLKGui.Font("omni_context", "s" settings.general.fSize " cWhite", vars.system.font)
		vars.hwnd.omni_context := V1Map("main", hwnd0), vars.omni_context := V1Map(), item := vars.omnikey.item, style := (A_Index = 2) ? " w" width : "", hwnd := ""
		clip := vars.omnikey.clipboard

		If !LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Doryani", "Maple")) && LLK_PatternMatch(item.name "`n" item.itembase, "", V1Array("Map", "Invitation", "Blueprint:", "Contract:", "Expedition Logbook")) && (check := V1InStr(clip, Lang_Trans("items_mapreward")))
		{
			reward := V1SubStr(clip, check + StrLen(Lang_Trans("items_mapreward")) + 1), reward := V1StrReplace(V1SubStr(reward, 1, V1InStr(reward, "`r") - 1), Lang_Trans("items_mapreward_foil"))
			hwnd := LLKGui.Add("omni_context", "Text", "Section gOmni_ContextMenuPick " style, "wiki: " LLK_StringCase(reward))
			EUI_Position(ControlGetPos, , , &w1, , hwnd)
			vars.hwnd.omni_context.wiki_exact := hwnd, vars.omni_context[hwnd] := reward
		}
		Else If (settings.general.lang_client = "english") && V1InStr(item.name "`n" item.itembase, "inscribed ultimatum") && (check := V1InStr(clip, "requires sacrifice: "))
		{
			sacrifice := V1SubStr(clip, check + StrLen("requires sacrifice: ")), sacrifice := Trim(V1SubStr(sacrifice, 1, (check := V1RegExMatch(sacrifice, "i)\sx\d")) ? check - 1 : V1InStr(sacrifice, "`n") - 1), " `r`n")
			reward := V1SubStr(clip, V1InStr(clip, "reward: ") + 8), reward := Trim(V1SubStr(reward, 1, (check := V1RegExMatch(reward, "i)\sx\d")) ? check - 1 : V1InStr(reward, "`n") - 1), " `r`n")

			hwnd := LLKGui.Add("omni_context", "Text", "Section gOmni_ContextMenuPick " style, "wiki: inscribed ultimatum")
			EUI_Position(ControlGetPos, , , &w1, , hwnd)
			vars.hwnd.omni_context.wiki_exact := hwnd, vars.omni_context[hwnd] := "Inscribed Ultimatum"

			If !V1InStr(clip, "sacrificed currency")
			{
				hwnd := LLKGui.Add("omni_context", "Text", "Section gOmni_ContextMenuPick " style, "wiki: " LLK_StringCase(sacrifice . (V1InStr(reward, "sacrificed") ? "" : " && " reward)))
				EUI_Position(ControlGetPos, , , &w2, , hwnd)
				vars.hwnd.omni_context.wiki_exact := hwnd, vars.omni_context[hwnd] := sacrifice . (V1InStr(reward, "sacrificed") ? "" : "|" reward)
				A_Clipboard := "^(" V1StrReplace(sacrifice . (V1InStr(reward, "sacrificed") ? "" : "|" reward), " ", ".") ")$"
			}
		}
		Else
		{
			If !(item.unid && item.rarity = Lang_Trans("items_unique")) && (LLK_PatternMatch(item.name, "", V1Array("Splinter")) || item.itembase || !LLK_PatternMatch(item.rarity, "", V1Array(Lang_Trans("items_magic"), Lang_Trans("items_rare"), Lang_Trans("items_currency")))) && (settings.general.lang_client = "english")
			{
				hwnd := LLKGui.Add("omni_context", "Text", "Section gOmni_ContextMenuPick " style, "wiki: " LLK_StringCase(V1StrReplace(item[item.itembase && item.rarity != Lang_Trans("items_unique") ? "itembase" : "name"], "foulborn ")))
				EUI_Position(ControlGetPos, , , &w1, , hwnd)
				vars.hwnd.omni_context.wiki_exact := hwnd, vars.omni_context[hwnd] := V1StrReplace(item[item.itembase && item.rarity != Lang_Trans("items_unique") ? "itembase" : "name"], "foulborn ")
			}

			If (item.rarity != Lang_Trans("items_unique")) && !Blank(item.class) && (settings.general.lang_client = "english" && !V1InStr(item.class, "currency") || (LLK_HasVal(db.item_bases._classes, item.class) || vars.poe_version && (vars.omnikey.poedb[item.class] || item.class = "augment")) || LLK_PatternMatch(item.name, "", V1Array("Essence of", "Scarab", "Catalyst", " Oil", "Memory of "))) || V1RegExMatch(item.name, "^(Potent\s){0,1}(Diluted|Liquid|Concentrated)\s")
			{
				If !Blank(LLK_HasVal(db.item_bases._classes, item.class))
					v_class := db.item_bases._classes[LLK_HasVal(db.item_bases._classes, item.class)]
				Else If V1RegExMatch(item.name, "^(Potent\s){0,1}(Diluted|Liquid|Concentrated)\s")
					v_class := "Liquid emotion"
				Else If LLK_PatternMatch(item.name, "", V1Array("Essence of", "Scarab", "Catalyst", " Oil", "Memory of "))
					v_class := LLK_PatternMatch(item.name, "", V1Array("Essence of", "Scarab", "Catalyst", " Oil", "Memory of "))
				Else If (settings.general.lang_client = "english") || vars.poe_version
					v_class := (item.class = "corpses" ? "corpse item" : item.class)

				hwnd := LLKGui.Add("omni_context", "Text", "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick " style, "wiki: " . (v_class = "augment" ? (V1InStr(item.name, Lang_Trans("items_soul_core")) ? "soul cores" : (V1InStr(item.name, Lang_Trans("items_idol")) ? "idols" : "runes")) : LLK_StringCase((V1InStr(item.itembase, "Runic ") ? "runic " : "") . v_class)))
				EUI_Position(ControlGetPos, , , &w2, , hwnd)
				If (v_class != "cluster jewels") && (!Blank(LLK_HasVal(db.item_bases._classes, item.class)) || vars.poe_version && vars.omnikey.poedb[item.class] || V1InStr(item.class, "heist") && item.itembase)
				{
					hwnd1 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "poe.db: " Lang_Trans("system_poedb_lang", 2))
					EUI_Position(ControlGetPos, , , &w3, , hwnd1)
				}
				If !item.unid && (settings.general.lang_client = "english") && !LLK_PatternMatch(item.name, "", V1Array("Essence of", "Scarab", "Catalyst", " Oil")) && (vars.poe_version && db.item_bases[item.class] || !vars.poe_version && !Blank(LLK_HasVal(db.item_bases._classes, item.class)))
				{
					hwnd2 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "craft of exile")
					EUI_Position(ControlGetPos, , , &w4, , hwnd2)
				}
				;If !vars.poe_version && LLK_PatternMatch(item.class, "", vars.recombination.classes,,, 0)
				;	Gui, omni_context: Add, Text, % "Section xs gOmni_ContextMenuPick HWNDhwnd3 " style, % "recombination"
				If settings.features.anoints && V1RegExMatch(item.name, "^(Potent\s){0,1}(Diluted|Liquid|Concentrated)\s|\sOil$")
					hwnd4 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick  " style, Lang_Trans("ms_anoints"))

				vars.hwnd.omni_context.wiki_class := hwnd, vars.omni_context[hwnd] := (v_class = "augment") ? (V1InStr(item.name, Lang_Trans("items_soul_core")) ? "soul core" : (V1InStr(item.name, Lang_Trans("items_idol")) ? "idol" : "rune")) : v_class, vars.hwnd.omni_context.poedb := hwnd1
				vars.hwnd.omni_context.craftofexile := hwnd2, vars.hwnd.omni_context.anoints := hwnd4 ;vars.hwnd.omni_context.recombination := hwnd3
				width := (Max(w, w1, w2) > width) ? Max(w, w1, w2) : width
			}
			Else If (item.rarity = Lang_Trans("items_unique")) && !Blank(item.class) && !Blank(item.attributes)
			{
				hwnd1 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "poe.db: " Lang_Trans("system_poedb_lang", 3))
				EUI_Position(ControlGetPos, , , &w3, , hwnd1)
				vars.hwnd.omni_context.poedb := hwnd1
			}

			If V1InStr(item.name, "to the goddess")
			{
				hwnd := LLKGui.Add("omni_context", "Text", "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick ", "poelab.com")
				EUI_Position(ControlGetPos, , , &w5, , hwnd)
				vars.hwnd.omni_context.poelab := hwnd
			}

			If (v_class = "oil")
			{
				hwnd := LLKGui.Add("omni_context", "Text", "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick ", "raelys' blight-helper")
				EUI_Position(ControlGetPos, , , &w6, , hwnd)
				vars.hwnd.omni_context.oiltable := hwnd
			}

			If (v_class = "Cluster jewels")
			{
				cluster_type := V1InStr(item.itembase, "small") ? "small" : V1InStr(item.itembase, "medium") ? "medium" : "large"
				hwnd := LLKGui.Add("omni_context", "Text", "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick " style, "poe.db: all clusters")
				hwnd1 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "poe.db: " . cluster_type . " clusters")
				EUI_Position(ControlGetPos, , , &w7, , hwnd)
				EUI_Position(ControlGetPos, , , &w8, , hwnd1)
				vars.hwnd.omni_context.poedb := hwnd, vars.hwnd.omni_context.poedb1 := hwnd1
				If (cluster_type = "large")
				{
					hwnd := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "cluster calc")
					EUI_Position(ControlGetPos, , , &w12, , hwnd)
					vars.hwnd.omni_context.clustercalc := hwnd
				}
			}

			If !item.unid && (item.itembase = "Timeless Jewel") && V1InStr(vars.omnikey.clipboard, Lang_Trans("items_uniquemod"))
			{
				;Gui, omni_context: Add, Text, % "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick HWNDhwnd" style, % "seed-explorer"
				;ControlGetPos,,, w9,,, % "ahk_id " hwnd
				hwnd1 := LLKGui.Add("omni_context", "Text", "Section xs gOmni_ContextMenuPick " style, "vilsol's calculator")
				EUI_Position(ControlGetPos, , , &w10, , hwnd)
				;vars.hwnd.omni_context.seed := hwnd
				vars.hwnd.omni_context.vilsol := hwnd1
			}

			If !item.unid && item.sockets && !vars.poe_version
			{
				hwnd := LLKGui.Add("omni_context", "Text", "Section" (hwnd ? " xs " : " ") "gOmni_ContextMenuPick " style, "chromatic calculator")
				EUI_Position(ControlGetPos, , , &w11, , hwnd)
				vars.hwnd.omni_context.chromatics := hwnd
			}
		}
		Loop 12
			%("w" A_Index)% := !%("w" A_Index)% ? 0 : %("w" A_Index)%
		width := Max(w1, w2, w3, w4, w5, w6, w7, w8, w9, w10, w11)
	}

	MouseGetPos(&mouseX, &mouseY)
	LLKGui.Show("omni_context", "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.omni_context.main)
	If (settings.general.input_method = 2)
	{
		xTarget := vars.monitor.x + vars.client.xc + vars.client.h * 0.174 - w
		yTarget := vars.monitor.y + vars.client.yc + vars.client.h * 0.104 - h//2
	}
	Else
	{
		xTarget := (mouseX + w > vars.client.x + vars.client.w) ? vars.client.x + vars.client.w - w : mouseX
		yTarget := (mouseY + h > vars.client.y + vars.client.h) ? vars.client.y + vars.client.h - h : mouseY
	}
	If (w > 50)
		LLKGui.Show("omni_context", "NA x" xTarget " y" yTarget)
	Else LLKGui.Destroy("omni_context")
}

Omni_ContextMenuPick(cHWND)
{
	global vars, settings

	check := v_class := page := ""
	item := vars.omnikey.item, check := LLK_HasVal(vars.hwnd.omni_context, cHWND), control := V1SubStr(check, V1InStr(check, " ") + 1)
	ErrorLevel := !KeyWait("LButton")
	If V1InStr(check, "wiki_")
	{
		v_class := V1StrReplace(vars.omni_context[cHWND], " ", "_"), v_class := (v_class = "body_armours") ? "Body_armour" : (V1InStr(item.itembase, "Runic ") ? "Runic_base_type#" : "") . v_class
		v_class := V1StrReplace(v_class, "Jewels", "jewel"), v_class := V1InStr(item.class, "heist ") ? "Rogue's_equipment#" . V1StrReplace(item.class, "heist ") : v_class
		Loop Parse v_class, "`|"
			Run("https://www.poe" Trim(vars.poe_version, " ") "wiki.net/wiki/" . A_LoopField)
	}
	Else If (check = "poelab")
	{
		Run("https://www.poelab.com/")
		If settings.qol.lab
		{
			ErrorLevel := !WinWaitActive("ahk_group snipping_tools", , 2)
			ToolTip_Mouse("lab", 1)
		}
		If settings.qol.lab
			Lab("import")
	}
	Else If (check = "oiltable")
		Run("https://blight.raelys.com/")
	Else If V1InStr(check, "poedb")
	{
		If V1InStr(item.itembase, "Cluster Jewel")
			page := (V1InStr(A_GuiControl, "all clusters") ? "" : (V1InStr(item.itembase, "small") ? "Small_" : V1InStr(item.itembase, "medium") ? "Medium_" : "Large_")) "Cluster_Jewel"
		Else If V1InStr(item.itembase, "Runic ", 1)
			page := (item.class = "boots") ? "Runic_Sabatons" : (item.class = "helmets") ? "Runic_Crown" : "Runic_Gauntlets"
		Else If !Blank(LLK_HasVal(V1Array("unset ring", "iron flask", "bone ring", "convoking wand", "bone spirit shield", "silver flask", Lang_Trans("items_cannon")), item.itembase)) || V1InStr(item.class, "jewels") || V1InStr(item.class, "heist")
			page := V1StrReplace(item.itembase, " ", "_")
		Else page := V1StrReplace(item.class, " ", "_") . item.attributes
		Run("https://poe" Trim(vars.poe_version, " ") "db.tw/" . Lang_Trans("system_poedb_lang") . "/" . page . (item.rarity = Lang_Trans("items_unique") ? "#VaalOrbCorrupted" (vars.poe_version ? "Enchantment" : "Implicit") : (V1InStr(page, "cluster_jewel") ? "#EnchantmentModifiers" : "#ModifiersCalc")))
		A_Clipboard := item.ilvl
		If V1InStr(page, "cluster_jewel") && settings.features.browser
		{
			ErrorLevel := !WinWaitActive("ahk_group snipping_tools", , 2)
			ToolTip_Mouse("cluster", 1)
		}
	}
	Else If (check = "clustercalc")
		Run("https://clusters.poetools.dev/")
	Else If (check = "craftofexile")
		Run("https://www.craftofexile.com/?game=poe" (vars.poe_version ? "2" : "1"))
	Else If (check = "seed")
		Legion_Parse(), Legion_GUI()
	Else If (check = "vilsol")
	{
		Legion_Parse()
		Run("https://vilsol.github.io/timeless-jewels/tree?jewel=" vars.legion.jewel_number "&conqueror=" LLK_StringCase(vars.legion.leader,, 1) "&seed=" vars.legion.seed "&mode=seed")
	}
	Else If (check = "chromatics")
	{
		Run("https://siveran.github.io/calc.html")
		If settings.features.browser
		{
			ErrorLevel := !WinWaitActive("ahk_group snipping_tools", , 1)
			ToolTip_Mouse("chromatics", 1)
		}
	}
	Else If (check = "recombination")
		Recombination()
	Else If (check = "anoints")
		Anoints()
	LLKGui.Destroy("omni_context")
}

Omni_ItemInfo()
{
	global vars, settings, db

	loopfield := stack := ""
	Iteminfo(2)
	item := vars.omnikey.item, clip := vars.omnikey.clipboard ;short-cut variables
	If !IsObject(db.item_bases)
		DB_Load("item_bases")

	If !vars.poe_version && item.itembase
	{
		item.attributes := ""
		For v_class, val in db.item_bases
			If V1InStr(item.class, v_class)
				For subtype, val1 in val
					If val1.HasKey(item.itembase)
						item.attributes .= V1InStr(subtype, "armour") ? "_str" : "", item.attributes .= V1InStr(subtype, "evasion") ? "_dex" : "", item.attributes .= V1InStr(subtype, "energy") ? "_int" : ""
	}
	Else If vars.poe_version && item.class && (vars.omnikey.poedb[item.class] = 2)
	{
		item.attributes := ""
		For v_class, val in db.item_bases
			If V1InStr(item.class, v_class)
				If val.HasKey(item.itembase)
					item.attributes .= (val[item.itembase].ar ? "_str" : ""), item.attributes .= (val[item.itembase].ev ? "_dex" : ""), item.attributes .= (val[item.itembase].es ? "_int" : "")
	}

	Loop Parse clip, "`n", "`r " ;store the item's class, rarity, and miscellaneous info
	{
		loopfield := A_LoopField
		If V1InStr(A_LoopField, Lang_Trans("items_level"), 1) && !V1InStr(A_LoopField, Lang_Trans("items_ilevel"))
			item.lvl_req := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), " (unmet)"), item.lvl_req := (item.lvl_req < 10) ? 0 . item.lvl_req : item.lvl_req

		Loop Parse "str,dex,int", "`,"
			If LLK_PatternMatch(loopfield, "", vars.lang["items_" A_LoopField])
				item[A_LoopField] := V1StrReplace(V1StrReplace(V1SubStr(loopfield, V1InStr(loopfield, ":") + 2), " (augmented)"), " (unmet)")

		If (item.itembase = Lang_Trans("items_merc_warrant"))
			If V1InStr(A_LoopField, Lang_Trans("items_merc_build"))
				item.name .= " (" V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2) ")"
			Else If V1InStr(A_LoopField, Lang_Trans("items_merc_level"))
				item.ilvl := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2)

		If V1InStr(A_LoopField, Lang_Trans("items_ilevel"))
			item.ilvl := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2)

		If V1InStr(A_LoopField, Lang_Trans("mods_cluster_passive"))
			item.cluster_enchant := V1StrReplace(V1StrReplace(V1SubStr(A_LoopField, StrLen(Lang_Trans("mods_cluster_passive")) + 2), "+"), " (enchant)")

		If !V1InStr("rings,belts,amulets", item.class) && LLK_PatternMatch(V1SubStr(A_LoopField, 0), "", V1Array("R", "G", "B", "W", "A", "S"))
			item.sockets := StrLen(V1StrReplace(V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), " "), "-"))

		If V1InStr(A_LoopField, Lang_Trans("items_maptier"))
			item.tier := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2)

		If V1InStr(A_LoopField, Lang_Trans("items_stack"))
		{
			stack := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), stack := V1SubStr(stack, 1, V1InStr(stack, "/") - 1), item.stack := ""
			Loop Parse stack
				If IsNumber(A_LoopField)
					item.stack .= A_LoopField
		}
	}
}
