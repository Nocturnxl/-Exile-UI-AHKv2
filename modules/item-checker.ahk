Init_iteminfo()
{
	global vars, settings, db, Json

	ErrorLevel := check := check1 := height := width := ini2 := category := v_class := ""
	hwnd := ""
	If !FileExist("ini" vars.poe_version "\item-checker.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\item-checker.ini", "settings")
	If !FileExist("ini" vars.poe_version "\item-checker gear.ini")
		ErrorLevel := EUI_Status(IniWrite, "", "ini" vars.poe_version "\item-checker gear.ini", "amulet")

	settings.iteminfo := V1Map(), ini := IniBatchRead("ini" vars.poe_version "\item-checker.ini")
	settings.iteminfo.profile := !Blank(check := ini.settings["current profile"]) ? check : 1
	settings.iteminfo.modrolls := !Blank(check := ini.settings["hide roll-ranges"]) ? check : 0
	settings.iteminfo.trigger := !Blank(check := ini.settings["enable wisdom-scroll trigger"]) ? check : 0
	;settings.iteminfo.ilvl := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["enable item-levels"]) ? check : 0
	settings.iteminfo.itembase := !Blank(check := ini.settings["enable base-info"]) ? check : (vars.poe_version ? 0 : 1)
	settings.iteminfo.override := !Blank(check := ini.settings["enable blacklist-override"]) ? check : 1
	settings.iteminfo.compare := (settings.general.lang_client != "english") || vars.poe_version ? 0 : !Blank(check := ini.settings["enable gear-tracking"]) ? check : 0
	settings.iteminfo.activation := !Blank(check := ini.settings.activation) ? check : "toggle"
	;settings.iteminfo.bars_tier := !Blank(check := ini.settings["tier bars"]) ? check : 1
	settings.iteminfo.roll_range := !Blank(check := ini.settings["roll range"]) ? check : ((check1 := ini.settings["tier bars"]) ? check1 : 1)
	settings.iteminfo.qual_scaling := !Blank(check := ini.settings["quality scaling"]) ? check : 0
	settings.iteminfo.affixinfo := !Blank(check := ini.settings["affix-info"]) ? (!vars.poe_version && check = 2 ? 0 : check) : (!vars.poe_version && ini.settings["enable item-levels"] ? 0 : 1)

	settings.iteminfo.rules := V1Map()
	;settings.iteminfo.rules.res_weapons := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["weapon res override"]) ? check : 0
	settings.iteminfo.rules.res := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["res override"]) ? check : 0
	settings.iteminfo.rules.spells := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["spells override"]) ? check : 0
	settings.iteminfo.rules.attacks := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["attacks override"]) ? check : 0
	settings.iteminfo.rules.hitgain := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["lifemana gain override"]) ? check : 0
	settings.iteminfo.rules.crit := (settings.general.lang_client != "english") ? 0 : !Blank(check := ini.settings["crit override"]) ? check : 0
	settings.iteminfo.Delete("rules")

	settings.iteminfo.fSize := !Blank(check := ini.settings["font-size"]) ? check : settings.general.fSize
	LLK_FontDimensions(settings.iteminfo.fSize, &height, &width), settings.iteminfo.fWidth := width, settings.iteminfo.fHeight := height

	settings.iteminfo.dColors_marking := V1Array("00FF00", "990000", "00FFFF", "FF00FF")
	settings.iteminfo.dColors_tier := V1Array("00FF00", "006600", "FFFF00", "FF8000", "FF3333", "990000", "00FFFF"), settings.iteminfo.dColors_tier[0] := "3399ff"
	settings.iteminfo.colors_tier := V1Array(), settings.iteminfo.colors_ilvl := V1Array(), settings.iteminfo.colors_marking := V1Array()
	settings.iteminfo.dColors_ilvl := V1Array("FFFFFF", "00FF00", "006600", "FFFF00", "FF8000", "FF3333", "990000", "FF00FF")
	settings.iteminfo.ilevels := V1Array("80", "70", "60", "50", "40", "30", "20", "10")

	Loop 5
		settings.iteminfo["profile_name" A_Index] := ini.settings["profile " A_Index " name"]

	Loop 8 ;load custom colors
	{
		settings.iteminfo.colors_tier[A_Index - 1] := !Blank(check := ini.UI[(A_Index = 8) ? "fractured" : "tier " A_Index - 1]) ? check : settings.iteminfo.dColors_tier[A_Index - 1]
		settings.iteminfo.colors_ilvl[A_Index] := !Blank(check := ini.UI["ilvl tier " A_Index]) ? check : settings.iteminfo.dColors_ilvl[A_Index]
	}
	For index, val in V1Array("desired", "undesired", "desired class", "undesired class")
		settings.iteminfo.colors_marking[index] := !Blank(check := ini.UI[val " highlighting"]) ? check : settings.iteminfo.dColors_marking[index]

	If !IsObject(vars.iteminfo) ;only do this when the function is called for the very first time (i.e. at startup) ;this function is used whenever major features are toggled on/off
	{
		vars.iteminfo := V1Map("UI", V1Map(), "compare", V1Map())
		vars.iteminfo.compare.slots := V1Map("mainhand", V1Map(), "offhand", V1Map(), "helmet", V1Map(), "body", V1Map(), "amulet", V1Map(), "ring1", V1Map(), "ring2", V1Map(), "belt", V1Map(), "gloves", V1Map(), "boots", V1Map())
		vars.hwnd.iteminfo := V1Map(), ini2 := IniBatchRead("ini" vars.poe_version "\item-checker gear.ini")

		For key in vars.iteminfo.compare.slots ;load gear from ini
			vars.iteminfo.compare.slots[key].equipped := !Blank(check := ini2[key]) ? check.Clone() : "empty"
	}

	vars.iteminfo.highlight := V1Map("global", V1Map()), vars.iteminfo.blacklist := V1Map("global", V1Map())

	For key, val in ini["highlighting " settings.iteminfo.profile]
	{
		If !V1InStr(key, "highlight") && !V1InStr(key, "blacklist")
		{
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, key) ;delete buggy key in ini-file
			Continue
		}
		category := V1InStr(key, "highlight") ? "highlight" : "blacklist"
		v_class := V1InStr(key, " ") ? V1SubStr(key, V1InStr(key, " ") + 1) : "global"
		If !IsObject(vars.iteminfo[category][v_class])
			vars.iteminfo[category][v_class] := V1Map()
		Loop Parse val, "|"
		{
			If !A_LoopField
				continue
			vars.iteminfo[category][v_class][A_LoopField] := 1
		}
	}

	vars.iteminfo.inverted_mods := V1Map()
	Loop Parse ini["inverted mods"].invert, "|", A_Space
	{
		If Blank(A_LoopField)
			Continue
		vars.iteminfo.inverted_mods[A_LoopField] := 1
	}

	If settings.iteminfo.compare
		settings.iteminfo.itembase := 0
	Else Return

	vars.iteminfo.compare.xBase := vars.client.h* (443/720) - 1 ;x-coordinate in client that approximates the left edge of the inventory
	vars.iteminfo.compare.dButton := vars.client.h*(1/18)/3, vars.hwnd.iteminfo_comparison := V1Map()
	coords := V1Map("mainhand", V1Array(1/16, 1/9, 5/48, 1/5), "offhand", V1Array(107/240, 1/9, 5/48, 1/5), "helmet", V1Array(23/90, 7/72, 5/48, 5/48), "body", V1Array(23/90, 5/24, 5/48, 11/72), "amulet", V1Array(3/8, 7/36, 1/18, 1/18) , "ring1", V1Array(11/60, 23/90, 1/18, 1/18), "ring2", V1Array(3/8, 23/90, 1/18, 1/18), "belt", V1Array(23/90, 35/96, 5/48, 1/18), "gloves", V1Array(13/96, 91/288, 5/48, 5/48), "boots", V1Array(3/8, 91/288, 5/48, 5/48))
	For key in vars.iteminfo.compare.slots ;load/update gear-update buttons used for tracking equipped items
	{
		vars.iteminfo.compare.slots[key].x := vars.client.h * coords[key].1, vars.iteminfo.compare.slots[key].y := vars.client.h * coords[key].2
		vars.iteminfo.compare.slots[key].w := vars.client.h * coords[key].3, vars.iteminfo.compare.slots[key].h := vars.client.h * coords[key].4

		hwnd := LLKGui.New("iteminfo_button_" key, "-DPIScale +LastFound +AlwaysOnTop +ToolWindow -Caption ")
		LLKGui.Margin("iteminfo_button_" key, 0, 0)
		If !vars.pics.iteminfo.refresh
			vars.pics.iteminfo.refresh := LLK_ImageCache("img\GUI\refresh.png")
		LLKGui.Add("iteminfo_button_" key, "Picture", "BackgroundTrans w" vars.iteminfo.compare.dButton " h-1", "HBitmap:*" vars.pics.iteminfo.refresh)
		LLKGui.Show("iteminfo_button_" key, "Hide x" vars.client.x + vars.client.w - vars.iteminfo.compare.xBase + vars.iteminfo.compare.slots[key].x " y" vars.client.y + vars.iteminfo.compare.slots[key].y)
		vars.hwnd.iteminfo_comparison[key] := hwnd
		LLK_Overlay(hwnd, "hide",, "iteminfo_button_" key)

		;the box drawn by x1, x2, y1, and y2 is the area of a given inventory gear-slot and serves as a reference-point for clicks
		vars.iteminfo.compare.slots[key].x1 := vars.client.x + vars.client.w - vars.iteminfo.compare.xBase + vars.iteminfo.compare.slots[key].x
		vars.iteminfo.compare.slots[key].x2 := vars.client.x + vars.client.w - 1 - vars.iteminfo.compare.xBase + vars.iteminfo.compare.slots[key].x + vars.iteminfo.compare.slots[key].w
		vars.iteminfo.compare.slots[key].y1 := vars.client.y + vars.iteminfo.compare.slots[key].y
		vars.iteminfo.compare.slots[key].y2 := vars.client.y + vars.iteminfo.compare.slots[key].y - 1 + vars.iteminfo.compare.slots[key].h
	}
}

Iteminfo(refresh := 0) ; refresh: 1 to refresh it normally, 2 for clipboard parsing only (omni-key)
{
	global vars, settings, db

	hwnd := text_x := text_y := text_w := text_h := xPos := yPos := item := ""
	outer := clipboard_copy := ErrorLevel := prefix := suffix := ""
	A_Clipboard := V1StrReplace(A_Clipboard, Lang_Trans("items_unequippable") "`r`n--------`r`n") ;remove "you cannot use this item" line (removing it also enables craft of exile for such items)
	UI := vars.iteminfo.UI ;short-cut variable
	If !UI.wSegment ;width of a 'segment' (tooltip is made out of x segments) ;examples: dps-cells represent this width, the (un)desired rectangle represents a quarter of this width, icons one half
	{
		LLKGui.New("itemchecker_width", "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border") ;create a dummy GUI and get the height of texts with the current font-size
		LLKGui.Margin("itemchecker_width", 0, 0)
		LLKGui.Color("itemchecker_width", "Black")
		LLKGui.Font("itemchecker_width", "cWhite s" settings.iteminfo.fSize, vars.system.font)
		hwnd := LLKGui.Add("itemchecker_width", "Text", "Border ", "77777")
		LLKGui.GetPos(hwnd, &text_x, &text_y, &text_w, &text_h)

		While Mod(text_h, 4) ;increase the height until it's divisible by 4
			text_h += 1
		UI.wSegment := text_h*2 ;one width-unit is height*2
		UI.hSegment := text_h ;it's important to manually apply this height to text-panels so that half-width cells are square (e.g. cells with icons)
		LLKGui.Destroy("itemchecker_width")
	}
	UI.segments := 10 ;number of segments the tooltip is made of, i.e. the tooltip is 10 standardized widths wide
	UI.hDivider := UI.hSegment//9 ;thickness of the dividing lines between implicits, prefixes, suffixes, etc.

	If !IsObject(db.item_bases)
		DB_Load("item_bases")

	If (refresh = 1) ;refresh tooltip after changing settings in the menu, i.e. use the previously omni-clicked item's info and redraw the tooltip with new settings
	{
		If !vars.iteminfo.clipboard
			Return

		If WinExist("ahk_id " vars.hwnd.iteminfo.main)
		{
			EUI_Position(WinGetPos, &xPos, &yPos, , , "ahk_id " vars.hwnd.iteminfo.main)
			UI.xPos := xPos, UI.yPos := yPos
		}
		Else If V1InStr(A_Gui, "settings_menu")
			UI.xPos := vars.general.xMouse, UI.yPos := vars.general.yMouse + vars.monitor.h/100
	}
	Else UI.xPos := "", UI.yPos := "", vars[(refresh = 2) ? "omnikey" : "iteminfo"].clipboard := V1StrReplace(V1StrReplace(V1StrReplace(V1StrReplace(A_Clipboard, " (unmet)"), "maelström", "maelstrom"), " — " Lang_Trans("items_unscalable")), "&", "&&"), vars[(refresh = 2) ? "omnikey" : "iteminfo"].item := V1Map()

	clip := vars[(refresh = 2) ? "omnikey" : "iteminfo"].clipboard, item := vars[(refresh = 2) ? "omnikey" : "iteminfo"].item ;short-cut variables
	Loop 1 ; (!vars.poe_version && refresh = 2 && settings.general.lang_client != "english") ? 2 : 1
	{
		If (A_Index = 2)
		{
			outer := 2, clipboard_copy := A_Clipboard, A_Clipboard := ""
			SendInput("^{c}")
			ErrorLevel := !ClipWait(0.1)
			If V1InStr(A_Clipboard, "{")
				Break
		}
		Loop Parse (refresh = 2 && outer = 2) ? A_Clipboard : clip, "`n", "`r" ;store item's class, rarity, name, and base-type
		{
			If (refresh = 2 && outer = 2)
			{
				If (A_Index = 3)
					item.name_copy := A_LoopField
				If (A_Index = 4 && !V1InStr(A_LoopField, "---"))
					item.itembase_copy := A_LoopField
				Continue
			}
			If V1InStr(A_LoopField, "---") && (item.name != Lang_Trans("items_merc_warrant")) || (item.name = Lang_Trans("items_merc_warrant")) && (A_Index = 6)
				Break
			If V1InStr(A_LoopField, Lang_Trans("items_class"), 1)
				item.class_copy := item.class := V1StrReplace(A_LoopField, Lang_Trans("items_class") " ") ;StrReplace(StrReplace(A_LoopField, "item class: "), " ", "_")
			If V1InStr(A_LoopField, Lang_Trans("items_rarity"), 1)
				item.rarity := V1StrReplace(A_LoopField, Lang_Trans("items_rarity") " ")
			If (A_Index = 3) || !item.class && (A_Index = 2)
				item.name := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, "exceptional "), "superior "), "synthesised ") ;remove 'superior' and 'synthesised' from the name
			If (A_Index = 4) || !item.class && (A_Index = 3)
				item.itembase := V1StrReplace(A_LoopField, "synthesised ") ;remove 'synthesised' from the base-type
			If (A_Index = 5) && (item.name = Lang_Trans("items_merc_warrant"))
				item.name := A_LoopField, item.itembase := Lang_Trans("items_merc_warrant")
		}
	}

	If (settings.general.lang_client = "english")
		item.name_copy := item.name, item.itembase_copy := item.itembase
	item.unid := V1InStr(clip, "`r`n" Lang_Trans("items_unidentified") "`r`n") ? 1 : 0, A_Clipboard := clipboard_copy ? clipboard_copy : A_Clipboard
	Loop Parse "name,itembase", "`,"
	{
		While (V1SubStr(item[A_LoopField], 1, 1) = " ")
			item[A_LoopField] := V1SubStr(item[A_LoopField], 2)
		While ((V1SubStr(item[A_LoopField], 0) = " "))
			item[A_LoopField] := V1SubStr(item[A_LoopField], 1, -1)
	}

	If V1InStr(clip, Lang_Trans("items_quality") . " +")
		item.quality := V1SubStr(clip, V1InStr(clip, Lang_Trans("items_quality") . " +") + StrLen(Lang_Trans("items_quality") . " +")), item.quality := V1SubStr(item.quality, 1, V1InStr(item.quality, "%") - 1)
	Else If V1InStr(clip, Lang_Trans("items_quality2"))
		item.quality := V1SubStr(clip, V1InStr(clip, Lang_Trans("items_quality2"))), item.quality := V1SubStr(item.quality, V1InStr(item.quality, "+") + 1), item.quality := V1SubStr(item.quality, 1, V1InStr(item.quality, "%") - 1)

	If !item.itembase ;if base-type couldn't be directly determined from the first lines, derive it from the item's characteristics or database
	{
		If item.unid || (item.rarity = Lang_Trans("items_normal")) ;unid and normal items = name is also base-type
			item.itembase := item.name
		Else If (settings.general.lang_client = "english") && (item.rarity = "magic")
		{
			Loop Parse vars[(refresh = 2) ? "omnikey" : "iteminfo"].clipboard, "`n", "`r"
			{
				If !V1RegExMatch(A_LoopField, "i)\{\s(master.crafted.|fractured.)*(prefix|suffix)")
					Continue
				If V1InStr(A_LoopField, "Prefix")
					prefix := V1SubStr(A_LoopField, V1InStr(A_LoopField, "`"") + 1), prefix := V1SubStr(prefix, 1, V1InStr(prefix, "`"") - 1) . " "
				Else If V1InStr(A_LoopField, "Suffix")
					suffix := V1SubStr(A_LoopField, V1InStr(A_LoopField, "`"") + 1), suffix := " " . V1SubStr(suffix, 1, V1InStr(suffix, "`"") - 1)
			}
			item.itembase := V1StrReplace(V1StrReplace(item.name, prefix), suffix)
		}
		Else If vars.poe_version && V1InStr(item.name, Lang_Trans("items_waystone"))
			item.itembase := Lang_Trans("items_waystone")
		Else
			For key in db.item_bases["_bases"]
				If V1InStr(item.name, " " key, 1) || V1InStr(item.name, key " ", 1)
					item.itembase := (StrLen(key) > StrLen(item.itembase)) ? key : item.itembase
	}

	If V1InStr(item.itembase, Lang_Trans("items_waystone"))
		item.itembase := Lang_Trans("items_waystone")

	If !vars.poe_version && (settings.general.lang_client != "english") && item.itembase ;try to get the English item-class on non-English clients (via base-item database)
		item.class := db.item_bases._classes[db.item_bases._bases[item.itembase]]

	If vars.poe_version && (settings.general.lang_client != "english") && item.class
	{
		item.class_loc := item.class
		For key, v_array in vars.lang
			If !V1InStr(key, "items_class_")
				Continue
			Else If LLK_HasVal(v_array, item.class)
			{
				item.class := V1StrReplace(key, "items_class_")
				Break
			}
	}

	For key, val in vars.lang ;get the English item-class for certain items that are not included in the database, e.g. heist items (via lang_XYZ)
		If LLK_PatternMatch(key, "items_", V1Array("heist")) && !Blank(LLK_HasVal(val, item.class_copy))
			item.class := LLK_StringCase(V1StrReplace(key, "items_"),, 1)

	If V1InStr(item.name, "cluster jewel") || V1InStr(item.itembase, "cluster jewel")
		item.class := "Cluster Jewels" ;override cluster jewels' item-class

	If (refresh = 2)
		Return

	If !vars.poe_version && !db.item_bases.HasKey(item.class) || (item.itembase = "Timeless Jewel") || vars.poe_version && !vars.omnikey.poedb[item.class]
	{
		LLK_ToolTip(Lang_Trans("ms_item-info") ":`n" Lang_Trans("iteminfo_unsupported"), 2,,,, "red"), LLK_Overlay(vars.hwnd.iteminfo.main, "destroy")
		Return
	}

	If vars.poe_version
	{
		Iteminfo_Stats2()
		Iteminfo_Mods2()
	}
	Else
	{
		Iteminfo_Stats() ;calculate data related to base-stats (defenses)
		Iteminfo_Mods() ;parse item's mods
	}
	Iteminfo_GUI() ;use parsed data to build the tooltip
}

Iteminfo_Stats()
{
	global vars, settings, db
	__dynamic := V1Map()
	variation := block := class_best_combined := base_best_block := class_best_block := item_block_rel := natural_defense_stat := defense_flat := ""
	stat_value := stat_augmented := v_number := text := v_string := defense_roll := item_combined_rel := phys_dmg := ""
	pdps := ele_dmg := edps0 := chaos_dmg := cdps := speed := edps2 := edps3 := ""
	edps1 := ""
	clip := vars.iteminfo.clipboard, item := vars.iteminfo.item ;short-cut variables
	vars.iteminfo.item.defenses := V1Map() ;store item's defensive stats for item-comparison feature
	defenses := vars.iteminfo.item.defenses ;short-cut variable
	Loop Parse clip, "`n", "`r" ;get the raw defense values and store them
	{
		If V1InStr(A_LoopField, Lang_Trans("items_armour"))
			defenses.armor := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		If V1InStr(A_LoopField, Lang_Trans("items_evasion"))
			defenses.evasion := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		If V1InStr(A_LoopField, Lang_Trans("items_energy"))
			defenses.energy := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		If V1InStr(A_LoopField, Lang_Trans("items_ward"))
			defenses.ward := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		If V1InStr(A_LoopField, Lang_Trans("items_requirements"))
			break
	}

	If V1InStr(clip, Lang_Trans("items_aps")) ;get the broad item-type (this influences which info will be included in the tooltip, e.g. dps, defense-comparisons, anoints, etc.)
		item.type := "attack"
	Else If defenses.armor || defenses.evasion || defenses.energy || defenses.ward
		item.type := "defense"
	Else If V1InStr("rings,belts,amulets,", item.class) || V1InStr(item.class, "jewels")
		item.type := "jewelry"
	Else item.type := ""

	base_best_combined := item_combined := 0
	item.ilvl_max := "86", item.stats := V1Map() ;list of stats that will later be listed in the optional base-info area of the tooltip
	If !IsObject(db.item_bases)
		DB_Load("item_bases")

	For v_class, class_val in db.item_bases ;parse through the item-databases to get relevant information
	{
		If !item.itembase && !V1InStr(item.class, "heist") || !(settings.iteminfo.itembase || settings.iteminfo.affixinfo = 2)
			Break
		If (item.class = v_class)
		{
			item.ilvl_max := class_val.HasKey("_ilvl_max") ? class_val["_ilvl_max"] : item.ilvl_max ;get class-specific max ilvl, e.g. gloves = 85
			If (item.itembase = "two-toned boots") ;get the correct variation of two-toned boots
				Loop Parse "armor,evasion,energy", "`,"
					If defenses[A_LoopField]
						variation .= (variation ? "/" : "") . V1StrReplace(A_LoopField, "armor", "armour")

			For subtype, subtype_val in class_val ;parse through the sub-types within the class, e.g. armour/evasion
			{
				If (item.itembase = "two-toned boots") && (subtype != variation)
					Continue

				If (subtype = item.itembase) || subtype_val.HasKey(item.itembase)
				{
					item.ilvl_max := subtype_val.HasKey("_ilvl_max") ? subtype_val["_ilvl_max"] : item.ilvl_max ;get sub-type-specific max ilvl, e.g. cluster jewels = 84
					If (item.type = "defense") ;get defense-stats (min/max values, combined, block)
					{
						item.tags := subtype_val[item.itembase]._tags.Clone()
						For defense_stat, defense_value in subtype_val[item.itembase]
						{
							If V1InStr(defense_stat, "tag")
								Continue
							If (defense_stat = "block")
							{
								block := 1
								continue
							}
							__dynamic["base_min_" defense_stat] := V1SubStr(defense_value, 1, V1InStr(defense_value, "-") - 1)
							__dynamic["base_best_" defense_stat] := V1SubStr(defense_value, V1InStr(defense_value, "-") + 1)
							base_best_combined += V1SubStr(defense_value, V1InStr(defense_value, "-") + 1)
							__dynamic["class_best_" defense_stat] := class_val[defense_stat]._best
							class_best_combined := subtype_val._best
							item.stats[defense_stat] := V1Map("base_min", __dynamic["base_min_" defense_stat], "base_best", __dynamic["base_best_" defense_stat], "class_best", __dynamic["class_best_" defense_stat])
						}
						If (item.stats.Count() = 2) ;if item has two types of defenses, also include combined stats (this will not be done for triple-defense items)
							item.stats.combined := V1Map("base_best", base_best_combined, "class_best", class_best_combined)
						If block ;include block stats for shields
						{
							base_best_block := subtype_val[item.itembase].block
							class_best_block := class_val._best
							item_block_rel := Format("{:0.0f}", base_best_block/class_best_block*100)
							item.stats.block := V1Map("base_best", base_best_block, "class_best", class_best_block, "relative", item_block_rel)
						}
					}
					Else item.tags := subtype_val._tags.Clone()

					If (item.type = "attack") ;get offense-stats (avg. flat phys, speed, crit)
					{
						For attack_stat, attack_value in subtype_val
						{
							If V1InStr(attack_stat, "_")
								Continue
							__dynamic["base_best_" attack_stat] := attack_value
							__dynamic["class_best_" attack_stat] := class_val._best[attack_stat]
							__dynamic["item_" attack_stat "_rel"] := Format("{:0.0f}", __dynamic["base_best_" attack_stat]/__dynamic["class_best_" attack_stat]*100)
							item.stats[attack_stat] := V1Map("base_best", __dynamic["base_best_" attack_stat], "class_best", __dynamic["class_best_" attack_stat], "relative", __dynamic["item_" attack_stat "_rel"])
						}
					}

					If (item.type = "defense") ;pick one base defense-stat to calculate the raw base-percentile of the item
					{
						natural_defense_stat := item.stats.HasKey("armour") ? "armour" : item.stats.HasKey("evasion") ? "evasion" : item.stats.HasKey("energy") ? "energy" : "ward"
						defense_flat := 0
					}
					Break
				}
			}
		}
	}
	item_quality := defense_increased := 0

	Loop Parse clip, "`n", "`r" ;parse quality and defense-stats
	{
		If V1InStr(A_LoopField, Lang_Trans("items_quality"))
			item_quality := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 3), " (augmented)"), item_quality := V1StrReplace(item_quality, "%")
		If V1InStr(A_LoopField, Lang_Trans("items_" natural_defense_stat))
		{
			stat_value := V1StrReplace(A_LoopField, " (augmented)"), stat_value := V1SubStr(stat_value, V1InStr(stat_value, ":") + 2) ;stat-value as is (may include increases and flat added)
			stat_augmented := V1InStr(A_LoopField, " (augmented)") ? 1 : 0 ;is value altered by quality or modifiers?
		}
	}

	If (item.type = "defense") && IsNumber(stat_value) && __dynamic["base_best_" natural_defense_stat] ;calculate the value of the base-percentile roll (the one that's re-rolled with sacred orbs)
	{
		If stat_augmented
		{
			If !V1InStr(clip, Lang_Trans("mods_qual_enchant")) ;check if quality actually affects defense-stat
				stat_value /= (1 + item_quality/100)
			Loop Parse V1SubStr(clip, V1InStr(clip, Lang_Trans("items_ilevel"))), "`n", "`r" ;parse flat and % increases
			{
				v_number := "", text := ""
				Loop Parse Iteminfo_ModRangeRemove(A_LoopField)
					v_number .= LLK_IsType(A_LoopField, "number") ? A_LoopField : "", text .= LLK_IsType(A_LoopField, "number") || V1InStr("()", A_LoopField) ? "" : A_LoopField
				While (V1SubStr(text, 1, 1) = " ")
					text := V1SubStr(text, 2)
				While (V1SubStr(text, 0) = " ")
					text := V1SubStr(text, 1, -1)

				For key, val in vars.lang
				{
					If !V1InStr(key, "mods_" natural_defense_stat)
						Continue
					v_string := ""
					For index, val1 in val
						v_string .= val1
					If (v_string = text)
					{
						If V1InStr(key, "_flat")
							defense_flat += v_number
						Else If V1InStr(key, "_%")
							defense_increased += v_number
					}
				}
			}
			defense_increased := Format("{:0.2f}", 1 + defense_increased/100) ;factor by which defense-stat is increased, e.g. 1.2x
			stat_value := Format("{:0.0f}", stat_value / defense_increased) ;divide stat-value by factor to get value without % increases
			stat_value -= defense_flat ;subtract flat increases to get base value
		}
		defense_roll := stat_value/__dynamic["base_best_" natural_defense_stat]*100 ;how close is the given base-percentile to the perfect roll (e.g. 69%), in terms of absolute values

		For key, val in item.stats
		{
			If (key = "block") || (key = "combined")
				continue
			__dynamic["item_" key] := __dynamic["base_best_" key]*defense_roll/100
			__dynamic["item_" key "_rel"] := val.relative := Format("{:0.0f}", __dynamic["item_" key]/__dynamic["class_best_" key]*100) ;how close is the given stat-keyue to the best-in-class?
			__dynamic["item_" key] := Format("{:0.0f}", __dynamic["base_best_" key]*defense_roll/100)
			If item.stats.HasKey("combined") && class_best_combined
			{
				item_combined += __dynamic["item_" key] ;combined keyue of multiple stats
				item_combined_rel := item.stats.combined.relative := Format("{:0.0f}", item_combined/class_best_combined*100) ;how close is the combined keyue to the combined best-in-class?
			}
		}
		If (__dynamic["base_min_" natural_defense_stat] = __dynamic["base_best_" natural_defense_stat])
			item.base_percent := 100
		Else item.base_percent := Format("{:0.0f}", (stat_value - __dynamic["base_min_" natural_defense_stat])/(__dynamic["base_best_" natural_defense_stat] - __dynamic["base_min_" natural_defense_stat])*100) ;base-percentile as calculated on trade
	}

	If (item.quality >= 25)
		vars.iteminfo.UI.cDivider := "ffd700" ;color of the dividing lines
	Else vars.iteminfo.UI.cDivider := V1InStr(clip, "`r`n" Lang_Trans("items_corrupted") "`r`n", 1) ? "dc0000" : V1InStr(clip, "`r`n" Lang_Trans("items_mirrored") "`r`n", 1) ? "00cccc" : "e0e0e0"

	If V1InStr(clip, Lang_Trans("items_aps")) ;calculate dps values if item is a weapon
	{
		phys_dmg := pdps := ele_dmg := __dynamic["ele_dmg1"] := __dynamic["ele_dmg2"] := __dynamic["ele_dmg3"] := edps0 := chaos_dmg := cdps := speed := 0
		Loop Parse clip, "`n", "`r"
		{
			If V1InStr(A_LoopField, Lang_Trans("items_phys_dmg"))
				phys_dmg := V1SubStr(V1StrReplace(A_LoopField, " (augmented)"), V1InStr(A_LoopField, ":") + 2)
			If V1InStr(A_LoopField, Lang_Trans("items_ele_dmg"))
			{
				ele_dmg := V1SubStr(V1StrReplace(A_LoopField, " (augmented)"), V1InStr(A_LoopField, ":") + 2)
				Loop Parse ele_dmg, "`,", A_Space
					__dynamic["ele_dmg" A_Index] := A_LoopField
			}
			If V1InStr(A_LoopField, Lang_Trans("items_chaos_dmg"))
				chaos_dmg := V1SubStr(V1StrReplace(A_LoopField, " (augmented)"), V1InStr(A_LoopField, ":") + 2)
			If V1InStr(A_LoopField, Lang_Trans("items_aps"))
			{
				speed := V1SubStr(V1StrReplace(A_LoopField, " (augmented)"), V1InStr(A_LoopField, ":") + 2)
				break
			}
		}
		If phys_dmg
		{
			Loop Parse phys_dmg, "-"
				__dynamic["phys" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			pdps := Format("{:0.2f}", ((__dynamic["phys1"]+__dynamic["phys2"])/2)*speed)
		}
		If ele_dmg
		{
			edps2 := 0
			edps3 := 0
			Loop Parse __dynamic["ele_dmg1"], "-"
				__dynamic["ele_dmg1_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			edps1 := ((__dynamic["ele_dmg1_1"]+__dynamic["ele_dmg1_2"])/2)*speed
			If __dynamic["ele_dmg2"]
			{
				Loop Parse __dynamic["ele_dmg2"], "-"
					__dynamic["ele_dmg2_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
				edps2 := ((__dynamic["ele_dmg2_1"]+__dynamic["ele_dmg2_2"])/2)*speed
			}
			If __dynamic["ele_dmg3"]
			{
				Loop Parse __dynamic["ele_dmg3"], "-"
					__dynamic["ele_dmg3_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
				edps3 := ((__dynamic["ele_dmg3_1"]+__dynamic["ele_dmg3_2"])/2)*speed
			}
			edps0 := Format("{:0.2f}", edps1 + edps2 + edps3)
		}
		If chaos_dmg
		{
			Loop Parse chaos_dmg, "-"
				__dynamic["chaos_dmg" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			cdps := Format("{:0.2f}", ((__dynamic["chaos_dmg1"]+__dynamic["chaos_dmg2"])/2)*speed)
		}
		item.dps := V1Map("total", Format("{:0.2f}", pdps + edps0 + cdps), "phys", pdps, "ele", edps0, "chaos", cdps, "speed", speed)
		item.dps0 := V1Map("cdps", cdps, "pdps", pdps, "edps", edps0, "speed", speed, "dps", pdps + edps0 + cdps) ;secondary object for dps-comparison that uses a very rigid format (ini-format)
	}
}

Iteminfo_Stats2()
{
	global vars, settings, db
	__dynamic := V1Map()
	item := phys_dmg := pdps := ele_count := ele_dmg := edps0 := chaos_dmg := cdps := ""
	speed := phys_inc := phys_rune_inc := check := breakpoint := dmg := edps2 := edps3 := ""
	edps1 := defs := hybrid := v_number := text := line := v_string := ""
	clip := vars.iteminfo.clipboard, item := vars.iteminfo.item, defenses := V1Map(), item.stats := V1Map(), item.quality := item.sockets := 0
	Loop Parse clip, "`n", "`r" ;get certain values and store them
	{
		If V1InStr(A_LoopField, Lang_Trans("items_quality"))
			item.quality := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 3), item.quality := V1StrReplace(V1StrReplace(item.quality, "%"), " (augmented)")
		Else If V1InStr(A_LoopField, Lang_Trans("items_armour"))
			defenses.armour := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		Else If V1InStr(A_LoopField, Lang_Trans("items_evasion"))
			defenses.evasion := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		Else If V1InStr(A_LoopField, Lang_Trans("items_energy"))
			defenses.energy := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		Else If V1InStr(A_LoopField, Lang_Trans("items_ward"))
			defenses.ward := V1StrReplace(V1SubStr(A_LoopField, V1InStr(A_LoopField, ": ") + 2), " (augmented)")
		Else If V1InStr(A_LoopField, Lang_Trans("items_sockets"))
			item.sockets := V1SubStr(A_LoopField, V1InStr(A_LoopField, ":") + 2), item.sockets := StrLen(V1StrReplace(item.sockets, " "))
		Else If V1InStr(A_LoopField, Lang_Trans("items_level"))
			Break
	}

	If V1InStr(clip, Lang_Trans("items_aps"))
		item.type := "attack"
	Else If defenses.armour || defenses.evasion || defenses.energy || defenses.ward
		item.type := "defense"
	Else If V1InStr("rings,belts,amulets,", item.class) || V1InStr(item.class, "jewels")
		item.type := "jewelry"
	Else item.type := ""

	If (item.type = "attack")
	{
		__dynamic["phys1"] := __dynamic["phys2"] := 0
		phys_dmg := pdps := ele_count := ele_dmg := __dynamic["ele_dmg1"] := __dynamic["ele_dmg2"] := __dynamic["ele_dmg3"] := edps0 := chaos_dmg := cdps := speed := 0, phys_inc := phys_rune_inc := 0
		For index, stat in V1Array("phys", "crit", "speed", "dps")
			If !Blank(check := db.item_bases[item.class][item.itembase][stat])
				item.stats[stat] := V1Map("relative", check)

		Loop Parse clip, "`n", "`r"
		{
			If breakpoint
			{
				If V1InStr(A_LoopField, Lang_Trans("mods_phys_%"))
					If V1InStr(A_LoopField, " (rune)")
						phys_rune_inc += V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "%") - 1)
					Else phys_inc += V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "%") - 1)
				Continue
			}

			If V1InStr(A_LoopField, Lang_Trans("items_phys_dmg"))
				phys_dmg := V1SubStr(LLK_StringReplace(A_LoopField, V1Array(V1Array(" (augmented)", ""), V1Array(Lang_Trans("items_dmg_minmax"), "-"))), V1InStr(A_LoopField, ":") + 2)
			Else If V1InStr(A_LoopField, Lang_Trans("items_chaos_dmg"))
			{
				chaos_dmg := V1SubStr(LLK_StringReplace(A_LoopField, V1Array(V1Array(" (augmented)", ""), V1Array(Lang_Trans("items_dmg_minmax"), "-"))), V1InStr(A_LoopField, ":") + 2)
				If V1InStr(chaos_dmg, "(")
					chaos_dmg := V1SubStr(chaos_dmg, 1, V1InStr(chaos_dmg, "(") - 2)
			}
			Else If Lang_Match(A_LoopField, vars.lang.items_dmg)
			{
				ele_dmg := V1SubStr(LLK_StringReplace(A_LoopField, V1Array(V1Array(" (augmented)", ""), V1Array(Lang_Trans("items_dmg_minmax"), "-"))), V1InStr(A_LoopField, ":") + 2)
				Loop Parse ele_dmg, "`,"
				{
					dmg := Trim(A_LoopField)
					If V1InStr(A_LoopField, "(")
						dmg := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "(") - 2)
					ele_count += 1, __dynamic["ele_dmg" ele_count] := dmg
				}
			}
			Else If V1InStr(A_LoopField, Lang_Trans("items_aps"))
			{
				speed := V1SubStr(V1StrReplace(A_LoopField, " (augmented)"), V1InStr(A_LoopField, ":") + 2)
				breakpoint := A_Index
			}

		}
		If phys_dmg
		{
			Loop Parse phys_dmg, "-"
				__dynamic["phys" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			pdps := Format("{:0.2f}", ((__dynamic["phys1"] + __dynamic["phys2"])/2) * speed)
		}
		If ele_dmg
		{
			edps2 := 0
			edps3 := 0
			Loop Parse __dynamic["ele_dmg1"], "-"
				__dynamic["ele_dmg1_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			edps1 := ((__dynamic["ele_dmg1_1"]+__dynamic["ele_dmg1_2"])/2)*speed
			If __dynamic["ele_dmg2"]
			{
				Loop Parse __dynamic["ele_dmg2"], "-"
					__dynamic["ele_dmg2_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
				edps2 := ((__dynamic["ele_dmg2_1"]+__dynamic["ele_dmg2_2"])/2)*speed
			}
			If __dynamic["ele_dmg3"]
			{
				Loop Parse __dynamic["ele_dmg3"], "-"
					__dynamic["ele_dmg3_" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
				edps3 := ((__dynamic["ele_dmg3_1"]+__dynamic["ele_dmg3_2"])/2)*speed
			}
			edps0 := Format("{:0.2f}", edps1 + edps2 + edps3)
		}
		If chaos_dmg
		{
			Loop Parse chaos_dmg, "-"
				__dynamic["chaos_dmg" A_Index] := V1StrReplace(V1StrReplace(V1StrReplace(A_LoopField, " "), "."), ",")
			cdps := Format("{:0.2f}", ((__dynamic["chaos_dmg1"]+__dynamic["chaos_dmg2"])/2)*speed)
		}

		Loop 2
			__dynamic["phys" A_Index] := V1Round((__dynamic["phys" A_Index] / ((100 + phys_inc + phys_rune_inc)/100)) / ((100 + item.quality)/100))

		item.damage := V1Map("phys", V1Array(V1Round((V1Round(__dynamic["phys1"] * (100 + phys_inc)/100) + V1Round(__dynamic["phys2"] * (100 + phys_inc)/100))/2 * (1 + Max(20, item.quality)/100) * speed)))
		Loop Max(V1RegExMatch(item.class, "i)quarterstav|two.hand|bow|talisman") ? 2 : 1, item.sockets)
			item.damage.phys.Push(V1Round((__dynamic["phys1"] * (100 + (A_Index * 18) + phys_inc)/100 + __dynamic["phys2"] * (100 + (A_Index * 18) + phys_inc)/100)/2 * (1 + Max(20, item.quality)/100) * speed))

		item.dps := V1Map("total", Format("{:0.2f}", pdps + edps0 + cdps), "phys", pdps, "ele", edps0, "chaos", cdps, "speed", speed)
		item.dps0 := V1Map("cdps", cdps, "pdps", pdps, "edps", edps0, "speed", speed, "dps", pdps + edps0 + cdps) ;secondary object for dps-comparison that uses a very rigid format (ini-format)
	}
	Else If (item.type = "defense")
	{
		For index, stat in V1Array("AR", "EV", "ES", "HY", "BL")
			If (check := db.item_bases[item.class][item.itembase][stat])
				item.stats[stat] := V1Map("relative", check)

		defs := V1Array()
		For index, val in V1Array("armour", "evasion", "energy", "ward")
			If defenses[val]
				defs.Push(val), __dynamic[val "_flat"] := __dynamic[val "_inc"] := 0, __dynamic[val "_rune_flat"] := __dynamic[val "_rune_inc"] := 0, hybrid .= (!hybrid ? "" : "_") val

		Loop Parse V1SubStr(clip, V1InStr(clip, Lang_Trans("items_ilevel"))), "`n", "`r" ;parse flat and % increases
		{
			v_number := "", text := "", line := A_LoopField
			Loop Parse Iteminfo_ModRangeRemove(A_LoopField)
				v_number .= LLK_IsType(A_LoopField, "number") ? A_LoopField : "", text .= LLK_IsType(A_LoopField, "number") || V1InStr("()", A_LoopField) ? "" : A_LoopField
			While (V1SubStr(text, 1, 1) = " ")
				text := V1SubStr(text, 2)
			While (V1SubStr(text, 0) = " ")
				text := V1SubStr(text, 1, -1)

			For key, val in vars.lang
			{
				For index, def in defs
				{
					If !V1InStr(key, "mods_" def) && !V1InStr(key, "mods_" hybrid) && (key != "mods_armour_evasion_energy_%")
						Continue
					v_string := ""
					For index, val1 in val
						v_string .= val1
					If (v_string = text)
					{
						If V1InStr(line, " (rune)")
						{
							If V1InStr(key, "_flat")
								__dynamic[def "_rune_flat"] += v_number
							Else If V1InStr(key, "_%")
								__dynamic[def "_rune_inc"] += v_number
						}
						Else
							If V1InStr(key, "_flat")
								__dynamic[def "_flat"] += v_number
							Else If V1InStr(key, "_%")
								__dynamic[def "_inc"] += v_number
					}
				}
			}
		}

		For index, def in defs
		{
			If item.quality
				defenses[def] := V1Round(defenses[def] / (1 + item.quality/100))
			defenses[def] := defenses[def] / (1 + (__dynamic[def "_inc"] + __dynamic[def "_rune_inc"])/100)
		}

		item.defenses := V1Map()
		For index, def in defs
		{
			item.defenses[def] := V1Array(V1Round(defenses[def] * (__dynamic[def "_inc"] + 100)/100 * (1 + Max(20, item.quality)/100)))
			Loop Max(V1RegExMatch(item.class, "i)body.armour") ? 2 : 1, item.sockets)
				item.defenses[def].Push(V1Round(defenses[def] * (__dynamic[def "_inc"] + (100 + A_Index * 18))/100 * (1 + Max(20, item.quality)/100)))
		}
	}

	If (item.quality >= 25)
		vars.iteminfo.UI.cDivider := "ffd700" ;color of the dividing lines
	Else vars.iteminfo.UI.cDivider := V1InStr(clip, "`r`n" Lang_Trans("items_corrupted") "`r`n", 1) ? "dc0000" : V1InStr(clip, "`r`n" Lang_Trans("items_mirrored") "`r`n", 1) ? "00cccc" : "e0e0e0"
}

Iteminfo_Mods()
{
	global vars, settings, db
	__dynamic := V1Map()
	Parse := target := cluster_enchant := enchant := match := item_slot := offenses := defenses := ""
	implicits := parse_comparison := compare := stats_item := loop1 := ""
	clip := vars.iteminfo.clipboard, item := vars.iteminfo.item ;short-cut variables
	clip2 := V1SubStr(clip, V1InStr(clip, Lang_Trans("items_ilevel"))) ;lower part of the in-game item-info
	item.ilvl := V1SubStr(clip2, 1, V1InStr(clip2, "`r`n") - 1), item.ilvl := V1SubStr(item.ilvl, V1InStr(item.ilvl, ":") + 2)
	clip2 := V1SubStr(clip2, V1InStr(clip2, "--`r`n") + 4)
	item.implicits := V1Array(), item.implicits2 := V1Array(), item.anoint := ""
	clip2 := LLK_StringCase(V1StrReplace(clip2, "`r`n", "|")) ;group lines that belong to a mod together
	itemcheck_parse := "(-.)|[]%" ;characters that indicate numerical values/strings
	v_loop := 0 ;count affixes

	If item.itembase && V1InStr("crimson jewel, viridian jewel, cobalt jewel", item.itembase)
		item.class := "base jewels"

	Loop Parse clip2, "|" ;remove unnecessary item-info: implicits, crafted mods, etc.
	{
		If (A_Index = 1)
			clip2 := ""

		If Lang_Match(V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "`n") - 1), vars.lang.mods_cluster_enchant, 0) ;is the item a cluster jewel?
		{
			target := V1InStr(item.name, "cluster jewel") ? "name" : "itembase"
			If V1InStr(item[target], "small")
				item.cluster := V1Map("type", "small", "min", 2, "max", -3, "optimal", -2) ;store cluster-related data
			Else item.cluster := V1Map("type", V1InStr(item[target], "medium") ? "medium" : "large"), item.cluster.min := V1InStr(item[target], "medium") ? 4 : 8, item.cluster.max := V1InStr(item[target], "medium") ? -6 : -12, item.cluster.optimal := V1InStr(item[target], "medium") ? -5 : -8
			Loop Parse A_LoopField
				If LLK_IsType(A_LoopField, "number")
					item.cluster.passives .= (!item.cluster.passives ? "-" : "") A_LoopField ;store passive-count
		}

		If item.cluster.type && V1InStr(A_LoopField, Lang_Trans("mods_cluster_passive")) ;parse cluster enchant
		{
			Loop Parse A_LoopField, "`n", "`n"
			{
				If (V1SubStr(A_LoopField, 1, 1) = "(") ;skip lines containing explanations
					Continue
				cluster_enchant .= (cluster_enchant = "") ? A_LoopField : "`n" A_LoopField, cluster_enchant := V1StrReplace(V1StrReplace(cluster_enchant, " (enchant)"), Lang_Trans("mods_cluster_passive") " ")
			}
			item.cluster.enchant := cluster_enchant
		}

		If V1InStr(A_LoopField, " (enchant)") && !IsObject(db.anoints)
			DB_Load("anoints")

		If V1InStr(A_LoopField, " (enchant)") && Lang_Match(A_LoopField, vars.lang.mods_blight_enchant, 0) ;parse blight-anointments (amulet)
		{
			item.implicits.Push(V1StrReplace(A_LoopField, " (enchant)"))
			If !settings.iteminfo.compare ;if item-comparison is turned off (comparison and base-info are mutually exclusive)
				item.anoint .= (Blank(item.anoint) ? "" : ",") db.anoints.amulets[V1StrReplace(Lang_Trim(A_LoopField, vars.lang.mods_blight_enchant), " (enchant)")].recipe
		}
		Else If V1InStr(A_LoopField, " (enchant)")
		{
			enchant := V1StrReplace(A_LoopField, " (enchant)")
			For index, o in db.anoints.rings
				If LLK_HasVal(o.stats, enchant)
				{
					item.implicits.Push(enchant), match := index
					Break
				}
			If !settings.iteminfo.compare && match
				item.anoint := db.anoints.rings[index].recipe
		}

		If (LLK_PatternMatch(A_LoopField, "{ ", V1Array(Lang_Trans("items_implicit_vaal"), Lang_Trans("items_implicit_eater"), Lang_Trans("items_implicit_exarch")),,, 0) || ((V1InStr(clip, "`r`nSynthesised ", 1) || V1InStr(item.itembase, " Talisman", 1) && (item.rarity != Lang_Trans("items_unique"))) && V1InStr(A_LoopField, Lang_Trans("items_implicit")))) && !settings.iteminfo.compare
			item.implicits.Push(V1StrReplace(A_LoopField, " (implicit)")) ;store implicits: eater, exarch, corruption, synthesis, rare talisman

		If V1InStr(A_LoopField, "(implicit)") && settings.iteminfo.compare
			item.implicits.Push(V1StrReplace(A_LoopField, " (implicit)")) ;store all implicits if league-start mode is enabled

		If (V1SubStr(A_LoopField, 1, 1) != "{") || V1InStr(A_LoopField, " (implicit)") || V1InStr(A_LoopField, Lang_Trans("items_implicit")) || V1InStr(A_LoopField, "{ Allocated Crucible") ;don't include implicits or crucible info
			Continue
		clip2 .= A_LoopField "`n" ;rebuild the copied item-info without unnecessary lines
	}

	For key, val in item.implicits ;create list of implicits relevant for the item-comparison feature, and store it in a separate array
	{
		If V1InStr(val, Lang_Trans("items_implicit_vaal")) || V1InStr(val, Lang_Trans("items_implicit_eater")) || V1InStr(val, Lang_Trans("items_implicit_exarch"))
			continue
		item.implicits2.Push(val)
	}

	For key, val in item.implicits2 ;remove unnecessary implicit text, and trim certain phrases for space-efficiency
	{
		If (A_Index = 1)
			item.implicits3 := V1Array()
		Loop Parse val, "`n"
		{
			If (V1SubStr(A_LoopField, 1, 1) = "{")
				continue

			parse := (V1SubStr(A_LoopField, 1, 1) = " ") ? V1SubStr(A_LoopField, 2) : A_LoopField
			While V1InStr(parse, "  ")
				parse := V1StrReplace(parse, "  ", " ")
			parse := V1StrReplace(parse, "`n ", "`n"), parse := Lang_Trim(parse, vars.lang.mods_blight_enchant)
			item.implicits3.Push(parse)
		}
	}
	item.implicits2 := item.implicits3.Clone(), item.implicits3 := ""

	If item.cluster.enchant ;parse cluster info, and trim certain phrases for space-efficiency
	{
		Loop Parse item.cluster.enchant
		{
			If (A_Index = 1)
				item.cluster.enchant := ""
			If IsNumber(A_LoopField) || V1InStr("+%", A_LoopField)
				continue
			item.cluster.enchant .= A_LoopField
		}
		While V1InStr(item.cluster.enchant, "  ")
			item.cluster.enchant := V1StrReplace(item.cluster.enchant, "  ", " ")
		item.cluster.enchant := V1StrReplace(item.cluster.enchant, "`n ", "`n"), item.cluster.enchant := Lang_Trim(item.cluster.enchant, vars.lang.mods_cluster_remove, "`n")
		For index, val in vars.lang.mods_cluster_replace
			If V1InStr(item.cluster.enchant, val)
			{
				item.cluster.enchant := LLK_StringCase(V1StrReplace(item.cluster.enchant, val, vars.lang.mods_cluster_replace[index + 1]))
				Break
			}
		If Lang_Match(item.cluster.enchant, vars.lang.mods_cluster_replace_res, 0)
			item.cluster.enchant := V1StrReplace(item.cluster.enchant, vars.lang.mods_cluster_replace_res.1)
		While (V1SubStr(item.cluster.enchant, 1, 1) = " ")
			item.cluster.enchant := V1SubStr(item.cluster.enchant, 2)
	}

	Loop Parse clip2, "`n" ;remove tooltips from item-info
	{
		If (A_Index = 1)
			clip2 := ""
		If (V1SubStr(A_LoopField, 1, 1) = "(")
			continue
		clip2 .= A_LoopField "`n"
	}

	While (V1SubStr(clip2, 0) = "`n") ;remove white-space at the end
		clip2 := V1SubStr(clip2, 1, -1)

	If settings.iteminfo.compare ;parse the item's info if league-start mode is enabled
	{
		For slot, val in vars.iteminfo.compare.slots ;determine which item-slot the given item belongs in
		{
			If (slot = "mainhand" || slot = "offhand") && V1InStr(clip, "attacks per second: ")
				item_slot := V1InStr(vars.iteminfo.compare.slots.offhand.equipped, "speed=") ? "mainhand,offhand" : "mainhand"
			If (slot = "offhand") && (V1InStr(clip, "item class: shield") || V1InStr(clip, "item class: quiver"))
				item_slot := "offhand"
			If V1InStr(clip, V1InStr(slot, "ring") ? "item class: " V1SubStr(slot, 1, -1) : "item class: " slot)
				item_slot := V1InStr(slot, "ring") ? "ring1,ring2" : slot
		}
		;create a list of summarized stats for the given item
		offenses := "dps=" item.dps.total "`npdps=" item.dps.phys "`nedps=" item.dps.ele "`ncdps=" item.dps.chaos "`nspeed=" item.dps.speed "`n"
		For key, val in item.defenses
			defenses .= key "=" val "`n"
		For key, val in item.implicits2
			implicits .= val "`n"
		;this variable stores a list with dps and defense stats which has a fixed structure for easy comparison
		parse_comparison := (item.type != "attack") ? Iteminfo_Compare(implicits defenses V1StrReplace(V1StrReplace(clip2, " (fractured"), " (crafted)"), item.type) : Iteminfo_Compare(offenses V1StrReplace(clip2, " (fractured)"))

		compare := vars.iteminfo.compare ;short-cut variable
		compare.items := V1Array(), compare.items.0 := V1Map(), compare.items.1 := V1Map() ;store up to 3 items here (index 0 = looted item, index 1 = inventory-slot 1, index 2 = inventory-slot 2)
		If V1InStr(item_slot, ",")
			compare.items.2 := V1Map()

		Loop Parse parse_comparison, "`n" ;parse the list, read the individual stats, and declare variables
		{
			parse := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1)
			__dynamic[parse] := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1) ;declare variable, e.g. to_maximum_life := 100
			compare.items.0[parse] := __dynamic[parse]
			__dynamic[parse "_1"] := 0 ;set variable of first comparison-slot to 0, e.g. to_maximum_life_1 := 0
			compare.items.1[parse] := 0
			If V1InStr(item_slot, ",")
				__dynamic[parse "_2"] := 0, compare.items.2[parse] := 0 ;set variable of potential second comparison-slot to 0
			stats_item .= parse "," ;list stats that are present on the item
		}
		compare.items.0.stats := stats_item, compare.items.slots := item_slot

		Loop Parse item_slot, "`," ;read individual stats for all currently equipped items in the target slots
		{
			v_loop := A_Index
			For key, val in vars.iteminfo.compare.slots[A_LoopField].equipped
			{
				__dynamic[key "_" v_loop] := val ;declare variable, e.g. to_maximum_life_1 := 100 ("_n" denoting the n-th currently equipped item, e.g. ring1)
				compare.items[v_loop][key] := __dynamic[key "_" v_loop]
				If (__dynamic[key] = "")
				{
					__dynamic[key] := 0 ;if the looted item doesn't have this stat, set its variable to 0
					compare.items.0[key] := 0
				}
				__dynamic["stats_equipped_" v_loop] .= key "," ;list stats that are present on the item
			}
			compare.items[v_loop].stats := __dynamic["stats_equipped_" v_loop]
		}

		compare.losses := V1Array() ;store comparisons between item and equipped items
		Loop v_loop ;loop n times (n = number of target slots)
		{
			loop1 := A_Index
			__dynamic["losses_" A_Index] := V1Map() ;store stat losses/gains for given slot here
			Loop Parse __dynamic["stats_equipped_" A_Index], "`," ;parse the stats on item in slot n
			{
				If (A_LoopField = "")
					Continue
				If IsNumber(__dynamic[A_LoopField "_" loop1]) && IsNumber(__dynamic[A_LoopField]) ;store the difference in stat-value in an array
					__dynamic["losses_" loop1][A_LoopField] := __dynamic[A_LoopField] - __dynamic[A_LoopField "_" loop1]
			}
			vars.iteminfo.compare.losses.Push(__dynamic["losses_" A_Index])
		}
	}

	clip2 := V1StrReplace(clip2, "`n{", "|{") ;group lines that belong to a single affix together
	vars.iteminfo.clipboard2 := clip2
}

Iteminfo_Mods2()
{
	global vars, settings

	clip2 := affix_group := ""
	clip := vars.iteminfo.clipboard, item := vars.iteminfo.item
	clip2 := V1SubStr(clip, V1InStr(clip, Lang_Trans("items_ilevel"))), item.ilvl := V1SubStr(clip2, 1, V1InStr(clip2, "`r`n") - 1), item.ilvl := V1SubStr(item.ilvl, V1InStr(item.ilvl, ":") + 2)
	clip2 := V1SubStr(clip2, V1InStr(clip2, "--`r`n") + 4), clip2 := Trim(LLK_StringCase(clip2), " `r`n")
	clip2 := V1StrReplace(clip2, "`r`n", "|")

	Loop Parse clip2, "|", " "
	{
		If (A_Index = 1)
			clip2 := ""
		If clip2 && V1InStr(A_LoopField, "---")
			Break
		If (!V1InStr(A_LoopField, "{") || V1InStr(A_LoopField, Lang_Trans("items_implicit")) || V1InStr(A_LoopField, Lang_Trans("items_implicit_corrupt")) || V1InStr(A_LoopField, Lang_Trans("items_implicit_anoint"))) || LLK_PatternMatch(A_LoopField, "", V1Array("rune)", "implicit)", "---", "enchant)"))
			Continue
		Loop Parse A_LoopField, "`n", " "
		{
			If (A_Index = 1)
				affix_group := ""
			If (V1SubStr(A_LoopField, 1, 1) != "(")
				affix_group .= (!affix_group ? "" : "`n") A_LoopField
		}
		clip2 .= (!clip2 ? "" : "|") affix_group
	}

	vars.iteminfo.clipboard2 := clip2
}

Iteminfo_GUI()
{
	global vars, settings, db
	static toggle := 0
	__dynamic := V1Map()
	all_dps := filler := dps_added := filler_width := Parse := style := text := label := ""
	unique := stats_present := stat_order := v_loop := decimals := loop_count := life_width := width := ""
	width_override := rank := color := color1 := v_type := tCheck := tier := boss_type := ""
	copy := highlight := hwnd := text_x := text_y := text_w := text_h := height := ""
	x := y := main_text := check_x := check_y := check_w := check_h := hwnd_itemchecker_cluster_text := ""
	divider := outer_loopfield := v_mod := name := affix_type := search_class := ilvl := tag_check := ""
	tags := check_rolls := minimum_rolls := maximum_rolls := tier_override := max_tier := item_tags := iTier := ""
	v_max := modMinRoll := modMaxRoll := count := v_min := regex := max_tier0 := highlights := ""
	color_t := text_check := invert_check := rolls := rolls_val := rolls_max := valid_rolls := min_roll := ""
	max_roll := first := last := replace := mod_text := check := range := roll_percent := ""
	affixinfo := drop_tier := segments := sFiller := wDrop := hDrop := roll_stats_val := roll_stats_max := ""
	roll_stats_average := w := h := hwnd_roll_percent_total_back := colors := v_object := sockets := xPos := ""
	yPos := ""
	toggle := !toggle, v_GUI_name := "iteminfo" toggle, clip := vars.iteminfo.clipboard, clip2 := vars.iteminfo.clipboard2, item := vars.iteminfo.item, UI := vars.iteminfo.UI ;short-cut variables
	v_iteminfo := LLKGui.New(v_GUI_name, "-DPIScale -Caption +LastFound +AlwaysOnTop +ToolWindow +Border  +E0x02000000 +E0x00080000") ;the last two styles reduce flashing by using double-buffering and bottom-to-top rendering
	LLKGui.Margin(v_GUI_name, 0, 0)
	LLKGui.Color(v_GUI_name, "Black")
	LLKGui.Font(v_GUI_name, "cWhite s" settings.iteminfo.fSize, vars.system.font)
	hwnd_old := vars.hwnd.iteminfo.main, vars.hwnd.iteminfo := V1Map("main", v_iteminfo, "inverted_mods", V1Map())

	If !IsObject(db.item_bases)
		DB_Load("item_bases")

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// DPS area

	If (item.type = "attack") && !settings.iteminfo.compare ;create top-area with DPS values if item is weapon
	{
		all_dps := item.dps.phys "," item.dps.ele "," item.dps.chaos
		all_dps := Sort(all_dps, "D`, N")
		filler := 0, dps_added := 0, filler_width := UI.segments - 6 ;filler_width used to set the width of a (potentially) very wide empty cell ;default = 4 segments
		Loop Parse all_dps, "`,"
		{
			If !A_LoopField
			{
				filler_width += (A_LoopField = 0) ? 1.5 : 0 ;if one damage-type is not present on a weapon (e.g. ele-dmg), widen the filler-cell by 1.5 segments (0.5 for the icon, 1 for the text)
				Continue
			}
			dps_added += 1, style := (dps_added = 1) ? "xs Section" : "ys"
			text := (item.dps.chaos = A_LoopField) ? V1Round(item.dps.chaos, 1) : (item.dps.ele = A_LoopField) ? V1Round(item.dps.ele, (item.dps.ele < 1000 ? 1 : 0)) : V1Round(item.dps.phys, (item.dps.phys < 1000 ? 1 : 0)) ;text for the cell
			label := (item.dps.chaos = A_LoopField) ? "chaos" : (item.dps.ele = A_LoopField) ? "allres" : "phys" ;icon for the cell
			If !filler
			{
				LLKGui.Add(v_GUI_name, "Text", style " Right Border w" filler_width*UI.wSegment " h" UI.hSegment, Lang_Trans("iteminfo_dps") " ") ;add the filler cell
				style := "ys", filler := 1
			}
			If !vars.pics.iteminfo[label]
				vars.pics.iteminfo[label] := LLK_ImageCache("img\GUI\item info\" label ".png",, UI.hSegment - 2)
			LLKGui.Add(v_GUI_name, "Picture", style " Border BackgroundTrans", "HBitmap:*" vars.pics.iteminfo[label]) ;icon for the dmg-type
			LLKGui.Add(v_GUI_name, "Text", "ys Center Border w" UI.wSegment " h" UI.hSegment, text) ;dmg-text
		}
		If !vars.pics.iteminfo.damage
			vars.pics.iteminfo.damage := LLK_ImageCache("img\GUI\item info\damage.png",, UI.hSegment - 2)
		LLKGui.Add(v_GUI_name, "Picture", "ys Border Center BackgroundTrans", "HBitmap:*" vars.pics.iteminfo.damage) ;total-dps icon
		LLKGui.Add(v_GUI_name, "Text", "ys Center Border w" UI.wSegment " h" UI.hSegment, (item.dps.total < 1000) ? Format("{:0.1f}", item.dps.total) : Format("{:0.0f}", item.dps.total)) ;total-dps text
	}

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// base-info / league-start area

	losses := vars.iteminfo.compare.losses, compare := vars.iteminfo.compare
	qual_scaling := vars.poe_version && (settings.iteminfo.qual_scaling && !unique && V1InStr("attack,defense", item.type) && (item.defenses.Count() || item.damage.Count())) ? 1 : 0
	If (settings.iteminfo.itembase && ((item.rarity != Lang_Trans("items_unique") || item.anoint) || (item.type = "defense" && IsNumber(item.base_percent)))) || settings.iteminfo.compare
	{
		If !settings.iteminfo.compare ;if league-start mode is disabled, add base-item info
		{
			Switch item.type
			{
				Case "attack": ;tooltip shows how close an item's phys-dmg, crit, and attack-speed are to the best-in-class item
					stats_present := "phys,crit,speed," (vars.poe_version ? "dps," : "")
					__dynamic["phys_text"] := item.stats.phys.relative "%", __dynamic["phys_text"] := (__dynamic["phys_text"] = "%") ? "0%" : __dynamic["phys_text"]
					__dynamic["crit_text"] := item.stats.crit.relative "%"
					__dynamic["speed_text"] := item.stats.speed.relative "%"
					__dynamic["dps_text"] := item.stats.dps.relative "%"
				Case "defense": ;tooltip shows how close an item's defense and block values are to the best-in-class item
					stat_order := vars.poe_version ? "AR,EV,ES,HY" : "armour,evasion,energy,ward,combined,block"
					For index, val in V1Split(stat_order, ",")
						If (val = "block")
							__dynamic[val "_text"] := item.stats.block.base_best "/" item.stats.block.class_best
						Else __dynamic[val "_text"] := item.stats[val].relative "%", __dynamic[val "_text"] := (__dynamic[val "_text"] = "%") ? "0%" : __dynamic[val "_text"]

					Loop Parse stat_order, "`,"
					{
						For key, val in item.stats
							If (key = A_LoopField)
								stats_present .= A_LoopField ","
					}
					stats_present .= vars.poe_version ? "" : ","
				Default:
					stats_present := ""
					If (item.anoint != "") && !V1InStr(vars.iteminfo.clipboard, "`r`n" Lang_Trans("items_corrupted") "`r`n")
						stats_present := item.anoint ","
			}
			If (item.rarity = Lang_Trans("items_unique")) && !item.anoint
				stats_present := ""
		}

		If (item.class != "base jewels") ;exclude base/generic jewels
		{
			Loop settings.iteminfo.compare ? losses.Count() : 1 ;if league-start mode is enabled, create up to two tooltip areas (one per potential comarison, e.g. ring 1 & 2, mainhand & offhand)
			{
				v_loop := A_Index
				If settings.iteminfo.compare
				{
					Switch item.type
					{
						Case "attack":
							stat_order := "cdps,pdps,edps,speed,dps" ;for attack items, every dps-type and attack-speed will be compared
							Loop Parse stat_order, "`,"
							{
								If (A_Index = 1)
									stats_present := ""
								If (compare.items.0[A_LoopField] != 0) || (compare.items[v_loop][A_LoopField] != 0) ;display comparison of the given stat if it's present on either weapon
									stats_present .= A_LoopField ","
							}
							Loop Parse stats_present, "`,"
							{
								__dynamic[A_LoopField "_difference"] := "" ;difference between the items' values, e.g. +100, -50, etc.
								If (A_LoopField = "")
									continue
								Switch A_LoopField
								{
									Case "cdps":
										label := "chaos" ;which icon to use for the cell
									Case "pdps":
										label := "phys"
									Case "edps":
										label := "allres" ;[sic!] allres and ele-dmg share the same icon
									Case "speed":
										label := "speed"
									Case "dps":
										label := "damage"
								}
								If losses[v_loop].HasKey(A_LoopField) ;the given stat is present on both items, and the difference is not 0
								{
									decimals := (A_LoopField = "speed") ? 0.2 : 0.0 ;how many decimals to display
									parse := compare.items[v_loop][A_LoopField] ? Format("{:0.0f}", (losses[v_loop][A_LoopField] / compare.items[v_loop][A_LoopField]) * 100) : Format("{:" decimals "f}", (losses[v_loop][A_LoopField]))
									__dynamic[A_LoopField "_text"] := (losses[v_loop][A_LoopField] > 0) ? parse : -parse
									__dynamic[A_LoopField "_text"] .= compare.items[v_loop][A_LoopField] ? "%" : "" ;if the equipped item has more than 0 of the stat, the difference was stored as a percentage
									__dynamic[A_LoopField "_difference"] := parse ;store the raw value separately to determine color later
									losses[v_loop][A_LoopField] := "" ;this object will be parsed again later to calculate non-dps losses, so this loss has to be cleared
								}
								Else If !losses[v_loop].HasKey(A_LoopField) && (V1InStr(compare.items.0.stats, A_LoopField) && compare.items.0[A_LoopField]) ;only the looted item has the stat
								{
									decimals := (A_LoopField = "speed") ? 0.2 : 0.0
									parse := Format("{:" decimals "f}", compare.items.0[A_LoopField])
									__dynamic[A_LoopField "_text"] := parse
									__dynamic[A_LoopField "_difference"] := parse
								}
							}
						Default:
							stat_order := "chaos,fire,lightning,cold,life" ;for defense items, every resist and flat life will be compared
							Loop Parse stat_order, "`,"
							{
								If (A_Index = 1)
									stats_present := ""
								If (V1InStr(compare.items.0.stats, "to_" A_LoopField "_resistance") && compare.items.0["to_" A_LoopField "_resistance"]) || (V1InStr(compare.items[v_loop].stats, "to_" A_LoopField "_resistance") && compare.items[v_loop]["to_" A_LoopField "_resistance"])
									stats_present .= A_LoopField ","
								Else If (V1InStr(compare.items.0.stats, "to_maximum_" A_LoopField) && !V1InStr(compare.items.0.stats, "to_maximum_" A_LoopField "_")) || (V1InStr(compare.items[v_loop].stats, "to_maximum_" A_LoopField) && !V1InStr(compare.items[v_loop].stats, "to_maximum_" A_LoopField "_"))
									stats_present .= A_LoopField ","
							}

							Loop Parse stats_present, "`,"
							{
								__dynamic[A_LoopField "_difference"] := ""
								If (A_LoopField = "")
									continue
								If losses[v_loop].HasKey("to_" A_LoopField "_resistance") ;the res-stat is present on both items
								{
									__dynamic[A_LoopField "_text"] := (losses[v_loop]["to_" A_LoopField "_resistance"] > 0) ? losses[v_loop]["to_" A_LoopField "_resistance"] : -losses[v_loop]["to_" A_LoopField "_resistance"]
									__dynamic[A_LoopField "_difference"] := losses[v_loop]["to_" A_LoopField "_resistance"]
									losses[v_loop]["to_" A_LoopField "_resistance"] := ""
								}
								;res-stat is only present on looted item
								Else If !losses[v_loop].HasKey("to_" A_LoopField "_resistance") && (V1InStr(compare.items.0.stats, "to_" A_LoopField "_resistance") && compare.items.0["to_" A_LoopField "_resistance"])
								{
									__dynamic[A_LoopField "_text"] := compare.items.0["to_" A_LoopField "_resistance"]
									__dynamic[A_LoopField "_difference"] := compare.items.0["to_" A_LoopField "_resistance"]
								}

								If losses[v_loop].HasKey("to_maximum_" A_LoopField) && !losses[v_loop].HasKey("to_maximum_" A_LoopField "_") ;both items have flat life
								{
									__dynamic[A_LoopField "_text"] := (losses[v_loop]["to_maximum_" A_LoopField] > 0) ? losses[v_loop]["to_maximum_" A_LoopField] : -losses[v_loop]["to_maximum_" A_LoopField]
									__dynamic[A_LoopField "_difference"] := losses[v_loop]["to_maximum_" A_LoopField]
									losses[v_loop]["to_maximum_" A_LoopField] := ""
								}
								Else If !losses[v_loop].HasKey("to_maximum_" A_LoopField) && (V1InStr(compare.items.0.stats, "to_maximum_" A_LoopField) && compare.items.0["to_maximum_" A_LoopField]) ;only looted item has flat life
								{
									__dynamic[A_LoopField "_text"] := compare.items.0["to_maximum_" A_LoopField]
									__dynamic[A_LoopField "_difference"] := compare.items.0["to_maximum_" A_LoopField]
								}
							}
					}
				}

				loop_count := !settings.iteminfo.compare ? LLK_InStrCount(stats_present, ",") + 1 : LLK_InStrCount(stats_present, ",")
				stats_present := "filler," stats_present ;add a filler cell

				If V1InStr(stats_present, "life") ;if flat life is part of the comparison, determine if its cell needs more space (2- vs 3-digit value)
					life_width := (__dynamic["life_difference"] > 99 || __dynamic["life_difference"] < -99) ? 0.25 : 0
				Else life_width := 0

				;determine cell-widths for different scenarios
				If settings.iteminfo.compare ;for league-start mode
				{
					width := (item.type = "attack") ? UI.wSegment : UI.wSegment*0.5
					filler_width := (item.type = "attack") ? (UI.segments - loop_count*1.5) * UI.wSegment : (UI.segments - loop_count - life_width) * UI.wSegment
				}
				Else If (item.anoint != "") ;for anointed items
				{
					If !IsObject(db.anoints)
						DB_Load("anoints")
					width := UI.wSegment * 0.5, loop_count += 1
					filler_width := (item.rarity != Lang_Trans("items_unique")) ? (UI.segments - loop_count*1.25 + 1) * UI.wSegment : (UI.segments - loop_count*1.25 + 2.5) * UI.wSegment
				}
				Else ;for generic base-type information
				{
					width := UI.wSegment
					filler_width := (UI.segments - loop_count*1.5) * UI.wSegment
				}

				filler := ""
				Loop Parse stats_present, "`,", A_Space ;go through every stat and create the necessary cells
				{
					If (A_LoopField = "")
						continue
					If (A_LoopField = "filler")
					{
						style := (filler = "") ? "xs Section" : "ys"
						If settings.iteminfo.compare ;filler-text for league-start mode
						{
							If V1InStr(compare.items.slots, ",") ;for rings, change ring1 and ring2 to l-ring and r-ring
								parse := (v_loop = 1) ? V1StrReplace(V1SubStr(compare.items.slots, 1, V1InStr(compare.items.slots, ",") - 1), "ring1", "l-ring") " " : V1StrReplace(V1SubStr(compare.items.slots, V1InStr(compare.items.slots, ",") + 1), "ring2", "r-ring") " "
							Else parse := compare.items.slots " "
						}
						Else parse := Lang_Trans("iteminfo_base") " " ;filler-text for base-item info
						LLKGui.Add(v_GUI_name, "Text", style " Border Right BackgroundTrans w" filler_width " h" UI.hSegment, parse)
						filler := 1
						Continue
					}

					If (item.anoint != "")
						width_override := width*2.5
					Else width_override := (A_LoopField = "life") ? width + UI.wSegment*life_width : width
					style := (filler = 1) ? "ys h" UI.hSegment " w" width_override : "xs Section h" UI.hSegment " w" width_override
					filler := 1

					If (item.anoint != "") ;add oil-name to cell and determine highlight-color
						__dynamic[A_LoopField "_text"] := db.anoints.oils[A_LoopField] , rank := 14 - A_LoopField, rank := (rank >= 6) ? 6 : rank , color := (rank = 0) ? "White" : settings.iteminfo.colors_tier[rank]
					Else color := !vars.poe_version && (item.stats[A_LoopField].base_best = item.stats[A_LoopField].class_best) || vars.poe_version && (__dynamic[A_LoopField "_text"] = "100%") ? settings.iteminfo.colors_tier.1 : "404040"

					If (__dynamic[A_LoopField "_difference"] != "")
					{
						If (__dynamic[A_LoopField "_difference"] >= 1)
							color := settings.iteminfo.colors_tier.2
						If (__dynamic[A_LoopField "_difference"] >= 11)
							color := settings.iteminfo.colors_tier.1
						If (__dynamic[A_LoopField "_difference"] = 0)
							color := "Black"
						If (__dynamic[A_LoopField "_difference"] < 0)
							color := settings.iteminfo.colors_tier.5
						If (__dynamic[A_LoopField "_difference"] <= -11)
							color := settings.iteminfo.colors_tier.6
					}

					If settings.iteminfo.compare
					{
						If (item.type = "attack")
							label := (A_LoopField = "cdps") ? "chaos" : (A_LoopField = "pdps") ? "phys" : (A_LoopField = "edps") ? "allres" : (A_LoopField = "speed") ? "speed" : "damage"
						Else label := A_LoopField
					}
					Else
					{
						If (item.type = "attack")
							label := (A_LoopField = "dps") ? "damage" : A_LoopField
						Else label := (A_LoopField = "armour" || A_LoopField = "AR") ? "armor" : (A_LoopField = "energy" || A_LoopField = "ES") ? "energy" : (vars.poe_version ? (A_LoopField = "EV" ? "evasion" : "block") : A_LoopField)

						If (A_LoopField = "combined" || A_LoopField = "HY")
							label := V1InStr(stats_present, vars.poe_version ? "AR,EV" : "armour,evasion") ? "armor_evasion" : V1InStr(stats_present, vars.poe_version ? "AR,ES" : "armour,energy") ? "armor_energy" : "evasion_energy"
					}

					If (item.anoint = "")
					{
						If !vars.pics.iteminfo[label]
							vars.pics.iteminfo[label] := LLK_ImageCache("img\GUI\item info\" label ".png",, UI.hSegment-2)
						LLKGui.Add(v_GUI_name, "Picture", "ys Border BackgroundTrans", "HBitmap:*" vars.pics.iteminfo[label])
						;Gui, %GUI_name%: Add, Progress, % "xp yp wp hp Border BackgroundBlack", 0
					}

					color1 := (color = "White") ? "Red" : V1InStr("Black, 404040", color) ? "White" : "Black"
					LLKGui.Add(v_GUI_name, "Text", style " Border Center BackgroundTrans c" color1 " h" UI.hSegment, __dynamic[A_LoopField "_text"])
					LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border range0-100 BackgroundBlack c" color, !settings.iteminfo.compare && (item.anoint = "") ? item.stats[A_LoopField].relative : 100)
				}

				If settings.iteminfo.compare ;for league-start mode, add an additional area with losses/wins, e.g. suppression, flat dmg on armour, etc.
				{
					For key, value in losses[v_loop]
					{
						If (value = "" || value >= 0) || (item.type = "attack" && key = "increased_attack_speed") || (Iteminfo_ModHighlight(V1StrReplace(key, "_", " "), 0, 0) < 1) ;&& Iteminfo_ModHighlight(StrReplace(key, "_", " "), 0, 1) < 1)
							continue
						parse := V1StrReplace(key, "adds_to_")
						If (V1SubStr(parse, 1, 10) = "chance_to_") || (V1SubStr(parse, 1, 10) = "increased_") || (V1SubStr(parse, 1, 8) = "reduced_")
							parse := "%_" parse
						value *= (value < 0) ? -1 : 1
						If V1InStr(value, ".")
							value := Format("{:0.2f}", value)
						LLKGui.Add(v_GUI_name, "Text", "xs Section w" UI.wSegment*UI.segments " h" UI.hSegment " Border Center BackgroundTrans c" settings.iteminfo.colors_tier.5, V1InStr(parse, "%") ? value V1StrReplace(parse, "_", " ") : value " " V1StrReplace(parse, "_", " ")) ;add actual text label
						LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Section Disabled Border BackgroundBlack w" UI.wSegment*UI.segments " h" UI.hSegment, 0)
					}
					LLKGui.Add(v_GUI_name, "Progress", "xs Section Disabled Background646464 w" UI.wSegment*UI.segments " h" UI.hDivider*2.5, 0)
				}
				Else
				{
					If !vars.poe_version && (item.type = "defense") ;add the cells for the base-percentile roll
					{
						If !vars.pics.iteminfo.defense
							vars.pics.iteminfo.defense := LLK_ImageCache("img\GUI\item info\defense.png",, UI.hSegment - 2)
						LLKGui.Add(v_GUI_name, "Picture", "ys Border BackgroundTrans", "HBitmap:*" vars.pics.iteminfo.defense)
						LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack", 0)
						color := (item.base_percent >= 99) ? settings.iteminfo.colors_tier.1 : "404040", color1 := (color != "404040") ? "Black" : "White" ;highlight base-% bar green if >= 99
						LLKGui.Add(v_GUI_name, "Text", "ys h" UI.hSegment " w" UI.wSegment " Border Center BackgroundTrans c" color1, item.base_percent "%")
						LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border range0-100 BackgroundBlack c" color, item.base_percent)
					}

					If (item.rarity != Lang_Trans("items_unique"))
					{
						If !vars.pics.iteminfo.ilvl
							vars.pics.iteminfo.ilvl := LLK_ImageCache("img\GUI\item info\ilvl.png",, UI.hSegment - 2)
						LLKGui.Add(v_GUI_name, "Picture", "ys Border Center BackgroundTrans", "HBitmap:*" vars.pics.iteminfo.ilvl)
						LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack", 0)
						color := !vars.poe_version && (item.ilvl >= item.ilvl_max) || vars.poe_version && (item.ilvl = 84) ? settings.iteminfo.colors_tier.1 : "404040", color1 := (color != "404040") ? "Black" : "White" ;highlight ilvl bar green if ilvl >= 86
						LLKGui.Add(v_GUI_name, "Text", "ys h" UI.hSegment " w" UI.wSegment " Border Center BackgroundTrans c" color1, (item.ilvl = 100) || vars.poe_version ? item.ilvl : item.ilvl "/" item.ilvl_max)
						LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border range65-" (vars.poe_version ? 84 : item.ilvl_max) " BackgroundBlack c" color, item.ilvl)
					}
				}
			}
		}
	}

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// implicit area

	tColors := settings.iteminfo.colors_tier, iColors := settings.iteminfo.colors_ilvl, mColors := settings.iteminfo.colors_marking ;short-cut variables
	For index, implicit in item.implicits ;add segments to the GUI
	{
		;determine if there's a suitable icon for the implicit
		If !V1InStr(implicit, Lang_Trans("items_implicit_exarch")) && !V1InStr(implicit, Lang_Trans("items_implicit_eater"))
			v_type := V1InStr(implicit, Lang_Trans("items_implicit_vaal")) ? "vaal" : V1InStr(clip, "`r`nSynthesised ", 1) ? "synthesis" : ""
		Else v_type := V1InStr(implicit, Lang_Trans("items_implicit_exarch")) ? "exarch" : "eater"
		v_type := V1InStr(implicit, Lang_Trans("mods_implicit_vendor")) ? "delve" : !Blank(item.anoint) && (V1InStr(implicit, Lang_Trans("mods_blight_enchant", 1)) || LLK_HasVal(db.anoints.rings, implicit,,,, 1)) ? "blight" : V1InStr(clip, " Talisman`r`n", 1) ? "talisman" : v_type

		tCheck := V1Array("lesser", "greater", "grand", "exceptional", "exquisite", "perfect")
		If V1InStr("exarch, eater", v_type)
			For index0, tier0 in vars.lang.items_implicit_tiers
				If V1InStr(implicit, tier0)
					tier := tCheck[index0]

		implicit := Lang_Trim(implicit, vars.lang.mods_blight_enchant), implicit := V1SubStr(implicit, V1InStr(implicit, "`n") + 1)
		While V1InStr(implicit, "`n(") ;remove info-text
			parse := V1SubStr(implicit, V1InStr(implicit, "`n(")), parse := V1SubStr(parse, 1, V1InStr(parse, ")")), implicit := V1StrReplace(implicit, parse)

		If Lang_Match(implicit, vars.lang.mods_eldritch_interval, 0) ;trim mods with intervals
			implicit := V1StrReplace(implicit, vars.lang.mods_eldritch_interval.1, " ("), implicit := V1StrReplace(implicit, vars.lang.mods_eldritch_interval.2, " sec)")

		While V1InStr(implicit, "  ")
			implicit := V1StrReplace(implicit, "  ", " ")

		If Lang_Match(implicit, vars.lang.mods_eldritch_condition, 0)
			boss_type := copy := V1SubStr(implicit, V1InStr(implicit, vars.lang.mods_eldritch_condition.2) + StrLen(vars.lang.mods_eldritch_condition.2) + 1), boss_type := Lang_Trim(V1StrReplace(implicit, boss_type), vars.lang.mods_eldritch_condition) . ": ", implicit := boss_type . copy

		highlight := Iteminfo_ModHighlight(implicit, 0, 1)
		If !highlight ;mod is neither desired nor undesired
			color := "Black"
		Else color := (highlight = 1) ? mColors.1 : mColors.2

		color1 := (color = "Black") ? "White" : "Black"
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Center Hidden Border w" UI.wSegment*(UI.segments - 1.25) "  c" color1, Iteminfo_ModRangeRemove(implicit)) ;add hidden text label as dummy to get the correct height
		LLKGui.GetPos(hwnd, &text_x, &text_y, &text_w, &text_h)
		height := (text_h <= UI.hSegment) ? UI.hSegment : text_h ;if mod-text consists of two lines, use that height, otherwise force standardized height
		hwnd := LLKGui.Add(v_GUI_name, "Text", "xp yp wp h" height " Border Center BackgroundTrans  c" color1, Iteminfo_ModRangeRemove(implicit)) ;add actual text label on top
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled Section  BackgroundBlack c" color, 100) ;place progress bar on top of text label (reversed stack-order)

		LLKGui.Add(v_GUI_name, "Text", "ys hp w" UI.wSegment/4 " Border 0x200 Center BackgroundTrans", "")
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack  c" color, 100) ;small rectangle that displays neutral/(un)desired
		vars.hwnd.iteminfo["implicit_" implicit] := hwnd

		Switch tier ;translate eldritch tiers and set colors
		{
			Case "lesser":
				color := tColors.4, tier := 6
			Case "greater":
				color := tColors.3, tier := 5
			Case "grand":
				color := tColors.2, tier := 4
			Case "exceptional":
				color := tColors.1, tier := 3
			Case "exquisite":
				color := "White", tier := 2
			Case "perfect":
				color := "White", tier := 1
			Default:
				color := tColors.0, tier := "#"
		}

		width := (v_type = "") ? UI.wSegment : UI.wSegment/2, color1 := (tier = 1 || tier = 2) ? "Red" : "Black" ;cell-width and text-color
		LLKGui.Add(v_GUI_name, "Text", "ys hp w" width " 0x200 Border Center BackgroundTrans c" color1, tier) ;text-cell
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack  c" color, 100) ;cell coloring

		If v_type ;implicit has a suitable icon
		{
			If !vars.pics.iteminfo[v_type]
				vars.pics.iteminfo[v_type] := LLK_ImageCache("img\GUI\item info\" v_type ".png",, UI.hSegment - 2)

			If (height <= UI.hSegment) ;if cell is single-line height, add regular cell
				hwnd := LLKGui.Add(v_GUI_name, "Picture", "ys Border BackgroundTrans ", (v_type != "") ? "HBitmap:*" vars.pics.iteminfo[v_type] : "")
			Else ;if cell is multi-line height, add taller cell and place icon in the middle
			{
				hwnd := LLKGui.Add(v_GUI_name, "Text", "ys wp hp Border BackgroundTrans ", "") ;dummy text-cell with a border (can't use icon-border for this case)
				LLKGui.Add(v_GUI_name, "Picture", "xp+1 yp+" height/2 - UI.hSegment/2 + 1 " BackgroundTrans", (v_type != "") ? "HBitmap:*" vars.pics.iteminfo[v_type] : "")
			}
			EUI_Position(ControlGetPos, &x, &y, , , hwnd) ;manually get coordinates of the appropriate control (can't use xp yp in the second case above)
			LLKGui.Add(v_GUI_name, "Progress", "x" x-1 " y" y-1 " w" UI.wSegment/2 " h" height " Disabled Border BackgroundBlack cBlack", 100)
		}
	}
	If item.implicits.Count()
		LLKGui.Add(v_GUI_name, "Progress", "xs w" UI.wSegment*UI.segments " Disabled h" UI.hDivider " Background" UI.cDivider, "") ;add divider-line to visually separate implicits

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// cluster-enchant area

	If item.cluster ;if item is a cluster jewel, add passive-skills and enchant info
	{
		highlight := Iteminfo_ModHighlight(V1StrReplace(item.cluster.enchant, "`n", ";"), 0, 1)
		If (highlight = 0) ;mod is neither desired nor undesired
			color := "Black"
		Else color := (highlight = 1) ? mColors.1 : mColors.2 ;determine which is the case

		main_text := LLKGui.Add(v_GUI_name, "Text", "xs Section Border Hidden Center BackgroundTrans w" UI.wSegment*(UI.segments - 1.25) " cWhite ", item.cluster.enchant) ;dummy panel to get the correct height
		LLKGui.GetPos(main_text, &check_x, &check_y, &check_w, &check_h)
		height := (check_h <= UI.hSegment) ? UI.hSegment : check_h, color1 := (color = "Black") ? "White" : "Black" ;get correct height, determine text-color
		hwnd_itemchecker_cluster_text := LLKGui.Add(v_GUI_name, "Text", "xp yp wp h" height " Border Center BackgroundTrans  c" color1, item.cluster.enchant) ;add actual text label
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" color, 100) ;add background color

		LLKGui.Add(v_GUI_name, "Text", "ys hp w" UI.wSegment*0.25 " Border Center BackgroundTrans cBlack", " ") ;small rectangle to set the mod to (un)desired
		hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled  BackgroundBlack c" color, 100)
		vars.hwnd.iteminfo["implicit_" item.cluster.enchant] := hwnd

		color := (item.cluster.passives >= item.cluster.optimal) ? tColors.1 : "404040", color1 := (color = tColors.1) ? "Black" : "White" ;determine cell- and text-color for passive-count
		LLKGui.Add(v_GUI_name, "Text", "ys hp w" UI.wSegment " Border 0x200 Center BackgroundTrans c" color1, -item.cluster.passives "/" (-item.cluster.max)) ;add text: passives/max passives
		LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled range" item.cluster.max "-" item.cluster.optimal " BackgroundBlack c" color, item.cluster.passives)
		If !V1InStr(clip, "rarity: normal") ;only add a divider if cluster jewel is not normal rarity
			LLKGui.Add(v_GUI_name, "Progress", "xs Background" UI.cDivider " h" UI.hDivider " w" UI.wSegment*UI.segments, "")
	}

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// explicit area

	unique := (item.rarity = Lang_Trans("items_unique")) ? 1 : 0, divider := 0 ;is item unique, has a divider been placed?
	roll_stats := V1Array(), roll_colors := V1Map(0, tColors[1], 10, tColors[2], 20, tColors[3], 30, tColors[4], 40, tColors[5], 50, tColors[6])
	Loop Parse clip2, "|" ;parse the item-info affix by affix
	{
		If (item.class != "base jewels")
			tier := unique ? "u" : V1InStr(A_LoopField, Lang_Trans("items_tier")) ? V1SubStr(A_LoopField, V1InStr(A_LoopField, Lang_Trans("items_tier")) + StrLen(Lang_Trans("items_tier")) + 1, 2) : V1InStr(A_LoopField, "{ master") ? "c" : "#", tier := V1InStr(tier, ")") ? V1StrReplace(tier, ")") : tier ;determine affix tier for non-jewel items
		Else tier := "?"

		outer_loopfield := A_LoopField
		v_mod := V1SubStr(A_LoopField, V1InStr(A_LoopField, "`n") + 1) ;text of the mod
		While V1InStr(v_mod, "`n(") ;remove info-text
			parse := V1SubStr(v_mod, V1InStr(v_mod, "`n(")), parse := V1SubStr(parse, 1, V1InStr(parse, ")")), v_mod := V1StrReplace(v_mod, parse)

		height := 0, name := unique ? "" : V1SubStr(A_LoopField, V1InStr(A_LoopField, "`"",,, 1) + 1, V1InStr(A_LoopField, "`"",,, 2) - V1InStr(A_LoopField, "`"",,, 1) - 1) ;height and name for the mod
		affix_type := V1InStr(A_LoopField, " Prefix Modifier ") ? "prefix" : "?", affix_type := V1InStr(A_LoopField, " Suffix Modifier ") ? "suffix" : affix_type
		search_class := V1InStr(item.class, " Flasks") ? "flasks" : IsObject(item.cluster) ? "cluster jewels" : item.class ;flasks and cluster-jewels need to be handled differently when looked up in the databases

		If (settings.iteminfo.affixinfo = 2) && (item.class != "base jewels") ;if item-levels are enabled, look them up in the databases
		{
			ilvl := "??" ;set placeholder ilvl
			If !IsObject(db.item_mods)
				DB_Load("item_mods")

			If !vars.poe_version
				For key, val in db.item_mods[db.item_mods.HasKey(search_class) ? search_class : "universal"]
					If (val.affix = name) && (val.type = affix_type)
					{
						For index, text in val.texts ; to avoid ambiguity, also check if the mod-texts match
							If !V1InStr(v_mod, text)
								Continue 2

						tag_check := 0
						For index, tag in item.tags ; to avoid ambiguity, also check if the tags match
							If LLK_HasVal(val.tags, tag, 1)
								tag_check += 1

						If !tag_check
							Continue

						ilvl := val.level
						Break
					}
		}
		v_mod := V1StrReplace(v_mod, Lang_Trans("mods_cluster_passive", 2) " "), v_mod := V1StrReplace(v_mod, Lang_Trans("mods_cluster_passive", 3) " ") ;trim cluster-jewel mod-texts

		If (settings.general.lang_client = "english") && (item.class = "base jewels") ;for base/generic jewels, look up mod-weights
		{
			If !IsObject(db.item_mods)
				DB_Load("item_mods")

			For key, val in db.item_mods["base jewels"]
			{
				If (val.affix = name) ;affix names match
				{
					For index, text in val.texts ;to avoid ambiguity, also check if the mod-texts match
					{
						If !V1InStr(v_mod, text)
							Continue 2
					}
					tags := db.item_bases.jewels[item.itembase]._tags ;tags also need to be checked because those influence the weights in some cases
					For index, tag in tags
					{
						If !Blank(LLK_HasVal(val.tags, tag))
						{
							tier := Format("{:0.0f}", val.weights[LLK_HasVal(val.tags, tag)]/10)
							Break
						}
					}
				}
			}
		}

		If !unique && (V1SubStr(A_LoopField, 1, 1) = "{") && V1InStr(A_LoopField, Lang_Trans("items_prefix"))
			divider -= 1
		If !unique && (V1SubStr(A_LoopField, 1, 1) = "{") && V1InStr(A_LoopField, Lang_Trans("items_suffix")) && (divider < 0)
		{
			LLKGui.Add(v_GUI_name, "Progress", "xs Section w" UI.segments*UI.wSegment " h" UI.hDivider " Background" UI.cDivider, 0) ;divider between pre- and suffixes
			divider := 1
		}

		check_rolls := V1Array(), minimum_rolls := V1Array(), maximum_rolls := V1Array()
		Loop Parse v_mod, "`n"
			check_rolls.Push(Iteminfo_ModRollCheck(A_LoopField, 1)), minimum_rolls.Push(V1Array("?", "?")), maximum_rolls.Push(V1Array("?", "?"))

		If vars.poe_version && !unique
		{
			tier_override := max_tier := "", item_tags := db.item_bases[item.class][item.itembase].tags
			If !IsObject(db.item_mods)
				DB_Load("item_mods")

			For kClass, oClass in db.item_mods ;check for clear-cut cases first, e.g. charms, flasks, etc.
				If V1InStr(item.class, kClass)
					For kModName, oModName in oClass
						If (iTier := v_max := LLK_HasVal(oModName, name,,,, 1)) && (oModName[iTier].text.Count() = check_rolls.Count())
						{
							For i, roll in oModName[iTier].text
							{
								If (roll.2.Count() = 1)
									modMinRoll := modMaxRoll := roll.2.1
								Else modMinRoll := roll.2.1, modMaxRoll := roll.2.2

								If !(Min(check_rolls[i].1, check_rolls[i].3) = modMinRoll && Max(check_rolls[i].1, check_rolls[i].3) = modMaxRoll)
									Continue 2
							}

							tier_override := (count := oModName.Count()) + 1 - iTier
							max_tier := v_max
							While IsNumber(oModName[max_tier + 1].level) && (item.ilvl >= oModName[max_tier + 1].level)
								max_tier += 1

							If (settings.iteminfo.roll_range = 2)
							{
								minimum_rolls := oModName.1.text.Clone()
								maximum_rolls := oModName[count].text.Clone()
							}
							Else If (settings.iteminfo.roll_range = 3)
							{
								minimum_rolls := oModName.1.text.Clone()
								maximum_rolls := oModName[max_tier].text.Clone()
							}

							max_tier := count + 1 - max_tier
							If (item.class != "jewels") && IsNumber(oModName[iTier].level)
								ilvl := oModName[iTier].level
							Break 2
						}

			For kModName, oModName in db.item_mods.universal ;check universal mod-list next
				If (iTier := v_max := v_min := LLK_HasVal(oModName, name,,,, 1)) && (oModName[iTier].text.Count() = check_rolls.Count())
				{
					For i, roll in oModName[iTier].text
					{
						If (roll.2.Count() = 1)
							modMinRoll := modMaxRoll := roll.2.1
						Else modMinRoll := roll.2.1, modMaxRoll := roll.2.2

						regex := V1StrReplace(roll.1, " ", ".")
						If !(Min(check_rolls[i].1, check_rolls[i].3) = modMinRoll && Max(check_rolls[i].1, check_rolls[i].3) = modMaxRoll && V1RegExMatch(v_mod, "i)" regex))
							Continue 2
					}

					max_tier0 := v_max
					If oModName[iTier].weights.unrestricted || Iteminfo_WeightCheck(oModName[iTier].weights, item_tags)
					{
						While IsObject(oModName[v_max + 1].weights)
							If Iteminfo_WeightCheck(oModName[v_max + 1].weights, item_tags)
								max_tier0 += IsNumber(oModName[v_max + 1].level) && (item.ilvl >= oModName[v_max + 1].level) ? 1 : 0, v_max += 1
							Else Break

						While IsObject(oModName[v_min - 1].weights)
							If Iteminfo_WeightCheck(oModName[v_min - 1].weights, item_tags)
								v_min -= 1
							Else Break

						minimum_rolls := oModName[v_min].text.Clone()
						maximum_rolls := oModName[(settings.iteminfo.roll_range = 3 && max_tier0) ? max_tier0 : v_max].text.Clone()

						If (item.class != "jewels") && IsNumber(oModName[iTier].level)
							ilvl := oModName[iTier].level
						If tier_override
							tier_override := "conflict", ilvl := "??", max_tier := 0
						Else
						{
							tier_override := v_max + 1 - iTier
							max_tier := v_max + 1 - max_tier0
						}
					}
					If V1RegExMatch(kModName, "i)^(abyss|essence)")
						max_tier := 0
				}

			If (tier_override != "conflict")
				For kModName, oModName in db.item_mods.exclusive ;check exclusive mod-list last
					If (iTier := v_max := v_min := LLK_HasVal(oModName, name,,,, 1)) && (oModName[iTier].text.Count() = check_rolls.Count())
					{
						For i, roll in oModName[iTier].text
						{
							If (roll.2.Count() = 1)
								modMinRoll := modMaxRoll := roll.2.1
							Else modMinRoll := roll.2.1, modMaxRoll := roll.2.2

							regex := V1StrReplace(roll.1, " ", ".")
							If !(Min(check_rolls[i].1, check_rolls[i].3) = modMinRoll && Max(check_rolls[i].1, check_rolls[i].3) = modMaxRoll && V1RegExMatch(v_mod, "i)" regex))
								Continue 2
						}

						max_tier0 := v_max
						If oModName[iTier].weights.unrestricted || Iteminfo_WeightCheck(oModName[iTier].weights, item_tags)
						{
							While IsObject(oModName[v_max + 1].weights)
								If Iteminfo_WeightCheck(oModName[v_max + 1].weights, item_tags)
									max_tier0 += IsNumber(oModName[v_max + 1].level) && (item.ilvl >= oModName[v_max + 1].level) ? 1 : 0, v_max += 1
								Else Break

							While IsObject(oModName[v_min - 1].weights)
								If Iteminfo_WeightCheck(oModName[v_min - 1].weights, item_tags)
									v_min -= 1
								Else Break

							minimum_rolls := oModName[v_min].text.Clone()
							maximum_rolls := oModName[(settings.iteminfo.roll_range = 3 && max_tier0) ? max_tier0 : v_max].text.Clone()

							If (item.class != "jewels") && IsNumber(oModName[iTier].level)
								ilvl := oModName[iTier].level
							If tier_override
								tier_override := "conflict", ilvl := "??", max_tier := 0
							Else
							{
								tier_override := v_max + 1 - iTier
								max_tier := v_max + 1 - max_tier0
							}
						}
						If V1RegExMatch(kModName, "i)^(abyss|essence)")
							max_tier := 0
					}
			tier_override := tier_override ? tier_override : "conflict"
		}

		highlights := "", color_t := "Black" ;track (un)desired highlighting for every part of hybrid mods
		Loop Parse v_mod, "`n" ;parse mod-text line by line
		{
			text_check := A_LoopField
			For ireplace, vreplace in V1Array("desecrated", "crafted", "fractured", "mutated")
				text_check := V1StrReplace(text_check, " (" vreplace ")")
			invert_check := (settings.iteminfo.roll_range = 1 || unique) * vars.iteminfo.inverted_mods.HasKey(Iteminfo_ModHighlight(A_LoopField, "parse"))
			rolls := Iteminfo_ModRollCheck(A_LoopField)
			If invert_check
				rolls[4] := rolls[1], rolls[1] := rolls[3], rolls[3] := rolls[4]
			rolls_val := Abs(rolls.2 - rolls.1), rolls_max := Abs(rolls.3 - rolls.1), valid_rolls := (!IsNumber(rolls.1 + rolls.2 + rolls.3) || !V1InStr(text_check, "(")) ? 0 : 1
			If unique && !valid_rolls ;for uniques, skip mod-parts that don't have a roll
				Continue
			min_roll := minimum_rolls[A_Index].2.1, max_roll := maximum_rolls[A_Index].2[maximum_rolls[A_Index].2.2 ? 2 : 1]

			If vars.poe_version && !unique && Lang_Match(text_check, vars.lang.mods_damage_flat, 0)
			{
				first := last := 0
				Loop Parse text_check
				{
					If !first && IsNumber(A_LoopField)
						first := A_Index
					If IsNumber(A_LoopField) || (A_LoopField = ")")
						last := A_Index
				}
				replace := V1SubStr(text_check, 1, last), replace := V1SubStr(replace, first)
				mod_text := V1StrReplace(text_check, replace, (V1InStr(text_check, "(") ? rolls.2 : V1SubStr(replace, 1, (check := V1InStr(replace, "(")) ? check - 1 : 10000)) . (settings.iteminfo.roll_range = 1 ? "(" rolls.1 "-" rolls.3 ")" : "(" min_roll "-" max_roll ")"))
			}
			Else
			{
				mod_text := text_check
				If vars.poe_version && !unique && !(settings.iteminfo.roll_range = 1)
				{
					first := last := 0
					Loop Parse text_check
					{
						If !first && IsNumber(A_LoopField)
							first := A_Index
						If IsNumber(A_LoopField) || (A_LoopField = ")")
							last := A_Index
					}
					replace := V1SubStr(mod_text, 1, last), replace := V1SubStr(replace, first)
					mod_text := V1StrReplace(mod_text, replace, (V1InStr(mod_text, "(") ? rolls.2 : (rolls.2 := V1SubStr(replace, 1, (check := V1InStr(replace, "(")) ? check - 1 : 10000))) . (settings.iteminfo.roll_range = 1 ? "(" rolls.1 "-" rolls.3 ")" : "(" min_roll "-" max_roll ")"))
				}
			}
			mod_text := (settings.iteminfo.modrolls ? Iteminfo_ModRangeRemove(mod_text) : mod_text) . (tier_override = "conflict" && !(settings.iteminfo.roll_range = 1) ? " (?)" : "")
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xs Section  Border Hidden Center w" . (UI.segments - (unique ? 1 : 1.25))*UI.wSegment, mod_text) ;dummy text-panel to gauge the required height of the text
			LLKGui.GetPos(hwnd, &text_x, &text_y, &text_w, &text_h)

			color := (invert_check && (rolls_val / rolls_max) * 100 != 0) ? "505000" : unique ? "994C00" : (settings.iteminfo.roll_range = 1) && !V1InStr(LLK_StringRemove(A_LoopField, " (fractured), (crafted), (mutated)"), "(") ? "303060" : "404040"
			color := !unique && !(settings.iteminfo.roll_range = 1) && (min_roll = max_roll) ? "303060" : color
			;if dummy text-panel is single-line, increase height slightly to make small cells square
			hwnd := LLKGui.Add(v_GUI_name, "Text", "xp yp wp h" . (text_h < UI.hSegment ? UI.hSegment : "p" ) " Section BackgroundTrans  Border Center" (invert_check && (rolls_val / rolls_max) * 100 = 0 ? " cCCCC00" : ""), mod_text) ;add actual text-panel with the correct size
			LLKGui.GetPos(hwnd, &text_x, &text_y, &text_w, &text_h) ;get position and size of the text-panel
			height += text_h ;sum up the heights of each line belonging to the same mod, so it can be used for the cells right next to them (highlight, tier, and potentially icon/ilvl)

			If !(settings.iteminfo.roll_range = 1) && !Blank(min_roll) && !Blank(max_roll) && V1InStr(min_roll . max_roll . rolls.2, ".") && (min_roll < 10 || max_roll < 10 || rolls.2 < 10)
				min_roll *= 100, max_roll *= 100, rolls.2 *= 100
			range := vars.poe_version && !(settings.iteminfo.roll_range = 1) && (tier_override != "conflict") && !unique && (min_roll != max_roll) ? min_roll "-" max_roll : "0-100"
			hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Section  Border Disabled BackgroundBlack range" range " c" color, (vars.poe_version && !(settings.iteminfo.roll_range = 1) && !unique && (min_roll != max_roll) ? (tier_override != "conflict" ? rolls.2 : 0) : (rolls_val / rolls_max) * 100))
			If V1InStr(text_check, "(") && (settings.iteminfo.roll_range = 1 || unique)
				vars.hwnd.iteminfo.inverted_mods[Iteminfo_ModHighlight(A_LoopField, "parse")] := hwnd

			If unique ;add roll-% to unique mods
			{
				color := "White", roll_percent := Format("{:0.0f}", rolls_val / rolls_max * 100), roll_percent := (roll_percent > 100) ? 100 : roll_percent
				For key, val in roll_colors
					color := (100 - roll_percent > key) ? val : color
				LLKGui.Add(v_GUI_name, "Text", "ys hp w" UI.wSegment " Border 0x200 BackgroundTrans Center c" (color = "White" ? "Red" : "Black"), roll_percent)
				roll_stats.Push(V1Array(rolls_val, rolls_max))
				LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Disabled Border BackgroundBlack c" color, 100)
			}
			Else ;add (un)desired rectangle for non-uniques
			{
				highlights .= highlight := Iteminfo_ModHighlight(A_LoopField) ;highlights = (un)desired highlighting for the whole mod-group, highlight = highlighting for the single part
				color := !highlight ? "Black" : (highlight = -2) ? mColors.4 : (highlight = -1) ? mColors.2 : (highlight = 1) ? mColors.1 : mColors.3 ;determine the right color
				LLKGui.Add(v_GUI_name, "Text", "ys hp w" UI.wSegment/4 " Border BackgroundTrans Center", " ") ;add the rectangle
				hwnd := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp  Disabled Border BackgroundBlack c" color, 100) ;color the rectangle
				vars.hwnd.iteminfo[LLK_StringRemove(A_LoopField, " (crafted), (fractured), (mutated)")] := hwnd ;store the rectangle's HWND and include the mod-text
			}
			If (A_Index = 1) ;for the first line within a group, store the coordinates so that the tier-cell can be placed right next to it
			{
				LLKGui.GetPos(hwnd, &text_x, &text_y, &text_w, &text_h)
				x := text_x + text_w, y := text_y
			}
		}

		If !unique ;add tier and icon/ilvl-cells for non-uniques
		{
			;determine the right color for the cells
			If V1InStr(outer_loopfield, "{ fractured")
			{
				color := tColors.7 ;fractured mods have a specific color
				If V1InStr(highlights, "+",,, LLK_InStrCount(A_LoopField, "`n")) && ((tier = 1) || item.class = "base jewels") ;if the fractured mod is also desired, add red highlighting to the text and make it bold
				{
					color_t := "Red"
					LLKGui.Font(v_GUI_name, "bold")
				}
			}
			Else If V1InStr(highlights, "-",,, LLK_InStrCount(A_LoopField, "`n")) && settings.iteminfo.override ;if the override-option is enabled and the mod is undesired, apply t6 color
				color := mColors.2
			Else If V1InStr(highlights, "+",,, LLK_InStrCount(A_LoopField, "`n")) && (item.class = "base jewels") ;if the item is a base/generic jewel and the mod is desired, override cell colors with t1 color
				color := mColors.1
			Else If V1InStr(highlights, "+",,, LLK_InStrCount(A_LoopField, "`n")) && (tier = 1 || tier = "#") ;if the mod is desired and t1 or untiered, apply white background and red text (Neversink's t1 color-scheme)
				color := "White", color_t := "Red"
			Else If (item.class = "base jewels") ;for base/generic jewel mods, use shades of gray (lighter shade = lower weight/probability)
				color := IsNumber(tier) ? 119-tier*2 . 119-tier*2 . 119-tier*2 : "Black", color_t := (tier < 10) ? "Red" : "White"
			Else color := V1InStr("c#", tier) ? tColors.0 : (tier >= 6) ? tColors.6 : IsNumber(tier) ? tColors[tier] : "Black"

			affixinfo := settings.iteminfo.affixinfo
			label := !(V1InStr(A_LoopField, "attack speed") && V1InStr(outer_loopfield, "of infamy")) && Iteminfo_ModgroupCheck(name) ? Iteminfo_ModgroupCheck(name) : Iteminfo_ModCheck(v_mod, item.type), label := V1InStr(outer_loopfield, "{ master") ? "mastercraft" : label ;check for suitable icon
			width := (label && affixinfo = 1 || affixinfo = 2 && item.class != "base jewels" && ilvl != "??" || affixinfo = 3 && max_tier) ? UI.wSegment/2 : UI.wSegment ;determine the width of the cell, and whether it needs to be divided into two parts
			width := (settings.iteminfo.override && V1InStr(highlights, "-",,, LLK_InStrCount(A_LoopField, "`n")) && !V1InStr(outer_loopfield, "{ fractured")) ? UI.wSegment : width

			If (affixinfo = 3 && tier = max_tier) && V1InStr(highlights, "+",,, LLK_InStrCount(A_LoopField, "`n"))
				width := UI.wSegment, color := "White", color_t := "Red"

			LLKGui.Add(v_GUI_name, "Text", "x" x " y" y " h" height " w" width " BackgroundTrans Border Center c" (color = "black" ? "White" : color_t) . (height <= UI.hSegment ? "" : " 0x200"), tier) ;add tier-cell
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border Disabled BackgroundBlack c" color, 100)
			LLKGui.Font(v_GUI_name, "norm")

			If (width < UI.wSegment) && (label && affixinfo = 1 || affixinfo = 2 && item.class != "base jewels" && ilvl != "??" || affixinfo = 3 && max_tier) ;divide tier-cell if necessary (to add icon/ilvl)
			{
				If !vars.pics.iteminfo[label]
					vars.pics.iteminfo[label] := LLK_ImageCache("img\GUI\item info\" label (V1RegExMatch(label, "i)abyss|essence") ? vars.poe_version : "") ".png",, UI.hSegment - 2)

				If (height <= UI.hSegment) ;if the mod is single-line, enforce standardized height for the cell
				{
					If (affixinfo = 2 && item.class != "base jewels" && ilvl != "??")
						hwnd := LLKGui.Add(v_GUI_name, "Text", "ys h" UI.hSegment " wp Border Center BackgroundTrans  c" . (ilvl >= settings.iteminfo.ilevels.1 && (settings.iteminfo.colors_ilvl.1 = "ffffff") ? "Red" : "Black"), ilvl) ;cont
					Else If (label && affixinfo = 1)
						hwnd := LLKGui.Add(v_GUI_name, "Picture", "ys Border BackgroundTrans ", "HBitmap:*" vars.pics.iteminfo[label]) ;add icon-cell
					Else If (affixinfo = 3 && max_tier)
						hwnd := LLKGui.Add(v_GUI_name, "Text", "ys h" UI.hSegment " wp Border Center BackgroundTrans ", max_tier)
				}
				Else ;if the mod is multi-line, add a taller cell
				{
					If (affixinfo = 2 && item.class != "base jewels" && ilvl != "??")
						hwnd := LLKGui.Add(v_GUI_name, "Text", "x+0 wp hp 0x200 Center Border BackgroundTrans  c" . (ilvl >= settings.iteminfo.ilevels.1 && (settings.iteminfo.colors_ilvl.1 = "ffffff") ? "Red" : "Black"), ilvl)
					Else If (label && affixinfo = 1)
					{
						hwnd := LLKGui.Add(v_GUI_name, "Text", "x+0 wp hp Border BackgroundTrans ", "") ;add dummy text-panel with borders (can't use icon's borders for taller cells)
						LLKGui.Add(v_GUI_name, "Picture", "xp+1 yp+" height/2 - UI.hSegment/2 + 1 " BackgroundTrans", "HBitmap:*" vars.pics.iteminfo[label]) ;add icon-cell
					}
					Else If (affixinfo = 3 && max_tier)
						hwnd := LLKGui.Add(v_GUI_name, "Text", "x+0 wp hp 0x200 Border Center BackgroundTrans ", max_tier)
				}
				EUI_Position(ControlGetPos, &x, &y, , , hwnd) ;get the cells coordinates to place progress-control right onto it (can't use xp yp in cases with taller cells that also contain an icon)
				If (affixinfo = 2 && item.class != "base jewels" && ilvl != "??") && !V1InStr(outer_loopfield, "{ fractured") ;get the correct color for the ilvl (unless the mod is fractured)
				{
					For index, level in settings.iteminfo.ilevels
						If (ilvl >= level)
						{
							color := settings.iteminfo.colors_ilvl[index]
							Break
						}
						Else If (ilvl <= settings.iteminfo.ilevels.8)
						{
							color := settings.iteminfo.colors_ilvl.8
							Break
						}
					LLKGui.Add(v_GUI_name, "Progress", "x" x-1 " y" y-1 " w" UI.wSegment/2 " h" height " Disabled Border BackgroundBlack c" color, 100)
				}
				Else LLKGui.Add(v_GUI_name, "Progress", "x" x-1 " y" y-1 " w" UI.wSegment/2 " h" height " Disabled Border BackgroundBlack cBlack", 100)
			}
		}
	}

	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
	;////////////////////////////////////////// unique drop-tier and roll-health

	If unique
	{
		If !IsObject(db.item_drops)
			DB_Load("item_drops")

		;If roll_stats.Count()
		;	Gui, %GUI_name%: Add, Progress, % "xs w" UI.wSegment*UI.segments " Disabled h" UI.hDivider " BackgroundWhite",
		If db.item_drops[V1StrReplace(item.name, "foulborn ")]
			drop_tier := (StrLen(db.item_drops[V1StrReplace(item.name, "foulborn ")]) > 2) ? Lang_Trans("iteminfo_drop_" db.item_drops[V1StrReplace(item.name, "foulborn ")]) : db.item_drops[V1StrReplace(item.name, "foulborn ")]
		Else drop_tier := Lang_Trans("iteminfo_drop_unknown")
		segments := 1, sFiller := UI.segments - (roll_stats.Count() > 1 ? 1 : 0)
		LLK_PanelDimensions(V1Array(LLK_StringCase(drop_tier " " Lang_Trans("items_unique"))), settings.iteminfo.fSize, &wDrop, &hDrop,,, 1)
		While (wDrop >= UI.wSegment * segments)
			segments += 0.25
		wDrop := UI.wSegment * segments, sFiller -= segments, roll_stats_val := roll_stats_max := 0
		For index, roll in roll_stats
			roll_stats_val += roll.1, roll_stats_max += roll.2
		roll_stats_average := Format("{:0.0f}", (roll_stats_val / roll_stats_max) * 100)
		LLKGui.Show(v_GUI_name, "NA x10000 y10000")
		EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.iteminfo.main)
		LLKGui.Hide(v_GUI_name)
		If (w >= 50) || qual_scaling
			LLKGui.Add(v_GUI_name, "Text", "xs Section Border Right BackgroundTrans cWhite w" UI.wSegment * sFiller, "")
		color := V1InStr(drop_tier, "0") ? "White" : (StrLen(drop_tier) = 2) ? tColors[V1SubStr(drop_tier, 2, 1)] : tColors[0]
		If !Blank(drop_tier)
		{
			LLKGui.Add(v_GUI_name, "Text", "ys Border Center BackgroundTrans w" wDrop " c" (color = "White" ? "Red" : "Black"), LLK_StringCase(drop_tier " " Lang_Trans("items_unique")))
			LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack c" color, 100)
		}
		;Gui, %GUI_name%: Add, Text, % "ys Border Center BackgroundTrans cWhite w" wPercent, % Lang_Trans("iteminfo_roll_percent")
		color := "White"
		For key, val in roll_colors
			color := (100 - roll_stats_average > key) ? val : color
		If (roll_stats.Count() > 1)
		{
			LLKGui.Add(v_GUI_name, "Text", "ys Border Center BackgroundTrans w" UI.wSegment " c" (color = "White" && roll_stats.Count() ? "Red" : "Black"), roll_stats_average)
			hwnd_roll_percent_total_back := LLKGui.Add(v_GUI_name, "Progress", "xp yp wp hp Border BackgroundBlack  c" (!roll_stats.Count() ? tColors[0] : color), 100)
		}
	}

	If qual_scaling && !V1RegExMatch(item.name, "i)morior|tabula") && (item.type = "attack" && item.damage.phys.1 || item.type = "defense")
	{
		colors := V1Map("armour", "804040", "evasion", "408040", "energy", "404080", "phys", "black"), v_object := (item.type = "attack") ? item.damage : item.defenses
		sockets := Max(V1RegExMatch(item.class, "i)body.armour|quarterstaves|two.hand|bow|talisman") ? 2 : 1, item.sockets)
		LLKGui.Add(v_GUI_name, "Text", "Section xs Border Right w" Max(UI.Segments - (sockets + 1)/2 - (sockets + 1) * v_object.Count(), 0) * UI.wSegment " h" UI.hSegment, Lang_Trans("iteminfo_qual_scaling") " ")
		For outer, currency in V1Array((item.type = "defense" ? "scraps" : "whetstone"), "greater_iron", "greater_iron2", "greater_iron3", "greater_iron4")
		{
			If (outer > sockets + 1) || (outer = 2 && sockets = 4 && v_object.Count() > 1)
				Continue
			If !vars.pics.iteminfo[currency]
				vars.pics.iteminfo[currency] := LLK_ImageCache("img\GUI\item info\" currency ".png",, UI.hSegment - 2)

			LLKGui.Add(v_GUI_name, "Picture", "ys Border", "HBitmap:*" vars.pics.iteminfo[currency])
			If (item.type = "defense")
			{
				For index, def in V1Array("armour", "evasion", "energy")
					If item.defenses[def]
					{
						LLKGui.Add(v_GUI_name, "Text", "ys hp Border BackgroundTrans Center w" UI.wSegment, item.defenses[def][outer])
						LLKGui.Add(v_GUI_name, "Progress", "Disabled xp yp wp hp Border BackgroundBlack c" colors[def], 100)
					}
			}
			Else
				For index, dmg in V1Array("phys")
					If item.damage[dmg]
						LLKGui.Add(v_GUI_name, "Text", "ys hp Border BackgroundTrans Center w" UI.wSegment, item.damage[dmg][outer])
		}
	}

	LLKGui.Show(v_GUI_name, "NA AutoSize x10000 y10000") ;show the GUI outside the monitor's area to get dimensions
	EUI_Position(WinGetPos, , , &w, &h, "ahk_id " vars.hwnd.iteminfo.main)
	If (settings.general.input_method = 2)
	{
		xPos := vars.monitor.x + vars.client.xc + vars.client.h * 0.174 - w
		yPos := vars.monitor.y + vars.client.yc + vars.client.h * 0.104 - h//2
	}
	Else If (vars.iteminfo.UI.xPos != "") ;if tooltip is being refreshed to apply changes in settings, use previous coordinates
	{
		xPos := vars.iteminfo.UI.xPos, yPos := vars.iteminfo.UI.yPos
		xPos := (xPos + w > vars.client.x + vars.client.w) ? vars.client.x + vars.client.w - w : xPos
		yPos := (yPos + h > vars.client.y + vars.client.h) ? vars.client.y + vars.client.h - h : yPos
	}
	Else ;otherwise, place tooltip to the left and above the cursor
	{
		xPos := vars.general.xMouse, yPos := vars.general.yMouse
		xPos := (xPos - w - vars.client.w/200 < vars.client.x) ? vars.client.x : xPos - w - vars.client.w/200
		yPos := (yPos - h - vars.client.h/100 < vars.client.y) ? vars.client.y : yPos - h - vars.client.h/100
	}
	LLKGui.Show(v_GUI_name, "NA x" xPos " y" yPos)
	LLK_Overlay(vars.hwnd.iteminfo.main, "show",, v_GUI_name), LLK_Overlay(hwnd_old, "destroy")

	If (w < UI.wSegment) ;if the tooltip is tiny, it contains no information (item was either not supported or doesn't have anything worthwhile to display, e.g. unscalable uniques)
		LLK_ToolTip(Lang_Trans("ms_item-info") ": " Lang_Trans("global_nothing"), 1.5,,,, "yellow"), Iteminfo_Close()
}

Iteminfo_Close(mode := 0) ;closes the tooltip and potential markers, and removes HWNDs
{
	global vars, settings

	LLK_Overlay(vars.hwnd.iteminfo.main, "destroy")
	If mode
	{
		For index in vars.hwnd.iteminfo_markers
			LLKGui.Destroy("iteminfo_marker" index)
		vars.hwnd.Delete("iteminfo_markers")
	}
}

Iteminfo_Compare(v_string, item_type := "") ;takes a string with item-stats and returns a summary-string for comparisons
{
	global vars, settings, db
	__dynamic := V1Map()
	Parse := v_loop := loopfield_copy := gear_clip := loopfield_original := parse_name := ""
	resists := "cold,lightning,fire,chaos"
	attributes := "strength,dexterity,intelligence"
	result := V1Map()

	Loop Parse resists, "`,"
		result["to_" A_LoopField "_resistance"] := 0 ;set stats to 0 as a baseline

	Loop Parse attributes, "`,"
		result["to_" A_LoopField] := 0 ;set stats to 0 as a baseline

	Loop Parse v_string, "`n", "`r" ;remove roll-ranges from the item-data
	{
		If V1InStr(A_LoopField, "{") || (A_LoopField = "")
			continue
		Loop LLK_InStrCount(A_LoopField, "(")
			__dynamic["parse_remove" A_Index] := V1SubStr(A_LoopField, V1InStr(A_LoopField, "(",,, A_Index), V1InStr(A_LoopField, ")",,, A_Index) - V1InStr(A_LoopField, "(",,, A_Index) + 1)
		v_loop := 1
		parse := A_LoopField
		loopfield_copy := A_LoopField
		While V1InStr(parse, __dynamic["parse_remove" v_loop]) && (__dynamic["parse_remove" v_loop] != "")
		{
			If (A_Index > LLK_InStrCount(loopfield_copy, "("))
				break
			parse := V1InStr(parse, " " __dynamic["parse_remove" v_loop]) ? V1StrReplace(parse, " " __dynamic["parse_remove" v_loop]) : V1StrReplace(parse, __dynamic["parse_remove" v_loop])
			v_loop += 1
		}
		gear_clip .= parse "`n" ;create new string without roll-ranges
	}

	Loop Parse gear_clip, "`n" ;parse the new string
	{
		If (A_LoopField = "") || ((item_type = "attack") && V1InStr(A_LoopField, "adds ") && V1InStr(A_LoopField, "damage") && !V1InStr(A_LoopField, "spell")) || ((item_type = "attack") && V1InStr(A_LoopField, "increased physical damage"))
			continue

		loopfield_original := A_LoopField
		If (V1InStr(A_LoopField, "adds") || V1InStr(A_LoopField, "added")) && V1InStr(A_LoopField, "to") ;mods with 'x to y' need a backup string to save their text (because of reasons I can't fully remember)
		{
			loopfield_copy := A_LoopField
			Loop Parse loopfield_copy
			{
				If (A_Index = 1)
					loopfield_copy := ""
				If LLK_IsType(A_LoopField, "alpha")
					loopfield_copy .= V1StrReplace(A_LoopField, " ", "_")
			}
		}
		While V1InStr(loopfield_copy, "__")
			loopfield_copy := V1StrReplace(loopfield_copy, "__", "_")
		While (V1SubStr(loopfield_copy, 1, 1) = "_")
			loopfield_copy := V1SubStr(loopfield_copy, 2)

		Loop Parse (V1InStr(A_LoopField, "adds") || V1InStr(A_LoopField, "added")) && V1InStr(A_LoopField, "to") ? V1StrReplace(A_LoopField, " to ", "|",, 1) : A_LoopField
		{
			If (A_Index = 1)
			{
				parse := ""
				parse_name := ""
			}
			If IsNumber(A_LoopField) || (A_LoopField = "|") || (A_LoopField = ".")
				parse .= A_LoopField
			If LLK_IsType(A_LoopField, "alpha")
				parse_name .= V1StrReplace(A_LoopField, " ", "_")
			;If (A_LoopField = "%")
			;	parse_name .= "percent_"
		}
		If V1InStr(parse, "|")
			parse := Format("{:0.0f}", (V1SubStr(parse, 1, V1InStr(parse, "|") - 1) + V1SubStr(parse, V1InStr(parse, "|") + 1)) / 2)

		While V1InStr(parse_name, "__")
			parse_name := V1StrReplace(parse_name, "__", "_")
		While (V1SubStr(parse_name, 1, 1) = "_")
			parse_name := V1SubStr(parse_name, 2)

		If (parse = "") ;if mod is not numeric, save it as 'absolute', e.g. "hits cannot be evaded"
			__dynamic[parse_name] := "absolute"
		Else
		{
			If V1InStr(parse_name, "all_attributes") ;if the mod is +x to all attributes, add x to every attribute
			{
				Loop Parse attributes, "`,"
					result["to_" A_LoopField] += parse
			}
			Else If (V1InStr(parse_name, "strength") || V1InStr(parse_name, "dexterity") || V1InStr(parse_name, "intelligence")) && V1InStr(parse_name, "and") ;for hybrid attribute-mods, add x to the corresponding attributes
			{
				Loop Parse attributes, "`,"
				{
					If V1InStr(parse_name, A_LoopField)
						result["to_" A_LoopField] += parse
				}
				continue
			}
			Else If V1InStr(parse_name, "all_elemental") && !V1InStr(parse_name, "minion") ;for all-res mods, add x to every resistance
			{
				Loop Parse resists, "`,"
				{
					If (A_LoopField = "chaos")
						continue
					result["to_" A_LoopField "_resistance"] += parse
				}
				continue
			}
			Else If (V1InStr(parse_name, "resistance") && V1InStr(parse_name, "and") && !V1InStr(parse_name, "minion") && !V1InStr(parse_name, "maximum")) ;for hybrid res-mods, add x to the corresponding resistances
			{
				Loop Parse resists, "`,"
				{
					If V1InStr(parse_name, A_LoopField)
						result["to_" A_LoopField "_resistance"] += parse
				}
				continue
			}
			Else
			{
				If (V1InStr(loopfield_original, "adds") || V1InStr(loopfield_original, "added")) && V1InStr(loopfield_original, "to")
					__dynamic[loopfield_copy] := (IsNumber(__dynamic[loopfield_copy]) ? __dynamic[loopfield_copy] : 0) + parse
				Else __dynamic[parse_name] := (IsNumber(__dynamic[parse_name]) ? __dynamic[parse_name] : 0) + parse
			}
		}
		If (V1InStr(loopfield_original, "adds") || V1InStr(loopfield_original, "added")) && V1InStr(loopfield_original, "to")
			result[loopfield_copy] := __dynamic[loopfield_copy]
		Else result[parse_name] := __dynamic[parse_name]
	}

	For key, val in result ;parse all results and store them in a string
	{
		If (A_Index = 1)
			v_string := ""
		v_string .= key "=" val "`n"
	}
	While (V1SubStr(v_string, 0) = "`n")
		v_string := V1SubStr(v_string, 1, -1)
	Return v_string
}

Iteminfo_ModgroupCheck(name, mode := 0) ;check the affix-name to determine if the mods belongs to a certain mod-group
{
	global vars, settings
	__dynamic := V1Map()
	parse := ""
	If (settings.general.lang_client != "english")
		Return

	If !vars.poe_version
		parse := "abyss,bestiary,delve,incursion,syndicate,shaper,elder,crusader,redeemer,hunter,warlord,essence,infamous"
	Else parse := "abyss,essence"

	__dynamic["abyss"] := (vars.poe_version ? V1Array("veiled", "amanamu", "kurgal", "ulaman", "lightless") : V1Array("abyssal"))
	__dynamic["bestiary"] := V1Array("saqawal", "farrul", "craiceann", "fenumus")
	__dynamic["delve"] := V1Array("subterranean", "of the underground")
	__dynamic["incursion"] := V1Array("Citaqualotl", "Guatelitzi", "Matatl", "Tacati", "Topotante", "Xopec")
	__dynamic["syndicate"] := V1Array("chosen", "veil", "of the order")
	__dynamic["shaper"] := V1Array("shaper", "shaping")
	__dynamic["elder"] := V1Array("elder")
	__dynamic["crusader"] := V1Array("crusader", " crusade")
	__dynamic["redeemer"] := V1Array("redeemer", "redemption")
	__dynamic["hunter"] := V1Array("hunter's", " hunt")
	__dynamic["warlord"] := V1Array("warlord", "conquest")
	__dynamic["essence"] := V1Array("essences", " essence")
	__dynamic["infamous"] := V1Array("infamous", "of infamy")

	Loop Parse parse, "`,"
		For key, val in __dynamic[A_LoopField]
			If V1InStr(name, val) && !V1InStr(name, "flame shaper's")
				Return A_LoopField
}

Iteminfo_ModHighlight(v_string, mode := 0, implicit := 0) ;check if mod is highlighted or blacklisted
{
	global vars, settings

	ErrorLevel := ""
	item := vars.iteminfo.item, highlight := vars.iteminfo.highlight, blacklist := vars.iteminfo.blacklist ;short-cut variables
	itemchecker_highlight_parse := "+-.()%", itemchecker_rule_applies := ""
	implicit_check := !implicit ? "global" : "implicits" ;simple flag to facilitate handling objects
	v_string := V1InStr(v_string, ":") ? V1SubStr(v_string, V1InStr(v_string, ":") + 2) : v_string, v_string := V1StrReplace(v_string, "`n", ";")
	v_string := V1StrReplace(v_string, " (fractured)"), v_string := V1StrReplace(v_string, " (crafted)"), v_string := V1StrReplace(v_string, " (mutated)")

	If Lang_Match(v_string, vars.lang.mods_eldritch_targets, 0) ;remove singular/plural distinction from this mod so they don't have to be highlighted as (un)desired separately
		For index, val in vars.lang.mods_eldritch_targets
			v_string := (A_Index = 1) ? "" : v_string, v_string .= val

	v_string := Iteminfo_ModRangeRemove(v_string)
	Loop Parse v_string ;parse string handed to function character by character
	{
		If (A_Index = 1)
			v_string := "" ;clear string
		If !IsNumber(A_LoopField) && !V1InStr(itemchecker_highlight_parse, A_LoopField) ;remove numbers and numerical signs
			v_string .= A_LoopField
	}

	While (V1SubStr(v_string, 1, 1) = " ")
		v_string := V1SubStr(v_string, 2)
	While (V1SubStr(v_string, 0, 1) = " ")
		v_string := V1SubStr(v_string, 1, -1)
	While V1InStr(v_string, "  ")
		v_string := V1StrReplace(v_string, "  ", " ")

	v_string := V1StrReplace(v_string, "; ", ";")

	If (mode = "parse")
		Return v_string

	If !implicit ;if mod is not an implicit, check if global rules/overrides apply
	{
		If settings.iteminfo.rules.hitgain && (V1InStr(v_string, "life per enemy") || V1InStr(v_string, "mana per enemy"))
			itemchecker_rule_applies := -1
		If settings.iteminfo.rules.spells && (V1InStr(v_string, " to spell") || (V1InStr(v_string, "spell damage") && !V1InStr(v_string, "suppress") && !V1InStr(v_string, "block")) || V1InStr(v_string, " for spell") || V1InStr(v_string, "spell skill") || V1InStr(v_string, "added spell") || (V1InStr(v_string, "with spell") && !V1InStr(v_string, "gain ")))
			itemchecker_rule_applies := -1
		If settings.iteminfo.rules.attacks && (V1InStr(v_string, "increased physical damage") || (V1InStr(v_string, "adds") && V1InStr(v_string, " damage") && !V1InStr(v_string, "to spell") && (item.type = "attack")) || ((V1InStr(v_string, "increased") || V1InStr(v_string, "added") || V1InStr(v_string, "adds")) && (V1InStr(v_string, "with") && !V1InStr(v_string, "speed") || V1InStr(v_string, "to")) && V1InStr(v_string, " attack")) || V1InStr(v_string, "attack damage"))
			itemchecker_rule_applies := -1
		If settings.iteminfo.rules.crit && (V1InStr(v_string, "critical strike"))
			itemchecker_rule_applies := -1

		If (item.type = "attack") || (itemchecker_rule_applies != "")
		{
			If (itemchecker_rule_applies = "") && settings.iteminfo.rules.res_weapons && (V1InStr(v_string, "resistance") && !V1InStr(v_string, "penetrate"))
				itemchecker_rule_applies := -1
			If (itemchecker_rule_applies != "")
			{
				If (mode != 0)
				{
					LLK_ToolTip(Lang_Trans("iteminfo_ruleblock"),,,,, "red")
					Return -1
				}
				Return itemchecker_rule_applies
			}
		}

		If (item.type = "defense") || (item.type = "jewelry")
		{
			If settings.iteminfo.rules.res && V1InStr(v_string, "to ") && V1InStr(v_string, " resistance") && !V1InStr(v_string, "minion")
				itemchecker_rule_applies := "+1"
			If (itemchecker_rule_applies != "")
			{
				If (mode != 0)
				{
					LLK_ToolTip(Lang_Trans("iteminfo_ruleblock"),,,,, "red")
					Return -1
				}
				Return itemchecker_rule_applies
			}
		}
	}

	If (mode = 0) ;check if mod is highlighted/blacklisted in order to determine color
	{
		If !implicit && (item.class != "") && (item.class_copy != "")
		{
			If highlight[item.class_copy].HasKey(v_string) ;explicit is marked as desired (class-specific)
				Return +2
			Else If blacklist[item.class_copy].HasKey(v_string) ;explicit is marked as undesired (class-specific)
				Return -2
		}
		If implicit && !highlight.implicits.HasKey(v_string) && !blacklist.implicits.HasKey(v_string) ;implicit is not marked
			Return 0
		If !implicit && !highlight.global.HasKey(v_string) && !blacklist.global.HasKey(v_string) && !highlight[item.class].HasKey(v_string) && !blacklist[item.class].HasKey(v_string) ;explicit is not marked
			Return 0
		Else If highlight[implicit_check].HasKey(v_string) ;mod is desired (global)
			Return +1
		Else If blacklist[implicit_check].HasKey(v_string) ;mod is undesired (global)
			Return -1
	}

	If (mode = 1) ;mod was left-clicked
	{
		If !implicit && (highlight[item.class_copy].HasKey(v_string) || blacklist[item.class_copy].HasKey(v_string))
		{
			LLK_ToolTip(Lang_Trans("iteminfo_clearfirst"), 1.5,,,, "yellow")
			Return -1
		}
		If !IsObject(highlight[implicit_check])
			highlight[implicit_check] := V1Map()
		If !highlight[implicit_check].HasKey(v_string) ;mod is not highlighted: add it to highlighted mods and save
		{
			highlight[implicit_check][v_string] := 1
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "highlight" : "highlight implicits")
			If blacklist[implicit_check].HasKey(v_string) ;if mod was previously blacklisted, remove it from there and save the blacklist
			{
				blacklist[implicit_check].Delete(v_string)
				ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "blacklist" : "blacklist implicits")
			}
			Return 1
		}
		Else ;mod is highlighted: remove it from highlighted mods and save
		{
			highlight[implicit_check].Delete(v_string)
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "highlight" : "highlight implicits")
			Return 0
		}
	}
	Else If (mode = -1) ;mod was long-leftclicked
	{
		If !IsObject(highlight[item.class_copy])
			highlight[item.class_copy] := V1Map()
		If !highlight[item.class_copy].HasKey(v_string) ;mod is not highlighted: add it to class-specific highlighted mods and save
		{
			highlight[item.class_copy][v_string] := 1
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "highlight " item.class_copy)
			If blacklist[item.class_copy].HasKey(v_string) ;if mod was previously blacklisted, remove it from there and save the blacklist
			{
				blacklist[item.class_copy].Delete(v_string)
				ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "blacklist " item.class_copy)
			}
			Return 2
		}
		Else ;mod is highlighted: remove it from class-specific highlighted mods and save
		{
			highlight[item.class_copy].Delete(v_string)
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "highlight " item.class_copy)
			Return 0
		}
	}
	If (mode = 2) ;mod was right-clicked
	{
		If !implicit && (blacklist[item.class_copy].HasKey(v_string) || highlight[item.class_copy].HasKey(v_string))
		{
			LLK_ToolTip(Lang_Trans("iteminfo_clearfirst"), 1.5,,,, "yellow")
			Return -1
		}
		If !IsObject(blacklist[implicit_check])
			blacklist[implicit_check] := V1Map()
		If !blacklist[implicit_check].HasKey(v_string) ;mod is not blacklisted: add it to blacklisted mods and save
		{
			blacklist[implicit_check][v_string] := 1
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "blacklist" : "blacklist implicits")
			If highlight[implicit_check].HasKey(v_string) ;if mod was previously highlighted, remove it from there and save the highlights
			{
				highlight[implicit_check].Delete(v_string)
				ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "highlight" : "highlight implicits")
			}
			Return 1
		}
		Else ;mod is blacklisted: remove it from blacklisted mods and save
		{
			blacklist[implicit_check].Delete(v_string)
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[implicit_check]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, !implicit ? "blacklist" : "blacklist implicits")
			Return 0
		}
	}
	Else If (mode = -2) ;mod was long-rightclicked
	{
		If !IsObject(blacklist[item.class_copy])
			blacklist[item.class_copy] := V1Map()
		If !blacklist[item.class_copy].HasKey(v_string) ;mod is not blacklisted: add it to class-specific blacklisted mods and save
		{
			blacklist[item.class_copy][v_string] := 1
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "blacklist " item.class_copy)
			If highlight[item.class_copy].HasKey(v_string) ;if mod was previously highlighted, remove it from there and save the highlights
			{
				highlight[item.class_copy].Delete(v_string)
				ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(highlight[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "highlight " item.class_copy)
			}
			Return 2
		}
		Else ;mod is blacklisted: remove it from class-specific blacklist and save
		{
			blacklist[item.class_copy].Delete(v_string)
			ErrorLevel := EUI_Status(IniWrite, Iteminfo_ModHighlightString(blacklist[item.class_copy]), "ini" vars.poe_version "\item-checker.ini", "highlighting " settings.iteminfo.profile, "blacklist " item.class_copy)
			Return 0
		}
	}
}

Iteminfo_ModHighlightString(v_object) ;dump highlighting info into a string in order to save it in the ini-file
{
	v_string := ""
	For key in v_object
		v_string .= "|" key "|"
	Return v_string
}

Iteminfo_ModInvert(cHWND)
{
	global vars, settings

	v_string := ""
	v_mod := LLK_HasVal(vars.hwnd.iteminfo.inverted_mods, cHWND)

	If V1InStr(A_ThisHotkey, "RButton") && !vars.iteminfo.inverted_mods[v_mod] || V1InStr(A_ThisHotkey, "LButton") && vars.iteminfo.inverted_mods[v_mod]
		Return

	If V1InStr(A_ThisHotkey, "RButton")
		vars.iteminfo.inverted_mods.Delete(v_mod)
	Else vars.iteminfo.inverted_mods[v_mod] := 1
	For key, val in vars.iteminfo.inverted_mods
		v_string .= "|" key "|"
	ErrorLevel := EUI_Status(IniWrite, v_string, "ini" vars.poe_version "\item-checker.ini", "inverted mods", "invert")
	Iteminfo(1)
}

Iteminfo_ModRangeRemove(v_string) ;takes mod-text string and returns it without roll-ranges
{
	__dynamic := V1Map()
	removed_text := ""
	If !V1InStr(v_string, "(")
		Return v_string

	Loop LLK_InStrCount(v_string, "(")
	{
		__dynamic["parse_remove" A_Index] := V1SubStr(v_string, V1InStr(v_string, "(",,, A_Index), V1InStr(v_string, ")",,, A_Index) - V1InStr(v_string, "(",,, A_Index) + 1)
		removed_text .= __dynamic["parse_remove" A_Index] ","
	}
	v_loop := 1
	parse := v_string
	string_copy := v_string
	While V1InStr(parse, __dynamic["parse_remove" v_loop]) && (__dynamic["parse_remove" v_loop] != "")
	{
		If V1InStr(__dynamic["parse_remove" v_loop], " sec)")
		{
			v_loop += 1
			continue
		}
		If (A_Index > LLK_InStrCount(string_copy, "("))
			break
		parse := V1InStr(parse, " " __dynamic["parse_remove" v_loop]) ? V1StrReplace(parse, " " __dynamic["parse_remove" v_loop]) : V1StrReplace(parse, __dynamic["parse_remove" v_loop])
		v_loop += 1
	}
	Return parse
}

Iteminfo_GearParse(slot) ;parse the info of an equipped item and save it for item-comparisons
{
	global vars, settings
	__dynamic := V1Map()
	Parse := v_hotkey := pass := ErrorLevel := defenses := phys_dmg := pdps := ele_dmg := ""
	edps0 := chaos_dmg := cdps := speed := edps2 := edps3 := edps1 := tdps := ""
	all_dps := edps := dps := implicits := key := val := ""
	Loop Parse A_ThisHotkey
	{
		If (A_Index = 1)
			v_hotkey := ""
		If LLK_IsType(A_LoopField, "alpha")
			v_hotkey .= A_LoopField
	}

	start := A_TickCount
	While GetKeyState(v_hotkey, "P")
	{
		If (A_TickCount >= start + 250)
		{
			pass := 1
			Break
		}
	}

	If !pass
		Return

	If !WinActive("ahk_id " vars.hwnd.poe_client) ;activate the game-client in case it's not active (item-info cannot be copied from an inactive client)
	{
		EUI_Status(WinActivate, "ahk_id " vars.hwnd.poe_client)
		ErrorLevel := !WinWaitActive("ahk_id " vars.hwnd.poe_client)
	}

	If (v_hotkey = "RButton") ;clear the info for the hovered gear-slot
	{
		vars.iteminfo.compare.slots[slot].equipped := ""
		If FileExist("ini" vars.poe_version "\item-checker gear.ini")
			ErrorLevel := EUI_Status(IniDelete, "ini" vars.poe_version "\item-checker gear.ini", slot)
		LLK_ToolTip(slot " cleared")
		If WinExist("ahk_id " vars.hwnd.iteminfo.main)
			Iteminfo(1)
		ErrorLevel := !KeyWait(v_hotkey)
		Return
	}

	A_Clipboard := ""
	SendInput("^{c}")
	ErrorLevel := !ClipWait(0.1)

	If !A_Clipboard
	{
		LLK_ToolTip(Lang_Trans("omnikey_copyfail"), 2,,,, "red")
		Return
	}

	snip := V1SubStr(A_Clipboard, V1InStr(A_Clipboard, "item level: ")) ;lower part of the item's information
	item_type := V1InStr(A_Clipboard, "attacks per second: ") ? "attack" : ""

	Loop Parse A_Clipboard, "`n", "`r" ;parse the item's defenses (not actually used at the moment)
	{
		If V1InStr(A_LoopField, "armour: ")
		{
			__dynamic["armor"] := V1StrReplace(A_LoopField, " (augmented)")
			__dynamic["armor"] := V1SubStr(__dynamic["armor"], 9)
			defenses .= "armor,"
		}
		If V1InStr(A_LoopField, "evasion rating: ")
		{
			__dynamic["evasion"] := V1StrReplace(A_LoopField, " (augmented)")
			__dynamic["evasion"] := V1SubStr(__dynamic["evasion"], 17)
			defenses .= "evasion,"
		}
		If V1InStr(A_LoopField, "energy shield: ")
		{
			__dynamic["energy"] := V1StrReplace(A_LoopField, " (augmented)")
			__dynamic["energy"] := V1SubStr(__dynamic["energy"], 16)
			defenses .= "energy,"
		}
		If V1InStr(A_LoopField, "ward: ")
		{
			__dynamic["ward"] := V1StrReplace(A_LoopField, " (augmented)")
			__dynamic["ward"] := V1SubStr(__dynamic["ward"], 7)
			defenses .= "ward,"
		}
		If V1InStr(A_LoopField, "requirements: ")
			break
	}

	Loop Parse defenses, "`,"
	{
		If (A_Index = 1)
			defenses := ""
		If (A_LoopField = "")
			continue
		defenses .= A_LoopField "=" __dynamic[A_LoopField] "`n"
	}

	If V1InStr(A_Clipboard, "attacks per second: ") ;get the item's DPS
	{
		item_type := "attack"
		phys_dmg := 0
		pdps := 0
		ele_dmg := 0
		__dynamic["ele_dmg3"] := 0
		__dynamic["ele_dmg4"] := 0
		__dynamic["ele_dmg5"] := 0
		edps0 := 0
		chaos_dmg := 0
		cdps := 0
		speed := 0
		Loop Parse A_Clipboard, "`n", "`r"
		{
			If V1InStr(A_LoopField,"Physical Damage: ")
			{
				phys_dmg := A_LoopField
				Loop Parse phys_dmg, " "
					If (A_Index=3)
						phys_dmg := A_LoopField
			}
			If V1InStr(A_LoopField,"Elemental Damage: ")
			{
				ele_dmg := V1StrReplace(A_LoopField, "`r`n")
				ele_dmg := V1StrReplace(ele_dmg, " (augmented)")
				ele_dmg := V1StrReplace(ele_dmg, ",")
				Loop Parse ele_dmg, " "
					If (A_Index >= 3 && A_Index <= 5)
						__dynamic["ele_dmg" A_Index] := A_LoopField
			}
			If V1InStr(A_LoopField, "Chaos Damage: ")
			{
				chaos_dmg := V1StrReplace(A_LoopField, "`r`n")
				chaos_dmg := V1StrReplace(chaos_dmg, " (augmented)")
				Loop Parse chaos_dmg, " "
					If (A_Index=3)
						chaos_dmg := A_LoopField
			}
			If V1InStr(A_LoopField, "Attacks per Second: ")
			{
				speed := A_LoopField
				Loop Parse speed, " "
					If (A_Index=4)
						speed := V1SubStr(A_LoopField,1,4)
				break
			}
		}
		If (phys_dmg!=0)
		{
			Loop Parse phys_dmg, "-"
				__dynamic["phys" A_Index] := A_LoopField
			pdps := ((__dynamic["phys1"]+__dynamic["phys2"])/2)*speed
			pdps := Format("{:0.2f}", pdps)
		}
		If (ele_dmg!=0)
		{
			edps2 := 0
			edps3 := 0
			Loop Parse __dynamic["ele_dmg3"], "-"
				__dynamic["ele_dmg3_" A_Index] := A_LoopField
			edps1 := ((__dynamic["ele_dmg3_1"]+__dynamic["ele_dmg3_2"])/2)*speed
			If (__dynamic["ele_dmg4"]!=0)
			{
				Loop Parse __dynamic["ele_dmg4"], "-"
					__dynamic["ele_dmg4_" A_Index] := A_LoopField
				edps2 := ((__dynamic["ele_dmg4_1"]+__dynamic["ele_dmg4_2"])/2)*speed
			}
			If (__dynamic["ele_dmg5"]!=0)
			{
				Loop Parse __dynamic["ele_dmg5"], "-"
					__dynamic["ele_dmg5_" A_Index] := A_LoopField
				edps3 := ((__dynamic["ele_dmg5_1"]+__dynamic["ele_dmg5_2"])/2)*speed
			}
			edps0 := edps1+edps2+edps3
			edps0 := Format("{:0.2f}", edps0)
		}
		If (chaos_dmg!=0)
		{
			Loop Parse chaos_dmg, "-"
				__dynamic["chaos_dmg" A_Index] := A_LoopField
			cdps := ((__dynamic["chaos_dmg1"]+__dynamic["chaos_dmg2"])/2)*speed
			cdps := Format("{:0.2f}", cdps)
		}
		tdps := pdps+edps0+cdps
		tdps := Format("{:0.2f}", tdps)
		all_dps := pdps "," edps0 "," cdps
		edps := edps0
		dps := tdps
	}

	itemcheck_clip := V1SubStr(V1StrReplace(A_Clipboard, " — " Lang_Trans("items_unscalable")), V1InStr(A_Clipboard, "item level:"))
	item_lvl := V1SubStr(itemcheck_clip, 1, V1InStr(itemcheck_clip, "`r`n",,, 1) - 1)
	item_lvl := V1StrReplace(item_lvl, "item level: ")
	itemcheck_clip := V1StrReplace(itemcheck_clip, "`r`n", "|") ;combine single item-info lines into affix groups
	itemcheck_clip := StrLower(itemcheck_clip)

	itemcheck_parse := "(-.)|[]%" ;characters that indicate numerical values/strings
	v_loop := 0 ;count affixes
	unique := V1InStr(A_Clipboard, Lang_Trans("items_rarity") " " Lang_Trans("items_unique")) ? 1 : 0 ;is item unique?

	Loop Parse itemcheck_clip, "|" ;remove unnecessary item-info: implicits, crafted mods, etc.
	{
		If (A_Index = 1)
			itemcheck_clip := ""
		If V1InStr(A_LoopField, "{ implicit modifier ")
		{
			parse := V1StrReplace(A_LoopField, "to accuracy rating", "to local accuracy rating")
			implicits .= V1StrReplace(parse, " (implicit)") "`n"
		}
		;If InStr(A_LoopField, "crafted")
		;	crafted_mods .= StrReplace(A_LoopField, " (crafted)") "`n"

		If (V1SubStr(A_LoopField, 1, 1) != "{") || V1InStr(A_LoopField, "implicit") || V1InStr(A_LoopField, "{ Allocated Crucible") ;|| InStr(A_LoopField, "crafted")
			continue
		itemcheck_clip .= A_LoopField "`n"
	}

	Loop Parse implicits, "`n"
	{
		If (A_Index = 1)
			implicits := ""
		If (V1SubStr(A_LoopField, 1, 1) = "{")
			continue
		implicits .= A_LoopField "`n"
	}

	While (V1SubStr(implicits, 0) = "`n")
		implicits := V1SubStr(implicits, 1, -1)

	Loop Parse itemcheck_clip, "`n" ;remove tooltips from item-info
	{
		If (A_Index = 1)
			itemcheck_clip := ""
		If (V1SubStr(A_LoopField, 1, 1) = "(")
			continue
		itemcheck_clip .= A_LoopField "`n"
	}

	itemcheck_clip := V1StrReplace(itemcheck_clip, " (fractured)")
	itemcheck_clip := V1StrReplace(itemcheck_clip, " (crafted)")

	Loop Parse itemcheck_clip, "`n"
	{
		If (A_Index = 1)
			itemcheck_clip := ""
		If (V1SubStr(A_LoopField, 1, 1) = "{")
			continue
		itemcheck_clip .= A_LoopField "`n"
	}

	While (V1SubStr(itemcheck_clip, 0) = "`n")
		itemcheck_clip := V1SubStr(itemcheck_clip, 1, -1)

	vars.iteminfo.compare.slots[slot].equipped := (item_type = "attack") ? "dps=" tdps "`npdps=" pdps "`nedps=" edps0 "`ncdps=" cdps "`nspeed=" speed "`n" Iteminfo_Compare(implicits "`n" itemcheck_clip, item_type) : defenses Iteminfo_Compare(implicits "`n" itemcheck_clip, item_type)
	ErrorLevel := EUI_Status(IniWrite, vars.iteminfo.compare.slots[slot].equipped, "ini" vars.poe_version "\item-checker gear.ini", slot)
	Loop Parse vars.iteminfo.compare.slots[slot].equipped, "`n"
	{
		If (A_Index = 1)
			vars.iteminfo.compare.slots[slot].equipped := V1Map()
		If Blank(A_LoopField)
			Continue
		key := V1SubStr(A_LoopField, 1, V1InStr(A_LoopField, "=") - 1), val := V1SubStr(A_LoopField, V1InStr(A_LoopField, "=") + 1)
		vars.iteminfo.compare.slots[slot].equipped[key] := val
	}
	LLK_ToolTip(slot " updated")
	If WinExist("ahk_id " vars.hwnd.iteminfo.main)
		Iteminfo(1)
	ErrorLevel := !KeyWait(v_hotkey)
}

Iteminfo_HighlightApply(cHWND) ;apply (un)desired highlighting to a mod by clicking the rectangles while hovering over them
{
	global vars, settings

	v_hotkey := A_ThisHotkey, check := LLK_HasVal(vars.hwnd.iteminfo, cHWND), start := A_TickCount, mode := V1InStr(A_ThisHotkey, "LButton") ? 1 : 2
	Loop Parse "*^!+~"
		v_hotkey := V1StrReplace(v_hotkey, A_LoopField)
	While GetKeyState(v_hotkey, "P") && !V1InStr(check, "implicit_")
		If (A_TickCount >= start + 250)
		{
			mode := -mode
			Break
		}

	If check && (Iteminfo_ModHighlight(V1StrReplace(check, "implicit_"), mode, V1InStr(check, "implicit_")) >= 0)
		Iteminfo(1)
	ErrorLevel := !KeyWait(v_hotkey)
}

Iteminfo_Marker() ;placing markers while using the shift-trigger feature
{
	global vars, settings

	x := y := ""
	If !WinExist("ahk_id " vars.hwnd.iteminfo.main) && !WinExist("ahk_id " vars.hwnd.iteminfo_markers.1)
		Return
	If !IsObject(vars.hwnd.iteminfo_markers)
		vars.hwnd.iteminfo_markers := V1Array()

	MouseGetPos(&x, &y)
	dimensions := vars.client.h*0.047/2, count := vars.hwnd.iteminfo_markers.Count() + 1

	hwnd := LLKGui.New("iteminfo_marker" count, "-DPIScale +E0x20 -Caption +LastFound +AlwaysOnTop +ToolWindow +Border ")
	LLKGui.Margin("iteminfo_marker" count, 0, 0)
	LLKGui.Color("iteminfo_marker" count, "Red")
	EUI_Status(WinSetTransparent, 250)
	LLKGui.Add("iteminfo_marker" count, "Text", "Center BackgroundTrans Border w" dimensions " h" dimensions, "")
	LLKGui.Show("iteminfo_marker" count, "NA x" x - dimensions/2 " y" y - dimensions/2)
	vars.hwnd.iteminfo_markers.Push(hwnd)
}

Iteminfo_ModCheck(v_string, item_type := "") ;checks a mod's text to determine if there's a suitable icon to represent the mod
{
	global vars, settings

	If (settings.general.lang_client != "english")
		Return
	resists := "fire,lightning,cold,chaos"
	stats := "strength,dexterity,intelligence"
	Loop Parse v_string, "`n"
	{
		If (A_LoopField = "")
			continue

		If (item_type = "attack")
		{
			Loop Parse resists, "`,"
			{
				If V1InStr(v_string, "adds ") && V1InStr(v_string, A_LoopField) && V1InStr(v_string, "damage") && !V1InStr(v_string, "spells")
					Return A_LoopField "_attack"
			}
			If (V1InStr(v_string, "adds ") && V1InStr(v_string, "physical") && V1InStr(v_string, "damage") && !V1InStr(v_string, "spells")) || V1InStr(v_string, "increased physical damage")
				Return "phys"
		}

		If V1InStr(v_string, "minion")
			Return "minion"
		Else If V1InStr(v_string, "totem")
			Return "totems"
		Else If V1InStr(v_string, "accuracy rating")
			Return "accuracy"
		Else If V1InStr(v_string, "increased") && V1InStr(v_string, "damage")
		{
			Loop Parse resists, "`,"
			{
				If V1InStr(v_string, A_LoopField)
					Return A_LoopField "_damage"
			}
			If V1InStr(v_string, "spell")
				Return "spell_damage"
			If V1InStr(v_string, "global physical")
				Return "phys"
		}
		Else If V1InStr(v_string, "adds") && V1InStr(v_string, "damage") && V1InStr(v_string, "to spells")
		{
			Loop Parse resists, "`,"
			{
				If V1InStr(v_string, A_LoopField)
					Return A_LoopField "_spell"
			}
			If V1InStr(v_string, "physical")
				Return "phys_spell"
		}
		Else If V1InStr(v_string, "adds") && V1InStr(v_string, "damage to attacks")
		{
			Loop Parse resists, "`,"
			{
				If V1InStr(v_string, A_LoopField)
					Return A_LoopField "_attack"
			}
			If V1InStr(v_string, "physical")
				Return "phys"
		}
		Else If !vars.poe_version && V1InStr(v_string, "critical strike") || vars.poe_version && V1InStr(v_string, "critical")
			Return "crit"
		Else If V1InStr(v_string, "attack speed")
			Return "speed"
		Else If V1InStr(v_string, "all elemental resistances") && !V1InStr(v_string, "penetrate")
			Return "allres"
		Else If V1InStr(v_string, "all attributes") || V1InStr(v_string, "increased attributes")
			Return "allstats"
		Else if V1InStr(v_string, "to maximum life") || V1InStr(v_string, "increased maximum life")
			Return "life"

		Loop Parse resists "," stats, "`,"
		{
			If V1InStr(v_string, A_LoopField) && !V1InStr(v_string, " and ") && ((V1InStr(resists, A_LoopField) && V1InStr(v_string, "resistance") && !V1InStr(v_string, " enem") && !V1InStr(v_string, "penetrate")) || V1InStr(stats, A_LoopField))
				Return A_LoopField
			Else If V1InStr(v_string, A_LoopField) && V1InStr(stats, A_LoopField) && V1InStr(v_string, " and ")
				Return "allstats"
		}

		If V1InStr(v_string, "armour and evasion")
			Return "armor_evasion"
		If V1InStr(v_string, "armour and energy")
			Return "armor_energy"
		If V1InStr(v_string, "evasion and energy")
			Return "evasion_energy"

		If V1InStr(v_string, "+") && V1InStr(v_string, "to armour") && V1InStr(v_string, "to evasion rating")
			Return "armor_evasion"
		If V1InStr(v_string, "+") && V1InStr(v_string, "to armour") && V1InStr(v_string, "to maximum energy shield")
			Return "armor_energy"
		If V1InStr(v_string, "+") && V1InStr(v_string, "to evasion rating") && V1InStr(v_string, "to maximum energy shield")
			Return "evasion_energy"

		If (V1InStr(v_string, "increased ") && (V1InStr(v_string, "armour"))) || (V1InStr(v_string, "+") && V1InStr(v_string, " to ") && (V1InStr(v_string, "armour")))
			Return "armor"
		If (V1InStr(v_string, "increased ") && V1InStr(v_string, "evasion")) || (V1InStr(v_string, "+") && V1InStr(v_string, " to ") && V1InStr(v_string, "evasion"))
			Return "evasion"
		If V1InStr(v_string, "+") && V1InStr(v_string, "to maximum energy shield") || (V1InStr(v_string, "increased energy shield") && !V1InStr(v_string, "recharge")) || V1InStr(v_string, "increased maximum energy shield")
			Return "energy"
		If V1InStr(v_string, "+") && V1InStr(v_string, "to ward") || (V1InStr(v_string, "increased ward"))
			Return "ward"

		If V1InStr(v_string, " block") && !V1InStr(v_string, "block recovery")
			Return "block"

		If V1InStr(v_string, "to maximum mana") || V1InStr(v_string, "increased maximum mana")
			Return "mana"

		If V1InStr(v_string, "regenerate") && V1InStr(v_string, "mana per second") || V1InStr(v_string, "increased mana regeneration rate")
			Return "mana_regen"

		If V1InStr(v_string, "flask")
			Return "flasks"

		If V1InStr(v_string, "regenerate") && V1InStr(v_string, "life per second") || V1InStr(v_string, "increased life regeneration rate")
			Return "life_regen"

		If V1InStr(v_string, "to level of ") && V1InStr(v_string, " gem")
			Return "gem_level"
	}
}

Iteminfo_ModRollCheck(v_mod, alt_mode := 0) ;parses a mod's text and returns an array with information on how well it's rolled
{
	__dynamic := V1Map()
	Parse := v_min := current := v_max := ""
	For index, val in V1Array("desecrated", "crafted", "fractured", "mutated")
		v_mod := V1StrReplace(v_mod, " (" val ")")
	rolls := V1Array(), __dynamic["sum_min"] := 0, __dynamic["sum_current"] := 0, __dynamic["sum_max"] := 0

	If !V1InStr(v_mod, "(") && !alt_mode
		Return V1Array(0, 1, 1)

	Loop Parse V1StrReplace(v_mod, "non-") " " ;parse the mod-text character by character (the added space is a workaround for languages with different format, e.g. Japanese: Accuracy +X, where parsing would end prematurely due to EoL)
	{
		If !LLK_IsType(A_LoopField, "number") && !V1InStr("(-+).", A_LoopField) ;if current character is not a number or numeric sign
		{
			If parse ;if numbers have already been parsed from the string, push the number-string into the array and 'open a new slot'
			{
				If (parse = "-")
					Continue
				rolls.Push(parse)
				parse := ""
			}
			Continue
		}
		parse .= A_LoopField ;collect numbers in string
	}

	For key, val in rolls ;parse through the collected numbers
	{
		v_min := V1InStr(val, "(") ? V1SubStr(val, V1InStr(val, "(") + 1) : val ;declare the min-roll (either within potential brackets, or the number itself)
		If (V1SubStr(v_min, 1, 1) = "-")
			v_min := V1InStr(v_min, ")") ? V1SubStr(v_min, 1, V1InStr(v_min, "-",,, 2) - 1) : v_min
		Else v_min := V1InStr(v_min, ")") ? V1SubStr(v_min, 1, V1InStr(v_min, "-") - 1) : v_min
		current := V1InStr(val, "(") ? V1SubStr(val, 1, V1InStr(val, "(") - 1) : val ;declare the current roll
		v_max := V1InStr(val, "(") ? V1StrReplace(val, current "(" v_min "-") : val , v_max := V1StrReplace(v_max, ")") ;declare the max-roll
		v_min := V1StrReplace(v_min, "+"), current := V1StrReplace(current, "+"), v_max := V1StrReplace(v_max, "+")
		If !IsNumber(v_min) || !IsNumber(current) || !IsNumber(v_max)
			Return V1Array("", "", "")
		__dynamic["sum_min"] += v_min, __dynamic["sum_current"] += current, __dynamic["sum_max"] += v_max ;if the mod as multiple ranges, sum up the values
	}
	For index, val in V1Array("sum_min", "sum_current", "sum_max")
		While V1InStr(__dynamic[val], ".") && (V1SubStr(__dynamic[val], 0) = "0" && V1SubStr(__dynamic[val], -1, 1) != ".")
			__dynamic[val] := V1SubStr(__dynamic[val], 1, -1)
	Return V1Array(__dynamic["sum_min"], __dynamic["sum_current"], __dynamic["sum_max"])
}

Iteminfo_Overlays() ;show update buttons for specific gear-slots underneath the cursor
{
	global vars, settings

	For slot, val in vars.iteminfo.compare.slots
	{
		If vars.pixels.inventory && LLK_IsBetween(vars.general.xMouse, val.x1, val.x2) && LLK_IsBetween(vars.general.yMouse, val.y1, val.y2) && (vars.log.areaID != "login") && !WinExist("ahk_id " vars.hwnd.iteminfo_comparison[slot]) && (vars.general.wMouse != vars.hwnd.iteminfo.main) && (vars.general.wMouse != vars.hwnd.omni_context.main) && WinActive("ahk_group poe_window")
			LLK_Overlay(vars.hwnd.iteminfo_comparison[slot], "show",, "iteminfo_button_" slot)
		Else If WinExist("ahk_id " vars.hwnd.iteminfo_comparison[slot]) && (!(LLK_IsBetween(vars.general.xMouse, val.x1, val.x2) && LLK_IsBetween(vars.general.yMouse, val.y1, val.y2)) || (vars.general.wMouse = vars.hwnd.iteminfo.main) || (vars.general.wMouse = vars.hwnd.omni_context.main) || (vars.log.areaID = "login") || !WinActive("ahk_group poe_window") || !vars.pixels.inventory)
			LLK_Overlay(vars.hwnd.iteminfo_comparison[slot], "hide")
	}
}

Iteminfo_Trigger(mode := 0) ;handles shift-clicks on items and currency for the shift-trigger feature
{
	global vars, settings
	static last := 0

	ErrorLevel := ""
	A_Clipboard := ""
	If mode
	{
		If (last + 500 > A_TickCount)
			Return
		last := A_TickCount
		Sleep(350)
		SendInput("^{c}")
		ErrorLevel := !ClipWait(0.1)

		If A_Clipboard
		{
			If settings.mapinfo.trigger && (Omni_Context(1) = "mapinfo")
				Iteminfo_Close(), Mapinfo_Parse(1, vars.poe_version), Mapinfo_GUI()
			Else If settings.iteminfo.trigger
				LLK_Overlay(vars.hwnd.mapinfo.main, "destroy"), Iteminfo()
		}
		Return
	}
	Else
	{
		SendInput("^{c}")
		ErrorLevel := !ClipWait(0.1)
	}

	If (settings.iteminfo.trigger || settings.mapinfo.trigger) && LLK_PatternMatch(A_Clipboard, Lang_Trans("items_rarity") " ", V1Array(Lang_Trans("items_currency")))
		vars.general.shift_trigger := 1
	Else Return
	ErrorLevel := !KeyWait("Shift")
	vars.general.shift_trigger := 0
	Iteminfo_Close(), LLK_Overlay(vars.hwnd.mapinfo.main, "destroy")
}

Iteminfo_WeightCheck(mod_weights, item_tags)
{
	check := 0
	For index, v_array in mod_weights
		If (v_array.1 = "default" && mod_weights.Count() != 1)
			Continue
		Else If LLK_HasVal(item_tags, v_array.1)
			If !v_array.2
				Return 0
			Else Return 1
}
