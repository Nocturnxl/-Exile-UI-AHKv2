Init_exchange()
{
	global vars, settings, json

	ErrorLevel := check := font_height := font_width := ini2 := date := time := v_object := ""
	object_new := target_key := ""
	If FileExist("ini" vars.poe_version "\exchange.ini") ;delete file with incorrect/placeholder name
		ErrorLevel := EUI_Status(FileDelete, "ini" vars.poe_version "\exchange.ini")

	If !FileExist("ini" vars.poe_version "\vaal street.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\vaal street.ini", "settings")

	If !IsObject(vars.exchange)
		vars.exchange := V1Map("date", 0, "inventory", 0, "multiplier", 1, "ratio_lock", 0, "transactions", V1Map()), vars.pics.exchange := V1Map(), vars.pics.exchange_trades := V1Map()

	If !IsObject(settings.exchange)
		settings.exchange := V1Map()
	If !IsObject(settings.async)
		settings.async := V1Map()

	ini := IniBatchRead("ini" vars.poe_version "\vaal street.ini")
	settings.exchange.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.exchange.fSize, &font_height, &font_width), settings.exchange.fWidth := font_width, settings.exchange.fHeight := font_height
	settings.exchange.graphs := !Blank(check := ini.settings["show graphs"]) ? check : 0
	settings.exchange.chaos_div := !Blank(check := ini.settings["chaos-div ratio"]) ? check : ""
	settings.exchange.exalt_div := !Blank(check := ini.settings["exalt-div ratio"]) ? check : ""

	settings.async.fSize := !Blank(check := ini["settings async trade"]["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.async.fSize, &font_height, &font_width), settings.async.fWidth := font_width, settings.async.fHeight := font_height
	settings.async.fSize2 := settings.async.fSize - 2
	LLK_FontDimensions(settings.async.fSize2, &font_height, &font_width), settings.async.fWidth2 := font_width, settings.async.fHeight2 := font_height
	settings.async.sorting_sell := !Blank(check := ini["settings async trade"]["sorting (sell)"]) ? check : ""
	settings.async.sorting_buy := !Blank(check := ini["settings async trade"]["sorting (buy)"]) ? check : "age"
	settings.async.filter_sell := ""
	settings.async.filter_buy := !Blank(check := ini["settings async trade"]["filter (buy)"]) ? check : "all"
	settings.async.show_name := !Blank(check := ini["settings async trade"]["show full name"]) ? check : 0
	settings.async.minchange := !Blank(check := ini["settings async trade"]["minimum price change"]) ? check : 10
	settings.async.logview := "default"
	settings.async.logweek := (!settings.async.logweek ? 1 : settings.async.logweek)

	If !IsObject(vars.async)
		vars.async := V1Map("dIcon", settings.async.fHeight * 2 - 4), vars.pics.async := V1Map()
	vars.async.currencies := V1Map("chaos", "chaos", "exalted", "exalted", "transmut", "transmute", "aug", "aug", "regal", "regal")

	If FileExist("ini" vars.poe_version "\vaal street log.ini")
	{
		ini2 := IniBatchRead("ini" vars.poe_version "\vaal street log.ini"), vars.exchange.transactions := V1Map()
		For key, val in ini2
		{
			date := V1SubStr(key, 1, V1InStr(key, ",") - 1), time := V1SubStr(key, V1InStr(key, ",") + 2)
			If !IsObject(vars.exchange.transactions[date])
				vars.exchange.transactions[date] := V1Array()

			v_object := json.Load(val.transaction), v_object.time := time
			vars.exchange.transactions[date].Push(v_object)
		}
	}

	If FileExist("ini" vars.poe_version "\async trade.ini")
	{
		ini2 := IniBatchRead("ini" vars.poe_version "\async trade.ini")
		For key, v_object in ini2
		{
			If !v_object.league
				Continue
			object_new := V1Map("prices", V1Array(), "timestamp", V1SubStr(key, 1, V1InStr(key, " ") - 1), "name", V1SubStr(key, V1InStr(key, " ") + 1))
			For key1, val in v_object
				If V1InStr(key1, "price ")
					object_new.prices.Push(V1Split(V1SubStr(key1, V1InStr(key1, " ") + 1) " " val, " "))
				Else If (key1 = "clipboard")
					object_new.clipboard := LLK_StringReplace(val, V1Array(V1Array("--------", "|"), V1Array("(r)(n)(r)(n)", "(r)(n)"), V1Array("(r)", "`r"), V1Array("(n)", "`n")))
				Else If (key1 != "type")
					object_new[key1] := val

			If !IsObject(vars.async[v_object.league])
				vars.async[v_object.league] := V1Map("buy", V1Map(), "sell", V1Map(), "sold", V1Map())
			If (target_key := v_object.sold)
			{
				If (target_key = 1)
					target_key := object_new.prices[object_new.prices.MaxIndex()].1, object_new.sold := target_key
				vars.async[v_object.league].sold[target_key " " object_new.name] := object_new
			}
			Else vars.async[v_object.league][v_object.type][key] := object_new
		}
	}
}

AsyncTrade(cHWND := "", v_hotkey := "")
{
	global vars, settings
	static toggle := 0, fSize := "", listings := ""

	check := hwnd := ErrorLevel := mode := input := target := target_key := clip := ""
	regex := font_height := font_width := hwnd1 := unavailable := hwnd2 := filters := color := ""
	filter := elapsed := prefix := name := price := elapsed0 := elapsed1 := currency := ""
	currency0 := handle_price := xIcon := yIcon := wIcon := hIcon := itembase := label := ""
	age_same := handle_age := handle_agetotal := ""
	check := LLK_HasVal(vars.hwnd.async, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), league := settings.general.league.1 " " settings.general.league[(vars.poe_version ? 3 : 4)]
	If !IsObject(vars.async[league])
		vars.async[league] := V1Map("buy", V1Map(), "sell", V1Map(), "sold", V1Map())

	If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.async.main, "destroy")
		vars.hwnd.async := ""
		Return
	}
	Else If (cHWND = "hide")
	{
		LLK_Overlay(vars.hwnd.async.main, "hide"), hwnd := vars.hwnd.async.main, vars.hwnd.async.main := ""
		ErrorLevel := !KeyWait("ALT")
		vars.hwnd.async.main := hwnd, LLK_Overlay(vars.hwnd.async.main, "show")
		Return
	}
	Else If V1RegExMatch(cHWND, "i)buy|sell")
		vars.async.mode := cHWND
	Else If (check = "clear_list")
		If LLK_Progress(vars.hwnd.async.clear_list_bar, "LButton")
		{
			For key in vars.async[league][vars.async.mode]
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\async trade.ini", key)
			vars.async[league][vars.async.mode] := V1Map()
		}
		Else Return
	Else If V1InStr(check, "sort_")
	{
		ErrorLevel := !KeyWait("LButton")
		mode := vars.async.mode
		input := (settings.async["sorting_" mode] = "price" && V1InStr(control, "price") ? "price_asc" : (settings.async["sorting_" mode] = "price_asc" && V1InStr(control, "price") ? "price" : V1StrReplace(control, "|")))
		input := V1StrReplace(input, "agetotal")
		ErrorLevel := EUI_Status(IniWrite, (settings.async["sorting_" mode] := input), "ini" vars.poe_version "\vaal street.ini", "settings async trade", "sorting (" mode ")")
	}
	Else If V1InStr(check, "listing_")
	{
		If LLK_Progress(vars.hwnd.async[check "_bar"], "RButton")
		{
			target := listings[control].timestamp " " listings[control].name
			vars.async[league][vars.async.mode].Delete(target)
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\async trade.ini", target)
		}
		Else If (vars.system.click = 2) || (vars.system.click = 1 && vars.async.mode = "buy")
			Return
		Else
		{
			LLKGui.Control("+cLime", vars.hwnd.async[check "_bar"])
			If LLK_Progress(vars.hwnd.async[check "_bar"], "LButton")
			{
				target := listings[control].timestamp " " listings[control].name
				ErrorLevel := EUI_Status(IniWrite, (target_key := A_NowUTC), "ini" vars.poe_version "\async trade.ini", target, "sold")
				vars.async[league].sold[target_key " " listings[control].name] := LLK_CloneObject(vars.async[league].sell[target])
				vars.async[league].sold[target_key " " listings[control].name].sold := target_key, clip := vars.async[league].sold[target_key " " listings[control].name].clipboard
				vars.async[league].sold[target_key " " listings[control].name].clipboard := LLK_StringReplace(clip, V1Array(V1Array("--------", "|"), V1Array("(r)(n)(r)(n)", "(r)(n)"), V1Array("(r)", "`r"), V1Array("(n)", "`n")))
				vars.async[league].sell.Delete(target)
			}
			Else
			{
				LLKGui.Control("+cRed", vars.hwnd.async[check "_bar"])
				target := listings[control]
				If (target.itembase = Lang_Trans("items_merc_warrant"))
					regex := "`"" LLK_StringReplace(target.name, V1Array(V1Array(" (", "`" `""), V1Array(")", "`"")))
				Else regex := (target.rarity = "magic" ? "`"" V1StrReplace(target.name, target.itembase, ".*") "`"" : "`"" target.name "`""), regex := V1StrReplace(V1StrReplace(regex, ".* ", ".*"), " .*", ".*")

				regex := regex " `"" target.prices[target.prices.MaxIndex()].2 " " target.prices[target.prices.MaxIndex()].3 "`""
				For v_string, replace in V1Map("perfect-", "p.*-", "greater-", "g.*-", "(", ".", ")", ".")
					regex := V1StrReplace(regex, v_string, replace)
				A_Clipboard := "", A_Clipboard := regex
				ErrorLevel := !ClipWait(0.1)
				ErrorLevel := !KeyWait("LButton")
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
				If ErrorLevel
					Return
				SendInput("^{f}")
				Sleep(100)
				SendInput("^{a}^{v}")
				Return
			}
		}
	}
	Else If (check = "league_select")
	{
		ErrorLevel := !KeyWait("LButton")
		Settings_menu("general")
		Return
	}
	Else If (check = "logs_open")
	{
		ErrorLevel := !KeyWait("LButton")
		AsyncTradeLogs()
		AsyncTrade("close")
		Return
	}
	Else If V1InStr(check, "filter_")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := EUI_Status(IniWrite, (settings.async["filter_" vars.async.mode] := control), "ini" vars.poe_version "\vaal street.ini", "settings async trade", "filter (" vars.async.mode ")")
	}
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton", "P")
		{
			If (control = "reset")
				settings.async.fSize := settings.general.fSize
			Else settings.async.fSize += (control = "plus" ? 1 : (control = "minus" && settings.async.fSize > 6 ? -1 : 0))
			LLKGui.Control("Text", vars.hwnd.async.font_reset, settings.async.fSize)
			Sleep(150)
		}
		ErrorLevel := EUI_Status(IniWrite, settings.async.fSize, "ini" vars.poe_version "\vaal street.ini", "settings async trade", "font-size")
		LLK_FontDimensions(settings.async.fSize, &font_height, &font_width), settings.async.fWidth := font_width, settings.async.fHeight := font_height, vars.async.dIcon := 2*font_height - 4
		LLK_FontDimensions((settings.async.fSize2 := settings.async.fSize - 2), &font_height, &font_width), settings.async.fWidth2 := font_width, settings.async.fHeight2 := font_height
	}
	Else If cHWND
	{
		LLK_ToolTip("no action")
		Return
	}

	If (fSize != settings.async.fSize)
	{
		For key, HBitmap in vars.pics.async
			DeleteObject(HBitmap)
		vars.pics.async := V1Map(), fSize := settings.async.fSize
	}

	toggle := !toggle, v_GUI_name := "async" toggle, margin := settings.async.fWidth//2, listings0 := V1Map(), listings := V1Array(), mode := vars.async.mode, league := settings.general.league.1 " " settings.general.league[vars.poe_version ? 3 : 4]
	hwnd_async := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ", "LLK-UI: async trade")
	LLKGui.Font(v_GUI_name, "s" settings.async.fSize " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI_name, margin, margin)
	LLKGui.Color(v_GUI_name, "Black")

	hwnd_old := vars.hwnd.async.main, vars.hwnd.async := V1Map("main", hwnd_async)
	LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans", Lang_Trans("global_font") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+0 gAsyncTrade Border Center  w" settings.async.fWidth*2, "–")
	vars.hwnd.async.font_minus := hwnd, vars.hwnd.help_tooltips["async_font-size"] := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.async.fwidth / 4 " gAsyncTrade Border Center ", " " settings.async.fSize " ")
	vars.hwnd.async.font_reset := hwnd, vars.hwnd.help_tooltips["async_font-size|"] := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys wp x+" settings.async.fwidth / 4 " gAsyncTrade Border Center  w" settings.async.fWidth*2, "+")
	vars.hwnd.async.font_plus := hwnd, vars.hwnd.help_tooltips["async_font-size||"] := hwnd

	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys cAqua Border gAsyncTrade ", " " Lang_Trans("global_league_" settings.general.league.1) " " Lang_Trans("global_league_" settings.general.league[vars.poe_version ? 3 : 4]) " ")
	vars.hwnd.async.league_select := hwnd
	If (vars.async[league].buy.Count() + vars.async[league].sold.Count())
	{
		hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys Border gAsyncTrade ", " " Lang_Trans("async_openlogs") " ")
		vars.hwnd.async.logs_open := hwnd1
	}

	sorting := settings.async["sorting_" mode]
	If V1InStr(sorting, "price")
	{
		Economy_Update()
		If (vars.economy.currency.timestamp.2 = "failed")
			unavailable := 1, sorting := settings.async["sorting_" mode] := ""
	}

	If unavailable
	{
		LLKGui.Font(v_GUI_name, "s" settings.async.fSize2)
		LLKGui.Add(v_GUI_name, "Text", "Section xs cFF8000", Lang_Trans("async_pricefailed"))
		LLKGui.Add(v_GUI_name, "Text", "Section xs cFF8000", Lang_Trans("async_pricefailed", 2))
		LLKGui.Font(v_GUI_name, "s" settings.async.fSize)
	}

	LLKGui.Font(v_GUI_name, "bold underline")
	LLKGui.Add(v_GUI_name, "Text", "Section xs", Lang_Trans("async_listheader", (mode = "buy" ? 2 : 1)))
	LLKGui.Font(v_GUI_name, "norm")
	hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1 ", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["async_list " vars.async.mode] := hwnd

	If vars.async[league][mode].Count()
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans gAsyncTrade ", " " Lang_Trans("global_clear") " ")
		hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cRed Vertical Range0-500 ", 0)
		vars.hwnd.async.clear_list := hwnd, vars.hwnd.async.clear_list_bar := vars.hwnd.help_tooltips["async_list clear"] := hwnd2
	}

	If !IsObject(vars.async[league])
		vars.async[league] := V1Map("buy", V1Map(), "sell", V1Map())

	If (mode = "buy") && vars.async[league][mode].Count()
	{
		LLKGui.Font(v_GUI_name, "s" settings.async.fSize2)
		LLKGui.Add(v_GUI_name, "Text", "Section xs", Lang_Trans("global_filter") . Lang_Trans("global_colon"))
		filters := V1Array("m", "m", "m", "h")
		For index, val in V1Array(5, 10, 15, 24)
		{
			color := (settings.async.filter_buy = val "|" filters[index] ? "Lime" : "White")
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border  gAsyncTrade c" color, " " val . V1SubStr(Lang_Trans("global_timeunits", (index = 4 ? 4 : 2)), 1, 1) " ")
			vars.hwnd.async["filter_" val "|" filters[index]] := hwnd
		}
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border  gAsyncTrade c" (settings.async.filter_buy = "all" ? "Lime" : "White"), " " Lang_Trans("global_all") " ")
		vars.hwnd.async["filter_all"] := hwnd
		LLKGui.Font(v_GUI_name, "s" settings.async.fSize)
	}

	dIcon := vars.async.dIcon, filter := settings.async["filter_" mode], filter := (filter = "all" ? filter : V1Split(filter, "|"))
	If !vars.async[league][mode].Count()
		LLKGui.Add(v_GUI_name, "Text", "Section xs", Lang_Trans("async_nolist", (mode = "buy" ? 2 : 1)))
	Else
	{
		For kLog, v_object in vars.async[league][mode]
		{
			If v_object.sold
				Continue
			If (mode = "buy") && (filter != "all")
			{
				elapsed := LLK_TimeElapsed(v_object.timestamp, filter.2)
				If (elapsed > filter.1)
					Continue
			}
			If V1InStr(sorting, "price")
				prefix := Format("{:012}", V1StrReplace(V1Round(v_object.prices[v_object.prices.MaxIndex()].2 * vars.economy.currency[v_object.prices[v_object.prices.MaxIndex()].3], 2), "."))
			Else If (sorting = "age")
				prefix := v_object.prices[v_object.prices.MaxIndex()].1
			key := (prefix ? prefix " " : "") . v_object.timestamp " " v_object.name, listings0[key] := v_object
		}

		For key, v_object in listings0
			If !(mode = "buy" && sorting = "age") && V1RegExMatch(settings.async["sorting_" mode], "price_asc|^age") || !settings.async["sorting_" mode]
				listings.Push(v_object)
			Else listings.InsertAt(1, v_object)

		For iListing, v_object in listings
		{
			name := v_object.name, price := v_object.prices[v_object.prices.MaxIndex()]
			elapsed0 := LLK_TimeSince(v_object.timestamp, A_NowUTC), elapsed1 := LLK_TimeSince(price.1, A_NowUTC)
			currency := currency0 := price.3, price := price.2

			For key, val in vars.async.currencies
				If V1InStr(currency, key)
				{
					currency := val
					Break
				}
			color := (v_object.rarity = "rare" ? "FFE155" : (v_object.rarity = "unique" ? "FF8111" : (v_object.rarity = "magic" ? "7B98FF" : "White")))

			LLKGui.Font(v_GUI_name, "bold s" settings.async.fSize2)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans gAsyncTrade Right  xs w" dIcon " h" dIcon, (V1InStr(currency0, "greater-") ? "ii" : (V1InStr(currency0, "perfect-") ? "iii" : "")))
			vars.hwnd.async["sort_price" handle_price] := hwnd, handle_price .= "|"
			EUI_Position(ControlGetPos, &xIcon, &yIcon, &wIcon, &hIcon, hwnd)

			If (mode = "sell") && (yIcon + hIcon >= vars.monitor.h) || (mode = "buy") && (yIcon + hIcon >= vars.client.h * 0.7)
			{
				LLKGui.Control("+Hidden", hwnd)
				Break
			}

			LLKGui.Add(v_GUI_name, "Text", "xp wp BackgroundTrans Right y+-" settings.async.fHeight2 - 3 . (V1InStr(sorting, "price") ? " cLime" : ""), price)
			LLKGui.Font(v_GUI_name, "norm s" settings.async.fSize)

			If !vars.pics.async[currency]
				vars.pics.async[currency] := LLK_ImageCache("img\GUI\currency\" currency . vars.poe_version ".png",, dIcon)
			LLKGui.Add(v_GUI_name, "Pic", "x" xIcon " y" yIcon, "HBitmap:*" vars.pics.async[currency])

			hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled yp x+0 BackgroundBlack cRed Vertical Range0-500  w" margin*2 " h" dIcon, 0)
			vars.hwnd.async["listing_" iListing "_bar"] := hwnd

			If v_object.itembase && (v_object.rarity != "normal")
				itembase := (!V1RegExMatch(v_object.rarity, "i)magic|unique") || v_object.rarity = "unique" && settings.async.show_name ? " | " (v_object.itembase) : "")
			Else itembase := ""
			label := (!settings.async.show_name && v_object.rarity != "unique" ? LLK_StringCase(v_object.itembase ? v_object.itembase : name) : name . itembase)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys xp+" margin*2 " gAsyncTrade BackgroundTrans  c" color, label)
			vars.hwnd.async["listing_" iListing] := hwnd

			age_same := (elapsed0 = elapsed1 ? 1 : 0)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xp gAsyncTrade  y+0" (sorting = "age" || !sorting && age_same ? " cLime" : ""), elapsed1)
			vars.hwnd.async["sort_age" handle_age] := hwnd, handle_age .= "|"
			If !age_same
			{
				LLKGui.Add(v_GUI_name, "Text", "yp x+0", "  |  ")
				hwnd := LLKGui.Add(v_GUI_name, "Text", "yp gAsyncTrade  x+0" (!sorting ? " cLime" : ""), elapsed0)
				vars.hwnd.async["sort_agetotal" handle_agetotal] := hwnd, handle_agetotal .= "|"
			}
		}
	}

	xPos := (vars.async.mode = "sell" ? vars.client.x + V1Round(vars.client.h * 0.615) : vars.client.x + vars.client.w/2 + Floor(vars.client.h/90))
	yPos := (vars.async.mode = "sell" ? vars.client.y : V1Round(vars.client.h * (vars.poe_version ? 0.12 : 0.164)))
	LLKGui.Show(v_GUI_name, "NA AutoSize x" xPos " y" yPos)
	LLK_Overlay(hwnd_async, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

AsyncTradeLogs(cHWND := "")
{
	global vars, settings
	static toggle := 0, fSize := "", collapse := V1Map(), search := "", search_price := ""

	check := ErrorLevel := wItem := source := clipboard_sell := clipboard_buy := timestamp_buy := timestamp := ""
	now := label := hwnd3 := object_outer := added := outer := itembase := color := ""
	price := currency := currency0 := label_currency := xIcon := yIcon := wIcon := hIcon := ""
	last_price := price_diff := converted1 := converted2 := handle_history := X := Y := Width := ""
	Height := ""
	If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.async_logs.main, "destroy"), vars.hwnd.async_logs.main := ""
		Return
	}
	check := LLK_HasVal(vars.hwnd.async_logs, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), league := settings.general.league.1 " " (settings.general.league[(vars.poe_version ? 3 : 4)])

	If check && !V1RegExMatch(check, "i)(tooltip|pricehistory|transaction)_")
		ErrorLevel := !KeyWait("LButton")
	If V1InStr(check, "view_")
	{
		If (settings.async.logview = control)
			Return
		settings.async.logview := control
	}
	Else If V1InStr(check, "week_")
		settings.async.logweek := control
	Else If (check = "expand_all")
		collapse := V1Map()
	Else If (check = "search_ok")
		search := LLK_ControlGet(vars.hwnd.async_logs.search_edit), search_price := LLK_ControlGet(vars.hwnd.async_logs.search_price)
	Else If (check = "search_reset")
		search := search_price := ""
	Else If V1InStr(check, "collapse_")
		collapse[control] := !collapse[control]
	Else If V1InStr(check, "tooltip_")
	{
		AsyncTradeLogsTooltip((V1InStr(check, "buy") ? "buy" : "sold"), control)
		Return
	}
	Else If V1InStr(check, "transaction_")
	{
		AsyncTradeLogsTooltip(V1SubStr(check, 1, V1InStr(check, " ") - 1), V1SubStr(control, V1InStr(control, " ") + 1))
		Return
	}
	Else If V1InStr(check, "pricehistory_")
	{
		AsyncTradeReprice(, "tooltip_" control)
		Return
	}
	Else If check
	{
		LLK_ToolTip("no action")
		Return
	}

	If (fSize != settings.async.fSize)
	{
		For key, hbm in vars.pics.async
			DeleteObject(hbm)
		vars.pics.async := V1Map(), fSize := settings.async.fSize
	}

	toggle := !toggle, v_GUI_name := "async_logs" toggle, margin := settings.async.fWidth//2
	hwnd_logs := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ", "LLK-UI: async logs")
	LLKGui.Font(v_GUI_name, "s" settings.async.fSize " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI_name, -1, -1)
	LLKGui.Color(v_GUI_name, "Black")

	hwnd_old := vars.hwnd.async_logs.main, vars.hwnd.async_logs := V1Map("main", hwnd_logs), league := settings.general.league.1 " " settings.general.league[(vars.poe_version ? 3 : 4)]
	list := V1Map(), list_final := V1Array(), dIcon := vars.async.dIcon, timestamps := V1Map(), weeks := V1Array(), logview := settings.async.logview
	vars.async.wItem := wItem := settings.async.fWidth*40, wItem1 := wItem + settings.async.fWidth * 5 - 1
	wTotal := 2*(dIcon + wItem - 1 + settings.async.fWidth * 5 - 1), timezone := A_Now
	timezone := DateDiff(timezone, A_NowUTC, "Hours")

	search := (Blank(search) ? Lang_Trans("global_search") : search), search_price := (Blank(search_price) ? Lang_Trans("global_price") . Lang_Trans("global_colon") : search_price)
	search_default := (search = Lang_Trans("global_search") && search_price = Lang_Trans("global_price") . Lang_Trans("global_colon") ? 1 : 0)
	If (search_price != Lang_Trans("global_price") . Lang_Trans("global_colon"))
		Economy_Update()

	For key, v_object in vars.async[league].sold
	{
		If !AsyncTradeLogsSearch(search, search_price, v_object)
			Continue
		If (logview = "inout")
		{
			source := clipboard_sell := ""
			Loop Parse v_object.clipboard, "`n", " `r"
				If !V1InStr(A_LoopField, Lang_Trans("items_sockets"))
					clipboard_sell .= (!clipboard_sell ? "" : "`n") A_LoopField
			For kBuy, oBuy in vars.async[league].buy
			{
				clipboard_buy := ""
				Loop Parse oBuy.clipboard, "`n", " `r"
					If !V1InStr(A_LoopField, Lang_Trans("items_sockets"))
						clipboard_buy .= (!clipboard_buy ? "" : "`n") A_LoopField
				If V1InStr(clipboard_sell, clipboard_buy) && ((timestamp_buy := V1SubStr(kBuy, 1, V1InStr(kBuy, " ") - 1)) < v_object.timestamp)
					source := kBuy
			}
			If !source
				Continue
		}
		timestamp := V1SubStr(key, 1, 14)
		timestamp := DateAdd(timestamp, timezone, "Hours")
		timestamp := V1SubStr(timestamp, 1, 8), timestamps[timestamp] := 1
		If !list[timestamp]
			list[timestamp] := V1Map("buy", V1Array(), "sold", V1Array())
		list[timestamp].sold.InsertAt(1, v_object)
		If source
			list[timestamp].buy.InsertAt(1, vars.async[league].buy[source])
	}

	If (logview = "default")
		For key, v_object in vars.async[league].buy
		{
			If !AsyncTradeLogsSearch(search, search_price, v_object)
				Continue
			timestamp := V1SubStr(key, 1, 14)
			timestamp := DateAdd(timestamp, timezone, "Hours")
			timestamp := V1SubStr(timestamp, 1, 8), timestamps[timestamp] := 1
			If !list[timestamp]
				list[timestamp] := V1Map("buy", V1Array(), "sold", V1Array())
			list[timestamp].buy.InsertAt(1, v_object)
		}

	For timestamp in timestamps
	{
		now := V1SubStr(A_Now, 1, 8)
		now := EUI_Value(DateDiff, now, timestamp, "Hours")
		weeks[Max(Ceil((now + 0.1)/168), 1)] := 1
	}

	For timestamp, v_object in list
		list_final.InsertAt(1, V1Array(timestamp, v_object))

	LLKGui.Add(v_GUI_name, "Text", "Section x" margin " y" margin, Lang_Trans("global_view") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+0 Border gAsyncTradeLogs " (logview = "default" ? " cLime" : ""), " " Lang_Trans("global_all") " ")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border gAsyncTradeLogs " (logview = "inout" ? " cLime" : ""), " " Lang_Trans("async_inout") " ")
	vars.hwnd.async_logs.view_default := vars.hwnd.help_tooltips["asynclogs_view default"] := hwnd
	vars.hwnd.async_logs.view_inout := vars.hwnd.help_tooltips["asynclogs_view in-out"] := hwnd1

	LLKGui.Add(v_GUI_name, "Text", "ys x+" 2*margin, Lang_Trans("global_week") . Lang_Trans("global_colon"))
	For index in weeks
	{
		If !weeks[settings.async.logweek] && (A_Index = 1)
			settings.async.logweek := index
		label := (index = 1 ? " " Lang_Trans("global_current") " " : "-" index - 1)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border Center gAsyncTradeLogs  x+" (A_Index = 1 ? margin : -1) (index != 1 ? " w" settings.async.fWidth*3 : "") . (settings.async.logweek = index ? " cLime" : ""), label)
		vars.hwnd.async_logs["week_" index] := hwnd
	}

	If LLK_HasVal(collapse, 1,,,, 1)
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" margin " Border gAsyncTradeLogs ", " " Lang_Trans("global_expand") " ")
		vars.hwnd.async_logs.expand_all := vars.hwnd.help_tooltips["asynclogs_expand all"] := hwnd
	}

	LLKGui.Font(v_GUI_name, "s" settings.async.fSize - 4)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "Section xs x0 y+" margin "  cBlack Right w" wItem1, search)
	hwnd1 := LLKGui.Add(v_GUI_name, "Edit", "ys  cBlack Right w" 2 * dIcon - 1, search_price)
	hwnd2 := LLKGui.Add(v_GUI_name, "Button", "xp yp wp hp Default gAsyncTradeLogs Hidden ", "ok")
	LLKGui.Font(v_GUI_name, "s" settings.async.fSize)
	If !search_default
		hwnd3 := LLKGui.Add(v_GUI_name, "Text", "ys Border hp cRed Center gAsyncTradeLogs  w" settings.async.fWidth * 2, "x")
	If (vars.economy.currency.timestamp.2 = "failed")
		LLKGui.Add(v_GUI_name, "Text", "ys hp BackgroundTrans cFF8000 x+" margin, Lang_Trans("async_pricefailed", 3))
	vars.hwnd.async_logs.search_edit := vars.hwnd.help_tooltips["asynclogs_search field"] := hwnd,
	vars.hwnd.async_logs.search_price := vars.hwnd.help_tooltips["asynclogs_search price"] := hwnd1, vars.hwnd.async_logs.search_ok := hwnd2
	vars.hwnd.async_logs.search_reset := hwnd3

	hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys  x" wTotal - margin - settings.async.fHeight " w-1 hp", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["asynclogs_general"] := hwnd

	today := yesterday := V1SubStr(A_Now, 1, 8)
	yesterday := DateAdd(yesterday, -1, "Days")

	For index, v_array in list_final
	{
		timestamp := v_array.1, object_outer := v_array.2, now := V1SubStr(A_Now, 1, 8)
		now := EUI_Value(DateDiff, now, timestamp, "Hours")
		If (settings.async.logweek != Max(Ceil((now + 0.1)/168), 1))
			Continue
		LLKGui.Font(v_GUI_name, "bold s" settings.async.fSize - 2)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs x-1 " (!added ? "y+0" : "") " Border Center BackgroundTrans gAsyncTradeLogs  w" wTotal, LLK_StringCase(LLK_FormatTime(timestamp, "dddd")))
		LLKGui.Font(v_GUI_name, "norm s" settings.async.fSize)
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c303030", 100)
		vars.hwnd.async_logs["collapse_" timestamp] := hwnd, added := 1

		If collapse[timestamp]
			Continue

		Loop Max(object_outer.buy.Count(), object_outer.sold.Count())
		{
			outer := A_Index
			For index, val in V1Array("buy", "sold")
			{
				v_object := object_outer[val][outer]
				If v_object.itembase && (v_object.rarity != "normal")
					itembase := (!V1RegExMatch(v_object.rarity, "i)magic|unique") || v_object.rarity = "unique" && settings.async.show_name ? " | " (v_object.itembase) : "")
				Else itembase := ""
				label := (!settings.async.show_name && v_object.rarity != "unique" ? LLK_StringCase(v_object.itembase ? v_object.itembase : v_object.name) : v_object.name . itembase)
				color := " c" (v_object.rarity = "rare" ? "FFE155" : (v_object.rarity = "unique" ? "FF8111" : (v_object.rarity = "magic" ? "7B98FF" : "White")))
				price := v_object.prices[v_object.prices.MaxIndex()].Clone(), currency := currency0 := price.3, price := price.2

				For key, currency_type in vars.async.currencies
					If V1InStr(currency0, key)
					{
						currency := currency_type
						Break
					}
				If currency && !vars.pics.async[currency]
					vars.pics.async[currency] := LLK_ImageCache("img\GUI\currency\" currency . vars.poe_version ".png",, dIcon)

				If Blank(v_object)
				{
					hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "Section xs" : "ys x+0") " Border  Hidden w" dIcon + wItem1 - 1 " h" dIcon)
					LLKGui.Add(v_GUI_name, "Text", "Border ys " (index = 1 ? "x" : "xp") "+-1 hp w1 Border")
				}
				Else
				{
					If (index = 1)
					{
						hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs Right Border 0x200  gAsyncTradeLogs w" wItem1 " h" dIcon . color, " " label " ")
						vars.hwnd.async_logs["buytooltip_" v_object.timestamp " " v_object.name] := hwnd
					}
					label_currency := (V1InStr(currency0, "greater-") ? "ii" : (V1InStr(currency0, "perfect-") ? "iii" : ""))
					LLKGui.Font(v_GUI_name, "bold s" settings.async.fSize2)
					hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 ? "" : "x+0") " ys Border BackgroundTrans  Right w" dIcon " h" dIcon, label_currency)
				}
				EUI_Position(ControlGetPos, &xIcon, &yIcon, &wIcon, &hIcon, hwnd)

				If Blank(v_object)
					Continue
				LLKGui.Add(v_GUI_name, "Text", "xp wp BackgroundTrans Right y+-" settings.async.fHeight2, price " ")
				hwnd := LLKGui.Add(v_GUI_name, "Pic", "x" xIcon - 1 " gAsyncTradeLogs  y" yIcon - 1, "HBitmap:*" vars.pics.async[currency])
				LLKGui.Font(v_GUI_name, "norm s" settings.async.fSize)
				vars.hwnd.async_logs["transaction_" val " " v_object[(val = "sold" ? "sold" : "timestamp")] " " v_object.name] := hwnd

				If (index = 1)
					Continue
				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Border 0x200  gAsyncTradeLogs w" wItem " h" dIcon . color, " " label " ")
				vars.hwnd.async_logs["soldtooltip_" v_object.sold " " v_object.name] := hwnd
				EUI_Position(ControlGetPos, &xIcon, &yIcon, &wIcon, &hIcon, hwnd)

				If (v_object.prices.Count() = 1)
					label := "100%"
				Else
				{
					last_price := v_object.prices[v_object.prices.MaxIndex()]
					If (v_object.prices.1.3 != last_price.3)
						Economy_Update()
					If (v_object.prices.1.3 = last_price.3)
						price_diff := V1Round((last_price.2 / v_object.prices.1.2) * 100 - 100) "%"
					Else If (converted1 := vars.economy.currency[v_object.prices.1.3]) && (converted2 := vars.economy.currency[last_price.3])
						price_diff := V1Round(((last_price.2 * converted2) / (v_object.prices.1.2 * converted1)) * 100 - 100) "%"
					Else price_diff := "n/a"

					label := price_diff "`n(" v_object.prices.Count() - 1 ")"
				}
				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+-1 Center Border  gAsyncTradeLogs w" settings.async.fWidth * 5 " h" dIcon . (v_object.prices.Count() = 1 ? " 0x200" : ""), V1StrReplace(label, ".0"))
				vars.hwnd.async_logs["pricehistory_" v_object.sold " " v_object.name] := vars.hwnd.help_tooltips["asynclogs_price history" handle_history] := hwnd, handle_history .= "|"
			}
			If (yIcon + hIcon >= vars.monitor.h * 0.8)
				Break 2
		}
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Status(ControlFocus, vars.hwnd.async_logs.search_ok)
	EUI_Position(WinGetPos, &X, &Y, &Width, &Height, "ahk_id " hwnd_logs)
	LLKGui.Show(v_GUI_name, "x" vars.monitor.x + vars.monitor.w/2 - width/2 " y" vars.monitor.y + vars.monitor.h/20)
	LLK_Overlay(hwnd_logs, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy"), vars.async.wLogs := width
	EUI_Status(ControlFocus, vars.hwnd.async_logs.search_ok)
}

AsyncTradeLogsSearch(search, search_price, v_object)
{
	global vars
	static currencies := V1Map("c", "chaos", "e", "exalted", "d", "divine")

	search0 := price0 := currency := final_price := price := converted := converted2 := ""
	If (search = Lang_Trans("global_search"))
		search0 := 1
	Else
	{
		search0 := 1
		Loop Parse search, ",", " "
			search0 *= V1InStr(v_object.clipboard, A_LoopField)
	}

	If (search_price = Lang_Trans("global_price") . Lang_Trans("global_colon"))
		price0 := 1
	Else
	{
		For key, v_type in V1Map("price", "number", "currency", "alpha")
			Loop Parse search_price
				%key% .= (LLK_IsType(A_LoopField, v_type) || (v_type = "number" && A_LoopField = ".") ? A_LoopField : "")
		If !currencies[currency]
			Return 0

		currency := currencies[currency], final_price := v_object.prices[v_object.prices.MaxIndex()]
		If (currency = final_price.3 && final_price.2 >= price)
			price0 := 1
		Else If (converted := vars.economy.currency[final_price.3]) && (converted2 := vars.economy.currency[currency]) && (final_price.2 * converted >= price * converted2)
			price0 := 1
	}
	Return (search0 * price0)
}

AsyncTradeLogsTooltip(v_type, key)
{
	global vars, settings

	width := margin := timestamp := v_object := price := currency := added := label_currency := ""
	converted := converted2 := converted3 := clip := wTooltip := hTooltip := xPos := yPos := ""
	v_GUI := "async_tooltip", league := settings.general.league.1 " " settings.general.league[(vars.poe_version ? 3 : 4)], width := vars.async.wLogs, margin := settings.async.fWidth/2
	dIcon := vars.async.dIcon, timezone := A_Now
	timezone := DateDiff(timezone, A_NowUTC, "Hours")
	hwnd_tooltip := LLKGui.New(v_GUI, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI, "s" settings.async.fSize - 2 " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI, -1, -1)
	LLKGui.Color(v_GUI, "Black")

	If V1InStr(v_type, "transaction_")
	{
		LLKGui.Font(v_GUI, "s" settings.async.fSize)
		LLKGui.Margin(v_GUI, margin, margin)
		timestamp := V1SubStr(key, 1, V1InStr(key, " ") - 1), v_object := vars.async[league][(V1InStr(v_type, "buy") ? "buy" : "sold")][key]
		timestamp := DateAdd(timestamp, timezone, "Hours")
		LLKGui.Add(v_GUI, "Text", "Section", LLK_StringCase(LLK_FormatTime(timestamp, "dddd") " (" LLK_FormatTime(timestamp, "ShortDate") ")"))
		LLKGui.Add(v_GUI, "Text", "Section xs wp Center y+0", " " LLK_FormatTime(timestamp, "Time") " ")
		Economy_Update()
		If (vars.economy.currency.timestamp.2 != "failed")
		{
			price := v_object.prices[v_object.prices.MaxIndex()].2, currency := v_object.prices[v_object.prices.MaxIndex()].3, added := 0
			For index, val in V1Array("divine", (vars.poe_version ? "exalted" : "chaos"))
				If (currency != val)
				{
					If !vars.pics.async[val]
						vars.pics.async[val] := LLK_ImageCache("img\GUI\currency\" val . vars.poe_version ".png",, dIcon)
					label_currency := (V1InStr(currency, "greater-") ? "ii" : (V1InStr(currency, "perfect-") ? "iii" : ""))
					converted := price * vars.economy.currency[currency], converted2 := vars.economy.currency[val], converted3 := V1Round(converted/converted2, (converted/converted2 >= 10 ? 0 : 2))
					LLKGui.Add(v_GUI, "Text", "Section " (added ? "ys x+" 2*margin : "xs") " 0x200 BackgroundTrans h" dIcon, (converted3 >= 1000 ? V1StrReplace(V1Round(converted3/1000, 1), ".0") "k" : converted3))
					LLKGui.Add(v_GUI, "Pic", "ys x+0", "HBitmap:*" vars.pics.async[val])
					added += 1
				}
		}
		Else LLKGui.Add(v_GUI, "Text", "Section xs cFF8000", Lang_Trans("async_pricefailed") "`n" Lang_Trans("async_pricefailed", 3))
	}
	Else
	{
		clip := vars.async[league][v_type][key].clipboard, clip := V1Split(LLK_StringCase(clip), "|", " `r`n")
		For index, val in clip
		{
			If (index > 1)
				LLKGui.Add(v_GUI, "Progress", "Disabled xs y+" margin " Background606060 h1 w" width, 0)
			Loop Parse val, "`n", " `r"
			{
				If (A_Index = 1)
					val := ""
				If (V1SubStr(A_LoopField, 1, 1) . V1SubStr(A_LoopField, 0, 1) = "()")
					Continue
				val .= (!val ? "" : "`n") A_LoopField
			}

			If V1InStr(val, "{")
			{
				val := V1StrReplace(val, "{", "|{"), val := V1Split(val, "|", " `r`n")
				For index, v_mod in val
					If v_mod
						LLKGui.Add(v_GUI, "Text", "xs y+" (index = 1 ? margin : margin*1.5) " Center w" width, v_mod)
			}
			Else LLKGui.Add(v_GUI, "Text", (index = 1 ? "Section y" margin : "xs y+" margin) " Center w" width, val)
		}
		LLKGui.Add(v_GUI, "Progress", "Disabled xs y+2 BackgroundBlack h" margin " w" width, 0)
	}

	LLKGui.Show(v_GUI, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &wTooltip, &hTooltip, "ahk_id " hwnd_tooltip)
	If V1InStr(v_type, "transaction_")
		xPos := vars.general.xMouse - wTooltip/2, yPos := vars.general.yMouse
	Else xPos := vars.monitor.x + vars.monitor.w/2 - wTooltip/2, yPos := vars.general.yMouse, Gui_CheckBounds(&xPos, &yPos, wTooltip, hTooltip)
	LLKGui.Show(v_GUI, "NA x" xPos " y" yPos)
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy(v_GUI)
}

AsyncTradeReprice(mode := "", v_tooltip := "")
{
	global vars, settings
	static toggle := 0, existing_item_prev := "", price_prev := ""

	item := timestamp := check := control := alt_currency := ErrorLevel := currency := price := ""
	v_array := item_text := price0 := existing_item := omni1 := longpress := clip := v_GUI_name := ""
	margin := hwnd_pricing := hwnd_old := dIcon := count := price_diff := converted1 := converted2 := ""
	elapsed_total := elapsed := hwnd := xIcon := yIcon := wIcon := hIcon := x := ""
	y := w := h := minchange := v_loop := options := offer_alt := currency_icon := ""
	price_diff1 := last_diff := last_diff0 := button1 := xPos := yPos := ""
	If V1InStr(v_tooltip, "tooltip_")
		v_tooltip := V1SubStr(v_tooltip, V1InStr(v_tooltip, "_") + 1)
	Else
	{
		item := vars.omnikey.item, timestamp := A_NowUTC, check := LLK_HasVal(vars.hwnd.async_pricing, mode), control := V1SubStr(check, V1InStr(check, "_") + 1)
		alt_currency := (vars.poe_version ? "exalted" : "chaos"), v_tooltip := ""
	}
	league := settings.general.league.1 " " settings.general.league[(vars.poe_version ? 3 : 4)]

	If V1InStr(check, "setprice")
	{
		A_Clipboard := "", A_Clipboard := control
		ErrorLevel := !ClipWait(0.1)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
		Sleep(100)
		SendInput("^{a}^{v}")
		ErrorLevel := !KeyWait("LButton")
		If (vars.general.cMouse = mode)
		{
			currency := V1SubStr(price_prev, V1InStr(price_prev, " ") + 1), timestamp := A_NowUTC
			If !V1InStr(check, "alt")
				SendInput("{ENTER}")
			Else currency := (vars.poe_version ? "exalted" : "chaos")

			If existing_item_prev
			{
				vars.async[league].sell[existing_item_prev].prices.Push(V1Array(timestamp, control, currency))
				ErrorLevel := EUI_Status(IniWrite, "`"" control " " currency "`"", "ini" vars.poe_version "\async trade.ini", existing_item_prev, "price " timestamp)
				AsyncTrade("sell")
			}
		}
		Else SendInput("{ESC}")
		LLK_Overlay(vars.hwnd.async_pricing.main, "destroy"), vars.hwnd.async_pricing := ""
		Return
	}
	Else If (mode = "close")
	{
		LLK_Overlay(vars.hwnd.async_pricing.main, "destroy"), vars.hwnd.async_pricing := ""
		Return
	}
	Else If (mode = "sell" || mode = "buy") || v_tooltip
	{
		If !v_tooltip
		{
			price := V1SubStr(A_Clipboard, V1InStr(A_Clipboard, "note:") + 11), price := RTrim(price, " `n`r"), v_array := V1Split(price, " ")
			If !V1RegExMatch(price, "\d") || V1InStr(price, "offer") || (mode = "sell") && (v_array.1 = 1 && v_array.2 = alt_currency)
			{
				LLK_ToolTip(Lang_Trans("global_error"),,,,, "Red")
				Return
			}
			item_text := RTrim(V1SubStr(A_Clipboard, 1, V1InStr(A_Clipboard, "`n---",, 0) - 1), " `n`r"), price_prev := price

			If (mode = "sell")
			{
				For key, v_object in vars.async[league].sell
				{
					If v_object.sold
						Continue
					price0 := v_object.prices[v_object.prices.MaxIndex()].2 " " v_object.prices[v_object.prices.MaxIndex()].3
					If V1InStr(key, item.name) && (item.itembase && item.itembase = v_object.itembase) && (item.ilvl && item.ilvl = v_object.ilvl) && (price = price0)
					{
						existing_item := key
						Break
					}
				}
				ErrorLevel := !KeyWait(vars.omnikey.hotkey, "T0.5")
				omni1 := ErrorLevel
				If !Blank(vars.omnikey.hotkey2)
					ErrorLevel := !KeyWait(vars.omnikey.hotkey2, "T0.5")
				longpress := (omni1 || ErrorLevel ? 1 : 0)
			}

			If longpress && existing_item
			{
				LLK_ToolTip(Lang_Trans("async_listing", 2),,,,, "Yellow")
				Return
			}
			Else If longpress || (mode = "buy")
			{
				key := timestamp " " LLK_StringCase(item.name), clip := LLK_StringReplace(item_text, V1Array(V1Array("--------", "|"), V1Array("`r`n`r`n", "`r`n")))
				v_object := V1Map("prices", V1Array(V1Split(timestamp " " price, " ")), "itembase", LLK_StringCase(item.itembase), "ilvl", item.ilvl, "rarity", LLK_StringCase(item.rarity), "timestamp", timestamp , "name", LLK_StringCase(item.name), "clipboard", clip, "league", league)
				vars.async[league][mode][key] := v_object
				ErrorLevel := EUI_Status(IniWrite, "itembase=`"" LLK_StringCase(item.itembase) "`"`nilvl=`"" item.ilvl "`"`nrarity=`"" LLK_StringCase(item.rarity) "`"`ntype=`"" mode "`"`nclipboard=`"" . LLK_StringReplace(item_text, V1Array(V1Array("`r", "(r)"), V1Array("`n", "(n)"))) "`"`nleague=`"" league "`"`nprice " timestamp "=`"" price "`"", "ini" vars.poe_version "\async trade.ini", key)
				AsyncTrade(), LLK_ToolTip(Lang_Trans("async_listing"),,,,, "Lime")
				Return
			}
			Sleep(100)
			SendInput("{RButton}")
		}

		toggle := !toggle, v_GUI_name := "async_pricing" toggle, margin := settings.async.fWidth//2
		hwnd_pricing := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 " (v_tooltip ? " +E0x20" : ""), "LLK-UI: async pricing")
		LLKGui.Font(v_GUI_name, "bold underline s" settings.async.fSize " cWhite", vars.system.font)
		LLKGui.Margin(v_GUI_name, margin, margin)
		LLKGui.Color(v_GUI_name, "Black")

		hwnd_old := vars.hwnd.async_pricing.main, vars.hwnd.async_pricing := V1Map("main", hwnd_pricing), dIcon := vars.async.dIcon
		If existing_item || v_tooltip
		{
			If !v_tooltip
				item := vars.async[league].sell[existing_item], count := item.prices.Count(), existing_item_prev := existing_item
			Else item := vars.async[league].sold[v_tooltip], count := item.prices.Count()

			If (item.prices.1.3 != item.prices[item.prices.MaxIndex()].3)
				Economy_Update()
			If (item.prices.1.3 = item.prices[item.prices.MaxIndex()].3)
				price_diff := V1Round((item.prices[item.prices.MaxIndex()].2 / item.prices.1.2) * 100 - 100, 1)
			Else If (converted1 := vars.economy.currency[item.prices.1.3]) && (converted2 := vars.economy.currency[item.prices[item.prices.MaxIndex()].3])
				price_diff := V1Round(((item.prices[item.prices.MaxIndex()].2 * converted2) / (item.prices.1.2 * converted1)) * 100 - 100, 1)
			Else price_diff := ""

			elapsed_total := LLK_TimeSince(item.prices.1.1, (v_tooltip ? item.sold : A_NowUTC))
			LLKGui.Add(v_GUI_name, "Text", "Section", Lang_Trans("async_history") . (count > 1 ? (price_diff ? " " price_diff "% (" elapsed_total ")" : "") : ""))
			LLKGui.Font(v_GUI_name, "norm s" settings.async.fSize2)
			For iPrice, v_array in item.prices
			{
				elapsed := (item.prices[iPrice + 1].1 ? item.prices[iPrice + 1].1 : (v_tooltip ? item.sold : A_NowUTC))
				elapsed := LLK_TimeSince(v_array.1, elapsed, 1)
				LLKGui.Add(v_GUI_name, "Text", "Section Center " (iPrice = 1 ? "xs" : "ys") " w" dIcon, elapsed)

				LLKGui.Font(v_GUI_name, "bold")
				hwnd := LLKGui.Add(v_GUI_name, "Text", "xs y+0 BackgroundTrans Right  w" dIcon " h" dIcon, (V1InStr(v_array.3, "greater-") ? "ii" : (V1InStr(v_array.3, "perfect-") ? "iii" : "")))
				EUI_Position(ControlGetPos, &xIcon, &yIcon, &wIcon, &hIcon, hwnd)
				LLKGui.Add(v_GUI_name, "Text", "xp wp BackgroundTrans Right y+-" settings.async.fHeight2 - 3, v_array.2)
				LLKGui.Font(v_GUI_name, "norm")

				currency := v_array.3
				For key, val in vars.async.currencies
					If V1InStr(currency, key)
					{
						currency := val
						Break
					}

				If !vars.pics.async[currency]
					vars.pics.async[currency] := LLK_ImageCache("img\GUI\currency\" currency . vars.poe_version ".png",, dIcon)
				LLKGui.Add(v_GUI_name, "Pic", "x" xIcon " y" yIcon, "HBitmap:*" vars.pics.async[currency])
			}
		}
		Else existing_item_prev := ""

		If v_tooltip
		{
			LLKGui.Show(v_GUI_name, "NA x10000 y10000")
			EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " hwnd_pricing)
			LLKGui.Show(v_GUI_name, "NA x" vars.general.xMouse - w " y" vars.general.yMouse)
			ErrorLevel := !KeyWait("LButton")
			LLKGui.Destroy(v_GUI_name)
			Return
		}

		LLKGui.Font(v_GUI_name, "bold underline s" settings.async.fSize)
		LLKGui.Add(v_GUI_name, "Text", "Section" (!existing_item ? "" : " x" margin " y+" margin), Lang_Trans("async_adjust"))
		LLKGui.Font(v_GUI_name, "norm")

		price0 := V1Split(price, " "), minchange := settings.async.minchange, currency := price0.2, vars.async.button1 := V1Map()
		LLKGui.Font(v_GUI_name, "s" settings.async.fSize2)
		For outer in V1Array(1, 2)
		{
			v_loop := (outer = 1 ? price0.1 : V1Round(price0.1 * vars.economy.currency[currency])), options := V1Array()
			If (v_loop = 1) || (outer = 2) && !offer_alt
			{
				If (price0.2 != alt_currency)
				{
					If (v_loop = 1)
						Economy_Update("currency", 10)
					offer_alt := 1
				}
				Continue
			}

			If offer_alt
				currency := alt_currency

			If (outer = 2) && (vars.economy.currency.timestamp.2 = "failed")
			{
				hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs  cFF8000", Lang_Trans("async_pricefailed"))
				LLKGui.Add(v_GUI_name, "Text", "Section xs cFF8000", Lang_Trans("async_pricefailed", 3))
				If !options.Count()
				{
					EUI_Position(ControlGetPos, &x, &y, &w, &h, hwnd)
					vars.async.button1 := V1Map("x", x, "y", y)
				}
				Break
			}

			currency_icon := currency
			For key, val in vars.async.currencies
				If V1InStr(currency, key)
				{
					currency_icon := val
					Break
				}
			If !vars.pics.async[currency_icon]
				vars.pics.async[currency_icon] := LLK_ImageCache("img\GUI\currency\" currency_icon . vars.poe_version ".png",, dIcon)

			Loop v_loop
				If !options.Count()
				{
					price_diff := 100 * (1 - ((v_loop - A_Index) / v_loop)), price_diff1 := 100 * (1 - ((v_loop - A_Index + 1) / v_loop))
					If (price_diff >= minchange)
					{
						If !price_diff1 || (Abs(minchange - price_diff) < Abs(minchange - price_diff1))
							options[A_Index] := v_loop - A_Index, last_diff := price_diff
						Else options[A_Index - 1] := v_loop - A_Index + 1, last_diff := price_diff1

						If (last_diff >= 2*minchange)
							Economy_Update("currency", 10), offer_alt := (price0.1 < price0.1 * vars.economy.currency[currency] ? 1 : 0)
						last_diff := V1Round(last_diff) // 5 * 5
					}
				}
				Else If (options.Count() = 5) || (A_Index = v_loop)
					Break
				Else
				{
					price_diff := 100 * (1 - ((v_loop - A_Index) / v_loop)), price_diff1 := 100 * (1 - ((v_loop - A_Index + 1) / v_loop))
					If (price_diff >= last_diff + 5)
					{
						If (Abs(last_diff + 5 - price_diff) <= Abs(last_diff + 5 - price_diff1)) || options[A_Index - 1]
							options[A_Index] := v_loop - A_Index, last_diff0 := price_diff // 5 * 5
						Else options[A_Index - 1] := v_loop - A_Index + 1, last_diff0 := price_diff1 // 5 * 5
						last_diff := (last_diff0 = last_diff ? last_diff0 + 5 : last_diff0)
					}
				}

			For index, val in options
			{
				hwnd := LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? "Section xs" : "ys") " Border Center gAsyncTradeReprice  w" dIcon - 2 " h" dIcon - 2, val "`n-" V1Round(100 * (1 - val / v_loop)) "%")
				vars.hwnd.async_pricing["setprice" (outer = 2 ? "alt" : "") "_" val] := hwnd
				If (A_Index = 1 && outer = 1) || (A_Index = 1 && outer = 2 && !vars.async.button1.Count())
				{
					EUI_Position(ControlGetPos, &x, &y, &w, &h, hwnd)
					vars.async.button1 := V1Map("x", x, "y", y)
				}
			}
			If options.Count() && offer_alt
			{
				LLKGui.Font(v_GUI_name, "bold")
				LLKGui.Add(v_GUI_name, "Text", "ys x+0 Right BackgroundTrans w" dIcon " h" dIcon, (V1InStr(currency, "greater-") ? "ii" : (V1InStr(currency, "perfect-") ? "iii" : "")))
				LLKGui.Add(v_GUI_name, "Pic", "xp yp wp hp", "HBitmap:*" vars.pics.async[currency_icon])
				LLKGui.Font(v_GUI_name, "norm")
			}
		}

		LLKGui.Show(v_GUI_name, "NA x10000 y10000")
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " hwnd_pricing)
		button1 := vars.async.button1, xPos := vars.general.xMouse - (button1.x + dIcon//2), yPos := vars.general.yMouse - (button1.y + dIcon//2), Gui_CheckBounds(&xPos, &yPos, w, h)
		LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
		LLK_Overlay(hwnd_pricing, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	}
}

Exchange(cHWND := "", v_hotkey := "")
{
	global vars, settings
	static toggle := 0, fSize := "", wEdits := "", hEdits := "", wait := "", wHighCurrLow := "", stats := "", wRatio := ""

	hwnd := ErrorLevel := selection := step := input := check := edit1 := edit2 := ""
	count := check2 := xEdit := yEdit := wEdit := hEdit := lock := value1 := ""
	value2 := date := index := timestamp := time := x := y := w := ""
	h := xOrder := hHighCurrLow := hRatio := wDays := date_selection := color := selected_date := ""
	hwnd1 := hCustom := trades := graph := balance := v_min := v_max := currency := ""
	amount := v_file := added := xLast := yLast := wLast := hLast := hwnd4 := ""
	hwnd5 := xChaos1 := yChaos1 := wChaos1 := hChaos1 := wHighCurrLow2 := hHighCurrLow2 := xWeek := ""
	yWeek := wWeek := hWeek := wWin := hWin := ""
	If wait
		Return

	league := settings.general.league
	If cHWND && V1InStr("open, close", cHWND) && WinExist("ahk_id " vars.hwnd.exchange.main)
	{
		LLK_Overlay(vars.hwnd.exchange.main, "destroy")
		vars.hwnd.exchange := "", vars.exchange.selected_currency := ""
		Return
	}
	Else If (cHWND = "hide")
	{
		EUI_Status(WinSetTransColor, "Purple 0", "ahk_id " (hwnd := vars.hwnd.exchange.main))
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		vars.hwnd.exchange.main := ""
		ErrorLevel := !KeyWait("ALT")
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
		vars.hwnd.exchange.main := hwnd
		EUI_Status(WinSetTransColor, "Purple 255", "ahk_id " vars.hwnd.exchange.main)
		Return
	}
	Else If V1InStr(cHWND, "hotkey")
	{
		selection := LLK_HasVal(vars.hwnd.exchange, vars.general.cMouse)
		If !selection || !V1InStr("edit1, edit2, ratio", selection)
			Return

		step := GetKeyState("Shift", "P") ? 10 : 1
		If V1InStr(selection, "ratio")
		{
			vars.exchange.multiplier += (v_hotkey = "WheelUp" ? step : -step), vars.exchange.multiplier := (vars.exchange.multiplier < 1 ? 1 : vars.exchange.multiplier)
			LLKGui.Control("-g", vars.hwnd.exchange.edit1)
			LLKGui.Control("-g", vars.hwnd.exchange.edit2)
			LLKGui.Control("", vars.hwnd.exchange.edit1, vars.exchange.multiplier * vars.exchange.amount1)
			LLKGui.Control("", vars.hwnd.exchange.edit2, vars.exchange.multiplier * vars.exchange.amount2)
			LLKGui.Control("+gExchange", vars.hwnd.exchange.edit1)
			LLKGui.Control("+gExchange", vars.hwnd.exchange.edit2)
		}
		Else
		{
			input := V1Round(LLK_ControlGet(vars.hwnd.exchange[selection]) + (v_hotkey = "WheelUp" ? step : -step)), input := (input < 1 ? 1 : input)
			LLKGui.Control("", vars.hwnd.exchange[selection], input)
		}
		Return
	}

	check := LLK_HasVal(vars.hwnd.exchange, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If V1InStr(check, "edit")
	{
		edit1 := V1StrReplace(LLK_ControlGet(vars.hwnd.exchange.edit1), ",", "."), edit2 := V1StrReplace(LLK_ControlGet(vars.hwnd.exchange.edit2), ",", ".")
		If (V1SubStr(%check%, 0) = ".") || !IsNumber(%check%)
			Return
		vars.exchange.multiplier := 1

		If V1InStr(%check%, ".")
		{
			count := 1, check2 := (check = "edit1" ? "edit2" : "edit1")
			While (V1Round(count * %check%) != (count * %check%))
				If (count = 101)
					Break
				Else count += 1
			If (count = 101)
			{
				EUI_Position(WinGetPos, &xEdit, &yEdit, &wEdit, &hEdit, "ahk_id " vars.hwnd.exchange[check])
				LLK_ToolTip(Lang_Trans("global_errorname", 2), 2, xEdit + wEdit/2, yEdit + hEdit,, "Red",,,, 1)
				Return
			}
			LLKGui.Control("-g", vars.hwnd.exchange.edit1)
			LLKGui.Control("-g", vars.hwnd.exchange.edit2)
			LLKGui.Control("", vars.hwnd.exchange[check], (%check% := V1Round(count * %check%)))
			LLKGui.Control("", vars.hwnd.exchange[(check = "edit1" ? "edit2" : "edit1")], (%check2% := count))
			LLKGui.Control("+gExchange", vars.hwnd.exchange.edit1)
			LLKGui.Control("+gExchange", vars.hwnd.exchange.edit2)
		}

		If (lock := vars.exchange.ratio_lock)
		{
			Loop 2
				LLKGui.Control("-g", vars.hwnd.exchange["edit" A_Index])
			LLKGui.Control("", vars.hwnd.exchange["edit" (V1InStr(check, 1) ? 2 : 1)], V1Round((V1InStr(check, 1) ? edit1 / vars.exchange.ratio : edit2 * vars.exchange.ratio)))
			Loop 2
				LLKGui.Control("+gExchange", vars.hwnd.exchange["edit" A_Index])
			edit1 := LLK_ControlGet(vars.hwnd.exchange.edit1), edit2 := LLK_ControlGet(vars.hwnd.exchange.edit2)
		}
		vars.exchange.amount1 := edit1, vars.exchange.amount2 := edit2, vars.exchange.multiplier := 1

		value1 := V1Round(edit1 / Min(edit1, edit2), Mod(edit1, Min(edit1, edit2)) ? 2 : 0)
		value2 := V1Round(edit2 / Min(edit1, edit2), Mod(edit2, Min(edit1, edit2)) ? 2 : 0)
		LLKGui.Control("Text", vars.hwnd.exchange["ratio_text" (lock ? "2" : "")], value1 " : " value2)
		LLKGui.Control("+c" (edit1 / Min(edit1, edit2) != value1 || edit2 / Min(edit1, edit2) != value2 ? "FF8000" : "White"), vars.hwnd.exchange["ratio_text" (lock ? "2" : "")])
		Return
	}
	Else If (check = "league_select")
	{
		ErrorLevel := !KeyWait("LButton")
		Settings_menu("general")
		Return
	}
	Else If V1InStr(check, "day_")
	{
		EUI_Status(ControlFocus, vars.hwnd.exchange.ratio_text)
		ErrorLevel := !KeyWait("LButton")
		date := V1SubStr(control, V1InStr(control, "_") + 1), index := V1SubStr(control, 1, V1InStr(control, "_") - 1)

		If LLK_Progress(vars.hwnd.exchange["day_" index "_bar"], "RButton")
		{
			For index0, v_object in vars.exchange.transactions[date]
			{
				timestamp := date ", " v_object.time, DeleteObject(vars.pics.exchange_trades[timestamp]), vars.pics.exchange_trades.Delete(timestamp)
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\vaal street log.ini", timestamp)
				ErrorLevel := EUI_Status(FileDelete, "img\GUI\vaal street" vars.poe_version "\" timestamp ".jpg")
			}
			vars.exchange.transactions.Delete(date), vars.exchange.date := (vars.exchange.date = index ? "" : vars.exchange.date)

			If vars.pics.exchange_trades.graph_week
				DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""
		}
		Else If (vars.system.click = 2)
			Return
		Else vars.exchange.date := index

		If vars.pics.exchange_trades.graph_day
			DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
	}
	Else If V1InStr(check, "trade_")
	{
		EUI_Status(ControlFocus, vars.hwnd.exchange.ratio_text)
		If LLK_Progress(vars.hwnd.exchange[check "_bar"], "RButton")
		{
			ErrorLevel := EUI_Status(FileDelete, "img\GUI\vaal street" vars.poe_version "\" control ".jpg")
			date := V1SubStr(control, 1, V1InStr(control, ",") - 1), time := V1SubStr(control, V1InStr(control, ",") + 2)
			DeleteObject(vars.pics.exchange_trades[control]), vars.pics.exchange_trades.Delete(control)
			vars.exchange.transactions[date].RemoveAt(LLK_HasVal(vars.exchange.transactions[date], time,,,, 1))
			If !vars.exchange.transactions[date].Count()
				vars.exchange.transactions.Delete(date)
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\vaal street log.ini", control)

			If vars.pics.exchange_trades.graph_day
				DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
			If vars.pics.exchange_trades.graph_week
				DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""
		}
		Else Return
	}
	Else If V1RegExMatch(check, "i)(chaos|exalt)_div")
	{
		ErrorLevel := EUI_Status(IniWrite, (input := settings.exchange[check] := LLK_ControlGet(cHWND)), "ini" vars.poe_version "\vaal street.ini", "settings", V1StrReplace(check, "_", "-") " ratio")
		If !input && V1InStr(check, V1SubStr(vars.exchange.selected_currency, 1, -1))
		{
			LLKGui.Control("", vars.hwnd.exchange[vars.exchange.selected_currency "_bar"], 0)
			vars.exchange.selected_currency := ""
		}
		Return
	}
	Else If (check = "ratio_text" || cHWND = "lock")
	{
		If (check = "ratio_text") && !(vars.exchange.amount1 * vars.exchange.amount2)
		{
			LLK_ToolTip(Lang_Trans("global_errorname"),,,,, "Red")
			Return
		}
		lock := vars.exchange.ratio_lock := !vars.exchange.ratio_lock
		LLKGui.Control("+Background" (lock ? "Lime" : "Black"), vars.hwnd.exchange.ratio)
		LLKGui.Control((lock ? "-" : "+") "Hidden", vars.hwnd.exchange.ratio2)

		edit1 := vars.exchange.amount1, edit2 := vars.exchange.amount2
		value1 := V1Round(edit1 / Min(edit1, edit2), Mod(edit1, Min(edit1, edit2)) ? 2 : 0)
		value2 := V1Round(edit2 / Min(edit1, edit2), Mod(edit2, Min(edit1, edit2)) ? 2 : 0)
		vars.exchange.ratio := value1 / value2
		LLKGui.Control("Text", vars.hwnd.exchange.ratio_text2, value1 " : " value2)
		LLKGui.Control((lock ? "-" : "+") "Hidden", vars.hwnd.exchange.ratio_text2)
		LLKGui.Control("+c" (edit1 / Min(edit1, edit2) != value1 || edit2 / Min(edit1, edit2) != value2 ? "FF8000" : "White"), vars.hwnd.exchange.ratio_text2)

		If !lock
			LLKGui.Control("", vars.hwnd.exchange.edit1, LLK_ControlGet(vars.hwnd.exchange.edit1))
		Return
	}
	Else If V1RegExMatch(check, "i)chaos|divine|exalt")
	{
		If V1RegExMatch(check, "i)chaos|exalt")
		{
			Economy_Update("currency", 30)
			If (vars.economy.currency.timestamp.2 = "failed")
			{
				LLKGui.Control("-Hidden", vars.hwnd.exchange.chaos_div)
				If vars.poe_version
					LLKGui.Control("-Hidden", vars.hwnd.exchange.exalt_div)
			}
		}
		If V1InStr(check, "chaos") && !settings.exchange.chaos_div || V1InStr(check, "exalt") && !settings.exchange.exalt_div
		{
			EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.exchange[(V1InStr(check, "chaos") ? "chaos" : "exalt") "_div"])
			LLK_ToolTip("<- " Lang_Trans("exchange_chaos_div"), 1.5, x + w, y,, "Red")
			Return
		}
		selection := vars.exchange.selected_currency := (vars.exchange.selected_currency = check) ? "" : check
		For key, val in vars.hwnd.exchange
			If V1InStr(key, "_bar")
				LLKGui.Control("", val, (selection && V1InStr(key, selection) ? 100 : 0))
		Return
	}
	Else If check
	{
		LLK_ToolTip("no action")
		Return
	}

	wait := 1
	toggle := !toggle, v_GUI_name := "exchange" toggle, wBoxes := vars.client.h * 0.069, hBoxes := vars.client.h/40, gBoxes := vars.client.h * 0.1
	xOrder := vars.client.h * 0.0375, wOrder := vars.client.h * 0.1625, hOrder := xOrder, wUI := vars.client.h * 0.725, hIcons := Ceil(vars.client.h * 0.03611111)
	While Mod(hIcons, 2)
		hIcons += 1
	hwnd_exchange := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ", "LLK-UI: vaal street")
	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize + 2 " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")

	hwnd_old := vars.hwnd.exchange.main, transactions := vars.exchange.transactions
	vars.hwnd.exchange := V1Map("main", hwnd_exchange), wUI2 := V1Round(0.95 * (vars.client.w / 2 - vars.client.h * 0.3625))
	If (fSize != settings.exchange.fSize)
	{
		fSize := settings.exchange.fSize
		If vars.pics.exchange_trades.graph_day
			DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
		If vars.pics.exchange_trades.graph_week
			DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""

		LLK_PanelDimensions(V1Array(Lang_Trans("m_clone_performance", 3), Lang_Trans("m_clone_performance", 5), Lang_Trans("global_last")), fSize, &wHighCurrLow, &hHighCurrLow)
		LLK_PanelDimensions(V1Array("7777.77 : 1"), fSize + 2, &wRatio, &hRatio)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "x0 y0 Hidden R1 Limit Center cBlack ", 7777)
		EUI_Position(ControlGetPos, , , &wEdits, &hEdits, hwnd)
	}

	If !vars.pics.exchange.chaos
		vars.pics.exchange.chaos := LLK_ImageCache("img\GUI\currency\chaos" vars.poe_version ".png", hIcons - 2), vars.pics.exchange.divine := LLK_ImageCache("img\GUI\currency\divine" vars.poe_version ".png", hIcons - 2) , vars.pics.exchange.exalt := LLK_ImageCache("img\GUI\currency\exalted" vars.poe_version ".png", hIcons - 2)

	dates := V1Array()
	For date, v_object in vars.exchange.transactions
	{
		dates.Push(V1Map("date", date, "object", v_object))
		If (dates.Count() > 7)
			dates.RemoveAt(1)
	}

	wDays := V1Round(wUI2 / 7), wUI2 := wDays * 7 - 6
	If (1 = 2) && dates.Count()
	{
		date_selection := (vars.exchange.date ? vars.exchange.date : dates.MaxIndex())
		LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize)
		If (dates.Count() < 7)
		{
			LLKGui.Add(v_GUI_name, "Text", "Section x0 y0 BackgroundTrans Border w" (7 - dates.Count()) * wDays - (7 - dates.Count() - 1))
			LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)
		}

		For index, day in dates
		{
			color := (date_selection = index ? " cAqua": ""), date := LLK_StringCase(LLK_FormatTime(V1StrReplace(day.date, "-"), "MMM d")), selected_date := (date_selection = index ? date : selected_date)
			hwnd := LLKGui.Add(v_GUI_name, "Text", (index = 1 && dates.Count() = 7 ? "Section x0 y0" : "ys x+-1") " BackgroundTrans -Wrap Center Border gExchange  w" wDays " h" settings.exchange.fHeight . color, date)
			hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cRed Vertical Border Range0-500 ", 0)
			vars.hwnd.exchange["day_" index "_" day.date] := hwnd, vars.hwnd.exchange["day_" index "_bar"] := hwnd1
		}

		hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys x+-1 Border BackgroundTrans hp-2 w-1 ", "HBitmap:*" vars.pics.global.help)
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack ", 0)
		vars.hwnd.help_tooltips["exchange_logs"] := hwnd, hCustom := V1Round(settings.exchange.fHeight * 2)

		If IsObject(dates[date_selection])
		{
			trades := V1Array(), day := dates[date_selection], graph := V1Array(), balance := v_min := v_max := 0
			For index1, transaction in day.object
			{
				trades.InsertAt(1, day.date ", " transaction.time), currency := V1SubStr(transaction.type, 1, -1)
				amount := transaction.amount * (V1InStr(transaction.type, "1") ? 1 : -1), graph.Push(amount)
				balance += amount, v_min := (balance < v_min ? balance : v_min), v_max := (balance > v_max ? balance : v_max)
			}
			balance := (balance >= 0 ? "+" : "") . V1Round(balance, 1), v_min := (v_min >= 0 ? "+" : "") . V1Round(v_min, 1), v_max := v_max := (v_max >= 0 ? "+" : "") . V1Round(v_max, 1)

			If !settings.exchange.graphs
			{
				LLKGui.Add(v_GUI_name, "Text", "Section xs y+0 BackgroundTrans Border Center w" wUI2, Lang_Trans("global_trade", 2) . Lang_Trans("global_colon") " " trades.Count() ", " Lang_Trans("m_clone_performance", 5) . Lang_Trans("global_colon") " " v_max ", " Lang_Trans("global_last") . Lang_Trans("global_colon") " " balance ", " Lang_Trans("m_clone_performance", 3) Lang_Trans("global_colon") " " v_min)
				LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)
			}

			For iTrades, timestamp in trades
				If FileExist(v_file := "img\GUI\vaal street" vars.poe_version "\" timestamp ".jpg")
				{
					If !vars.pics.exchange_trades[timestamp]
						vars.pics.exchange_trades[timestamp] := LLK_ImageCache(v_file, wUI2 - 2)
					hwnd := LLKGui.Add(v_GUI_name, "Pic", "xs x0 y+" (!added && !settings.exchange.graphs ? 0 : -1) " BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange_trades[timestamp])
					hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled x+-1 yp+1 hp-2 w" settings.exchange.fWidth " BackgroundPurple cRed Range0-500 Vertical ", 0)
					vars.hwnd.exchange["trade_" timestamp] := hwnd, vars.hwnd.exchange["trade_" timestamp "_bar"] := hwnd1, added := 1
					EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd1)
					If (yLast + hLast*2 >= vars.client.h * 0.79)
						Break
				}
		}
	}

	xCalc := (transactions.Count() ? wUI/2 + wUI2 - hIcons * (vars.poe_version ? 3 : 2) : wUI/2 - hIcons * (vars.poe_version ? 3 : 2)) - wRatio/2 - wEdits, vars.exchange.wTooltip := wUI
	hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section x" xCalc " y0 BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.chaos)
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cGreen ", 0)
	hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "ys BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.divine)
	hwnd3 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cGreen ", 0)
	vars.hwnd.exchange.chaos1 := hwnd, vars.hwnd.exchange.chaos1_bar := hwnd1, vars.hwnd.exchange.divine1 := hwnd2, vars.hwnd.exchange.divine1_bar := hwnd3
	vars.hwnd.help_tooltips["exchange_currency icons"] := hwnd1, vars.hwnd.help_tooltips["exchange_currency icons|"] := hwnd3
	If vars.poe_version
	{
		hwnd4 := LLKGui.Add(v_GUI_name, "Pic", "ys BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.exalt)
		hwnd5 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cGreen ", 0)
		vars.hwnd.exchange.exalt1 := hwnd4, vars.hwnd.exchange.exalt1_bar := vars.hwnd.help_tooltips["exchange_currency icons||"] := hwnd5
	}

	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize + 2)
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "ys R1 Limit Center cBlack  gExchange w" wEdits, 0)
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys hp 0x200 Center Border gExchange  BackgroundTrans cFF8000 w" wRatio, "0 : 0")
	hwnd3 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack cBlack", 100)
	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize - 2)
	hwnd6 := LLKGui.Add(v_GUI_name, "Text", "xp y+-1 wp hp 0x200 Center cLime Border BackgroundTrans gExchange ", Lang_Trans("global_league_" league.1) " " Lang_Trans("global_league_" league[(vars.poe_version ? 3 : 4)]))
	LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)
	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize + 2)
	hwnd4 := LLKGui.Add(v_GUI_name, "Text", "xp y+-1 wp hp Hidden 0x200 Center Border  BackgroundTrans")
	hwnd5 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Hidden  BackgroundBlack cBlack", 100)
	hwnd2 := LLKGui.Add(v_GUI_name, "Edit", "ys R1 Limit Center cBlack  gExchange w" wEdits, 0)
	vars.hwnd.exchange.edit1 := hwnd, vars.hwnd.exchange.ratio_text := hwnd1, vars.hwnd.exchange.ratio := hwnd3, vars.hwnd.exchange.edit2 := hwnd2
	vars.hwnd.exchange.ratio_text2 := hwnd4, vars.hwnd.exchange.ratio2 := hwnd5, vars.hwnd.exchange.league_select := hwnd6
	vars.hwnd.help_tooltips["exchange_edit fields"] := hwnd, vars.hwnd.help_tooltips["exchange_edit fields|"] := hwnd2, vars.hwnd.help_tooltips["exchange_ratio"] := hwnd3, vars.hwnd.help_tooltips["exchange_ratio 2"] := hwnd5

	If vars.poe_version
	{
		hwnd4 := LLKGui.Add(v_GUI_name, "Pic", "ys BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.exalt)
		hwnd5 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cGreen ", 0)
		vars.hwnd.exchange.exalt2 := hwnd4, vars.hwnd.exchange.exalt2_bar := vars.hwnd.help_tooltips["exchange_currency icons|||"] := hwnd5
	}
	hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.divine)
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cFF8000 ", 0)
	hwnd2 := LLKGui.Add(v_GUI_name, "Pic", "ys BackgroundTrans Border  gExchange", "HBitmap:*" vars.pics.exchange.chaos)
	hwnd3 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack cFF8000 ", 0)
	vars.hwnd.exchange.chaos2 := hwnd2, vars.hwnd.exchange.chaos2_bar := hwnd3, vars.hwnd.exchange.divine2 := hwnd, vars.hwnd.exchange.divine2_bar := hwnd1
	vars.hwnd.help_tooltips["exchange_currency icons||||"] := hwnd1, vars.hwnd.help_tooltips["exchange_currency icons|||||"] := hwnd3

	EUI_Position(ControlGetPos, &xChaos1, &yChaos1, &wChaos1, &hChaos1, vars.hwnd.exchange.chaos1)
	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize - 2)
	hidden := (vars.economy.currency.timestamp.2 = "failed" && V1RegExMatch(vars.exchange.selected_currency, "i)exalt|chaos") ? "" : " Hidden")
	hwnd := LLKGui.Add(v_GUI_name, "Edit", "x" xChaos1 " y" yChaos1 + hChaos1 " Number r1 gExchange  cBlack Center w" hIcons * 1.5 . hidden, settings.exchange.chaos_div)
	vars.hwnd.help_tooltips["exchange_chaos-div"] := vars.hwnd.exchange.chaos_div := hwnd
	If vars.poe_version
	{
		hwnd1 := LLKGui.Add(v_GUI_name, "Edit", "x+0 yp Number r1 gExchange  cBlack Center w" hIcons * 1.5 . hidden, settings.exchange.exalt_div)
		vars.hwnd.help_tooltips["exchange_exalt-div"] := vars.hwnd.exchange.exalt_div := hwnd1
	}
	LLKGui.Font(v_GUI_name, "s" settings.exchange.fSize)

	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section Border Hidden x" (transactions.Count() ? wUI2 : 0) + vars.client.h * 0.2444 " y" vars.client.h * 0.1069 "  w" wBoxes " h" hBoxes)
	LLKGui.Add(v_GUI_name, "Text", "xp-1 yp-1 wp+2 hp+2 Border Hidden")
	hwnd1 := LLKGui.Add(v_GUI_name, "Text", "ys x+" gBoxes - 1 " Border Hidden  h" hBoxes " w" wBoxes)
	LLKGui.Add(v_GUI_name, "Text", "xp-1 yp-1 wp+2 hp+2 Border Hidden")
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "Section x" (transactions.Count() ? wUI2 : 0) + vars.client.h * 0.2819 " y" vars.client.h * 0.176 " w" wOrder " h" hOrder " Border Hidden ")
	LLKGui.Add(v_GUI_name, "Text", "xp-1 yp-1 wp+2 hp+2 Border Hidden")
	vars.hwnd.exchange.amount1 := hwnd, vars.hwnd.exchange.amount2 := hwnd1, vars.hwnd.exchange.order := hwnd2

	If (1 = 2) && dates.Count() && settings.exchange.graphs
	{
		trades := V1Array(), day := dates[date_selection], graph := V1Array(), balance := v_min := v_max := 0
		For index1, transaction in day.object
		{
			trades.InsertAt(1, day.date ", " transaction.time), currency := V1SubStr(transaction.type, 1, -1)
			amount := transaction.amount * (V1InStr(transaction.type, "1") ? 1 : -1), graph.Push(amount)
			balance += amount, v_min := (balance < v_min ? balance : v_min), v_max := (balance > v_max ? balance : v_max)
		}
		balance := (balance >= 0 ? "+" : "") . V1Round(balance, 1), v_min := (v_min >= 0 ? "+" : "") . V1Round(v_min, 1), v_max := v_max := (v_max >= 0 ? "+" : "") . V1Round(v_max, 1)

		LLKGui.Add(v_GUI_name, "Text", "Section Border BackgroundTrans x" wUI2 + wUI " y0 w" wUI2, " " selected_date . Lang_Trans("global_colon"))
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)

		LLK_PanelDimensions(V1Array("+77777.0"), settings.exchange.fSize, &wHighCurrLow2, &hHighCurrLow2), w := wUI2 - wHighCurrLow - wHighCurrLow2
		If !vars.pics.exchange_trades.graph_day
			vars.pics.exchange_trades.graph_day := Gui_CreateGraph(w, hCustom * 4 - 5, graph, "008000")

		hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section xs y+-1 BackgroundTrans Border ", "HBitmap:*" vars.pics.exchange_trades.graph_day)
		LLKGui.Add(v_GUI_name, "Text", "Section ys x+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow + wHighCurrLow2 - 1 " h" hCustom, Lang_Trans("global_trade", 2) . Lang_Trans("global_colon") " " trades.Count())
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("m_clone_performance", 5))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, v_max " ")
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("global_last"))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 yp BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, balance " ")
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("m_clone_performance", 3))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 yp BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, v_min " ")
		LLKGui.Add(v_GUI_name, "Progress", "Disabled Section x" wUI2 + wUI + w " y" settings.exchange.fHeight - 1 " w" wHighCurrLow + wHighCurrLow2 - 1 " h" hCustom * 4 - 3 " BackgroundBlack", 0)

		If !vars.pics.exchange_trades.graph_week
			vars.pics.exchange_trades.graph_week := Exchange_CandleGraph(w, hCustom * 4 - 5, dates, &stats)

		LLKGui.Add(v_GUI_name, "Progress", "Disabled Section xs x" wUI2 + wUI " y+0 w" wUI2 " h4 Background606060", 0)
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+0 w" wUI2 " BackgroundTrans Border", " " Lang_Trans("exchange_7days") . Lang_Trans("global_colon"))
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section xs y+-1 BackgroundTrans Border ", "HBitmap:*" vars.pics.exchange_trades.graph_week)
		EUI_Position(ControlGetPos, &xWeek, &yWeek, &wWeek, &hWeek, hwnd)

		LLKGui.Add(v_GUI_name, "Text", "Section ys x+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow + wHighCurrLow2 - 1 " h" hCustom, Lang_Trans("global_trade", 2) . Lang_Trans("global_colon") " " stats.trades)
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("m_clone_performance", 5))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, stats.max " ")
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("global_last"))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 yp BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, stats.balance " ")
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border 0x200 Center w" wHighCurrLow " h" hCustom, Lang_Trans("m_clone_performance", 3))
		LLKGui.Add(v_GUI_name, "Text", "ys x+-1 yp BackgroundTrans Border 0x200 Right w" wHighCurrLow2 " h" hCustom, stats.min " ")
		LLKGui.Add(v_GUI_name, "Progress", "Disabled Section x" wUI2 + wUI + w " y" yWeek " w" wHighCurrLow + wHighCurrLow2 - 1 " h" hCustom * 4 - 3 " BackgroundBlack", 0)
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &wWin, &hWin, "ahk_id " hwnd_exchange)
	LLKGui.Show(v_GUI_name, "NA x" vars.client.x + vars.client.w/2 - wUI/2 - (1 ? vars.client.h * 0.3083 : 0) - (transactions.Count() ? wUI2 : 0) " y" vars.client.y + vars.client.h * 0.1055)

	vars.exchange.inventory := vars.pixels.inventory, vars.exchange.coords := V1Map()
	LLK_Overlay(hwnd_exchange, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")

	Loop 3
	{
		key := (A_Index = 3 ? "order" : "amount" A_Index)
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.exchange[key])
		vars.exchange.coords[key] := V1Array(x, x + w, y, y + h)
	}

	vars.exchange.coords.screenshot := V1Array(vars.client.w/2 - wUI/2 + vars.client.h * 0.03125 - (1 ? vars.client.h * 0.3083 : 0), Ceil(vars.client.h * 0.206), vars.client.h * 0.6625, Ceil(vars.client.h * 0.033))
	wait := 0
}

Exchange2(v_hotkey)
{
	global vars, settings, json

	selection := date := time := amount := pBitmap := screenshot := pBitmap_copy := pCrop := ""
	folder := ""
	box := Exchange_coords()
	If !V1InStr("amount1, amount2, order", box) || (box = "order" && v_hotkey = "Space")
		Return

	ErrorLevel := !KeyWait(v_hotkey)
	If !Exchange_coords() || !WinActive("ahk_id " vars.hwnd.poe_client) && !WinActive("ahk_id " vars.hwnd.exchange.main) ;prevent coincidental activation when dragging a window that happens to be in that spot
		Return
	If (box = "order")
	{
		If (selection := vars.exchange.selected_currency) && (LLK_ControlGet(vars.hwnd.exchange.edit1) * LLK_ControlGet(vars.hwnd.exchange.edit1))
		{
			date := LLK_FormatTime("YYYYMMDDHH24MI", "yyyy-MM-dd"), time := LLK_FormatTime("YYYYMMDDHH24MI", "HH.mm.ss")
			amount := LLK_ControlGet(vars.hwnd.exchange["edit" (V1InStr(selection, "1") ? 1 : 2)])
			amount := (V1InStr(selection, "chaos") ? V1Round(amount/settings.exchange.chaos_div, 2) : (V1InStr(selection, "exalt") ? V1Round(amount/settings.exchange.exalt_div, 2) : amount))
			If !IsObject(vars.exchange.transactions[date])
				vars.exchange.transactions[date] := V1Array()
			vars.exchange.transactions[date].Push(V1Map("amount", amount, "time", time, "type", (selection := V1StrReplace(selection, "chaos", "divine"))))
			vars.exchange.selected_currency := ""
			ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(V1Map("amount", amount, "type", selection)) "`"", "ini" vars.poe_version "\vaal street log.ini", date ", " time, "transaction")

			pBitmap := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1), screenshot := vars.exchange.coords.screenshot
			If settings.general.blackbars
				pBitmap_copy := Gdip_CloneBitmapArea(pBitmap, vars.client.x - vars.monitor.x, 0, vars.client.w, vars.client.h,, 1), Gdip_DisposeImage(pBitmap), pBitmap := pBitmap_copy
			pCrop := Gdip_CloneBitmapArea(pBitmap, screenshot.1, screenshot.2, screenshot.3, screenshot.4,, 1)
			If !FileExist((folder := "img\GUI\vaal street" vars.poe_version))
				ErrorLevel := EUI_Status(DirCreate, folder)
			Gdip_SaveBitmapToFile(pCrop, folder . "\" date ", " time ".jpg", 85)
			Gdip_DisposeBitmap(pBitmap), Gdip_DisposeBitmap(pCrop)

			If vars.pics.exchange_trades.graph_day
				DeleteObject(vars.pics.exchange_trades.graph_day), vars.pics.exchange_trades.graph_day := ""
			If vars.pics.exchange_trades.graph_week
				DeleteObject(vars.pics.exchange_trades.graph_week), vars.pics.exchange_trades.graph_week := ""

			Exchange()
			If (vars.settings.active = "exchange")
				Settings_menu("exchange")
			Return
		}
		Else If selection
			LLKGui.Control("", vars.hwnd.exchange[selection "_bar"], 0)

		If vars.exchange.ratio_lock
			Exchange("lock")
		LLKGui.Control("", vars.hwnd.exchange.edit1, 0)
		LLKGui.Control("", vars.hwnd.exchange.edit2, 0)
	}
	Else If (v_hotkey = "LButton")
	{
		If vars.exchange.ratio_lock
			Exchange("lock")
		A_Clipboard := ""
		Sleep(50)
		SendInput("^{a}^{c}")
		ErrorLevel := !ClipWait(0.1)
		If IsNumber(A_Clipboard)
			LLKGui.Control("", vars.hwnd.exchange["edit" (box = "amount1" ? 1 : 2)], A_Clipboard)
	}
	Else If (v_hotkey = "Space")
	{
		If vars.exchange.ratio_lock
			Exchange("lock")
		vars.exchange.multiplier := 1
		Click()
		SendInput("^{a}{DEL}{Enter}")
		LLKGui.Control("", vars.hwnd.exchange["edit" (box = "amount1" ? 1 : 2)], 0)
	}
	Else If (v_hotkey = "RButton")
	{
		A_Clipboard := LLK_ControlGet(vars.hwnd.exchange["edit" (box = "amount1" ? 1 : 2)])
		ErrorLevel := !ClipWait(0.1)
		If IsNumber(A_Clipboard)
			SendInput("^{a}" A_Clipboard)
		Sleep(100)
		A_Clipboard := ""
	}
}

Exchange_CandleGraph(width, height, data, &stats)
{
	global vars, settings
	static brush := "", pen := ""

	hbmBitmap := hdcBitmap := wMargins := hMargins := open := close := graph := color := ""
	xBody := xWick := yBody1 := yBody2 := ""
	wPen := Ceil(height/80), stats := V1Map()
	If !IsObject(brush)
		brush := V1Map("black", Gdip_BrushCreateSolid(0xFF000000), "green", Gdip_BrushCreateSolid(0xFF008000), "orange", Gdip_BrushCreateSolid(0xFFCC6600)) , pen := V1Map("baseline", Gdip_CreatePen(0xFFFFFFFF, 1), "green", Gdip_CreatePen(0xFF008000, 2), "orange", Gdip_CreatePen(0xFFCC6600, 2))

	hbmBitmap := CreateDIBSection(width, height), hdcBitmap := CreateCompatibleDC(), obmBitmap := SelectObject(hdcBitmap, hbmBitmap), gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
	Gdip_FillRectangle(gBitmap, brush.black, 0, 0, width, height)

	wMargins := V1Round(width/40), hMargins := V1Round(height/20), width2 := width - 2*wMargins, height2 := height - 2*hMargins
	balance := low := high := v_min := v_max := trades := 0, candles := V1Array()

	For index, val in data
	{
		open := (index = 1) ? 0 : close
		For index1, trade in val.object
		{
			If (index1 = 1)
				low := high := balance
			balance += trade.amount * (V1InStr(trade.type, "2") ? -1 : 1), low := (balance < low ? balance : low), high := (balance > high ? balance : high)
			v_min := (balance < v_min ? balance : v_min), v_max := (balance > v_max ? balance : v_max)
			trades += 1
		}
		close := V1Round(balance, 2)
		candles.Push(V1Map("open", open, "close", close, "low", low, "high", high))
	}

	wDay := Floor(width2/7)
	While Mod(wDay, 6)
		wDay -= 1
	wCandle := wDay * 4/6

	xScale := Floor(width2 / graph.Count()), yScale := V1Round(height2 / (v_max + Abs(v_min)), 4)
	baseline := hMargins + v_max * yScale
	Gdip_DrawCurve(gBitmap, pen.baseline, V1Array(wMargins, baseline, width - wMargins, baseline))
	For index, candle in candles
	{
		color := (candle.open <= candle.close ? "green" : "orange")
		xBody := wMargins + (index - 1) * wDay + wDay/4, xWick := xBody + wCandle/2
		yBody1 := Min(baseline - candle.open * yScale, baseline - candle.close * yScale), yBody2 := Abs((baseline - candle.open * yScale) - (baseline - candle.close * yScale))
		Gdip_DrawCurve(gBitmap, pen[color], V1Array(xWick, Ceil(baseline - candle.high * yScale), xWick, Floor(baseline - candle.low * yScale)), 0)
		Gdip_FillRectangle(gBitmap, brush[color], xBody, yBody1, wCandle, yBody2)
	}

	stats := V1Map("balance", (balance >= 0 ? "+" : "") . V1Round(balance, 1), "min", (v_min >= 0 ? "+" : "") . V1Round(v_min, 1), "max", (v_max >= 0 ? "+" : "") . V1Round(v_max, 1), "trades", trades)
	SelectObject(hdcBitmap, obmBitmap), DeleteDC(hdcBitmap), Gdip_DeleteGraphics(gBitmap)
	Return hbmBitmap
}

Exchange_coords()
{
	global vars, settings

	If LLK_IsBetween(vars.general.xMouse, vars.exchange.coords.amount1.1, vars.exchange.coords.amount1.2) && LLK_IsBetween(vars.general.yMouse, vars.exchange.coords.amount1.3, vars.exchange.coords.amount1.4)
		Return "amount1"
	Else If LLK_IsBetween(vars.general.xMouse, vars.exchange.coords.amount2.1, vars.exchange.coords.amount2.2) && LLK_IsBetween(vars.general.yMouse, vars.exchange.coords.amount2.3, vars.exchange.coords.amount2.4)
		Return "amount2"
	Else If LLK_IsBetween(vars.general.xMouse, vars.exchange.coords.order.1, vars.exchange.coords.order.2) && LLK_IsBetween(vars.general.yMouse, vars.exchange.coords.order.3, vars.exchange.coords.order.4)
		Return "order"
}
