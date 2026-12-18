Init_statlas()
{
	global vars, settings

	ErrorLevel := check := font_height := font_width := ""
	If !vars.poe_version
		Return

	If !FileExist("ini" vars.poe_version "\statlas.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\statlas.ini", "settings")
	If !IsObject(settings.statlas)
		settings.statlas := V1Map()

	ini := IniBatchRead("ini" vars.poe_version "\statlas.ini")
	settings.statlas.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	settings.statlas.tier := settings.statlas.tier0 := !Blank(check := ini.settings["filter tier"]) ? check : 15
	settings.statlas.maptracker := !Blank(check := ini.settings["include map-tracker data"]) ? check : (settings.features.maptracker ? 1 : 0)
	settings.statlas.debug := !Blank(check := ini.settings["enable trouble-shooting"]) ? check : 0
	settings.statlas.zoom := settings.statlas.zoom0 := !Blank(check := ini.settings.zoom) ? check : 0.25
	LLK_FontDimensions(settings.statlas.fSize, &font_height, &font_width), settings.statlas.fWidth := font_width, settings.statlas.fHeight := font_height
}

Statlas()
{
	global vars, settings, db

	line := ""
	If !IsObject(db.maps)
		DB_Load("maps")

	x := vars.general.xMouse - vars.client.x - vars.client.h//6, y := vars.general.yMouse - vars.client.y + V1Round(vars.client.h * 0.03), w := vars.client.h//3, h := V1Round(vars.client.h/22)
	text := OCR_Start(x, y, w, h, (settings.statlas.debug ? "ALT" : ""))
	If !text
		Return

	text := V1StrReplace(text, "  ", " ")
	vars.statlas := V1Map()

	Loop Parse text, "`n", "`" `r`t`""
		If A_LoopField
		{
			line := A_LoopField
			If !vars.statlas.map
			{
				For key, val in db.maps.maps
					If V1RegExMatch(val.name, "i)^" V1StrReplace(line, " ", ".*") "$")
					{
						vars.statlas.map := V1Array(key, val.name)
						vars.statlas.boss := val.boss
						Continue 2
					}
				Continue
			}
		}

	LLKGui.Destroy("ocr_comms")
	If !vars.statlas.map
		Return
	Else Return 1
}

Statlas_GUI(mode := "")
{
	global vars, settings, db
	static toggle := 0, wColumn := "", wColumns := "", lang := V1Array("global_maps", "maptracker_time", "mapinfo_rip", "statlas_kills"), xPos := "", yPos := "", wait := "", fSize := ""

	filecheck := stats := timeframe := mapname := pCheck := remove := dimensions := hColumns := ""
	hColumn := filters_column := wFilters := hFilters := hwnd := xTier := yTier := wTier := ""
	hTier := xFirst := yFirst := xLast := yLast := wLast := hLast := width := ""
	height := ""
	If wait
		Return

	mode0 := mode, wait := vars.statlas.wait := 1
	If V1InStr(mode, "tier_")
		If V1InStr(mode, "minus") && (settings.statlas.tier = 1) || V1InStr(mode, "plus") && (settings.statlas.tier = 18)
		{
			wait := 0
			Return
		}
		Else settings.statlas.tier += V1InStr(mode, "plus") ? 1 : -1, mode := ""

	If V1InStr(mode, "zoom_")
		If V1InStr(mode, "minus") && (V1Round(settings.statlas.zoom, 2) = 0.20) || V1InStr(mode, "plus") && (V1Round(settings.statlas.zoom, 2) = 0.50) || (LLK_IsBetween(vars.general.xMouse, vars.statlas.coords.1, vars.statlas.coords.3) && LLK_IsBetween(vars.general.yMouse, vars.statlas.coords.2, vars.statlas.coords.4))
		{
			wait := 0
			Return
		}
		Else settings.statlas.zoom += V1InStr(mode, "plus") ? 0.05 : -0.05, mode := ""

	toggle := !toggle, v_GUI_name := "statlas" toggle
	v_map := vars.statlas.map, boss := vars.statlas.boss
	league := LLK_MaxIndex(vars.maptracker.leagues)
	hwnd_statlas := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI_name, "s" settings.statlas.fSize " cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	hwnd_old := vars.hwnd.statlas.main, vars.hwnd.statlas := V1Map("main", hwnd_statlas)

	If !IsObject(vars.maptracker.entries)
		Maptracker_LogsLoad()

	If V1InStr(mode0, "zoom_")
	{
		For key, val in vars.pics.statlas
			DeleteObject(val)
		vars.pics.statlas := V1Map()
	}

	wPics := vars.client.h * settings.statlas.zoom
	If !vars.pics.statlas[v_map.1]
		vars.pics.statlas[v_map.1] := LLK_ImageCache("img\GUI\statlas\" V1StrReplace(V1StrReplace(v_map.1, "unique"), "uberboss_") ".jpg", wPics)
	If (filecheck := FileExist("img\GUI\statlas\" boss ".jpg")) && !vars.pics.statlas[boss]
		vars.pics.statlas[boss] := LLK_ImageCache("img\GUI\statlas\" boss ".jpg", wPics)

	LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Border Center cLime w" wPics * 2 + 4, v_map.2)
	LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundBlack xp yp wp hp", 0)
	LLKGui.Add(v_GUI_name, "Pic", "Section xs y+-1 Border", "HBitmap:*" vars.pics.statlas[v_map.1])
	If filecheck
		LLKGui.Add(v_GUI_name, "Pic", "ys Border", "HBitmap:*" vars.pics.statlas[boss])
	Else
	{
		LLKGui.Add(v_GUI_name, "Text", "ys  wp hp Center 0x200 Border BackgroundTrans", boss)
		LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundBlack xp yp wp hp", 0)
	}

	If !mode && settings.statlas.maptracker
	{
		stats := V1Map()
		For index, val in V1Array("current", "legacy")
			stats[val] := V1Map("runs", 0, "deaths", 0, "deathruns", 0, "run", 0, "kills", 0, "killruns", 0, "total_runs", 0)
		For date, runs in vars.maptracker.entries
		{
			timeframe := LLK_IsBetween(V1StrReplace(date, "/"), league.2, league.3) ? "current" : "legacy"
			stats[timeframe].total_runs += runs.Count()
			For iMaprun, vMaprun in runs
			{
				mapname := (V1InStr(vMaprun.map, ":") ? Trim(V1SubStr(vMaprun.map, V1InStr(vMaprun.map, ":",, 0) + 1), " ") : vMaprun.map)
				While (pCheck := V1InStr(mapname, "("))
					remove := V1SubStr(mapname, pCheck), remove := V1SubStr(remove, 1, V1InStr(remove, ")")), mapname := V1StrReplace(mapname, remove), mapname := Trim(mapname, " ")
				If (mapname = v_map.2 || mapname = Lang_Trans("maps_" boss)) && (vMaprun.tier >= settings.statlas.tier)
				{
					stats[timeframe].run += vMaprun.run, stats[timeframe].runs += 1
					If vMaprun.kills
						stats[timeframe].kills += vMaprun.kills, stats[timeframe].killruns += 1
					If vMaprun.deaths
						stats[timeframe].deaths += vMaprun.deaths, stats[timeframe].deathruns += 1
				}
			}
		}

		For index, val in V1Array("current", "legacy")
		{
			If stats[val].kills
				stats[val].kills := V1Round(stats[val].kills/stats[val].killruns), stats[val].kills := V1Round(stats[val].kills/(stats[val].run/stats[val].runs/60))
			If stats[val].runs
				stats[val].deaths := V1StrReplace(V1Round(stats[val].deathruns/stats[val].runs * 100, 1), ".0") "%" , stats[val].run := FormatSeconds(V1Round(stats[val].run/stats[val].runs), 0)
			Else stats[val].deaths := "0%"
		}

		dimensions := stats.legacy.runs ? V1Array(Lang_Trans("global_league"), Lang_Trans("statlas_legacy")) : V1Array(Lang_Trans("global_league"))
		For index, val in V1Array("runs", "run", "deaths", "kills")
		{
			dimensions.Push(stats.current[val])
			If stats.legacy.runs
				dimensions.Push(stats.legacy[val])
		}
		LLK_PanelDimensions(dimensions, settings.statlas.fSize, &wColumns, &hColumns)
	}

	If !wColumn || (fSize != settings.statlas.fSize)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_maps"), V1StrReplace(Lang_Trans("mapinfo_rip"), ":"), Lang_Trans("maptracker_time"), Lang_Trans("statlas_kills")), settings.statlas.fSize, &wColumn, &hColumn) , wColumn += Mod(wColumn, 2) ? 0 : 1

	If settings.statlas.maptracker
	{
		filters_column := V1Array(Lang_Trans("statlas_filters"), Lang_Trans("global_tier") " " settings.statlas.tier "+")
		LLK_PanelDimensions(filters_column, settings.statlas.fSize, &wFilters, &hFilters)
		LLKGui.Add(v_GUI_name, "Text", "Section xs y+-1 BackgroundTrans Border Center w" wFilters " x" wPics - wColumns - wFilters + 2, Lang_Trans("statlas_filters"))
		LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundBlack xp yp wp hp", 0)
		LLKGui.Add(v_GUI_name, "Text", "xs BackgroundTrans Border Center w" wFilters, Lang_Trans("global_tier") " " settings.statlas.tier "+")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundBlack  xp yp wp hp", 0)
		EUI_Position(ControlGetPos, &xTier, &yTier, &wTier, &hTier, hwnd)
		vars.hwnd.statlas.tier := vars.hwnd.help_tooltips["statlas_tier"] := hwnd

		hwnd := LLKGui.Add(v_GUI_name, "Text", "Section ys BackgroundTrans Border Center  w" wColumns, Lang_Trans("global_league"))
		EUI_Position(ControlGetPos, &xFirst, &yFirst, , , hwnd)
		If stats.legacy.runs
			LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Border Center w" wColumns, Lang_Trans("statlas_legacy"))
		LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Border Center cLime w" wColumn)

		For index, val in V1Array("runs", "run", "deaths", "kills")
		{
			LLKGui.Add(v_GUI_name, "Text", "Section xs BackgroundTrans Right Border w" wColumns, stats.current[val] " ")
			If stats.legacy.runs
				LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Border w" wColumns, " " stats.legacy[val])
			hwnd := LLKGui.Add(v_GUI_name, "Text", "ys BackgroundTrans Border  w" wColumn, " " V1StrReplace(Lang_Trans(lang[index]), ":"))
			EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd)
		}
		LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundBlack x" xFirst " y" yFirst " w" xLast + wLast - xFirst " h" yLast + hLast - yFirst, 0)
	}

	LLKGui.Show(v_GUI_name, "NA x10000 y10000")
	EUI_Position(WinGetPos, , , &width, &height, "ahk_id " hwnd_statlas)
	If !mode0 || V1InStr(mode0, "zoom_")
		xPos := vars.general.xMouse - width//2, yPos := vars.general.yMouse - height - vars.client.h//50
	Gui_CheckBounds(&xPos, &yPos, width, height)
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	vars.statlas.coords := V1Array(xPos + xTier, yPos + yTier, xPos + xTier + wTier, yPos + yTier + hTier)
	LLK_Overlay(hwnd_statlas, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy"), wait := vars.statlas.wait := 0
}
