Init_legion(mode := "")
{
	global vars, settings, db, Json

	ErrorLevel := ini := check := check1 := height := width := key := val := ""
	If vars.poe_version
		Return

	If !FileExist("ini" vars.poe_version "\seed-explorer.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\seed-explorer.ini", "settings")

	If !mode
	{
		ini := IniBatchRead("ini" vars.poe_version "\seed-explorer.ini")
		settings.legion := V1Map("fSize", !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize, "profile", !Blank(check1 := ini.settings["profile"]) ? check1 : 1)
		settings.legion.version := !Blank(check := ini.settings.version) ? check : 0
		LLK_FontDimensions(settings.legion.fSize, &height, &width), settings.legion.fWidth := width, settings.legion.fHeight := height
		vars.legion := V1Map()
	}
	settings.legion.highlights := V1Map()
	Loop Parse LLK_IniRead("ini" vars.poe_version "\seed-explorer.ini", "highlights profile " settings.legion.profile), "`n"
		key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1), val := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1), settings.legion.highlights[key] := val
}

Legion(cHWND := "")
{
	global vars, settings, db

	check := control := ErrorLevel := conquerors := legion_trade := height := width := regex_string := ""
	db_clone := ""
	If !IsObject(db.legion)
		DB_Load("legion")

	check := LLK_HasVal(V1InStr(A_Gui, "tree") ? vars.hwnd.legion_tree : vars.hwnd.legion, cHWND), control := V1SubStr(check, V1InStr(check, "_") + 1)
	If V1InStr(check, "profile_")
	{
		If (vars.system.click = 2) && LLK_Progress(vars.hwnd.legion["delbar_" control], "RButton")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini\seed-explorer.ini", "highlights profile " control)
			If (control = settings.legion.profile)
				settings.legion.highlights := V1Map()
			Legion_GUI()
			ErrorLevel := !KeyWait("RButton")
			Return
		}
		Else If (vars.system.click = 2)
			Return
		ErrorLevel := EUI_Status(IniWrite, control, "ini\seed-explorer.ini", "settings", "profile")
		settings.legion.profile := control, Init_legion("highlights"), Legion_GUI()
	}
	Else If (check = "import")
	{
		If Legion_Parse()
			Legion_GUI()
	}
	Else If (check = "trade")
	{
		conquerors := V1Array()
		For key, val in db.legion.jewels[vars.legion.jewel]
			If (key != "_decoder")
				conquerors.Push(val.1)
		legion_trade := "{%22query%22:{%22status%22:{%22option%22:%22any%22},%22stats%22:[{%22type%22:%22count%22,%22filters%22:[{%22id%22:%22explicit.pseudo_timeless_jewel_" conquerors.1 "%22,%22value%22:{%22min%22:" vars.legion.seed ",%22max%22:" vars.legion.seed . "},%22disabled%22:false},{%22id%22:%22explicit.pseudo_timeless_jewel_" conquerors.2 "%22,%22value%22:{%22min%22:" vars.legion.seed ",%22max%22:" vars.legion.seed . "},%22disabled%22:false},{%22id%22:%22explicit.pseudo_timeless_jewel_" conquerors.3 "%22,%22value%22:{%22min%22:" vars.legion.seed ",%22max%22:" vars.legion.seed "},%22disabled%22:false}],%22value%22:{%22min%22:1}}]},%22sort%22:{%22price%22:%22asc%22}}"
		Run("https://www.pathofexile.com/trade/search/?q=" legion_trade)
		Return
	}
	Else If (control = "+5 devotion")
		Return
	Else If V1InStr(check, "font_")
	{
		While GetKeyState("LButton")
		{
			If (control = "minus") && (settings.legion.fSize > 6)
				settings.legion.fSize -= 1
			Else If (control = "reset")
				settings.legion.fSize := settings.general.fsize
			Else If (control = "plus")
				settings.legion.fSize += 1
			LLKGui.Control("text", vars.hwnd.legion.font_reset, settings.legion.fSize)
			Sleep(125)
		}
		LLK_FontDimensions(settings.legion.fSize, &height, &width), settings.legion.fWidth := width, settings.legion.fHeight := height, vars.legion.fSize_tree := ""
		ErrorLevel := EUI_Status(IniWrite, settings.legion.fSize, "ini\seed-explorer.ini", "settings", "font-size")
		Legion_GUI()
	}
	Else If V1InStr(check, "mod_")
	{
		If (vars.system.click = 1)
		{
			regex_string := "nota ^("
			ErrorLevel := !KeyWait("LButton")
			If !vars.legion.socket
				Return
			vars.legion.selection := control, Legion_GUI()
			EUI_Status(WinActivate, "ahk_group poe_window")
			ErrorLevel := !WinWaitActive("ahk_group poe_window")
			If vars.legion.nodes.HasKey(control)
				A_Clipboard := "^(" V1StrReplace(V1StrReplace(control, "ash frost and storm", "ash, frost and storm"), " ", "\s") ")"
			Else
			{
				For index, val in LLK_HasVal(vars.legion.data.3, vars.legion.decoder_invert[control],,, 1)
					If !Blank(LLK_HasVal(db.legion.sockets[vars.legion.socket].nodes, vars.legion.nodes_invert[val]))
					{
						db_clone := db.legion.notables.Clone()
						Loop Parse "mine", "`;"
							db_clone.Push(A_LoopField)
						check := Legion_CreateRegex(vars.legion.nodes_invert[val], db_clone)
						regex_string .= check ? V1StrReplace(check, " ", "\s") "|" : ""
					}
				A_Clipboard := V1SubStr(regex_string, 1, -1) ")"
			}
			SendInput("^{f}")
			Sleep(100)
			SendInput("{DEL}^{v}{Enter}")
		}
		Else If (vars.system.click = 2)
		{
			settings.legion.highlights[control] := settings.legion.highlights[control] ? 0 : 1
			ErrorLevel := EUI_Status(IniWrite, settings.legion.highlights[control], "ini\seed-explorer.ini", "highlights profile " settings.legion.profile, control)
			Legion_GUI()
		}
	}
	Else If V1InStr(check, "socket_")
		vars.legion.socket := (vars.legion.socket != control) ? control : "", vars.legion.selection := "", Legion_GUI()
	Else LLK_ToolTip("no action")
}

Legion_Close()
{
	global vars

	LLK_Overlay(vars.hwnd.legion.main, "destroy"), vars.hwnd.legion.main := "", LLK_Overlay(vars.hwnd.legion_tree.main, "destroy"), LLK_Overlay(vars.hwnd.legion.tooltip, "destroy")
}

Legion_CreateRegex(v_string, database)
{
	check := matches := ""
	If Blank(v_string) || !IsObject(database) || (StrLen(v_string) < 4)
		Return 0
	While (A_Index <= StrLen(v_string))
	{
		check := V1SubStr(v_string, 1, A_Index), matches := 0
		For index, val in database
			matches += StrMatch(val, check) ? 1 : 0
		If (matches < 2)
			Return check
	}
	Return v_string
}

Legion_GUI()
{
	global vars, settings, db
	static toggle := 0

	xAnchor := yAnchor := wAnchor := hAnchor := hwndbar := mods := text := color := ""
	vars.legion.width := settings.legion.fWidth*29, LLK_Overlay(vars.hwnd.legion.tooltip, "destroy"), vars.legion.tooltip := "", vars.legion.wait := 1
	If !IsObject(db.legion)
		DB_Load("legion")

	If !IsObject(vars.legion.nodes)
		Loop Parse vars.legion.nodes, "`,"
		{
			If (A_Index = 1)
				vars.legion.nodes := V1Map(), vars.legion.nodes_invert := V1Array()
			vars.legion.nodes[V1StrReplace(A_LoopField, "ash frost and storm", "ash, frost and storm")] := A_Index, vars.legion.nodes_invert.Push(V1StrReplace(A_LoopField, "ash frost and storm", "ash, frost and storm"))
		}
	toggle := !toggle, v_GUI_name := "legion" toggle
	v_legion := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000 ")
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" settings.legion.fSize " cWhite", vars.system.font)
	hwnd_old := vars.hwnd.legion.main, vars.hwnd.legion := V1Map("main", v_legion, "tooltips", V1Map(), "tooltips2", V1Map())

	hwnd := LLKGui.Add(v_GUI_name, "Text", "x" settings.legion.fWidth/2 " y" settings.legion.fWidth/2 " Section ", Lang_Trans("seed_profile"))
	EUI_Position(ControlGetPos, &xAnchor, &yAnchor, &wAnchor, &hAnchor, hwnd)
	Loop 5
	{
		hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" . (settings.legion.fWidth/(A_Index = 1 ? 2 : 4)) " Border BackgroundTrans Center gLegion  w" settings.legion.fWidth*2 (A_Index = settings.legion.profile ? " cFuchsia" : ""), A_Index)
		hwndbar := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack cRed Range0-500 ", 0)
		vars.hwnd.legion["profile_" A_Index] := hwnd, vars.hwnd.legion["delbar_" A_Index] := hwndbar
	}

	file_check := !FileExist("data\global\[legion]*") ? 0 : 1
	hwnd0 := LLKGui.Add(v_GUI_name, "Text", "xs Border  BackgroundTrans gLegion_Update y+" settings.legion.fWidth/2 (file_check ? "" : " cRed"), " " (!file_check ? Lang_Trans("seed_download") : Lang_Trans("seed_update")) " ")
	hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled BackgroundBlack cGreen Range0-5 ", 0)
	vars.hwnd.legion.update := hwnd0, vars.hwnd.legion.update_bar := vars.hwnd.help_tooltips["seed-explorer_" (file_check ? "update" : "download")] := hwnd

	LLKGui.Font(v_GUI_name, "underline bold")
	LLKGui.Add(v_GUI_name, "Text", "xs y+" settings.legion.fWidth/2, Lang_Trans("seed_jewel"))
	LLKGui.Font(v_GUI_name, "norm")
	LLKGui.Add(v_GUI_name, "Text", "xs y+0", Lang_Trans("global_type") " " vars.legion.jewel)
	LLKGui.Add(v_GUI_name, "Text", "xs y+0", Lang_Trans("seed_seed") " " vars.legion.seed)
	LLKGui.Add(v_GUI_name, "Text", "xs y+0", Lang_Trans("seed_conqueror") " " vars.legion.leader)

	hwndimport := LLKGui.Add(v_GUI_name, "Text", "xs Center Border  gLegion", " " Lang_Trans("global_import") " ")
	hwndtrade := LLKGui.Add(v_GUI_name, "Text", "x+" settings.legion.fWidth/2 " yp Center Border  gLegion", " " Lang_Trans("seed_trade") " ")
	vars.hwnd.legion.import := vars.hwnd.help_tooltips["seed-explorer_import"] := hwndimport, vars.hwnd.legion.trade := vars.hwnd.help_tooltips["seed-explorer_trade"] := hwndtrade

	LLKGui.Font(v_GUI_name, "underline bold")
	LLKGui.Add(v_GUI_name, "Text", "xs y+" settings.legion.fWidth, Lang_Trans("seed_keystones"))
	LLKGui.Font(v_GUI_name, "norm")
	For keystone, val in db.legion.jewels[vars.legion.jewel]
		If !V1InStr(keystone, "decoder")
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs  y+0" . (val.1 = vars.legion.leader ? " cLime" : ""), keystone)
			vars.hwnd.legion.tooltips[keystone] := hwnd
		}

	If vars.legion.socket
	{
		LLKGui.Font(v_GUI_name, "underline bold")
		LLKGui.Add(v_GUI_name, "Text", "xs Section y+" settings.legion.fWidth, Lang_Trans("seed_notables"))
		LLKGui.Font(v_GUI_name, "norm")

		hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1  x+" settings.legion.fWidth/2, "HBitmap:*" vars.pics.global.help)
		vars.hwnd.help_tooltips["seed-explorer_legion notables socket"] := hwnd

		mods := V1Map()
		For index, node in db.legion.sockets[vars.legion.socket].nodes
			text := db.legion.jewels[vars.legion.jewel]["_decoder"][vars.legion.data.3[vars.legion.nodes[node]]], mods[text] := mods[text] ? mods[text] + 1 : 1
		For v_mod, count in mods
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs  gLegion" . (settings.legion.highlights[v_mod] ? " cAqua" : "") (vars.legion.selection = v_mod ? " Border" : ""), v_mod " (" count ")")
			vars.hwnd.legion["mod_" v_mod] := hwnd
			If db.legion.jewels.descriptions.HasKey(v_mod)
				vars.hwnd.legion.tooltips[v_mod] := hwnd
		}
	}

	LLKGui.Add(v_GUI_name, "Text", "x0 y0 Border BackgroundTrans w" vars.legion.width " h" vars.monitor.h - vars.legion.width + 1)
	If !vars.pics.legion.treemap
		vars.pics.legion.treemap := LLK_ImageCache("img\GUI\legion_treemap.jpg")
	hwnd := LLKGui.Add(v_GUI_name, "Pic", "xp y+-1 Border  w" vars.legion.width - 2 " h-1", "HBitmap:*" vars.pics.legion.treemap)
	vars.hwnd.legion.treemap := hwnd

	LLKGui.Add(v_GUI_name, "Text", "Section x" xAnchor + vars.legion.width " y" yAnchor, Lang_Trans("global_font") " ")
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+0 Center Border gLegion  w" settings.legion.fWidth*2, "–")
	vars.hwnd.legion.font_minus := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.legion.fWidth/4 " Center Border gLegion  w" settings.legion.fWidth*3, settings.legion.fSize)
	vars.hwnd.legion.font_reset := hwnd
	hwnd := LLKGui.Add(v_GUI_name, "Text", "ys x+" settings.legion.fWidth/4 " Center Border gLegion  w" settings.legion.fWidth*2, "+")
	vars.hwnd.legion.font_plus := hwnd

	LLKGui.Font(v_GUI_name, "underline bold")
	LLKGui.Add(v_GUI_name, "Text", "xs Section y+" settings.legion.fWidth/2, vars.legion.socket ? Lang_Trans("seed_notables", 2) : Lang_Trans("seed_notables", 3))
	LLKGui.Font(v_GUI_name, "norm")

	hwnd := LLKGui.Add(v_GUI_name, "Pic", "ys hp w-1  x+" settings.legion.fWidth/2, "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["seed-explorer_" (vars.legion.socket ? "socket" : "legion notables")] := hwnd

	If !vars.legion.socket
	{
		For index, v_mod in vars.legion.jewel_mods
		{
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs  gLegion" . (settings.legion.highlights[v_mod] ? " cAqua" : ""), v_mod)
			vars.hwnd.legion["mod_" v_mod] := hwnd
			If db.legion.jewels.descriptions.HasKey(v_mod)
				vars.hwnd.legion.tooltips[v_mod] := hwnd
		}
	}
	Else
		For index, node in db.legion.sockets[vars.legion.socket].nodes
		{
			v_mod := db.legion.jewels[vars.legion.jewel]["_decoder"][vars.legion.data.3[vars.legion.nodes[node]]]
			color := settings.legion.highlights[node] && settings.legion.highlights[v_mod] ? " cYellow" : settings.legion.highlights[node] ? " cLime" : ""
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs  gLegion" color (vars.legion.selection = node ? " Border" : ""), node)
			While vars.hwnd.legion.tooltips2.HasKey(v_mod)
				v_mod .= "_"
			vars.hwnd.legion["mod_" node] := hwnd, vars.hwnd.legion.tooltips2[v_mod] := hwnd
		}

	LLKGui.Add(v_GUI_name, "Text", "x" vars.legion.width - 1 " y0 Border BackgroundTrans w" vars.legion.width " h" vars.monitor.h)

	LLKGui.Show(v_GUI_name, "NA x10000 y10000 h" vars.monitor.h)
	If V1InStr(A_Gui, "tree")
		LLKGui.Configure(Gui_Name(vars.hwnd.legion_tree.main) ": +Owner" v_GUI_name)
	LLKGui.Show(v_GUI_name, "Hide x" vars.monitor.x " y" vars.monitor.y)
	LLK_Overlay(v_legion, "show", 0, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")
	If V1InStr(A_Gui, "tree")
		Legion_Tree()
	vars.legion.wait := 0
}

Legion_Hover()
{
	global vars, settings, db
	static v_tooltip := ""

	y := h := check := parse := ""
	If vars.legion.wait
		Return

	If !IsObject(db.legion)
		DB_Load("legion")

	EUI_Position(ControlGetPos, , &y, , &h, vars.general.cMouse)
	check := LLK_HasVal(vars.hwnd.legion.tooltips, vars.general.cMouse), check2 := !check ? V1StrReplace(LLK_HasVal(vars.hwnd.legion.tooltips2, vars.general.cMouse), "_") : "0"
	If (vars.general.cMouse = vars.hwnd.legion.treemap) && !WinExist("ahk_id " vars.hwnd.legion_tree.main)
		Legion_Tree()
	Else If WinExist("ahk_id " vars.hwnd.legion_tree.main) && (vars.general.wMouse != vars.hwnd.legion_tree.main)
		LLK_Overlay(vars.hwnd.legion_tree.main, "destroy")

	If vars.general.cMouse && (check || check2) && (vars.legion.tooltip != check) && (vars.legion.tooltip != check2)
	{
		v_tooltip := LLKGui.New("legion_tooltip", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border +E0x20 +E0x02000000 +E0x00080000 ")
		LLKGui.Color("legion_tooltip", 202020)
		LLKGui.Margin("legion_tooltip", 0, 0)
		LLKGui.Font("legion_tooltip", "s" settings.legion.fSize " cWhite", vars.system.font)
		vars.hwnd.legion.tooltip := v_tooltip, parse := db.legion.jewels.descriptions[check ? check : check2] ? db.legion.jewels.descriptions[check ? check : check2].Clone() : V1Array()
		If check2
			parse.0 := "result:`n" check2
		For index, text in parse
			LLKGui.Add("legion_tooltip", "Text", (A_Index = 1 ? "" : "xs y+0") " Center Border w" settings.legion.fWidth*29 - 2, text)
		vars.legion.tooltip := check ? check : check2
		LLKGui.Show("legion_tooltip", "NA x" . (vars.general.xMouse - vars.monitor.x < vars.legion.width ? vars.monitor.x : vars.monitor.x + vars.legion.width - 1) " y" y + h + 1)
		LLK_Overlay(v_tooltip, "show",, "legion_tooltip")
	}
	Else If !check && !check2 && vars.legion.tooltip
	{
		vars.legion.tooltip := ""
		LLKGui.Destroy("legion_tooltip")
	}
}

Legion_Parse()
{
	global vars, settings, db

	check := seed := ""
	leaders := vars.lang.seed_conquerors, item := vars.omnikey.item
	jewels := V1Array("glorious vanity", "lethal pride", "brutal restraint", "militant faith", "elegant hubris", "heroic tragedy"), vars.legion.selection := ""

	For index, val in jewels
		For index1, val1 in vars.lang["seed_" val]
			If V1InStr(A_Clipboard, val1 "(")
				vars.legion.jewel := val, vars.legion.leader := val1, check := 1

	If !check
	{
		LLK_ToolTip(Lang_Trans("lvltracker_importerror", 2), 1.5,,,, "red")
		Return 0
	}

	Loop Parse A_Clipboard, "`n", "`r"
	{
		If !V1InStr(A_LoopField, vars.legion.leader)
			Continue
		Loop Parse A_LoopField
		{
			seed .= IsNumber(A_LoopField) ? A_LoopField : ""
			If seed && !IsNumber(A_LoopField)
				Break 2
		}
	}

	vars.legion.seed := seed, vars.legion.jewel_number := LLK_HasVal(jewels, vars.legion.jewel) ;the url for vilsol's calculator uses numbers to specify the jewel-type
	Return
}

Legion_Tree()
{
	global vars, settings, db
	static toggle := 0

	width := fHeight := fWidth := hAqua := hYellow := mods := v_mod := text := ""
	vars.legion.wait := 1
	If !vars.legion.fSize_tree
		vars.legion.fSize_tree := LLK_FontSizeGet(vars.legion.width/20, &width), LLK_FontDimensions(vars.legion.fSize_tree, &fHeight, &fWidth), vars.legion.fWidth_tree := fWidth, vars.legion.fHeight_tree := fHeight

	If !IsObject(db.legion)
		DB_Load("legion")

	toggle := !toggle, v_GUI_name := "tree" toggle
	tree := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000  +Owner" Gui_Name(vars.hwnd.legion.main))
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Font(v_GUI_name, "s" vars.legion.fSize_tree " cWhite bold", vars.system.font)
	hwnd_old := vars.hwnd.legion_tree.main, vars.hwnd.legion_tree := V1Map("main", tree)

	hwnd := LLKGui.Add(v_GUI_name, "Pic", "x" settings.legion.fWidth//2 " y" settings.legion.fWidth//2 "  h" settings.legion.fHeight " w-1", "HBitmap:*" vars.pics.global.help)
	vars.hwnd.help_tooltips["seed-explorer_tree"] := hwnd

	For socket, val in db.legion.sockets
	{
		hAqua := 0, hYellow := 0, mods := V1Map()
		For index, node in db.legion.sockets[socket].nodes
			v_mod := db.legion.jewels[vars.legion.jewel]["_decoder"][vars.legion.data.3[vars.legion.nodes[node]]], hYellow += settings.legion.highlights[node] && settings.legion.highlights[v_mod] ? 1 : 0
		For index, node in db.legion.sockets[socket].nodes
			text := db.legion.jewels[vars.legion.jewel]["_decoder"][vars.legion.data.3[vars.legion.nodes[node]]], mods[text] := mods[text] ? mods[text] + 1 : 1
		For v_mod, count in mods
			hAqua += settings.legion.highlights[v_mod] ? count : 0
		LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Center cYellow w" vars.legion.fHeight_tree*1.8 " x" val.x * vars.legion.width*2 " y" val.y * vars.legion.width*2, hYellow ? hYellow : "")
		LLKGui.Add(v_GUI_name, "Text", "BackgroundTrans Center cAqua w" vars.legion.fHeight_tree*1.8 " x" val.x * vars.legion.width*2 " y+-" vars.legion.fHeight_tree*0.2, hAqua ? hAqua : "")
		If !vars.pics.legion.socket1
			vars.pics.legion.socket1 := LLK_ImageCache("img\GUI\legion_socket1.jpg"), vars.pics.legion.socket0 := LLK_ImageCache("img\GUI\legion_socket0.jpg")
		hwnd := LLKGui.Add(v_GUI_name, "Pic", "BackgroundTrans gLegion  h" vars.legion.fHeight_tree*1.8 " w-1 x" val.x * vars.legion.width*2 " y" val.y * vars.legion.width*2, "HBitmap:*" vars.pics.legion["socket" (socket = vars.legion.socket ? 1 : 0)])
		vars.hwnd.legion_tree["socket_" socket] := hwnd
	}
	If !vars.pics.legion.treemap
		vars.pics.legion.treemap := LLK_ImageCache("img\GUI\legion_treemap.jpg")
	hwnd := LLKGui.Add(v_GUI_name, "Pic", "x0 y0 Border  w" vars.legion.width*2 - 3 " h-1", "HBitmap:*" vars.pics.legion.treemap)
	vars.hwnd.legion_tree.map := hwnd
	LLKGui.Show(v_GUI_name, "NA x" vars.monitor.x " y" vars.monitor.y + vars.monitor.h - vars.legion.width*2)
	LLK_Overlay(tree, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy"), vars.legion.wait := 0
	LLKGui.Configure(v_GUI_name ": -Owner")
}

Legion_Update()
{
	global vars, settings

	count := version_check := update := ErrorLevel := v_error := ""
	jewels := V1Array("glorious vanity", "lethal pride", "brutal restraint", "militant faith", "elegant hubris")
	For index, val in jewels
		If FileExist("data\global\[legion] " val ".csv")
			count := !count ? 1 : count + 1

	Try version_check := HTTPtoVar("https://raw.githubusercontent.com/Lailloken/Exile-UI/" (settings.general.dev_env ? "dev" : "main") "/data/global/%5Blegion%5D%20version.txt")
	If Blank(version_check) || V1InStr(version_check, "404: not found")
	{
		LLK_ToolTip(Lang_Trans("global_error") ": version-check", 2,,,, "Red")
		Return
	}
	version_online := V1StrReplace(V1StrReplace(version_check, "`n"), "`r")

	If (count = 5)
	{
		update := (version_online > settings.legion.version) ? 1 : 0
		If !update
			LLK_ToolTip(Lang_Trans("seed_uptodate"),,,,, "Lime")
	}

	If (count != 5) || update
	{
		LLK_ToolTip("downloading...", 0,,, "legion_update", "Lime")
		LLKGui.Control("+cGreen", vars.hwnd.legion.update_bar)
		LLKGui.Control("movedraw", vars.hwnd.legion.update_bar)
		LLKGui.Control("", vars.hwnd.legion.update_bar, 0)
		For index, val in jewels
		{
			ErrorLevel := EUI_Status(Download, "https://raw.githubusercontent.com/Lailloken/Exile-UI/" (settings.general.dev_env ? "dev" : "main") "/data/global/%5Blegion%5D%20" V1StrReplace(val, " ", "%20") ".csv", "data\global\[legion] " val ".csv")
			If ErrorLevel
			{
				v_error := 1
				LLKGui.Control("+cRed", vars.hwnd.legion.update_bar)
				LLKGui.Control("movedraw", vars.hwnd.legion.update_bar)
				Break
			}
			Else LLKGui.Control("", vars.hwnd.legion.update_bar, index)
		}
		LLK_Overlay(vars.hwnd.tooltip_legion_update, "destroy")
		If !v_error
		{
			ErrorLevel := EUI_Status(IniWrite, (settings.legion.version := version_online), "ini\seed-explorer.ini", "settings", "version")
			vars.legion := V1Map(), Legion_Parse(), Legion_GUI(), LLK_ToolTip(Lang_Trans("global_success"), 1,,,, "Lime")
		}
		Else LLK_ToolTip(Lang_Trans("global_error"), 2,,, "Red")
	}
}
