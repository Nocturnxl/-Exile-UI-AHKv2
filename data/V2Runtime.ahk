; Keep v1 hotkey callbacks independent of the v2 ThisHotkey argument.
EUI_Hotkey(key, callbackName, options := "") {
	global
	local callback := %callbackName%
	Hotkey(key, (*) => callback(), options)
}
