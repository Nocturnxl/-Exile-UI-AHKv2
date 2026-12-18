#Requires AutoHotkey v2.0 64-bit
#NoTrayIcon
#Include %A_ScriptDir%\..\data\V2Commands.ahk

Check(condition, description) {
	if !condition
		throw Error(description)
}

TestFiles() {
	prefix := A_Temp "\Exile-UI-test-" DllCall("GetCurrentProcessId") "-" A_TickCount
	iniPath := prefix ".ini"
	textPath := prefix ".txt"
	if FileExist(iniPath) || FileExist(textPath)
		throw Error("Test path already exists")
	try {
		Check(EUI_ReadIni(iniPath, "Test", "Missing", "default") = "default", "missing key fallback")
		Check(EUI_Status(IniWrite, "zero", iniPath, "Test", "key") = 0, "write INI")
		Check(EUI_ReadIni(iniPath) = "Test", "section names")
		Check(EUI_ReadIni(iniPath, "Test") = "key=zero", "whole section")
		Check(EUI_ReadIni(iniPath, "Test", "key") = "zero", "individual key")
		Check(EUI_Status(FileAppend, "Málaga", textPath, "UTF-8-RAW") = 0, "write UTF-8")
		Check(EUI_ReadFile("*P65001 " textPath) == "Málaga", "read UTF-8 without a BOM")
		Check(EUI_Status(FileDelete, textPath) = 0, "remove file")
		Check(EUI_Status(FileDelete, textPath) != 0, "nonexistent file status")
		Check(EUI_Value(EUI_ReadFile, textPath) = "", "nonexistent file read")
	} finally {
		if FileExist(iniPath)
			FileDelete(iniPath)
		if FileExist(textPath)
			FileDelete(textPath)
	}
}

TestWindow() {
	DetectHiddenWindows(true)
	DetectHiddenText(true)
	panel := Gui("-DPIScale", "Command test")
	label := panel.AddText("x10 y12 w85 h24", "Hidden label")
	id := panel.Hwnd
	try {
		Check(FileExist(EUI_ProcessPath(id)), "process path is usable by FileExist")
		EUI_Position(ControlGetPos, &x, &y, &w, &h, label.Hwnd)
		Check(x = 10 && y = 12 && w = 85 && h = 24, "control dimensions")
		EUI_Position(ControlGetPos, , , &w, , label.Hwnd)
		Check(w = 85, "optional outputs")
		Check(EUI_ControlList(id) = label.Hwnd, "control handles")
		Check(!EUI_WindowText(&content, id) && InStr(content, "Hidden label"), "window text")
		Check(EUI_SendMessage(0x000E, 0, 0, , id) = StrLen(panel.Title), "WM_GETTEXTLENGTH reply")
		Check(EUI_SendMessage(0, 0, 0, , id) = 0, "zero reply")
	} finally {
		panel.Destroy()
	}
	Check(EUI_SendMessage(0, 0, 0, , id) = "FAIL", "unavailable message target")
	EUI_Position(WinGetPos, &x, , &w, , id)
	Check(x = "" && w = "", "unavailable window")
}

try {
	TestFiles()
	TestWindow()
	FileAppend("Commands passed" Chr(10), "*")
	ExitApp(0)
} catch Error as failure {
	FileAppend(failure.Message " at " failure.File ":" failure.Line Chr(10) failure.Stack Chr(10), "**")
	ExitApp(1)
}
