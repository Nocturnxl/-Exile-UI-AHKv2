Init_recombination()
{
	global vars, settings

	ErrorLevel := check1 := check2 := check3 := check := font_height := font_width := ""
	If !FileExist("ini" vars.poe_version "\recombination.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\recombination.ini", "settings")
	If !IsObject(settings.recombination)
		settings.recombination := V1Map()

	ini := IniBatchRead("ini" vars.poe_version "\recombination.ini")
	dcolors := settings.recombination.dcolors := V1Array("00FF00", "FF0000", "FF8000")
	settings.recombination.colors := V1Array(!Blank(check1 := ini.settings.color1) ? check1 : dColors.1, !Blank(check2 := ini.settings.color2) ? check2 : dColors.2, !Blank(check3 := ini.settings.color3) ? check3 : dColors.3)
	settings.recombination.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.recombination.fSize, &font_height, &font_width), settings.recombination.fWidth := font_width, settings.recombination.fHeight := font_height
}

Recombination()
{
	global vars, settings

	clip := v_mod := v_type := fractured := affix := affix_name := ""
	If !IsObject(vars.recombination.item1)
		vars.recombination.item1 := V1Map(), vars.recombination.item2 := V1Map()

	If Blank(vars.recombination.wStash)
		vars.recombination.wStash := Floor(vars.client.h * (37/60)), vars.recombination.wInventory := Floor(vars.client.h * 0.6155)
	If !IsObject(vars.recombination.influences)
	{
		vars.recombination.influences := V1Map("shaper", "", "elder", "", "crusader", "", "redeemer", "", "hunter", "", "warlord", "", "synthesis", "")
		For key in vars.recombination.influences
			vars.recombination.influences[key] := V1Map("item", Lang_Trans("items_" key), "affixes", V1Array(Lang_Trans("items_" key "_prefix"), Lang_Trans("items_" key "_suffix")))
	}

	influences := vars.recombination.influences
	clip := V1SubStr(vars.omnikey.clipboard, V1InStr(vars.omnikey.clipboard, Lang_Trans("items_ilevel"))), clip := V1StrReplace(clip, "`r`n", ";")
	clip := V1StrReplace(clip, " (crafted)"), clip := V1StrReplace(clip, " — " Lang_Trans("items_unscalable"))
	item := V1Map("name", LLK_StringCase(vars.omnikey.item.name), "itembase", LLK_StringCase(vars.omnikey.item.itembase),"class", LLK_StringCase(vars.omnikey.item.class) , "prefixes", V1Array(), "suffixes", V1Array(), "mod_counts", V1Map("prefixes", 3, "suffixes", 3), "influences", V1Map(), "attributes", vars.omnikey.item.attributes)
	item1 := vars.recombination.item1, item2 := vars.recombination.item2

	Loop Parse vars.omnikey.clipboard, "`n", "`r"
		If Lang_Match(A_LoopField, vars.lang.items_prefix_allowed)
			item.mod_counts.prefixes += V1SubStr(A_LoopField, 1, 2)
		Else If Lang_Match(A_LoopField, vars.lang.items_suffix_allowed)
			item.mod_counts.suffixes += V1SubStr(A_LoopField, 1, 2)

	For key, v_object in influences
		If V1InStr(clip, ";" v_object.item ";")
			item.influences[key] := 1

	Loop Parse clip, "`;", A_Space
	{
		If V1InStr(A_LoopField, Lang_Trans("items_implicit")) || !LLK_PatternMatch(A_LoopField, "", V1Array(Lang_Trans("items_prefix"), Lang_Trans("items_suffix")))
			Continue
		v_mod := "", v_type := V1InStr(A_LoopField, Lang_Trans("items_prefix")) ? "prefixes" : "suffixes", fractured := V1InStr(A_LoopField, "{ fractured")
		Loop Parse V1StrReplace(A_LoopField, " (fractured)"), "`n", A_Space
		{
			affix := ""
			If V1InStr(A_LoopField, "{") && V1InStr(A_LoopField, "`"")
				affix_name := V1SubStr(A_LoopField, V1InStr(A_LoopField, "`"") + 1), affix_name := V1SubStr(affix_name, 1, V1InStr(affix_name, "`"") - 1)
			If V1InStr(A_LoopField, "{") || (V1SubStr(A_LoopField, 1, 1) = "(")
				Continue
			Loop Parse A_LoopField
			{
				If !IsNumber(A_LoopField) && !V1InStr("+-()%.", A_LoopField)
					affix .= A_LoopField
			}
			Loop Parse affix, "`;", " `n"
				affix := A_LoopField
			While V1InStr(affix, "  ")
				affix := V1StrReplace(affix, "  ", " ")
			v_mod .= affix "`n"
		}
		Loop Parse v_mod, "`;", " `n"
			v_mod := A_LoopField
		item[v_type].Push(V1Map("text", LLK_StringCase(v_mod), "affix", affix_name, "fractured", fractured ? 1 : 0, "influence", affix_name ? LLK_HasVal(vars.recombination.influences, affix_name,,,, 1) : "", "crafted", V1InStr(A_LoopField, "crafted") ? 1 : 0))
	}

	If !(item1.locked * item2.locked)
	{
		If !(item.prefixes.Count() + item.suffixes.Count())
		{
			LLK_ToolTip(Lang_Trans("global_errorname", 2),,,,, settings.recombination.colors.2)
			Return
		}
		Else If !A_Gui
			LLK_ToolTip(Lang_Trans("lvltracker_gearadd"), 1,,,, settings.recombination.colors.1)

		If !IsObject(vars.recombination.desired)
			vars.recombination.desired := V1Map("itembase", 0, "prefixes", V1Map(), "suffixes", V1Map()), vars.recombination.desired_mods := 0

		If item1.locked
			vars.recombination.item2 := item.Clone()
		Else If (item1.prefixes.Count() + item1.suffixes.Count())
		{
			If !item2.locked
				vars.recombination.item2 := vars.recombination.item1.Clone()
		}
		Else If !item2.locked
			vars.recombination.item2 := item.Clone(), vars.recombination.item2.name := "dummy item", vars.recombination.item2.prefixes := V1Array(), vars.recombination.item2.suffixes := V1Array()

		If !item1.locked
			vars.recombination.item1 := item.Clone()

		For item_no in V1Array(1, 2) ; reset state of NNN and fractured for every mod
			For index, affix in V1Array("prefixes", "suffixes")
				For index, v_mod in vars.recombination["item" item_no][affix]
				{
					vars.recombination["item" item_no][affix][index].Delete("nnn")
					If vars.recombination["item" item_no][affix][index].fractured
						vars.recombination["item" item_no][affix][index].fractured := item_no
				}
	}
	Recombination_GUI()
}

Recombination_CheckMod(v_mod, v_type := 0) ; checks if a mod is "exclusive" or "non-native, natural"
{
	global vars, settings
	static exclusive := V1Array("chayula", "uul-netol", "esh", "tul", "xoph" , "citaqualotl", "guatelitzi", "matatl", "puhuarte", "tacati", "topotante", "xopec" , "catarina", "haku", "elreon", "tora", "vagan", "vorici", "hillock", "leo", "guff", "janus", "it", "gravicius", "jorgin", "korell", "rin", "cameria", "aisling", "riker" , "saqawal", "farrul", "craiceann", "fenumus")

	item1 := item2 := other := ""
	If !v_type
	{
		If v_mod.affix && (V1InStr(v_mod.affix, "elevated ") || (v_mod.affix = "of crafting") || V1InStr(v_mod.affix, "veiled") || V1InStr("chosen, of the order, essences, of the essence, subterranean, of the underground, suffixed, of prefixes, of spellcraft, of weaponcraft", v_mod.affix))
			Return 1
		Else If v_mod.crafted && (V1RegExMatch(v_mod.text, "i)^to maximum life$") || V1RegExMatch(v_mod.text, "i)^to.*resistance$"))
			Return 0

		For index, val in exclusive
			If V1RegExMatch(v_mod.affix, "i)^(" val "'s|of\s" val ")$")
				Return 1
	}
	Else
	{
		item1 := vars.recombination.item1, item2 := vars.recombination.item2, other := (v_type = 1) ? 2 : 1
		If v_mod.influence && !%("item" other)%.influences[v_mod.influence] || %("item" other)%.attributes && !v_mod.crafted && (V1RegExMatch(v_mod.text, "i)armour|strength|life.regeneration") && !V1InStr(%("item" other)%.attributes, "str") || V1RegExMatch(v_mod.text, "i)evasion|suppress|dexterity") && !V1InStr(%("item" other)%.attributes, "dex") || V1RegExMatch(v_mod.text, "i)energy.shield|intelligence|mana") && !V1InStr(%("item" other)%.attributes, "int")) || v_mod.fractured ; mod is influenced and the other item doesn't have the required influence
		Return 1
	}
	Return 0
}

Recombination_GUI(cHWND := "")
{
	global vars, settings
	static toggle := 0

	check := control := item_no := affix := mod_slot := item1 := item2 := input := ""
	modified := other := v_type := fractured := influence := v_mod := xEdit := yEdit := ""
	ErrorLevel := font_height := font_width := color := desired_mods := count := width := height := ""
	wChance := hChance := hwnd := wNNN := xHelp := yHelp := wHelp := hHelp := ""
	style := outer := influences := hwnd_lock := affixes := exclusive := nnn := hwnd00 := ""
	hwnd01 := hwnd1 := handle := yLast := hLast := yMax := added := hwnd0 := ""
	hwnd2 := xFinal := yFinal := wFinal := hFinal := x := y := w := ""
	h := ""
	If !Blank(cHWND)
	{
		check := LLK_HasVal(vars.hwnd.recombination, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
		item_no := V1SubStr(control, 1, 1), affix := (V1SubStr(control, 2, 1) = 1) ? "prefixes" : "suffixes", mod_slot := V1SubStr(control, 3, 1)
		item1 := vars.recombination.item1, item2 := vars.recombination.item2
		If V1InStr(check, "edit_")
		{
			input := LLK_ControlGet(cHWND), modified := (input != vars.recombination["item" item_no][affix][mod_slot].text)
			LLKGui.Control("+c" (modified ? settings.recombination.colors.2 : "Black"), cHWND)
			LLKGui.Control("movedraw", cHWND)

			modified := 0
			For key, val in vars.hwnd.recombination
				If V1InStr(key, "edit_")
				{
					input := LLK_ControlGet(val), control := V1SubStr(key, V1InStr(key, "_") + 1)
					item_no := V1SubStr(control, 1, 1), affix := (V1SubStr(control, 2, 1) = 1) ? "prefixes" : "suffixes", mod_slot := V1SubStr(control, 3, 1)
					modified += (input != vars.recombination["item" item_no][affix][mod_slot].text)
				}
			LLKGui.Control((modified ? "+c" settings.recombination.colors.2 " +gRecombination_GUI" : "+cWhite -g"), vars.hwnd.recombination.chance)
			LLKGui.Control("Text", vars.hwnd.recombination.chance, modified ? Lang_Trans("recomb_refresh") : vars.recombination.chance)
			LLKGui.Control("movedraw", vars.hwnd.recombination.chance)
			LLKGui.Control((modified || !vars.recombination.desired_mods ? "+" : "-") "Hidden", vars.hwnd.recombination.rerun)
			LLKGui.Control("movedraw", vars.hwnd.recombination.rerun)

			For key, val in vars.hwnd.recombination
				If V1InStr(key, "check_")
				{
					If V1InStr("0", V1SubStr(key, 1, 1))
						LLKGui.Control((modified ? "-" : "+") "Hidden", val)
					Else LLKGui.Control((modified ? "+" : "-") "Hidden", val)
				}
				Else If V1InStr(key, "exclusive_") || V1InStr(key, "nnn_")
				{
					If V1InStr("0", V1SubStr(key, 1, 1))
						LLKGui.Control((modified ? "-" : "+") "Hidden", val)
					Else LLKGui.Control((modified ? "+" : "-") "Hidden", val)
				}
				Else If V1InStr(key, "desiredbase_")
					LLKGui.Control((modified ? "+" : "-") "Hidden", val)
		}
		Else If V1InStr(check, "desiredbase_")
		{
			other := (control = 1) ? 2 : 1, input := LLK_ControlGet(cHWND)
			LLKGui.Control("", vars.hwnd.recombination["desiredbase_" other], 0)
			LLKGui.Control("+cWhite", vars.hwnd.recombination["desiredbase_" other])
			LLKGui.Control("movedraw", vars.hwnd.recombination["desiredbase_" other])
			LLKGui.Control("+c" (input ? settings.recombination.colors.3 : "White"), cHWND)
			LLKGui.Control("movedraw", cHWND)
			vars.recombination.desired.itembase := input ? control : 0
		}
		Else If V1InStr(check, "lock_")
		{
			input := LLK_ControlGet(cHWND), %("item" control)%.locked := input
			LLKGui.Control("+c" (input ? settings.recombination.colors.3 : "White"), cHWND)
			LLKGui.Control("movedraw", cHWND)
		}
		Else If V1InStr(check, "exclusive_") || V1InStr(check, "nnn_")
		{
			input := LLK_ControlGet(cHWND), v_type := V1InStr(check, "nnn_") ? "nnn" : "exclusive", other := (item_no = 1) ? 2 : 1
			fractured := %("item" item_no)%[affix][mod_slot].fractured, influence := %("item" item_no)%[affix][mod_slot].influence
			If (v_type = "nnn") && (fractured || influence && !%("item" other)%.influences[influence])
			{
				LLK_ToolTip("mod is " (fractured ? "fractured" : "influenced"), 1.5,,,, "Red")
				LLKGui.Control("", cHWND, 1)
				Return
			}
			LLKGui.Control("+c" (input ? settings.recombination.colors.3 : "White"), cHWND)
			LLKGui.Control("movedraw", cHWND)
			%("item" item_no)%[affix][mod_slot][v_type] := input ? item_no : 0
		}
		Else If V1InStr(check, "check_") || (check = "rerun")
		{
			If (check != "rerun")
			{
				affix := V1SubStr(control, 1, V1InStr(control, "_") - 1), v_mod := V1SubStr(control, V1InStr(control, "_") + 1)
				If (input := LLK_ControlGet(cHWND))
				{
					If (vars.recombination.desired[affix].Count() = Min(3, vars.recombination.item1.mod_counts[affix]))
					{
						LLKGui.Control("", cHWND, 0)
						LLK_ToolTip(Lang_Trans("recomb_desired"), 1.5,,,, "Red")
						Return
					}
					vars.recombination.desired[affix][v_mod] := 1
				}
				Else vars.recombination.desired[affix].Delete(v_mod)
			}
		}
		Else If (check = "chance") ; clicking "refresh"
		{
			For key, val in vars.hwnd.recombination
				If V1InStr(key, "edit_")
				{
					input := LLK_ControlGet(val), control := V1SubStr(key, V1InStr(key, "_") + 1)
					If IsNumber(input)
					{
						EUI_Position(WinGetPos, &xEdit, &yEdit, , , "ahk_id " val)
						LLK_ToolTip("cannot be a number", 1.5, xEdit, yEdit,, "Red")
						Return
					}
					item_no := V1SubStr(control, 1, 1), affix := (V1SubStr(control, 2, 1) = 1) ? "prefixes" : "suffixes", mod_slot := V1SubStr(control, 3, 1)
					Loop Parse input, "µ", " `n"
						input := A_LoopField
					If (input != vars.recombination["item" item_no][affix][mod_slot].text)
						vars.recombination["item" item_no][affix][mod_slot] := V1Map("text", input)
				}
		}
		Else If V1InStr(check, "font_")
		{
			ErrorLevel := !KeyWait("LButton")
			If (control = "reset")
				settings.recombination.fSize := settings.general.fSize
			Else settings.recombination.fSize += (control = "plus") ? 1 : (settings.recombination.fSize > 6 && control = "minus") ? -1 : 0
			ErrorLevel := EUI_Status(IniWrite, settings.recombination.fSize, "ini\recombination.ini", "settings", "font-size")
			LLK_FontDimensions(settings.recombination.fSize, &font_height, &font_width), settings.recombination.fWidth := font_width, settings.recombination.fHeight := font_height
		}
		Else If V1InStr(check, "color_")
		{
			color := (vars.system.click = 1) ? RGB_Picker(settings.recombination.colors[control]) : settings.recombination.dColors[control]
			If Blank(color)
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.recombination.colors[control] := color), "ini\recombination.ini", "settings", "color" control)
		}
		Else LLK_ToolTip("no action")

		If V1InStr(check, "check_") || (check = "rerun") || V1InStr(check, "exclusive_") || V1InStr(check, "nnn_") || V1InStr(check, "desiredbase_")
		{
			desired_mods := vars.recombination.desired_mods := vars.recombination.desired.prefixes.Count() + vars.recombination.desired.suffixes.Count()
			LLKGui.Control("Text", vars.hwnd.recombination.chance, desired_mods ? (vars.recombination.chance := Recombination_Simulate()) : "")
			LLKGui.Control((desired_mods ? "-" : "+") "Hidden", vars.hwnd.recombination.rerun)
		}

		If (check != "chance") && !V1InStr(check, "color_") && !V1InStr(check, "font_")
			Return
	}

	; clean up left-over (desired) mods
	remove_prefixes := V1Array(), remove_suffixes := V1Array()
	For index, affix in V1Array("prefixes", "suffixes")
	{
		For item in V1Array(1, 2)
			Loop (count := vars.recombination["item" item][affix].Count())
				If Blank(vars.recombination["item" item][affix][count - A_Index + 1].text)
					vars.recombination["item" item][affix].RemoveAt(count - A_Index + 1)

		For key in vars.recombination.desired[affix]
			If !LLK_HasVal(vars.recombination.item1, key,,,, 1) && !LLK_HasVal(vars.recombination.item2, key,,,, 1)
				%("remove_" affix)%.Push(key)

		For index, val in %("remove_" affix)%
			vars.recombination.desired[affix].Delete(val)
	}

	toggle := !toggle, v_GUI_name := "recombination" toggle, vars.recombination.wait := 1
	LLK_PanelDimensions(V1Array("7777777777777777777777777777777777777"), settings.recombination.fSize, &width, &height), vars.recombination.wMods := width, vars.recombination.hMods := height
	desired_mods := vars.recombination.desired_mods := vars.recombination.desired.prefixes.Count() + vars.recombination.desired.suffixes.Count()
	v_recombination := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, settings.recombination.fWidth, settings.recombination.fWidth/2)
	LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.recombination.main, vars.hwnd.recombination := V1Map("main", v_recombination, "GUI_name", v_GUI_name)
	item1 := vars.recombination.item1, item2 := vars.recombination.item2, desired := vars.recombination.desired, width := vars.recombination.wMods, height := vars.recombination.hMods
	mismatch := (!Blank(item2.class) && (item1.class != item2.class))
	mismatch_affixes := (!Blank(item2.class) && (item1.mod_counts.prefixes != item2.mod_counts.prefixes || item1.mod_counts.suffixes != item2.mod_counts.suffixes))
	LLK_PanelDimensions(V1Array("10000/10000 (100.00%)"), settings.recombination.fSize, &wChance, &hChance,,, 0)

	Loop 2
	{
		If !%("item" A_Index)%.Count()
			Continue
		If (A_Index = 2)
		{
			hwnd := LLKGui.Add(v_GUI_name, "Pic", " h" settings.recombination.fHeight " w-1 y" settings.recombination.fWidth " x" settings.recombination.fWidth + width + wNNN, "HBitmap:*" vars.pics.global.help)
			vars.hwnd.help_tooltips["recombination_basics"] := hwnd
			EUI_Position(ControlGetPos, &xHelp, &yHelp, &wHelp, &hHelp, hwnd)
		}
		Else If (A_Index = 1) && !mismatch && !mismatch_affixes && item2.Count()
		{
			LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize - 2)
			hwnd := LLKGui.Add(v_GUI_name, "Checkbox", "y0  Hidden x" settings.recombination.fWidth, "nnn")
			LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize)
			EUI_Position(ControlGetPos, , , &wNNN, , hwnd)
			wNNN += settings.recombination.fWidth//2
		}
		Else wNNN := 0

		style := (A_Index = 1 ? "xp" : "ys x+0") " y" settings.recombination.fWidth, outer := A_Index
		LLKGui.Add(v_GUI_name, "Text", "Section " style " Center w" width + wNNN " h" settings.recombination.fHeight, %("item" A_Index)%.name)
		color := mismatch ? " c" settings.recombination.colors.2 : (!Blank(item2.itembase) && (item1.itembase != item2.itembase)) ? " c" settings.recombination.colors.3 : " c" settings.recombination.colors.1
		LLKGui.Add(v_GUI_name, "Text", "xs y+0 Center wp hp" color, %("item" A_Index)%.itembase (!Blank(item2.itembase) && !mismatch ? (item1.itembase != item2.itembase ? " (50%)" : "") : ""))

		influences := "", other := (A_Index = 1) ? 2 : 1
		For key in %("item" A_Index)%.influences
			influences .= (!influences ? "" : ", ") key
		If influences || %("item" other)%.influences.Count()
			LLKGui.Add(v_GUI_name, "Text", "xs y+0 Center wp hp", influences)
		LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize - 2)
		If !mismatch && !mismatch_affixes
		{
			hwnd := LLKGui.Add(v_GUI_name, "Checkbox", "xs Section  gRecombination_GUI Checked" (desired.itembase = outer ? "1 c" settings.recombination.colors.3 : "0") . (mismatch || mismatch_affixes ? " Hidden" : ""), "desired final base")
			hwnd_lock := LLKGui.Add(v_GUI_name, "Checkbox", "ys  gRecombination_GUI Checked" (%("item" outer)%.locked ? "1 c" settings.recombination.colors.3 : "0"), "lock item-slot")
			vars.hwnd.recombination["desiredbase_" A_Index] := hwnd
		}
		Else hwnd_lock := LLKGui.Add(v_GUI_name, "Checkbox", "xs  gRecombination_GUI Checked" (%("item" outer)%.locked ? "1 c" settings.recombination.colors.3 : "0"), "lock item-slot")
		vars.hwnd.recombination["lock_" A_Index] := vars.hwnd.help_tooltips["recombination_lock" (A_Index = 2 ? "|" : "")] := hwnd_lock

		For index, val in (affixes := V1Array("prefixes", "suffixes"))
		{
			Loop %("item" outer)%.mod_counts[val]
			{
				v_mod := %("item" outer)%[val][A_Index]
				hwnd := LLKGui.Add(v_GUI_name, "Edit", "xs cBlack Section Lowercase  gRecombination_GUI -Wrap R2 w" width . (mismatch || mismatch_affixes || !item2.Count() ? " Disabled" : ""), v_mod.text)
				vars.hwnd.recombination["edit_" outer . index . A_Index] := hwnd, exclusive := nnn := 0
				If !mismatch && !mismatch_affixes && %("item" outer)%[val][A_Index].text && (item2.Count() || (outer = 2))
				{
					If Blank(v_mod.exclusive)
						v_mod.exclusive := exclusive := Recombination_CheckMod(v_mod)
					Else exclusive := v_mod.exclusive

					hwnd00 := LLKGui.Add(v_GUI_name, "Text", "ys  cGray Hidden gRecombination_GUI x+" settings.recombination.fWidth//2, "excl")
					hwnd := LLKGui.Add(v_GUI_name, "Checkbox", "xp yp  gRecombination_GUI Checked" exclusive . (exclusive ? " c" settings.recombination.colors.3 : ""), "excl")

					If Blank(v_mod.nnn)
					{
						If Recombination_CheckMod(v_mod, outer)
							v_mod.nnn := nnn := outer
						Else nnn := 0
					}
					Else nnn := v_mod.nnn

					hwnd01 := LLKGui.Add(v_GUI_name, "Text", "xp y+0  cGray Hidden gRecombination_GUI", "nnn")
					hwnd1 := LLKGui.Add(v_GUI_name, "Checkbox", "xp yp  gRecombination_GUI Checked" nnn . (nnn ? " c" settings.recombination.colors.3 : ""), "nnn")
					vars.hwnd.recombination["0exclusive_" outer . index . A_Index] := hwnd00, vars.hwnd.recombination["0nnn_" outer . index . A_Index] := hwnd01
					vars.hwnd.recombination["exclusive_" outer . index . A_Index] := hwnd, vars.hwnd.recombination["nnn_" outer . index . A_Index] := hwnd1
					vars.hwnd.help_tooltips["recombination_exclusive" handle] := hwnd, vars.hwnd.help_tooltips["recombination_nnn" handle] := hwnd1, handle .= "|"
				}
			}
			If (index = 1)
				LLKGui.Add(v_GUI_name, "Progress", "xs Disabled BackgroundTrans c" settings.recombination.colors[mismatch_affixes ? 2 : 1] " w" width " h" settings.recombination.fWidth//2, 100)
			Else LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans wp h" settings.recombination.fWidth, "")
		}
		LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize)
		index := A_Index + 1
		If !mismatch && !mismatch_affixes && (%("item" index)%.Count() || (A_Index = 2))
		{
			LLKGui.Font(v_GUI_name, "underline")
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs  w" width, Lang_Trans("recomb_" affixes[A_Index]))
			EUI_Position(ControlGetPos, , &yLast, , &hLast, hwnd)
			yMax := (yLast + hLast > yMax) ? yLast + hLast : yMax
			LLKGui.Font(v_GUI_name, "norm s" settings.recombination.fSize - 2)
			added := V1Map()

			Loop 2
			{
				For index, val in %("item" A_Index)%[affixes[outer]]
				{
					If added[val.text]
						Continue
					hwnd := LLKGui.Add(v_GUI_name, "Checkbox", "xs  gRecombination_GUI w" width + wNNN " Checked" vars.recombination.desired[affixes[outer]].HasKey(val.text), val.text)
					hwnd0 := LLKGui.Add(v_GUI_name, "Text", "xp yp wp hp  Hidden cGray", val.text)
					vars.hwnd.recombination["0check_" val.text] := hwnd0, vars.hwnd.recombination["check_" affixes[outer] "_" val.text] := hwnd, added[val.text] := 1
					EUI_Position(ControlGetPos, , &yLast, , &hLast, hwnd)
					yMax := (yLast + hLast > yMax) ? yLast + hLast : yMax
				}
			}

			LLKGui.Font(v_GUI_name, "s" settings.recombination.fSize)
			If (A_Index = 2)
			{
				LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans wp h" settings.recombination.fWidth, "")
				LLKGui.Font(v_GUI_name, "underline")
				LLKGui.Add(v_GUI_name, "Text", "Section xs y" yMax + settings.recombination.fWidth, Lang_Trans("recomb_simulation"))
				LLKGui.Font(v_GUI_name, "norm")
				hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.recombination.fWidth//2 " Border gRecombination_GUI " (desired_mods ? "" : " Hidden"), " " Lang_Trans("recomb_rerun") " ")
				hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section  w" wChance, (desired.prefixes.Count() + desired.suffixes.Count() > 0) ? (vars.recombination.chance := Recombination_Simulate()) : "")
				vars.hwnd.recombination.rerun := hwnd0, vars.hwnd.recombination.chance := hwnd

				LLKGui.Font(v_GUI_name, "underline")
				LLKGui.Add(v_GUI_name, "Text", "Section x" settings.recombination.fWidth " y" yMax + settings.recombination.fWidth, Lang_Trans("global_settings") ":")
				LLKGui.Font(v_GUI_name, "norm")
				LLKGui.Add(v_GUI_name, "Text", "Section xs", Lang_Trans("global_font"))
				hwnd0 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.recombination.fWidth/2 " Center Border gRecombination_GUI  w" settings.recombination.fWidth*2, "–")
				hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.recombination.fWidth/4 " Center Border gRecombination_GUI  w" settings.recombination.fWidth*3, settings.recombination.fSize)
				hwnd2 := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.recombination.fWidth/4 " Center Border gRecombination_GUI  w" settings.recombination.fWidth*2, "+")
				vars.hwnd.recombination.font_minus := hwnd0, vars.hwnd.recombination.font_reset := hwnd1, vars.hwnd.recombination.font_plus := hwnd2

				LLKGui.Add(v_GUI_name, "Text", "ys", Lang_Trans("global_color", 2))
				For index, val in settings.recombination.colors
				{
					hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.recombination.fWidth/(A_Index = 1 ? 2 : 4) " BackgroundTrans Border  gRecombination_GUI w" settings.recombination.fHeight " h" settings.recombination.fHeight, "")
					EUI_Position(ControlGetPos, &xFinal, &yFinal, &wFinal, &hFinal, hwnd)
					hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp  Disabled Border BackgroundBlack c" val, 100)
					vars.hwnd.recombination["color_" index] := hwnd, vars.hwnd.recombination["colorback_" index] := vars.hwnd.help_tooltips["recombination_color " index] := hwnd1
				}
			}
			If (A_Index = 2)
				LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundWhite w2 x" xHelp + wHelp//2 - 2 " y" yHelp + hHelp " h" (yFinal + hFinal) - (yHelp + hHelp), 0)
		}
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " v_recombination)
	LLKGui.Show(v_GUI_name, "NA x" vars.client.x + vars.client.w - vars.recombination.wInventory - w " y" vars.client.y + Floor(vars.client.h * (47/48)) - h)
	LLK_Overlay(v_recombination, "show", 1, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	vars.recombination.wait := 0
}

Recombination_Simulate()
{
	global vars, settings
	static rolls := V1Array(1000, 999, 1000, 1000, 1000, 1000), odds := V1Array(V1Map("0", 410, "1", 1000), V1Map("1", 666, "2", 999), V1Map("1", 390, "2", 900, "3", 1000), V1Map("1", 110, "2", 690, "3", 1000), V1Map("2", 430, "3", 1000), V1Map("2", 280, "3", 1000))
	__dynamic := V1Map()
	item := order := exclusive_picked := unique_mods := other_type := other_item := rng := mod_count := ""
	mods := mod_pool := mod_pool_unique := ""
	item1 := vars.recombination.item1, item2 := vars.recombination.item2, desired := vars.recombination.desired, hits := 0, item1_nnn := item2_nnn := 0
	For index, affix in V1Array("prefixes", "suffixes") ; throw mods into affix pools
	{
		__dynamic[affix "_1"] := V1Array(), __dynamic[affix "_2"] := V1Array()
		For item_no in V1Array(1, 2)
			For iMod, vMod in %("item" item_no)%[affix]
			{
				If !vMod.fractured || (vMod.fractured = 1)
					__dynamic[affix "_1"].Push(vMod), item1_nnn += (vMod.nnn && vMod.nnn != 1) ? 1 : 0
				If !vMod.fractured || (vMod.fractured = 2)
					__dynamic[affix "_2"].Push(vMod), item2_nnn += (vMod.nnn && vMod.nnn != 2) ? 1 : 0
			}
		__dynamic["unique_mods_" affix "_1"] := V1Map(), __dynamic["unique_mods_" affix "_2"] := V1Map()
		For item_no in V1Array(1, 2)
			For i, v in __dynamic[affix "_" item_no] ; count number of unique mods
				__dynamic["unique_mods_" affix "_" item_no][v.text] := 1
	}

	Loop 10000 ; simulate X times
	{
		item := Random(1, 2) ; pick one of the two items as the final base
		order := Random(0, 1) ; determine if prefixes or suffixes are combined first

		If desired.itembase && (desired.itembase != item)
			Continue
		exclusive_picked := 0
		For index, affix in (!order ? V1Array("prefixes", "suffixes") : V1Array("suffixes", "prefixes"))
			If __dynamic[affix "_" item].Count()
			{
				unique_mods := __dynamic["unique_mods_" affix "_" item].Count()
				other_type := (affix = "prefixes") ? "suffixes" : "prefixes", other_item := (item = 1) ? 2 : 1
				rng := Random(1, rolls[Min(6, __dynamic[affix "_" item].Count())]) ; this roll determines the final affix-#
				For key, val in odds[Min(6, __dynamic[affix "_" item].Count())] ; get final affix-# from table
					If (rng <= val)
					{
						mod_count := Min(key, unique_mods, item1.mod_counts[affix]) ; reduce final affix-# if there aren't enough unique mods to roll, or if affix-# is restricted (heist)
						Break
					}

				If (item1.prefixes.Count() = 1 && !item1.suffixes.Count() && item2.suffixes.Count() = 1 && !item2.prefixes.Count() || item1.suffixes.Count() = 1 && !item1.prefixes.Count() && item2.prefixes.Count() = 1 && !item2.suffixes.Count()) && (index = 1 && __dynamic["item" other_item "_nnn"] || index = 2 && !mods.Count()) && !__dynamic["item" item "_nnn"]
					mod_count := 1

				mods := V1Map(), mod_pool := __dynamic[affix "_" item].Clone()
				If (mod_count < desired[affix].Count()) ; if final number of affixes is already below desired count, the outcome counts as failed
					Continue 2
				While (mods.Count() < mod_count) && (mods.Count() < unique_mods) ; populate available affix-slots with mods from pool until final count is reached
				{
					rng := Random(1, mod_pool.Count()) ; pick random mod out of the pool
					mod_pool_unique := V1Map()
					For index, val in mod_pool
						mod_pool_unique[val.text] := 1
					unique_mods := mod_pool_unique.Count()
					If (mod_pool[rng].nnn && (mod_pool[rng].nnn != item))
					{
						mod_pool.RemoveAt(rng)
						Continue
					}
					If mod_pool[rng].exclusive
					{
						If !exclusive_picked
							exclusive_picked := 1
						Else
						{
							If !mods[mod_pool[rng].text]
								mod_pool.RemoveAt(rng)
							Continue
						}
					}
					mods[mod_pool[rng].text] := 1
					If (A_Index > 1000)
						Return "error"
				}
				For key, v_mod in desired[affix] ; if at least one desired mod is missing, the outcome has failed
					If !mods[key]
						Continue 3
			}
			Else If !__dynamic[affix "_" item].Count() && desired[affix].Count()
				Continue 2
			Else Continue
		hits += 1 ; item turned out as desired
	}
	Return hits "/10000 (" V1Round((hits/10000) * 100, 2) "%)" ; return X/Y (Z%) successful outcomees
}
