Init_Lootfilter()
{
	global vars, settings

	ErrorLevel := check := font_height := font_width := ini2 := filestamp := tag := ""
	If !FileExist("ini" vars.poe_version "\lootfilter.ini")
		ErrorLevel := EUI_Status(IniWrite, settings.general.fSize, "ini" vars.poe_version "\lootfilter.ini", "settings", "font-size")

	If !IsObject(vars.lootfilter)
		vars.lootfilter := V1Map("search", V1Array(""), "modifications", V1Map(), "modifications_pending", V1Array() , "xPos", V1Array(vars.monitor.x + vars.client.x + vars.client.w - Floor(vars.client.h * 0.6155), vars.monitor.x + vars.client.x + Floor(vars.client.h * 0.6155)) , "yPos", V1Array(vars.monitor.y + vars.client.y + vars.client.h*0.53, vars.monitor.y + vars.client.y + vars.client.h*0.17)) , settings.lootfilter := V1Map(), vars.lootfilter.search.0 := 1, vars.lootfilter_tester := V1Map(), vars.lootfilter.modifications_pending.0 := ""

	vars.lootfilter.beamcolors := V1Map("000000", "off", "FF0000", "Red", "00FF00", "Green", "0000FF", "Blue", "8B4513", "Brown", "FFFFFF", "White", "FFFF00", "Yellow", "00FFFF", "Cyan", "808080", "Grey", "FFA500", "Orange", "FF1493", "Pink", "800080", "Purple")
	ini := IniBatchRead("ini" vars.poe_version "\lootfilter.ini")
	settings.lootfilter.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.lootfilter.fSize, &font_height, &font_width), settings.lootfilter.fHeight := font_height, settings.lootfilter.fWidth := font_width
	LLK_FontDimensions(settings.lootfilter.fSize - 2, &font_height, &font_width), settings.lootfilter.fHeight2 := font_height, settings.lootfilter.fWidth2 := font_width

	If (settings.lootfilter.active_filter := !Blank(check := ini.settings["active filter"]) ? check : "")
		settings.lootfilter.active_filter_file := (!Blank(check := ini.settings["active filter filename"]) ? check : "")

	If settings.lootfilter.active_filter && settings.lootfilter.active_filter_file
	{
		ini2 := IniBatchRead(vars.system.config_folder "\" (vars.poe_version ? "poe2_" : "") "production_Config.ini",, "blank")
		settings.lootfilter.ingame_filter := ini2.ui.item_filter
		filestamp := EUI_Value(FileGetTime, vars.system.config_folder "\OnlineFilters\" settings.lootfilter.active_filter_file)
		settings.lootfilter.last_sync := !Blank(check := ini.settings["last sync"]) ? check : 0
		settings.lootfilter.last_sync := (filestamp ? Max(filestamp, settings.lootfilter.last_sync) : (settings.lootfilter.ingame_filter = "filterspoon.filter" ? 20201010101010 : 0))
	}

	settings.lootfilter.profile := !Blank(check := ini.settings.profile) ? check : 1
	settings.lootfilter.color_background_default := "324F6C", settings.lootfilter.color_accent_default := "282840"
	settings.lootfilter.color_background := !Blank(check := ini.UI["background color"]) ? check : settings.lootfilter.color_background_default
	settings.lootfilter.color_accent := !Blank(check := ini.UI["accent color"]) ? check : settings.lootfilter.color_accent_default
	settings.lootfilter.modifier_key := !Blank(check := ini.settings["modifier key"]) ? check : "alt"
	settings.lootfilter.notify := !Blank(check := ini.settings["sync notification"]) ? check : 0

	settings.lootfilter.defaults := defaults := V1Map("opacity", V1Map("minimum", 100, "medium", 150, "maximum", 255), "size", V1Map("minimum", 25, "medium", 35, "maximum", 45), "volume", V1Map("minimum", 100, "medium", 200, "maximum", 300))
	settings.lootfilter.opacity_minimum := !Blank(check := ini.UI["minimum opacity"]) ? check : defaults.opacity.minimum
	settings.lootfilter.opacity_medium := !Blank(check := ini.UI["medium opacity"]) ? check : defaults.opacity.medium
	settings.lootfilter.opacity_maximum := !Blank(check := ini.UI["maximum opacity"]) ? check : defaults.opacity.maximum
	settings.lootfilter.size_minimum := !Blank(check := ini.UI["minimum size"]) ? check : defaults.size.minimum
	settings.lootfilter.size_medium := !Blank(check := ini.UI["medium size"]) ? check : defaults.size.medium
	settings.lootfilter.size_maximum := !Blank(check := ini.UI["maximum size"]) ? check : defaults.size.maximum
	settings.lootfilter.volume_minimum := !Blank(check := ini.UI["minimum volume"]) ? check : defaults.volume.minimum
	settings.lootfilter.volume_medium := !Blank(check := ini.UI["medium volume"]) ? check : defaults.volume.medium
	settings.lootfilter.volume_maximum := !Blank(check := ini.UI["maximum volume"]) ? check : defaults.volume.maximum

	settings.lootfilter.sound_tags := V1Map()
	Loop 16
		tag := (!Blank(check := ini.sounds[A_Index]) ? check : (A_Index = 6 ? "tink" : A_Index)), settings.lootfilter.sound_tags[tag] := A_Index
}

Lootfilter_ChunkCompare(filter_lines, mod_lines)
{
	global vars, settings

	filter_lines := filter_lines.Clone(), filter_lines.RemoveAt(1)
	If !IsObject(mod_lines.1)
		mod_lines := mod_lines.Clone(), mod_lines.RemoveAt(1)
	For outer in V1Array(1, 2)
		For index1, line1 in (outer = 1 ? filter_lines : mod_lines)
			For key1, val1 in line1
				If !V1RegExMatch(key1, "i)basetype|play|set|minimap|disable")
					If !LLK_HasKey((outer = 2 ? filter_lines : mod_lines), Trim(key1, "`t "), 1,,, 1)
						Return 0
					Else For index2, line2 in (outer = 2 ? filter_lines : mod_lines)
						For key2, val2 in line2
							If V1InStr(key2, Trim(key1, "`t ")) && (val1 != val2)
								Return 0
	Return 1
}

Lootfilter_Clipboard()
{
	global vars, settings

	search := sIndex := ""
	item := vars.omnikey.item
	If !(item.itembase . item.name)
	{
		LLK_ToolTip(Lang_Trans("global_match"),,,,, "FF8000")
		Return
	}
	search := V1StrReplace(vars.omnikey.clipboard, "`r`n", "`n"), search := V1StrReplace(search, " (augmented)")
	sIndex := vars.lootfilter.search.0, current_search := (IsObject(vars.lootfilter.search[sIndex]) ? vars.lootfilter.search[sIndex].clipboard : vars.lootfilter.search[sIndex])
	If (search != current_search)
		vars.lootfilter.search.RemoveAt(sIndex + (current_search ? 1 : 0), 9999), vars.lootfilter.search.Push(V1Map("clipboard", search, "item", vars.omnikey.item.Clone())), vars.lootfilter.search.0 += (current_search ? 1 : 0)
	Lootfilter_Editor("clipboard")
}

Lootfilter_Customize(cHWND := "")
{
	global vars, settings

	check := parse := v_type := tier := target_index := ErrorLevel := indexes := sliders := ""
	types := params := setting := iTarget := current := input := economy := modifications := ""
	reset := match := warning := size := opacity := sound := volume := colors := ""
	beam := tempbeam := minimap := RGB := toggle := lines := remove := newtier := ""
	count := ""
	check := LLK_HasVal(vars.hwnd.lootfilter, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), profile := settings.lootfilter.profile, accent_color := settings.lootfilter.color_accent
	If V1InStr(check, "toggle_")
		parse := Trim(V1SubStr(check, V1InStr(check, "|")), " |"), parse := V1Split(parse, "|", " "), v_type := parse.1, tier := parse.2
	For index, v_object in vars.lootfilter.modifications_pending
		If (v_object.action = "presentation") && (parse && v_object.type = v_type && v_object.tier = tier || v_object.type = vars.lootfilter.last_type && v_object.tier = vars.lootfilter.last_tier)
		{
			target_index := index
			Break
		}

	If !V1RegExMatch(check, "i)customize_memorystrands|globalsetting_(map|gem|strand|flask)")
	{
		ErrorLevel := !KeyWait("LButton")
		ErrorLevel := !KeyWait("RButton")
	}

	Switch
	{
		Case V1InStr(check, "globalsetting_"):
		indexes := V1Map("visual", -1, "gem", -11, "map", -21, "strand", -31, "flask", -41, "socket", -51, "economy1", -101, "economy2", -102, "economy3", -103, "economy4", -104, "economy5", -105)
		sliders := V1Map("map", V1Map("tier", V1Array(0, 17, 8)), "gem", V1Map("level", V1Array(0, 22, 8), "quality", V1Array(0, 24, 8), "skilllevel", V1Array(0, 20, 8), "spiritlevel", V1Array(0, 20, 8), "supportlevel", V1Array(0, 5, 8)) , "strand", V1Map("strands high", V1Array(0, 101, 3), "strands", V1Array(0, 101, 3)), "flask", V1Map("quality", V1Array(0, 21, 8)))
		If !vars.poe_version
			types := V1Map("gem", "gems > generic", "map", "maps", "strand", "gear > memorystrand", "flask", "endgameflasks", "economy1", "currency", "economy2", "divination", "economy3", "currency > essence" , "economy5", "fragments > scarabs")
		Else types := V1Map("gem", "gems > uncut", "flask", "endgame > salvagable", "socket", "endgame > salvagable", "economy1", "currency", "economy3", "currency > essence", "economy4", "sockets > general")
		params := V1Split(control, "|"), setting := params.1, v_type := params.2, iTarget := indexes[setting]
		current := LLK_CloneObject(IsObject(vars.lootfilter.modifications_pending[iTarget]) ? vars.lootfilter.modifications_pending[iTarget] : vars.lootfilter.modifications["profile" profile][iTarget])

		If params.3
			input := (params.3 = "off" ? 0 : (params.3 = "on" ? 1 : (params.1 = "socket" ? params.3 : settings.lootfilter[params.2 "_" params.3])))
		Else input := Gui_Slider(cHWND, V1Array(sliders[setting][v_type].1, (current.modifications[v_type] ? current.modifications[v_type] : 0), sliders[setting][v_type].2), sliders[setting][v_type].3)

		If V1InStr(control, "stacks")
			If current.stacks
				current.Delete("stacks")
			Else current.stacks := 1
		If (economy := V1InStr(control, "economy"))
		{
			input := LLK_ControlGet(vars.hwnd.lootfilter["cutoff_" v_type]), input := (input = "" ? 0 : Trim(V1StrReplace(input, ",", "."), " ")), input := (V1SubStr(input, 1, 1) = "." ? "0" input : input)
			If !Blank(input) && (input != 0) && (!IsObject(modifications := Lootfilter_Economy(v_type, input, current.stacks)) || !modifications.Count())
			{
				LLK_ToolTip(Lang_Trans((modifications = -1 ? "global_errorname" : (!modifications.Count() ? "lootfilter_lowcutoff" : "async_pricefailed")), (modifications = -1 ? 2 : 1)), 2,,,, "FF8000")
				Return
			}
		}

		If !economy && (input = current.modifications[v_type] || !input && !current.modifications[v_type]) || economy && !input && !current.action
			Return

		If current.Count()
		{
			vars.lootfilter.modifications_pending[iTarget] := current.Clone()
			If input
			{
				If (current.modifications.toggle = "off")
					vars.lootfilter.modifications_pending[iTarget].modifications := V1Map()
				If !economy
					vars.lootfilter.modifications_pending[iTarget].modifications[v_type] := input
				Else vars.lootfilter.modifications_pending[iTarget].modifications := modifications, vars.lootfilter.modifications_pending[iTarget].action := "economy|" input
				reset := (V1RegExMatch(setting, "i)map|economy") ? 1 : 0)
			}
			Else
			{
				If economy
					vars.lootfilter.modifications_pending[iTarget].modifications := "", vars.lootfilter.modifications_pending[iTarget].Delete("stacks"), vars.lootfilter.modifications_pending[iTarget].action := "economy|"
				Else If vars.lootfilter.modifications_pending[iTarget].modifications[v_type]
					vars.lootfilter.modifications_pending[iTarget].modifications.Delete(v_type)
				If !vars.lootfilter.modifications_pending[iTarget].modifications.Count()
					vars.lootfilter.modifications_pending[iTarget].modifications := V1Map("toggle", "off")
				reset := 1
			}
		}
		Else vars.lootfilter.modifications_pending[iTarget] := V1Map("action", (economy ? "economy|" input : "global " setting "s"), "modifications", (economy ? modifications : V1Map((v_type), input)), "type", types[setting])

		If economy && (vars.lootfilter.modifications_pending[iTarget].modifications.toggle = "off") && !vars.lootfilter.modifications["profile" profile][iTarget].modifications.Count()
			match := 1
		Else For kSetting, v_array in (!vars.poe_version ? V1Map("flask", V1Array("quality"), "gem", V1Array("quality", "level"), "map", V1Array("tier"), "strand", V1Array("strands high", "strands"), "visual", V1Array("size", "opacity", "volume")) : V1Map("flask", V1Array("quality"), "gem", V1Array("skilllevel", "spiritlevel", "supportlevel"), "socket", V1Array("sockets"), "visual", V1Array("size", "opacity", "volume")))
			If (setting = kSetting)
			{
				match := 1
				For index, val in v_array
					match *= (vars.lootfilter.modifications_pending[iTarget].modifications[val] = vars.lootfilter.modifications["profile" profile][iTarget].modifications[val])
				Break
			}

		If match
			vars.lootfilter.modifications_pending.Delete(iTarget), reset := 1

		If reset
		{
			Lootfilter_Load("init_" settings.lootfilter.active_filter)
			For index, v_object in vars.lootfilter.modifications_pending
				If !V1InStr(v_object.action, "economy") && (v_object.modifications.toggle != "off") && (warning := Lootfilter_Modify(v_object))
					vars.lootfilter.modifications_pending[index].warning := warning
		}
		Else If (warning := Lootfilter_Modify(vars.lootfilter.modifications_pending[iTarget]))
			vars.lootfilter.modifications_pending[iTarget].warning := warning
		;######################################################
		Case V1InStr(check, "customize_size"):
		size := settings.lootfilter["size_" V1SubStr(check, V1InStr(check, "|") + 1)]
		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("SetFontSize", size)), vars.lootfilter.modifications_pending.Push(v_object)
		Else vars.lootfilter.modifications_pending[target_index].modifications.SetFontSize := size, v_object := vars.lootfilter.modifications_pending[target_index]
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "customize_opacity"):
		opacity := settings.lootfilter["opacity_" V1SubStr(check, V1InStr(check, "|") + 1)]
		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map()), vars.lootfilter.modifications_pending.Push(v_object) , target_index := vars.lootfilter.modifications_pending.MaxIndex()

		v_object := vars.lootfilter.modifications_pending[target_index]
		If !v_object.modifications.SetBackgroundColor
			v_object.modifications.SetBackgroundColor := V1Array("", "", "", opacity)
		Else v_object.modifications.SetBackgroundColor.4 := opacity
		Lootfilter_Modify(v_object)
		;######################################################
		Case (check = "customize_memorystrands"):
		input := Gui_Slider(cHWND, V1Array(5, vars.lootfilter.last_style.memorystrands, 100), 15,, 5)

		If (input = vars.lootfilter.last_style.memorystrands)
			Return
		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("MemoryStrands", input)), vars.lootfilter.modifications_pending.Push(v_object)
		Else vars.lootfilter.modifications_pending[target_index].modifications.MemoryStrands := input, v_object := vars.lootfilter.modifications_pending[target_index]
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "customize_mapicon"):
		If Blank(input := Gui_DropDownList(vars.ddl.minimap, LLK_WinGetPos(cHWND, "array"))) || V1RegExMatch(vars.lootfilter.last_style.minimapicon, "i)" input "$")
			Return

		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("MinimapIcon", V1Array("", "", input))), vars.lootfilter.modifications_pending.Push(v_object)
		Else
		{
			If !IsObject(vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon)
				vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon := V1Array()
			vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon.3 := input, v_object := vars.lootfilter.modifications_pending[target_index]
		}
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "customize_mapsize"):
		input := V1Split(control, "|").3

		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("MinimapIcon", V1Array(input, "", ""))), vars.lootfilter.modifications_pending.Push(v_object)
		Else
		{
			If !IsObject(vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon)
				vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon := V1Array()
			vars.lootfilter.modifications_pending[target_index].modifications.MinimapIcon.1 := input, v_object := vars.lootfilter.modifications_pending[target_index]
		}
		Lootfilter_Modify(v_object)
		;######################################################
		Case (check = "customize_sound"):
		If Blank(input := Gui_DropDownList(vars.ddl[control], LLK_WinGetPos(cHWND, "array")))
			Return
		sound := settings.lootfilter.sound_tags[input]

		If !Blank(sound) && V1RegExMatch(vars.lootfilter.last_style.playalertsound, "^" sound "\s\d{1,3}")
			Return
		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("PlayAlertSound", (sound ? V1Array(sound) : "off"))), vars.lootfilter.modifications_pending.Push(v_object)
		Else If sound
		{
			If !IsObject(vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound)
				vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound := V1Array()
			vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound.1 := sound, v_object := vars.lootfilter.modifications_pending[target_index]
		}
		Else vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound := "off", v_object := vars.lootfilter.modifications_pending[target_index]
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "customize_volume"):
		volume := settings.lootfilter["volume_" V1Split(control, "|").2]
		If V1RegExMatch(vars.lootfilter.last_style.playalertsound, "\d{1,2}\s" volume "$")
			Return

		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map("PlayAlertSound", V1Array("", volume))), vars.lootfilter.modifications_pending.Push(v_object)
		Else If IsObject(vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound)
			vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound.2 := volume, v_object := vars.lootfilter.modifications_pending[target_index]
		Else vars.lootfilter.modifications_pending[target_index].modifications.PlayAlertSound := V1Array("", volume), v_object := vars.lootfilter.modifications_pending[target_index]
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "customize_"):
		colors := vars.lootfilter.beamcolors, beam := V1InStr(check, "_beam"), tempbeam := V1InStr(check, "_tempbeam"), minimap := V1InStr(check, "_mapcolor")

		If !tempbeam
			If (vars.system.click = 1)
			{
				RGB := (beam || minimap ? RGB_Picker(V1Split(control, "|").2, colors, accent_color) : RGB_Picker(vars.lootfilter.last_style["Set" control "Color"],, accent_color))
				If Blank(RGB)
					Return
			}
			Else
			{
				For iChunk, vChunk in vars.lootfilter.active_filter.stock
					If (vChunk.type && vChunk.type = vars.lootfilter.last_type) && (vChunk.tier && vChunk.tier = vars.lootfilter.last_tier)
						For iLine, vLine in vChunk.lines
							For key, val in vLine
								If !beam && V1InStr(key, "Set" control "Color")
									RGB := RGB_Convert(val)
								Else If beam && V1InStr(key, "playeffect") || minimap && V1InStr(key, "minimapicon")
									RGB := LLK_HasVal(colors, V1Split(val, " ")[beam ? 1 : 2])
				If !beam && !minimap && Blank(RGB)
				{
					LLK_ToolTip(Lang_Trans("global_match"),,,,, "FF8000")
					Return
				}
			}

		If !target_index
			v_object := V1Map("action", "presentation", "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier, "modifications", V1Map()), vars.lootfilter.modifications_pending.Push(v_object) , target_index := vars.lootfilter.modifications_pending.MaxIndex()

		v_object := vars.lootfilter.modifications_pending[target_index]
		For key in vars.hwnd.lootfilter
			If (beam || tempbeam) && V1InStr(key, "_beam")
				current := V1Split(key, "|").2

		If beam && (Blank(RGB) || RGB = "000000")
			v_object.modifications.PlayEffect := "off"
		Else If minimap && (Blank(RGB) || RGB = "000000")
			v_object.modifications.MinimapIcon := "off"
		Else If beam || tempbeam
		{
			If IsObject(v_object.modifications.PlayEffect)
				v_object.modifications.PlayEffect[beam ? 1 : 2] := (beam ? colors[RGB] : (V1InStr(control, "|temp") ? "perma" : "Temp"))
			Else v_object.modifications.PlayEffect := (beam ? V1Array(colors[RGB]) : V1Array(colors[current], (V1InStr(control, "|temp") ? "perma" : "Temp")))
		}
		Else If minimap
		{
			params := V1Split(control, "|")
			If IsObject(v_object.modifications.MinimapIcon)
				v_object.modifications.MinimapIcon.2 := colors[RGB]
			Else v_object.modifications.MinimapIcon := V1Array((!Blank(params.3) ? params.3 : 1), colors[RGB], (params.4 ? params.4 : "Circle"))
		}
		Else If !v_object.modifications["Set" control "Color"]
			v_object.modifications["Set" control "Color"] := RGB_Convert(RGB), v_object.modifications["Set" control "Color"].4 := ""
		Else
			For index, val in RGB_Convert(RGB)
				v_object.modifications["Set" control "Color"][index] := val
		Lootfilter_Modify(v_object)
		;######################################################
		Case V1InStr(check, "toggle_"):
		parse := Trim(V1SubStr(check, V1InStr(check, "|")), " |"), parse := V1Split(parse, "|", " "), v_type := parse.1, tier := parse.2, toggle := V1SubStr(control, 1, V1InStr(control, "|") - 1)
		If target_index && (vars.lootfilter.modifications_pending[target_index].modifications.visibility)
		{
			If (vars.lootfilter.modifications_pending[target_index].modifications.visibility = toggle)
				Return
			vars.lootfilter.modifications_pending[target_index].modifications.visibility := toggle, Lootfilter_Modify(vars.lootfilter.modifications_pending[target_index])
			vars.lootfilter.modifications_pending[target_index].modifications.Delete("visibility")
			If !vars.lootfilter.modifications_pending[target_index].modifications.Count()
				vars.lootfilter.modifications_pending.RemoveAt(target_index)
		}
		Else If target_index
			vars.lootfilter.modifications_pending[target_index].modifications.visibility := toggle, Lootfilter_Modify(vars.lootfilter.modifications_pending[target_index])

		If !target_index
		{
			For index, chunk in vars.lootfilter.active_filter.final
				If (chunk.type = v_type && chunk.tier = tier)
				{
					If V1RegExMatch(chunk.lines.1, "i)^.{0,2}" toggle)
						Return
					Break
				}
			v_object := V1Map("action", "presentation", "type", v_type, "tier", tier, "modifications", V1Map("visibility", toggle)), vars.lootfilter.modifications_pending.Push(v_object), Lootfilter_Modify(v_object)
		}
		;######################################################
		Case V1InStr(check, "movetier_"):
		lines := vars.lootfilter.active_filter.final[vars.lootfilter.last_chunk].lines.Clone(), remove := V1Array(1)
		For index, line in lines
			For key, val in line
				If V1RegExMatch(key, "i)basetype|play|set|minimap")
					remove.InsertAt(1, index)
		For index, val in remove
			lines.RemoveAt(val)

		If (newtier := V1InStr(check, "newtier"))
		{
			count := 0
			While LLK_HasVal(vars.lootfilter.structure[vars.lootfilter.last_type], "exui_hide" (count ? count : ""),,,, 1)
				count += 1
		}
		Else
		{
			If (vars.system.click = 2)
			{
				LLKGui.Control("", vars.hwnd.lootfilter.search_edit, "type: `"" vars.lootfilter.last_type "`", tier: `"" control "`"")
				Lootfilter_Editor("search")
				Return
			}
			Else If (control = vars.lootfilter.last_tier)
				Return
		}
		v_object := V1Map("action", (newtier ? "newtier" : "movetier"), "type", vars.lootfilter.last_type, "tier", (newtier ? "exui_hide" (count ? count : "") : control) , "modifications", V1Map((newtier ? "newtier" : "movetier"), vars.lootfilter.last_item), "source", V1Map("lines", lines, "type", vars.lootfilter.last_type, "tier", vars.lootfilter.last_tier))
		If (warning := Lootfilter_Modify(v_object))
			v_object.warning := warning
		vars.lootfilter.modifications_pending.Push(v_object), vars.lootfilter.search.Pop(), vars.lootfilter.search.0 -= 1
		;######################################################
		Case check:
		LLK_ToolTip("no action")
		Return
	}
	Lootfilter_Editor()
}

Lootfilter_Dump()
{
	global vars, settings

	dump := ""
	For index, val in vars.lootfilter.active_filter.final
	{
		If !IsObject(val)
			dump .= (dump ? "`n`n" : "") . val
		Else
		{
			For index2, line in val.lines
				If !IsObject(line)
					dump .= (index2 = 1 ? "`n`n" : "`n") line
				Else
					For key, line2 in line
						dump .= "`n" key " " line2
		}
	}
	new_file := FileOpen(vars.system.config_folder "\FilterSpoon.filter", "w", "UTF-8-RAW")
	new_file.Write(dump "`n"), new_file.Close()
}

Lootfilter_Economy(v_type, input, stacks := 0)
{
	global vars, settings
	static types := V1Map("currency", "currency", "divcards", "divination", "essences", "currency > essence", "socketables", "sockets > general", "scarabs", "fragments > scarabs"), style_tiers := ""

	size := type1 := tier1 := dump := lines := ""
	If !IsNumber(input)
		Return -1

	batch := (v_type = "socketables" ? V1Array("runes", "idols", "soulcores") : V1Array(v_type))
	For index, currency_type in batch
	{
		Economy_Update(currency_type, 10)
		If (vars.economy[currency_type].timestamp.2 = "failed")
			Return 0
	}
	modifications := V1Array()

	If !style_tiers
		style_tiers := (vars.poe_version ? V1Map("currency", "c", "essences", "c", "socketables", "c") : V1Map("currency", "t4chaos", "divcards", "t4", "essences", "t3", "scarabs", "t4"))

	stack_sizes := V1Array(V1Map()), stack_style := V1Array()
	For index, currency_type in batch
		For item, price in vars.economy[currency_type]
			If !(item := vars.economy.names[item]) || !LLK_HasVal(vars.lootfilter.active_filter.structure[types[v_type]], "`"" item "`"", 1,,, 1)
				Continue
			Else If (price < input)
			{
				stack_sizes.1[item] := 1, size := ((V1Round(input/price, 2) <= (input//price) * 1.11) ? V1Round(input//price) : Ceil(input / price))
				If !stacks || (size > 6)
					Continue
				If !IsObject(stack_sizes[size])
					stack_sizes[size] := V1Map()
				stack_sizes[size][item] := 1
			}

	If stacks
	{
		For iChunk, vChunk in vars.lootfilter.active_filter.final
			If (vChunk.type = types[v_type] && vChunk.tier = style_tiers[v_type])
			{
				For iLine, oLine in vChunk.lines
					For key, val in oLine
						If V1RegExMatch(key, "i)^.{0,2}(set|play|minimap)")
							stack_style.Push(V1Map((key), val))
				Break
			}
		If !stack_style.Count()
			stack_style := V1Array(V1Map("SetFontSize", 45), V1Map("SetTextColor", "0 0 0 255"), V1Map("SetBorderColor", "0 0 0 255"), V1Map("SetBackgroundColor", "240 90 35 255"), V1Map("PlayAlertSound", "2 300"), V1Map("PlayEffect", "Yellow") , V1Map("MinimapIcon", "1 Yellow Circle"))
	}

	Loop stack_sizes.Length()
	{
		index := stack_sizes.Length() - (A_Index - 1)
		If !IsObject(stack_sizes[index])
			Continue

		type1 := "exui_economy > " v_type, tier1 := (index = 1 ? "hidden" : index "-" Lang_Trans("lootfilter_stack")), dump := ""
		For item in stack_sizes[index]
			dump .= (dump ? " " : "") "`"" item "`""

		If (index != 1)
			lines := stack_style.Clone()
		Else lines := V1Array()
		lines.InsertAt(1, (index = 1 ? "Hide" : "Show") " # $type->" V1StrReplace(type1, " > ", "->") " $tier->" tier1, V1Map("`tBaseType ==", dump))

		If (index != 1)
			lines.InsertAt(2, V1Map("`tStackSize >=", index))
		Else lines.Push(V1Map("`tSetBorderColor", "255 0 0")), lines.Push(V1Map("`tDisableDropSound", "True"))
		modifications.Push(V1Map("action", (modifications.Count() ? "dumptier" : "newtype"), "type", type1, "tier", tier1, "modifications", lines.Clone()))
	}
	Return modifications
}

Lootfilter_Editor(cHWND := "")
{
	global vars, settings, json
	static toggle := 0, fSize := "", wLabels := "", wExpand := "", hItems := "", hItems2 := "", wSyncApply := "", wShowHide := "", wQualityLevel := "", wOff := "", wApplyUpdate := "", wStacks := "", background := "", collapsed_tiers := V1Map(), collapsed_types := V1Map(), last_chunk := "", modbox_div := 40, minimap_icons := V1Array("Circle", "Diamond", "Hexagon", "Square", "Star", "Triangle", "Cross", "Moon", "Raindrop", "Kite", "Pentagon", "UpsideDownHouse")

	check := ErrorLevel := input := file_name := new_search := data := Parse := iMod := ""
	skip_reapply := v_error := pTier := pType := height := width := hLabels := hSyncApply := ""
	hExpand := hShowHide := hQualityLevel := hOff := hApplyUpdate := hStacks := label := handle_profiles := ""
	active_filter := cPos := wMax := modifications := count := dummy_array := dummy_array0 := color := ""
	style := wSettings := league := labels := oCurrent := available := disabled := wLabel := ""
	handle_tooltip := handle_stacks := collapsed := visuals := value := handle_visuals := maps := gems := ""
	strands := flasks := handle := sockets := yFirst := v_type := tier := last_style := ""
	prev_type := hwnd_typeheader := searchtype_handle := typeheader_handle := hwnd_tierbrace := label_tier := trans := hwnd_tier_collapse := ""
	hwnd_bar := handle_tiers := show := hwnd_showhide := handle_showhide := hwnd_tier := tags := campaign := ""
	v_break := handle_items := hwnd_tierbraceclose := hwnd_selectionheader_bar := hwnd_selectionheader := opacity := size := beam := ""
	sound := volume := map_size := map_color := map_icon := color_check := icon_check := beamcolor := ""
	hwnd_beam := ddl := soundcheck := hwnd_divider := hwnd_condition := style_defaults := oLast_chunk := strand_check := ""
	hwnd_movetier := hidden := hide_check := last_movetier := ""
	If (cHWND = "close")
	{
		LLK_Overlay(vars.hwnd.lootfilter.main, "destroy"), vars.hwnd.lootfilter := ""
		Return
	}

	check := LLK_HasVal(vars.hwnd.lootfilter, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1), profile := settings.lootfilter.profile
	If check
	{
		ErrorLevel := !KeyWait("LButton")
		If !V1InStr(check, "modification_")
			ErrorLevel := !KeyWait("RButton")
	}

	Switch
	{
		Case (check = "list_reload"):
		Lootfilter_Load("refresh", (vars.system.click = 2 && settings.general.dev ? 1 : 0))
		;######################################################
		Case (check = "filter_select"):
		input := Gui_DropDownList(vars.ddl.filter_pick, LLK_WinGetPos(cHWND, "array")), input := V1SubStr(input, 1, V1InStr(input, " (") - 1)

		If !input || (settings.lootfilter.active_filter = input)
			Return
		Else If (vars.system.click = 1)
		{
			If settings.lootfilter.active_filter
				vars.lootfilter.update_applied := 1
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.lootfilter.active_filter := input) "`"", "ini" vars.poe_version "\lootfilter.ini", "settings", "active filter")
			ErrorLevel := EUI_Status(IniWrite, "`"" (settings.lootfilter.active_filter_file := vars.lootfilter.filters_list[input].1) "`"", "ini" vars.poe_version "\lootfilter.ini", "settings", "active filter filename")
			Lootfilter_Load("init_" input)
		}
		Else If (vars.system.click = 2)
		{
			file_name := vars.lootfilter.filters_list[input].1
			ErrorLevel := EUI_Status(FileDelete, vars.system.config_folder "\OnlineFilters\" file_name)
			vars.lootfilter.filters_list.Delete(input)
		}
		;######################################################
		Case V1InStr(check, "profile_"):
		If (control = profile)
			Return
		ErrorLevel := EUI_Status(IniWrite, (profile := settings.lootfilter.profile := control), "ini" vars.poe_version "\lootfilter.ini", "settings", "profile")
		If settings.lootfilter.active_filter
			Lootfilter_Load("init_" settings.lootfilter.active_filter), vars.lootfilter.update_applied := 1
		;######################################################
		Case (check = "cancel"):
		vars.lootfilter.modifications_pending := V1Array(), vars.lootfilter.modifications_pending.0 := "", Lootfilter_Load("init_" settings.lootfilter.active_filter)
		;######################################################
		Case (check = "filter_apply"):
		For index, val in vars.lootfilter.modifications_pending
			If IsObject(val) && (val.modifications.toggle != "off")
			{
				If (index > 0)
					vars.lootfilter.modifications["profile" profile].Push(val)
				val.Delete("warning")
				ErrorLevel := EUI_Status(IniWrite, "`"" json.dump(val) "`"", "ini" vars.poe_version "\lootfilter.ini", "modifications - profile " profile, (index < 0 ? index : vars.lootfilter.modifications["profile" profile].MaxIndex()))
			}
			Else If (val.modifications.toggle = "off")
				ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\lootfilter.ini", "modifications - profile " profile, index)

		vars.lootfilter.modifications_pending := V1Array(), vars.lootfilter.modifications_pending.0 := ""
		Lootfilter_Load("init_" settings.lootfilter.active_filter)
		Lootfilter_Dump()
		A_Clipboard := "/itemfilter FilterSpoon"
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
		If ErrorLevel
		{
			LLK_ToolTip(Lang_Trans("global_errorpaste"), 2,,,, "Red")
			Return
		}
		SendInput("{ENTER}")
		Sleep(100)
		SendInput("^{a}^{v}{ENTER}")
		If vars.lootfilter.update_applied
		{
			vars.lootfilter.last_notification := 0
			ErrorLevel := EUI_Status(IniWrite, (settings.lootfilter.last_sync := A_Now), "ini" vars.poe_version "\lootfilter.ini", "settings", "last sync")
		}
		vars.lootfilter.update_applied := 0
		;######################################################
		Case (check = "update_check"):
		A_Clipboard := "/itemfilter " settings.lootfilter.active_filter
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
		If ErrorLevel
		{
			LLK_ToolTip(Lang_Trans("global_errorpaste"), 2,,,, "Red")
			Return
		}
		SendInput("{ENTER}")
		Sleep(100)
		SendInput("^{a}^{v}{ENTER}")
		vars.lootfilter.update_pending := V1Array(vars.lootfilter.filters_list[settings.lootfilter.active_filter].1, A_TickCount)
		Return
		;######################################################
		Case (check = "search_ok" || cHWND = "search"):
		input := Trim(LLK_ControlGet(vars.hwnd.lootfilter.search_edit), " ,")
		If !Blank(input) && (input != vars.lootfilter.search[vars.lootfilter.search.0])
			vars.lootfilter.search.RemoveAt(vars.lootfilter.search.0 + 1, 9999), vars.lootfilter.search.Push(input), vars.lootfilter.search.0 += 1
		Else Return
		;######################################################
		Case (check = "search_reset") || (cHWND = "home"):
		new_search := V1Array("", "", "")
		EUI_Status(ControlFocus, vars.hwnd.lootfilter.search_edit)
		;######################################################
		Case V1InStr(check, "searchhistory_") || V1InStr(cHWND, "searchhistory_"):
		control := (V1InStr(cHWND, "searchhistory_") ? V1SubStr(cHWND, V1InStr(cHWND, "_") + 1) : control)
		If (control = "minus" && vars.lootfilter.search.0 = 1) || (control = "plus" && vars.lootfilter.search.0 = Max(vars.lootfilter.search.Count() - 1, 1))
			Return
		vars.lootfilter.search.0 += (control = "minus" ? -1 : 1)
		;######################################################
		Case (check = "collapse_history"):
		vars.lootfilter.collapse_history := !vars.lootfilter.collapse_history
		;######################################################
		Case V1InStr(check, "economy_"):
		new_search := V1Split(control, "|")
		;######################################################
		Case V1InStr(check, "browsesetting_"):
		If V1InStr("visuals,economy", control)
		{
			Settings_menu(control = "visuals" ? "filterspoon" : "general")
			Return
		}
		Else new_search := (V1InStr(control, ";") ? V1Split(control, ";") : V1Array(control))
		;######################################################
		Case V1InStr(check, "modification_"):
		If (vars.system.click = 1) && control
		{
			data := (!V1InStr(control, "pending") ? vars.lootfilter.modifications["profile" profile] : vars.lootfilter.modifications_pending), control := V1StrReplace(control, "pending")
			new_search := V1Array(data[control].type, V1StrReplace(data[control].tier, "_", "."))
		}
		Else If !LLK_Progress(vars.hwnd.lootfilter[check "_bar"], "RButton",,, 500)
			Return
		Else
		{
			If V1InStr(control, "pending")
			{
				Loop Parse control
					If IsNumber(A_LoopField)
						iMod .= A_LoopField
				vars.lootfilter.modifications_pending.RemoveAt(iMod + 1, 9999)
			}
			Else Loop vars.lootfilter.modifications["profile" profile].Length()
				If (A_Index > control)
					ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\lootfilter.ini", "modifications - profile " profile, A_Index)

			If !V1InStr(control, "pending")
				vars.lootfilter.modifications_pending.RemoveAt(1, 9999)
			skip_reapply := (control = vars.lootfilter.modifications["profile" profile].Length() ? 1 : 0)
			Lootfilter_Load("init_" settings.lootfilter.active_filter)

			If V1InStr(control, "pending") || skip_reapply
			{
				For index, v_object in vars.lootfilter.modifications_pending
					If !V1InStr(v_object.action, "economy")
						Lootfilter_Modify(v_object)
			}
			Else
			{
				Lootfilter_Dump()
				A_Clipboard := "/itemfilter FilterSpoon"
				EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
				ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client, , 2)
				If ErrorLevel
				{
					v_error := "paste"
					vars.lootfilter.update_applied := 1
				}
				Else
				{
					SendInput("{ENTER}")
					Sleep(100)
					SendInput("^{a}^{v}{ENTER}")
				}
			}
		}
		;######################################################
		Case V1InStr(check, "searchtype_"):
		If (vars.system.click = 2)
			new_search := V1Array(Trim(control, "|"))
		Else collapsed_types[Trim(control, "|")] := !collapsed_types[Trim(control, "|")]
		;######################################################
		Case V1InStr(check, "collapsetier_"):
		pTier := Trim(V1SubStr(control, 1, V1InStr(control, "_type") - 1), "|"), pType := Trim(V1SubStr(control, V1InStr(control, "_type") + 5), "|")
		collapsed_tiers[pType "|" pTier] := !collapsed_tiers[pType "|" pTier]
		;######################################################
		Case V1InStr(check, "searchtier_"):
		pTier := Trim(V1SubStr(control, 1, V1InStr(control, "_type") - 1), "|"), pType := Trim(V1SubStr(control, V1InStr(control, "_type") + 5), "|")
		new_search := V1Array(V1StrReplace(pType, "_", "."), V1StrReplace(pTier, "_", "."))
		;######################################################
		Case V1InStr(check, "itemtext_"):
		new_search := V1Split(Trim(control, "|"), "|", " ")
		If (vars.system.click = 2)
			new_search := V1Array("", "", new_search.3)
		;######################################################
		Case (check = "uncollapse"):
		collapsed_tiers := V1Map(), collapsed_types := V1Map()
		;######################################################
		Case check:
		LLK_ToolTip("no action")
		Return
	}

	If new_search
	{
		parse := (new_search.1 ? "type: `"" new_search.1 "`"" : "")
		parse .= (new_search.2 ? (new_search.1 ? ", " : "") "tier: `"" new_search.2 "`"" : "")
		parse .= (new_search.3 ? (new_search.1 || new_search.2 ? ", " : "") "`"" new_search.3 "`"" : "")
		If (parse != vars.lootfilter.search[vars.lootfilter.search.0])
		{
			vars.lootfilter.search.RemoveAt(vars.lootfilter.search.0 + 1, 9999), vars.lootfilter.search.Push(parse), vars.lootfilter.search.0 += 1
			If new_search.1
				collapsed_types[new_search.1] := 0
			If new_search.2
				collapsed_tiers[new_search.1 "|" new_search.2] := 0
		}
		Else Return
	}

	If (fSize != settings.lootfilter.fSize)
	{
		LLK_FontDimensions((fSize := settings.lootfilter.fSize), &height, &width), settings.lootfilter.fWidth := width, settings.lootfilter.fHeight := height
		LLK_FontDimensions(fSize - 2, &height, &width), settings.lootfilter.fWidth2 := width, settings.lootfilter.fHeight2 := height
		LLK_FontDimensions(fSize - 4, &height, &width), settings.lootfilter.fWidth3 := width, settings.lootfilter.fHeight3 := height
		hItems := settings.lootfilter.fHeight2 * 1.3, hItems2 := settings.lootfilter.fHeight3 * 1.3
		LLK_PanelDimensions(V1Array(Lang_Trans("global_search"), Lang_Trans("lootfilter_basefilter")), fSize, &wLabels, &hLabels,,, 0)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_sync"), Lang_Trans("global_apply"), Lang_Trans("global_cancel")), fSize, &wSyncApply, &hSyncApply)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_expand")), fSize - 2, &wExpand, &hExpand)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_show"), Lang_Trans("global_hide")), fSize - 2, &wShowHide, &hShowHide)
		If !vars.poe_version
			LLK_PanelDimensions(V1Array(Lang_Trans("lootfilter_minquality"), Lang_Trans("lootfilter_minlevel")), fSize - 2, &wQualityLevel, &hQualityLevel)
		Else LLK_PanelDimensions(V1Array(Lang_Trans("lootfilter_minskilllevel"), Lang_Trans("lootfilter_minspiritlevel"), Lang_Trans("lootfilter_minsupportlevel")), fSize - 2, &wQualityLevel, &hQualityLevel)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_off")), fSize - 2, &wOff, &hOff)
		LLK_PanelDimensions(V1Array(Lang_Trans("global_update"), Lang_Trans("global_apply")), fSize - 2, &wApplyUpdate, &hApplyUpdate)
		LLK_PanelDimensions(V1Array(Lang_Trans("lootfilter_stack", 2)), fSize - 2, &wStacks, &hStacks)
		For key, hbm in vars.pics.lootfilter
			DeleteObject(hbm)
		vars.pics.lootfilter := V1Map()
	}

	toggle := !toggle, v_GUI := vars.lootfilter.GUI := "lootfilter_editor" toggle, margin := settings.lootfilter.fWidth//2, background_color := settings.lootfilter.color_background
	hwnd_editor := LLKGui.New(v_GUI, "-DPIScale +LastFound -Caption +AlwaysOnTop +ToolWindow +Border +E0x02000000 +E0x00080000 ", "LLK-UI: lootfilter editor")
	LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize " cWhite", vars.system.font)
	LLKGui.Margin(v_GUI, -1, -1)
	LLKGui.Color(v_GUI, (accent_color := settings.lootfilter.color_accent))

	hwnd_old := vars.hwnd.lootfilter.main, vars.hwnd.lootfilter := V1Map("main", hwnd_editor), hMax := 0
	LLKGui.Add(v_GUI, "Text", "Section x" margin " y" margin . (settings.lootfilter.active_filter ? " w" wLabels : "") " h" settings.lootfilter.fHeight " Right BackgroundTrans", Lang_Trans("lootfilter_basefilter"))

	If !vars.lootfilter.filters_list.Count()
		If (Lootfilter_Load("init") = 0)
		{
			LLK_Overlay(hwnd_old, "destroy"), vars.hwnd.lootfilter := ""
			LLKGui.Destroy(v_GUI)
			If Gui_MsgBox("duped filters",, V1Array(Lang_Trans("lootfilter_duplicatefiles"), Lang_Trans("lootfilter_duplicatefiles", 2), Lang_Trans("lootfilter_duplicatefiles", 3)),, V1Array("yes", "no"))
			{
				Run(vars.system.config_folder "\OnlineFilters")
				Run("https://www.pathofexile.com/my-account/item-filters")
			}
			Return
		}

	vars.ddl.filter_pick := V1Map("list", V1Array(), "fSize", settings.lootfilter.fSize - 2, "color", accent_color)
	For key, val in vars.lootfilter.filters_list
	{
		label := LLK_StringCase(key) " (" LLK_TimeSince(val.2, A_Now) ")"
		If (key = settings.lootfilter.active_filter)
			vars.ddl.filter_pick.current := label
		vars.ddl.filter_pick.list.Push(label)
	}
	wDDL := 40 * settings.lootfilter.fWidth, profile := settings.lootfilter.profile, wProfiles := V1Round(1.5 * settings.lootfilter.fWidth)
	show_apply := (vars.lootfilter.update_applied || vars.lootfilter.modifications_pending.Count() > 1)

	While !Mod(3 * wProfiles - 2, 2)
		wProfiles += 1
	LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)
	hwnd := LLKGui.Add(v_GUI, "Text", "ys x+" margin " w" wDDL " hp Border  " (show_apply ? "cGray" : "gLootfilter_Editor"), " " vars.ddl.filter_pick.current)
	vars.hwnd.lootfilter.filter_select := hwnd, vars.hwnd.help_tooltips["lootfilter_filter select"] := (vars.lootfilter.modifications_pending.Count() > 1 ? "" : hwnd)

	hwnd := LLKGui.Add(v_GUI, "Pic", "ys x+-1 hp-2 w-1 Border gLootfilter_Editor ", "HBitmap:*" vars.pics.global.reload)
	vars.hwnd.lootfilter.list_reload := vars.hwnd.help_tooltips["lootfilter_list reload"] := hwnd

	If settings.lootfilter.active_filter
		Loop 3
		{
			hwnd := LLKGui.Add(v_GUI, "Text", "ys x+" (A_Index = 1 ? margin : -1) " w" wProfiles " hp Center Border 0x200 " (show_apply ? " cGray" : " gLootfilter_Editor" (A_Index = profile ? " cLime" : "")), A_Index)
			vars.hwnd.lootfilter["profile_" A_Index] := vars.hwnd.help_tooltips["lootfilter_profiles" handle_profiles] := hwnd, handle_profiles .= "|"
		}
	LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize)

	If Blank(active_filter := settings.lootfilter.active_filter)
	{
		Goto Label_Show
	}
	search := vars.lootfilter.search
	hwnd1 := LLKGui.Add(v_GUI, "Text", "ys x+" margin " hp Border Center gLootfilter_Editor BackgroundTrans  cWhite w" wSyncApply . (show_apply ? "" : " Hidden"), Lang_Trans("global_apply"))
	hwnd2 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp  Border BackgroundBlack c" accent_color . (show_apply ? "" : " Hidden"), 100)
	vars.hwnd.lootfilter.filter_apply := hwnd1, vars.hwnd.lootfilter.filter_apply_bar := vars.hwnd.help_tooltips["lootfilter_filter apply " (vars.lootfilter.update_applied ? "update" : "modifications")] := hwnd2

	hwnd3 := LLKGui.Add(v_GUI, "Text", "xp yp wp hp Border gLootfilter_Editor Center  w" wSyncApply . (show_apply ? " Hidden" : ""), Lang_Trans("global_sync"))
	vars.hwnd.lootfilter.update_check := vars.hwnd.help_tooltips["lootfilter_update check"] := hwnd3

	cPos := LLK_ControlGetPos(hwnd3), wMax := cPos.xMax, diffs := V1Array(), wModbox := (wMax - margin - 1) // modbox_div, tier_view := item_view := 0
	If !(item_view := (V1RegExMatch(search[vars.lootfilter.search.0], "i)type:.`".*`",.tier:.`".*`",.*`"$") ? 1 : 0))
		tier_view := (V1RegExMatch(search[vars.lootfilter.search.0], "i)type:.`".*`",.tier:.`".*`"$") ? 1 : 0)

	offset := wMax - margin - 1 - (wModbox * modbox_div - (modbox_div - 1)), modboxes := modbox_div, any_view := item_view + tier_view
	While (offset >= wModbox - 1)
		offset -= (wModbox - 1), modboxes += 1

	LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " hp Right BackgroundTrans w" wLabels, Lang_Trans("global_search"))
	LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 4)
	clip_mode := IsObject(search[vars.lootfilter.search.0]), history := (vars.lootfilter.search.Count() - 1 > 1)
	LLKGui.Add(v_GUI, "Text", "ys x+" margin " hp w" wDDL " Border BackgroundTrans")
	hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp w" wDDL " Border cBlack  hp" (clip_mode ? " Disabled" : ""), (clip_mode ? Lang_Trans("lootfilter_ingameitem") : search[Max(1, vars.lootfilter.search.0)]))
	vars.hwnd.lootfilter.search_edit := vars.hwnd.help_tooltips["lootfilter_search field"] := hwnd
	LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize)
	hwnd1 := LLKGui.Add(v_GUI, "Pic", "ys x+-1 hp-2 w-1 Border gLootfilter_Editor ", "HBitmap:*" vars.pics.global.home)
	hwnd2 := LLKGui.Add(v_GUI, "Button", "xp yp wp hp  gLootfilter_Editor Hidden Default" (clip_mode ? " Disabled" : ""), "a")
	vars.hwnd.lootfilter.search_reset := vars.hwnd.help_tooltips["lootfilter_home button"] := hwnd1
	vars.hwnd.lootfilter.search_ok := hwnd2

	hwnd := LLKGui.Add(v_GUI, "Text", "ys x+" margin " w" Ceil((3 * wProfiles - 2)/2) " hp 0x200 Border Center " (history ? " gLootfilter_Editor" : "") . (search.0 < 2 || !history ? " cGray" : ""), "<")
	vars.hwnd.lootfilter.searchhistory_minus := vars.hwnd.help_tooltips["lootfilter_search history"] := hwnd
	hwnd1 := LLKGui.Add(v_GUI, "Text", "ys x+-1 w" Ceil((3 * wProfiles - 2)/2) " hp 0x200 Border Center " (history ? " gLootfilter_Editor" : "") . (search.0 = search.Count() - 1 || !history ? " cGray" : ""), ">")
	vars.hwnd.lootfilter.searchhistory_plus := vars.hwnd.help_tooltips["lootfilter_search history|"] := hwnd1

	If (vars.lootfilter.modifications_pending.Count() > 1)
	{
		hwnd := LLKGui.Add(v_GUI, "Text", "ys x+" margin " w" wSyncApply " hp Border Center gLootfilter_Editor ", Lang_Trans("global_cancel"))
		vars.hwnd.lootfilter.cancel := vars.hwnd.help_tooltips["lootfilter_cancel"] := hwnd
	}

	If (modifications := vars.lootfilter.modifications["profile" profile].Count() - 1 + vars.lootfilter.modifications_pending.Count() - 1)
	{
		LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - (vars.lootfilter.collapse_history ? 4 : 2))
		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " Center Border gLootfilter_Editor  w" wMax - margin - 1, Lang_Trans("lootfilter_modhistory"))
		vars.hwnd.lootfilter.collapse_history := vars.hwnd.help_tooltips["lootfilter_modhistory"] := hwnd, count := 0

		If !vars.lootfilter.collapse_history
		{
			dummy_array := vars.lootfilter.modifications["profile" profile].Clone(), dummy_array0 := V1Array()
			For index, val in vars.lootfilter.modifications_pending
				If (index < 0)
					dummy_array[index] := val.Clone()

			For outer in V1Array(1, 2)
				For index, v_object in (outer = 1 ? dummy_array : vars.lootfilter.modifications_pending)
					If (outer = 1 || index > 0) && (IsObject(v_object) || !index)
						Loop 2
						{
							background := (outer = 2 && v_object.warning ? "FF0000" : (V1RegExMatch(v_object.action, "i)global\s|economy") ? "Aqua" : "Black"))
							If (index < 0) && IsObject(vars.lootfilter.modifications_pending[index])
								color := (vars.lootfilter.modifications_pending[index].warning ? "FF8000" : "EEEE00")
							Else color := (outer = 1 && v_object.warning ? "FF8000" : (outer = 1 ? (!index ? "White" : "Green") : "EEEE00"))
							style := (A_Index = 2 ? "Section xs y+-1" : (!count ? "Section xs y+" margin " x" margin + (modifications + 1 > modboxes ? Floor(offset/2) : 0) : "ys x+-1")), count += 1
							hwnd := LLKGui.Add(v_GUI, "Text", style " Border BackgroundTrans" (index < 0 ? "" : " gLootfilter_Editor") "  w" wModbox " h" wModbox)
							hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border Background" background " Range0-500 Vertical  c" color, 500)
							If (LLK_ControlGetPos(hwnd1).xMax <= wMax)
							{
								index := (outer = 2 ? "pending" : "") . index
								vars.hwnd.lootfilter["modification_" index] := hwnd, vars.hwnd.lootfilter["modification_" index "_bar"] := vars.hwnd.help_tooltips["lootfilter_dummy" index] := hwnd1
								Break
							}
							Else
								For index, val in V1Array("", 1)
									LLKGui.Control("+Hidden", (val = 1 ? hwnd1 : hwnd))
						}
		}
		LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize)
	}

	tiers := V1Map(), result_count := 0
	If !search[vars.lootfilter.search.0]
	{
		LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " Center BackgroundTrans Border  w" wMax - margin - 1, Lang_Trans("lootfilter_globalsetting", 2))
		LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
		wSettings := (wMax - 3*margin)//3, league := settings.general.league.1 " " settings.general.league[(vars.poe_version ? 3 : 4)]
		;######################################################
		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " Border Center  gLootfilter_Editor w" wSettings * 2 + margin, Lang_Trans("lootfilter_economy", 2) " " league)
		vars.hwnd.lootfilter["browsesetting_economy"] := vars.hwnd.help_tooltips["lootfilter_global setting economy"] := hwnd
		labels := V1Array(Lang_Trans("lootfilter_currency"), Lang_Trans("lootfilter_divcards"), Lang_Trans("lootfilter_essences"), Lang_Trans("lootfilter_socketables"), Lang_Trans("lootfilter_scarabs"))
		For index, val in V1Array(V1Array("currency", "currency"), V1Array("divcards", "divination"), V1Array("essences", "currency > essence"), V1Array("socketables", "sockets > general"), V1Array("scarabs", "fragments > scarabs"))
		{
			If vars.poe_version && V1InStr("25", index) || !vars.poe_version && (index = 4)
				Continue

			If IsObject(vars.lootfilter.modifications_pending[-101 - (index - 1)])
				oCurrent := vars.lootfilter.modifications_pending[-101 - (index - 1)]
			Else oCurrent := vars.lootfilter.modifications["profile" profile][-101 - (index - 1)]

			available := vars.lootfilter.active_filter.structure.HasKey(val.2), disabled := (Blank(oCurrent.action) || oCurrent.modifications.toggle || !available)
			wLabel := wSettings * 2 + margin - settings.lootfilter.fWidth2 * 4 - wApplyUpdate + 2 - (!disabled ? wStacks - 1 : 0)
			style := (!available ? " cFF8000 BackgroundTrans" : (oCurrent.action && !oCurrent.modifications.toggle ? " cLime gLootfilter_Editor" : " BackgroundTrans" (oCurrent.modifications.toggle ? " cEEEE00" : "")))
			hwnd := LLKGui.Add(v_GUI, "Text", "xs y+-1 Border  w" wLabel . style, " " labels[index])
			vars.hwnd.lootfilter["economy_exui_economy > " val.1] := hwnd
			If disabled
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
			Else vars.hwnd.help_tooltips["lootfilter_section browse" handle_tooltip] := hwnd

			If !disabled
			{
				hwnd := LLKGui.Add(v_GUI, "Text", "ys yp x+-1 Border Center  gLootfilter_Customize w" wStacks . (oCurrent.stacks ? " cLime" : ""), Lang_Trans("lootfilter_stack", 2))
				vars.hwnd.lootfilter["globalsetting_economy" index "|" val.1 "|stacks"] := vars.hwnd.help_tooltips["lootfilter_economy stacks" handle_stacks] := hwnd, handle_stacks .= "|"
			}

			LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 4)
			LLKGui.Add(v_GUI, "Text", "ys yp x+-1 hp Border BackgroundTrans w" settings.lootfilter.fWidth2 * 4)
			hwnd := LLKGui.Add(v_GUI, "Edit", "xp yp hp Border  cBlack Center Limit5 w" settings.lootfilter.fWidth2 * 4, (oCurrent.modifications.Count() ? V1Split(oCurrent.action, "|").2 : ""))
			vars.hwnd.lootfilter["cutoff_" val.1] := vars.hwnd.help_tooltips["lootfilter_economy cut-offs" handle_tooltip] := hwnd
			LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)
			hwnd := LLKGui.Add(v_GUI, "Text", "ys x+-1 yp Center Border gLootfilter_Customize  w" wApplyUpdate, Lang_Trans("global_" ((oCurrent.modifications.Count() && !oCurrent.modifications.toggle ? "update" : "apply"))))
			vars.hwnd.lootfilter["globalsetting_economy" index "|" val.1] := hwnd, handle_tooltip .= "|"
		}
		cPos := LLK_ControlGetPos(hwnd), hMax := Max(hMax, cPos.yMax)
		;######################################################
		hwnd := LLKGui.Add(v_GUI, "Text", "Section ys x" wMax - wSettings - 1 " Border Center  gLootfilter_Editor w" wSettings . (collapsed ? " BackgroundTrans" : ""), Lang_Trans("lootfilter_presentation"))
		vars.hwnd.lootfilter["browsesetting_visuals"] := vars.hwnd.help_tooltips["lootfilter_global setting visuals"] := hwnd

		If IsObject(vars.lootfilter.modifications_pending[-1])
			visuals := vars.lootfilter.modifications_pending[-1]
		Else visuals := vars.lootfilter.modifications["profile" profile][-1]

		For index, val in V1Array("size", "opacity", "volume")
		{
			value := (visuals.modifications[val] ? visuals.modifications[val] : 0), label := V1StrReplace(Lang_Trans("global_" val), Lang_Trans("global_colon"))
			LLKGui.Add(v_GUI, "Text", "xs y+-1 Border BackgroundTrans w" wSettings - 3 * settings.lootfilter.fHeight2 - wOff + 4 . (visuals.modifications[val] ? " cLime" : ""), " " label)
			LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
			hwnd := LLKGui.Add(v_GUI, "Text", "ys yp hp x+-1 w" wOff " Border Center gLootfilter_Customize " (!visuals.modifications[val] ? " cLime" : ""), Lang_Trans("global_off"))
			vars.hwnd.lootfilter["globalsetting_visual|" val "|off"] := vars.hwnd.help_tooltips["lootfilter_global setting visuals toggles" handle_visuals] := hwnd, handle_visuals .= "|"
			For key, scale in V1Map("i", "minimum", "ii", "medium", "iii", "maximum")
			{
				hwnd := LLKGui.Add(v_GUI, "Text", "yp hp x+-1 w" settings.lootfilter.fHeight2 " Border Center  gLootfilter_Customize" (value = settings.lootfilter[val "_" scale] ? " cLime" : ""), key)
				vars.hwnd.lootfilter["globalsetting_visual|" val "|" scale] := vars.hwnd.help_tooltips["lootfilter_global setting visuals toggles" handle_visuals] := hwnd, handle_visuals .= "|"
			}
		}
		cPos := LLK_ControlGetPos(hwnd), hMax := Max(hMax, cPos.yMax), style := "Section xs x" margin " y" hMax + margin - 1
		;######################################################
		If !vars.poe_version
		{
			available := vars.lootfilter.active_filter.structure.HasKey("maps")
			hwnd := LLKGui.Add(v_GUI, "Text", style " Border Center  w" wSettings . (available ? " gLootfilter_Editor" : " cFF8000"), Lang_Trans("lootfilter_maps"))
			vars.hwnd.lootfilter["browsesetting_maps"] := vars.hwnd.help_tooltips["lootfilter_global setting " (!available ? "unavailable" : "maps")] := hwnd

			If IsObject(vars.lootfilter.modifications_pending[-21])
				maps := vars.lootfilter.modifications_pending[-21]
			Else maps := vars.lootfilter.modifications["profile" profile][-21]

			value := (maps.modifications.tier ? maps.modifications.tier : 0)
			LLKGui.Add(v_GUI, "Text", "xs y+-1 Border BackgroundTrans w" wSettings - 3*settings.lootfilter.fWidth2 + 1 . (maps.modifications.tier ? " cLime" : ""), " " Lang_Trans("lootfilter_mintier"))
			LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)

			hwnd := LLKGui.Add(v_GUI, "Text", "yp x+-1 w" 3*settings.lootfilter.fWidth2 " Center Border gLootfilter_Customize ", value)
			vars.hwnd.lootfilter["globalsetting_map|tier"] := vars.hwnd.help_tooltips["lootfilter_global setting maps toggles"] := hwnd
			style := "Section ys x" wSettings + 2*margin
		}
		;######################################################
		available := vars.lootfilter.active_filter.structure.HasKey(!vars.poe_version ? "gems > generic" : "gems > uncut")
		hwnd := LLKGui.Add(v_GUI, "Text", style " Border Center  w" wSettings . (available ? " gLootfilter_Editor" : " cFF8000"), Lang_Trans("lootfilter_gems", vars.poe_version))
		vars.hwnd.lootfilter["browsesetting_" (!vars.poe_version ? "gems > generic" : "gems > uncut")] := vars.hwnd.help_tooltips["lootfilter_global setting " (!available ? "unavailable||" : "gems")] := hwnd

		If IsObject(vars.lootfilter.modifications_pending[-11])
			gems := vars.lootfilter.modifications_pending[-11]
		Else gems := vars.lootfilter.modifications["profile" profile][-11]

		For index, val in (!vars.poe_version ? V1Array("quality", "level") : V1Array("skilllevel", "spiritlevel", "supportlevel"))
		{
			value := (gems.modifications[val] ? gems.modifications[val] : 0)
			LLKGui.Add(v_GUI, "Text", "xs y+-1 Border BackgroundTrans w" wSettings - 3*settings.lootfilter.fWidth2 + 1 . (gems.modifications[val] ? " cLime" : ""), " " Lang_Trans("lootfilter_min" val))
			LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)

			hwnd := LLKGui.Add(v_GUI, "Text", "yp x+-1 w" 3*settings.lootfilter.fWidth2 " Center Border gLootfilter_Customize ", value)
			vars.hwnd.lootfilter["globalsetting_gem|" val] := vars.hwnd.help_tooltips["lootfilter_global setting gems toggles" (index = 2 ? "|" : (index = 3 ? "||" : ""))] := hwnd
			cPos := LLK_ControlGetPos(hwnd), hMax := Max(hMax, cPos.yMax)
		}
		;######################################################
		If !vars.poe_version
		{
			available := vars.lootfilter.active_filter.structure.HasKey("gear > memorystrand")
			hwnd := LLKGui.Add(v_GUI, "Text", "Section ys x" wMax - wSettings - 1 " Border Center  gLootfilter_Editor w" wSettings . (available ? " gLootfilter_Editor" : " cFF8000"), Lang_Trans("global_memorystrands"))
			vars.hwnd.lootfilter["browsesetting_gear > memorystrand"] := vars.hwnd.help_tooltips["lootfilter_global setting " (!available ? "unavailable|" : "strands")] := hwnd

			If IsObject(vars.lootfilter.modifications_pending[-31])
				strands := vars.lootfilter.modifications_pending[-31]
			Else strands := vars.lootfilter.modifications["profile" profile][-31]

			For index, val in V1Array("strands high", "strands")
			{
				value := (strands.modifications[val] ? strands.modifications[val] : 0), label := Lang_Trans("global_" (index = 1 ? "high" : "minimum"))
				LLKGui.Add(v_GUI, "Text", "xs y+-1 Border BackgroundTrans w" wSettings - 3*settings.lootfilter.fWidth2 + 1 . (strands.modifications[val] ? " cLime" : ""), " " label)
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)

				hwnd := LLKGui.Add(v_GUI, "Text", "yp x+-1 w" 3*settings.lootfilter.fWidth2 " Center Border gLootfilter_Customize ", value)
				vars.hwnd.lootfilter["globalsetting_strand|" val] := vars.hwnd.help_tooltips["lootfilter_global setting strands toggles" (index = 2 ? "|" : "")] := hwnd
			}
			cPos := LLK_ControlGetPos(hwnd), hMax := Max(hMax, cPos.yMax), style := "Section xs y+" margin " x" margin
		}
		Else style := "Section ys x+" margin " x" wSettings + 2*margin

		available := vars.lootfilter.active_filter.structure.HasKey(vars.poe_version ? "endgame > salvagable" : "endgameflasks")
		hwnd := LLKGui.Add(v_GUI, "Text", style " Border Center  gLootfilter_Editor w" wSettings . (available ? " gLootfilter_Editor" : " cFF8000"), Lang_Trans("lootfilter_qualflasks"))
		vars.hwnd.lootfilter["browsesetting_" (vars.poe_version ? "endgame > salvagable;quality.*flask" : "endgameflasks;(any20qualflask|qualityhigh|qualitylow)")] := vars.hwnd.help_tooltips["lootfilter_global setting " (!available ? "unavailable|" : "flasks")] := hwnd

		If IsObject(vars.lootfilter.modifications_pending[-41])
			flasks := vars.lootfilter.modifications_pending[-41]
		Else flasks := vars.lootfilter.modifications["profile" profile][-41]

		LLKGui.Add(v_GUI, "Text", "xs y+-1 w" wSettings - 3*settings.lootfilter.fWidth2 + 1 " Border BackgroundTrans" (flasks.modifications.quality ? " cLime" : ""), " " Lang_Trans("lootfilter_minquality"))
		LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)

		value := (flasks.modifications.quality ? flasks.modifications.quality : 0)
		hwnd := LLKGui.Add(v_GUI, "Text", "yp x+-1 w" 3*settings.lootfilter.fWidth2 " Center Border gLootfilter_Customize ", value)
		vars.hwnd.lootfilter["globalsetting_flask|quality"] := vars.hwnd.help_tooltips["lootfilter_global setting flasks toggles"] := hwnd
		cPos := LLK_ControlGetPos(hwnd), hMax := Max(hMax, cPos.yMax), style := "Section ys x+" margin " x" wMax - wSettings - 1

		If vars.poe_version
		{
			available := vars.lootfilter.active_filter.structure.HasKey(vars.poe_version ? "endgame > salvagable" : "PLACEHOLDER"), handle := ""
			hwnd := LLKGui.Add(v_GUI, "Text", style " Border Center  gLootfilter_Editor w" wSettings . (available ? " gLootfilter_Editor" : " cFF8000"), Lang_Trans("lootfilter_socketgear"))
			vars.hwnd.lootfilter["browsesetting_" (vars.poe_version ? ";sockets(small|others).*" : "PLACEHOLDER")] := vars.hwnd.help_tooltips["lootfilter_global setting " (!available ? "unavailable|" : "sockets" vars.poe_version)] := hwnd

			If IsObject(vars.lootfilter.modifications_pending[-51])
				sockets := vars.lootfilter.modifications_pending[-51]
			Else sockets := vars.lootfilter.modifications["profile" profile][-51]

			For index, val in V1Array("off", "none", "small", "all")
			{
				color := (val = "off" && (sockets.modifications.toggle || !sockets.Count()) || val = sockets.modifications.sockets ? " cLime" : "")
				hwnd := LLKGui.Add(v_GUI, "Text", (index = 1 ? "xs y+" : "ys yp x+") "-1 Border Center  gLootfilter_Customize" color . (index = 4 ? " w" wMax + 1 - LLK_ControlGetPos(hwnd).xMax : ""), " " Lang_Trans("global_" val) " ")
				vars.hwnd.lootfilter["globalsetting_socket|sockets|" val] := vars.hwnd.help_tooltips["lootfilter_global setting sockets toggles" handle] := hwnd, handle .= "|"
			}
		}
		Goto Label_Show
	}
	Else
		For outerouter in V1Array(1, 2)
		{
			For iChunk, vChunk in vars.lootfilter.active_filter.final
			{
				style := yFirst := ""
				If !IsObject(vChunk)
					Continue
				Else
					If LLK_HasVal(vChunk.lines, "Continue", 1, 1,, 1) || (V1SubStr(vChunk.lines.1, 1, 1) = "#")
						Continue
					Else style := Lootfilter_Match(vChunk), v_type := vChunk.type, tier := vChunk.tier

				If !style.matches.Count() || V1RegExMatch(vChunk.tier, "i)^rest") && !LLK_HasKey(vChunk.lines, "basetype ==", 1,,, 1)
					Continue
				vars.lootfilter.last_style := style.Clone(), last_style := vars.lootfilter.last_style
				vars.lootfilter.last_type := v_type, vars.lootfilter.last_tier := tier

				If (outerouter = 1)
				{
					result_count += 1
					If clip_mode && !style.multimatches
					{
						If (result_count = 1)
							tier_view := any_view := 1
						Break
					}
					If (result_count > 1)
						tier_view := 0, any_view := tier_view + item_view
					Continue
				}

				If (v_type != prev_type)
				{
					LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - (collapsed_types[v_type] ? 4 : 2))
					If !prev_type && !any_view
					{
						hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Border Center BackgroundTrans gLootfilter_Editor  Hidden", " " Lang_Trans("global_expand") " ")
						hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundSilver  Hidden c" accent_color, 100)
						vars.hwnd.lootfilter.uncollapse := hwnd, vars.hwnd.lootfilter.uncollapse_bar := vars.hwnd.help_tooltips["lootfilter_expand"] := hwnd1
						hwnd_typeheader := LLKGui.Add(v_GUI, "Text", "Section xp yp Center Border gLootfilter_Editor  w" wMax - margin - 1, v_type)
					}
					Else hwnd_typeheader := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Center Border gLootfilter_Editor  w" wMax - margin - 1, v_type)
					LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize)
					searchtype_handle := ""
					While vars.hwnd.lootfilter["searchtype_" v_type . searchtype_handle]
						searchtype_handle .= "|"
					vars.hwnd.lootfilter["searchtype_" v_type . searchtype_handle] := hwnd_typeheader
					vars.hwnd.lootfilter["typeheader" typeheader_handle] := vars.hwnd.help_tooltips["lootfilter_types" typeheader_handle] := hwnd_typeheader, typeheader_handle .= "|"
				}
				If collapsed_types[v_type]
				{
					prev_type := v_type
					LLKGui.Control("-Hidden", vars.hwnd.lootfilter.uncollapse)
					LLKGui.Control("-Hidden", vars.hwnd.lootfilter.uncollapse_bar)
					If clip_mode && style.matches.Count()
						Break
					Continue
				}

				If style.matches.Count()
				{
					LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 4)
					hwnd_tierbrace := LLKGui.Add(v_GUI, "Text", "Section xs x" margin " y+" margin+1 " w2 h10 " (collapsed_tiers[v_type "|" tier] && !tier_view ? " Hidden" : ""))
					label_tier := (V1RegExMatch(vChunk.tier, "i)^.$") ? vChunk.tier "-" Lang_Trans("global_tier") : vChunk.tier), trans := (collapsed_tiers[v_type "|" tier] ? " BackgroundTrans" : "")

					If !vars.pics.lootfilter.collapse
						vars.pics.lootfilter.collapse := LLK_ImageCache("img\GUI\toggle_collapse_simple.png",, settings.lootfilter.fHeight3 - 2) , vars.pics.lootfilter.expand := LLK_ImageCache("img\GUI\toggle_expand_simple.png",, settings.lootfilter.fHeight3 - 2)
					hwnd_tier_collapse := LLKGui.Add(v_GUI, "Pic", "Section xp yp-1 Border  gLootfilter_Editor" trans, "HBitmap:*" vars.pics.lootfilter[collapsed_tiers[v_type "|" tier] ? "expand" : "collapse"])
					If collapsed_tiers[v_type "|" tier]
					{
						hwnd_bar := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundSilver  c" accent_color, 100)
						vars.hwnd.help_tooltips["lootfilter_tiers collapse" handle_tiers] := hwnd_bar
					}
					Else
					{
						vars.hwnd.help_tooltips["lootfilter_tiers collapse" handle_tiers] := hwnd_tier_collapse
						If !item_view
						{
							show := V1RegExMatch(vChunk.lines.1, "i)^.{0,2}show")
							hwnd_showhide := LLKGui.Add(v_GUI, "Text", "ys x+-1 Border  gLootfilter_Customize c" (show ? "Lime" : "Gray"), " " Lang_Trans("global_show") " ")
							vars.hwnd.lootfilter["toggle_" (show ? "Hide" : "Show") "|" v_type "|" tier] := vars.hwnd.help_tooltips["lootfilter_rule hideshow" handle_showhide] := hwnd_showhide, handle_showhide .= "|"

							hwnd_tier := LLKGui.Add(v_GUI, "Text", "ys x+-1 Border  gLootfilter_Editor", " " Lang_Trans("global_edit") " ")
							vars.hwnd.lootfilter["searchtier_" tier "_type" v_type] := vars.hwnd.help_tooltips["lootfilter_edit" handle_tiers] := hwnd_tier
						}
					}

					hwnd_tier := LLKGui.Add(v_GUI, "Text", "ys x+" margin " Border BackgroundTrans 0x200 ", " " label_tier " ")
					hwnd_bar := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border Background" accent_color " c" background_color " ", 100)
					last_chunk := vars.lootfilter.last_chunk := iChunk, vars.hwnd.lootfilter["collapsetier_" tier "_type" v_type] := hwnd_tier_collapse
					vars.hwnd.help_tooltips["lootfilter_tiers" handle_tiers] := hwnd_bar, handle_tiers .= "|"

					If collapsed_tiers[v_type "|" tier]
					{
						prev_type := v_type
						LLKGui.Control("-Hidden", vars.hwnd.lootfilter.uncollapse)
						LLKGui.Control("-Hidden", vars.hwnd.lootfilter.uncollapse_bar)
						If clip_mode && !style.multimatches && !tier_view
							Break 2
						If !(tier_view && !LLK_HasKey(vars.hwnd.lootfilter, "itemtext_", 1))
							Continue
					}
					If !item_view
					{
						tags := V1Array(), campaign := 0
						For iLine, oLine in vChunk.lines
							For kLine, vLine in oLine
								If V1InStr(kLine, "memorystrands")
									tags.Push(" " Lang_Trans("global_memorystrands", 2) " >= " vLine " ")
								Else If V1RegExMatch(Trim(kLine, " `t") " " vLine, "i)arealevel\s(1|<=.([1-9]|[1-5]\d|6[0-" (vars.poe_version ? "4" : "7") "])|>= 2)$")
									campaign := 1
								Else If V1RegExMatch(kLine, "i)arealevel|gemlevel|quality|transfiguredgem|itemlevel|UnidentifiedItemTier")
									tags.Push(" " LLK_StringCase(Trim(LLK_StringReplace(kLine, V1Array(V1Array("gemlevel", "level"), V1Array("arealevel", "area"), V1Array("itemlevel", "ilvl"), V1Array("UnidentifiedItemTier", "tier"))), " `t") . (vLine != "true" ? " " vLine : "")) " ")
						If campaign
						{
							Loop tags.Count()
								If campaign && V1InStr(tags[tags.Count() - (A_Index - 1)], "arealevel")
									tags.RemoveAt(tags.Count() - (A_Index - 1))
							tags.Push(" " Lang_Trans("global_campaign") " ")
						}

						If (result_count != 1)
							For index, val in tags
							{
								LLKGui.Add(v_GUI, "Text", "ys x+" margin " Border BackgroundTrans", val)
								LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundEEEE00 c" background_color, 100)
							}
					}

					If vChunk.global
					{
						LLKGui.Add(v_GUI, "Text", "ys x+" margin " Border BackgroundTrans", " " Lang_Trans("global_global") " ")
						LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundAqua c" background_color, 100)
					}
					LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)
				}

				If V1RegExMatch(vChunk.lines.1, "i)^.{0,2}hide")
					LLKGui.Font(v_GUI, "strike")

				If style.basetype
				{
					style.basetype := LLK_StrSplit(style.basetype, "object", 0)
					For item in style.matches
						style.basetype.Delete(V1StrReplace(item, "`""))
				}

				For outer_tier, tag in (!style.meta_search && !item_view && style.basetype.Count() ? V1Array("", 2) : V1Array(""))
				{
					If (A_Index = 2)
					{
						LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 4)
						LLKGui.Add(v_GUI, "Text", "xs y+" margin " x" margin + 2 " h2 w" 10*margin)
					}

					For item in (outer_tier = 1 ? style.matches : style.basetype)
					{
						outer := A_Index, vars.lootfilter.last_item := V1StrReplace(item, "`"")
						Loop 2
						{
							label := (style.stacksize ? style.stacksize "x " : "") . Trim(LLK_StringReplace(item, V1Array(V1Array(" support", " Supp."), V1Array("awakened ", "Awake. "), V1Array(" essence of the ", " | "), V1Array(" essence of ", " | "), V1Array(" scarab of the ", " | "), V1Array(" scarab of ", " | "))), " `"") . (style.maptier && !clip_mode ? " (Tier " style.maptier ")" : "")
							label := V1StrReplace(label, " support", " Supp")
							hwnd1 := LLKGui.Add(v_GUI, "Text", (outer = 1 ? "y+" margin " " (outer_tier = 2 ? "Section xs" : "Section xs x" 2*margin + 2) : (A_Index = 2 ? "Section xs y+" : "ys x+") margin) " BackgroundTrans gLootfilter_Editor  0x200 h" (tag = 2 ? hItems2 : hItems) " c" style.settextcolor, " " label " ")
							hwnd2 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp  Background" style.setbordercolor " c" style.setbackgroundcolor, 100)
							cPos := LLK_ControlGetPos(hwnd1), yFirst := (outer + A_Index = 2 ? cPos.y - margin - 1 : yFirst)
							If (cPos.xMax <= wMax)
								Break
							Else
								Loop 2
								{
									LLKGui.Control("+Hidden", (A_Index = 1 ? hwnd1 : hwnd2))
									If v_break && (A_Index = 2)
										Break 3
								}
						}
						If (cPos.yMax >= vars.monitor.h * 0.89)
							v_break := 1
						vars.hwnd.lootfilter["itemtext_" v_type "|" tier "|" Trim(item, " `"") . handle_items] := hwnd1, handle_items .= "|"
						If collapsed_tiers[v_type "|" tier]
							Break 2
					}
				}
				LLKGui.Font(v_GUI, "norm s" settings.lootfilter.fSize - 2)
				prev_type := v_type

				hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " w" 10*margin " h2 ")
				cPos := LLK_ControlGetPos(hwnd), hwnd_tierbraceclose := hwnd
				If style.matches.Count() || tier_view
					LLKGui.Control("movedraw", hwnd_tierbrace, "h" cPos.y - LLK_ControlGetPos(hwnd_tier).y - 1)

				If v_break || clip_mode && !style.multimatches
					Break
			}
		}

	If v_break
	{
		LLKGui.Font(v_GUI, "bold s" settings.lootfilter.fSize - 4)
		hwnd := LLKGui.Add(v_GUI, "Text", "Section y+" margin " xs x" margin " Border cRed Center BackgroundTrans  w" wMax - margin - 1, Lang_Trans("lootfilter_matches"))
		LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundRed cWhite", 100)
		LLKGui.Font(v_GUI, "norm s" settings.lootfilter.fSize)
	}

	If !result_count
		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " BackgroundTrans Center  w" wMax - margin - 1, Lang_Trans("global_match"))
	Else If !v_break && typeheader_handle && (tier_view || item_view && !V1InStr(vars.lootfilter.last_type, "exui_economy") && LLK_HasKey(vars.lootfilter.last_style, "basetype", 1) && (V1InStr(vars.lootfilter.last_style.basetype, "`"",,, 3) || vars.lootfilter.last_tier = "exui_hide") || !any_view && result_count = 1)
	{
		LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)
		hwnd := LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Border BackgroundTrans Center  w" wMax - margin - 1, Lang_Trans("lootfilter_selections", (tier_view || !any_view && result_count = 1 ? 1 : 3)))
		hwnd_selectionheader_bar := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundGray c" background_color " ", 100)
		hwnd_selectionheader := hwnd

		If tier_view || !any_view && (result_count = 1)
		{
			show := V1RegExMatch(vars.lootfilter.active_filter.final[last_chunk].lines.1, "i)^.{0,2}show")
			LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " hp Border BackgroundTrans", " " V1StrReplace(Lang_Trans("global_color", 2), Lang_Trans("global_colon")) " ")
			LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
			For index, val in V1Array("Text", "Border", "Background")
			{
				hwnd := LLKGui.Add(v_GUI, "Text", "ys hp x+-1 Border BackgroundTrans  gLootfilter_Customize w" Floor(settings.lootfilter.fHeight2 * 0.65))
				hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" last_style["set" val "color"], 100)
				vars.hwnd.lootfilter["customize_" val] := hwnd, vars.hwnd.lootfilter["customize_" val "_bar"] := vars.hwnd.help_tooltips["lootfilter_color " val] := hwnd1
			}

			For iLine, vLine in vars.lootfilter.active_filter.final[last_chunk].lines
				For key, val in vLine
					If V1InStr(key, "backgroundcolor")
						opacity := V1Split(val, " ")
					Else If V1InStr(key, "fontsize")
						size := val
			opacity := (Blank(opacity.4) ? 255 : opacity.4), size := (!size ? 32 : size), handle := ""

			For index, v_type in V1Array("size", "opacity")
			{
				LLKGui.Add(v_GUI, "Text", "ys x+" margin " hp Border BackgroundTrans", " " V1StrReplace(Lang_Trans("global_" v_type), Lang_Trans("global_colon")) " ")
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
				For key, val in V1Map("i", "minimum", "ii", "medium", "iii", "maximum")
				{
					hwnd := LLKGui.Add(v_GUI, "Text", "ys hp x+-1 Border Center  gLootfilter_Customize w" settings.lootfilter.fHeight2 . ((v_type = "size" ? size : opacity) = settings.lootfilter[v_type "_" val] ? " cLime" : ""), key)
					vars.hwnd.lootfilter["customize_" v_type "|" val] := vars.hwnd.help_tooltips["lootfilter_" v_type . handle] := hwnd, handle .= "|"
				}
			}

			If show
			{
				For iLine, oLine in vars.lootfilter.active_filter.final[last_chunk].lines
					For kLine, vLine in oLine
						If V1InStr(kLine, "playeffect")
							beam := V1Split(vLine, " ")
						Else If V1InStr(kLine, "playalertsound")
							parse := V1Split(vLine, " "), sound := parse.1, volume := parse.2
						Else If V1InStr(kLine, "minimapicon")
							parse := V1Split(vLine, " "), map_size := parse.1, map_color := LLK_HasVal(vars.lootfilter.beamcolors, parse.2), map_icon := parse.3

				For index, v_object in vars.lootfilter.modifications_pending
					If (v_object.action = "presentation" && v_object.type = vars.lootfilter.last_type && v_object.tier = vars.lootfilter.last_tier)
						For key, val in v_object.modifications
							If V1InStr(key, "playeffect")
								beam := val.Clone()
							Else If V1InStr(key, "playalertsound")
								sound := (IsNumber(val.1) ? val.1 : sound), volume := (IsNumber(val.2) ? val.2 : volume)
							Else If V1InStr(key, "minimapicon")
								map_size := (IsNumber(val.1) ? val.1 : map_size), map_color := ((color_check := LLK_HasVal(vars.lootfilter.beamcolors, val.2)) ? color_check : map_color) , map_icon := (val.3 && (icon_check := LLK_HasVal(minimap_icons, val.3)) ? val.3 : map_icon)

				beamcolor := LLK_HasVal(vars.lootfilter.beamcolors, beam.1)
				hwnd_beam := LLKGui.Add(v_GUI, "Text", "ys x+" margin " hp Border BackgroundTrans ", " " Lang_Trans("lootfilter_beam") " ")
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
				hwnd := LLKGui.Add(v_GUI, "Text", "ys x+-1 hp Border BackgroundTrans  gLootfilter_Customize w" Floor(settings.lootfilter.fHeight2 * 0.65))
				hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" (!beamcolor ? "Black" : beamcolor), 100)
				vars.hwnd.lootfilter["customize_beam|" (!beamcolor ? "000000" : beamcolor)] := hwnd, vars.hwnd.help_tooltips["lootfilter_beams"] := hwnd1
				If IsObject(beam)
				{
					hwnd2 := LLKGui.Add(v_GUI, "Text", "ys x+-1 hp Border  gLootfilter_Customize" (beam.2 = "temp" ? " cLime" : ""), " " Lang_Trans("global_temp") " ")
					vars.hwnd.lootfilter["customize_tempbeam|" beam.2] := vars.hwnd.help_tooltips["lootfilter_beams temp"] := hwnd2
				}

				LLKGui.Add(v_GUI, "Text", "ys x+" margin " hp Border BackgroundTrans", " " Lang_Trans("lootfilter_minimap") " ")
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)
				hwnd := LLKGui.Add(v_GUI, "Text", "ys x+-1 hp Border BackgroundTrans  gLootfilter_Customize w" Floor(settings.lootfilter.fHeight2 * 0.65))
				hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" (!map_color ? "Black" : map_color), 100)
				vars.hwnd.lootfilter["customize_mapcolor|" (!map_color ? "000000" : map_color) "|" map_size "|" map_icon] := hwnd, vars.hwnd.help_tooltips["lootfilter_minimap color"] := hwnd1, handle := ""
				If map_color
				{
					If !vars.pics.lootfilter[map_icon]
						vars.pics.lootfilter[map_icon] := LLK_ImageCache("img\GUI\lootfilter\" map_icon ".png",, settings.lootfilter.fHeight2 - 2)
					hwnd := LLKGui.Add(v_GUI, "Pic", "ys x+-1 Border gLootfilter_Customize ", "HBitmap:*" vars.pics.lootfilter[map_icon])
					vars.hwnd.lootfilter["customize_mapicon|" map_color "|" map_size "|" map_icon] := vars.hwnd.help_tooltips["lootfilter_minimap icon"] := hwnd
					vars.ddl.minimap := V1Map("current", map_icon, "list", minimap_icons.Clone(), "color", accent_color, "type", "minimap")
					For index, val in V1Array("i", "ii", "iii")
					{
						hwnd := LLKGui.Add(v_GUI, "Text", "ys hp x+-1 Border Center  gLootfilter_Customize w" settings.lootfilter.fHeight2 . (map_size = 3 - index ? " cLime" : ""), val)
						vars.hwnd.lootfilter["customize_mapsize|" map_color "|" 3 - index "|" map_icon] := vars.hwnd.help_tooltips["lootfilter_minimap size" handle] := hwnd, handle .= "|"
					}
				}

				LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " hp Border BackgroundTrans", " " Lang_Trans("global_sound") " ")
				LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" background_color, 100)

				ddl := V1Array(Lang_Trans("global_none"))
				For iOuter in V1Array(1, 2)
					For key, val in settings.lootfilter.sound_tags
						If (iOuter = 1) && !IsNumber(key) || (iOuter = 2) && IsNumber(key)
							ddl.Push(key)

				soundcheck := LLK_HasVal(settings.lootfilter.sound_tags, sound), label := (!sound ? Lang_Trans("global_none") : (soundcheck && !IsNumber(soundcheck) ? soundcheck : Lang_Trans("global_sound", 3) " " sound))
				hwnd := LLKGui.Add(v_GUI, "Text", "ys x+-1 hp Border gLootfilter_Customize " (sound ? " cLime" : ""), " " label " ")
				vars.ddl.sound := V1Map("current", (!sound ? Lang_Trans("global_none") : (soundcheck && !IsNumber(soundcheck) ? soundcheck : sound)), "list", ddl.Clone(), "fSize", settings.lootfilter.fSize - 2, "color", accent_color)
				;Gui, %GUI%: Add, DDL, % "xp yp wp HWNDhwnd_ddl gLootfilter_Customize Choose" choice, % ddl
				vars.hwnd.lootfilter.customize_sound := vars.hwnd.help_tooltips["lootfilter_sounds pick"] := hwnd, handle := ""
				LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 2)

				If last_style.HasKey("playalertsound")
					For key, val in V1Map("i", "minimum", "ii", "medium", "iii", "maximum")
					{
						hwnd := LLKGui.Add(v_GUI, "Text", "ys hp x+-1 Border Center  gLootfilter_Customize w" settings.lootfilter.fHeight2 . (volume = settings.lootfilter["volume_" val] ? " cLime" : ""), key)
						vars.hwnd.lootfilter["customize_volume|" val] := vars.hwnd.help_tooltips["lootfilter_sounds volume" handle] := hwnd, handle .= "|"
					}
			}

			If last_style.memorystrands
			{
				LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Border BackgroundTrans Center w" wMax - margin - 1, Lang_Trans("lootfilter_selections", 2))
				hwnd_divider := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundGray  c" background_color, 100)
				LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Border BackgroundTrans", " " Lang_Trans("global_memorystrands", 2) " ")
				hwnd_condition := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundBlack  c" background_color, 100)

				hwnd := LLKGui.Add(v_GUI, "Text", "ys x+-1 w" 3*settings.lootfilter.fWidth2 " Center Border gLootfilter_Customize ", last_style.memorystrands)
				vars.hwnd.lootfilter.customize_MemoryStrands := vars.hwnd.help_tooltips["lootfilter_slider general"] := hwnd
			}

			For iLine, oLine in vars.lootfilter.active_filter.final[last_chunk].lines
				For kLine, vLine in oLine
					If V1RegExMatch(kLine, "i)arealevel|gemlevel|quality|transfiguredgem|rarity|itemlevel|UnidentifiedItemTier")
						Loop 2
						{
							If !hwnd_divider
							{
								LLKGui.Add(v_GUI, "Text", "Section xs y+" margin " x" margin " Border BackgroundTrans Center w" wMax - margin - 1, Lang_Trans("lootfilter_selections", 2))
								hwnd_divider := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border BackgroundGray  c" background_color, 100)
							}
							kLine .= (V1InStr(kLine, "rarity") ? Lang_Trans("global_colon") : ""), kLine := (V1InStr(kLine, "itemlevel") ? V1StrReplace(kLine, "itemlevel", "ilvl") : kLine)
							vLine := (V1InStr(kLine, "rarity") ? V1StrReplace(vLine, " ", "/") : vLine)
							hwnd := LLKGui.Add(v_GUI, "Text", (!hwnd_condition || A_Index = 2 ? "Section xs x" margin " y+" : "ys x+") . margin " Border BackgroundTrans ", " " LLK_StringCase(Trim(kLine, " `t") (vLine != "true" ? " " vLine : "")) " ")
							hwnd_condition := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp Border  BackgroundBlack c" background_color, 100)
							If (LLK_ControlGetPos(hwnd).xMax <= wMax)
								Break
							Else
							{
								LLKGui.Control("+Hidden", hwnd)
								LLKGui.Control("+Hidden", hwnd_condition)
							}
						}
		}
		Else If item_view
		{
			style := vars.lootfilter.last_style.Clone(), style_defaults := V1Map("setbackgroundcolor", "000000", "setbordercolor", "000000", "settextcolor", "BEB287"), count := 0
			oLast_chunk := vars.lootfilter.active_filter.final[last_chunk], strand_check := 0, hwnd_movetier := hwnd
			LLKGui.Font(v_GUI, "s" settings.lootfilter.fSize - 4)

			For iChunk, vChunk in vars.lootfilter.active_filter.final
				If (vChunk.type = vars.lootfilter.last_type) && !V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#") && !LLK_HasVal(vChunk.lines, "Continue", 1, 1) && LLK_HasKey(vChunk.lines, "basetype ==", 1,,, 1)
				{
					For key, val in style_defaults
						style[key] := val

					If !Lootfilter_ChunkCompare(vChunk.lines, oLast_chunk.lines)
						Continue

					For iLine, oLine in vChunk.lines
						For kLine, vLine in oLine
							If V1RegExMatch(kLine, "i)^.{0,2}set.*color")
								style[Trim(kLine, " `t")] := RGB_Convert(vLine)
							Else If V1InStr(kLine, "memorystrands")
								strand_check := 1

					If (hidden := V1RegExMatch(vChunk.lines.1, "i)^.{0,2}hide"))
					{
						LLKGui.Font(v_GUI, "strike")
						hide_check := 1
					}
					Loop 2
					{
						label := (style.stacksize ? style.stacksize "x " : "") . Trim(LLK_StringReplace(vars.lootfilter.last_item, V1Array(V1Array(" support", " Supp."), V1Array("awakened ", "Awake. "), V1Array(" essence of the ", " | "), V1Array(" essence of ", " | "), V1Array(" scarab of the ", " | "), V1Array(" scarab of ", " | "))), " `"")
						label .= (style.maptier && !clip_mode ? " (Tier " style.maptier ")" : "")
						hwnd := LLKGui.Add(v_GUI, "Text", (A_Index = 2 || !count ? "Section xs x" margin . (count ? " y" cPos.yMax + margin - 1 : "") " y+" : "ys x+") . margin " BackgroundTrans gLootfilter_Customize  0x200 h" hItems2 " c" style.settextcolor, " " label " ")
						hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp  Background" style.setbordercolor " c" style.setbackgroundcolor, 100)
						cPos := LLK_ControlGetPos(hwnd)
						If (cPos.xMax <= wMax)
							Break
						Else
							For index, val in V1Array("", 1)
								LLKGui.Control("+Hidden", (val = 1 ? hwnd1 : hwnd))
					}
					If (vChunk.tier = vars.lootfilter.last_tier)
						LLKGui.Add(v_GUI, "Progress", "Disabled xp yp-2 wp hp+4 BackgroundAqua cBlack", 100)
					LLKGui.Font(v_GUI, "norm")
					vars.hwnd.lootfilter["movetier_" vChunk.tier] := hwnd, vars.hwnd.help_tooltips["lootfilter_tier " vChunk.tier] := hwnd1, count += 1, last_movetier := iChunk
				}

			If count && !hide_check && !strand_check
			{
				Loop 2
				{
					LLKGui.Font(v_GUI, "strike")
					hwnd := LLKGui.Add(v_GUI, "Text", (A_Index = 2 ? "Section xs x" margin " y+" margin : "ys x+" margin) " BackgroundTrans gLootfilter_Customize  0x200 h" hItems2 " c" style_defaults.settextcolor, " " Lang_Trans("lootfilter_newtier") " ")
					hwnd1 := LLKGui.Add(v_GUI, "Progress", "Disabled xp yp wp hp  BackgroundRed c" style_defaults.setbackgroundcolor, 100)
					cPos := LLK_ControlGetPos(hwnd)
					If (cPos.xMax <= wMax)
						Break
					Else
						For index, val in V1Array("", 1)
							LLKGui.Control("+Hidden", (val = 1 ? hwnd1 : hwnd))
				}
				vars.hwnd.lootfilter["movetier_newtier|" last_movetier] := hwnd
			}
			Else If !count
			{
				LLKGui.Control("+Hidden", hwnd_movetier)
				LLKGui.Control("+Hidden", hwnd_selectionheader_bar)
				LLKGui.Control("+Hidden", hwnd_selectionheader)
			}
		}
	}

	Label_Show:
	LLKGui.Show(v_GUI, "NA AutoSize x10000 y10000")
	EUI_Position(WinGetPos, , , &width, &height, "ahk_id " hwnd_editor)

	LLKGui.Add(v_GUI, "Progress", "Disabled x-1 y-1 w" width + margin + 1 " h" height + margin + 1 " Border BackgroundBlack c" background_color, 100)
	xPos := vars.client.x + vars.client.w - width, yPos := vars.client.y + vars.client.h * 0.53 - height
	Gui_CheckBounds(&xPos, &yPos, width + margin + 1, height + margin + 1)
	LLKGui.Show(v_GUI, "NA AutoSize x" xPos " y" yPos)
	LLK_Overlay(hwnd_editor, "show",, v_GUI), LLK_Overlay(hwnd_old, "destroy")

	If (v_error = "paste")
		LLK_ToolTip(Lang_Trans("global_errorpaste"), 2,,,, "Red")
	If vars.lootfilter.settings_waiting && settings.lootfilter.active_filter && vars.lootfilter.filters_list.Count() && (vars.settings.active = "filterspoon") && WinExist("ahk_id " vars.hwnd.settings.main)
		Settings_menu("filterspoon")
	Return
}

Lootfilter_Load(mode := "", dev_check := 0)
{
	global vars, settings, json

	new_file := last_update := raw := name := filter := filter2 := chunk := check := ""
	find_type := v_type := tier := split := profile := ini := warning := ErrorLevel := ""
	count := ""
	config_folder := V1SubStr(vars.system.config, 1, V1InStr(vars.system.config, "\",, 0) - 1)
	If !FileExist(config_folder "\FilterSpoon.filter")
	{
		new_file := FileOpen(config_folder "\FilterSpoon.filter", "w", "UTF-8-RAW"), new_file.Close()
		If !FileExist(config_folder "\FilterSpoon_tester.filter")
			new_file := FileOpen(config_folder "\FilterSpoon_tester.filter", "w", "UTF-8-RAW"), new_file.Close()
		Gui_MsgBox("filterspoon presetup", Lang_Trans("ms_filterspoon") ": " Lang_Trans("global_setup"), Lang_Trans("lootfilter_presetup") "`n" Lang_Trans("lootfilter_presetup", 2))
	}

	If !IsObject(vars.lootfilter.filters_list) || (mode = "refresh")
		vars.lootfilter.filters_list := V1Map()

	v_file := (V1InStr(mode, "_") ? V1SubStr(mode, V1InStr(mode, "_") + 1) : "")
	If v_file
		v_file := V1Array(v_file, vars.lootfilter.filters_list[v_file].1), vars.lootfilter.filters_list.Delete(v_file.1)

	Loop Files config_folder "\OnlineFilters\" v_file.2 "*"
	{
		last_update := EUI_Value(FileGetTime)
		raw := LLK_FileRead(A_LoopFilePath, 1), raw := V1StrReplace(raw, "`r`n", "`n"), name := ""
		If !V1InStr(raw, "# NeverSink's Indepth Loot Filter")
			Continue
		Loop Parse raw, "`n", " `r"
			If V1InStr(A_LoopField, "#name:")
			{
				name := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 1)
				Break
			}
		If name
			If vars.lootfilter.filters_list[name]
				Return (vars.lootfilter.filters_list := 0)
			Else vars.lootfilter.filters_list[name] := V1Array(A_LoopFileName, last_update)

		If (mode = "refresh")
			Continue

		If name && (name = settings.lootfilter.active_filter)
		{
			vars.lootfilter.active_filter := V1Map("stock", V1Array(), "final", V1Array()), filter := vars.lootfilter.active_filter.stock, filter2 := vars.lootfilter.active_filter.final

			While V1InStr(raw, "`n`n")
				chunk := V1SubStr(raw, 1, (check := V1InStr(raw, "`n`n")) - 1), raw := V1SubStr(raw, check + 2), filter.Push(chunk), filter2.Push(chunk)
			filter.Push(raw), filter2.Push(raw)

			For index, val in filter
				If V1RegExMatch(val, "i)^.{0,2}(show|hide|FilterBlade:.Conditional.Entry)")
				{
					If V1InStr(val, "# FilterBlade: Conditional Entry")
					{
						find_type := 1
						While !V1InStr(filter[index + find_type], "$type->")
							find_type += 1
						If V1InStr((chunk := filter[index + find_type]), "$type->")
							find_type := V1SubStr(chunk, V1InStr(chunk, "$type->") + 7), find_type := V1SubStr(find_type, 1, V1InStr(find_type, " ") - 1)
						Else find_type := "filterblade"
						val := V1StrReplace(val, "# FilterBlade: Conditional Entry`n"), val := V1StrReplace(val, "`n", " # $type->" find_type " $tier->conditional`n",, 1)
					}
					filter[index] := V1Map("lines", V1Split(val, "`n")), filter2[index] := V1Map("lines", V1Split(val, "`n"))
					For index2, line in filter[index].lines
					{
						If (index2 = 1)
						{
							v_type := tier := ""
							Loop Parse line, " "
								If V1InStr(A_LoopField, "type") && !v_type
									v_type := V1SubStr(A_LoopField, V1InStr(A_LoopField, ">") + 1), v_type := V1StrReplace(v_type, "->", " > ")
								Else If V1InStr(A_LoopField, "tier") && !tier
									tier := V1SubStr(A_LoopField, V1InStr(A_LoopField, ">") + 1), tier := V1StrReplace(tier, "->", " > ")
							filter[index].type := v_type, filter[index].tier := tier, filter2[index].type := v_type, filter2[index].tier := tier
							Continue
						}
						split := V1Split(line, " "), split.1 := (V1InStr(split.1, "`t") ? split.1 : (V1InStr(split.1, "#") ? V1StrReplace(split.1, "#", "#`t",, 1) : "`t" split.1))
						If V1RegExMatch(split.2, "i)=|>|<")
							filter[index].lines[index2] := V1Map((split.1 " " split.2), V1SubStr(line, V1InStr(line, " ",,, 2) + 1)), filter2[index].lines[index2] := V1Map((split.1 " " split.2), V1SubStr(line, V1InStr(line, " ",,, 2) + 1))
						Else If V1InStr(line, " ")
							filter[index].lines[index2] := V1Map((split.1), V1SubStr(line, V1InStr(line, " ",,, 1) + 1)), filter2[index].lines[index2] := V1Map((split.1), V1SubStr(line, V1InStr(line, " ",,, 1) + 1))
					}
				}

			profile := settings.lootfilter.profile, ini := IniBatchRead("ini" vars.poe_version "\lootfilter.ini", "modifications - profile " profile)
			vars.lootfilter.modifications["profile" profile] := V1Array(), vars.lootfilter.modifications["profile" profile].0 := ""
			For key, val in ini["modifications - profile " profile]
				vars.lootfilter.modifications["profile" profile][key] := json.load(val)

			Lootfilter_LoadStructure()
			For index, v_object in vars.lootfilter.modifications_pending
				If V1InStr(v_object.action, "economy") && (warning := Lootfilter_Modify(v_object))
					vars.lootfilter.modifications_pending[index].warning := warning

			For index, v_object in vars.lootfilter.modifications["profile" profile]
				If !(V1InStr(v_object.action, "economy") && vars.lootfilter.modifications_pending[index].action) && (index < 0 && vars.lootfilter.modifications_pending[index].modifications.toggle != "off" || index > 0) && (warning := Lootfilter_Modify(v_object))
					vars.lootfilter.modifications["profile" profile][index].warning := warning
		}
	}
	If !Blank(settings.lootfilter.active_filter) && !vars.lootfilter.filters_list[settings.lootfilter.active_filter]
		ErrorLevel := EUI_Status(IniWrite, "`"" (settings.lootfilter.active_filter := "") "`"", "ini" vars.poe_version "\lootfilter.ini", "settings", "active filter")

	If dev_check && settings.general.dev
	{
		count := 0
		For index, chunk in vars.lootfilter.active_filter.stock
			If IsObject(chunk)
				Lootfilter_Match(chunk, dev_check), count += 1
		Gui_MsgBox("filterspoon devcheck",, count)
	}
	Return 1
}

Lootfilter_LoadStructure()
{
	global vars, settings

	v_type := tier := basetype := ""
	vars.lootfilter.active_filter.structure := V1Map(), structure := vars.lootfilter.active_filter.structure
	For index, val in vars.lootfilter.active_filter.final
		If IsObject(val) && !LLK_HasVal(val.lines, "Continue", 1, 1) && (!vars.poe_version && val.type = "endgameflasks" || vars.poe_version && val.type = "endgame > salvagable" || !V1RegExMatch(val.lines.1, "i)^.{0,2}#"))
		{
			v_type := val.type, tier := val.tier, basetype := ""
			If settings.general.dev && !(v_type || tier)
			{
				Gui_MsgBox("filterspoon load error",, "chunk with missing type/tier: " index)
				Continue
			}
			If !IsObject(structure[v_type])
				structure[v_type] := V1Array()
			If settings.general.dev && LLK_HasKey(structure[v_type], tier,,,, 1)
			{
				Gui_MsgBox("filterspoon load error",, "duplicate tier in type `"" v_type "`"")
				Continue
			}
			For iLine, oLine in val.lines
				For kLine, vLine in oLine
					If V1InStr(kLine, "basetype")
						basetype := vLine
			structure[v_type].Push(V1Map("tier", tier, "basetypes", basetype))
		}
}

Lootfilter_Match(v_array, dev_check := 0)
{
	global vars, settings, db
	static vaal_uniques := V1Map("Apep's Supremacy", 1, "Atziri's Acuity", 1, "Atziri's Contempt", 1, "Atziri's Disdain", 1, "Atziri's Rule", 1, "Atziri's Splendour", 1, "Atziri's Step", 1, "Belly of the Beast", 1, "Bloodbarrier", 1 , "Constricting Command", 1, "Cornathaum", 1, "Corona of the Red Sun", 1, "Coward's Legacy", 1, "Demon Stitcher", 1, "Doryani's Prototype", 1, "Dream Fragments", 1, "Drillneck", 1, "Glimpse of Chaos", 1, "Greed's Embrace", 1 , "Hateforge", 1, "Idle Hands", 1, "Mahuxotl's Machination", 1, "Mask of the Stitched Demon", 1, "Plaguefinger", 1, "Powertread", 1, "Quatl's Molt", 1, "Quecholli", 1, "Rathpith Globe", 1, "Rearguard", 1, "Redflare Conduit", 1 , "Rise of the Phoenix", 1, "Saitha's Spear", 1, "Seed of Cataclysm", 1, "Serpent's Egg", 1, "Serpent's Lesson", 1, "Shackles of the Wretched", 1, "Snakebite", 1, "Snakepit", 1, "Soul Mantle", 1, "Soul Tether", 1 , "Tetzlapokal's Desire", 1, "The Adorned", 1, "The Covenant", 1, "The Flesh Poppet", 1, "The Vertex", 1, "Zerphi's Genesis", 1, "Zerphi's Serape", 1)
	__dynamic := V1Map()
	parse := basename := item_class := operator := check := links := sockets_item := influence := ""
	influences := eaterexarch := ilvl := rarity := IDed := quality := quality_item := fractured := ""
	memstrands := memstrands_item := imbued := synth := anyenchantment := hascruciblepassivetree := sockets := oSockets := ""
	socket_text := gemlevel := gemlevel_item := check1 := transfigured := replica := foulborn := blight_ravaged := ""
	blight := maptier := maptier_item := implicit := stacksize := stack := count := count_condition := ""
	explicit := passivenum := passivenum_item := passivenum_item2 := socketgroup := oGroup := corruptedmods := unidentifiedtier := ""
	unidtier_item := defense := defense_value := waystonetier := waystonetier_item := hasvaaluniquemod := isvaalunique := isfated := ""
	v_object := V1Map("matches", V1Map(), "setbackgroundcolor", "0 0 0 255", "setbordercolor", "0 0 0 255", "settextcolor", "190 178 135 255"), search := vars.lootfilter.search[vars.lootfilter.search.0]
	For index, line in v_array.lines
		If IsObject(line)
			For key, val in line
				key := Trim(key, " `t=><"), v_object[key] := val

	For key, val in v_object
		If V1InStr(key, "color")
			v_object[key] := RGB_Convert(val)

	meta_search := (V1InStr(search, ":") ? 1 : 0), parse := V1Split(V1StrReplace(search, ", ", ","), ",")
	For index, val in parse
		If !Blank(val)
			meta_search *= V1InStr(val, ":")
	v_object.meta_search := meta_search
	aBasetype := LLK_StrSplit(v_object.basetype), aClass := LLK_StrSplit(v_object.class)

	If dev_check
		search := V1Map()

	If !IsObject(search)
	{
		Loop Parse V1StrReplace(search, ", ", ","), ","
		{
			If V1InStr(A_LoopField, ":")
			{
				parse := V1Split(A_LoopField, ":", " ")
				If !V1RegExMatch("`"" v_array[parse.1] "`"", "i)" parse.2) && !V1RegExMatch(v_object[parse.1], "i)" parse.2)
					Return
			}

			For index, val in aBasetype
				If V1RegExMatch(val, "i)" A_LoopField) || meta_search && V1InStr(A_LoopField, ":")
					v_object.matches[val] := 1

			If !v_object.basetype
				For index, val in aClass
					If V1RegExMatch(val, "i)" A_LoopField) || meta_search && V1InStr(A_LoopField, ":")
						v_object.matches[val] := 1

			If !v_object.basetype && !v_object.class && meta_search && V1InStr(A_LoopField, ":")
				v_object.matches["any item"] := 1
		}
	}
	Else
	{
		basename := search.item[(search.item.itembase ? "itembase" : "name")], item_class := search.item.class
		For index, val in v_array.lines
			If IsObject(val)
				For key, value in val
				{
					parse := V1Split(Trim(key, "# `t"), " "), key := parse.1, operator := parse.2
					Switch ;messy, many cases can be merged
					{
					Case V1RegExMatch(key, "i)basetype|class"):
						__dynamic[key] := 0
						For index, v_type in (key = "basetype" ? aBasetype : aClass)
						{
							v_type := V1StrReplace(v_type, "`"")
							If (key = "basetype") && (operator = "==" && basename = v_type || !operator && (V1InStr(basename, v_type) || v_type = "vaal" && V1InStr(search.clipboard, "---`n" v_type))) || (key = "class") && (operator = "==" && item_class = v_type || !operator && V1InStr(item_class, v_type))
							{
								__dynamic[key] := (v_type = "vaal" ? "Vaal " (basename ? basename : "Gem") : v_type)
								Break
							}
						}
						If !__dynamic[key] && !dev_check
							Return
					Case V1RegExMatch(key, "i)^(mirrored|corrupted)$"):
						__dynamic[key] := 0
						If (!(check := V1InStr(search.clipboard, "`n" key "`n")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						__dynamic[key] := 1
					Case (key = "linkedsockets"):
						links := 0, sockets_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, "`nsockets: ")) + 1), sockets_item := V1SubStr(sockets_item, 1, V1InStr(sockets_item, "`n") - 1)
						If (!check || !V1RegExMatch(sockets_item, "i)(.-){" value - 1 ",}")) && !dev_check
							Return
						links := 1
					Case (key = "zanamemory"):
						If !V1InStr(search.clipboard, "Area is Influenced by the Originator") && !dev_check
							Return
					Case (key = "hasinfluence"):
						influence := 0, influences := V1Map("shaper", "shaper", "elder", "elder", "warlord", "drox", "hunter", "al-hezmin", "redeemer", "veritania", "crusader", "baran")
						For index, v_type in V1Split(value, " ", " `"")
							If V1InStr(search.clipboard, "`n" V1StrReplace(v_type, "`"") " item`n") || (v_object.class = "`"maps`"") && V1RegExMatch(search.clipboard, "i)\n(map.contains.|area.is.influenced.by.the.)" influences[v_type])
							{
								influence := 1
								Break
							}
						If !influence && !dev_check
							Return
					Case V1RegExMatch(key, "i)^has(searing|eater).*implicit$"):
						eaterexarch := 0
						If !V1RegExMatch(search.clipboard, "i)\n\{." (V1InStr(key, "searing") ? "searing" : "eater") ".*implicit.*\}\n") && !dev_check
							Return
						eaterexarch := 1
					Case (key = "itemlevel"):
						ilvl := 0
						If (operator = ">=" && search.item.ilvl < value || operator = "<=" && search.item.ilvl > value) && !dev_check
							Return
						ilvl := 1
					Case (key = "rarity"):
						rarity := 0
						For index, v_type in V1Split(value, " ")
							If v_type && V1InStr(search.clipboard, "`nrarity: " V1StrReplace(v_type, "`"") "`n")
							{
								rarity := 1
								Break
							}
						If !rarity && !dev_check
							Return
					Case (key = "identified"):
						IDed := 0
						If ((check := V1InStr(search.clipboard, "`nunidentified`n")) && (value = "true") || !check && (value = "false")) && !dev_check
							Return
						IDed := 1
					Case (key = "quality"):
						quality := 0, quality_item := (search.item.quality ? search.item.quality : 0)
						If (operator = ">=" && quality_item < value || operator = "<=" && quality_item > value || !operator && quality_item != value) && !dev_check
							Return
						quality := 1
					Case (key = "fractureditem"):
						fractured := 0
						If ((check := V1InStr(search.clipboard, "`nfractured item`n")) && (value = "false") || !check && (value = "true")) && !dev_check
							Return
						fractured := 1
					Case (key = "memorystrands"):
						memstrands := 0, memstrands_item := Trim(V1SubStr(search.clipboard, V1InStr(search.clipboard, "`nmemory strands:") + 17), " `n"), memstrands_item := V1SubStr(memstrands_item, 1, V1InStr(memstrands_item, "`n") - 1)
						If (!V1InStr(search.clipboard, "memory strands:") || (memstrands_item < value)) && !dev_check
							Return
						memstrands := 1
					Case (key = "imbued"):
						imbued := 0
						If (!(check := V1InStr(search.clipboard, "`nimbued`n")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						imbued := 1
					Case (key = "synthesiseditem"):
						synth := 0
						If (!(check := V1InStr(search.clipboard, "`nsynthesised item`n")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						synth := 1
					Case (key = "anyenchantment"):
						anyenchantment := 0
						If (!(check := V1InStr(search.clipboard, " (enchant)")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						anyenchantment := 1
					Case (key = "hascruciblepassivetree"):
						hascruciblepassivetree := 0
						If (!(check := V1InStr(search.clipboard, " (crucible)")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						hascruciblepassivetree := 1
					Case (key = "sockets"):
						sockets := 0, sockets_item := search.item.sockets, oSockets := V1Map()
						If !(check := V1InStr(search.clipboard, "`nsockets: ")) && !dev_check
							Return
						socket_text := V1SubStr(search.clipboard, check + 10), socket_text := V1SubStr(socket_text, 1, V1InStr(socket_text, "`n") - 1)
						If IsNumber(value) && (operator = ">=" && sockets_item < value || operator = "<" && sockets_item >= value) && !dev_check
							Return
						Else If !IsNumber(value) && !dev_check
						{
							Loop Parse value
								If !IsNumber(A_LoopField)
									oSockets[A_LoopField] := (!oSockets[A_LoopField] ? 1 : oSockets[A_LoopField] + 1)
							For kSocket, vSocket in oSockets
								If !V1InStr(socket_text, kSocket,,, vSocket)
									Return
						}
						sockets := 1
					Case (key = "gemlevel"):
						gemlevel := 0
						If !vars.poe_version
							gemlevel_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, "`nlevel: ") + 8)) , gemlevel_item := ((check1 := V1InStr(gemlevel_item, "(")) ? V1SubStr(gemlevel_item, 1, check1 - 2) : V1SubStr(gemlevel_item, 1, V1InStr(gemlevel_item, "`n") - 1))
						Else gemlevel_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, " (level ") + 8)) , gemlevel_item := V1SubStr(gemlevel_item, 1, V1InStr(gemlevel_item, ")") - 1)

						If (!check || !IsNumber(gemlevel_item) || (operator = ">=" && gemlevel_item < value) || (operator = "<=" && gemlevel_item > value) || (!operator && gemlevel_item != value)) && !dev_check
							Return
						gemlevel := value
					Case (key = "transfiguredgem"):
						transfigured := 0
						If (!(check := V1InStr(search.clipboard, "`ntransfigured`n")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						transfigured := 1
					Case (key = "replica"):
						replica := 0
						If (!(check := V1InStr(search.clipboard, "`nreplica ")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						replica := 1
					Case (key = "foulborn"):
						foulborn := 0
						If (!(check := V1InStr(search.clipboard, "`nfoulborn ")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						foulborn := 1
					Case (key = "uberblightedmap"):
						blight_ravaged := 0
						If (!(check := V1InStr(search.clipboard, "`nblight-ravaged map ")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						blight_ravaged := 1
					Case (key = "blightedmap"):
						blight := 0
						If (!(check := V1InStr(search.clipboard, "`nblighted map ")) && (value = "true") || check && (value = "false")) && !dev_check
							Return
						blight := 1
					Case (key = "maptier"):
						maptier := 0, maptier_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, "map (tier")) + 10), maptier_item := V1SubStr(maptier_item, 1, V1InStr(maptier_item, ")") - 1)
						If (!check || (operator = ">=" && maptier_item < value) || (operator = "<=" && maptier_item > value) || (!operator && maptier_item != value)) && !dev_check
							Return
						maptier := 1
					Case (key = "hasimplicitmod"):
						implicit := 0
						If !V1InStr(search.clipboard, " (implicit)") && !dev_check
							Return
						implicit := 1
					Case (key = "stacksize"):
						stacksize := 0, stack := search.item.stack
						If (operator = ">=" && stack < value || operator = "<=" && stack > value) && !dev_check
							Return
						stacksize := 1
					Case (key = "hasexplicitmod"):
						count := 0, count_condition := (IsNumber(V1SubStr(operator, 0)) ? V1SubStr(operator, 0) : 1)
						For iExplicit, vExplicit in LLK_StrSplit(value,, 0)
							count += (V1RegExMatch(search.clipboard, "i)\{.*" vExplicit ".*\}") ? 1 : 0)
						If (V1InStr(operator, ">=") && (count < count_condition) || !operator && !count || ((!operator || operator = "=") && count != count_condition)) && !dev_check
						{
							explicit := 0
							Return
						}
						explicit := 1
					Case (key = "enchantmentpassivenum"):
						passivenum := 0, passivenum_item := V1SubStr(search.clipboard, (check := V1RegExMatch(search.clipboard, "i)\nadds.\d{1,2}.passive.skills")) + 1), passivenum_item2 := ""
						passivenum_item := V1SubStr(passivenum_item, 1, V1InStr(passivenum_item, "`n") - 1)
						Loop Parse passivenum_item
							If IsNumber(A_LoopField)
								passivenum_item2 .= A_LoopField
						If (!check || (operator = ">=" && passivenum_item2 < value) || (operator = "<=" && passivenum_item2 > value) || (!operator && passivenum_item2 != value)) && !dev_check
							Return
						passivenum := 1
					Case (key = "socketgroup"):
						socketgroup := 0, sockets_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, "`nsockets: ")) + 1), sockets_item := V1SubStr(sockets_item, 1, V1InStr(sockets_item, "`n") - 1)
						sockets_item := V1SubStr(sockets_item, V1InStr(sockets_item, ":") + 2), sockets_item := Trim(V1StrReplace(sockets_item, "-"), " "), value := V1StrReplace(value, "`""), count := 0, oGroup := V1Map()
						Loop Parse value
							oGroup[A_LoopField] := (!oGroup[A_LoopField] ? 1 : oGroup[A_LoopField] + 1)
						For index, group in V1Split(sockets_item, " ", " ")
						{
							If (StrLen(group) >= StrLen(value))
							{
								socketgroup := 1
								For kSocket, vSocket in oGroup
									socketgroup *= V1InStr(group, kSocket,,, vSocket)
							}
						}
						If !socketgroup && !dev_check
							Return
					Case (key = "corruptedmods"):
						corruptedmods := count := 0
						While V1InStr(search.clipboard, "Corruption Implicit Modifier",,, count + 1)
							count += 1
						If (!value && count || (operator = ">=" && count < value) || (operator = "<=" && count > value) || (!operator && count != value)) && !dev_check
							Return
						corruptedmods := 1
					Case (key = "twicecorrupted"):
						If !V1InStr(search.clipboard, "---`ncorrupted")
							Return
						v_object.multimatches := 1
					Case (key = "UnidentifiedItemTier"):
						unidentifiedtier := 0, unidtier_item := V1InStr(search.clipboard, "---`nunidentified ("), unidtier_item := (!unidtier_item ? 0 : V1SubStr(search.clipboard, unidtier_item + 23, 1))
						If (operator = ">=" && unidtier_item < value || operator = "<=" && unidtier_item > value || !operator && unidtier_item != value) && !dev_check
							Return
						unidentifiedtier := 1
					Case V1RegExMatch(key, "i)^base(evasion|energyshield|armour)"):
						__dynamic[key] := 0
						If !IsObject(db.item_bases)
							DB_Load("item_bases")
						defense := V1StrReplace(key, "base"), defense := (defense = "evasion" ? "EV" : (defense = "armour" ? "AR" : "ES"))
						For kClass, oClass in db.item_bases
							If oClass.HasKey(basename)
							{
								defense_value := (oClass[basename][defense] ? oClass[basename][defense] : 0)
								If (operator = ">" && defense_value < value || operator = "<" && defense_value > value || !operator && defense_value != value) && !dev_check
									Return
								__dynamic[key] := 1
								Break
							}
					Case (key = "waystonetier"):
						waystonetier := 0, waystonetier_item := V1SubStr(search.clipboard, (check := V1InStr(search.clipboard, "waystone (tier")) + 15), waystonetier_item := V1SubStr(waystonetier_item, 1, V1InStr(waystonetier_item, ")") - 1)
						If (!check || (operator = ">=" && waystonetier_item < value) || (operator = "<=" && waystonetier_item > value) || (!operator && waystonetier_item != value)) && !dev_check
							Return
						waystonetier := 1
					Case (key = "hasvaaluniquemod"):
						hasvaaluniquemod := 0
						If !V1InStr(search.clipboard, "{ Vaal Unique Modifier") && !dev_check
							Return
						hasvaaluniquemod := 1
					Case (key = "isvaalunique"):
						isvaalunique := 0
						If !vaal_uniques[basename] && !dev_check
							Return
						isvaalunique := 1
					Case (key = "vestigial"):
						If !V1InStr(search.clipboard, "vestigial implicit modifier") && !dev_check
							Return
					Case (key = "alwaysshow"):
						If !dev_check
							Return
					Case V1RegExMatch(key, "i)^(set|play|minimap|disabledropsound)"):
					Case (key = "enchantmentpassivenode"):
						If !dev_check
							Return
					Case (key = "arealevel"):
						;lvl := vars.log.arealevel
						;If (operator = ">=" && lvl < value) || (operator = ">" && lvl <= value) || (operator = "<=" && lvl > value) || (operator = "<" && lvl >= value) || (!operator && lvl != value)
						;	Return
						v_object.multimatches := 1
					Case (key = "fated"):
						isfated := 0
						If !V1InStr(search.clipboard, "Fated ", 1) && !dev_check
							Return
						isfated := 1
					Case (key = "basedefencepercentile"):
					Case (key = "droplevel"):
					Case (key = "width"):
						v_object.multimatches := 1
					Case (key = "height"):
						v_object.multimatches := 1
					Case settings.general.dev:
						Gui_MsgBox("filterspoon unknown condition",, "unknown filter condition:`n!" (A_Clipboard := LLK_StringCase(key)) "!")
					}
				}

		If __dynamic["basetype"]
			v_object.matches[__dynamic["basetype"]] := 1
		Else If __dynamic["class"] || __dynamic["mirrored"] || __dynamic["corrupted"] || links || ilvl || influence || eaterexarch || rarity || IDed || quality || fractured || memstrands || imbued || synth || anyenchantment || hascruciblepassivetree || sockets || gemlevel || transfigured || replica || foulborn || blight_ravaged || blight || maptier || implicit || stacksize || explicit || passivenum || socketgroup || corruptedmods || unidentifiedtier || __dynamic["baseevasion"] || __dynamic["baseenergyshield"] || __dynamic["basearmour"] || waystonetier || hasvaaluniquemod || isvaalunique || isfated
			v_object.matches[basename] := 1
	}

	If v_object.matches.Count()
		Return v_object
}

Lootfilter_Modify(v_object, v_global := 0)
{
	global vars, settings

	key_name := iMax := parse := tier := iTarget := quality := new_array := new_line := ""
	sockets := tCustomization := dump_tier := new_tier := lookback := lines := tier_added := lines0 := ""
	key := new_type := warning := ""
	removed := added := empty_tier := presentation := maptier_count := strand_count := 0
	If !V1InStr(v_object.action, "dump") && V1InStr(v_object.action, "tier")
		If (v_object.action = "movetier") && !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], v_object.tier,,,, 1)
		{
			If (v_object.tier = "exui_hide")
				v_object.action := "newtier", v_object.modifications.newtier := v_object.modifications.movetier, v_object.modifications.Delete("movetier")
			Else Return "`n- target tier no longer exists (item wasn't moved)"
		}
		Else If !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "`"" v_object.modifications[v_object.action] "`"", 1,,, 1)
			Return "`n- item is no longer in type `"" v_object.type "`" (item wasn't moved)"

	If (v_object.modifications.toggle != "off")
		Switch v_object.action
		{
			Case "global gems":
			If !vars.lootfilter.active_filter.structure.HasKey(v_object.type)
				Return "`n- type `"" v_object.type "`" doesn't exist anymore (global setting cannot be applied)"
			Else If !vars.poe_version && (!LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "qt", 1,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "lt", 1,,, 1)) || vars.poe_version && (!LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "spirit19", 1,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "skill19", 1,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "supportcampaign", 1,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "exhide", 1,,, 1))
				Return "`n- type `"" v_object.type "`" has changed in structure (global setting cannot be applied)"
			;######################################################
			Case "global maps":
			If !vars.lootfilter.active_filter.structure.HasKey(v_object.type)
				Return "`n- type `"" v_object.type "`" doesn't exist anymore (global setting cannot be applied)"
			Else
			{
				For index, val in vars.lootfilter.active_filter.structure[v_object.type]
					If V1RegExMatch(val.tier, "i)^maps_._t\d{1,2}$")
						maptier_count += 1
				If (maptier_count != 16)
					Return "`n- type `"" v_object.type "`" has changed in structure (global setting cannot be applied)"
			}
			;######################################################
			Case "global strands":
			If !vars.lootfilter.active_filter.structure.HasKey(v_object.type)
				Return "`n- type `"" v_object.type "`" doesn't exist anymore (global setting cannot be applied)"
			Else
			{
				For index, val in vars.lootfilter.active_filter.structure[v_object.type]
					If V1RegExMatch(val.tier, "i)high$|^(?!.*(fractured|high|veiled)).*$")
						strand_count += 1
				If !strand_count
					Return "`n- type `"" v_object.type "`" has changed in structure (global setting cannot be applied)"
			}
			;######################################################
			Case "global flasks":
			If !vars.lootfilter.active_filter.structure.HasKey(v_object.type)
				Return "`n- type `"" v_object.type "`" doesn't exist anymore (global setting cannot be applied)"
			Else
			{
				If vars.poe_version && (!LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "quality2flask",,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "qualityflask",,,, 1)) || !vars.poe_version && (!LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "any20qualflask",,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "qualityhigh",,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "qualitylow",,,, 1))
					Return "`n- type `"" v_object.type "`" has changed in structure (global setting cannot be applied)"
			}
			;######################################################
			Case "global sockets":
			If !LLK_HasVal(vars.lootfilter.active_filter.structure, "socketssmall", 1,,, 1) || !LLK_HasVal(vars.lootfilter.active_filter.structure, "socketsothers", 1,,, 1)
				Return "`n- filter has an unexpected structure (global setting cannot be applied)"
			;######################################################
			Default:
			If V1InStr(v_object.action, "economy") && !vars.lootfilter.active_filter.structure.HasKey(v_object.type)
				Return "`n- type `"" v_object.type "`" doesn't exist anymore (global setting cannot be applied)"
		}

	If V1InStr(v_object.action, "economy")
	{
		For iMod, oMod in v_object.modifications
			Lootfilter_Modify(oMod, 1)
		Lootfilter_LoadStructure()
		Return
	}

	If v_global && (v_object.action = "newtier") && LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], "exui_hide",,,, 1)
		v_object.action := "movetier", v_object.modifications.movetier := v_object.modifications.newtier, v_object.modifications.Delete("newtier")

	pending := vars.lootfilter.modifications_pending, remove := V1Array()
	For iChunk, vChunk in vars.lootfilter.active_filter.final
		Switch
		{
			Case !IsObject(vChunk) || (v_object.modifications.toggle = "off"): ;|| RegexMatch(vChunk.lines.1, "i)^.{0,2}#"):
			Continue
			;######################################################
			Case (v_object.action = "global visuals"):
			If (v_object.modifications.opacity) && !LLK_HasKey(vChunk.lines, "setbackgroundcolor", 1,,, 1)
				key_name := (LLK_HasKey(vChunk.lines, "`t", 1,,, 1) ? "`t" : "") "SetBackgroundColor", iMax := vars.lootfilter.active_filter.final[iChunk].lines.MaxIndex() , vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(iMax, V1Map((key_name), "0 0 0 255"))
			If (v_object.modifications.size) && !LLK_HasKey(vChunk.lines, "setfontsize", 1,,, 1)
				key_name := (LLK_HasKey(vChunk.lines, "`t", 1,,, 1) ? "`t" : "") "SetFontSize", iMax := vars.lootfilter.active_filter.final[iChunk].lines.MaxIndex() , vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(iMax, V1Map((key_name), "32"))

			For iLine, oLine in vChunk.lines
				For kLine, vLine in oLine
				{
					If v_object.modifications.size && V1InStr(kLine, "fontsize") && (!IsObject(pending[-1]) || !Blank(pending[-1].modifications.size))
						vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := v_object.modifications.size
					Else If v_object.modifications.opacity && V1InStr(kLine, "backgroundcolor") && (!IsObject(pending[-1]) || !Blank(pending[-1].modifications.opacity))
						parse := V1Split(vLine, " "), parse.4 := v_object.modifications.opacity, vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := LLK_ArrayDump(parse, " ")
					Else If v_object.modifications.volume && V1InStr(kLine, "playalertsound") && (!IsObject(pending[-1]) || !Blank(pending[-1].modifications.volume))
						parse := V1Split(vLine, " "), parse.2 := v_object.modifications.volume, vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := LLK_ArrayDump(parse, " ")
				}
			;######################################################
			Case (v_object.action = "global strands") && (vChunk.type && v_object.type = vChunk.type):
			If v_object.modifications["strands high"] && (!IsObject(pending[-31]) || !Blank(pending[-31].modifications["strands high"])) && V1RegExMatch(vChunk.tier, "i)high$")
			{
				For iLine, oLine in vChunk.lines
					For kLine, vLine in oLine
						If V1InStr(kLine, "memorystrand")
							vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := v_object.modifications["strands high"], vars.lootfilter.active_filter.final[iChunk].global := 1
			}
			Else If v_object.modifications.strands && (!IsObject(pending[-31]) || !Blank(pending[-31].modifications.strands)) && !V1RegExMatch(vChunk.tier, "i)(fractured|veiled|high)$")
				For iLine, oLine in vChunk.lines
					For kLine, vLine in oLine
						If V1InStr(kLine, "memorystrand")
							vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := v_object.modifications.strands, vars.lootfilter.active_filter.final[iChunk].global := 1
			;######################################################
			Case (v_object.action = "global maps") && (vChunk.type && v_object.type = vChunk.type):
			If (!IsObject(pending[-21]) || !Blank(pending[-21].modifications.tier)) && V1RegExMatch(vChunk.tier, "i)^maps_._t\d{1,2}$")
			{
				tier := V1SubStr(vChunk.tier, (IsNumber(V1SubStr(vChunk.tier, -1)) ? -1 : 0))
				If (tier < v_object.modifications.tier) && !V1RegExMatch(vars.lootfilter.active_filter.final[iChunk].lines.1, "i)^.{0,2}hide")
					vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vChunk.lines.1, "show", "Hide",, 1), vars.lootfilter.active_filter.final[iChunk].global := 1
				Else If (tier >= v_object.modifications.tier) && !V1RegExMatch(vars.lootfilter.active_filter.final[iChunk].lines.1, "i)^.{0,2}show")
					vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vChunk.lines.1, "hide", "Show",, 1), vars.lootfilter.active_filter.final[iChunk].global := 1
			}
			;######################################################
			Case (v_object.action = "global gems") && (vChunk.type && v_object.type = vChunk.type):
			If !vars.poe_version
				If v_object.modifications.quality && (!IsObject(pending[-11]) || !Blank(pending[-11].modifications.quality)) && V1RegExMatch(vChunk.tier, "i)^qt1") || v_object.modifications.level && (!IsObject(pending[-11]) || !Blank(pending[-11].modifications.level)) && V1RegExMatch(vChunk.tier, "i)^lt1")
				{
					If !V1RegExMatch(vars.lootfilter.active_filter.final[iChunk].lines.1, "i)^.{0,2}show")
						vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vChunk.lines.1, "hide", "Show",, 1)
					For iLine, oLine in vChunk.lines
						For kLine, vLine in oLine
							If v_object.modifications.quality && V1InStr(kLine, "quality")
								vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := v_object.modifications.quality
							Else If v_object.modifications.level && V1InStr(kLine, "level")
								vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := v_object.modifications.level
					vars.lootfilter.active_filter.final[iChunk].global := 1
				}
				Else If (v_object.modifications.quality && (!IsObject(pending[-11]) || !Blank(pending[-11].modifications.quality)) && V1RegExMatch(vChunk.tier, "i)^qt\d") || v_object.modifications.level && (!IsObject(pending[-11]) || !Blank(pending[-11].modifications.level)) && V1RegExMatch(vChunk.tier, "i)^lt\d")) && !V1RegExMatch(vars.lootfilter.active_filter.final[iChunk].lines.1, "i)^.{0,2}hide")
					vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vChunk.lines.1, "show", "Hide",, 1), vars.lootfilter.active_filter.final[iChunk].global := 1

			If vars.poe_version
				For iType, vType in V1Array("skill", "spirit", "support")
					If (iType < 3 && vChunk.tier = vType "19" || iType = 3 && vChunk.tier = vType "campaign") && v_object.modifications[vType "level"] && (!IsObject(pending[-11]) || !Blank(pending[-11].modifications[vType "level"]))
					{
						If !V1RegExMatch(vars.lootfilter.active_filter.final[iChunk].lines.1, "i)^.{0,2}show")
							vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vChunk.lines.1, "hide", "Show",, 1)
						If (iTarget := LLK_HasKey(vChunk.lines, "gemlevel", 1,,, 1))
							vars.lootfilter.active_filter.final[iChunk].lines.RemoveAt(iTarget), vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(iTarget, V1Map("`tGemLevel >=", v_object.modifications[vType "level"]))
						Else vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(2, V1Map("`tGemLevel >=", v_object.modifications[vType "level"]))
						If (iTarget := LLK_HasKey(vChunk.lines, "arealevel", 1,,, 1))
							vars.lootfilter.active_filter.final[iChunk].lines.RemoveAt(iTarget)
						vars.lootfilter.active_filter.final[iChunk].global := 1
					}
					Else If v_object.modifications[vType "level"] && !V1InStr(vChunk.tier, "20") && !(iType < 3 && vChunk.tier = vType "19" || iType = 3 && vChunk.tier = vType "campaign") && V1InStr(vChunk.tier, vType) && V1RegExMatch(vChunk.lines.1, "i)^.{0,2}show")
						vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vars.lootfilter.active_filter.final[iChunk].lines.1, "Show", "Hide",, 1), vars.lootfilter.active_filter.final[iChunk].global := 1
			;######################################################
			Case (v_object.action = "global flasks") && (vChunk.type && v_object.type = vChunk.type):
			quality := v_object.modifications.quality
			If !vars.poe_version && (!IsObject(pending[-41]) || !Blank(pending[-41].modifications.quality))
			{
				new_array := V1Array()
				If (vChunk.tier = "any20qualflask")
				{
					For iOld, oOld in vChunk.lines
						If !IsObject(oOld)
							new_line := (quality <= 20 && V1RegExMatch(oOld, "i)^.{0,2}#") ? V1StrReplace(oOld, "#",,, 1) : (quality > 20 && !V1RegExMatch(oOld, "i)^.{0,2}#") ? "#" : "") . oOld) , new_line := V1StrReplace(new_line, (quality <= 20 ? "hide" : "show"), (quality <= 20 ? "Show" : "Hide"),, 1), new_array.Push(new_line)
						Else For kOld, vOld in oOld
							If !V1InStr(kOld, "arealevel")
								new_array.Push(V1Map((quality <= 20 && V1RegExMatch(kOld, "i)^.{0,2}#") ? V1StrReplace(kOld, "#") : (quality > 20 && !V1RegExMatch(oOld, "i)^.{0,2}#") ? "#" : "") . kOld), vOld))
					vars.lootfilter.active_filter.final[iChunk].lines := new_array.Clone(), vars.lootfilter.active_filter.final[iChunk].global := 1
				}
				Else If V1RegExMatch(vChunk.tier, "i)^quality(high|low)")
				{
					For iOld, oOld in vChunk.lines
						If !IsObject(oOld)
							new_line := (V1InStr(vChunk.tier, "low") && !V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#") ? "#" oOld : (V1InStr(vChunk.tier, "high") && V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#") ? V1StrReplace(oOld, "#",,, 1) : oOld)), new_array.Push(new_line)
						Else For kOld, vOld in oOld
							If !V1InStr(kOld, "arealevel")
								new_array.Push(V1InStr(vChunk.tier, "high") && V1RegExMatch(kOld, "i)^.{0,2}#") ? V1Map((V1StrReplace(kOld, "#")), (V1InStr(kOld, "quality") ? quality : vOld)) : V1Map((V1InStr(vChunk.tier, "low") && !V1RegExMatch(kOld, "i)^.{0,2}#") ? "#" kOld : kOld), (V1InStr(kOld, "quality") ? quality : vOld)))
					vars.lootfilter.active_filter.final[iChunk].lines := new_array.Clone(), vars.lootfilter.active_filter.final[iChunk].global := 1
				}
			}

			If vars.poe_version && (!IsObject(pending[-41]) || !Blank(pending[-41].modifications.quality))
			{
				new_array := V1Array()
				If V1RegExMatch(vChunk.tier, "i)quality.*flask")
				{
					For iOld, oOld in vChunk.lines
						If !IsObject(oOld)
						{
							If !V1InStr(vChunk.tier, "2")
								new_array.Push((!V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#") ? "#" : "") . oOld)
							Else If V1InStr(vChunk.tier, "2")
								new_line := V1StrReplace(oOld, "hide", "Show",, 1), new_array.Push(V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#") ? V1StrReplace(new_line, "#",,, 1) : new_line)
						}
						Else For kOld, vOld in oOld
							If !V1InStr(kOld, "arealevel")
								new_array.Push(V1InStr(vChunk.tier, "2") && V1RegExMatch(kOld, "i)^.{0,2}#") ? V1Map((V1StrReplace(kOld, "#",,, 1)), (V1InStr(kOld, "quality") ? quality : vOld)) : V1Map((!V1InStr(vChunk.tier, "2") && !V1RegExMatch(kOld, "i)^.{0,2}#") ? "#" kOld : kOld), (V1InStr(kOld, "quality") ? quality : vOld)))

					vars.lootfilter.active_filter.final[iChunk].lines := new_array.Clone(), vars.lootfilter.active_filter.final[iChunk].global := 1
				}
			}
			;######################################################
			Case (v_object.action = "global sockets") && vChunk.tier && (!IsObject(pending[-51]) || !Blank(pending[-51].modifications.sockets)) && V1RegExMatch(vChunk.tier, "i)sockets(small|others)"):
			sockets := v_object.modifications.sockets
			If (sockets = "none" || sockets = "small" && V1InStr(vChunk.tier, "others")) && !V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#")
			{
				new_array := V1Array()
				For iLine, oLine in vChunk.lines
					If !IsObject(oLine)
						new_array.Push("#" oLine)
					Else For kLine, vLine in oLine
						new_array.Push(V1Map(("#" kLine), vLine))
				vars.lootfilter.active_filter.final[iChunk].lines := new_array.Clone()
			}
			Else If (sockets = "small" && V1InStr(vChunk.tier, "small") || sockets = "all") && V1RegExMatch(vChunk.lines.1, "i)^.{0,2}#")
			{
				new_array := V1Array()
				For iLine, oLine in vChunk.lines
					If !IsObject(oLine)
						new_array.Push(V1StrReplace(oLine, "#",,, 1))
					Else For kLine, vLine in oLine
						new_array.Push(V1Map((V1StrReplace(kLine, "#",,, 1)), vLine))
				vars.lootfilter.active_filter.final[iChunk].lines := new_array.Clone(), vars.lootfilter.active_filter.final[iChunk].global := 1
			}
			;######################################################
			Case (v_object.action = "presentation") && (vChunk.type && v_object.type = vChunk.type) && (vChunk.tier && v_object.tier = vChunk.tier):
			For kCustomization, vCustomization in v_object.modifications
				If (kCustomization = "visibility")
				{
					vars.lootfilter.active_filter.final[iChunk].lines.1 := V1StrReplace(vars.lootfilter.active_filter.final[iChunk].lines.1, (vCustomization = "Show" ? "Hide" : "Show"), vCustomization,, 1), presentation := 1
					If (vCustomization = "Show") && (iTarget := LLK_HasKey(vars.lootfilter.active_filter.final[iChunk].lines, "disabledropsound", 1,,, 1))
						vars.lootfilter.active_filter.final[iChunk].lines.RemoveAt(iTarget)
					Else If (vCustomization = "Hide") && !LLK_HasKey(vars.lootfilter.active_filter.final[iChunk].lines, "disabledropsound", 1,,, 1)
						vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(vars.lootfilter.active_filter.final[iChunk].lines.MaxIndex(), V1Map("`tDisableDropSound", "True"))
				}
				Else
				{
					iMax := vars.lootfilter.active_filter.final[iChunk].lines.MaxIndex()
					If (kCustomization = "setbackgroundcolor") && !LLK_HasKey(vChunk.lines, kCustomization, 1,,, 1)
						key_name := (LLK_HasKey(vChunk.lines, "`t", 1,,, 1) ? "`t" : "") . kCustomization, vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(iMax, V1Map((key_name), "0 0 0 255"))
					If (vCustomization = "off")
					{
						For iType, vType in V1Array("playalertsound", "minimapicon", "playeffect")
							tCustomization := (V1InStr(kCustomization, vType) ? vType : tCustomization)
						If tCustomization && (iTarget := LLK_HasKey(vChunk.lines, tCustomization, 1,,, 1))
							vars.lootfilter.active_filter.final[iChunk].lines.RemoveAt(iTarget), presentation := 1
					}
					Else If !LLK_HasKey(vChunk.lines, kCustomization, 1,,, 1)
						key_name := (LLK_HasKey(vChunk.lines, "`t", 1,,, 1) ? "`t" : "") . kCustomization , vars.lootfilter.active_filter.final[iChunk].lines.InsertAt(iMax, V1Map((key_name), (IsObject(vCustomization) ? Trim(LLK_ArrayDump(vCustomization), " ") : vCustomization))), presentation := 1
					Else
						For iLine, vLine in vChunk.lines
							For kLine, v_string in vLine
								If V1InStr(kLine, kCustomization)
								{
									parse := V1Split(v_string, " ")
									For index, val in vCustomization
										If !Blank(val)
											parse[index] := (val = "perma" ? "" : val)
									vars.lootfilter.active_filter.final[iChunk].lines[iLine][kLine] := (IsObject(vCustomization) ? Trim(LLK_ArrayDump(parse), " ") : vCustomization), presentation := 1
								}
				}
			If !v_object.modifications.HasKey("visibility")
				Break
			;######################################################
			Case (v_object.action = "dumptier") && !dump_tier && (vChunk.type = v_object.type) && (vars.lootfilter.active_filter.final[iChunk + 1].type != v_object.type):
			vars.lootfilter.active_filter.final.InsertAt(iChunk + 1, V1Map("lines", v_object.modifications.Clone(), "type", v_object.type, "tier", v_object.tier)), dump_tier := 1
			Break
			;######################################################
			Case V1InStr(v_object.action, "tier") && (vChunk.type && vChunk.type = v_object.type):
			If !new_tier && (v_object.action = "newtier") && (vars.lootfilter.active_filter.final[iChunk + 1].type != v_object.type) && (vars.lootfilter.active_filter.final[iChunk + 2].type != v_object.type)
			{
				iTarget := LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], v_object.source.tier,,,, 1)
				If Blank(iTarget) || !removed && !V1InStr(vars.lootfilter.active_filter.structure[v_object.type][iTarget].basetypes, "`"" v_object.modifications.newtier "`"")
					Continue
				lookback := 0, lines := V1Array(), tier_added := 1
				While !IsObject(vars.lootfilter.active_filter.final[iChunk - lookback]) || V1RegExMatch(vars.lootfilter.active_filter.final[iChunk - lookback].lines.1, "i)^.{0,2}#|tier->rest")
					lookback += 1

				If !v_global || IsObject(v_object.source)
				{
					lines0 := LLK_CloneObject(v_object.source.lines)
					For index, oLine in lines0
					{
						If (index = 1)
							lines.Push("Hide # $type->" V1StrReplace(v_object.type, " > ", "->") " $tier->" V1StrReplace(v_object.tier, " > ", "->"))
						If !IsObject(oLine)
							lines.Push(oLine)
						Else For key, val in oLine
							If !V1RegExMatch(key, "i)^.{0,2}(play|minimap)")
								key := (V1InStr(key, "`t") ? "" : "`t") key, lines.Push(V1Map((key), val))
					}
				}
				Else lines.Push("Hide # $type->" V1StrReplace(v_object.type, " > ", "->") " $tier->" V1StrReplace(v_object.tier, " > ", "->"))

				If !LLK_HasKey(lines, "border", 1,,, 1)
					lines.InsertAt(lines.MaxIndex(), V1Map("`tSetBorderColor", "255 0 0 255"))

				For index, oLine in lines
					For key, val in oLine
						If V1InStr(key, "border")
							lines[index][key] := "255 0 0 255"
						Else If V1InStr(key, "background")
							lines[index][key] := "0 0 0 255"
						Else If V1InStr(key, "textcolor")
							lines[index][key] := "190 178 135 255"
						Else If V1InStr(key, "fontsize")
							lines[index][key] := settings.lootfilter.size_medium
						Else If V1InStr(key, "basetype")
							lines[index][key] := "`"" v_object.modifications.newtier "`""

				If !LLK_HasKey(lines, "basetype", 1,,, 1)
					iTarget := LLK_HasKey(lines, "class", 1,,, 1), lines.InsertAt((iTarget ? iTarget : 1) + 1, V1Map("`tBaseType ==", "`"" v_object.modifications.newtier "`""))
				If !LLK_HasKey(lines, "disabledropsound", 1,,, 1)
					lines.InsertAt(lines.MaxIndex(), V1Map("`tDisableDropSound", "True"))
				vars.lootfilter.active_filter.final.InsertAt(iChunk - lookback + 1, V1Map("type", v_object.type, "tier", v_object.tier, "lines", lines, "global", v_global)), new_tier := 1
				vars.lootfilter.active_filter.structure[v_object.type].Push(V1Map("tier", v_object.tier, "basetypes", "`"" v_object.modifications.newtier "`""))
			}

			If !V1InStr(v_object.type, "exui_economy") && (vChunk.tier != v_object.tier) && (v_global || IsObject(v_object.source) && (vChunk.tier = v_object.source.tier || Lootfilter_ChunkCompare(vChunk.lines, v_object.source.lines))) && LLK_HasVal(vChunk.lines, "`"" v_object.modifications[v_object.action] "`"", 1,,, 1)
				For iLine, vLine in vChunk.lines
					For key, val in vLine
						If V1InStr(val, "`"" v_object.modifications[v_object.action] "`"")
						{
							val := V1StrReplace(val, "`"" v_object.modifications[v_object.action] "`""), val := Trim(V1StrReplace(val, "  ", " "), " "), removed := 1
							If val
							{
								vars.lootfilter.active_filter.final[iChunk].lines[iLine][key] := val
								If (iTarget := LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], vChunk.tier,,,, 1))
									vars.lootfilter.active_filter.structure[v_object.type][iTarget].basetypes := val
							}
							Else
							{
								remove.InsertAt(1, iChunk), empty_tier := vChunk.tier
								If (iTarget := LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], vChunk.tier,,,, 1))
									vars.lootfilter.active_filter.structure[v_object.type].RemoveAt(iTarget)
							}
						}
			If (v_object.action = "movetier") && (vChunk.tier && vChunk.tier = v_object.tier) && LLK_HasKey(vChunk.lines, "basetype", 1,,, 1) && !LLK_HasVal(vChunk.lines, "`"" v_object.modifications.movetier "`"", 1,,, 1)
				For iLine, vLine in vChunk.lines
					For key, val in vLine
						If V1InStr(key, "basetype")
						{
							vars.lootfilter.active_filter.final[iChunk].lines[iLine][key] .= " `"" v_object.modifications.movetier "`"", added := 1
							If (iTarget := LLK_HasVal(vars.lootfilter.active_filter.structure[v_object.type], vChunk.tier,,,, 1))
								vars.lootfilter.active_filter.structure[v_object.type][iTarget].basetypes .= " `"" v_object.modifications.movetier "`""
						}
			;######################################################
			Case !new_type && (v_object.action = "newtype") && IsObject(vChunk):
			vars.lootfilter.active_filter.final.InsertAt(iChunk - 1 , "#===============================================================================================================`n" . "# Exile UI economy-check: " V1SubStr(v_object.type, (V1InStr(v_object.type, ">") + 2)) "`n" . "#===============================================================================================================")
			vars.lootfilter.active_filter.final.InsertAt(iChunk, V1Map("lines", v_object.modifications.Clone(), "type", v_object.type, "tier", v_object.tier)), new_type := 1
			Break
		}

	For index, val in remove
		vars.lootfilter.active_filter.final.RemoveAt(val)

	If (v_object.action = "presentation") && !presentation
		warning .= "`n- couldn't find the tier `"" v_object.tier "`" (modification wasn't applied)"
	Else If V1InStr(v_object.action, "tier")
	{
		If empty_tier
			warning .= "`n- original tier `"" empty_tier "`" didn't have any basetypes left after the move (it had to be deleted)"
		If (v_object.action = "newtier") && !tier_added
			warning .= "`n- new tier `"" v_object.tier "`" wasn't created (the base you tried to move is no longer in the source type)"
		Else If !removed
			warning .= "`n- item wasn't removed from any existing tier (not found, or was already in the target tier)"
		If (v_object.action = "movetier") && !added
			warning .= "`n- item wasn't added to `"" v_object.tier "`" (tier/base doesn't exist, or tier already has the item)"
	}
	Return warning
}

Lootfilter_TesterDump()
{
	global vars, settings

	tester := ""
	tester := vars.lootfilter_tester, size := settings.lootfilter["size_" tester.size], opacity := settings.lootfilter["opacity_" tester.opacity], volume := settings.lootfilter["volume_" tester.volume]
	dump := "Show`nBaseType == `"Orb of Transmutation`"`nSetFontSize " size "`nSetTextColor 255 0 0 255`nSetBorderColor 255 0 0 255`nSetBackgroundColor 255 255 255 " opacity "`n`n"
	dump .= "Show`nBaseType == `"Scroll of Wisdom`"`nSetFontSize " size "`nSetTextColor 0 0 0 255`nSetBorderColor 0 0 0 255`nSetBackgroundColor 240 90 35 " opacity "`nPlayAlertSound " vars.lootfilter_tester.sound_index " " volume "`n`n"
	dump .= "Show`nBaseType == `"Orb of Augmentation`"`nSetFontSize " size "`nSetTextColor 190 178 135 255`nSetBorderColor 190 178 135 255`nSetBackgroundColor 0 0 0 " opacity "`n`n"
	dump .= "Show`nBaseType == `"Blacksmith's Whetstone`"`nSetFontSize " size "`nSetTextColor 255 255 255 255`nSetBorderColor 255 255 255 255`nSetBackgroundColor 240 90 35 " opacity "`n`n"
	dump .= "Show`nBaseType == `"Armourer's Scrap`"`nSetFontSize " size "`nSetTextColor 0 0 0 255`nSetBorderColor 0 0 0 255`nSetBackgroundColor 249 150 25 " opacity "`n`n"

	new_file := FileOpen(vars.system.config_folder "\FilterSpoon_tester.filter", "w", "UTF-8-RAW")
	new_file.Write(dump), new_file.Close()
}
