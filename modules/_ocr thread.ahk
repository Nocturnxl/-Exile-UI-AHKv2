#NoTrayIcon
#SingleInstance Force
#Requires AutoHotkey v2.0.34 64-bit
#Include %A_ScriptDir%\..
#Include data\V2Objects.ahk
#Include data\V2Strings.ahk
#Include data\V2Commands.ahk
#Include data\V2Gui.ahk
#Include data\V2Runtime.ahk
SetWorkingDir(A_ScriptDir "\..")
#Include data\JSON.ahk

ErrorLevel := !WinWait("Exile UI: OCR", , 2)
If ErrorLevel
	ExitApp()
ErrorLevel := EUI_WindowText(&vars, "Exile UI: OCR")
If !V1InStr(vars, "`"client`":")
	ExitApp()

comms := json.Load(Trim(vars, " `n`r`t"))
If !comms.Count()
{
	StringSend("JSON error")
	ExitApp()
}

scan_start := A_TickCount
poe_client := comms.client, clip := comms.clip, blackbars := comms.blackbars, v_runeshaping := comms.runeshaping, english := (comms.language = "english"), debug := comms.debug
controller := high_tier := 0, text_all := ""
v_runeshaping := v_runeshaping || (comms.usecase = "runeshaping")
For index, val in comms.params
	If val = "controller"
		controller := 1
For index, val in clip
	If !IsNumber(val)
	{
		StringSend("OCR failed")
		ExitApp()
	}

If !(pToken := Gdip_Startup(1))
{
	MsgBox("Gdiplus failed to start. Please ensure you have gdiplus on your system", "gdiplus error!", 48)
	ExitApp()
}
OnExit(EUI_Exit)

ScreenCap()
If v_runeshaping
	Runeshaping()
Else Generic()

ExitApp()
Return

#Include data\External Functions.ahk

Blank(var)
{
	If (var = "")
		Return 1
}

EUI_Exit(*)
{
	global

	Gdip_Shutdown(pToken)
}

Generic()
{
	global

	hbmBitmap := Gdip_CreateHBITMAPFromBitmap(pBitmap, 0), pIRandomAccessStream := HBitmapToRandomAccessStream(hbmBitmap), Gdip_DisposeImage(pBitmap)
	text := ocr_uwp(pIRandomAccessStream, (english ? "en" : "FirstAvailable")), ObjRelease(pIRandomAccessStream)
	text := StrUpper(text)

	If !Blank(debug) && GetKeyState(debug, "P")
	{
		LLKGui.New("test", "-DPIScale +LastFound +AlwaysOnTop +ToolWindow", "OCR debug")
		LLKGui.Margin("test", 5, 5)
		LLKGui.Font("test", "s14")
		LLKGui.Add("test", "Pic", "Section w" wCap " h" hCap, "HBitmap:*" hbmBitmap)
		LLKGui.Add("test", "Text", "ys", text)
		LLKGui.Add("test", "Text", "xs", "scan time: " A_TickCount - scan_start " ms")
		LLKGui.Show("test")
		ErrorLevel := !WinWaitClose("OCR debug")
	}
	Else StringSend(text ? "OCR successful:`n" text : "OCR failed")
	DeleteObject(hbmBitmap)
}

Runeshaping()
{
	global

	yLast := 0, HBMs := V1Array(), aText := V1Array()

	;pEffect := Gdip_CreateEffect(5, 0, 25), Gdip_BitmapApplyEffect(pBitmap, pEffect), Gdip_DisposeEffect(pEffect)
	;pEffect := Gdip_CreateEffect(2, 0, 100), Gdip_BitmapApplyEffect(pBitmap, pEffect), Gdip_DisposeEffect(pEffect)
	Loop
	{
		If controller
			high_tier := 1
		hClip := V1Round(poe_client.2 * (high_tier ? 3/40 : 2/45)) * 2
		If (yLast + hClip >= clip.4 * 2)
			Break

		pBitmap_clone := Gdip_CloneBitmapArea(pBitmap, 0, yLast + (high_tier ? hClip//2 : 0), wCap*2, (high_tier ? hClip//2 : hClip),, 1)
		hbmBitmap_clone := Gdip_CreateHBITMAPFromBitmap(pBitmap_clone, 0), Gdip_DisposeImage(pBitmap_clone)

		If !controller
		{
			pBitmap_clone1 := Gdip_CloneBitmapArea(pBitmap, Floor(poe_client.2 * (13/120)) * 2, yLast + (high_tier ? hClip//2 : 0), Floor(poe_client.2 * (43/160)) * 2, (high_tier ? hClip//2 : hClip),, 1)
			hbmBitmap_clone1 := Gdip_CreateHBITMAPFromBitmap(pBitmap_clone1, 0), Gdip_DisposeImage(pBitmap_clone1)
		}
		pIRandomAccessStream := HBitmapToRandomAccessStream(high_tier ? hbmBitmap_clone : hbmBitmap_clone1), text := ocr_uwp(pIRandomAccessStream, (english ? "en" : "FirstAvailable")), ObjRelease(pIRandomAccessStream)
		text := Trim(text, "`n`t* "), text := ((check := V1InStr(text, "`n",, 0)) ? V1SubStr(text, check + 1) : text)
		text := StrUpper(text)

		If (StrLen(text) <= 5)
		{
			If !high_tier
				high_tier := 1
			Else
			{
				high_tier := "", yLast += V1Round(poe_client.2 * (2/45)) * 2
				DeleteObject(hbmBitmap_clone)
				Break
			}
		}
		Else yLast += hClip, aText.Push(text . (high_tier ? " [1]" : "")), HBMs.Push(hbmBitmap_clone), high_tier := "", text_all .= (!text_all ? "" : "`n") . aText[aText.MaxIndex()]
		If !controller
			DeleteObject(hbmBitmap_clone1)
	}

	Gdip_DisposeImage(pBitmap)
	text_all := StrUpper(text_all)
	If !Blank(debug) && GetKeyState(debug, "P") && text_all
	{
		EUI_Position(WinGetPos, &xWin, &yWin, &wWin, &hWin, "ahk_class POEWindowClass")
		LLKGui.New("test", "-DPIScale +LastFound +AlwaysOnTop +ToolWindow", "OCR debug")
		LLKGui.Margin("test", 5, 5)
		LLKGui.Font("test", "s14")
		hwnd := LLKGui.Add("test", "Text", "Hidden ", "bla")
		EUI_Position(ControlGetPos, , , , &hControl, hwnd)
		For index, hbm in HBMs
		{
			LLKGui.Add("test", "Pic", "Section " (index = 1 ? "xp yp" : "xs") " w" wCap " h" poe_client.2 * (V1InStr(aText[index], "[") ? 3/80 : 2/45), "HBitmap:*" hbm)
			LLKGui.Add("test", "Text", "ys yp+" (poe_client.2 * (V1InStr(aText[index], "[") ? 3/80 : 2/45))//2 - hControl//2, aText[index])
		}
		LLKGui.Add("test", "Text", "Section xs", "scan time: " A_TickCount - scan_start " ms")
		LLKGui.Show("test", "NA x" xWin + V1Round(poe_client.2//2 * 1.1) " y" yWin)
		ErrorLevel := !WinWaitClose("OCR debug")
	}
	Else StringSend(text_all ? "OCR successful:`n" text_all : "OCR failed")

	For index, hbmBitmap in HBMs
		DeleteObject(hbmBitmap)
}

ScreenCap()
{
	global

	pBitmap := Gdip_BitmapFromHWND(poe_client.1, 1)
	If blackbars
		pBitmap_copy := Gdip_CloneBitmapArea(pBitmap, blackbars.1, blackbars.2, blackbars.3, blackbars.4,, 1), Gdip_DisposeImage(pBitmap), pBitmap := pBitmap_copy
	pBitmap_cropped := Gdip_CloneBitmapArea(pBitmap, clip.1, clip.2, clip.3, clip.4,, 1)
	Gdip_DisposeBitmap(pBitmap), pBitmap := pBitmap_cropped

	Gdip_GetImageDimensions(pBitmap, &wCap, &hCap)
	pBitmap_resized := Gdip_ResizeBitmap(pBitmap, wCap*2, hCap*2, 1, 7, 1), Gdip_DisposeImage(pBitmap), pBitmap := pBitmap_resized

	For index, val in comms.effects
		pEffect := Gdip_CreateEffect(val.1, val.2, val.3, val.4), Gdip_BitmapApplyEffect(pBitmap, pEffect), Gdip_DisposeEffect(pEffect)
}

StringSend(v_string) ;based on example #4 on https://www.autohotkey.com/docs/v1/lib/OnMessage.htm
{
	global vars

	CopyDataStruct := Buffer(3*A_PtrSize, 0)
	SizeInBytes := (StrLen(v_string) + 1) * (true ? 2 : 1)
	NumPut("UInt", SizeInBytes, CopyDataStruct, A_PtrSize)
	NumPut("Ptr", StrPtr(v_string), CopyDataStruct, 2*A_PtrSize)
	ErrorLevel := EUI_SendMessage(0x004A, 0, CopyDataStruct.Ptr, , "Exile UI: OCR")
	Return (ErrorLevel = "FAIL" ? 0 : ErrorLevel)
}
