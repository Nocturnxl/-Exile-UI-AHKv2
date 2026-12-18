; Exile UI often probes a window, process or file that may have disappeared
; since the previous timer tick. Convert expected OS failures into the status
; or blank value expected at those call sites. Let script errors propagate.
EUI_Status(operation, args*) {
	try {
		operation(args*)
		return 0
	} catch TargetError, OSError, TimeoutError {
		return 1
	} catch Error as failure {
		; Some file operations report an aggregate Error, with the number
		; of failures in Extra. Other runtime errors must remain visible.
		if Type(failure) = "Error" {
			if operation = FileDelete || operation = FileCopy || operation = FileMove
				return IsNumber(failure.Extra) ? Max(1, failure.Extra) : 1
			if operation = DirCopy || operation = DirMove || operation = FileCreateShortcut || operation = Run || operation = Download
				return 1
		}
		throw
	}
}

EUI_Value(operation, args*) {
	try return operation(args*)
	catch TargetError, OSError, ValueError
		return ""
}

; The read helper accepts *P65001 and other numeric code page prefixes.
; Unqualified reads in the old release defaulted to the system code page.
EUI_ReadFile(path) {
	if RegExMatch(path, "i)^\*P(\d+) ", &prefix)
		return FileRead(SubStr(path, prefix.Len + 1), "CP" prefix[1])
	return FileRead(path, "CP0")
}

; An omitted section requests the list of sections. An omitted key requests
; all entries for that section. A v2 empty string is a literal key instead.
EUI_ReadIni(path, section := "", key := "", fallback := "") {
	if section = ""
		return IniRead(path, , , fallback)
	if key = ""
		return IniRead(path, section, , fallback)
	return IniRead(path, section, key, fallback)
}

EUI_ControlId(target) {
	return Integer(RegExReplace(target, "i)^ahk_id\s*", ""))
}

EUI_ControlList(target) {
	handles := ""
	for handle in WinGetControlsHwnd(target)
		handles .= (handles = "" ? "" : Chr(10)) handle
	return handles
}

; Some Windows sessions return a native \Device\... path from WinGetProcessPath.
; Request the Win32 path instead so the game log and PoB can be opened.
EUI_ProcessPath(target) {
	path := WinGetProcessPath(target)
	if SubStr(path, 1, 8) != "\Device\"
		return path
	processHandle := DllCall("OpenProcess", "UInt", 0x1000, "Int", 0, "UInt", WinGetPID(target), "Ptr")
	if !processHandle
		return ""
	try {
		chars := 32768
		imagePath := Buffer(chars * 2)
		if DllCall("QueryFullProcessImageNameW", "Ptr", processHandle, "UInt", 0, "Ptr", imagePath, "UInt*", &chars)
			return StrGet(imagePath, chars)
		return ""
	} finally {
		DllCall("CloseHandle", "Ptr", processHandle)
	}
}

EUI_Position(operation, &x?, &y?, &width?, &height?, target?) {
	try operation(&x, &y, &width, &height, target?)
	catch TargetError, OSError
		x := y := width := height := ""
}

EUI_WindowText(&output, target) {
	try {
		output := WinGetText(target)
		return 0
	} catch TargetError, OSError {
		output := ""
		return 1
	}
}

; A reply of zero is distinct from a failure to deliver the message.
EUI_SendMessage(args*) {
	try return SendMessage(args*)
	catch TargetError, OSError, TimeoutError
		return "FAIL"
}
