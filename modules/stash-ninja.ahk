Init_stash(refresh := 0)
{
	global vars, settings, db, Json
	static json_data := "", essences := V1Array("whispering", "muttering", "weeping", "wailing", "screaming", "shrieking", "deafening"), dLimits := "", exceptions := V1Map("currency", V1Array("reality fragment", "devouring fragment", "decaying fragment", "blazing fragment", "synthesising fragment", "cosmic fragment", "awakening fragment" , "blessing of chayula", "blessing of xoph", "blessing of uul-netol", "blessing of tul", "blessing of esh", "ritual vessel", "oil extractor"), "fragments", V1Array("simulacrum", "simulacrum splinter"))

	ErrorLevel := backup := ini := check := new := check1 := check2 := check3 := ""
	check4 := check5 := height := width := height2 := width2 := oCheck := iTab := ""
	ini1 := ini2 := ini3 := v_max := v_min := gap := dBox := in_folder := ""
	name := name0 := ID := exception1 := exception2 := xCoord := yCoord := tab0 := ""
	prices := trend := source := ""
	If !FileExist("ini" vars.poe_version "\stash-ninja.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\stash-ninja.ini", "settings")

	If !dLimits
		dLimits := (vars.poe_version ? V1Array(V1Array(1, "", 3), V1Array(10, "", 1), V1Array(5, "", 1), V1Array(10, "", 2), V1Array(5, "", 2)) : V1Array(V1Array(0.5, "", 3), V1Array(0.25, 0.5, 3), V1Array(10, 30, 1), V1Array(1, 10, 1), V1Array("", 1, 1)))

	If IsObject(settings.stash)
		backup := settings.stash.Clone()
	Else
	{
		settings.stash := V1Map("indexes", 15), ini := IniBatchRead("ini" vars.poe_version "\stash-ninja.ini")
		settings.stash.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
		settings.stash.history := !Blank(check := ini.settings["enable price history"]) ? check : 1
		settings.stash.show_exalt := (!vars.poe_version ? 0 : !Blank(check := ini.settings["show exalt conversion"]) ? check : (vars.poe_version ? 1 : 0))
		settings.stash.bulk_trade := 0 ;!Blank(check := ini.settings["show bulk-sale suggestions"]) ? check : 0
		settings.stash.min_trade := 0 ;!Blank(check := ini.settings["minimum trade value"]) ? check : ""
		settings.stash.autoprofiles := 0 ;!Blank(check := ini.settings["enable trade-value profiles"]) ? check : 0
		settings.stash.retry := !Blank(check := ini.settings["retry"]) && (check > A_Now) ? check : 0
		settings.stash.index_stock := !Blank(check := ini.settings["show stock in index"]) ? check : 1
		settings.stash.use_global := !Blank(check := ini.settings["use global profiles"]) ? check : 0
		settings.stash.offsets := V1Array(V1Array(0, 0), V1Array(V1Round(vars.client.h * (173/720)) - V1Round(vars.client.h / 30), V1Round(vars.client.h * (13/72)) - V1Round(vars.client.h * (17/120))))

		settings.stash.global_profile := dLimits.Clone()
		If ini["global profiles"].Count()
			For outer in V1Array(1, 2, 3, 4, 5)
				For index, val in V1Array("bot", "top", "cur")
					If !Blank(new := ini["global profiles"]["limit " outer " " val])
						settings.stash.global_profile[outer][index] := (new = "null" ? "" : new)

		If settings.stash.use_global
			For index, val in settings.stash.global_profile
				If !Blank(val.3)
				{
					settings.stash.global_profile_active := index
					Break
				}

		settings.stash.rate_limits := V1Map("timestamp", "")
		settings.stash.colors := V1Array(!Blank(check := ini.UI["text color"]) ? check : "000000", !Blank(check1 := ini.UI["background color"]) ? check1 : "00CC00" , !Blank(check2 := ini.UI["text color2"]) ? check2 : "000000", !Blank(check3 := ini.UI["background color2"]) ? check3 : "FF8000" , !Blank(check4 := ini.UI["text color3"]) ? check4 : "000000", !Blank(check5 := ini.UI["background color3"]) ? check5 : "00CCCC")
		settings.stash.cBars := V1Array("404060", "C16100", "606060")

		If vars.client.stream
		{
			settings.stash.hotkey := !Blank(check := ini.settings.hotkey) ? check : "F2"
			HotIfWinActive("ahk_group poe_window")
			EUI_Hotkey("~" Hotkeys_Convert(settings.stash.hotkey), "Stash_Selection", "On")
		}
	}
	settings.stash.fSize2 := settings.stash.fSize - 3, LLK_FontDimensions(settings.stash.fSize, &height, &width), LLK_FontDimensions(settings.stash.fSize2, &height2, &width2)
	settings.stash.fWidth := width, settings.stash.fHeight := height, settings.stash.fWidth2 := width2, settings.stash.fHeight2 := height2
	If (refresh = "font")
		Return

	width := Floor(vars.client.h * (37/60)), height := vars.client.h
	If !(oCheck := IsObject(vars.stash)) || (refresh = "bulk_trade")
	{
		If !oCheck
			If !vars.poe_version
				vars.stash := V1Map("currency", V1Map(), "tabs", V1Map("delve", V1Array(20, V1Round(height * (1/80))), "essences", V1Array(24, 4), "fragments", V1Array(24, V1Round(height * (1/72))), "threads", V1Array(20, V1Round(height * (1/72))) , "currency1", V1Array(24, V1Round(height * (1/90))), "currency2", V1Array(24, V1Round(height * (1/90))), "currency3", V1Array(24, V1Round(height * (1/90))), "blight", V1Array(24, V1Round(height * (1/60))) , "delirium", V1Array(20, V1Round(height * (1/72))), "ultimatum", V1Array(20, V1Round(height * (1/90)))) , "width", width, "buttons", V1Round(height * (1/36)), "buttons2", V1Round(height * (19/720))) , json_data := Json.Load(LLK_FileRead("data\global\[stash-ninja] tabs" vars.poe_version ".json"))
			Else vars.stash := V1Map("currency", V1Map(), "runes", V1Map(), "tabs", V1Map("abyss", V1Array(20, V1Round(height/90)), "breach", V1Array(20, V1Round(height/80)), "currency1", V1Array(20, V1Round(height/160)), "delirium", V1Array(20, V1Round(height * (7/480))) , "essences", V1Array(24, V1Round(height/120)), "fragments", V1Array(20, V1Round(height/80)), "idols", V1Array(20, V1Round(height/80)), "ritual", V1Array(20, V1Round(height/160)), "runes1", V1Array(20, V1Round(height/180)), "runes2", V1Array(20, V1Round(height/80)) , "expedition", V1Array(20, V1Round(height/80)), "soulcores", V1Array(20, V1Round(height/80))), "width", width, "buttons", V1Round(height / 20)) , json_data := Json.Load(LLK_FileRead("data\global\[stash-ninja] tabs" vars.poe_version ".json"))

		For tab, v_array in json_data
		{
			If !oCheck
				iTab := ini[tab], settings.stash[tab] := V1Map("gap", !Blank(check := iTab.gap) ? check : vars.stash.tabs[tab].2, "limits0", V1Array(), "limits", V1Array(), "profile", Blank(check1 := backup[tab].profile) ? 1 : check1, "in_folder", !Blank(check3 := iTab["tab is in folder"]) ? check3 : 0, "bookmark", Blank(check4 := backup[tab].bookmark) ? 1 : check4, "bookmarks", backup[tab].bookmarks.Count() ? backup[tab].bookmarks.Clone() : V1Array(), "bookmarking", !Blank(check5 := iTab.bookmarking) ? check5 : 0), vars.stash[tab] := V1Map()
			Loop 5
			{
				If !oCheck
				{
					ini1 := !Blank(check := iTab["limit " A_Index " bot"]) ? (check = "null" ? "" : check) : dLimits[A_Index].1
					ini2 := !Blank(check := iTab["limit " A_Index " top"]) ? (check = "null" ? "" : check) : dLimits[A_Index].2
					ini3 := !Blank(check := iTab["limit " A_Index " cur"]) ? (check = "null" ? "" : check) : dLimits[A_Index].3
					settings.stash[tab].limits0[A_Index] := V1Array(ini1, ini2, ini3)
					settings.stash[tab].bookmarks.Push(IsObject(check := json.load(iTab["bookmarks " A_Index])) ? check : V1Map())
				}
				settings.stash[tab].limits[A_Index] := settings.stash[tab].limits0[A_Index].Clone()
				If (A_Index < 5) && settings.stash.bulk_trade && settings.stash.min_trade && settings.stash.autoprofiles
				{
					v_max := (A_Index = 1) ? "" : (A_Index = 2) ? settings.stash.min_trade - 0.01 : v_min - 0.01
					v_min := V1Round(settings.stash.min_trade / A_Index, 2)
					settings.stash[tab].limits[A_Index] := V1Array(v_min, v_max ? V1Round(v_max, 2) : "", 1)
				}
			}
		}
	}

	If !oCheck
	{
		ini := IniBatchRead("data\global\[stash-ninja] prices" vars.poe_version ".ini",, "65001")
		For tab in json_data
			If !V1InStr("currency2, breach", tab)
				tab := (V1InStr(tab, "currency") ? "currency" : (V1InStr(tab, "runes") ? "runes" : tab)), vars.stash[tab].timestamp := ini[tab].timestamp, vars.stash[tab].league := ini[tab].league
		If !vars.poe_version
			vars.stash.divcards := V1Map("timestamp", ini.divcards.timestamp, "league", ini.divcards.league)
		Else vars.stash.expedition := V1Map("timestamp", ini.expedition.timestamp, "league", ini.expedition.league), vars.stash.verisium := V1Map("timestamp", ini.verisium.timestamp, "league", ini.verisium.league) , vars.stash.uncutgems := V1Map("timestamp", ini.uncutgems.timestamp, "league", ini.uncutgems.league)
	}
	tabs := vars.stash.tabs
	For tab, v_array in json_data
	{
		gap := settings.stash[tab].gap, vars.stash[tab].box := dBox := vars.client.h//tabs[tab].1, in_folder := settings.stash[tab].in_folder
		For index, array1 in v_array
		{
			If (tab = "scarabs" && V1SubStr(array1.3, 1, 3) = "of ")
				name := name0 " " array1.3
			Else If (tab = "essences") && !vars.poe_version
				name := IsNumber(V1SubStr(array1.3, 1, 1)) ? V1StrReplace(array1.3, V1SubStr(array1.3, 1, 1), essences[V1SubStr(array1.3, 1, 1)] " essence of") : array1.3
			Else If (tab = "blight")
				name := array1.3 . (!V1InStr(array1.3, "extractor") ? " oil" : "")
			Else If (tab = "delirium") && !vars.poe_version
				name := array1.3 . (!V1InStr(array1.3, "simulacrum") ? " delirium orb" : "")
			Else If (tab = "ultimatum")
				name := array1.3 " catalyst"
			Else name0 := name := array1.3 (tab = "delve" && !V1InStr(array1.3, "resonator") ? " fossil" : "")

			ID := array1.4, exception1 := LLK_PatternMatch(name, "", V1Array("potent", "powerful", "prime")) ? 1 : 0, exception2 := LLK_PatternMatch(name, "", V1Array("prime")) ? 1 : 0
			xCoord := array1.1 ? Floor(Format("{:.10f}", array1.1 / 1440) * vars.client.h) : xCoord + (exception2 ? vars.client.h * (1/12) : dBox) + gap
			yCoord := array1.2 ? Floor(((array1.2 + (in_folder ? 47 : 0)) / 1440) * vars.client.h) : yCoord
			tab0 := (!vars.poe_version && (check := LLK_HasVal(exceptions, name,,,, 1))) ? check : (tab = "breach") ? "fragments" : V1InStr(tab, "currency") || (tab = "ultimatum") ? "currency" : (V1InStr(tab, "runes") ? "runes" : tab)
			prices := IsObject(vars.stash[tab][name].prices) ? vars.stash[tab][name].prices.Clone() : V1Split(!Blank(check := ini[tab0][ID]) ? check : "0, 0, 0", ",", A_Space, 3)
			trend := IsObject(vars.stash[tab][name].trend) ? vars.stash[tab][name].trend.Clone() : V1Split(!Blank(check := ini[tab0][ID "_trend"]) ? check : "0, 0, 0, 0, 0, 0, 0", ",", A_Space)
			source := IsObject(vars.stash[tab][name].source) ? vars.stash[tab][name].source.Clone() : V1Array("ninja")
			vars.stash[tab][name] := V1Map("coords", V1Array(xCoord, yCoord), "ID", array1.4, "prices", prices, "source", source, "trend", trend)
		}
	}
	If (refresh = "bulk_trade") && WinExist("ahk_id " vars.hwnd.stash.main)
		Stash("refresh")
}

Stash(mode, test := 0)
{
	global vars, settings
	static toggle := 0

	tab := now := timestamp := league := league_ID := v_tooltip := check := ErrorLevel := ""
	profile := colors := hidden := button := wButton := hButton := hwnd := price := ""
	trade := cBookmarked := exception1 := exception2 := xAnchor := yAnchor := wAnchor := hAnchor := ""
	price_dimensions := price_list := price_total := price_text := wPrices := hPrices := color := color2 := ""
	regex0 := regex := yLast := hLast := full := wRegex := hRegex := xRegex := ""
	yRegex := style := color1 := x := y := w := h := ""
	toggle := !toggle, v_GUI_name := "stash_ninja" toggle
	Loop (V1RegExMatch(mode, "i)delirium|betrayal") || V1RegExMatch(vars.stash.active, "i)delirium|betrayal") ? 2 : 1)
	{
		If vars.poe_version && (A_Index != 1)
			Continue
		tab := (V1RegExMatch(mode, "i)currency|ultimatum") ? "currency" : (mode = "refresh") ? (V1RegExMatch(vars.stash.active, "i)currency|ultimatum") ? "currency" : vars.stash.active) : mode)
		tab := (tab = "breach" || A_Index = 2 ? "fragments" : (V1InStr(tab, "runes") ? "runes" : tab)), now := A_NowUTC, timestamp := vars.stash[tab].timestamp, league := vars.stash[tab].league
		league_ID := (vars.poe_version ? vars.leagues[settings.general.league.1].trade[settings.general.league.3] : vars.leagues[settings.general.league.1].trade.normal[settings.general.league.4])
		now := EUI_Value(DateDiff, now, timestamp, "Minutes")
		If (league != league_ID) || Blank(timestamp) || Blank(now) || (now >= 61)
		{
			If !v_tooltip
				LLK_ToolTip(Lang_Trans("stash_update"), 0,,, "stashprices", "lime")
			check := Stash_PriceFetch(tab), v_tooltip := 1
			If !check
			{
				LLK_ToolTip(Lang_Trans("stash_updateerror", 2), 2,,,, "red"), now := A_NowUTC
				league := settings.general.league.Clone(), league := (vars.poe_version ? vars.leagues[league.1].trade[league.3] : vars.leagues[league.1].trade.normal[league.4])
				now := EUI_Value(DateAdd, now, -50, "Minutes")
				ErrorLevel := EUI_Status(IniWrite, now, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab, "timestamp")
				ErrorLevel := EUI_Status(IniWrite, league, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab, "league")
				vars.stash[tab].timestamp := now, vars.stash[tab].league := league
			}
		}
	}

	;vars.stash.currency1["chaos orb"].prices := [1, 1/(vars.poe_version ? vars.stash.currency1["exalted orb"].prices.1 : vars.stash.exalt), 1/(vars.poe_version ? vars.stash.currency1["divine orb"].prices.1 : vars.stash.divine)]
	If !Blank(check)
		LLK_Overlay(vars.hwnd.tooltip_stashprices, "destroy")

	hwnd_stash := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x20 +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI_name, "s" settings.stash.fSize2 " cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	tab := (mode = "refresh") ? vars.stash.active : mode, profile := (settings.stash.use_global ? settings.stash.global_profile_active : settings.stash[tab].profile), vars.stash.active := tab, vars.stash.regex := ""
	v_array := (settings.stash.use_global ? settings.stash.global_profile : settings.stash[tab].limits)

	If test
		settings.stash[tab].profile := profile := "test"
	Else If Blank(v_array[settings.stash[tab].profile].3)
		Loop 5
			If !Blank(v_array[A_Index].3)
			{
				settings.stash[tab].profile := profile := A_Index
				Break
			}
	hwnd_old := vars.hwnd.stash.main, vars.hwnd.stash := V1Map("main", hwnd_stash, "GUI_name", v_GUI_name), dBox := vars.stash[tab].box, dButtons := vars.stash.buttons, dButtons2 := vars.stash.buttons2
	lBot := v_array[profile].1, lTop := v_array[profile].2, lType := v_array[profile].3
	lBot := Blank(lBot) ? (lType = 4) ? -999 : 0 : lBot, lTop := Blank(lTop) ? 999999 : lTop
	count := added := 0, width := Floor(vars.client.h * (37/60)), height := vars.client.h, currencies := V1Array("chaos", "exalted", "divine", "percent"), vars.stash.wait := 1, vars.stash.enter := 0
	bookmark_profile := settings.stash[tab].bookmark, offsets := settings.stash.offsets[settings.general.input_method]

	For item, val in vars.stash[tab]
		If IsObject(val) && (!Blank(lType) && LLK_IsBetween((lType = 4) ? val.trend[val.trend.MaxIndex()] : V1Round(val.prices[lType], 2), lBot, lTop) || test || V1InStr(item, "tab_") || settings.stash[tab].bookmarking && settings.stash[tab].bookmarks[bookmark_profile][item])
		{
			colors := settings.stash.colors.Clone(), hidden := (vars.stash.hover && item != vars.stash.hover && !V1InStr(vars.stash.hover, "tab_")) ? 1 : 0
			If V1InStr(item, "tab_")
			{
				button := V1SubStr(item, V1InStr(item, "_") + 1), wButton := (V1InStr(item, "currency") ? dButtons * 4.5 : dButtons2 * 4), hButton := (V1InStr(item, "currency") ? dButtons : dButtons2)
				If vars.poe_version
					wButton := dButtons, hButton := dButtons
				LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Border x" val.coords.1 + 4 + offsets.1 " y" val.coords.2 + 4 + offsets.2 " w" wButton - 8 " h" hButton - 8 . (hidden ? " Hidden" : ""))
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundPurple" . (hidden ? " Hidden" : ""), 0)
				LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Border x" val.coords.1 + offsets.1 " y" val.coords.2 + offsets.2 " w" wButton " h" hButton . (hidden ? " Hidden" : ""))
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  Background" (button = tab ? colors.2 : "Black") . (hidden ? " Hidden" : ""), 0)
			}
			Else
			{
				price := V1Round(val.prices[lType], (val.prices[lType] > 1000) ? 0 : (val.prices[lType] > 10) ? 1 : 2), trade := val.source.2[lType]
				cBookmarked := (settings.stash[tab].bookmarking && settings.stash[tab].bookmarks[bookmark_profile][item])
				exception1 := (!vars.poe_version && LLK_PatternMatch(item, "", V1Array("potent", "powerful", "prime")) ? 1 : 0), exception2 := (!vars.poe_version && LLK_PatternMatch(item, "", V1Array("powerful", "prime")) ? 1 : 0)
				LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Border Right c" colors[cBookmarked ? 5 : trade ? 3 : 1] " x" val.coords.1 + offsets.1 " y" val.coords.2 + (exception1 ? vars.client.h * (1/12) : dBox) + offsets.2 - settings.stash.fHeight2 . " w" (exception2 ? vars.client.h * (1/12) : dBox) . (hidden ? " Hidden" : ""), (test ? A_Index : (lType = 4) ? val.trend[val.trend.MaxIndex()] : price) " ")
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  Border BackgroundBlack c" colors[cBookmarked ? 6 : trade ? 4 : 2] . (hidden ? " Hidden" : ""), 100)
				vars.hwnd.stash[item] := hwnd
				If (vars.stash.hover = item)
				{
					EUI_Position(ControlGetPos, &xAnchor, &yAnchor, &wAnchor, &hAnchor, hwnd)
					xAnchor += wAnchor, Stash_PriceInfo(v_GUI_name, xAnchor, yAnchor, item, val)
				}
			}
		}

	If settings.stash[tab].bookmarking
	{
		LLKGui.Font(v_GUI_name, "bold s" settings.stash.fSize)
		LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Center Border x" 0 + offsets.1 " y" vars.client.h * 0.8 + offsets.2 - width//10 - settings.stash.fHeight " w" width//2, Lang_Trans("stash_bookmark") " " bookmark_profile)
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack", 0)
		LLKGui.Font(v_GUI_name, "norm s" settings.stash.fSize2)
		price_dimensions := V1Array(), price_list := V1Map(), price_total := 0
		For item, val in settings.stash[tab].bookmarks[bookmark_profile]
			price_text := V1Round(lType = 4 ? vars.stash[tab][item].trend[vars.stash[tab][item].trend.MaxIndex()] : val * vars.stash[tab][item].prices[lType], 2) , price_dimensions.Push(price_text), price_list[item] := price_text, price_total += price_text

		If price_dimensions.Count()
			price_dimensions.Push(price_total := V1Round(lType = 4 ? price_total / price_list.Count() : price_total, 2)), LLK_PanelDimensions(price_dimensions, settings.stash.fSize2, &wPrices, &hPrices)

		For item, val in settings.stash[tab].bookmarks[bookmark_profile]
		{
			color := (item = vars.stash.hover) ? " c" settings.stash.colors.5 : "", color2 := (item = vars.stash.hover) ? settings.stash.colors.6 : "Black"
			regex0 := V1InStr(item, " of ") ? ".*" V1SubStr(item, V1InStr(item, " of ") + 4) : item, regex .= (!regex ? "" : "|") . V1StrReplace(regex0, " ", ".")
			LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? "" : "y+-1 ") "xs Section BackgroundTrans Border w" width//2 - wPrices + 1 " h" settings.stash.fHeight2 . color, " " val "x " item)
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Background" color2, 0)

			LLKGui.Add(v_GUI_name, "Text", "ys x+-1 hp BackgroundTrans Border Right w" wPrices, price_list[item] " ")
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp  Disabled BackgroundBlack", 0)
			EUI_Position(ControlGetPos, , &yLast, , &hLast, hwnd)
			If (yLast + hLast + settings.stash.fHeight2 >= vars.client.h)
			{
				full := 1
				Break
			}
		}

		If !full && price_total && (price_list.Count() > 1)
		{
			LLKGui.Add(v_GUI_name, "Text", "xp y+-1 hp BackgroundTrans Border Right w" wPrices, price_total " ")
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack", 0)

			LLK_PanelDimensions(V1Array(Lang_Trans("global_regex")), settings.stash.fSize2, &wRegex, &hRegex)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xp-" wRegex - 1 " yp BackgroundTrans  Border Center", " " Lang_Trans("global_regex") " ")
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack", 0)

			EUI_Position(ControlGetPos, &xRegex, &yRegex, &wRegex, &hRegex, hwnd)
			vars.stash.regex := V1Map("x", xRegex, "y", yRegex, "w", wRegex, "h", hRegex, "string", "^(" regex ")$")
		}
	}

	For outer in V1Array("", "")
		For index, limit in v_array
		{
			count += (outer = 1 && !Blank(limit.3)) ? 1 : 0
			If (outer = 1) || Blank(limit.3)
				Continue
			If settings.stash[tab].bookmarking
				style := !added ? "x" width//2 + offsets.1 " y" vars.client.h * 0.8 + offsets.2 - width//10 - settings.stash.fHeight : "ys"
			Else style := !added ? "x" width//2 + offsets.1 - (count/2) * width//10 " y" vars.client.h * 0.8 + offsets.2 - width//10 - settings.stash.fHeight : "ys"
			color1 := (index = profile) ? " c" settings.stash.colors.1 : "", color2 := (index = profile) ? settings.stash.colors.2 : "Black"
			LLKGui.Font(v_GUI_name, "bold s" settings.stash.fSize)
			LLKGui.Add(v_GUI_name, "Text", "Section " style " Center BackgroundTrans Border w" width//10 . color1, index)
			LLKGui.Add(v_GUI_name, "Progress", " Disabled cBlack xp yp wp hp Border BackgroundBlack c" color2, 100)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans wp Center Border  h" width//10, " ")
			EUI_Position(ControlGetPos, &x, &y, &w, &h, hwnd)
			LLKGui.Font(v_GUI_name, "norm s" settings.stash.fSize2)
			If !Blank(limit.2)
			{
				LLKGui.Add(v_GUI_name, "Text", "xp yp BackgroundTrans Border", " " limit.2 " ")
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp BackgroundBlack Disabled", 0)
			}
			If !Blank(limit.1)
			{
				LLKGui.Add(v_GUI_name, "Text", "xp y" y + h - settings.stash.fheight2 " BackgroundTrans Border", " " limit.1 " ")
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp BackgroundBlack Disabled", 0)
			}

			If !vars.pics.stashninja[currencies[limit.3]]
				For index, currency in currencies
					vars.pics.stashninja[currency] := LLK_ImageCache("img\GUI\currency\" currency . (currency != "percent" ? vars.poe_version : "") ".png")
			LLKGui.Add(v_GUI_name, "Pic", "xp y" y " BackgroundTrans w" w - 2 " h-1 Border", "HBitmap:*" vars.pics.stashninja[currencies[limit.3]])
			LLKGui.Add(v_GUI_name, "Progress", "BackgroundBlack Disabled cBlack xp yp wp hp Border", 100)
			added += 1
		}

	xPos := width//2 - (settings.stash[tab].bookmarking ? 0 : (count/2) * width//10) + offsets.1
	LLKGui.Font(v_GUI_name, "s" settings.stash.fSize)
	v_string := Lang_Trans("global_league_" settings.general.league.1) " " Lang_Trans("global_league_" settings.general.league[(vars.poe_version ? 3 : 4)])
	LLKGui.Add(v_GUI_name, "Text", "x" xPos " y+0 Border BackgroundTrans cLime", " " Lang_Trans("global_league") . Lang_Trans("global_colon") " " v_string " ")
	LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp BackgroundBlack", 0)

	LLKGui.Show(v_GUI_name, "NA x" vars.client.x " y" vars.client.y)
	LLK_Overlay(hwnd_stash, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	vars.stash.GUI := 1, vars.stash.wait := 0
	If (mode != "refresh") && WinExist("ahk_id " vars.hwnd.settings.main) && (vars.settings.active = "stash-ninja")
		vars.settings.selected_tab := tab, Settings_menu("stash-ninja")
	Return 1
}

Stash_Close()
{
	global vars, settings

	LLK_Overlay(vars.hwnd.stash.main, "destroy")
	vars.stash.GUI := vars.stash.hover := vars.hwnd.stash.main := "", vars.settings.selected_tab := ""
	If WinExist("ahk_id " vars.hwnd.settings.main) && (vars.settings.active = "stash-ninja")
		Settings_menu("stash-ninja")
}

Stash_Hotkeys(mode := "")
{
	global vars, settings, Json
	static in_progress := ""

	ErrorLevel := v_hotkey := bookmark_profile := ""
	If vars.stash.wait || in_progress
		Return
	in_progress := 1, tab := vars.stash.active, hotkey0 := Hotkeys_RemoveModifiers(A_ThisHotkey)

	If (mode = "regex")
	{
		A_Clipboard := vars.stash.regex.string, LLK_ToolTip(Lang_Trans("global_clipboard"), 1,,,, "Lime")
		ErrorLevel := !KeyWait(hotkey0)
		Sleep(100)
		in_progress := 0
		Return
	}
	Else v_hotkey := mode

	If IsNumber(v_hotkey)
	{
		If settings.stash[tab].bookmarking && (GetKeyState("Shift", "P") || GetKeyState("Control", "P")) && (settings.stash[tab].bookmark != v_hotkey)
			settings.stash[tab].bookmark := v_hotkey, Stash("refresh")
		Else If settings.stash.use_global && !Blank(settings.stash.global_profile[v_hotkey].3)
			settings.stash.global_profile_active := v_hotkey, Stash("refresh")
		Else If !Blank(settings.stash[tab].limits[v_hotkey].3) && !(GetKeyState("Shift", "P") || GetKeyState("Control", "P")) && (v_hotkey != settings.stash[tab].profile)
			settings.stash[tab].profile := v_hotkey, Stash("refresh")
	}
	Else If settings.stash[tab].bookmarking && V1InStr("space, lalt", v_hotkey) && vars.stash.hover && !V1InStr(vars.stash.hover, "tab_")
	{
		bookmark_profile := settings.stash[tab].bookmark
		If !vars.stash.hover || (v_hotkey = "lalt") && !settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover]
		{
			ErrorLevel := !KeyWait(hotkey0)
			Sleep(100)
			in_progress := 0
			Return
		}

		If (v_hotkey = "lalt")
		{
			If (settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover] < 2)
				settings.stash[tab].bookmarks[bookmark_profile].Delete(vars.stash.hover)
			Else settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover] -= 1
		}
		Else
		{
			If !settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover]
				settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover] := 1
			Else settings.stash[tab].bookmarks[bookmark_profile][vars.stash.hover] += 1
		}
		ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(settings.stash[tab].bookmarks[bookmark_profile]) "`"", "ini" vars.poe_version "\stash-ninja.ini", tab, "bookmarks " bookmark_profile)
		Stash("refresh")
	}
	ErrorLevel := !KeyWait(hotkey0)
	Sleep(100)
	in_progress := 0
}

Stash_PriceFetch(tab)
{
	global vars, settings, json
	static types := ""

	loop_count := v_type := outer := league := v_URL := data_type := prices := ini_dump := ""
	ini_dump2 := ErrorLevel := core := check := name := trend := price := ""
	If !types
		If vars.poe_version
			types := V1Map("abyss", V1Array("Fragments", "Abyss", "Ritual"), "breach", V1Array("Catalysts", "Fragments"), "currency", V1Array("Currency"), "delirium", V1Array("Delirium", "Fragments", "Ritual"), "essences", V1Array("Essences"), "expedition", V1Array("Expedition", "Verisium", "Ritual"), "fragments", V1Array("Fragments", "Breach", "Ritual"), "idols", V1Array("Idols") , "ritual", V1Array("Ritual"), "runes", V1Array("Runes"), "soulcores", V1Array("SoulCores"), "verisium", V1Array("Verisium"), "uncutgems", V1Array("UncutGems"))
		Else types :=  V1Map("fragments", V1Array("Fragment"), "currency", V1Array("Currency", "Astrolabe", "EnshroudingCrystal", "Fragment", "AllflameEmber"), "divcards", V1Array("DivinationCard") , "delve", V1Array("Fossil", "Resonator"), "essences", V1Array("Essence"), "blight", V1Array("Oil"), "delirium", V1Array("DeliriumOrb"))

	If (tab = "flush") ; when changing leagues, flush prices first to avoid old prices carrying over
	{
		For tab, tab_object in vars.stash
		{
			For item, item_object in tab_object
			{
				If item_object.HasKey("prices")
					vars.stash[tab][item].prices := V1Array(0, 0, 0)
				If item_object.HasKey("source")
					vars.stash[tab][item].source := V1Array("ninja", V1Array(), V1Array())
			}
			If tab_object.HasKey("league")
				vars.stash[tab].league := ""
		}
		Return
	}

	timestamp := A_NowUTC
	Loop (loop_count := types[tab].Count())
	{
		tab := (V1InStr(tab, "currency") ? "currency" : (V1InStr(tab, "runes") ? "runes" : tab)), v_type := types[tab][A_Index], outer := A_Index, league := settings.general.league.Clone()
		league := (vars.poe_version ? vars.leagues[league.1].trade[league.3] : vars.leagues[league.1].trade.normal[league.4]), league := V1StrReplace(league, " ", "+")
		If vars.poe_version
			v_URL := "https://poe.ninja/poe2/api/economy/exchange/current/overview?league=" league "&type=" v_type
		Else data_type := (V1InStr("fragments,currency", tab) ? "currency" : "item") "/overview", v_URL := "https://poe.ninja/poe1/api/economy/exchange/current/overview?league=" league "&type=" v_type

		Try prices := HTTPtoVar(v_URL)
		If !(V1SubStr(prices, 1, 1) . V1SubStr(prices, 0) = "{}")
			Return 0
		prices := Json.Load(prices)
		If !prices.lines.Count()
			Return 0
		If (A_Index = 1)
			ini_dump := "timestamp=" timestamp "`nleague=" V1StrReplace(league, "+", " "), ini_dump2 := ""
		If !vars.poe_version && !prices.lines.Count() || vars.poe_version && !prices.items.Count()
			Return 0
		If (A_Index = 1)
		{
			ErrorLevel := EUI_Status(IniDelete, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab)
			ErrorLevel := EUI_Status(IniDelete, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab " names")
		}

		core := prices.core
		For index, val in prices.lines
		{
			check := LLK_HasVal(vars.stash, val.id,,,, 1), name := LLK_HasVal(vars.stash[check], val.id,,,, 1), trend := ""
			If !vars.poe_version
				price := (core.primary = "chaos" ? val.primaryValue : val.primaryValue * core.rates.divine) ", 0, " (core.primary = "chaos" ? val.primaryValue * core.rates.divine : val.primaryValue)
			Else price := (core.primary = "chaos" ? val.primaryValue : val.primaryValue * core.rates.chaos) ", " . (core.primary = "exalted" ? val.primaryValue : val.primaryValue * core.rates.exalted) ", " . (core.primary = "divine" ? val.primaryValue : val.primaryValue * core.rates.divine)

			For iTrend, vTrend in val.sparkline.data
				trend .= (Blank(trend) ? "" : ", ") . (IsNumber(vTrend) ? vTrend : 0)

			ini_dump .= "`n" val.id "=`"" price "`"", ini_dump .= !Blank(trend) ? "`n" val.id "_trend=`"" trend "`"" : ""
			For iNames, oNames in prices.items
				If (oNames.id = val.id)
				{
					ini_dump2 .= (ini_dump2 ? "`n" : "") val.id "=`"" oNames.name "`""
					Break
				}

			If check && name
				vars.stash[check][name].prices := V1Split(price, ",", A_Space, 3), vars.stash[check][name].source := V1Array("ninja", V1Array()) , vars.stash[check][name].trend := Blank(trend) ? V1Array(0, 0, 0, 0, 0, 0, 0) : V1Split(trend, ",", A_Space, 7)
		}

		If (A_Index = loop_count)
		{
			ErrorLevel := EUI_Status(IniWrite, ini_dump, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab)
			ErrorLevel := EUI_Status(IniWrite, ini_dump2, "data\global\[stash-ninja] prices" vars.poe_version ".ini", tab " names")
			vars.stash[tab].timestamp := timestamp, vars.stash[tab].league := V1StrReplace(league, "+", " ")
		}
	}
	Return 1
}

Stash_PriceFetchTrade(v_array)
{
	global vars, settings

	retry := ErrorLevel := currency := price := amount := stock := price_norm := max_stock := ""
	pCheck := list := v_max := list0 := iCheck := median := count := max2 := ""
	max_decimals := removed := popped := iMedian := decimal_check := max_listings := average := ""
	item := vars.stash.hover, tab := vars.stash.active, currencies := V1Array("chaos", "exalted", "divine")
	For rKey, rVal in v_array.2
	{
		If (A_Index = 1)
			settings.stash.rate_limits.limits := V1Map(), settings.stash.rate_limits.timestamp := A_TickCount
		settings.stash.rate_limits.limits[rKey] := V1Array(rVal.1, rVal.2)
		If (rVal.1/rVal.2 = 1)
		{
			retry := A_Now
			retry := EUI_Value(DateAdd, retry, Ceil((rKey/rVal.1)*2), "seconds")
			settings.stash.retry := retry
		}
	}
	If IsNumber(v_array.4)
	{
		retry := A_Now
		retry := EUI_Value(DateAdd, retry, v_array.4 + 3, "seconds")
		ErrorLevel := EUI_Status(IniWrite, (settings.stash.retry := retry), "ini" vars.poe_version "\stash-ninja.ini", "settings", "retry")
	}
	If (v_array.3 != 200)
		Return -1

	listings := V1Map(), stocks := V1Map()
	For kResult, vResult in v_array.1.result
		For index, offer in vResult.listing.offers
		{
			currency := offer.exchange.currency, price := offer.exchange.amount, amount := offer.item.amount, stock := offer.item.stock, price_norm := price/amount
			If (index = 1)
				max_stock := 0
			If (amount > vars.stash.max_stack * 60) && (price = 1)
				Continue
			If !IsObject(stocks[currency])
				stocks[currency] := V1Map()
			If !IsObject(listings[currency])
				listings[currency] := V1Map("prices", V1Map(), "stocks", V1Map())
			If !IsObject(listings[currency].prices[price_norm])
				listings[currency].prices[price_norm] := V1Array(0, 0, 0), stocks[currency][price_norm] := V1Map("total", 0, "max", 0)
			listings[currency].prices[price_norm].1 += 1, stocks[currency][price_norm].total += stock

			If (amount < listings[currency].prices[price_norm].3) || !listings[currency].prices[price_norm].3
			{
				Loop amount
					If (currency = "divine" && V1RegExMatch(price/amount, "i)\.\d00000"))
					{
						listings[currency].prices[price_norm].2 := V1Round(price/amount, 1), listings[currency].prices[price_norm].3 := 1
						Break
					}
					Else If (A_Index > 1) && !Mod(amount, A_Index) && !Mod(price, A_Index)
						listings[currency].prices[price_norm].2 := V1Round(price/A_Index), listings[currency].prices[price_norm].3 := V1Round(amount/A_Index)
				If !listings[currency].prices[price_norm].3
					listings[currency].prices[price_norm].2 := price, listings[currency].prices[price_norm].3 := amount
			}
			stocks[currency][price_norm].max := (stock > stocks[currency][price_norm].max) ? stock : stocks[currency][price_norm].max
		}

	For currency in listings
	{
		If (A_Index = 1)
			vars.stash[tab][item].source.1 := "trade"
		vars.stash[tab][item].source.2[(pCheck := LLK_HasVal(currencies, currency))] := A_TickCount, list := "", v_max := 0
		For price, entries in listings[currency].prices
			Loop entries.1
				list .= (Blank(list) ? "" : ",") price
		list := Sort(list, "D`, N")
		Loop Parse list, "`,"
		{
			If (A_Index = 1)
				list := V1Array(), list0 := V1Array()
			If !(iCheck := LLK_HasVal(list, A_LoopField,,,, 1, 1))
				list.Push(V1Array(A_LoopField, listings[currency].prices[A_LoopField].2, listings[currency].prices[A_LoopField].3)), list[list.Length()].0 := 1
			Else list[iCheck].0 := V1Round(list[iCheck].0 + 1)
			list0.Push(A_LoopField)
		}
		median := list0[Ceil(list0.Length()/2)], listings[currency].prices := V1Map(), count := v_max := max2 := max_decimals := 0
		While (list0.1 <= median * 0.1)
		{
			removed := list0.RemoveAt(1)
			While (list.1.1 <= removed)
				list.RemoveAt(1)
			median := list0[Ceil(list0.Length()/2)]
		}
		While (list0.Length() > 25 && list0[list0.Length()] >= median * 1.25)
		{
			popped := list0.Pop()
			While (list[list.Length()].1 >= popped)
				list.Pop()
			median := list0[Ceil(list0.Length()/2)]
		}
		iMedian := LLK_HasVal(list, median,,,, 1, 1), listings[currency].bulk := V1Array(list[iMedian].3, list[iMedian].2)
		For index, price in list
		{
			If (index > settings.stash.indexes)
				Break
			decimal_check := LLK_TrimDecimals(price.1), decimal_check := V1InStr(decimal_check, ".") ? V1SubStr(decimal_check, V1InStr(decimal_check, ".") + 1) : 0
			max_decimals := (StrLen(decimal_check) > max_decimals) ? StrLen(decimal_check) : max_decimals
			If !listings[currency].prices[price.1]
				listings[currency].prices[price.1] := price.0
			listings[currency].stocks[price.1] := V1Array(stocks[currency][price.1].total, stocks[currency][price.1].max)
			v_max := (stocks[currency][price.1].total > v_max) ? stocks[currency][price.1].total : v_max
			max2 := (stocks[currency][price.1].max > max2) ? stocks[currency][price.1].max : max2
		}
		listings[currency].stocks.max := V1Array(v_max, max2), listings[currency].decimals := max_decimals
		For price, entries in listings[currency].prices
			count += entries, max_listings := (entries > max_listings) ? entries : max_listings
		listings[currency].prices := list.Clone()
		average := listings[currency].stats := V1Array(list.1.1, median, list[list.Count()].1), listings[currency].listings := V1Array(count, max_listings)
		vars.stash[tab][item].prices[pCheck] := average.2
		vars.stash[tab][item].source.3[pCheck] := listings[currency].Clone()
	}
	Return IsObject(average)
}

Stash_PriceHistory(v_gui_name, x, y, h, wSlice, data, &min_max)
{
	global vars, settings

	max_percent := style := xControl := yControl := wControl := hControl := ""
	If !IsObject(data) || Blank(x . h . wSlice) || !IsNumber(x + h + wSlice)
		Return 0
	For index, percent in data
		max_percent := (Abs(percent) > max_percent) ? Abs(percent) : max_percent
	hScaled := (h//2) / Max(max_percent, 1)
	yLine1 := y + h//2 - 1, yLine2 := y + h//2 + 1, min_max := V1Array(0, 0, 0)
	hwnd := LLKGui.Add(v_gui_name, "Progress", "Disabled BackgroundWhite x" x " y" yLine1 " w" data.Count() * wSlice " h2", 0)
	For index, percent in data
	{
		style := (index = 1 ? "x" x : "x+0") " Disabled Vertical HWNDhwnd Background" (index = data.MaxIndex() ? "B266FF" : (percent >= 0 ? "Lime" : "Red")), y := !percent ? h//2 : (percent < 0 ? yLine2 : yLine1 + 1 - Abs(percent) * hScaled)
		hwnd := LLKGui.Add(v_gui_name, "Progress", style " y" y " w" wSlice " h" Abs(percent) * hScaled, 0)
		EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
		xControl -= x, min_max.2 := percent
		If (percent > 0)
			min_max.1 := (percent > min_max.1) ? percent : min_max.1
		Else min_max.3 := (percent < min_max.3) ? percent : min_max.3
		min_max := V1Array(V1Round(min_max.1, 1), V1Round(percent, 1), V1Round(min_max.3, 1))
	}
	min_max := V1Array(min_max.1 "%", min_max.2 "%", min_max.3 "%")
	Return xControl + wControl
}

Stash_PriceIndex(cHWND, currency := "")
{
	global vars, settings
	static toggle := 0, xMain := "", yMain := "", wMain := "", last_currency := ""

	ErrorLevel := check := control := prev_selection := v_object := iPrice := listed_bulk0 := listed_bulk := ""
	listed_price0 := listed_price := wListing_header := hListing_header := wStock := hStock := wStock2 := hStock2 := ""
	wStock3 := hStock3 := wToggle := hToggle := wPrice := hPrice := wListings := hListings := ""
	added := hwnd := pListings := hwnd2 := xLast := yLast := wLast := hLast := ""
	height := ""
	If (cHWND = "destroy")
	{
		LLK_Overlay(vars.hwnd.stash_index.main, "destroy"), vars.hwnd.stash_index.main := ""
		Return
	}

	currencies := V1Array("chaos", "exalt", "divine"), tab := vars.stash.active, width := settings.stash.fWidth2 * 5, item := vars.stash.hover
	If currency && !LLK_HasVal(currencies, currency)
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
		check := LLK_HasVal(vars.hwnd.stash_index, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
		If V1InStr(check, "indexpick_")
		{
			prev_selection := vars.stash[tab][item].prices[(currency := LLK_HasVal(currencies, last_currency))]
			LLKGui.Control("+cWhite", vars.hwnd.stash_index["indexpick_" prev_selection])
			LLKGui.Control("movedraw", vars.hwnd.stash_index["indexpick_" prev_selection])
			vars.stash[tab][item].prices[currency] := control
			v_object := vars.stash[tab][item].source.3[currency], iPrice := LLK_HasVal(v_object.prices, control,,,, 1, 1)
			listed_bulk0 := listed_bulk := v_object.prices[iPrice].3, listed_price0 := listed_price := v_object.prices[iPrice].2
			v_object.bulk := V1Array(listed_bulk, listed_price)
			While settings.stash.min_trade && (currency = 1 && listed_price0 < settings.stash.min_trade) && (listed_price0 + listed_price <= 1200) && (listed_bulk0 + listed_bulk <= vars.stash.available0)
				listed_bulk0 += listed_bulk, listed_price0 += listed_price
			listed_bulk := listed_bulk0, listed_price := listed_price0
			LLKGui.Control("+cLime", cHWND)
			LLKGui.Control("movedraw", cHWND)
			LLKGui.Control("", vars.hwnd.stash_picker["bulksize_" currency], listed_bulk)
			LLKGui.Control("", vars.hwnd.stash_picker["bulkprice_" currency], LLK_TrimDecimals(listed_price))
			Return
		}
		Else If (check = "stock")
			ErrorLevel := EUI_Status(IniWrite, (settings.stash.index_stock := !settings.stash.index_stock), "ini" vars.poe_version "\stash-ninja.ini", "settings", "show stock in index")
	}
	Else
	{
		EUI_Position(WinGetPos, &xMain, &yMain, &wMain, , "ahk_id " vars.hwnd.stash_picker.main)
		last_currency := currency ? currency : last_currency
	}

	v_array := vars.stash[tab][item].source.3[(pCheck := LLK_HasVal(currencies, last_currency))]
	v_max := v_array.listings.2, max_stock := v_array.stocks.max.1, max_stock2 := v_array.stocks.max.2
	toggle := !toggle, v_GUI_name := "stash_priceindex" toggle, vals := V1Array(Lang_Trans("global_price")), counts := V1Array(v_array.listings.1)
	hwnd_index := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI_name, "s" settings.stash.fSize - 2 " cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, -1, -1)
	hwnd_old := vars.hwnd.stash_index.main, vars.hwnd.stash_index := V1Map("main", hwnd_index)
	LLK_PanelDimensions(V1Array(v_array.listings.1 " " Lang_Trans("stash_open") "  >"), settings.stash.fSize - 2, &wListing_header, &hListing_header)
	LLK_PanelDimensions(V1Array(v_array.stocks.max.1), settings.stash.fSize - 2, &wStock, &hStock), LLK_PanelDimensions(V1Array(v_array.stocks.max.2), settings.stash.fSize - 2, &wStock2, &hStock2)
	LLK_PanelDimensions(V1Array(Lang_Trans("stash_stock"), Lang_Trans("global_all"), Lang_Trans("stash_solo")), settings.stash.fSize - 2, &wStock3, &hStock3)
	LLK_PanelDimensions(V1Array(">"), settings.stash.fSize - 2, &wToggle, &hToggle), wStock3 := Max(wStock, wStock2, wStock3)
	cBars := settings.stash.cBars.1, cBars2 := settings.stash.cBars.2, cBars3 := settings.stash.cBars.3
	For index, val in v_array.prices
		If (index <= settings.stash.indexes)
			counts.Push(val.0), vals.Push(V1Round(val.1, v_array.decimals))

	LLK_PanelDimensions(vals, settings.stash.fSize - 2, &wPrice, &hPrice), LLK_PanelDimensions(counts, settings.stash.fSize - 2, &wListings, &hListings), prev := ""
	For index, val in v_array.prices
	{
		If !added
		{
			LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Section Border Center w" wPrice, Lang_Trans("global_price"))
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" wListing_header - wToggle - 1 " Border BackgroundTrans gStash_PriceIndex  Center w" wToggle, (settings.stash.index_stock ? "<" : ">"))
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" cBars3, 100)
			LLKGui.Add(v_GUI_name, "Text", "ys x" wPrice - 2 " Border Left w" wListing_header, " " v_array.listings.1 " " Lang_Trans("stash_open") "  >")
			vars.hwnd.stash_index.stock := hwnd
			If settings.stash.index_stock
			{
				LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans Center w" wStock3*2 - 1, Lang_Trans("stash_stock"))
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" cBars3, 100)
			}
		}
		pListings := (vars.stash[tab][item].prices[pCheck] = val.1)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section BackgroundTrans gStash_PriceIndex  Border Right w" wPrice . (pListings ? " cLime" : ""), V1Round(val.1, v_array.decimals) " ")
		LLKGui.Font(v_GUI_name, "norm")
		If (v_array.stats.2 = val.1)
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled cBlack BackgroundYellow", 100)
		LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Right w" wListings, val.0 " ")
		hwnd2 := LLKGui.Add(v_GUI_name, "Text", "xp yp Border  BackgroundTrans w" wListing_header, "")
		hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled  BackgroundBlack Range0-" v_max " c" cBars, val.0)
		vars.hwnd.stash_index["indexpick_" val.1] := hwnd, added := 1
		If settings.stash.index_stock
		{
			LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans Right w" wStock3, v_array.stocks[val.1].1 " ")
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack Range0-" max_stock " c" (v_array.stocks[val.1].1 = max_stock ? cBars2 : cBars), v_array.stocks[val.1].1)
			LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans Right w" wStock3, v_array.stocks[val.1].2 " ")
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack Range0-" max_stock2 " c" (v_array.stocks[val.1].2 = max_stock2 ? cBars2 : cBars), v_array.stocks[val.1].2)
		}
		If (index = settings.stash.indexes)
			Break
	}

	ago := (A_TickCount - vars.stash[tab][item].source.2[pCheck])//1000
	EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd2)
	LLKGui.Add(v_GUI_name, "Text", "xs Section Border Center w" xLast + wLast, "t+" FormatSeconds(ago, 0))
	If settings.stash.index_stock
	{
		LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans Center w" wStock3, Lang_Trans("global_all"))
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" cBars3, 100)
		LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans Center w" wStock3, Lang_Trans("stash_solo"))
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" cBars3, 100)
	}
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , , &height, "ahk_id " hwnd_index)
	LLKGui.Show(v_GUI_name, "x" xMain + wMain " y" (yMain + height >= vars.monitor.y + vars.monitor.h ? vars.monitor.y + vars.monitor.h - height : yMain))
	LLK_Overlay(hwnd_index, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Stash_PriceInfo(v_GUI_name, xAnchor, yAnchor, item, val, trend := 1, currency := 0)
{
	global vars, settings
	static last_currency := V1Map()

	wMarket := hMarket := wValue := hwnd := wClose := wEdit := color := pNote := ""
	listed_price := listed_bulk := prices := iPrice := listed_price0 := listed_bulk0 := hwnd2 := gLabel := ""
	text := xAnchor2 := yAnchor2 := xLast := yLast := wLast := hLast := wMax := ""
	min_max := wTrend := hTrend := style := dimensions := lCount := max_limit := width := ""
	height := pCheck := retry := hwnd1 := ""
	available := vars.stash.available, available0 := vars.stash.available0, max_stack := vars.stash.max_stack, note := vars.stash.note, tab := vars.stash.active
	exalt := settings.stash.show_exalt, lines := 0, trend_data := vars.stash[tab][item].trend.Clone(), bulk_sizes := V1Array()

	LLKGui.Font(v_GUI_name, "s" settings.stash.fSize)
	If !trend
	{
		LLK_PanelDimensions(V1Array("@777.777777`n"), settings.stash.fSize, &wMarket, &hMarket)
		wValue := wMarket + hMarket

		hwnd := LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Hidden  Border Center BackgroundTrans", " x ")
		EUI_Position(ControlGetPos, , , &wClose, , hwnd)
		LLKGui.Font(v_GUI_name, "s" settings.stash.fSize - 4)
		hwnd := LLKGui.Add(v_GUI_name, "Edit", "Hidden Disabled  x-1 y-1", "777777")
		EUI_Position(ControlGetPos, , , &wEdit, , hwnd)
		LLKGui.Font(v_GUI_name, "s" settings.stash.fSize)

		hwnd := LLKGui.Add(v_GUI_name, "Text", "x-1 y-1 Section BackgroundTrans Center  Border w" wEdit, Lang_Trans("stash_sell"))
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack c" settings.stash.cBars.3 " Border w" wEdit, 100)
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Center  Border w" wEdit, Lang_Trans("stash_sell", 2))
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack c" settings.stash.cBars.3 " Border w" wEdit, 100)
		last_currency[item] := currency ? currency : last_currency[item]
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border Center  BackgroundTrans w" wValue - wClose, Lang_Trans("stash_value"))
		LLKGui.Add(v_GUI_name, "Text", "ys Border Center gStash_PricePicker", " x ")
	}
	Else LLK_PanelDimensions(V1Array(V1Round(val.prices.1, 2), V1Round(val.prices.2, 2), V1Round(val.prices.3, 2), ".`n."), settings.stash.fSize, &wMarket, &hMarket)

	For index, cType in V1Array("chaos", "exalted", "divine")
	{
		If (cType = "exalted") && !exalt || !trend && (item = cType " orb") || !trend && (val.prices[index] > 1200*1.1)
			Continue
		lines += 1, color := (val.source.1 = "trade" && val.source.2[index]) ? " cLime" : ""

		If !trend
		{
			If V1InStr(note, cType)
			{
				Loop Parse note
					If IsNumber(A_LoopField) || V1InStr("/.", A_LoopField)
						pNote .= A_LoopField
				pNote := V1Split(pNote, "/",, 2), listed_price := pNote.1, listed_bulk := pNote.2 ? pNote.2 : 1, vars.stash[tab][item].prices[index] := V1Round(listed_price/listed_bulk, 6)
				val.source.3[index].bulk := V1Array(listed_bulk, listed_price)
				color := " cAqua"
			}
			Else If IsObject(prices := val.source.3[index].prices)
				iPrice := LLK_HasVal(prices, val.prices[index],,,, 1, 1), listed_price0 := listed_price := prices[iPrice].2, listed_bulk0 := listed_bulk := prices[iPrice].3
			Else listed_bulk0 := listed_bulk := 1, listed_price0 := listed_price := val.prices[index]

			If (index = last_currency[item]) && IsObject(val.source.3[index].prices)
			{
				If !V1InStr(note, cType)
				{
					While settings.stash.min_trade && (cType = "chaos" && listed_price0 < settings.stash.min_trade) && (listed_price0 + listed_price <= 1200) && (listed_bulk0 + listed_bulk <= max_stack * 60) && (listed_bulk0 + listed_bulk <= available0)
						listed_bulk0 += listed_bulk, listed_price0 += listed_price
					listed_bulk := listed_bulk0, listed_price := listed_price0
				}
				LLKGui.Font(v_GUI_name, "s" settings.stash.fSize - 4)
				hwnd := LLKGui.Add(v_GUI_name, "Edit", "xs Section Limit Number gStash_PricePicker cBlack Center h" Ceil(hMarket/2) "  w" wEdit, listed_bulk)
				hwnd2 := LLKGui.Add(v_GUI_name, "Edit", "ys Limit gStash_PricePicker cBlack Center h" Ceil(hMarket/2) "  w" wEdit, LLK_TrimDecimals(listed_price))
				LLKGui.Font(v_GUI_name, "s" settings.stash.fSize)
				vars.hwnd.stash_picker["bulksize_" index] := hwnd, vars.hwnd.stash_picker["bulkprice_" index] := hwnd2
				gLabel := (listed_price <= 1200 && listed_bulk <= max_stack * 60 && listed_bulk <= available0) || (available = -1) ? " gStash_PricePicker" (available = -1 ? " cYellow" : "") : " cRed"
				hwnd := LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans  Border Center w" wEdit*2 - 1 . gLabel, Lang_Trans("global_confirm"))
				vars.hwnd.stash_picker["confirm_" index] := hwnd
			}
			Else
			{
				LLKGui.Add(v_GUI_name, "Text", "xs Border BackgroundTrans Section w" wEdit " h" hMarket, " ")
				LLKGui.Add(v_GUI_name, "Text", "ys Border BackgroundTrans wp hp", " ")
			}
			text := (available > 1 || available = -1) ? V1Round(Abs(available) * val.prices[index], 2) " `n@" LLK_TrimDecimals(val.prices[index]) : V1Round(val.prices[index], 2)
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys Border Right BackgroundTrans  w" wMarket " h" hMarket . (available > 1 || available = -1 ? "" : " 0x200") . color, text " ")
			vars.hwnd.stash_picker["value_" index] := hwnd
		}
		Else hwnd := LLKGui.Add(v_GUI_name, "Text", "Right " (index != 1 ? "xs " : "x+" settings.stash.fWidth " yp+" settings.stash.fWidth + 0) " Section BackgroundTrans  w" wMarket " h" hMarket " 0x200" color, V1Round(val.prices[index], 2) " ")

		If !vars.pics.stashninja[cType "2"]
			vars.pics.stashninja[cType "2"] := LLK_ImageCache("img\GUI\currency\" cType . vars.poe_version ".png",, hMarket - (!trend ? 2 : 0))
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys  BackgroundTrans h" hMarket - (!trend ? 2 : 0) " w-1" (!trend ? " Border gStash_PricePicker" : ""), "HBitmap:*" vars.pics.stashninja[cType "2"])
		If !trend
			vars.hwnd.stash_picker["tradecheck_" cType] := hwnd
		If (lines = 1)
			EUI_Position(ControlGetPos, &xAnchor2, &yAnchor2, , , hwnd)
		EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd)
		wMax := (wLast > wMax) ? wLast : wMax
	}

	If trend
	{
		If trend_data.Count() && settings.stash.history
		{
			wMax += Stash_PriceHistory(v_GUI_name, xLast + wMax, yAnchor + settings.stash.fWidth, yLast + hLast - yAnchor - settings.stash.fWidth, settings.stash.fWidth, trend_data, &min_max)
			LLK_PanelDimensions(min_max, settings.stash.fSize, &wTrend, &hTrend,,, 0)
			For index, mm in min_max
			{
				style := (index = 1 ? "Section x" xLast + wMax + settings.stash.fWidth//2 " y" yAnchor2 : "xs"), color := (index = 2) ? " cB266FF" : (index = 1 ? " cLime" : " cRed")
				If (index = 1)
					wMax := 0
				text := (mm = "0.0%" && index != 2 || index = 1 && mm = min_max[index + 1] || index = 3 && mm = min_max[index - 1]) ? "" : mm
				hwnd := LLKGui.Add(v_GUI_name, "Text", style " BackgroundTrans  Right 0x200 w" wTrend " h" hMarket * (!exalt ? 2/3 : 1) . color, text)
				EUI_Position(ControlGetPos, &xLast, , &wLast, , hwnd)
				wMax := (wLast > wMax) ? wLast : wMax
			}
		}
		LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Border x" xAnchor " y" yAnchor " w" xLast + wMax - xAnchor + settings.stash.fWidth * 1.5 " h" yLast + hLast - yAnchor + settings.stash.fWidth)
		LLKGui.Add(v_GUI_name, "Progress", "BackgroundBlack Disabled xp yp wp hp", 0)
		LLKGui.Font(v_GUI_name, "s" settings.stash.fSize2)
		LLKGui.Add(v_GUI_name, "Text", "xs y+-1 Border Center BackgroundTrans wp", item)
		LLKGui.Add(v_GUI_name, "Progress", "BackgroundBlack Disabled xp yp wp hp", 0)
	}
	Else
	{
		dimensions := V1Array(), lCount := settings.stash.rate_limits.limits.Count()
		For limit in settings.stash.rate_limits.limits
			max_limit := limit, dimensions.Push(limit)
		LLK_PanelDimensions(dimensions, settings.stash.fSize, &width, &height)
		If (pCheck := settings.stash.rate_limits.limits) || (settings.stash.retry > A_Now)
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "Section xs y+0 Border BackgroundTrans Center " (pCheck ? " w" xLast + wLast + 1 - (width*lCount - (lCount - 1)) : ""), (pCheck ? "" : " ") . Lang_Trans("stash_limits") . (pCheck ? "" : " "))
			If (settings.stash.retry > A_Now)
			{
				retry := settings.stash.retry
				retry := EUI_Value(DateDiff, retry, A_Now, "seconds")
			}
			Else retry := 0
			hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack  cMaroon Range0-" retry, retry)
			vars.hwnd.stash_picker.tradecheck := hwnd, vars.hwnd.stash_picker.retry := hwnd1
		}
		For limit, v_array in settings.stash.rate_limits.limits
		{
			LLKGui.Add(v_GUI_name, "Text", "ys Border Center BackgroundTrans w" width, limit)
			color := (v_array.1 >= v_array.2 * 0.66) ? "Maroon" : (v_array.1 >= v_array.2 * 0.33) ? "CC6600" : "Green"
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp BackgroundBlack Border  Range0-" v_array.2 " c" color, v_array.1)
			vars.hwnd.stash_picker["ratelimit_" limit] := hwnd
		}
		EUI_Position(ControlGetPos, , &yLast, , &hLast, hwnd)
		If vars.stash.note
		{
			LLKGui.Add(v_GUI_name, "Text", "x-1 y+0 Border Center BackgroundTrans w" xLast + wLast, " " Lang_Trans("stash_reminder") " ")
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack cMaroon", 100)
		}
	}
}

Stash_PricePicker(cHWND := "")
{
	global vars, settings
	static toggle := 0, available := "", available0 := "", max_stack := "", last_currency := ""

	check := control := currencies := v_object := listed_bulk0 := listed_bulk := listed_price0 := listed_price := ""
	bulk := ErrorLevel := price := curr := valid := currency := ID := trade_check := ""
	tradecheck_status := index_check := loopfield_copy := w := h := xPos := yPos := ""
	item := vars.stash.hover, tab := vars.stash.active, vars.stash.note := V1InStr(A_Clipboard, "`nnote:")
	If (cHWND = "destroy" || item = "chaos orb")
	{
		LLK_Overlay(vars.hwnd.stash_picker.main, "destroy"), vars.hwnd.stash_picker.main := ""
		Return
	}

	If !Blank(cHWND)
	{
		check := LLK_HasVal(vars.hwnd.stash_picker, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), currencies := V1Array("chaos", "exalt", "divine")
		If V1InStr("+-,reset", cHWND)
		{
			check := LLK_HasVal(vars.hwnd.stash_picker, vars.general.cMouse), control := V1SubStr(check, V1InStr(check, "_") + 1)
			v_object := vars.stash[tab][item].source.3[control], listed_bulk0 := listed_bulk := v_object.bulk.1, listed_price0 := listed_price := v_object.bulk.2
			bulk := LLK_ControlGet(vars.hwnd.stash_picker["bulksize_" control])
			If (cHWND = "-" && bulk - listed_bulk < 1) || (cHWND = "+") && ((bulk + listed_bulk)/listed_bulk * listed_price > 1200 || available > 0 && bulk + listed_bulk > available0)
				Return
			Else If (cHWND = "reset" && control = 1) && settings.stash.min_trade
			{
				While (listed_price0 < settings.stash.min_trade) && (listed_price0 + listed_price <= 1200) && (listed_bulk0 + listed_bulk <= vars.stash.available0)
					listed_bulk0 += listed_bulk, listed_price0 += listed_price
				bulk := listed_bulk := listed_bulk0, listed_price := listed_price0
			}
			Else bulk := (cHWND = "reset") ? listed_bulk : (cHWND = "-") ? bulk - listed_bulk : bulk + listed_bulk
			LLKGui.Control("", vars.hwnd.stash_picker["bulksize_" control], bulk)
			LLKGui.Control("", vars.hwnd.stash_picker["bulkprice_" control], (cHWND = "reset" || bulk/listed_bulk = 1) ? LLK_TrimDecimals(bulk/listed_bulk * listed_price) : V1Round(bulk/listed_bulk * listed_price))
			Return
		}
		Else If V1InStr(check, "confirm_")
		{
			ErrorLevel := !KeyWait("LButton")
			price := LLK_ControlGet(vars.hwnd.stash_picker["bulkprice_" control]), bulk := LLK_ControlGet(vars.hwnd.stash_picker["bulksize_" control]), curr := currencies[control]
			bulk := (bulk = 1) ? "" : "/" bulk
			A_Clipboard := "~price " LLK_TrimDecimals(price) . bulk " " curr . (control = 2 ? "ed" : "")
			Stash_PricePicker("destroy"), vars.stash.enter := 0
			EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
			ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
			SendInput("^{a}")
			Sleep(50)
			SendInput("^{v}{Enter}")
			Return
		}
		Else If (V1SubStr(check, 1, 4) = "bulk")
		{
			valid := 1, price := LLK_ControlGet(vars.hwnd.stash_picker["bulkprice_" control]), bulk := LLK_ControlGet(vars.hwnd.stash_picker["bulksize_" control])
			v_object := vars.stash[tab][item].source.3[control], listed_bulk := v_object.bulk.1, listed_price := v_object.bulk.2
			If !price || !bulk || (bulk > 1) && V1InStr(price, ".") || (bulk > available0) || (price > 1200)
				valid := (available = -1) ? 1 : 0
			LLKGui.Control("Text", vars.hwnd.stash_picker["value_" control], V1Round(Abs(available) * (price/bulk), 2) " " (available > 1 || available = -1 ? "`n@" LLK_TrimDecimals(price/bulk) " " : ""))
			LLKGui.Control("+c" (price != bulk/listed_bulk * listed_price ? "Yellow" : "Lime"), vars.hwnd.stash_picker["value_" control])
			LLKGui.Control("movedraw", vars.hwnd.stash_picker["value_" control])
			LLKGui.Control("+c" (valid ? (available = -1 ? "Yellow" : "White") " +gStash_PricePicker" : "Red -g"), vars.hwnd.stash_picker["confirm_" control])
			LLKGui.Control("movedraw", vars.hwnd.stash_picker["confirm_" control])
			Return
		}
		Else If (A_GuiControl = " x ")
		{
			ErrorLevel := !KeyWait("LButton")
			Stash_PricePicker("destroy"), vars.stash.enter := 0, Stash_PriceIndex("destroy")
			Return
		}
		Else If V1InStr(check, "tradecheck_")
		{
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
			If !vars.stash[tab][item].source.2[(currency := LLK_HasVal(currencies, control))] || (vars.system.click = 2)
			{
				If (settings.stash.retry > A_Now)
					Return
				If WinExist("ahk_id " vars.hwnd.stash_index.main)
					EUI_Status(WinActivate, "ahk_id " vars.hwnd.stash_index.main)
				ErrorLevel := !KeyWait("LButton")
				ErrorLevel := !KeyWait("RButton")
				If IsObject(vars.stash[tab][item])
					ID := vars.stash[tab][item].ID
				If ID
					Try trade_check := HTTPtoVar(ID, "exchange", (control = "exalt") ? "exalted" : control)
				If !IsObject(trade_check)
				{
					LLK_ToolTip(Lang_Trans("global_fail"),,,,, "red")
					Return
				}
				Else (tradecheck_status := Stash_PriceFetchTrade(trade_check)), index_check := vars.stash[tab][item].source.2[currency]
			}
			Else If (vars.system.click = 1)
			{
				If WinExist("ahk_id " vars.hwnd.stash_index.main) && (currency = last_currency)
				{
					Stash_PriceIndex("destroy")
					Return
				}
				Stash_PriceIndex(1, control)
				If (currency = last_currency)
					Return
			}
			last_currency := currency
		}
	}
	Else
	{
		If !V1InStr(A_Clipboard, Lang_Trans("items_stack"))
			available := max_stack := -1
		Else available := V1SubStr(A_Clipboard, V1InStr(A_Clipboard, Lang_Trans("items_stack")) + StrLen(Lang_Trans("items_stack")) + 1),	max_stack := V1SubStr(available, V1InStr(available, "/") + 1) , max_stack := V1SubStr(max_stack, 1, V1InStr(max_stack, "`r") - 1), available := V1SubStr(available, 1, V1InStr(available, "/") - 1)
	}
	ErrorLevel := !KeyWait("RButton")
	toggle := !toggle, v_GUI_name := "stash_pricepicker" toggle, note := vars.stash.note := vars.stash.note ? V1SubStr(A_Clipboard, vars.stash.note + 7) : ""

	For key, val in V1Map("available", available, "max_stack", max_stack)
		Loop Parse val
			loopfield_copy := IsNumber(A_LoopField) || (A_LoopField = "-") ? A_LoopField : "", %key% := (A_Index = 1) ? loopfield_copy : %key% . loopfield_copy
	vars.stash.available := available, vars.stash.max_stack := max_stack, available0 := vars.stash.available0 := (available/max_stack > 60) ? max_stack * 60 : available
	hwnd_stash := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI_name, "s" settings.stash.fSize - 2 " cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, -1, -1)

	hwnd_old := vars.hwnd.stash_picker.main, vars.hwnd.stash_picker := V1Map("main", hwnd_stash)
	Stash_PriceInfo(v_GUI_name, 0, 0, item, vars.stash[tab][item], 0, currency)
	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " hwnd_stash)
	xPos := vars.client.x + vars.stash[tab][item].coords.1 + vars.stash[tab].box//2 - w//2, xPos := (xPos < vars.monitor.x) ? vars.monitor.x : xPos
	yPos := vars.client.y + vars.stash[tab][item].coords.2 - h - settings.stash.fWidth, yPos := (yPos < vars.monitor.y) ? vars.monitor.y : yPos
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(hwnd_stash, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	If settings.stash.rate_limits.timestamp || (settings.stash.retry > A_Now)
		Stash_RateTick(1)
	If (tradecheck_status > 0) && index_check
		Stash_PriceIndex(1, control)
	If (tradecheck_status = 0)
		LLK_ToolTip(Lang_Trans("stash_nolistings"), 2,,,, "yellow"), Stash_PriceIndex("destroy")
	If (tradecheck_status = -1)
		LLK_ToolTip(Lang_Trans("global_error"),,,, "Red")
}

Stash_RateTick(mode := 0)
{
	global vars, settings
	static limits := ""
	retry := ErrorLevel := tick := limit := interval := color := ""
	start := A_TickCount
	If mode
	{
		SetTimer(Stash_RateTick, 0)
		limits := settings.stash.rate_limits.limits.Clone()
	}
	elapsed := (A_TickCount - settings.stash.rate_limits.timestamp)//1000
	If settings.stash.retry
	{
		If (settings.stash.retry >= A_Now)
		{
			retry := settings.stash.retry
			retry := EUI_Value(DateDiff, retry, A_Now, "seconds")
			LLKGui.Control("", vars.hwnd.stash_picker.retry, retry)
		}
		Else
		{
			settings.stash.retry := 0
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\stash-ninja.ini", "settings", "retry")
		}
	}

	If !settings.stash.retry
		For key, v_array in settings.stash.rate_limits.limits
		{
			tick := Ceil(key/Max(1, v_array.1)), limit := limits[key].1 - elapsed//tick, limit := (limit <= 0) ? "" : limit, limits[key].1 := limit
			interval := !interval && limits[key].1 ? key*1000 : interval, interval := (tick && tick*1000 < interval) ? tick*1000 : interval, color := (limit >= limits[key].2 * 0.66) ? "Maroon" : (limit >= limits[key].2 * 0.33) ? "CC6600" : "Green"
			LLKGui.Control("", vars.hwnd.stash_picker["ratelimit_" key], limit)
			LLKGui.Control("+c" color, vars.hwnd.stash_picker["ratelimit_" key])
		}
	If interval || !Blank(retry)
		SetTimer(Stash_RateTick, !Blank(retry) ? -1000 : -interval)
}

Stash_Selection(cHWND := "") ; GeForce Now
{
	global vars, settings

	check := width := height := hwnd := ""
	If !settings.features.stash
		Return
	If cHWND
		check := LLK_HasVal(vars.hwnd.stash_selection, cHWND)
	If check
	{
		Stash(check)
		LLKGui.Destroy("stash_selection")
		Return
	}
	dimensions := V1Array(), dimensions0 := V1Array()
	hwndGUI := LLKGui.New("stash_selection", "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ")
	LLKGui.Font("stash_selection", "s" settings.stash.fSize - 2 " cWhite", vars.system.font)
	LLKGui.Color("stash_selection", "Black")
	LLKGui.Margin("stash_selection", 0, 0)

	For tab in vars.stash.tabs
		dimensions.Push(Lang_Trans("m_stash_" tab)), dimensions0.Push(tab)
	LLK_PanelDimensions(dimensions, settings.stash.fSize, &width, &height), vars.hwnd.stash_selection := V1Map("main", hwndGUI)
	For index, tab in dimensions
	{
		hwnd := LLKGui.Add("stash_selection", "Text", "xs Section gStash_selection  w" width, " " tab " ")
		vars.hwnd.stash_selection[dimensions0[index]] := hwnd
	}
	LLKGui.Show("stash_selection", "x" vars.general.xMouse - width//2 " y" vars.general.yMouse - settings.stash.fHeight)
	ErrorLevel := !WinWait("ahk_id " hwndGUI)
	While WinActive("ahk_id " hwndGUI)
		Sleep(100)
	LLKGui.Destroy("stash_selection")
}
