Init_Runeshape()
{
	global vars, settings

	ErrorLevel := fHeight := fWidth := check := ""
	If !FileExist("ini" vars.poe_version "\rune-ninja.ini")
	{
		ErrorLevel := EUI_Status(IniWrite, settings.general.fSize + 2, "ini" vars.poe_version "\rune-ninja.ini", "settings", "font-size")
		ErrorLevel := EUI_Status(IniWrite, "1=`"ix ,lx §1x `"`n2=`"iox ,lox ,i0x ,l0x ,1ox §10x `"`n3=`"greatwolfs§greatwolf's`"`n4=`"ofthe§of the`"", "ini" vars.poe_version "\rune-ninja.ini", "autocorrect")
	}

	settings.runeshaping := V1Map("autocorrect", V1Array()), ini := IniBatchRead("ini" vars.poe_version "\rune-ninja.ini")
	settings.runeshaping.fSize := ini.settings["font-size"]
	LLK_FontDimensions(settings.runeshaping.fSize, &fHeight, &fWidth), settings.runeshaping.fWidth := fWidth, settings.runeshaping.fHeight := fHeight
	settings.runeshaping.debug := (!Blank(check := ini.settings["enable trouble-shooting"]) ? check : 0)
	settings.runeshaping.colors_default := V1Map("high", "00FF00", "stack", "FFFF00", "unknown", "FF8000")
	settings.runeshaping.hold_ctrl := (!Blank(check := ini.settings["hold down ctrl-key"]) ? check : 0)
	index := LLK_HasVal(vars.imagesearch.search, "runeshaping", 1)
	If !Blank(index)
		If (settings.general.input_method = 2)
			vars.imagesearch.search[index] := "runeshaping2"
		Else vars.imagesearch.search[index] := "runeshaping"

	For key, val in settings.runeshaping.colors_default
		settings.runeshaping["color_" key] := (!Blank(check := ini.settings["color " key]) ? check : val)

	For index, val in ini.autocorrect
		settings.runeshaping.autocorrect[index] := V1Split(val, "§")
	If !LLK_HasVal(settings.runeshaping.autocorrect, "greatwolfs", 1,,, 1)
		settings.runeshaping.autocorrect.InsertAt(3, V1Array("greatwolfs", "greatwolf's"))
	If !LLK_HasVal(settings.runeshaping.autocorrect, "ofthe", 1,,, 1)
		settings.runeshaping.autocorrect.InsertAt(4, V1Array("ofthe", "of the"))
}

Runeshape_OCR()
{
	global vars, settings, JSON

	y := w := h := line := v_object := ""
	start := A_TickCount, cont := (settings.general.input_method = 2), vars.runeshaping := V1Map("text", V1Array())
	x := V1Round(vars.client.h * (cont ? 19/120 : 1/8)), y := V1Round(vars.client.h * (cont ? 23/96 : 11/80)), w := V1Round(vars.client.h * (cont ? 25/72 : 17/45)), h := V1Round(vars.client.h * 0.52)

	text := OCR_Start(x, y, w, h, (settings.runeshaping.debug ? "ALT" : ""), "runeshaping", (cont ? V1Array("controller") : ""))
	If !text
		Return

	While V1InStr(text, "  ")
		text := V1StrReplace(text, "  ", " ")
	Loop Parse text, "`n", "`r`t' "
	{
		line := A_LoopField, v_object := V1Map()
		For index, v_array in settings.runeshaping.autocorrect
			Loop Parse v_array.1, ","
				line := V1StrReplace(line, A_LoopField, v_array.2,, 1)
		If V1RegExMatch(line, "i)\[1\]$")
			v_object.tier := 1, line := V1StrReplace(line, " [1]")
		If V1RegExMatch(line, "i)\d{1,2}x\s")
			v_object.stack := V1SubStr(line, 1, V1InStr(line, "x") - 1), line := V1SubStr(line, V1InStr(line, "x ") + 2)
		Else If V1InStr(line, "x ")
			v_object.stack := "?", line := V1SubStr(line, V1InStr(line, "x ") + 2)
		v_object.line := line, vars.runeshaping.text.Push(v_object)
	}
	Runeshape_GUI()
}

Runeshape_GUI()
{
	global vars, settings
	static toggle := 0

	check := check_economy := ID := price := stack := hText := fHeight := offset := ""
	color := ""
	toggle := !toggle, v_GUI := vars.lootfilter.GUI := "runeshaping" toggle
	hwnd_runeshaping := LLKGui.New(v_GUI, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Font(v_GUI, "s" settings.runeshaping.fSize " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI, 0, 0)
	LLKGui.Color(v_GUI, "Purple")
	EUI_Status(WinSetTransColor, "Purple")

	dBox := V1Round(vars.client.h * (2/45)) - 4, dBox2 := V1Round(vars.client.h * (3/40)) - 4, text := vars.runeshaping.text, prices := V1Array(), max_price := 0
	vars.hwnd.runeshaping := V1Map("main", hwnd_runeshaping)

	For index, v_object in text
	{
		If V1RegExMatch(v_object.line, "thaumaturgic.flux.\(|\sore$")
			check := "expedition", Economy_Update(check)
		Else If V1RegExMatch(v_object.line, "i)uncut.*gem.\(")
			check := "uncutgems", Economy_Update(check)

		If (check_economy := LLK_HasVal(vars.economy.names, v_object.line)) || (check := LLK_HasKey(vars.stash, v_object.line,,,, 1))
		{
			If check_economy
			{
				ID := check_economy, check := LLK_HasKey(vars.economy, ID,,, 1, 1)
				For index, val in check
					If (val != "names")
						check := val
			}
			Else ID := vars.stash[check][v_object.line].ID
			check := (V1InStr(check, "runes") ? "runes" : (V1InStr(check, "currency") ? "currency" : check))
			Economy_Update(check)
			price := vars.economy[check][ID], stack := (IsNumber(v_object.stack) ? v_object.stack : 1), price *= stack
			If IsNumber(price)
				price := V1Round(price, 1), max_price := Max(max_price, price)
			Else price := "???"
			prices.Push(price)
		}
		Else prices.Push("???")
		check := ""
	}

	For index, price in prices
	{
		hText := (text[index].tier ? dBox2 : dBox), fHeight := settings.runeshaping.fHeight, offset := (fHeight >= hText ? 0 : hText//2 - fHeight//2)
		LLKGui.Add(v_GUI, "Text", "x0 y" (index = 1 ? offset : "+" offset + 4) " w" settings.runeshaping.fWidth * Max(5, StrLen(V1StrReplace(V1Round(max_price, (max_price >= 1000 ? 0 : 1)), ".")) + 1) " 0x200 Right Border BackgroundTrans" (fHeight >= hText ? " h" hText : ""), " " (IsNumber(price) ? V1Round(price, (price >= 1000 ? 0 : 1)) : price) " ")
		color := (!IsNumber(price) ? settings.runeshaping.color_unknown : (!IsNumber(text[index].stack) ? settings.runeshaping.color_stack : (price = max_price ? settings.runeshaping.color_high : "White")))
		LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border cBlack Background" color, 100)
		LLKGui.Add(v_GUI, "Text", "Hidden xp yp-" offset " w2 h" hText)
	}
	LLKGui.Show(v_GUI, "NA x" vars.client.x + (V1Round(vars.client.h//2 * 1.01)) " y" vars.client.y + V1Round(vars.client.h * (settings.general.input_method = 2 ? 11/45 : 5/36)))
	LLK_Overlay(hwnd_runeshaping, "show",, v_GUI)
}
