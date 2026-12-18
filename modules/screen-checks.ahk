Init_screenchecks()
{
	global vars, settings

	ErrorLevel := coords := parse := ""
	If vars.general.supported_resolutions.HasKey(vars.client.h) && !FileExist("ini" vars.poe_version "\screen checks (" vars.client.h "p).ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", "gamescreen")

	If (vars.client.h0 / vars.client.w0 < (5/12)) ;if the client is running a resolution that's wider than 21:9, there is a potential for black bars on each side
		settings.general.blackbars := LLK_IniRead("ini" vars.poe_version "\config.ini", "Settings", "black-bar compensation", 0) ;reminder: keep it in config.ini (instead of screen checks.ini) because it's not resolution-specific
	Else settings.general.blackbars := 0

	If settings.general.blackbars ;apply offsets if black-bar compensation is enabled
	{
		settings.general.oGamescreen := Format("{:0.0f}", (vars.client.w0 - (vars.client.h0 / (5/12))) / 2) ;get the width of the black bars (as an offset for pixel-checks)
		vars.client.x := vars.client.x0 + settings.general.oGamescreen, vars.client.w := vars.client.w0 - 2*settings.general.oGamescreen
	}
	Else settings.general.oGamescreen := 0

	vars.pixelsearch := V1Map("gamescreen", V1Map()), coords := LLK_IniRead("data\Resolutions.ini", vars.client.h "p", "gamescreen coordinates" vars.poe_version), coords := V1Split(coords, ",", " ", 2)
	If (coords.Count() = 2)
		vars.pixelsearch.gamescreen := V1Map("x1", coords.1, "y1", coords.2)
	Else If vars.poe_version
		vars.pixelsearch.gamescreen := V1Map("x1", vars.client.x + vars.client.w - 1 - V1Round(vars.client.h/15), "y1", vars.client.y + V1Round(vars.client.h/24), "x2", vars.client.x + vars.client.w - 1, "y2", vars.client.y + V1Round(vars.client.h/24) + V1Round(vars.client.h/60))

	ini := IniBatchRead("ini" vars.poe_version "\screen checks (" vars.client.h "p).ini")
	vars.pixelsearch.gamescreen.color1 := ini.gamescreen["color 1"]
	If vars.poe_version
		coords := V1Split(ini.close_button.coordinates, ",", " ", 2), vars.pixelsearch.close_button := V1Map("x1", coords.1, "y1", coords.2), vars.pixelsearch.close_button.color1 := ini.close_button["color 1"]
	vars.pixelsearch.inventory := V1Map("x1", 0, "x2", 0, "x3", 6, "y1", 0, "y2", 6, "y3", 0, "check", 0)
	Loop 3
		vars.pixelsearch.inventory["color" A_Index] := ini.inventory["color " A_Index]

	vars.pixelsearch.variation := 0, vars.pixelsearch.list := (!vars.poe_version ? V1Map("gamescreen", 1, "inventory", 1) : V1Map("gamescreen", 1, "inventory", 1, "close_button", 1))
	vars.imagesearch := V1Map()
	If !vars.poe_version
	{
		vars.imagesearch.search := V1Array("skilltree", "betrayal", "sanctum", "exchange", "async1", "async2") ;this array is parsed when doing image-checks: order is important (place static checks in front for better performance)
		vars.imagesearch.list := V1Map("betrayal", 1, "exchange", 1, "skilltree", 1, "stash", 0, "sanctum", 1, "async1", 1, "async2", 1, "tradesearch", 1) ;this object is parsed when listing image-checks in the settings menu
		vars.imagesearch.checks := V1Map("betrayal", V1Map("x", vars.client.w - V1Round((1/72) * vars.client.h) * 2 , "y", V1Round((1/72) * vars.client.h), "w", V1Round((1/72) * vars.client.h), "h", V1Round((1/72) * vars.client.h)) , "skilltree", V1Map("x", vars.client.w//2 - V1Round((1/16) * vars.client.h)//2, "y", V1Round(0.054 * vars.client.h), "w", V1Round((1/16) * vars.client.h), "h", V1Round(0.02 * vars.client.h)) , "stash", V1Map("x", V1Round(0.27 * vars.client.h), "y", V1Round(0.055 * vars.client.h), "w", V1Round(0.07 * vars.client.h), "h", V1Round((1/48) * vars.client.h)) , "async2", V1Map("x", vars.client.w/2 - V1Round(0.36 * vars.client.h), "y", V1Round(0.177 * vars.client.h), "w", V1Round(0.1 * vars.client.h), "h", V1Round(0.01 * vars.client.h)))
	}
	Else
	{
		vars.imagesearch.search := V1Array("skilltree", "atlas", "runeshaping", "sanctum", "exchange", "async1", "async2") ;this array is parsed when doing image-checks: order is important (place static checks in front for better performance)
		vars.imagesearch.list := V1Map("atlas", 1, "exchange", 1, "skilltree", 1, "sanctum", 1, "async1", 1, "async2", 1, "runeshaping", 1, "runeshaping2", 1, "tradesearch", 1) ;this object is parsed when listing image-checks in the settings menu
		vars.imagesearch.checks := V1Map("skilltree", V1Map("x", vars.client.w//2 - vars.client.h//16, "y", V1Round(0.018 * vars.client.h), "w", vars.client.h//8, "h", V1Round(0.02 * vars.client.h)) , "atlas", V1Map("x", vars.client.w//2 - vars.client.h//16, "y", V1Round(0.018 * vars.client.h), "w", vars.client.h//8, "h", V1Round(0.02 * vars.client.h)) , "async2", V1Map("x", vars.client.w/2 - V1Round(0.36 * vars.client.h), "y", V1Round(0.14 * vars.client.h), "w", V1Round(0.1 * vars.client.h), "h", V1Round(0.01 * vars.client.h)) , "runeshaping", V1Map("x", V1Round(vars.client.h * (3/16)), "y", V1Round(vars.client.h * (1/9)), "w", V1Round(vars.client.h * (13/80)), "h", V1Round(vars.client.h * (1/48))) , "runeshaping2", V1Map("x", V1Round(vars.client.h * (3/16)), "y", V1Round(vars.client.h * (17/80)), "w", V1Round(vars.client.h * (13/80)), "h", V1Round(vars.client.h * (1/48))))
	}
	vars.imagesearch.variation := 15
	vars.imagesearch.checks.exchange := V1Map("x", V1Round(vars.client.w/2 - vars.client.h/8), "y", V1Round(vars.client.h/9), "w", V1Round(vars.client.h * (17/72)), "h", V1Round(vars.client.h * 0.023))
	vars.imagesearch.checks.sanctum := V1Map("x", vars.client.w//2, "y", V1Round(vars.client.h * 0.069), "w", V1Round(vars.client.h/36), "h", V1Round(vars.client.h/36))
	vars.imagesearch.checks.async1 := V1Map("x", vars.client.h//4, "y", V1Round(vars.client.h * 0.05), "w", vars.client.h//8, "h", vars.client.h//60)
	vars.imagesearch.checks.tradesearch := V1Map("x", V1Round(vars.client.h * (11/45)), "y", V1Round(vars.client.h/18), "w", V1Round(vars.client.h/8), "h", V1Round(vars.client.h/60))

	For key in vars.imagesearch.list
		parse := V1Split(ini[key]["last coordinates"], ","), vars.imagesearch[key] := V1Map("check", 0, "x1", parse.1, "y1", parse.2, "x2", parse.3, "y2", parse.4)
}

Screenchecks_ImageRecalibrate(mode := "", check := "")
{
	global vars, settings
	static hwnd_gui2 := ""

	ErrorLevel := x1 := y1 := x2 := y2 := xPos := yPos := w := ""
	h := x := y := pBitmap := checks := pBitmap_copy := pClip := width := ""
	height := hBitmap := hwnd_gui := text := align := wText := hText := hwnd_text := ""
	coords := area := ""
	If V1InStr(mode, "button")
	{
		ErrorLevel := !KeyWait(mode, "D")
		MouseGetPos(&x1, &y1)
		hwnd_gui2 := LLKGui.New("LLK_snip_area", "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow ")
		LLKGui.Margin("LLK_snip_area", 0, 0)
		LLKGui.Color("LLK_snip_area", "Aqua")
		EUI_Status(WinSetTransparent, 75)
		While GetKeyState(mode, "P")
		{
			MouseGetPos(&x2, &y2)
			xPos := Min(x1, x2), yPos := Min(y1, y2), w := Abs(x1 - x2), h := Abs(y1 - y2)
			If w && h
				LLKGui.Show("LLK_snip_area", "NA x" xPos " y" yPos " w" w " h" h)
			Sleep(10)
		}
		If WinExist("ahk_id " hwnd_gui2)
		{
			EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " hwnd_gui2)
			vars.snipping_tool.coords_area := V1Map("x", x, "y", y, "w", w, "h", h)
			If V1InStr(mode, "LButton")
				vars.snipping_tool.GUI := 0
		}
	}
	Else If mode && IsObject(vars.snipping_tool.coords_area)
	{
		Switch mode
		{
			Case "w":
				vars.snipping_tool.coords_area[GetKeyState("Shift", "P") ? "h" : "y"] -= 1
			Case "a":
				vars.snipping_tool.coords_area[GetKeyState("Shift", "P") ? "w" : "x"] -= 1
			Case "s":
				vars.snipping_tool.coords_area[GetKeyState("Shift", "P") ? "h" : "y"] += 1
			Case "d":
				vars.snipping_tool.coords_area[GetKeyState("Shift", "P") ? "w" : "x"] += 1
			Case "space":
				vars.snipping_tool.GUI := 0
		}
		LLKGui.Show("LLK_snip_area", "NA x" vars.snipping_tool.coords_area.x " y" vars.snipping_tool.coords_area.y " w" vars.snipping_tool.coords_area.w " h" vars.snipping_tool.coords_area.h)
	}
	If mode
		Return

	If (check && vars.system.click = 1)
	{
		pBitmap := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1), checks := vars.imagesearch.checks
		If settings.general.blackbars
			pBitmap_copy := Gdip_CloneBitmapArea(pBitmap, settings.general.oGamescreen,, vars.client.w, vars.client.h,, 1), Gdip_DisposeImage(pBitmap), pBitmap := pBitmap_copy
		pClip := Gdip_CloneBitmapArea(pBitmap, checks[check].x, checks[check].y, checks[check].w, checks[check].h,, 1), Gdip_DisposeImage(pBitmap)
	}
	Else
	{
		A_Clipboard := "", vars.general.gui_hide := 1, LLK_Overlay("hide"), vars.snipping_tool := V1Map("GUI", 1)
		pBitmap := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1), Gdip_GetImageDimensions(pBitmap, &width, &height), hBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap)

		hwnd_gui := LLKGui.New("LLK_snip", "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
		LLKGui.Font("LLK_snip", "s" V1Round(settings.general.fSize * 1.5) " cAqua", vars.system.font)
		LLKGui.Margin("LLK_snip", 0, 0)
		Loop 6
			text .= (!text ? " " : "`n ") Lang_Trans("screen_snipinstructions", A_Index) " "
		vars.hwnd.snipping_tool := V1Map("main", hwnd_gui), align := "left", LLK_PanelDimensions(V1Array(text), settings.general.fSize * 2, &wText, &hText)
		hwnd_text := LLKGui.Add("LLK_snip", "Text", "x0 y" height//2 - hText//2 " w" width " h" hText " BackgroundTrans Left ", text)
		If !vars.pics.global.square_black_trans
			vars.pics.global.square_black_trans := LLK_ImageCache("img\GUI\square_black_trans.png")
		LLKGui.Add("LLK_snip", "Pic", "x0 y0 wp h" height " BackgroundTrans", "HBitmap:*" vars.pics.global.square_black_trans)
		LLKGui.Add("LLK_snip", "Pic", "xp yp wp hp", "HBitmap:*" hBitmap "*")
		LLKGui.Show("LLK_snip", "NA x10000 y10000 w" width " h" height)
		EUI_Position(WinGetPos, &xPos, &yPos, &width, &height, "ahk_id " hwnd_gui)
		LLKGui.Show("LLK_snip", "x" vars.monitor.x + vars.monitor.w / 2 - width//2 " y" vars.monitor.y + vars.monitor.h / 2 - height//2)
		EUI_Position(WinGetPos, &xPos, &yPos, &width, &height, "ahk_id " hwnd_gui)
		vars.snipping_tool.coords := V1Map("x", xPos, "y", yPos, "w", width, "h", height), coords := vars.snipping_tool.coords

		If vars.client.stream
			Sleep(1000)
		While vars.snipping_tool.GUI && WinActive("ahk_id " hwnd_gui)
		{
			If (align = "left") && (vars.general.xMouse <= coords.x + coords.w // 2)
			{
				LLKGui.Control("+Right", hwnd_text)
				LLKGui.Control("movedraw", hwnd_text)
				align := "right"
			}
			Else If (align = "right") && (vars.general.xMouse >= coords.x + coords.w // 2)
			{
				LLKGui.Control("+Left", hwnd_text)
				LLKGui.Control("movedraw", hwnd_text)
				align := "left"
			}
			Sleep(100)
		}

		LLKGui.Destroy("LLK_snip")
		LLKGui.Destroy("LLK_snip_area")
		vars.general.gui_hide := 0, LLK_Overlay("show")
		If IsObject(area := vars.snipping_tool.coords_area) && LLK_IsBetween(area.x, coords.x, coords.x + coords.w) && LLK_IsBetween(area.y, coords.y, coords.y + coords.h) && LLK_IsBetween(area.x + area.w, coords.x, coords.x + coords.w) && LLK_IsBetween(area.y + area.h, coords.y, coords.y + coords.h)
			pClip := Gdip_CloneBitmapArea(pBitmap, area.x - coords.x, area.y - coords.y, area.w, area.h,, 1)
		Else LLK_ToolTip(Lang_Trans("global_screencap") "`n" Lang_Trans("global_fail"), 2,,,, "red", settings.general.fSize,,, 1)
		Gdip_DisposeImage(pBitmap), DeleteObject(hBitmap), vars.snipping_tool.GUI := 0
	}
	Return pClip
}

Screenchecks_ImageSearch(name := "") ;performing image screen-checks: use parameter to perform a specific check, leave blank to go through every check
{
	global vars, settings

	pCopy := x1 := y1 := x2 := y2 := v_settings_menu := pNeedle := LIST := ""
	width := height := coords := ErrorLevel := ""
	For key, val in vars.imagesearch.search
		vars.imagesearch[val].check := 0 ;reset results for all checks
	check := 0

	If !name && !Settings_ScreenChecksValid("image").1.Count()
		Return

	pHaystack := Gdip_BitmapFromHWND(vars.hwnd.poe_client, 1) ;take screenshot from client
	If settings.general.blackbars
		pCopy := Gdip_CloneBitmapArea(pHaystack, vars.client.x - vars.monitor.x, 0, vars.client.w, vars.client.h,, 1), Gdip_DisposeBitmap(pHaystack), pHaystack := pCopy

	For index, val in vars.imagesearch.search
	{
		If name ;if parameter was passed to function, override val
			val := name

		If (val != name) && ((settings.features[val] = 0) || (val = "skilltree" && !settings.features.leveltracker) || (val = "stash" && (!settings.features.maptracker || !settings.maptracker.loot)) || V1InStr(val, "runeshaping") && (!settings.features.runeshaping || V1InStr(val, "2") && (settings.general.input_method = 1) || !V1InStr(val, "2") && (settings.general.input_method = 2)))
			continue ;skip check if the connected feature is not enabled

		If !vars.pics.screen_checks[val]
			vars.pics.screen_checks[val] := LLK_ImageCache("img\Recognition (" vars.client.h "p)\GUI\" val . vars.poe_version ".bmp")

		If V1InStr(A_Gui, "settings_menu") ;when testing a screen-check via the settings, check the whole screenshot
			x1 := 0, y1 := 0, x2 := 0, y2 := 0, v_settings_menu := 1
		Else If !vars.imagesearch[val].x1 || !FileExist("img\Recognition (" vars.client.h "p)\GUI\" val . vars.poe_version ".bmp") ;skip check if reference-image or coordinates are missing
			continue
		Else If (val = "exchange")
			x1 := vars.client.w * 0.25, y1 := V1Round(vars.client.h/9), x2 := V1Round(vars.client.w/2 + vars.client.h * (18/144)), y2 := V1Round(vars.client.h/9 + vars.client.h * 0.024)
		Else x1 := vars.imagesearch[val].x1, y1 := vars.imagesearch[val].y1, x2 := vars.imagesearch[val].x2, y2 := vars.imagesearch[val].y2

		pNeedle := Gdip_CreateBitmapFromHBITMAP(vars.pics.screen_checks[val]) ;load the reference image
		If (Gdip_ImageSearch(pHaystack, pNeedle, &LIST, x1, y1, x2, y2, vars.imagesearch.variation,, 1, 1) > 0) ;search within the screenshot
		{
			Gdip_GetImageDimension(pNeedle, &width, &height)
			vars.imagesearch[val].check := 1, vars.imagesearch[val].found := V1Split(LIST, ",")
			vars.imagesearch[val].found.1 -= settings.general.oGamescreen, vars.imagesearch[val].found.3 := width, vars.imagesearch[val].found.4 := height
			If v_settings_menu && (V1SubStr(LIST, 1, V1InStr(LIST, ",") - 1) != vars.imagesearch[val].x1 || V1SubStr(LIST, V1InStr(LIST, ",") + 1) != vars.imagesearch[val].y1) ;if the coordinates are different from those saved in the ini, update them
			{
				coords := LIST "," V1SubStr(LIST, 1, V1InStr(LIST, ",") - 1) + Format("{:0.0f}", width) "," V1SubStr(LIST, V1InStr(LIST, ",") + 1) + Format("{:0.0f}", height)
				ErrorLevel := EUI_Status(IniWrite, coords, "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", val, "last coordinates")
				Loop Parse coords, "`,"
				{
					If (A_Index = 1)
						vars.imagesearch[val].x1 := A_LoopField
					Else If (A_Index = 2)
						vars.imagesearch[val].y1 := A_LoopField
					Else If (A_Index = 3)
						vars.imagesearch[val].x2 := A_LoopField
					Else vars.imagesearch[val].y2 := A_LoopField
				}
			}
			Gdip_DisposeImage(pNeedle)
			Gdip_DisposeImage(pHaystack)
			Return 1
		}
		Else Gdip_DisposeImage(pNeedle)
		If name
			break
	}
	Gdip_DisposeImage(pHaystack)
	Return 0
}

Screenchecks_Info(name) ;holding the <info> button to view instructions
{
	global vars, settings

	pBitmap0 := pBitmap := hBitmap := font := x := y := w := h := ""
	name := (V1InStr(name, "runeshaping") ? "runeshaping" : name)
	If !IsObject(vars.help.screenchecks[name])
		Return

	screencheck_info := LLKGui.New("screencheck_info", "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +Border +E0x20 +E0x02000000 +E0x00080000 ")
	LLKGui.Color("screencheck_info", settings.general.cButtons2)
	LLKGui.Margin("screencheck_info", settings.general.fWidth/2, settings.general.fWidth/2)
	LLKGui.Font("screencheck_info", "s" settings.general.fSize - 2 " cWhite", vars.system.font)
	vars.hwnd.screencheck_info := V1Map("main", screencheck_info)

	If FileExist("img\GUI\screen-checks\" name . (name = "exchange" ? "" : vars.poe_version) ".jpg")
	{
		pBitmap0 := Gdip_CreateBitmapFromFile("img\GUI\screen-checks\" name . (name = "exchange" ? "" : vars.poe_version) ".jpg"), pBitmap := Gdip_ResizeBitmap(pBitmap0, vars.settings.w - settings.general.fWidth - 1, 10000, 1, 7, 1), Gdip_DisposeImage(pBitmap0)
		hBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap), Gdip_DisposeImage(pBitmap)
		LLKGui.Add("screencheck_info", "Pic", "Section w" vars.settings.w - settings.general.fWidth - 1 " h-1", "HBitmap:" hBitmap)
	}

	For index, text in vars.help.screenchecks[name . (V1RegExMatch(name, "i)gamescreen") ? vars.poe_version : "")]
	{
		font := V1InStr(text, "(/bold)") ? "bold" : "", font .= V1InStr(text, "(/underline)") ? (font ? " " : "") "underline" : "", font := !font ? "norm" : font
		text := V1StrReplace(V1StrReplace(text, "(/bold)"), "(/underline)")
		LLKGui.Font("screencheck_info", font)
		LLKGui.Add("screencheck_info", "Text", (A_Index = 1 ? "Section " : "xs y+0 ") "w" vars.settings.w - settings.general.fWidth - 1, text)
	}

	LLKGui.Show("screencheck_info", "NA x10000 y10000")
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " screencheck_info)
	xPos := vars.settings.x, yPos := (vars.settings.y + h > vars.monitor.y + vars.monitor.h) ? vars.monitor.y + vars.monitor.h - h : vars.settings.y
	LLKGui.Show("screencheck_info", "NA x" xPos " y" yPos)
	ErrorLevel := !KeyWait("LButton")
	LLKGui.Destroy("screencheck_info")
}

Screenchecks_PixelRecalibrate(name) ;recalibrating a pixel-check
{
	global vars, settings, json

	loopcount := color := ErrorLevel := ""
	v_object := V1Map(), result := 1
	Switch name
	{
		Case "gamescreen":
			loopcount := 1
		Case "inventory":
			loopcount := 3
	}
	Loop loopcount
	{
		color := EUI_Value(PixelGetColor, vars.client.x + vars.client.w - 1 - vars.pixelsearch[name]["x" A_Index], vars.client.y + vars.pixelsearch[name]["y" A_Index])
		ErrorLevel := EUI_Status(IniWrite, "`"" (vars.pixelsearch[name]["color" A_Index] := v_object["color" A_Index] := color) "`"", "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", name, "color " A_Index)
	}
	If vars.general.MultiThreading
		StringSend("pixel-" name "=" json.dump(v_object))
	Return 1
}

Screenchecks_PixelRecalibrate2(name)
{
	global vars, settings, json

	pBitmap := hbmBitmap := hdcBitmap := obmBitmap := gBitmap := ""
	crosshair := LLKGui.New("pixel_crosshair", "-Caption -DPIScale +LastFound +AlwaysOnTop +ToolWindow +E0x20 +E0x02000000 +E0x00080000 ")
	LLKGui.Color("pixel_crosshair", "Aqua")
	LLKGui.Margin("pixel_crosshair", 0, 0)
	LLKGui.Add("pixel_crosshair", "Text", "BackgroundTrans w1 h1")

	zoom := LLKGui.New("pixel_zoom", "-Caption +E0x80000 +E0x20 +LastFound +AlwaysOnTop +ToolWindow +OwnDialogs ")
	LLKGui.Show("pixel_zoom", "NA")

	v_object := V1Map()
	While GetKeyState("LButton", "P")
	{
		pBitmap := Gdip_BitmapFromScreen(vars.general.xMouse - 5 "|" vars.general.yMouse - 11 "|" 11 "|" 11)
		hbmBitmap := CreateDIBSection(88, 88), hdcBitmap := CreateCompatibleDC(), obmBitmap := SelectObject(hdcBitmap, hbmBitmap), gBitmap := Gdip_GraphicsFromHDC(hdcBitmap)
		Gdip_SetInterpolationMode(gBitmap, 5)
		Gdip_DrawImage(gBitmap, pBitmap, 0, 0, 88, 88, 0, 0, 11, 11)
		UpdateLayeredWindow(zoom, hdcBitmap, vars.general.xMouse - 100, vars.general.yMouse - 44, 88, 88)
		Gdip_DisposeImage(pBitmap)
		SelectObject(hdcBitmap, obmBitmap)
		DeleteObject(hbmBitmap)
		DeleteDC(hdcBitmap)
		Gdip_DeleteGraphics(gBitmap)

		LLKGui.Show("pixel_crosshair", "NA x" vars.general.xMouse " y" vars.general.yMouse - 5)
		Sleep(50)
	}
	LLKGui.Destroy("pixel_crosshair")
	LLKGui.Destroy("pixel_zoom")
	color := EUI_Value(PixelGetColor, vars.general.xMouse, vars.general.yMouse - 5)
	ErrorLevel := EUI_Status(IniWrite, (vars.pixelsearch[name].color1 := v_object["color1"] := (color ? color : "")), "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", name, "color 1")
	If (name = "close_button")
	{
		ErrorLevel := EUI_Status(IniWrite, ((vars.pixelsearch[name].x1 := v_object.x1 := vars.general.xMouse) ", " (vars.pixelsearch[name].y1 := v_object.y1 := vars.general.yMouse - 5)), "ini" vars.poe_version "\screen checks (" vars.client.h "p).ini", name, "coordinates")
	}

	If vars.general.MultiThreading
		StringSend("pixel-" name "=" json.dump(v_object))
	Return color
}

Screenchecks_PixelSearch(name) ;performing pixel-checks
{
	global vars, settings

	loopcount := ErrorLevel := x := y := ""
	pixel_check := 1, pixels := vars.pixelsearch
	Switch name
	{
		Default:
			loopcount := 1
		Case "inventory":
			loopcount := 3
	}

	Loop loopcount
	{
		If (pixels[name]["color" A_Index] = "ERROR") || Blank(pixels[name]["color" A_Index]) || Blank(pixels[name].x1) || Blank(pixels[name].y1)
		{
			pixel_check := 0
			Break
		}

		If vars.poe_version && V1InStr("gamescreen", name)
			ErrorLevel := !PixelSearch(&x, &y, pixels[name].x1, pixels[name].y1, pixels[name].x2, pixels[name].y2, pixels[name].color1, pixels.variation)
		Else If (name = "close_button")
			ErrorLevel := !PixelSearch(&x, &y, pixels[name].x1, pixels[name].y1, pixels[name].x1, pixels[name].y1, pixels[name].color1, pixels.variation + 10)
		Else ErrorLevel := !PixelSearch(&x, &y, vars.client.x + vars.client.w - 1 - pixels[name]["x" A_Index], vars.client.y + pixels[name]["y" A_Index], vars.client.x + vars.client.w - 1 - pixels[name]["x" A_Index], vars.client.y + pixels[name]["y" A_Index], pixels[name]["color" A_Index], pixels.variation)

		pixel_check -= ErrorLevel
		If (pixel_check < 1)
			Break
	}
	Return pixel_check
}

SnippingTool(mode := 0)
{
	global vars, settings

	hwnd := x := y := w := h := pBitmap := ""
	ErrorLevel := !KeyWait("LButton")
	If mode && !WinExist("ahk_id " vars.hwnd.snip.main)
	{
		hwnd := LLKGui.New("snip", "-DPIScale +LastFound +ToolWindow +AlwaysOnTop +Resize ", "Exile UI: snipping widget")
		LLKGui.Color("snip", "Aqua")
		EUI_Status(WinSetTransparent, 100)
		vars.hwnd.snip := V1Map("main", hwnd)

		hwnd := LLKGui.Add("snip", "Picture", "x" settings.general.fWidth*5 " y" settings.general.fHeight*2 " h" settings.general.fHeight " w-1 BackgroundTrans ", "HBitmap:*" vars.pics.global.help)
		vars.hwnd.snip.help := vars.hwnd.help_tooltips["snip_about"] := hwnd
		If vars.snip.w
			LLKGui.Show("snip", "x" vars.snip.x " y" vars.snip.y " w" vars.snip.w - vars.system.xBorder*2 " h" vars.snip.h - vars.system.caption - vars.system.yBorder*2)
		Else LLKGui.Show("snip", "x" vars.monitor.x + vars.client.xc - settings.general.fWidth * 16 " y" vars.monitor.y + vars.client.yc - settings.general.fHeight * 6 " w" settings.general.fWidth*31 " h" settings.general.fHeight*11)
		Return 0
	}
	Else If !mode && WinExist("ahk_id " vars.hwnd.snip.main)
		SnipGuiClose()

	vars.general.gui_hide := 1, LLK_Overlay("hide")
	If A_Gui
		LLKGui.Hide(A_Gui)

	If mode
	{
		EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.snip.main)
		LLKGui.Hide("snip")
		Sleep(100)
		pBitmap := Gdip_BitmapFromScreen(x + vars.system.xborder "|" y + vars.system.yborder + vars.system.caption "|" w - vars.system.xborder*2 "|" h - vars.system.yborder*2 - vars.system.caption)
		LLKGui.Show("snip")
	}
	Else pBitmap := Screenchecks_ImageRecalibrate()

	vars.general.gui_hide := 0, LLK_Overlay("show")
	If A_Gui
		LLKGui.Show(A_Gui, "NA")
	If (pBitmap <= 0)
	{
		LLK_ToolTip(Lang_Trans("global_screencap") "`n" Lang_Trans("global_fail"), 2,,,, "red")
		Return 0
	}
	If WinExist("ahk_id " vars.hwnd.snip.main)
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.snip.main)

	Return pBitmap
}

SnippingToolMove()
{
	global vars, settings

	x := y := w := h := ""
	EUI_Position(WinGetPos, &x, &y, &w, &h, "ahk_id " vars.hwnd.snip.main)
	Switch A_ThisHotkey
	{
		Case "*up":
			If GetKeyState("Alt", "P")
				h -= GetKeyState("Ctrl", "P") ? 10 : 1
			Else y -= GetKeyState("Ctrl", "P") ? 10 : 1
		Case "*down":
			If GetKeyState("Alt", "P")
				h += GetKeyState("Ctrl", "P") ? 10 : 1
			Else y += GetKeyState("Ctrl", "P") ? 10 : 1
		Case "*left":
			If GetKeyState("Alt", "P")
				w -= GetKeyState("Ctrl", "P") ? 10 : 1
			Else x -= GetKeyState("Ctrl", "P") ? 10 : 1
		Case "*right":
			If GetKeyState("Alt", "P")
				w += GetKeyState("Ctrl", "P") ? 10 : 1
			Else x += GetKeyState("Ctrl", "P") ? 10 : 1
	}
	EUI_Status(WinMove, x, y, w, h, "ahk_id " vars.hwnd.snip.main)
}
