/*
    CustomFont v2.01 (2018-08-25), ported to AutoHotkey v2.
    Load a private font from a file or a raw resource for the life of this
    object. Store the instance while using the font, then release it.
*/
class CustomFont {
	static FR_PRIVATE := 0x10
	file := ""
	resource := 0
	hFont := 0

	__New(fontFile, fontName := "", fontSize := 30) {
		if SubStr(fontFile, 1, 4) = "res:"
			this.AddFromResource(SubStr(fontFile, 5), fontName, fontSize)
		else
			this.AddFromFile(fontFile)
	}

	AddFromFile(fontFile) {
		if !FileExist(fontFile)
			throw TargetError("Font file not found", -1, fontFile)
		if DllCall("gdi32\AddFontResourceExW", "Str", fontFile, "UInt", CustomFont.FR_PRIVATE, "Ptr", 0, "Int")
			this.file := fontFile
		else
			; Windows may be unable to map a font directly from a virtual file system.
			this.LoadBytes(FileRead(fontFile, "RAW"), fontFile)
	}

	LoadBytes(bytes, name) {
		this.resource := DllCall("gdi32\AddFontMemResourceEx", "Ptr", bytes, "UInt", bytes.Size,
			"Ptr", 0, "UInt*", &nFonts := 0, "Ptr")
		if !this.resource
			throw Error("Unable to load font resource", -1, name)
	}

	AddFromResource(name, fontName, fontSize := 30) {
		this.LoadBytes(this.ResRead(name), name)
		this.hFont := DllCall("gdi32\CreateFontW", "Int", fontSize, "Int", 0, "Int", 0, "Int", 0,
			"Int", 400, "UInt", 0, "UInt", 0, "UInt", 0, "UInt", 1, "UInt", 0, "UInt", 0,
			"UInt", 0, "UInt", 0, "Str", fontName, "Ptr")
		if !this.hFont
			throw Error("Unable to create font handle", -1, fontName)
	}

	ApplyTo(hCtrl) {
		if !this.hFont
			throw Error("ApplyTo requires a font loaded from a resource")
		SendMessage(0x30, this.hFont, 1, hCtrl)
	}

	__Delete() {
		if this.hFont
			DllCall("gdi32\DeleteObject", "Ptr", this.hFont)
		if this.resource
			DllCall("gdi32\RemoveFontMemResourceEx", "Ptr", this.resource)
		if this.file != ""
			DllCall("gdi32\RemoveFontResourceExW", "Str", this.file, "UInt", CustomFont.FR_PRIVATE, "Ptr", 0)
	}

	; Adapted from ResRead by SKAN, https://www.autohotkey.com/board/topic/57631/
	ResRead(name) {
		if !A_IsCompiled
			return FileRead(name, "RAW")
		module := DllCall("GetModuleHandleW", "Ptr", 0, "Ptr")
		res := DllCall("FindResourceW", "Ptr", module, "Str", name, "Ptr", 10, "Ptr")
		if !res
			throw TargetError("Font resource not found", -1, name)
		handle := DllCall("LoadResource", "Ptr", module, "Ptr", res, "Ptr")
		address := DllCall("LockResource", "Ptr", handle, "Ptr")
		size := DllCall("SizeofResource", "Ptr", module, "Ptr", res, "UInt")
		if !address || !size
			throw Error("Unable to read font resource", -1, name)
		bytes := Buffer(size)
		DllCall("RtlMoveMemory", "Ptr", bytes, "Ptr", address, "UPtr", size)
		return bytes
	}
}
