Init_sanctum()
{
	global vars, settings, JSON

	ErrorLevel := check := fHeight := fWidth := relic_grid := wSnip := hSnip := ""
	If !FileExist("ini" vars.poe_version "\sanctum.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\sanctum.ini", "settings")

	If !IsObject(vars.sanctum)
	{
		vars.sanctum := V1Map("pixels", V1Map(), "targets", V1Map(), "avoid", V1Map(), "avoids", V1Map(), "blocks", V1Map(), "info", V1Map(), "rooms", V1Array(V1Map(), V1Map(), V1Map(), V1Map()))
		If !vars.poe_version
			For outer in V1Array(1, 2, 3, 4)
				For inner in V1Array(1, 2, 3, 4, 5)
					vars.sanctum.rooms[outer][Lang_Trans("sanctum_rooms_" inner "_" outer) ":`n" Lang_Trans("sanctum_rooms_" inner)] := 1

		If !vars.poe_version
			For key, v_array in vars.lang
				If (key = "sanctum_info")
					For index, val in v_array
						vars.sanctum.info[val] := 1
	}

	If !IsObject(settings.sanctum)
		settings.sanctum := V1Map()

	ini := IniBatchRead("ini" vars.poe_version "\sanctum.ini")
	settings.sanctum.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.sanctum.fSize, &fHeight, &fWidth), settings.sanctum.fWidth := fWidth, settings.sanctum.fHeight := fHeight
	settings.sanctum.relics := !Blank(check := ini.settings["enable relic management"]) ? check : 1
	settings.sanctum.cheatsheet := !Blank(check := ini.settings["enable cheat-sheet"]) ? check : 0
	settings.sanctum.gridspacing := V1Round(vars.client.h/240)

	vars.sanctum.pixels.path := !Blank(check := ini.data["pixels path"]) ? json.load(check) : V1Map()
	vars.sanctum.pixels.room := !Blank(check := ini.data["pixels room"]) ? json.load(check) : V1Map()
	vars.sanctum.floor := !Blank(check := ini.data.floor) ? check : 0
	If V1InStr(ini.data["grid snapshot"], "exit") && (V1SubStr(ini.data["grid snapshot"], 1, 1) . V1SubStr(ini.data["grid snapshot"], 0) = "[]")
		vars.sanctum.grid := json.load(ini.data["grid snapshot"])

	h := vars.client.h
	If vars.poe_version
		vars.sanctum.relics := V1Map("search", V1Array(), "coords", V1Map("x", h * (2/15), "x2", -h * (29/60), "y", h * 0.3, "xGrid", h * 0.055, "yGrid", h * 0.055, "wGrid", h * 0.045, "xConfirm", h * 0.1125, "wConfirm", h * 0.125, "yConfirm", h * 0.2708, "hConfirm", h * 0.0375))
	Else vars.sanctum.relics := V1Map("search", V1Array(), "coords", V1Map("x", h * (2/15), "x2", -h * (29/60), "y", h * 0.31, "xGrid", h * 0.055, "yGrid", h * 0.055, "wGrid", h * 0.045, "xConfirm", h * 0.1125, "wConfirm", h * 0.125, "yConfirm", h * 0.2708, "hConfirm", h * 0.0375))

	If !Blank(relic_grid := ini.data["relic grid"]) && (V1SubStr(relic_grid, 1, 1) . V1SubStr(relic_grid, 0) = "[]")
		vars.sanctum.relics.grid := json.load(relic_grid), vars.sanctum.relics.grid0 := relic_grid
	Else
	{
		vars.sanctum.relics.grid := V1Array()
		Loop 20
			vars.sanctum.relics.grid.Push(V1Array())
		vars.sanctum.relics.grid0 := json.dump(vars.sanctum.relics.grid)
	}

	If !vars.poe_version
	{
		wSnip := vars.sanctum.wSnip := V1Round(vars.client.h * 0.8), hSnip := vars.sanctum.hSnip := V1Round(vars.client.h * (5/9))
		vars.sanctum.xSnip := V1Round(vars.client.w//2 - wSnip/2), vars.sanctum.ySnip := V1Round(vars.client.h * (7/45))
		vars.sanctum.wBox := V1Round(hSnip * 0.11), vars.sanctum.hBox := V1Round(hSnip * 0.14)
		vars.sanctum.radius := V1Round(hSnip/40), vars.sanctum.radius2 := V1Round(vars.sanctum.radius * 0.65), vars.sanctum.gap := V1Round(hSnip * 0.035)
		vars.sanctum.relics.items := V1Map("censer relic", V1Array(1, 2), "urn relic", V1Array(2, 1), "processional relic", V1Array(1, 3), "tome relic", V1Array(3, 1), "candlestick relic", V1Array(1, 4), "coffer relic", V1Array(2, 2), "papyrus relic", V1Array(4, 1))
	}
	Else
	{
		wSnip := vars.sanctum.wSnip := V1Round(vars.client.h * (5/6)), hSnip := vars.sanctum.hSnip := V1Round(vars.client.h * 0.5)
		vars.sanctum.xSnip := V1Round(vars.client.w//2 - wSnip/2), vars.sanctum.ySnip := V1Round(vars.client.h * (5/24))
		vars.sanctum.wBox := vars.sanctum.hBox :=  V1Round(vars.client.h * (1/15))
		vars.sanctum.radius := vars.sanctum.radius2 := V1Round(hSnip/40), vars.sanctum.gap := V1Round(hSnip/24)
		vars.sanctum.relics.items := V1Map("urn relic", V1Array(1, 2), "seal relic", V1Array(2, 1), "amphora relic", V1Array(1, 3), "tapestry relic", V1Array(3, 1), "vase relic", V1Array(1, 4), "coffer relic", V1Array(2, 2), "incense relic", V1Array(4, 1))
	}
	vars.sanctum.columns := V1Array(), vars.sanctum.rows := V1Array(), vars.sanctum.column1 := V1Array()

	For index, val in (!vars.poe_version ? V1Array(0, 0.188, 0.37875, 0.57125, 0.76125, 0.9525, 1.144) : V1Array(0, 0.2333, 0.4466, 0.66, 0.8733, 1.0866, 1.3))
		vars.sanctum.columns.Push(Floor(hSnip * val))
	For index, val in (!vars.poe_version ? V1Array(0, 0.09, 0.175, 0.26, 0.345, 0.43, 0.517, 0.6, 0.687, 0.77, 0.86) : V1Array(1/60, 0.1, 11/60, 16/60, 21/60, 26/60, 31/60, 36/60, 41/60, 46/60, 51/60))
		vars.sanctum.rows.Push(Floor(hSnip * val))
	For index, val in (!vars.poe_version ? V1Array(0.225, 0.43, 0.64) : V1Array(5/24, 0.42, 19/30))
		vars.sanctum.column1.Push(Floor(hSnip * val))
}

Sanctum(cHWND := "", v_hotkey := 0)
{
	global vars, settings
	static toggle := 0, dimensions := V1Array(), floors := ""

	ErrorLevel := check := control := v_error := v_floor := color := hwnd := hwnd2 := ""
	wButtons := hButtons := style := hwnd1 := hwnd3 := hwnd12 := hwnd22 := hwnd32 := ""
	xControl := yControl := wControl := hControl := wCheatsheet := xLast := yLast := wLast := ""
	hLast := ""
	If vars.sanctum.scanning
		Return

	If !floors
		floors := !vars.poe_version ? V1Array("cellar", "vaults", "nave", "crypt") : V1Array("sanctum_1", "sanctum_2", "sanctum_3", "sanctum_4")

	If (cHWND = "close")
	{
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.scan)
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.scan2)
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.cal_room)
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.cal_room2)
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.cal_path)
		LLKGui.Control("+Hidden", vars.hwnd.sanctum.cal_path2)
		Sleep(50)
		LLK_Overlay(vars.hwnd.sanctum.main, "hide"), LLK_Overlay(vars.hwnd.sanctum.second, "hide"), vars.sanctum.active := 0
		Return
	}
	Else If (cHWND = "lock")
	{
		vars.sanctum.lock := 1
		LLKGui.Control("-Hidden", vars.hwnd.sanctum.cal_room)
		LLKGui.Control("-Hidden", vars.hwnd.sanctum.cal_room2)
		LLKGui.Control("-Hidden", vars.hwnd.sanctum.cal_path)
		LLKGui.Control("-Hidden", vars.hwnd.sanctum.cal_path2)

		If (vars.sanctum.pixels.path.Count() * vars.sanctum.pixels.room.Count())
		{
			LLKGui.Control("-Hidden", vars.hwnd.sanctum.scan)
			LLKGui.Control("-Hidden", vars.hwnd.sanctum.scan2)
		}
		Else
		{
			LLKGui.Control("+Hidden", vars.hwnd.sanctum.scan)
			LLKGui.Control("+Hidden", vars.hwnd.sanctum.scan2)
		}
		ErrorLevel := !KeyWait("Space")
		Return
	}
	Else If (cHWND = "trans")
	{
		EUI_Status(WinSetTransColor, "Purple 1", "ahk_id " vars.hwnd.sanctum.main)
		ErrorLevel := !KeyWait("LALT")
		EUI_Status(WinSetTransColor, "Purple 125", "ahk_id " vars.hwnd.sanctum.main)
		Return
	}

	If !Blank(cHWND)
	{
		check := LLK_HasVal(vars.hwnd.sanctum, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)

		If (check = "scan")
		{
			If (vars.system.click = 1)
				v_error := !Sanctum_Scan()
			Else
			{
				If FileExist("img\sanctum scan" vars.poe_version ".jpg")
				{
					LLKGui.Control("-Hidden", vars.hwnd.sanctum.scanned_img)
					ErrorLevel := !KeyWait("RButton")
					LLKGui.Control("+Hidden", vars.hwnd.sanctum.scanned_img)
				}
				Else ErrorLevel := !KeyWait("RButton")
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				Return
			}
		}
		Else If V1InStr(check, "cal_")
		{
			If (vars.system.click = 1)
				Sanctum_Calibrate(control)
			Else If LLK_Progress(vars.hwnd.sanctum["cal_" control "2"], "RButton")
			{
				vars.sanctum.pixels[control] := V1Map()
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\sanctum.ini", "data", "pixels " control)
				LLKGui.Control("+BackgroundMaroon", vars.hwnd.sanctum["cal_" control "2"])
			}
			Sanctum("lock")
			Return
		}
		Else
		{
			LLK_ToolTip("no action")
			Return
		}
	}
	v_floor := vars.sanctum.floor, correct_floor := (V1InStr(vars.log.areaID, floors[v_floor]) || !vars.poe_version && V1InStr(vars.log.areaID, "foyer_" v_floor))

	If Blank(cHWND) && vars.hwnd.sanctum.uptodate
	{
		If v_floor && correct_floor
			LLK_Overlay(vars.hwnd.sanctum.main, "show")
		Else LLKGui.Control("+BackgroundMaroon", vars.hwnd.sanctum.scan2)
		LLK_Overlay(vars.hwnd.sanctum.second, "show"), vars.sanctum.active := 1
		Return
	}

	toggle := !toggle, v_GUI_name := "sanctum" toggle, GUI_name2 := "sanctum2" toggle
	wSnip := vars.sanctum.wSnip, hSnip := vars.sanctum.hSnip
	wBox := vars.sanctum.wBox, hBox := vars.sanctum.hBox
	xSnip := vars.sanctum.xSnip, ySnip := vars.sanctum.ySnip
	grid := vars.sanctum.grid

	hwnd_sanctum := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ", "LLK-UI: Sanctum Overlay")
	LLKGui.Font(v_GUI_name, "s" settings.sanctum.fSize + 4 " cBlack w1000", vars.system.font)
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple 125")
	LLKGui.Margin(v_GUI_name, 0, 0)
	hwnd_old := vars.hwnd.sanctum.main, hwnd_old2 := vars.hwnd.sanctum.second, vars.hwnd.sanctum := V1Map("main", hwnd_sanctum, "GUI_name", v_GUI_name), vars.sanctum.lock := 0

	If correct_floor
		For iColumn, vColumn in grid
		{
			For iRoom, vRoom in vColumn
			{
				color := vars.sanctum.avoids[iColumn . iRoom] ? "Fuchsia" : vars.sanctum.targets[iColumn . iRoom] ? "Lime" : "White"
				hwnd := LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans  Center x" vRoom.x " y" vRoom.y " w" wBox " h" hBox, Sanctum_Connections(iColumn, iRoom, 1))
				hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled  BackgroundBlack c" color, 100)
				vars.hwnd.sanctum["room_" iColumn . iRoom] := hwnd, vars.hwnd.sanctum["room_" iColumn . iRoom "|"] := hwnd2
			}
		}

	LLKGui.Show(v_GUI_name, "NA x" vars.client.x + xSnip " y" vars.client.y + ySnip)
	LLK_Overlay(hwnd_sanctum, "show", 1, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")

	hwnd_sanctum2 := LLKGui.New(GUI_name2, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Font(GUI_name2, "s" settings.sanctum.fSize " cWhite", vars.system.font)
	LLKGui.Color(GUI_name2, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(GUI_name2, 0, 0)
	vars.hwnd.sanctum.second := hwnd_sanctum2, vars.hwnd.sanctum.GUI_name2 := GUI_name2

	LLKGui.Add(GUI_name2, "Text", "Section x" xSnip " y" ySnip " Border BackgroundTrans w" wSnip " h" hSnip)
	If FileExist("img\sanctum scan" vars.poe_version ".jpg")
	{
		hwnd := LLKGui.Add(GUI_name2, "Pic", "xp yp wp hp Hidden ", "img\sanctum scan" vars.poe_version ".jpg")
		vars.hwnd.sanctum.scanned_img := hwnd
	}
	LLKGui.Add(GUI_name2, "Pic", "xp yp h" settings.general.fHeight " w-1 Border BackgroundTrans", "HBitmap:*" vars.pics.global.help)
	hwnd := LLKGui.Add(GUI_name2, "Progress", "Disabled xp yp wp hp  BackgroundBlack", 0)
	vars.hwnd.help_tooltips["sanctum_general"] := hwnd

	LLK_PanelDimensions(V1Array(Lang_Trans("global_scan", 2), Lang_Trans("sanctum_calibrate"), Lang_Trans("sanctum_calibrate", 2)), settings.sanctum.fSize, &wButtons, &hButtons)
	For index, val in V1Array(Lang_Trans("global_scan", 2), Lang_Trans("sanctum_calibrate"), Lang_Trans("sanctum_calibrate", 2))
	{
		style := (index = 1) ? "Section x" xSnip - wButtons + 1 " y" ySnip : "xs y+-1", style .= !V1InStr(val, "`n") ? " 0x200" : ""
		LLKGui.AddIndexed(GUI_name2, "Text", style " Border BackgroundTrans Center gSanctum w" wButtons " h" hButtons " HWNDhwnd" index . (check != "scan" ? " Hidden" : ""), " " V1StrReplace(val, "`n", " `n ") " ", index, &hwnd1, &hwnd2, &hwnd3)
		color := (index = 1 && (!grid.Count() || !correct_floor)) || (index = 2 && !vars.sanctum.pixels.path.Count()) || (index = 3 && !vars.sanctum.pixels.room.Count()) ? "Maroon" : "Black"
		style := (index = 1) ? " Range0-7 cGreen" : " Range0-500 Vertical cRed"
		LLKGui.AddIndexed(GUI_name2, "Progress", "xp yp wp hp Disabled Background" color " HWNDhwnd" index "2" style . (check != "scan" ? " Hidden" : ""), 0, index, &hwnd12, &hwnd22, &hwnd32)
	}
	vars.hwnd.sanctum.scan := hwnd1, vars.hwnd.sanctum.scan2 := vars.hwnd.help_tooltips["sanctum_scan"] := hwnd12
	vars.hwnd.sanctum.cal_path := hwnd2, vars.hwnd.sanctum.cal_path2 := vars.hwnd.help_tooltips["sanctum_calibrate paths"] := hwnd22
	vars.hwnd.sanctum.cal_room := hwnd3, vars.hwnd.sanctum.cal_room2 := vars.hwnd.help_tooltips["sanctum_calibrate rooms"] := hwnd32

	If settings.sanctum.cheatsheet && v_floor && correct_floor
	{
		For key in vars.sanctum.rooms[v_floor]
			hwnd := LLKGui.Add(GUI_name2, "Text", (A_Index = 1 ? "Section x0 y0" : "ys x+-1") " Border Hidden  Center BackgroundTrans", " " V1StrReplace(key, "`n", " `n ") " ")
		EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
		wCheatsheet := xControl + wControl

		For key in vars.sanctum.rooms[v_floor]
		{
			style := (A_Index = 1) ? "Section x" xSnip + (wSnip - wCheatsheet)//2 " y" ySnip + hSnip - 1 : "ys x+-1"
			hwnd := LLKGui.Add(GUI_name2, "Text", style " Border  Center BackgroundTrans", " " V1StrReplace(key, "`n", " `n ") " ")
			LLKGui.Add(GUI_name2, "Progress", "xp yp wp hp Disabled Background202040", 0)
		}
		EUI_Position(ControlGetPos, &xLast, &yLast, &wLast, &hLast, hwnd)

		For key in vars.sanctum.info
			hwnd := LLKGui.Add(GUI_name2, "Text", (A_Index = 1 ? "Section x0 y0" : "ys x+-1") " Border Hidden  Center BackgroundTrans", " " V1StrReplace(key, "`n", " `n ") " ")
		EUI_Position(ControlGetPos, &xControl, &yControl, &wControl, &hControl, hwnd)
		wCheatsheet := xControl + wControl

		For key in vars.sanctum.info
		{
			style := (A_Index = 1) ? "Section x" xSnip + (wSnip - wCheatsheet)//2 " y" ySnip + hSnip + hLast - 2 : "ys x+-1"
			LLKGui.Add(GUI_name2, "Text", style " Border Center BackgroundTrans", " " V1StrReplace(key, "`n", " `n ") " ")
			LLKGui.Add(GUI_name2, "Progress", "xp yp wp hp Disabled Background202040", 0)
		}
	}

	LLKGui.Show(GUI_name2, "NA x" vars.client.x " y" vars.client.y)
	LLK_Overlay(vars.hwnd.sanctum.second, "show", 1, GUI_name2), LLK_Overlay(hwnd_old2, "destroy")
	If v_error
		LLK_ToolTip(Lang_Trans("global_fail"), 1,,,, "Red")
	vars.sanctum.active := 1, vars.hwnd.sanctum.uptodate := 1
}

Sanctum_Calibrate(mode)
{
	global vars, settings, JSON

	wSnip := hSnip := x_coord := y_coord := pixel := pixel_count := ErrorLevel := ""
	pSnip := SnippingTool(), pixels := V1Map()
	If (pSnip <= 0)
		Return
	Gdip_GetImageDimensions(pSnip, &wSnip, &hSnip)

	Loop wSnip
	{
		x_coord := A_Index - 1
		Loop hSnip
		{
			y_coord := A_Index - 1
			pixel := Gdip_GetPixelColor(pSnip, x_coord, y_coord, 4)
			If !pixels[pixel]
				pixels[pixel] := 1
			Else pixels[pixel] += 1
		}
	}
	Gdip_DisposeImage(pSnip)
	For color, count in pixels
		pixel_count .= (!pixel_count ? "" : "`n") count " x " color
	pixel_count := Sort(pixel_count, "D`n N R")
	Loop Parse pixel_count, "`n", " `r"
		If (mode = "path") || (mode = "room" && A_Index < 11)
			vars.sanctum.pixels[mode][V1SubStr(A_LoopField, V1InStr(A_LoopField, " x ") + 3)] := 1

	If vars.sanctum.pixels[mode].Count()
	{
		ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(vars.sanctum.pixels[mode]) "`"", "ini" vars.poe_version "\sanctum.ini", "data", "pixels " mode)
		LLKGui.Control("+BackgroundBlack", vars.hwnd.sanctum["cal_" mode "2"])
	}
}

Sanctum_Connections(column, row, main := 0)
{
	global vars, settings

	connections := connections1 := ""
	For v_exit in vars.sanctum.grid[column][row].exits
		If !vars.sanctum.avoids[v_exit]
			connections .= " " Sanctum_Connections(V1SubStr(v_exit, 1, 1), V1SubStr(v_exit, 2)), connections1 .= " " v_exit

	If main
	{
		connections .= " " connections1, connections1 := V1Map()
		Loop Parse connections, A_Space, A_Space
			If A_LoopField
				connections1[A_LoopField] := 1
		Return connections1.Count()
	}
	Return connections . connections1
}

Sanctum_Mark(room, mode, hold := 0)
{
	global vars, settings

	check := check1 := ""
	room := V1StrReplace(room, "|"), column := V1SubStr(room, 1, 1), row := V1SubStr(room, 2)
	grid := vars.sanctum.grid

	If (mode = 1) && (vars.sanctum.avoids[room] || vars.sanctum.blocks[room] || room = vars.sanctum.current) || (mode = 2) && !vars.sanctum.avoid[room] && (V1InStr(vars.sanctum.target "," vars.sanctum.current, room) || vars.sanctum.blocks[room]) || (mode = 3) && (vars.sanctum.avoids[room])
	; block clicks on purple/black rooms, block right-clicks on primary green room
		Return

	If (mode = 1)
		vars.sanctum.target := (vars.sanctum.target = room) ? "" : room, vars.sanctum.targets := V1Map()
	Else If (mode = 2)
		vars.sanctum.avoid[room] := !vars.sanctum.avoid[room], vars.sanctum.avoids := V1Map(), vars.sanctum.targets := V1Map(), vars.sanctum.blocks := V1Map()
	Else vars.sanctum.current := (vars.sanctum.current = room) ? "" : room, vars.sanctum.blocks := V1Map()

	Loop 7 ; banned rooms based on primary purple room(s)
	{
		column := 8 - A_Index
		For iRoom, vRoom in grid[column]
		{
			check := vRoom.exits.Count()
			For v_exit in vRoom.exits
				check -= vars.sanctum.avoids[v_exit] ? 1 : 0
			If !check || vars.sanctum.avoid[column . iRoom]
				vars.sanctum.avoids[column . iRoom] := 1
		}
	}

	Loop 7 ; inaccessible rooms behind (already passed) and ahead (resulting from bans)
	{
		column := A_Index
		For iRoom, vRoom in grid[column]
		{
			check := Max(1, vRoom.entries.Count())
			If grid[column - 1].Count()
				For entrance in vRoom.entries
					check -= vars.sanctum.avoids[entrance] || vars.sanctum.blocks[entrance] ? 1 : 0
			If (vars.sanctum.current != column . iRoom) && (!check || vars.sanctum.current && (column <= V1SubStr(vars.sanctum.current, 1, 1)))
				vars.sanctum.blocks[column . iRoom] := 1
		}
	}

	Loop 7 ; green path from primary green room
	{
		column := 8 - A_Index
		For iRoom, vRoom in grid[column]
		{
			If vars.sanctum.current && (column = V1SubStr(vars.sanctum.current, 1, 1))
				Break
			check := 0, check1 := Max(1, vRoom.entries.Count())
			For entrance in vRoom.entries
				check1 -= vars.sanctum.avoids[entrance] || vars.sanctum.blocks[entrance] ? 1 : 0
			For v_exit in vRoom.exits
				If !vars.sanctum.avoids[v_exit]
					check += vars.sanctum.targets[v_exit] ? 1 : 0
			If check1 && check || (vars.sanctum.target = column . iRoom)
				vars.sanctum.targets[column . iRoom] := 1
		}
	}

	For iColumn, vColumn in grid ; apply new colors to rooms
		For iRoom, vRoom in vColumn
		{
			If vars.sanctum.blocks[iColumn . iRoom]
				LLKGui.Control("+cBlack +Background" (vars.sanctum.avoid[iColumn . iRoom] ? "White" : "Black"), vars.hwnd.sanctum["room_" iColumn . iRoom "|"])
			Else If vars.sanctum.avoids[iColumn . iRoom]
				LLKGui.Control("+cFuchsia +Background" (vars.sanctum.avoid[iColumn . iRoom] ? "White" : "Black"), vars.hwnd.sanctum["room_" iColumn . iRoom "|"])
			Else If (vars.sanctum.current = iColumn . iRoom)
				LLKGui.Control("+cYellow +BackgroundBlack", vars.hwnd.sanctum["room_" iColumn . iRoom "|"])
			Else If vars.sanctum.targets[iColumn . iRoom]
				LLKGui.Control("+cLime +Background" (vars.sanctum.target = iColumn . iRoom ? "White" : "Black"), vars.hwnd.sanctum["room_" iColumn . iRoom "|"])
			Else LLKGui.Control("+cWhite +BackgroundBlack", vars.hwnd.sanctum["room_" iColumn . iRoom "|"])

			If (mode != 1) ; recalculate number of connections
				LLKGui.Control("Text", vars.hwnd.sanctum["room_" iColumn . iRoom], vars.sanctum.avoids[iColumn . iRoom] || vars.sanctum.blocks[iColumn . iRoom] ? "" : Sanctum_Connections(iColumn, iRoom, 1))
		}
	Sleep(250)
	While (mode = 3) && hold && GetKeyState("MButton", "P")
	{
		If (vars.general.wMouse = vars.hwnd.sanctum.main) && vars.general.cMouse && (check := LLK_HasVal(vars.hwnd.sanctum, vars.general.cMouse)) && ((check := V1StrReplace(V1SubStr(check, V1InStr(check, "_") + 1), "|")) != vars.sanctum.current)
			Sanctum_Mark(check, 3)
		Sleep(100)
	}
}

Sanctum_Relics(cHWND := "")
{
	global vars, settings, db, json
	static toggle := 0

	ErrorLevel := check := check1 := regex := relic := value := v_mod := row := ""
	cell := search_check := x := y := hwnd2 := mod2 := wValues := hValues := ""
	If (cHWND = "trans")
	{
		For control, hwnd in vars.hwnd.sanctum_relics
			If V1InStr(control, "cell_")
			{
				LLKGui.Control("+Hidden", hwnd)
				LLKGui.Control("movedraw", hwnd)
			}
		ErrorLevel := !KeyWait("SC038")
		For control, hwnd in vars.hwnd.sanctum_relics
			If V1InStr(control, "cell_")
			{
				LLKGui.Control("-Hidden", hwnd)
				LLKGui.Control("movedraw", hwnd)
			}
		Return
	}
	Else If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.sanctum_relics.main, "destroy"), vars.hwnd.sanctum_relics.main := ""
		If ((check := json.dump(vars.sanctum.relics.grid)) != vars.sanctum.relics.grid0)
			ErrorLevel := EUI_Status(IniWrite, (vars.sanctum.relics.grid0 := check), "ini" vars.poe_version "\sanctum.ini", "data", "relic grid")
		Return
	}
	Else If cHWND
	{
		check := LLK_HasVal(vars.hwnd.sanctum_relics, (cHWND = "click") ? vars.general.cMouse : cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
		If (cHWND = "click") && !V1RegExMatch(check, "i)(mod_|clear)")
			Return
		If (V1InStr(check, "mod_"))
		{
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
			If V1InStr(A_ThisHotkey, "L")
			{
				If (check1 := LLK_HasVal(vars.sanctum.relics.search, control))
					vars.sanctum.relics.search.RemoveAt(check1)
				Else If (vars.sanctum.relics.search.Count() = 2)
					vars.sanctum.relics.search.RemoveAt(1), vars.sanctum.relics.search.Push(control)
				Else vars.sanctum.relics.search.Push(control)
			}
			Else
			{
				If vars.sanctum.relics.inventory
					Return
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
				regex := Trim(V1StrReplace(control, "#", ".*"), " +%")
				A_Clipboard := Trim(V1StrReplace(regex, " ", "."), " .*")
				SendInput("^{f}")
				Sleep(100)
				SendInput("{DEL}^{v}{Enter}")
				Return
			}
		}
		Else If (check = "clear")
		{
			If LLK_Progress(vars.hwnd.sanctum_relics.clear_bar, "LButton")
			{
				vars.sanctum.relics.grid := V1Array(), vars.sanctum.relics.search := V1Array()
				Loop 20
					vars.sanctum.relics.grid.Push(V1Array())
				vars.sanctum.relics.grid0 := json.dump(vars.sanctum.relics.grid)
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\sanctum.ini", "data", "relic grid")
			}
			Else Return
		}
		Else
		{
			LLK_ToolTip("no action")
			Return
		}
	}

	If !IsObject(db.relics)
		DB_Load("relics")

	toggle := !toggle, v_GUI_name := "sanctum_relics" toggle
	coords := vars.sanctum.relics.coords, spacing := settings.sanctum.gridspacing, grid := vars.sanctum.relics.grid, items := vars.sanctum.relics.items, fWidth := settings.sanctum.fWidth
	search := vars.sanctum.relics.search, inventory := vars.sanctum.relics.inventory := vars.pixels.inventory

	hwnd_relics := LLKGui.New(v_GUI_name, "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ", "LLK-UI: relic manager")
	LLKGui.Font(v_GUI_name, "cWhite s" settings.sanctum.fSize, vars.system.font)
	LLKGui.Color(v_GUI_name, "Purple")
	EUI_Status(WinSetTransColor, "Purple")
	LLKGui.Margin(v_GUI_name, 0, 0)
	hwnd_old := vars.hwnd.sanctum_relics.main, vars.hwnd.sanctum_relics := V1Map("main", hwnd_relics, "GUI_name", v_GUI_name)

	mods := V1Map(), cell_mods := V1Array()
	For index, val in grid
	{
		For iCell, vCell in val
		{
			If (iCell = 1)
				relic := vCell
			Else
			{
				value := ""
				Loop Parse vCell
					If IsNumber(A_LoopField) || !Blank(value) && V1InStr(".,", A_LoopField)
						value .= A_LoopField
					Else If value && !IsNumber(A_LoopField)
						Break

				value := !value ? 1 : (V1RegExMatch(value, "i)(\.|,)[0-9]") ? RTrim(value, ",.0") : value)
				v_mod := LLK_StringCase(V1StrReplace(V1StrReplace(vCell, "an additional", "# additional"), value, "#"))
				mods[v_mod] := mods[v_mod] ? mods[v_mod] + value : value
				If !IsObject(cell_mods[index])
					cell_mods[index] := V1Array()
				cell_mods[index].Push(v_mod)
			}
		}
		If !val.Count()
			Continue
		row := 1, cell := index, search_check := 0
		While (cell > 5)
			cell -= 5, row += 1
		x := coords.xGrid + (cell - 1) * (coords.wGrid + spacing)
		y := coords.yGrid + (row - 1) * (coords.wGrid + spacing)

		For iSearch, vSearch in search
			If LLK_HasVal(cell_mods[index], vSearch)
				search_check += 1

		hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled  x" x + 3 " y" y + 3 " w" items[relic].1 * coords.wGrid + (items[relic].1 - 1) * spacing - 6 . " h" items[relic].2 * coords.wGrid + (items[relic].2 - 1) * spacing - 6 " BackgroundPurple", 0)
		hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp-3 yp-3 wp+6 hp+6  Background" (search_check = 2 ? "Fuchsia" : (search_check ? "Lime" : "White")), 0)
		vars.hwnd.sanctum_relics["cell_" index] := hwnd, vars.hwnd.sanctum_relics["cell_" index "_2"] := hwnd2
	}
	hwnd := LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Border  x" coords.xGrid - 1 " y" coords.yGrid - 1 " w" (width := coords.wGrid * 5 + 4 * spacing) + 2 " h" (height := coords.wGrid * 4 + 3 * spacing) + 2)
	hwnd2 := LLKGui.Add(v_GUI_name, "Text", "Section BackgroundTrans Border  x" coords.xGrid - 2 " y" coords.yGrid - 2 " w" (width := coords.wGrid * 5 + 4 * spacing) + 4 " h" (height := coords.wGrid * 4 + 3 * spacing) + 4)
	LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundPurple xp yp wp hp", 0)
	vars.hwnd.sanctum_relics["cell_0"] := hwnd, vars.hwnd.sanctum_relics["cell_00"] := hwnd2

	LLKGui.Add(v_GUI_name, "Pic", "xp y+-1 Border BackgroundTrans h" settings.general.fHeight " w-1", "HBitmap:*" vars.pics.global.help)
	hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack", 0)
	vars.hwnd.help_tooltips["sanctumrelics_general"] := hwnd

	LLKGui.Add(v_GUI_name, "Pic", "x+0 yp hp-2 w-1 Border BackgroundTrans", "HBitmap:*" vars.pics.global.close)
	hwnd2 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack Vertical Range0-500 cMaroon", 0)
	vars.hwnd.sanctum_relics.clear := vars.hwnd.sanctum_relics.clear_bar := vars.hwnd.help_tooltips["sanctumrelics_clear"] := hwnd2

	base_x := vars.client.x + vars.client.w/2, base_y := vars.client.y + coords.y
	coords.mouse3 := V1Map("x", V1Array(base_x + coords[inventory ? "x2" : "x"] + coords.xConfirm, base_x + coords[inventory ? "x2" : "x"] + coords.xConfirm + coords.wConfirm), "y", V1Array(base_y + coords.yConfirm, base_y + coords.yConfirm + coords.hConfirm))

	mods2 := V1Map(), dimensions := V1Array()
	For v_mod, val in mods
	{
		mod2 := db.relics[v_mod].1, val := (V1RegExMatch(val, "i)(\.|,)[0-9]") ? RTrim(val, ",.0") : val)
		If Blank(mod2)
		{
			mods2.unknown := !mods2.unknown ? V1Array(1) : V1Array(mods2.unknown + 1)
			If settings.general.dev
				LLK_ToolTip("unknown mod: " v_mod, 2)
		}
		Else mods2[mod2] := V1Array(val . (db.relics[v_mod].2 ? "%" : ""), v_mod), dimensions.Push(val . (db.relics[v_mod].2 ? "%" : ""))
	}

	LLK_PanelDimensions(dimensions, settings.sanctum.fSize, &wValues, &hValues), wText := vars.client.h * 0.35 - 2* fWidth - wValues
	For v_mod, val in mods2
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", (A_Index = 1 ? "Section x" fWidth + wValues " y" vars.client.h / 3 : "xs y+0") " BackgroundTrans  w" wText . (LLK_HasVal(search, val.2) ? " cLime" : ""), v_mod) ;Trim(mod, " %+x")
		If val.2
			vars.hwnd.sanctum_relics["mod_" val.2] := hwnd
		LLKGui.Add(v_GUI_name, "Text", "xp-" fWidth " yp wp+" 2 * fWidth " hp Border BackgroundTrans")
		LLKGui.Add(v_GUI_name, "Text", "x0 yp hp 0x200 Border Right BackgroundTrans w" wValues, val.1 " ")
		LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp hp BackgroundBlack w" wValues + wText + 2 * fWidth, 0)
	}

	If mods2.Count()
	{
		LLKGui.Add(v_GUI_name, "Pic", "xp y+-1 Border BackgroundTrans h" settings.general.fHeight " w-1", "HBitmap:*" vars.pics.global.help)
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack", 0)
		vars.hwnd.help_tooltips["sanctumrelics_mods"] := hwnd
	}

	coords.mouse := V1Map("x", V1Array(base_x + coords[inventory ? "x2" : "x"] + coords.xGrid, base_x + coords[inventory ? "x2" : "x"] + coords.xGrid + width), "y", V1Array(base_y + coords.yGrid, base_y + coords.yGrid + height))
	LLKGui.Show(v_GUI_name, "NA x" base_x + coords[inventory ? "x2" : "x"] " y" vars.client.y + coords.y)
	LLK_Overlay(hwnd_relics, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
}

Sanctum_RelicsClick()
{
	global vars, settings

	coords := cell := x := y := relic := clip := check := ""
	coords := vars.sanctum.relics.coords, w := coords.wGrid, spacing := settings.sanctum.gridspacing, items := vars.sanctum.relics.items, grid := vars.sanctum.relics.grid
	inventory := vars.sanctum.relics.inventory
	For outer in V1Array(1, 2, 3, 4)
		For inner in V1Array(1, 2, 3, 4, 5)
		{
			cell := ""
			x := vars.client.x + vars.client.w/2 + coords[inventory ? "x2" : "x"] + coords.xGrid + (inner - 1) * (w + spacing), y := vars.client.y + coords.y + coords.yGrid + (outer - 1) * (w + spacing)
			If LLK_IsBetween(vars.general.xMouse, x, x + w) && LLK_IsBetween(vars.general.yMouse, y, y + w)
			{
				cell := (outer - 1) * 5 + inner
				Break 2
			}
		}

	If !cell
		Return

	A_Clipboard := ""
	SendInput("^{c}")
	ErrorLevel := !ClipWait(0.1)

	For key, val in items
		If V1InStr(A_Clipboard, key)
		{
			relic := key
			Break
		}

	If !relic
		grid[cell] := ""
	Else
	{
		clip := V1Split(A_Clipboard, "{", " "), grid[cell] := V1Array()
		grid[cell].Push(relic)

		For index, val in clip
		{
			If !V1InStr(val, "}")
				Continue
			val := V1SubStr(val, V1InStr(val, "}") + 1), val := V1InStr(val, "---") ? V1SubStr(val, 1, V1InStr(val, "---") - 1) : val
			val := Trim(val, " `r`n"), val := Iteminfo_ModRangeRemove(val)
			grid[cell].Push(val)
		}

		If (check := items[relic].1 - 1)
			Loop check
				grid[cell + A_Index] := 1
		If (check := items[relic].2 - 1)
			Loop check
				grid[cell + A_Index * 5] := 1
		If (items[relic].1 = items[relic].2)
			grid[cell + 6] := 1
	}
	Sanctum_Relics()
}

Sanctum_Scan(mode := "")
{
	global vars, settings, JSON
	static floors := V1Map("cellar", 1, "vaults", 2, "nave", 3, "crypt", 4), colors := V1Array("4294967295", "4294967040", "4278255615", "4294902015", "4286611584", "4278222976", "4294937600", "4287299723", "4286578644", "4294951115", "4280193279")
	x_coord := yMin := y_coord := pixel := first_row := v_error := paths := a := ""
	b := start := end := result := ErrorLevel := ""
	;			white,		yellow,		cyan,		magenta,		gray,	teal,		orange,	dark magenta,	aqua marine,		pink,	dodger blue

	wSnip := vars.sanctum.wSnip, hSnip := vars.sanctum.hSnip
	wBox := vars.sanctum.wBox, hBox := vars.sanctum.hBox
	radius := vars.sanctum.radius, radius2 := vars.sanctum.radius2, gap := vars.sanctum.gap
	columns := vars.sanctum.columns, rows := vars.sanctum.rows, column1 := vars.sanctum.column1
	xSnip := vars.sanctum.xSnip, ySnip := vars.sanctum.ySnip
	vars.sanctum.scanning := 1

	If !V1InStr(vars.log.areaID, "sanctum") || V1InStr(vars.log.areaID, "fellshrine")
		Return
	grid := V1Array()
	pBitmap := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1)
	pCrop := Gdip_CloneBitmapArea(pBitmap, settings.general.oGamescreen + xSnip, ySnip, wSnip, hSnip,, 1)
	Gdip_DisposeImage(pBitmap)

	For iColumn, vColumn in columns
	{
		If (iColumn = 1)
		{
			grid.1 := V1Array()
			For iRow, vRow in column1
			{
				If !vars.poe_version && (V1InStr(vars.log.areaID, "sanctumfoyer_1") || V1InStr(vars.log.areaID, "sanctumcellar")) && V1InStr("13", iRow) || vars.poe_version && V1InStr(vars.log.areaID, "sanctum_1") && V1InStr("13", iRow)
					Continue

				grid.1.Push(V1Map("x", vColumn, "y", vRow, "entries", V1Map(), "exits", V1Map()))
				Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2, "4294901760")
				Loop wBox//4
					Gdip_SetPixel(pCrop, vColumn + wBox/2 - A_Index, vRow + hBox/2, "4294901760"), Gdip_SetPixel(pCrop, vColumn + wBox/2 + A_Index, vRow + hBox/2, "4294901760") , Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2 - A_Index, "4294901760"), Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2 + A_Index, "4294901760")
			}
			Continue
		}
		Else If (iColumn = 2) && vars.poe_version && V1InStr(vars.log.areaID, "sanctum_1")
		{
			grid.2 := V1Array(V1Map("x", vColumn, "y", rows.4, "entries", V1Map("11", 1), "exits", V1Map()), V1Map("x", vColumn, "y", rows.6, "entries", V1Map("11", 1), "exits", V1Map()), V1Map("x", vColumn, "y", rows.8, "entries", V1Map("11", 1), "exits", V1Map()))
			Continue
		}

		x_coord := vColumn + wBox * 0.4 - 1, yMin := 100000
		Loop wBox/5
		{
			x_coord += 1
			Loop hSnip
			{
				y_coord := A_Index - 1
				pixel := Gdip_GetPixelColor(pCrop, x_coord, y_coord, 4)
				If vars.sanctum.pixels.room[pixel]
				{
					yMin := (y_coord < yMin) ? y_coord : yMin
					Gdip_SetPixel(pCrop, x_coord, y_coord, "4294901760")
					Continue 2
				}
			}
		}
		first_row := 0
		For iRow, vRow in rows
		{
			If LLK_IsBetween(yMin, vRow, vRow + hBox/2) || first_row && (!Mod(first_row, 2) && !Mod(iRow, 2) || Mod(first_row, 2) && Mod(iRow, 2)) && (iRow <= (11 - (first_row - 1)))
			{
				If !IsObject(grid[iColumn])
					grid[iColumn] := V1Array()
				first_row := !first_row ? iRow : first_row, grid[iColumn].Push(V1Map("x", vColumn, "y", vRow, "entries", V1Map(), "exits", V1Map()))

				Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2, "4294901760")
				Loop wBox//4
					Gdip_SetPixel(pCrop, vColumn + wBox/2 - A_Index, vRow + hBox/2, "4294901760"), Gdip_SetPixel(pCrop, vColumn + wBox/2 + A_Index, vRow + hBox/2, "4294901760") , Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2 - A_Index, "4294901760"), Gdip_SetPixel(pCrop, vColumn + wBox/2, vRow + hBox/2 + A_Index, "4294901760")
			}
		}
		If !grid[iColumn].Count()
		{
			v_error := 1, grid := V1Array()
			Break
		}
	}

	If !v_error
		For iColumn, vColumn in columns
		{
			LLKGui.Control("", vars.hwnd.sanctum.scan2, iColumn)
			If (iColumn = 7)
			{
				For iRoom in grid.7
					grid.7[iRoom].exits.81 := 1
				Break
			}
			Else If (iColumn = 1) && vars.poe_version && V1InStr(vars.log.areaID, "sanctum_1")
			{
				grid.1.2.exits := V1Map("21", 1, "22", 1, "23", 1)
				Continue
			}

			x_coord := V1Round(vColumn + wBox/2 + (vars.poe_version ? wBox/3 : 0) - 1), paths := V1Array()
			Loop
			{
				x_coord += 1
				If (x_coord >= columns[iColumn + 1] + wBox/2)
					Break
				If !vars.poe_version && (vars.client.h > 1200) && Mod(x_coord, (vars.client.h >= 1800) ? 3 : 2)
					Continue
				Loop hSnip
				{
					y_coord := A_Index - 1
					If (y_coord >= rows.11 + hBox * 0.6)
						Break
					Else If (grid[iColumn].Count() < grid[iColumn + 1].Count()) && (y_coord <= grid[iColumn + 1].1.y)
						Continue

					pixel := Gdip_GetPixelColor(pCrop, x_coord, y_coord, 4)
					If vars.sanctum.pixels.path[pixel]
					{
						For iPath, vPath in paths
						{
							If LLK_IsBetween(x_coord, vPath[vPath.MaxIndex()].1, vPath[vPath.MaxIndex()].1 + radius) && LLK_IsBetween(y_coord, vPath[vPath.MaxIndex()].2 - radius, vPath[vPath.MaxIndex()].2 + radius)
							{
								paths[iPath].Push(V1Array(x_coord, y_coord))
								Gdip_SetPixel(pCrop, x_coord, y_coord, colors[iPath])
								Continue 2
							}
						}
						paths.Push(V1Array(V1Array(x_coord, y_coord)))
						Gdip_SetPixel(pCrop, x_coord, y_coord, colors[paths.MaxIndex()])
					}
				}
			}

			For iPath, vPath in paths
			{
				Sanctum_SimpleLinearRegression(vPath, &a, &b)
				Loop
				{
					If (A_Index < columns[iColumn])
						Continue
					If (A_Index > columns[iColumn + 1])
						Break
					Gdip_SetPixel(pCrop, A_Index + wBox/2, a + b * (A_Index + wBox/2), colors[iPath])
				}

				start := a + b * (columns[iColumn] + wBox/2), end := a + b * (columns[iColumn + 1] + wBox/2), result := V1Map()
				For index, val in V1Array(0, 1)
					For iRow, vRow in grid[iColumn + val]
						If LLK_IsBetween(!val ? start : end, vRow.y + hBox/4, vRow.y + hBox * 0.75)
						{
							result[!val ? "start" : "end"] := V1Array(iColumn + val, iRow)
							Break
						}

				If (IsObject(result.start) * IsObject(result.end))
					grid[result.start.1][result.start.2].exits[result.end.1 . result.end.2] := 1
				Else
				{
					v_error := 1, grid := V1Array()
					Gdip_SetPixel(pCrop, vPath.1.x, vPath.1.y, colors[iPath])
					Loop wBox//4
						Gdip_SetPixel(pCrop, vPath.1.1 - A_Index, vPath.1.2, colors[iPath]), Gdip_SetPixel(pCrop, vPath.1.1 + A_Index, vPath.1.2, colors[iPath]) , Gdip_SetPixel(pCrop, vPath.1.1, vPath.1.2 - A_Index, colors[iPath]), Gdip_SetPixel(pCrop, vPath.1.1, vPath.1.2 + A_Index, colors[iPath])
					Break
				}
			}
			If v_error
				Break

			For iRoom, vRoom in grid[iColumn]
				For v_exit in vRoom.exits
					grid[iColumn + 1][V1SubStr(v_exit, 2)].entries[iColumn . iRoom] := 1
		}

	If !v_error
		For iColumn, vColumn in grid
			Loop vColumn.Length()
				If !(vColumn[A_Index].entries.Count() + vColumn[A_Index].exits.Count())
					grid[iColumn].Delete(A_Index)

	Gdip_SaveBitmapToFile(pCrop, "img\sanctum scan" vars.poe_version ".jpg", 100)
	Gdip_DisposeImage(pCrop)
	vars.sanctum.grid := grid.Clone()

	If !v_error
	{
		vars.sanctum.target := vars.sanctum.current := "", vars.sanctum.targets := V1Map()
		vars.sanctum.avoid := V1Map(), vars.sanctum.avoids := V1Map(), vars.sanctum.blocks := V1Map()
		If !vars.poe_version
			vars.sanctum.floor := V1InStr(vars.log.areaID, "sanctumfoyer") ? V1SubStr(vars.log.areaID, V1InStr(vars.log.areaID, "_") + 1, 1) : floors[V1StrReplace(vars.log.areaID, "sanctum")]
		Else vars.sanctum.floor := V1SubStr(vars.log.areaID, 9, 1)
		ErrorLevel := EUI_Status(IniWrite, vars.sanctum.floor, "ini" vars.poe_version "\sanctum.ini", "data", "floor")
		ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(grid) "`"", "ini" vars.poe_version "\sanctum.ini", "data", "grid snapshot")
	}
	Else
	{
		vars.sanctum.floor := ""
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\sanctum.ini", "data", "floor")
		ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\sanctum.ini", "data", "grid snapshot")
	}

	LLKGui.Control("+Background" (v_error ? "Maroon" : "Black"), vars.hwnd.sanctum.scan2)
	LLKGui.Control("", vars.hwnd.sanctum.scan2, 0)
	vars.sanctum.scanning := 0
	Return !v_error
}

Sanctum_SimpleLinearRegression(v_array, &a, &b)
{
	global vars, settings

	X := Y := ""
	If !IsObject(v_array)
		Return

	sX := sY := 0
	Loop v_array.Count()
		sX += v_array[A_Index].1, sY += v_array[A_Index].2

	mX := sX / v_array.Count(), mY := sY / v_array.Count(), sXY := sXX := 0
	Loop v_array.Count()
		X := v_array[A_Index].1 - mX, Y := v_array[A_Index].2 - mY, sXY += X * Y, sXX += X * X

	b := sXY / sXX
	a := mY - b * mX
}
