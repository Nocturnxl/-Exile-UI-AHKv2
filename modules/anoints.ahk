Init_anoints()
{
	global vars, settings, db, json

	ErrorLevel := check := stock := fHeight := fWidth := ""
	If !IsObject(settings.anoints)
		settings.anoints := V1Map(), vars.anoints := V1Map("stock", V1Array(), "stock_check", 0)
	If !FileExist("ini" vars.poe_version "\anoints.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\anoints.ini", "settings")
	If vars.poe_version
		vars.anoints.currencies := V1Array("ire", "guilt", "greed", "paranoia", "envy", "disgust", "despair", "fear", "suffering", "isolation", "melancholy", "ferocity", "contempt")
	Else vars.anoints.currencies := V1Array("clear", "sepia", "amber", "verdant", "teal", "azure", "indigo", "violet", "crimson", "black", "opalescent", "silver", "golden", "prismatic")

	ini := IniBatchRead("ini" vars.poe_version "\anoints.ini")
	settings.anoints.reforge := !Blank(check := ini.settings.reforging) ? check : 0
	settings.anoints.collapse_keywords := !Blank(check := ini.settings["collapse keywords"]) ? check : 0
	settings.anoints.cost := !Blank(check := ini.settings["cost sorting"]) ? check : "ascending"
	settings.anoints.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	If ini.settings.stock
		Try stock := json.load(ini.settings.stock)

	If stock.Count()
	{
		vars.anoints.stock := stock.Clone(), vars.anoints.stock0 := json.dump(stock)
		For index, val in vars.anoints.stock
			vars.anoints.stock_check += val
	}
	Else
	{
		For index, currency in vars.anoints.currencies
			vars.anoints.stock.Push(0)
		vars.anoints.stock0 := json.dump(vars.anoints.stock)
	}
	LLK_FontDimensions(settings.anoints.fSize, &fHeight, &fWidth), settings.anoints.fHeight := fHeight, settings.anoints.fWidth := fWidth
	vars.anoints.rings := 0
}

Anoints(cHWND := "")
{
	global vars, settings, db, json
	static toggle := 0, fSize := "", wIcons := "", wCost := V1Map(), wUnhide := "", hwnd_last := "", results := "", keyword_list := "", RGBs := "", RGBs_2 := "", and_or := V1Array(), block := V1Array(), hide := V1Map()
	__dynamic := V1Map()
	ErrorLevel := item := check := control := start := results0 := reforges := cost := ""
	longpress := v_type := input := alt_position := height := width_ascending := width_descending := width_unhide := ""
	hwnd2 := hwnd3 := hwnd_mats := xMats := yMats := wMats := hMats := skip := ""
	next := found := hwnd_keywords := xLast2 := yLast2 := wLast2 := hLast2 := hwnd0 := ""
	x1 := y1 := w1 := h1 := xN := yN := wN := hN := ""
	group_check := highlight_check := added := override := xKeywords := yKeywords := wKeywords := hKeywords := ""
	hwnd_matches := wText := match_count := and_or_check := regex := v_continue := HWNDs := xNode := ""
	yNode := wNode := hNode := xLast := yLast := wLast := hLast := xBox := ""
	yBox := wBox := hBox := xFirst := yFirst := wFirst := hFirst := xMatches := ""
	yMatches := wMatches := hMatches := xHelp := yHelp := wHelp := hHelp := hwnd4 := ""
	hwnd5 := ""
	If !RGBs
		RGBs := (vars.poe_version ? V1Array("Maroon", "990099", "CC6600", "999900", "Green", "344A00", "20367C", "4C0099", "505050", "Silver", "Silver", "Silver", "Silver") : V1Array("FFFFFF", "663300", "FF8000", "Lime", "Aqua", "Blue", "Purple", "Fuchsia", "Red", "Black", "579DC0", "Gray", "FFD700", "FFC0CB")) , RGBs_2 := (vars.poe_version ? V1Array("", "", "", "", "", "", "", "", "", "", "Lime", "Yellow", "Red") : V1Array()) , vars.anoints.keywords := V1Array()

	If !vars.anoints.dictionary
		Anoints_Dictionary()

	keywords := vars.anoints.keywords, data := vars.poe_version ? db.anoints : db.anoints[vars.anoints.rings ? "rings" : "amulets"]
	If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.anoints.main, "hide"), vars.hwnd.anoints.main := 0
		If (json.dump(vars.anoints.stock) != vars.anoints.stock0)
			ErrorLevel := EUI_Status(IniWrite, (vars.anoints.stock0 := json.dump(vars.anoints.stock)), "ini" vars.poe_version "\anoints.ini", "settings", "stock")
		Return
	}
	Else If (cHWND = "stock")
	{
		item := vars.omnikey.item
		For index, currency in vars.anoints.currencies
			If V1InStr(item.name, currency)
			{
				currency := index
				Break
			}
		If !IsNumber(currency)
			Return
		vars.anoints.stock[currency] := item.stack, LLK_ToolTip(Lang_Trans("global_ok"),,,,, "Lime")
		LLKGui.Control("Text", vars.hwnd.anoints[currency "_text"], " " vars.anoints.stock[currency])
		LLKGui.Control("MoveDraw", vars.hwnd.anoints[currency "_text"])
	}
	Else If V1InStr(cHWND, "stock")
	{
		currency := LLK_HasVal(vars.hwnd.anoints, vars.general.cMouse), currency := V1InStr(currency, "_") ? V1SubStr(currency, 1, V1InStr(currency, "_") - 1) : currency
		vars.anoints.stock[currency] += (V1InStr(cHWND, "+") ? 1 : -1), vars.anoints.stock[currency] := (vars.anoints.stock[currency] < 0 ? (settings.general.dev ? 100 : 0) : vars.anoints.stock[currency])
		LLKGui.Control("Text", vars.hwnd.anoints[currency "_text"], " " vars.anoints.stock[currency])
		LLKGui.Control("MoveDraw", vars.hwnd.anoints[currency "_text"])
	}
	Else If cHWND
	{
		check := LLK_HasVal(vars.hwnd.anoints, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), start := A_TickCount
		If (check = "search") || (check = "nodes_cost") || V1InStr("reforge, rings", check) && (keywords.Count() + and_or.Count() + block.Count() + results.Count())
		{
			settings.anoints.collapse_matches := 0, vars.anoints.rings := (check = "rings") ? !vars.anoints.rings : vars.anoints.rings
			If (check = "rings")
				data := db.anoints[vars.anoints.rings ? "rings" : "amulets"]

			If (check = "nodes_cost")
			{
				results0 := V1Map(), results := V1Array()
				ErrorLevel := EUI_Status(IniWrite, (settings.anoints.cost := (settings.anoints.cost = "ascending" ? "descending" : "ascending")), "ini" vars.poe_version "\anoints.ini", "settings", "cost sorting")
			}
			Else If (check = "reforge")
			{
				results0 := V1Map(), results := V1Array()
				ErrorLevel := EUI_Status(IniWrite, (settings.anoints.reforge := !settings.anoints.reforge), "ini" vars.poe_version "\anoints.ini", "settings", "reforging")
			}
			Else results0 := V1Map(), results := V1Array(), keyword_list := V1Map(), keywords := vars.anoints.keywords := V1Array(), hide := V1Map(), block := V1Array(), and_or := V1Array()

			For notable, o in data
				If ((reforges := 0) || Anoints_Check(o.recipe, &reforges))
				{
					cost := 0
					Loop Parse o.recipe, ",", " "
						cost += 3**(A_LoopField - 1)
					If (settings.anoints.cost = "ascending")
						results0[Format("{:07}", cost) " " notable] := ""
					Else results0[Format("{:07}", 9999999 - cost) " " notable] := ""
				}
			For key in results0
				results.Push(V1SubStr(key, V1InStr(key, " ") + 1))
		}
		Else If (check = "reforge")
		{
			ErrorLevel := EUI_Status(IniWrite, (settings.anoints.reforge := !settings.anoints.reforge), "ini" vars.poe_version "\anoints.ini", "settings", "reforging")
			LLKGui.Control("+c" (settings.anoints.reforge ? "Lime" : "Gray"), cHWND)
			LLKGui.Control("MoveDraw", cHWND)
			Return
		}
		Else If (check = "rings")
		{
			vars.anoints.rings := !vars.anoints.rings
			LLKGui.Control("+c" (vars.anoints.rings ? "Lime" : "Gray"), vars.hwnd.anoints.rings)
			LLKGui.Control("MoveDraw", vars.hwnd.anoints.rings)
			Return
		}
		Else If (check = "stock_reset")
		{
			If LLK_Progress(vars.hwnd.anoints.stock_reset_bar, "LButton")
			{
				For index, val in vars.anoints.currencies
					vars.anoints.stock[index] := 0, vars.anoints.stock_check := 0
			}
			Else Return

			results0 := V1Map(), results := V1Array()
		}
		Else If V1InStr(check, "collapse_")
		{
			settings.anoints["collapse_" control] := (!settings.anoints["collapse_" control] ? 1 : 0)
			If (control = "keywords")
				ErrorLevel := EUI_Status(IniWrite, settings.anoints.collapse_keywords, "ini" vars.poe_version "\anoints.ini", "settings", "collapse keywords")
		}
		Else If V1InStr(check, "keyword_")
		{
			settings.anoints.collapse_matches := 0
			While GetKeyState("LButton", "P") && !longpress
				If (A_TickCount >= start + 250)
					longpress := 1
			v_type := (vars.system.click = 1 ? (longpress ? "and_or" : "keywords") : "block"), hide := V1Map()
			If (check := LLK_HasVal(keywords, control))
				keywords.RemoveAt(check)
			Else If (check := LLK_HasVal(and_or, control))
				and_or.RemoveAt(check)
			Else If (check := LLK_HasVal(block, control))
				block.RemoveAt(check)
			Else %v_type%.Push(control)
		}
		Else If (check = "OK")
		{
			input := Trim(LLK_ControlGet(vars.hwnd.anoints.edit_matches), " ")
			If (input != vars.anoints.search_matches)
				vars.anoints.search_matches := input, vars.anoints.search_keywords := Trim(LLK_ControlGet(vars.hwnd.anoints.edit_keywords), " ,.")
			Else
			{
				input := Trim(LLK_ControlGet(vars.hwnd.anoints.edit_keywords), " ,.")
				While V1InStr(input, "  ")
					input := V1StrReplace(input, "  ", " ")
				vars.anoints.search_keywords := (StrLen(input) < 3) ? "" : input
				Anoints_Highlight()
				Return
			}
		}
		Else If V1InStr(check, "clear_")
		{
			If (control = "keywords")
			{
				LLKGui.Control("", vars.hwnd.anoints.edit_keywords, (vars.anoints.search_keywords := ""))
				Anoints_Highlight()
				Return
			}
			Else If (control = "matches") && !vars.anoints.search_matches
				Return
			Else vars.anoints.search_matches := ""
		}
		Else If (V1InStr(check, "list_"))
		{
			If (vars.system.click = 2)
				hide[control] := 1
			Else
			{
				ErrorLevel := !KeyWait("LButton")
				If vars.anoints.rings
					Return
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
				A_Clipboard := "^(" V1StrReplace(control, " ", ".") ")$"
				SendInput("^{f}")
				Sleep(100)
				SendInput("{DEL}^{v}{Enter}")
				alt_position := 1
			}
		}
		Else If (check = "nodes_reset")
			hide := V1Map()
		Else
		{
			LLK_ToolTip("no action")
			Return
		}
	}

	If LLK_StringCompare(cHWND, V1Array("stock"))
	{
		vars.anoints.stock_check := 0
		For index, stock in vars.anoints.stock
			vars.anoints.stock_check += stock

		If results.Count() || results0.Count()
			results0 := V1Map(), results := V1Array()
		Else
		{
			LLKGui.Control((vars.anoints.stock_check >= 3 ? "-" : "+") "Hidden", vars.hwnd.anoints.search)
			LLKGui.Control((vars.anoints.stock_check >= 3 ? "-" : "+") "Hidden", vars.hwnd.anoints.reforge)
			LLKGui.Control((vars.anoints.stock_check >= 3 ? "-" : "+") "Hidden", vars.hwnd.anoints.rings)
			LLKGui.Control((vars.anoints.stock_check >= 3 ? "-" : "+") "Hidden", vars.hwnd.anoints.stock_reset)
			LLKGui.Control((vars.anoints.stock_check >= 3 ? "-" : "+") "Hidden", vars.hwnd.anoints.stock_reset_bar)
			Return
		}
	}

	If (vars.hwnd.anoints.main = 0)
	{
		LLK_Overlay(hwnd_last, "show"), vars.hwnd.anoints.main := hwnd_last
		Return
	}

	toggle := !toggle, v_GUI_name := "anoints" toggle, margin := settings.anoints.fWidth//2
	hwnd_anoints := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI_name, "s" settings.anoints.fSize " cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, (margin0 := settings.anoints.fWidth), settings.anoints.fWidth)
	hwnd_old := vars.hwnd.anoints.main, vars.hwnd.anoints := V1Map("main", hwnd_anoints, "GUI_name", v_GUI_name), hwnd_last := hwnd_anoints
	v_anoints := vars.anoints, dic := vars.anoints[vars.anoints.rings ? "dictionary_rings" : "dictionary"]

	LLKGui.Font(v_GUI_name, "underline bold")
	LLKGui.Add(v_GUI_name, "Text", "Section", Lang_Trans("anoints_materials") Lang_Trans("global_colon"))
	hwnd := LLKGui.Add(v_GUI_name, "Button", "xp yp wp hp gAnoints  Default Hidden", "OK")
	hwnd1 := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1  x+" margin, "HBitmap:*" vars.pics.global.help)
	vars.hwnd.anoints.OK := hwnd, vars.hwnd.help_tooltips["anoints_materials"] := hwnd1
	LLKGui.Font(v_GUI_name, "norm")

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border gAnoints " (vars.anoints.stock_check ? "" : " Hidden"), " " Lang_Trans("global_calculate") " ")
	vars.hwnd.anoints.search := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border gAnoints  c" (settings.anoints.reforge ? "Lime" : "Gray") . (vars.anoints.stock_check ? "" : " Hidden"), " " Lang_Trans("anoints_reforging", vars.poe_version) " ")
	vars.hwnd.anoints.reforge := vars.hwnd.help_tooltips["anoints_reforging"] := hwnd
	If !vars.poe_version
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border gAnoints  c" (vars.anoints.rings ? "Lime" : "Gray") . (vars.anoints.stock_check ? "" : " Hidden"), " " Lang_Trans("anoints_rings") " ")
		vars.hwnd.anoints.rings := vars.hwnd.help_tooltips["anoints_rings"] := hwnd
	}

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border BackgroundTrans gAnoints " (vars.anoints.stock_check ? "" : " Hidden"), " " Lang_Trans("global_reset") " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack cRed Range0-500 Vertical" (vars.anoints.stock_check ? "" : " Hidden"), 0)
	vars.hwnd.anoints.stock_reset := hwnd, vars.hwnd.anoints.stock_reset_bar := vars.hwnd.help_tooltips["anoints_stock reset"] := hwnd1

	If !vars.pics.anoints.Count()
		Loop
			If !FileExist("img\GUI\anoints\" A_Index . vars.poe_version ".png")
				Break
			Else vars.pics.anoints[A_Index] := LLK_ImageCache("img\GUI\anoints\" A_Index . vars.poe_version ".png", (wIcons := (V1Round(vars.client.h*0.62) - margin0 * 2) / vars.anoints.currencies.Count() - 2))

	If (fSize != settings.anoints.fSize)
	{
		For index, val in V1Array("ascending", "descending", "unhide")
			LLK_PanelDimensions(V1Array((index < 3 ? Lang_Trans("global_cost") . Lang_Trans("global_colon") " " : "") Lang_Trans("global_" val)), settings.anoints.fSize, &%("width_" val)%, &height)
		wCost := V1Map("ascending", width_ascending, "descending", width_descending), wUnhide := width_unhide
		fSize := settings.anoints.fSize
	}

	For index, hbmBitmap in vars.pics.anoints
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "Section xs y+" margin : "ys x+0") " BackgroundTrans  -Wrap w" wIcons, " " v_anoints.stock[index])
		hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "xp+1 yp+1 wp hp  BackgroundTrans", "HBitmap:*" vars.pics.global.black_trans)
		hwnd3 := LLKGui.Add(v_GUI_name, "Pic", "xp-1 yp-1 Border ", "HBitmap:*" hbmBitmap)
		hwnd_mats := LLKGui.Add(v_GUI_name, "Text", "Disabled xp y+-1 wp h" margin*2 " Border BackgroundTrans ")
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border Background" (RGBs_2[index] ? RGBs_2[index] : "Black") " c" RGBs[index], 100)
		vars.hwnd.anoints[index "_text"] := hwnd, vars.hwnd.anoints[index] := hwnd2, vars.hwnd.anoints[index "_2"] := hwnd3
	}
	EUI_Position(ControlGetPos, &xMats, &yMats, &wMats, &hMats, hwnd_mats)

	keyword_list0 := V1Map(), keyword_list := V1Map(), wMax := xMats + wMats
	For index0, val in results
	{
		For index, keyword in keywords
			If !LLK_HasVal(data[val].stats, keyword, 1, 1)
				Continue 2

		For index, word in block
			If LLK_HasVal(data[val].stats, word, 1, 1)
				Continue 2

		If hide[val]
			Continue

		For index, stat in data[val].stats
		{
			If vars.anoints.rings
			{
				For ring_keyword in vars.anoints.dictionary_rings
					If V1InStr(stat, ring_keyword, 1)
						keyword_list0[ring_keyword] := !keyword_list0[ring_keyword] ? 0 : keyword_list0[ring_keyword] + 1
				Continue
			}

			stat := V1Split(stat, " ", " .,")
			For index, word in stat
			{
				If V1RegExMatch(V1SubStr(word, 1, 1), "[A-Z]")
				{
					If (index = skip) && !V1RegExMatch(V1SubStr(stat[index + 1], 1, 1), "[A-Z]")
						Continue
					skip := 0
					If LLK_HasVal(keywords, word,, 1) && (next := stat[index + 1]) && V1RegExMatch(V1SubStr(next, 1, 1), "[A-Z]")
						keyword_list0[word " " next] := !keyword_list0[word " " next] ? 1 : keyword_list0[word " " next] + 1, skip := index + 1
					Else If (next := stat[index + 1]) && LLK_HasVal(keywords, next,, 1)
						keyword_list0[word " " next] := !keyword_list0[word " " next] ? 1 : keyword_list0[word " " next] + 1, skip := index + 1

					If !skip
						If !dic[word]
						{
							found := 0
							For key, val in dic
								If LLK_StringCompare(word, V1Array(key))
								{
									found := 1
									If !(keywords.Count() || val > 2 || vars.anoints.rings)
										Continue
									keyword_list0[key] := (!keyword_list0[key] ? 1 : keyword_list0[key] + 1)
									Break
								}
							If !found && settings.general.dev
								Gui_MsgBox("anoints",, "not found: " word)
						}
						Else If (keywords.Count() || dic[word] > 2 || vars.anoints.rings)
							keyword_list0[word] := !keyword_list0[word] ? 1 : keyword_list0[word] + 1
				}
			}
		}
	}

	For key, val in keyword_list0
		keyword_list[9999 - val " " key] := ""

	keywords_count := 0
	If results.Count()
	{
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section xs y+" margin0 " h" settings.anoints.fHeight - 2 " w-1 Border gAnoints ", "HBitmap:*" vars.pics.global[settings.anoints.collapse_keywords ? "expand" : "collapse"])
		vars.hwnd.anoints.collapse_keywords := hwnd

		LLKGui.Font(v_GUI_name, "underline bold")
		hwnd_keywords := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " hp " (settings.anoints.collapse_keywords ? "" : " Hidden"), settings.anoints.collapse_keywords ? Lang_Trans("global_keywords") . Lang_Trans("global_colon") : "000")
		LLKGui.Font(v_GUI_name, "norm")
		EUI_Position(ControlGetPos, &xLast2, &yLast2, &wLast2, &hLast2, hwnd_keywords)

		If !settings.anoints.collapse_keywords
		{
			check := 0
			For index, keyword in keywords
			{
				If (index = 1)
				{
					hwnd0 := LLKGui.Add(v_GUI_name, "Text", "xs Section  y+" margin, Lang_Trans("anoints_statgroups") . Lang_Trans("global_colon"))
					EUI_Position(ControlGetPos, &x1, &y1, &w1, &h1, hwnd0)
				}
				If (LLK_HasVal(keywords, keyword, 1, 1, 1).Count() > 1)
					Continue

				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin/(!check ? 1 : 2) " cLime Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				EUI_Position(ControlGetPos, &xN, &yN, &wN, &hN, hwnd)
				If (xN + wN >= wMax)
				{
					LLKGui.Control("+Hidden", hwnd)
					hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x" x1 + w1 + margin - 1 " y" yN + hN + margin/2 - 1 " cLime Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				}
				vars.hwnd.anoints["keyword_" keyword] := hwnd, keywords_count += 1, check := 1
			}

			For index, keyword in and_or
			{
				If (index = 1)
				{
					hwnd0 := LLKGui.Add(v_GUI_name, "Text", "Section x" margin0 "  y+" margin/2, Lang_Trans("anoints_statgroups", 2) . Lang_Trans("global_colon"))
					EUI_Position(ControlGetPos, &x1, &y1, &w1, &h1, hwnd0)
				}

				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin/(index = 1 ? 1 : 2) " cYellow Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				EUI_Position(ControlGetPos, &xN, &yN, &wN, &hN, hwnd)
				If (xN + wN >= wMax)
				{
					LLKGui.Control("+Hidden", hwnd)
					hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x" x1 + w1 + margin - 1 " y" yN + hN + margin/2 - 1 " cYellow Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				}
				vars.hwnd.anoints["keyword_" keyword] := hwnd, keywords_count += 1, check := 1
			}

			For index, keyword in block
			{
				If (index = 1)
				{
					hwnd0 := LLKGui.Add(v_GUI_name, "Text", "Section x" margin0 "  y+" margin/2, Lang_Trans("anoints_statgroups", 3) . Lang_Trans("global_colon"))
					EUI_Position(ControlGetPos, &x1, &y1, &w1, &h1, hwnd0)
				}

				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin/(index = 1 ? 1 : 2) " cRed Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				EUI_Position(ControlGetPos, &xN, &yN, &wN, &hN, hwnd)
				If (xN + wN >= wMax)
				{
					LLKGui.Control("+Hidden", hwnd)
					hwnd := LLKGui.Add(v_GUI_name, "Text", "Section x" x1 + w1 + margin - 1 " y" yN + hN + margin/2 - 1 " cRed Border Center BackgroundTrans gAnoints ", " " LLK_StringCase(keyword) " ")
				}
				vars.hwnd.anoints["keyword_" keyword] := hwnd, keywords_count += 1, check := 1
			}
			EUI_Position(ControlGetPos, &xLast2, &yLast2, &wLast2, &hLast2, hwnd)
		}
	}

	If !settings.anoints.collapse_keywords
	{
		If (keyword_list.Count() > 1)
			For key in keyword_list
			{
				key := V1SubStr(key, V1InStr(key, " ") + 1), group_check := 0
				For i, keyword in keywords
					If V1InStr(keyword, key, 1)
						Continue 2
					Else If V1InStr(key, keyword, 1)
						group_check := 100

				If LLK_HasVal(and_or, key,, 1)
					Continue
				highlight_check := 0
				Loop Parse vars.anoints.search_keywords, " ", " .,"
					If (StrLen(A_LoopField) >= 3) && V1InStr(key, A_LoopField)
					{
						highlight_check := 100
						Break
					}

				hwnd := LLKGui.Add(v_GUI_name, "Text", (!added ? "Section x" margin0 " y+" margin : "ys x+" margin/2) " gAnoints Border Center BackgroundTrans " (LLK_Haskey(block, key) ? " cRed" : ""), " " LLK_StringCase(key) " ")
				EUI_Position(ControlGetPos, &xLast2, &yLast2, &wLast2, &hLast2, hwnd)
				override := 0
				If (xLast2 + wLast2 >= wMax)
				{
					LLKGui.Control("+Hidden", hwnd)
					hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs y+" margin/2 " gAnoints Border Center BackgroundTrans " (LLK_Haskey(block, key) ? " cRed" : ""), " " LLK_StringCase(key) " ")
				}
				hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack  c" (highlight_check ? "404080" : "006600"), Max(highlight_check, group_check))
				vars.hwnd.anoints["keyword_" key] := hwnd, vars.hwnd.anoints["keywordbar_" key] := hwnd2, added := 1, keywords_count += 1
				EUI_Position(ControlGetPos, &xLast2, &yLast2, &wLast2, &hLast2, hwnd)
			}

		If results.Count()
		{
			EUI_Position(ControlGetPos, &xKeywords, &yKeywords, &wKeywords, &hKeywords, hwnd_keywords)
			LLKGui.Font(v_GUI_name, "underline bold")
			LLKGui.Add(v_GUI_name, "Text", "x" xKeywords - 1 " y" yKeywords - 1 " h" settings.anoints.fHeight, Lang_Trans("global_keywords") " (" keywords_count ")" Lang_Trans("global_colon"))
			hwnd := LLKGui.Add(v_GUI_name, "Pic", "yp x+" margin " hp w-1 ", "HBitmap:*" vars.pics.global.help)
			vars.hwnd.help_tooltips["anoints_keywords"] := hwnd
			LLKGui.Font(v_GUI_name, "norm s" settings.anoints.fSize - 4)
			hwnd := LLKGui.Add(v_GUI_name, "Edit", "yp x+" margin " hp  cBlack w" settings.anoints.fWidth * 15, vars.anoints.search_keywords)
			hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "yp x+-1 hp-2 w-1 Border  gAnoints", "HBitmap:*" vars.pics.global.close)
			vars.hwnd.anoints.edit_keywords := hwnd, vars.hwnd.anoints.clear_keywords := hwnd2
			LLKGui.Font(v_GUI_name, "s" settings.anoints.fSize)
		}
	}

	If results.Count()
	{
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section x" margin0 " y" yLast2 + hLast2 - 1 + margin0 " h" settings.anoints.fHeight - 2 " w-1 Border gAnoints ", "HBitmap:*" vars.pics.global[settings.anoints.collapse_matches ? "expand" : "collapse"])
		vars.hwnd.anoints.collapse_matches := hwnd

		LLKGui.Font(v_GUI_name, "underline bold")
		hwnd_matches := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " hp " (settings.anoints.collapse_matches ? "" : " Hidden"), settings.anoints.collapse_matches ? Lang_Trans("global_matches") . Lang_Trans("global_colon") : "000")
		LLKGui.Font(v_GUI_name, "norm")

		If !settings.anoints.collapse_matches
		{
			added := 0, wText := wMax - margin0 - margin*2 - 2, match_count := 0
			For index0, val in results
			{
				For index, keyword in keywords
					If !LLK_HasVal(data[val].stats, keyword, 1, 1)
						Continue 2

				If and_or.Count()
				{
					and_or_check := 0
					For index, word in and_or
						and_or_check += (LLK_HasVal(data[val].stats, word, 1, 1) ? 1 : 0)
					If !and_or_check
						Continue
				}

				For index, word in block
					If LLK_HasVal(data[val].stats, word, 1, 1)
						Continue 2

				If hide[val]
					Continue

				If vars.anoints.search_matches
				{
					regex := 0
					For index, stat in data[val].stats
						If V1RegExMatch(stat, "i)" vars.anoints.search_matches)
							regex += 1
					If !regex
						Continue
				}

				match_count += 1
				If v_continue
					Continue

				reforges := 0, Anoints_Check(data[val].recipe, &reforges), HWNDs := 0
				Loop Parse data[val].recipe, ",", " "
				{
					LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? (!added ? "Section xs x" margin0 + margin : "xs y+" margin) " HWNDhwnd" (HWNDs += 1) : "yp x+-1 HWNDhwnd" (HWNDs += 1)) " BackgroundTrans Border w" settings.anoints.fHeight * 0.66 " h" settings.anoints.fHeight - 2, "", __dynamic)
					LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border Background" (RGBs_2[A_LoopField] ? RGBs_2[A_LoopField] : "Black") " c" RGBs[A_LoopField] " HWNDhwnd" (HWNDs += 1), 100, __dynamic)
				}
				LLKGui.Add(v_GUI_name, "Text", "yp x+" margin " cFFCC99 HWNDhwnd" (HWNDs += 1), (IsNumber(val) ? "" : LLK_StringCase(val)) . (reforges ? " (" reforges ")" : ""), __dynamic)
				EUI_Position(ControlGetPos, &xNode, &yNode, &wNode, &hNode, hwnd1)
				For index, stat in data[val].stats
					LLKGui.Add(v_Gui_name, "Text", "HWNDhwnd" (HWNDs += 1) " x" xNode " y" (index = 1 ? yNode + hNode : "+0") " w" wText, LLK_StringCase(stat), __dynamic)
				EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, __dynamic["hwnd" HWNDs])
				LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans gAnoints HWNDhwnd" (hwnds += 1) " Border x" margin0 " y" yNode - margin " w" wText + margin*2 + 1 " h" yLast + hLast - yNode + margin*2, "", __dynamic)

				EUI_Position(ControlGetPos, &xBox, &yBox, &wBox, &hBox, __dynamic["hwnd" HWNDs])
				If (yBox + hBox >= vars.monitor.h - margin0)
				{
					Loop HWNDs
						LLKGui.Control("+Hidden", __dynamic["hwnd" A_Index])
					v_continue := 1
					Continue
				}
				vars.hwnd.anoints["list_" val] := __dynamic["hwnd" HWNDs]
				If !added
					EUI_Position(ControlGetPos, &xFirst, &yFirst, &wFirst, &hFirst, hwnd)
				added := 1
			}
			EUI_Position(ControlGetPos, &xMatches, &yMatches, &wMatches, &hMatches, hwnd_matches)
			LLKGui.Font(v_GUI_name, "underline bold")
			LLKGui.Add(v_GUI_name, "Text", "x" xMatches - 1 " y" yMatches - 1 " h" settings.anoints.fHeight, Lang_Trans("global_matches") " (" match_count ")" Lang_Trans("global_colon"))
			LLKGui.Font(v_GUI_name, "norm")

			hwnd := LLKGui.Add(v_GUI_name, "Pic", "yp hp w-1  x+" margin, "HBitmap:*" vars.pics.global.help)
			LLKGui.Font(v_GUI_name, "norm s" settings.anoints.fSize - 4)
			EUI_Position(ControlGetPos, &xHelp, &yHelp, &wHelp, &hHelp, hwnd)
			hwnd2 := LLKGui.Add(v_GUI_name, "Edit", "yp x+" margin " hp  cBlack w" wMax - (hHelp - 1) - (xHelp + wHelp + margin) - (wCost[settings.anoints.cost] + margin) - (hide.Count() ? wUnhide + margin : 0), vars.anoints.search_matches)
			hwnd3 := LLKGui.Add(v_GUI_name, "Pic", "yp x+-1 hp-2 w-1 Border  gAnoints", "HBitmap:*" vars.pics.global.close)
			LLKGui.Font(v_GUI_name, "s" settings.anoints.fSize)
			hwnd4 := LLKGui.Add(v_GUI_name, "Text", "yp x+" margin " hp gAnoints Border  w" wCost[settings.anoints.cost], " " Lang_Trans("global_cost") . Lang_Trans("global_colon") " " Lang_Trans("global_" settings.anoints.cost) " ")
			hwnd5 := LLKGui.Add(v_GUI_name, "Text", "yp x+" margin " hp gAnoints Border  w" wUnhide . (hide.Count() ? "" : " Hidden"), " " Lang_Trans("global_unhide") " ")

			vars.hwnd.help_tooltips["anoints_matches"] := hwnd, vars.hwnd.anoints.edit_matches := hwnd2, vars.hwnd.anoints.clear_matches := hwnd3
			vars.hwnd.anoints.nodes_cost := vars.hwnd.help_tooltips["anoints_sort"] := hwnd4, vars.hwnd.anoints.nodes_reset := hwnd5
		}
	}
	EUI_Status(ControlFocus, vars.hwnd.anoints.search)
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x + (alt_position ? 0 : V1Round(vars.client.h*0.62)) " y" vars.monitor.y " w" wMax + margin0 . (v_continue ? " h" vars.monitor.h - 2 : ""))
	LLK_Overlay(hwnd_anoints, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	A_Clipboard := json.dump(keyword_list,, "  ")
}

Anoints_Check(recipe, &reforges)
{
	global vars, settings

	stock := vars.anoints.stock.Clone()
	For index, currency in V1Split(recipe, ",", " ")
	{
		While settings.anoints.reforge && !stock[currency] && (!vars.poe_version && currency != 14 || vars.poe_version && currency < 11)
		{
			While (stock[currency - 1] < 3)
				If (stock[currency - 2] < 3)
					Break 2
				Else stock[currency - 1] += 1, stock[currency - 2] -= 3, reforges += 1
			stock[currency] += 1, stock[currency - 1] -= 3, reforges += 1
		}
		If !stock[currency]
			Return
		Else stock[currency] -= 1
	}
	Return 1
}

Anoints_Dictionary()
{
	global vars, settings, db

	check := count := keyword := ""
	DB_Load("anoints"), vars.anoints.dictionary := V1Map(), data := vars.poe_version ? db.anoints : db.anoints.amulets
	For anoint, o in data
		For index, stat in o.stats
			Loop Parse stat, " ", ",."
				If V1RegExMatch(V1SubStr(A_LoopField, 1, 1), "[A-Z]")
					vars.anoints.dictionary[A_LoopField] := 1

	remove := V1Array(), dic_copy := vars.anoints.dictionary.Clone()
	For key0 in vars.anoints.dictionary
		If !V1InStr(key0, "/")
			For key in dic_copy
				If !V1InStr(key0, "-") && (key != key0) && LLK_StringCompare(key0, V1Array(key))
					vars.anoints.dictionary[key "/" key0] := 1, remove.Push(key), remove.Push(key0)
	For index, key in remove
		vars.anoints.dictionary.Delete(key)

	remove := V1Array()
	For key, val in vars.anoints.dictionary
		If (check := V1InStr(key, "/"))
			vars.anoints.dictionary[V1SubStr(key, 1, check - 1)] := 1, remove.Push(key)
	For index, val in remove
		vars.anoints.dictionary.Delete(val)

	dictionary0 := V1Map()
	For key in vars.anoints.dictionary
		For anoint, o in data
			For index, stat in o.stats
			{
				count := 0
				While V1InStr(stat, key, 1,, count + 1)
					count += 1
				dictionary0[key] := !dictionary0[key] ? count : dictionary0[key] + count
			}
	vars.anoints.dictionary := dictionary0.Clone()

	If vars.poe_version
		Return

	vars.anoints.dictionary_rings := V1Map(), data := db.anoints.rings
	For index, o in data
		For index, stat in o.stats
			If (check := V1RegExMatch(stat, "i)your\s.*\stowers"))
				keyword := V1SubStr(stat, check + 5), keyword := V1SubStr(keyword, 1, V1InStr(keyword, "towers") - 2), vars.anoints.dictionary_rings[keyword] := 1
}

Anoints_Highlight()
{
	global vars, settings

	search := group_check := ""
	For key, hwnd in vars.hwnd.anoints
		If V1InStr(key, "keywordbar_")
		{
			search := group_check := 0, key := V1SubStr(key, V1InStr(key, "_") + 1)
			If LLK_HasVal(vars.anoints.keywords, key,, 1)
				Continue
			Loop Parse vars.anoints.search_keywords, " "
				If (StrLen(A_LoopField) >= 3) && V1InStr(key, A_LoopField)
				{
					search := 100
					Break
				}

			If !search
				For i, keyword in vars.anoints.keywords
					If (key != keyword) && V1InStr(key, keyword, 1)
						group_check := 100
			LLKGui.Control("+c" (search ? "404080" : "006600"), hwnd)
			LLKGui.Control("", hwnd, Max(search, group_check))
		}
}
