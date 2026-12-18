Init_actdecoder(refresh := 0)
{
	global vars, settings, json

	ErrorLevel := tool_version := current := outdated := check := ""
	If !FileExist("ini" vars.poe_version "\act-decoder.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\act-decoder.ini", "settings")

	If refresh || !IsObject(vars.actdecoder)
	{
		vars.actdecoder := V1Map("updater", V1Map())
		Try tool_version := json.Load(LLK_FileRead("data\versions.json"))
		If tool_version._release
			vars.actdecoder.tool_version := tool_version._release.1 . (tool_version.hotfix ? "." (tool_version.hotfix < 10 ? 0 : "") . tool_version.hotfix : "")
		Try current := json.Load(LLK_FileRead("img\GUI\act-decoder\version" vars.poe_version ".json"))
		Try vars.actdecoder.file_list := json.Load(LLK_FileRead("img\GUI\act-decoder\file-list" vars.poe_version ".json"))
		If current.version
			vars.actdecoder.version := current.version
		Else vars.actdecoder.version := 1
		If (refresh = 1)
			vars.actdecoder.updater.check := V1Map("version", current.version)
		Else If (refresh = 2)
			vars.actdecoder.updater.check := "failed"
	}
	vars.actdecoder.zone_layouts := V1Map(), vars.actdecoder.files := V1Map()

	If vars.actdecoder.file_list.Count()
		For outer in V1Array(1, 2)
			Loop Files "img\GUI\act-decoder\zones" vars.poe_version "\*"
				If (outer = 1) && !vars.actdecoder.file_list[A_LoopFileName]
				{
					If settings.general.dev
						outdated := 1
					Else ErrorLevel := EUI_Status(FileDelete, A_LoopFilePath)
				}
				Else If (outer = 2) && (check := V1InStr(A_LoopFileName, " "))
				{
					vars.actdecoder.files[V1StrReplace(A_LoopFileName, "." A_LoopFileExt)] := 1
					vars.actdecoder.zones[V1SubStr(V1StrReplace(A_LoopFileName, "." A_LoopFileExt), 1, V1InStr(A_LoopFileName, " ") - 1)] := 1
					vars.actdecoder.zone_layouts[V1SubStr(A_LoopFileName, 1, check - 1)] := V1Map()
				}

	If outdated
		Gui_MsgBox("layouts", "act-decoder", "layouts outdated: rebuild file-list.json",,, "Center")

	settings.actdecoder := V1Map(), ini := IniBatchRead("ini" vars.poe_version "\act-decoder.ini")
	settings.actdecoder.xLayouts := !Blank(check := ini.settings["zone-layouts x"]) ? check : ""
	settings.actdecoder.yLayouts := !Blank(check := ini.settings["zone-layouts y"]) ? check : ""
	settings.actdecoder.sLayouts0 := settings.actdecoder.sLayouts := !Blank(check := ini.settings["zone-layouts size"]) ? check : (vars.poe_version ? 0.7 : 1)
	settings.actdecoder.sLayouts1 := !Blank(check := ini.settings["zone-layouts locked size"]) ? check : 0
	settings.actdecoder.aLayouts := !Blank(check := ini.settings["zone-layouts arrangement"]) ? check : "vertical"
	settings.actdecoder.trans_zones := !Blank(check := ini.settings["zone transparency"]) ? check : 10
	settings.actdecoder.hotkey := v_hotkey := !Blank(check := ini.settings["alternative hotkey"]) ? check : ""

	If refresh
		Return
	HotIf("vars.actdecoder.zones[vars.log.areaID] && WinActive(`"ahk_group poe_ahk_window`")")
	If !GetKeyVK(v_hotkey)
		settings.actdecoder.hotkey := ""
	Else EUI_Hotkey(Hotkeys_Convert(v_hotkey), "Actdecoder_Hotkey", "On")
}

Actdecoder_Hotkey()
{
	global vars, settings

	active := ""
	ErrorLevel := !KeyWait(settings.actdecoder.hotkey, "T0.25")
	If !ErrorLevel
	{
		SendInput("{" settings.actdecoder.hotkey "}")
		Return
	}

	vars.actdecoder.tab := 1
	If Actdecoder_ZoneLayouts()
		active := 1

	ErrorLevel := !KeyWait(settings.actdecoder.hotkey)
	If !active
		Return
	If !vars.actdecoder.layouts_lock
		LLK_Overlay(vars.hwnd.actdecoder.main, "destroy"), vars.hwnd.actdecoder.main := ""
	Else If settings.actdecoder.sLayouts1
		Actdecoder_ZoneLayouts(2)

	If vars.hwnd.actdecoder.main
	{
		If !settings.actdecoder.sLayouts1
		{
			EUI_Status(WinSetTransColor, "Green " (settings.actdecoder.trans_zones * 25), "ahk_id " vars.hwnd.actdecoder.main)
			LLKGui.Configure(Gui_Name(vars.hwnd.actdecoder.main) ": +E0x20")
		}
		For key, val in vars.hwnd.actdecoder
			If LLK_PatternMatch(key, "", V1Array("_rotate", "_flip", "helppanel", "alignment", "reset", "drag"),,, 0)
				LLKGui.Control("+hidden", val)
	}

	vars.actdecoder.tab := 0
	If (settings.actdecoder.sLayouts != settings.actdecoder.sLayouts0)
		ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.sLayouts0 := settings.actdecoder.sLayouts), "ini" vars.poe_version "\act-decoder.ini", "Settings", "zone-layouts size")
}

Actdecoder_ImageSelect(pic)
{
	global vars, settings

	v_file := ""
	vars.actdecoder.zone_layouts[vars.log.areaID] := V1Map("exclude", vars.actdecoder.zone_layouts[vars.log.areaID].exclude, "subzone", pic, (pic), vars.actdecoder.zone_layouts[vars.log.areaID][pic].Clone())
	Loop Files "img\GUI\act-decoder\zones" vars.poe_version "\" vars.log.areaID " " pic "_*"
	{
		v_file := V1StrReplace(A_LoopFileName, "." A_LoopFileExt), v_file := V1SubStr(v_file, V1InStr(v_file, " ") + 1)
		vars.actdecoder.zone_layouts[vars.log.areaID][v_file] := vars.actdecoder.zone_layouts[vars.log.areaID][pic].Clone()
	}
}

Actdecoder_UpdateCheck()
{
	global vars, settings, json

	update_check := live := ""
	Try update_check := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/refs/heads/layouts" V1StrReplace(vars.poe_version, " ", "_") "/version" V1StrReplace(vars.poe_version, " ", "%20") ".json")
	If update_check
		Try live := json.Load(update_check)

	If live.version
		vars.actdecoder.updater.check := live.Clone()
	Else vars.actdecoder.updater.check := "failed"

	vars.actdecoder.updater.last := A_NowUTC
	If !(live.version > vars.actdecoder.version)
		Return
	vars.actdecoder.updater.available := 1
	If vars.actdecoder.tab && WinExist("ahk_id " vars.hwnd.actdecoder.main)
	{
		vars.hwnd.help_tooltips.Delete("actdecoder_help panel"), vars.hwnd.help_tooltips.actdecoder_update := vars.hwnd.actdecoder.helppanel_bar
		LLKGui.Control("+BackgroundLime", vars.hwnd.actdecoder.helppanel_bar)
	}
}

Actdecoder_ZoneLayouts(mode := 0, v_click := 0, cHWND := "")
{
	global vars, settings
	static toggle := 0

	selection := v_hotkey := subzone := target := check := ErrorLevel := pic := control := ""
	x := y := start := width := height := longpress := max_index := angle := ""
	flip := margin := reset_check := reset_all_check := count := exclude := v_file := xFile := ""
	style := pBitmap := pBitmap_corrected := new_width := axis := pBitmap_resized := hbmBitmap := hidden := ""
	xFirst := yFirst := handle0 := style0 := hwnd0 := wInfo := hInfo := hbmBitmap2 := ""
	w := h := ""
	If !settings.features.actdecoder
		Return

	If Blank(vars.actdecoder.updater.last)
		SetTimer(Actdecoder_UpdateCheck, -100)

	If V1InStr(mode, "SC00")
	{
		For index, val in vars.actdecoder.loaded
			If vars.actdecoder.files[vars.log.areaID " " val "_1"]
				selection := 1
		v_hotkey := V1SubStr(mode, 0) - 1, subzone := vars.actdecoder.zone_layouts[vars.log.areaID].subzone, target := vars.actdecoder.loaded[v_hotkey]
		If (vars.actdecoder.loaded.Count() = 1) && !selection
			Return
		If !V1InStr(target, "x") && FileExist("img\GUI\act-decoder\zones" vars.poe_version "\" vars.log.areaID " " target "_*") && !(selection && v_hotkey = 3)
			Actdecoder_ImageSelect(target), check := 1
		Else If (vars.actdecoder.zone_layouts[vars.log.areaID].subzone || !vars.actdecoder.files[vars.log.areaID " " target "_1"] || V1InStr(vars.actdecoder.loaded.1, "y")) && vars.actdecoder.loaded[v_hotkey] && !V1InStr(vars.actdecoder.loaded[v_hotkey], "x") && (vars.actdecoder.loaded.Count() >= v_hotkey)
		{
			For index, val in vars.actdecoder.loaded
				If (index != v_hotkey)
					vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "|" : "") "\s" val, check := 1
		}
		Else If selection && vars.actdecoder.loaded.HasKey(3) && (!V1InStr(vars.actdecoder.loaded[v_hotkey], "x") || v_hotkey = 3 )
		{
			If (v_hotkey = 3)
			{
				For index, val in vars.actdecoder.loaded
					If (index < 3)
						vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "|" : "") "\s" val, check := 1
			}
			Else If vars.actdecoder.loaded[v_hotkey]
				vars.actdecoder.zone_layouts[vars.log.areaID].subzone := vars.actdecoder.loaded[v_hotkey], check := 1
		}
		Else If V1InStr(target, "x")
			vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "|" : "") "\s" target, check := 1
		If !check
			Return
	}
	Else If V1InStr(mode, "SC0")
		vars.actdecoder.zone_layouts[vars.log.areaID] := V1Map()

	If V1InStr(mode, "SC0")
		ErrorLevel := !KeyWait(V1SubStr(mode, V1InStr(mode, "SC")))

	If cHWND
	{
		check := LLK_HasVal(vars.hwnd.actdecoder, cHWND), pic := V1SubStr(check, V1InStr(check, " ") + 1), control := V1SubStr(check, V1InStr(check, "_") + 1)
		If V1InStr(check, "helppanel")
		{
			ErrorLevel := !KeyWait(Hotkeys_RemoveModifiers(A_ThisHotkey))
			Return
		}

		If (check = "alignment")
		{
			If (v_click = 2)
				Return
			ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.aLayouts := (settings.actdecoder.aLayouts = "vertical") ? "horizontal" : "vertical"), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts arrangement")
			x := (settings.actdecoder.aLayouts = "vertical") ? vars.monitor.x : "", y := (settings.actdecoder.aLayouts = "vertical") ? "" : vars.monitor.y
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
		}
		Else If (check = "reset_bar")
		{
			ErrorLevel := !KeyWait("LButton")
			vars.actdecoder.zone_layouts[vars.log.areaID] := V1Map()
		}
		Else If (check = "reset_all_bar")
		{
			ErrorLevel := !KeyWait("LButton")
			For key, val in vars.actdecoder.zone_layouts
				vars.actdecoder.zone_layouts[key] := V1Map()
		}
		Else If (check = "drag")
		{
			If (v_click = 1)
			{
				start := A_TickCount
				EUI_Position(WinGetPos, , , &width, &height, "ahk_id " vars.hwnd.actdecoder.main)
				While GetKeyState("LButton", "P")
					If (A_TickCount >= start + 200)
					{
						longpress := 1
						LLK_Drag(width, height, &x, &y,, "actdecoder_zones" toggle, 1,,, 1)
						Sleep(10)
					}
				If longpress
					vars.general.drag := 0
			}
			Else x := (settings.actdecoder.aLayouts = "horizontal") ? "" : vars.monitor.x, y := (settings.actdecoder.aLayouts = "horizontal") ? vars.monitor.y : ""
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
		}
		Else If LLK_PatternMatch(check, "", V1Array("_rotate", "_flip"))
		{
			control := V1SubStr(check, V1InStr(check, " ",, 0) + 1), control := V1SubStr(control, 1, V1InStr(control, "_",, 0) - 1)
			If !IsObject(vars.actdecoder.zone_layouts[vars.log.areaID][control])
				vars.actdecoder.zone_layouts[vars.log.areaID][control] := V1Array(0)

			max_index := vars.actdecoder.zone_layouts[vars.log.areaID][control].MaxIndex()
			If V1InStr(check, "_rotate")
			{
				angle := 90 * (V1InStr(A_ThisHotkey, "LButton") ? 1 : -1)
				If IsNumber(LLK_MaxIndex(vars.actdecoder.zone_layouts[vars.log.areaID][control]))
				{
					vars.actdecoder.zone_layouts[vars.log.areaID][control][max_index] += angle
					vars.actdecoder.zone_layouts[vars.log.areaID][control][max_index] *= (Abs(vars.actdecoder.zone_layouts[vars.log.areaID][control][max_index]) >= 360) ? 0 : 1
				}
				Else vars.actdecoder.zone_layouts[vars.log.areaID][control].Push(angle)
			}
			Else
			{
				flip := V1InStr(A_ThisHotkey, "LButton") ? "h" : "v"
				If !IsNumber(vars.actdecoder.zone_layouts[vars.log.areaID][control][max_index]) && (flip = vars.actdecoder.zone_layouts[vars.log.areaID][control][max_index])
					vars.actdecoder.zone_layouts[vars.log.areaID][control].Pop()
				Else vars.actdecoder.zone_layouts[vars.log.areaID][control].Push(flip)
			}
		}
		Else If V1InStr(check, "imagereset_")
		{
			ErrorLevel := !KeyWait("LButton")
			ErrorLevel := !KeyWait("RButton")
			vars.actdecoder.zone_layouts[vars.log.areaID].Delete(control)
		}
		Else If (v_click = 1) && !V1InStr(check, " x") && FileExist("img\GUI\act-decoder\zones" vars.poe_version "\" vars.log.areaID " " pic "_*")
			Actdecoder_ImageSelect(pic)
		Else If (v_click = 1) && !V1InStr(check, " x") && (vars.actdecoder.loaded.Count() != 1)
		{
			control := V1SubStr(check, V1InStr(check, " ") + 1)
			For index, val in vars.actdecoder.loaded
				If (control != val)
					vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "|" : "") "\s" val
		}
		Else If (v_click = 2) && !vars.actdecoder.files[check "_1"]
			vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "|" : "") "\s" pic
		Else Return
	}

	If !Blank(x) || !Blank(y)
	{
		ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.xLayouts := x - vars.monitor.x), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts x")
		ErrorLevel := EUI_Status(IniWrite, (settings.actdecoder.yLayouts := y - vars.monitor.y), "ini" vars.poe_version "\act-decoder.ini", "settings", "zone-layouts y")
	}
	If (v_click = 1) && (check = "drag")
		Return

	If !vars.actdecoder.zone_layouts[vars.log.areaID]
	{
		LLK_Overlay(vars.hwnd.actdecoder.main, "destroy"), vars.hwnd.actdecoder.main := "", vars.actdecoder.current_zone := vars.log.areaID
		Return
	}

	alignment := settings.actdecoder.aLayouts, rota_whitelist := V1Map("1_1_2a", 1)
	rota_block := V1Map("g1_2", 1, "g1_4", 1, "g1_7", 1, "g1_8 1", 1, "g1_11", 1, "g1_12", 1, "g1_14", 1, "g1_15", 1, "g2_2", 1, "g2_4_3 1", 1, "g2_4_3 2", 1, "g2_4_3 3", 1, "g2_4_3 4", 1, "g2_6", 1, "g3_11", 1, "g3_16", 1)

	If (vars.actdecoder.current_zone != vars.log.areaID)
		vars.actdecoder.current_zone := vars.log.areaID
	toggle := !toggle, v_GUI_name := "actdecoder_zones" toggle
	actdecoder_zones := LLKGui.New(v_GUI_name, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 " (mode = 2 ? " +E0x20" : ""))
	LLKGui.Font(v_GUI_name, "s" settings.general.fSize + 4 " Bold cWhite", vars.system.font)
	LLKGui.Color(v_GUI_name, "Green")
	If (mode = 2)
		EUI_Status(WinSetTransColor, "Green " (settings.actdecoder.trans_zones * 25))
	Else EUI_Status(WinSetTransColor, "Green 255")

	LLKGui.Margin(v_GUI_name, (margin := Floor(vars.monitor.h/200)), margin)
	hwnd_old := vars.hwnd.actdecoder.main, vars.hwnd.actdecoder := V1Map("main", actdecoder_zones)

	hwnd := LLKGui.Add(v_GUI_name, "Pic", "Section Border BackgroundTrans  h" settings.general.fHeight " w-1" (vars.actdecoder.tab ? "" : " Hidden"), "HBitmap:*" vars.pics.global.help)
	hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled  xp yp wp hp Border Background" (vars.actdecoder.updater.available ? "Lime" : "Black") . (vars.actdecoder.tab ? "" : " Hidden"), 0)
	vars.hwnd.actdecoder.helppanel := hwnd, vars.hwnd.actdecoder.helppanel_bar := vars.hwnd.help_tooltips["actdecoder_" (vars.actdecoder.updater.available ? "update" : "help panel")] := hwnd1

	If !vars.pics.zone_layouts.drag
		vars.pics.zone_layouts.drag := LLK_ImageCache("img\GUI\drag.png")
	hwnd := LLKGui.Add(v_GUI_name, "Pic", (alignment = "vertical" ? "ys" : "xs") " Border  h" settings.general.fHeight " w-1" (vars.actdecoder.tab ? "" : " Hidden"), "HBitmap:*" vars.pics.zone_layouts.drag)
	vars.hwnd.actdecoder.drag := vars.hwnd.help_tooltips["actdecoder_drag"] := hwnd

	If !vars.pics.zone_layouts.vertical
		vars.pics.zone_layouts.vertical := LLK_ImageCache("img\GUI\vertical_alignment.png"), vars.pics.zone_layouts.horizontal := LLK_ImageCache("img\GUI\horizontal_alignment.png")
	hwnd := LLKGui.Add(v_GUI_name, "Pic", (alignment = "vertical" ? "ys" : "xs") " Border  h" settings.general.fHeight " w-1" (vars.actdecoder.tab ? "" : " Hidden"), "HBitmap:*" vars.pics.zone_layouts[(alignment = "vertical" ? "horizontal" : "vertical")])
	vars.hwnd.actdecoder.alignment := vars.hwnd.help_tooltips["actdecoder_alignment"] := hwnd

	For key, val in vars.actdecoder.zone_layouts
		For key1, val in vars.actdecoder.zone_layouts[key]
			If IsObject(val) && (val.1 || val.Count() > 1) || !IsObject(val) && !Blank(val)
				reset_check := (key = vars.log.areaID ? 1 : reset_check), reset_all_check := 1

	If reset_check
	{
		hwnd := LLKGui.Add(v_GUI_name, "Pic", (alignment = "vertical" ? "ys" : "xs") " Border  BackgroundTrans h" settings.general.fHeight " w-1" (vars.actdecoder.tab ? "" : " Hidden"), "HBitmap:*" vars.pics.global.revert)
		hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack" (vars.actdecoder.tab ? "" : " Hidden"), 0)
		vars.hwnd.actdecoder.reset := hwnd, vars.hwnd.actdecoder.reset_bar := vars.hwnd.help_tooltips["actdecoder_reset"] := hwnd1
	}
	If reset_all_check
	{
		hwnd := LLKGui.Add(v_GUI_name, "Pic", (alignment = "vertical" ? "ys" : "xs") " Border  BackgroundTrans h" settings.general.fHeight " w-1" (vars.actdecoder.tab ? "" : " Hidden"), "HBitmap:*" vars.pics.global.revert_all)
		hwnd1 := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack" (vars.actdecoder.tab ? "" : " Hidden"), 0)
		vars.hwnd.actdecoder.reset_all := hwnd, vars.hwnd.actdecoder.reset_all_bar := vars.hwnd.help_tooltips["actdecoder_reset all"] := hwnd1
	}

	subzone := vars.actdecoder.zone_layouts[vars.log.areaID].subzone, pic_count := ypic_count := pic_count0 := 0, vars.actdecoder.loaded := V1Array(), deep := selection := 0
	While V1InStr(subzone, "_",,, deep + 1)
		deep += 1

	For outer in V1Array(1, 2)
	{
		count := 0 ;, pic_count := (alignment = "vertical") && vars.actdecoder.tab ? Min(4, pic_count) : pic_count
		exclude := vars.actdecoder.zone_layouts[vars.log.areaID].exclude
		Loop Files "img\GUI\act-decoder\zones" vars.poe_version "\" vars.log.areaID " *"
		{
			v_file := V1StrReplace(A_LoopFileName, "." A_LoopFileExt), v_file := V1SubStr(v_file, V1InStr(v_file, " ") + 1), xFile := V1InStr(v_file, "x")
			If !V1RegExMatch(A_LoopFileName, "i)" (subzone ? "\s(" subzone "|x(_x){" deep "})_." : "\s(\d|x)") "\.(jpg|png)$") && !(pic_count0 = 0 && V1InStr(A_LoopFileName, " y")) || exclude && V1RegExMatch(A_LoopFileName, "i)" vars.log.areaID . exclude "\.") || !pic_count0 && V1InStr(A_LoopFileName, " x")
			;|| selection && (count > 3) && !RegExMatch(A_LoopFileName, "i)\s(x|y)")
			;|| settings.actdecoder.generic && !InStr(A_LoopFileName, " y") && vars.actdecoder.files[vars.log.areaID " y_1"]
				Continue

			selection += (vars.actdecoder.files[vars.log.areaID " " v_file "_1"] ? 1 : 0)
			count += 1, pic_count += (outer = 1 ? (selection && (count = 3) && !xFile ? 0.2 : (count < 4 || xFile ? 1 : 0)) : 0), pic_count0 += (outer = 1) && !V1RegExMatch(A_LoopFileName, "i)\s(x|y)") ? 1 : 0
			ypic_count += V1InStr(A_LoopFileName, " y") ? 1 : 0

			If (outer = 1)
				Continue
			If (alignment = "vertical")
				style := (!selection || (selection && count < 4) || xFile ? " Section xs" : " ys")
			Else style := (!selection || (selection && count < 4) || xFile ? " Section ys" : " xs") ;" Section ys"

			pBitmap := Gdip_CreateBitmapFromFile(A_LoopFilePath), Gdip_GetImageDimension(pBitmap, &width, &height)
			For index, operation in vars.actdecoder.zone_layouts[vars.log.areaID][v_file]
				If IsNumber(operation)
				{
					If (operation = 0)
						Continue
					If V1InStr("90,270", Abs(operation)) && (alignment = "horizontal") && (width != height)
					{
						pBitmap_corrected := Gdip_ResizeBitmap(pBitmap, height, 10000, 1,, 1), Gdip_DisposeBitmap(pBitmap)
						pBitmap := pBitmap_corrected
					}
					operation := (operation < 0) ? 360 + operation : operation
					Gdip_ImageRotateFlip(pBitmap, operation//90)

					If V1InStr("90,270", Abs(operation)) && (alignment = "vertical") && (width != height)
					{
						pBitmap_corrected := Gdip_ResizeBitmap(pBitmap, width, 10000, 1,, 1), Gdip_DisposeBitmap(pBitmap)
						pBitmap := pBitmap_corrected
					}
					Gdip_GetImageDimension(pBitmap, &width, &height)
				}
				Else Gdip_ImageRotateFlip(pBitmap, (operation = "h" ? 4 : 6))

			new_width := V1Round(vars.actdecoder.tab && (mode != 2) || !settings.actdecoder.sLayouts1 ? width * settings.actdecoder.sLayouts : vars.monitor.h * (settings.actdecoder.sLayouts1 * 0.05 + 0.1))
			new_width := (new_width * pic_count + margin * (pic_count + 2) + settings.general.fHeight >= (axis := vars.monitor[(settings.actdecoder.aLayouts = "vertical" ? "h" : "w")])) ? V1Round(axis / (pic_count + 0.33)) : new_width
			While Mod(new_width, 8)
				new_width -= 1
			new_width := (selection && (count > 2) && !xFile ? new_width/8 - 2 : new_width)
			pBitmap_resized := Gdip_ResizeBitmap(pBitmap, new_width * (V1InStr(A_LoopFileName, "x") ? 0.66 : 1), 10000, 1, 7, 1)
			Gdip_DisposeBitmap(pBitmap)
			hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap_resized, 0), Gdip_DisposeBitmap(pBitmap_resized)

			hidden := (mode = 2 || pic_count = 1 && (!vars.actdecoder.files[V1StrReplace(A_LoopFileName, "." A_LoopFileExt) "_1"] || subzone || V1InStr(v_file, "y")) || selection && (xFile || count > 3) ? "Hidden " : "")
			LLKGui.Add(v_GUI_name, "Text", hidden "BackgroundTrans Center w" settings.general.fHeight . style, (selection && count > 2 && !xFile ? 3 : count))
			hwnd := LLKGui.Add(v_GUI_name, "Picture", "Border  xp+" (selection && count > 2 && !xFile ? 1 : 0) " yp+" (selection && count > 2 && !xFile ? 1 : 0), "HBitmap:" hbmBitmap)
			If (selection && count > 2 && !xFile)
				LLKGui.Add(v_GUI_name, "Progress", "Disabled BackgroundFuchsia xp-1 yp-1 wp+2 hp+2", 0)
			vars.hwnd.actdecoder[vars.log.areaID " " v_file] := hwnd, DeleteObject(hbmBitmap)
			vars.actdecoder.loaded.Push(selection && count > 2 && !xFile ? "" : v_file)

			If (count = 1)
				EUI_Position(ControlGetPos, &xFirst, &yFirst, , , hwnd)

			If (vars.poe_version || rota_whitelist[vars.log.areaID]) && vars.actdecoder.tab && (mode != 2) && !(rota_block[vars.log.areaID] || rota_block[vars.log.areaID " " v_file]) && !xFile && !(selection && count > 2)
			{
				If !vars.pics.zone_layouts.rotate
					vars.pics.zone_layouts.rotate := LLK_ImageCache("img\GUI\rotate.png")
				If !vars.pics.zone_layouts.flip
					vars.pics.zone_layouts.flip := LLK_ImageCache("img\GUI\flip.png")

				If !rota_whitelist[vars.log.areaID]
				{
					hwnd := LLKGui.Add(v_GUI_name, "Pic", "Border  " (alignment = "horizontal" ? "xs" : "ys") " h" settings.general.fHeight " w-1", "HBitmap:*" vars.pics.zone_layouts.flip)
					vars.hwnd.actdecoder[vars.log.areaID " " v_file "_flip"] := vars.hwnd.help_tooltips["actdecoder_flip" handle0] := hwnd
					style0 := (alignment = "horizontal" ? "x+" settings.general.fWidth//2 " yp" : "y+" settings.general.fWidth//2 " xp")
				}
				Else style0 := (alignment = "horizontal" ? "xs" : "ys")

				hwnd := LLKGui.Add(v_GUI_name, "Pic", "Border  " style0 " h" settings.general.fHeight " w-1", "HBitmap:*" vars.pics.zone_layouts.rotate)
				vars.hwnd.actdecoder[vars.log.areaID " " v_file "_rotate"] := vars.hwnd.help_tooltips["actdecoder_rotate" handle0] := hwnd, handle0 .= "|"
				If (vars.actdecoder.zone_layouts[vars.log.areaID][v_file].Count() > 1) || vars.actdecoder.zone_layouts[vars.log.areaID][v_file].1
				{
					hwnd0 := LLKGui.Add(v_GUI_name, "Pic", "Border  BackgroundTrans " (alignment = "horizontal" ? "x+" settings.general.fWidth//2 " yp" : "y+" settings.general.fWidth//2 " xp") " h" settings.general.fHeight " w-1", "HBitmap:*" vars.pics.global.revert)
					hwnd := LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp  BackgroundBlack", 0)
					vars.hwnd.actdecoder["imagereset_" v_file] := hwnd, vars.hwnd.actdecoder["imageresetpic_" v_file] := hwnd0
				}
			}
		}
		If !pic_count0
			If !FileExist("img\GUI\act-decoder\zones" vars.poe_version "\" vars.log.areaID " y*")
				vars.actdecoder.zone_layouts[vars.log.areaID].exclude := "", pic_count0 := 1, pic_count := 3
			Else If !ypic_count
				Loop Parse exclude, "|"
				{
					If (A_Index = 1)
						vars.actdecoder.zone_layouts[vars.log.areaID].exclude := ""
					If !V1InStr(A_LoopField, "y")
						vars.actdecoder.zone_layouts[vars.log.areaID].exclude .= (!vars.actdecoder.zone_layouts[vars.log.areaID].exclude ? "" : "|") A_LoopField
				}
	}

	reset_check := 0
	For key, val in vars.actdecoder.zone_layouts[vars.log.areaID]
		If IsObject(val) || !Blank(val)
			reset_check := 1

	If vars.actdecoder.tab && !reset_check
	{
		LLKGui.Control("+Hidden", vars.hwnd.actdecoder.reset)
		LLKGui.Control("+Hidden", vars.hwnd.actdecoder.reset_bar)
	}

	If (mode = 1)
	{
		pBitmap := Gdip_CreateBitmapFromFile("img\GUI\act-decoder\zones" vars.poe_version "\explanation" (!pic_count0 ? "_y" : "") "." (!vars.poe_version && !pic_count0 ? "png" : "jpg"))
		Gdip_GetImageDimension(pBitmap, &wInfo, &hInfo)
		pBitmap_resized := Gdip_ResizeBitmap(pBitmap, wInfo * settings.actdecoder.sLayouts, 10000, 1, 7, 1), Gdip_DisposeBitmap(pBitmap)
		hbmBitmap2 := Gdip_CreateHBITMAPFromBitmap(pBitmap_resized, 0), Gdip_DisposeBitmap(pBitmap_resized)
		LLKGui.Add(v_GUI_name, "Picture", "Border " (alignment = "horizontal" ? "xs x" xFirst " y" new_width + margin*4 + settings.general.fHeight : "ys y" yFirst " x" new_width + margin*4 + settings.general.fHeight), "HBitmap:" hbmBitmap2)
		DeleteObject(hbmBitmap2)
	}
	LLKGui.Show(v_GUI_name, "NA AutoSize x10000 y10000")
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.actdecoder.main)
	xPos := Blank(settings.actdecoder.xLayouts) ? (alignment = "horizontal" ? vars.monitor.x + vars.client.xc - w/2 - (settings.general.fHeight + margin)/2 : vars.monitor.x) : vars.monitor.x + settings.actdecoder.xLayouts
	yPos := Blank(settings.actdecoder.yLayouts) ? (alignment = "vertical" ? vars.monitor.y + vars.monitor.h/2 - h/2 - (settings.general.fHeight + margin)/2 : vars.monitor.y) : vars.monitor.y + settings.actdecoder.yLayouts
	xPos := (xPos >= vars.monitor.x + vars.monitor.w / 2) ? xPos - w + 1 : xPos, yPos := (yPos >= vars.monitor.y + vars.monitor.h / 2) ? yPos - h + 1 : yPos
	;Gui_CheckBounds(xPos, yPos, w, h)

	LLKGui.Show(v_GUI_name, "NA AutoSize x" xPos " y" yPos)
	LLK_Overlay(actdecoder_zones, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	Return 1
}

Actdecoder_ZoneLayoutsSize(v_hotkey)
{
	global vars, settings
	static resizing := ""

	ErrorLevel := w := h := ""
	If (v_hotkey = "hide")
	{
		LLK_Overlay(vars.hwnd.actdecoder.main, "hide")
		ErrorLevel := !KeyWait("SC038")
		If WinActive("ahk_id " vars.hwnd.poe_client)
			LLK_Overlay(vars.hwnd.actdecoder.main, "show")
		Return
	}
	Else If V1InStr(v_hotkey, "SC038")
	{
		vars.actdecoder.layouts_lock := !vars.actdecoder.layouts_lock
		ErrorLevel := !KeyWait("SC038")
		Return
	}

	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.actdecoder.main)
	If (v_hotkey = "WheelDown" && settings.actdecoder.sLayouts < 0.4) || (v_hotkey = "WheelUp" && settings.actdecoder.sLayouts * (vars.poe_version ? 660 : 256) >= vars.monitor.h * 0.6) || resizing
		Return

	If (v_hotkey != "MButton")
		settings.actdecoder.sLayouts += (v_hotkey = "WheelDown") ? -0.1 : 0.1, resizing := 1
	Actdecoder_ZoneLayouts((v_hotkey = "MButton") ? 1 : 0)
	If (v_hotkey = "MButton")
	{
		ErrorLevel := !KeyWait("MButton")
		Actdecoder_ZoneLayouts()
	}
	resizing := 0
}
