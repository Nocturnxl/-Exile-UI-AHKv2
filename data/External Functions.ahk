; Exile UI's GDI+ helpers, ported to AutoHotkey v2 x64.
; Based on the Gdip_All 1.96 compilation by Marius Șucan, tic (Tariq Porter),
; Rseding91, mmikeww and contributors. Only the APIs used in this project
; are included. Original sources and history:
; https://github.com/marius-sucan/AHK-GDIp-Library-Compilation
; https://github.com/mmikeww/AHKv2-Gdip
; https://github.com/tariqporter/Gdip
; See also the individual credits for image search, OCR, Base64 and zlib.
#Requires AutoHotkey v2.0.34 64-bit

Gdip_Startup(multipleInstances := 0) {
    ; Keep the DLL loaded for the process lifetime. Each caller receives
    ; its own token to shut down, including both worker processes.
    static library := DllCall("LoadLibrary", "Str", "gdiplus.dll", "Ptr")
    startup := Buffer(24, 0)
    NumPut("UInt", 1, startup)
    if !library || DllCall("gdiplus\GdiplusStartup", "Ptr*", &token := 0, "Ptr", startup, "Ptr", 0)
        throw Error("Could not initialize GDI+.")
    return token
}

Gdip_Shutdown(token) {
    if token
        DllCall("gdiplus\GdiplusShutdown", "Ptr", token)
}

; Win32 GDI. Always restore the original DC selection before deleting a bitmap.
CreateCompatibleDC(hdc := 0) => DllCall("gdi32\CreateCompatibleDC", "Ptr", hdc, "Ptr")
SelectObject(hdc, obj) => DllCall("gdi32\SelectObject", "Ptr", hdc, "Ptr", obj, "Ptr")
DeleteObject(obj) => obj && DllCall("gdi32\DeleteObject", "Ptr", obj)
DeleteDC(hdc) => hdc && DllCall("gdi32\DeleteDC", "Ptr", hdc)

CreateDIBSection(w, h, hdc := 0, bpp := 32) {
    info := Buffer(40, 0)
    NumPut("UInt", 40, "Int", w, "Int", h, "UShort", 1, "UShort", bpp, info)
    return DllCall("gdi32\CreateDIBSection", "Ptr", hdc, "Ptr", info, "UInt", 0,
        "Ptr*", &bits := 0, "Ptr", 0, "UInt", 0, "Ptr")
}

UpdateLayeredWindow(hwnd, hdcSrc, x, y, w, h, alpha := 255) {
    target := Buffer(8), extent := Buffer(8), origin := Buffer(8, 0)
    NumPut("Int", x, "Int", y, target)
    NumPut("Int", w, "Int", h, extent)
    blend := 0x01000000 | ((alpha & 0xff) << 16)
    return DllCall("user32\UpdateLayeredWindow", "Ptr", hwnd, "Ptr", 0, "Ptr", target,
        "Ptr", extent, "Ptr", hdcSrc, "Ptr", origin, "UInt", 0, "UInt*", &blend, "UInt", 2)
}

Gdip_BitmapFromScreen(screen := 0, raster := 0x00CC0020) {
    if screen = 0
        return Gdip_Capture(0, SysGet(76), SysGet(77), SysGet(78), SysGet(79), raster)
    if IsInteger(screen) {
        MonitorGet(screen, &left, &top, &right, &bottom)
        return Gdip_Capture(0, left, top, right - left, bottom - top, raster)
    }
    coords := StrSplit(screen, "|")
    if coords.Length != 4
        return 0
    return Gdip_Capture(0, coords[1], coords[2], coords[3], coords[4], raster)
}

Gdip_BitmapFromHWND(hwnd, clientOnly := 0) {
    if !hwnd || !DllCall("user32\IsWindow", "Ptr", hwnd)
        return 0
    if DllCall("user32\IsIconic", "Ptr", hwnd)
        DllCall("user32\ShowWindow", "Ptr", hwnd, "Int", 4)
    rect := Buffer(16, 0)
    if !DllCall(clientOnly ? "user32\GetClientRect" : "user32\GetWindowRect", "Ptr", hwnd, "Ptr", rect)
        return 0
    w := NumGet(rect, 8, "Int") - NumGet(rect, 0, "Int")
    h := NumGet(rect, 12, "Int") - NumGet(rect, 4, "Int")
    return Gdip_Capture(hwnd, 0, 0, w, h, clientOnly ? 3 : 2)
}

Gdip_Capture(hwnd, x, y, w, h, flags) {
    if w < 1 || h < 1
        return 0
    hdc := CreateCompatibleDC()
    hbm := CreateDIBSection(w, h, hdc)
    old := SelectObject(hdc, hbm)
    try {
        if !old
            return 0
        if hwnd {
            if !DllCall("user32\PrintWindow", "Ptr", hwnd, "Ptr", hdc, "UInt", flags)
                return 0
        } else {
            source := DllCall("user32\GetDC", "Ptr", 0, "Ptr")
            try {
                if !DllCall("gdi32\BitBlt", "Ptr", hdc, "Int", 0, "Int", 0, "Int", w, "Int", h,
                    "Ptr", source, "Int", x, "Int", y, "UInt", flags)
                    return 0
            } finally DllCall("user32\ReleaseDC", "Ptr", 0, "Ptr", source)
        }
        SelectObject(hdc, old)
        old := 0
        return Gdip_CreateBitmapFromHBITMAP(hbm)
    } finally {
        if old
            SelectObject(hdc, old)
        DeleteObject(hbm)
        DeleteDC(hdc)
    }
}

; Bitmap handles
Gdip_CreateBitmap(w, h, pixelFormat := 0x26200A) {
    if DllCall("gdiplus\GdipCreateBitmapFromScan0", "Int", w, "Int", h, "Int", 0,
        "Int", pixelFormat, "Ptr", 0, "Ptr*", &bmp := 0)
        return 0
    return bmp
}

Gdip_CreateBitmapFromFile(path) => Gdip_LoadImageFromFile(path)

Gdip_LoadImageFromFile(path) {
    if DllCall("gdiplus\GdipLoadImageFromFile", "WStr", path, "Ptr*", &bmp := 0)
        return 0
    return bmp
}

Gdip_CreateBitmapFromHBITMAP(hbm, palette := 0) {
    if !hbm || DllCall("gdiplus\GdipCreateBitmapFromHBITMAP", "Ptr", hbm, "Ptr", palette, "Ptr*", &bmp := 0)
        return 0
    return bmp
}

Gdip_CreateHBITMAPFromBitmap(bmp, background := 0xffffffff) {
    if !bmp || DllCall("gdiplus\GdipCreateHBITMAPFromBitmap", "Ptr", bmp, "Ptr*", &hbm := 0, "UInt", background)
        return 0
    return hbm
}

Gdip_CreateBitmapFromClipboard() {
    if !DllCall("user32\IsClipboardFormatAvailable", "UInt", 2) || !DllCall("user32\OpenClipboard", "Ptr", A_ScriptHwnd)
        return -1
    ; The clipboard owns CF_BITMAP. GDI+ takes a copy of the pixels.
    try {
        bmp := Gdip_CreateBitmapFromHBITMAP(DllCall("user32\GetClipboardData", "UInt", 2, "Ptr"))
        return bmp ? bmp : -2
    } finally DllCall("user32\CloseClipboard")
}

Gdip_DisposeBitmap(bmp) => Gdip_DisposeImage(bmp)
Gdip_DisposeImage(bmp) => bmp > 0 ? DllCall("gdiplus\GdipDisposeImage", "Ptr", bmp) : 2
Gdip_ImageRotateFlip(bmp, mode := 1) => DllCall("gdiplus\GdipImageRotateFlip", "Ptr", bmp, "Int", mode)

Gdip_GetImageWidth(bmp) {
    if !bmp || DllCall("gdiplus\GdipGetImageWidth", "Ptr", bmp, "UInt*", &w := 0)
        return 0
    return w
}

Gdip_GetImageDimension(bmp, &w, &h) => Gdip_GetImageDimensions(bmp, &w, &h)

Gdip_GetImageDimensions(bmp, &w, &h) {
    w := h := 0
    if !bmp || bmp < 0
        return 2
    status := DllCall("gdiplus\GdipGetImageWidth", "Ptr", bmp, "UInt*", &w)
    return status ? status : DllCall("gdiplus\GdipGetImageHeight", "Ptr", bmp, "UInt*", &h)
}

Gdip_GetPixelColor(bmp, x, y, mode) {
    if !bmp || DllCall("gdiplus\GdipBitmapGetPixel", "Ptr", bmp, "Int", x, "Int", y, "UInt*", &argb := 0)
        return ""
    switch mode {
        case 1: return Format("0x{:08x}", argb)
        case 2: return [(argb >> 16) & 255, (argb >> 8) & 255, argb & 255, argb >> 24]
        case 3: return Format("0x{:02x}{:02x}{:02x}", argb & 255, (argb >> 8) & 255, (argb >> 16) & 255)
        case 4: return Format("{:06x}", argb & 0xffffff)
        default: return argb
    }
}

Gdip_SetPixel(bmp, x, y, argb) {
    return DllCall("gdiplus\GdipBitmapSetPixel", "Ptr", bmp, "Int", x, "Int", y, "UInt", argb)
}

Gdip_ChooseFormat(bmp, keep, fallback := 0x26200A) {
    if keep = -1
        return 0xE200B
    if keep > 1
        return keep
    if keep && !DllCall("gdiplus\GdipGetImagePixelFormat", "Ptr", bmp, "Int*", &fmt := 0)
        return fmt
    return fallback ? fallback : 0x26200A
}

Gdip_CloneBitmapArea(bmp, x := 0, y := 0, w := 0, h := 0, pixelFormat := 0, keep := 0) {
    if !bmp
        return 0
    if !w || !h
        Gdip_GetImageDimensions(bmp, &w, &h)
    if DllCall("gdiplus\GdipCloneBitmapArea", "Float", x, "Float", y, "Float", w, "Float", h,
        "Int", Gdip_ChooseFormat(bmp, keep, pixelFormat), "Ptr", bmp, "Ptr*", &result := 0)
        return 0
    return result
}

Gdip_ResizeBitmap(bmp, newW, newH, keepRatio, interpolation := "", keep := 0) {
    if Gdip_GetImageDimensions(bmp, &w, &h) || !w || !h
        return 0
    if keepRatio {
        ratio := Min(newW / w, newH / h)
        newW := Round(w * ratio), newH := Round(h * ratio)
    }
    if newW < 1 || newH < 1 || newW * newH > 536870911
        return 0
    fmt := Gdip_ChooseFormat(bmp, keep)
    ; GDI+ cannot create a graphics context on an indexed bitmap.
    result := Gdip_CreateBitmap(newW, newH, (fmt & 0x10000) ? 0x26200A : fmt)
    if !result
        return 0
    graphics := Gdip_GraphicsFromImage(result, interpolation, 4)
    try {
        Gdip_SetPixelOffsetMode(graphics, 2)
        status := Gdip_DrawImage(graphics, bmp, 0, 0, newW, newH, 0, 0, w, h)
    } finally Gdip_DeleteGraphics(graphics)
    if status {
        Gdip_DisposeImage(result)
        return 0
    }
    return result
}

; Save using the Windows system encoders. A 64-bit EncoderParameters struct
; starts with a 4-byte count and 4 bytes of padding before EncoderParameter.
Gdip_SaveBitmapToFile(bmp, path, quality := 75) {
    SplitPath(path, , , &ext)
    switch StrLower(ext) {
        case "bmp", "dib": id := "0"
        case "jpg", "jpeg": id := "1"
        case "gif": id := "2"
        case "tif", "tiff": id := "5"
        case "png": id := "6"
        default: return -1
    }
    encoder := ExileGuid("{557cf40" id "-1a04-11d3-9a73-0000f81ef32e}")
    params := 0
    if id = "1" {
        params := Buffer(40, 0)
        level := Buffer(4)
        NumPut("UInt", Min(100, Max(0, quality)), level)
        NumPut("UInt", 1, params)
        DllCall("ole32\CLSIDFromString", "WStr", "{1d5be4b5-fa4a-452d-9cdd-5db35105e7eb}",
            "Ptr", params.Ptr + 8, "HRESULT")
        NumPut("UInt", 1, "UInt", 4, "Ptr", level.Ptr, params, 24)
    }
    return DllCall("gdiplus\GdipSaveImageToFile", "Ptr", bmp, "WStr", path, "Ptr", encoder, "Ptr", params)
}

ExileGuid(id) {
    guid := Buffer(16, 0)
    DllCall("ole32\CLSIDFromString", "WStr", id, "Ptr", guid, "HRESULT")
    return guid
}

; Graphics contexts and drawing
Gdip_GraphicsFromImage(bmp, interpolation := "", smoothing := "") {
    if !bmp || DllCall("gdiplus\GdipGetImageGraphicsContext", "Ptr", bmp, "Ptr*", &g := 0)
        return 0
    if interpolation != ""
        Gdip_SetInterpolationMode(g, interpolation)
    if smoothing != ""
        Gdip_SetSmoothingMode(g, smoothing)
    return g
}

Gdip_GraphicsFromHDC(hdc) {
    if DllCall("gdiplus\GdipCreateFromHDC", "Ptr", hdc, "Ptr*", &g := 0)
        return 0
    return g
}

Gdip_DeleteGraphics(g) => g ? DllCall("gdiplus\GdipDeleteGraphics", "Ptr", g) : 2
Gdip_SetInterpolationMode(g, mode) => DllCall("gdiplus\GdipSetInterpolationMode", "Ptr", g, "Int", mode)
Gdip_SetPixelOffsetMode(g, mode) => DllCall("gdiplus\GdipSetPixelOffsetMode", "Ptr", g, "Int", mode)
Gdip_SetSmoothingMode(g, mode) => DllCall("gdiplus\GdipSetSmoothingMode", "Ptr", g, "Int", mode)
Gdip_SetCompositingMode(g, mode) => DllCall("gdiplus\GdipSetCompositingMode", "Ptr", g, "Int", mode)

Gdip_DrawImage(g, bmp, dx, dy, dw, dh, sx, sy, sw, sh, alpha := 1) {
    if !g || !bmp
        return 2
    attr := 0
    try {
        if alpha != 1 {
            matrix := Buffer(100, 0)
            loop 5
                NumPut("Float", A_Index = 4 ? alpha : 1, matrix, (A_Index - 1) * 24)
            if DllCall("gdiplus\GdipCreateImageAttributes", "Ptr*", &attr)
                return 2
            if DllCall("gdiplus\GdipSetImageAttributesColorMatrix", "Ptr", attr, "Int", 1,
                "Int", 1, "Ptr", matrix, "Ptr", 0, "Int", 0)
                return 2
        }
        return DllCall("gdiplus\GdipDrawImageRectRect", "Ptr", g, "Ptr", bmp,
            "Float", dx, "Float", dy, "Float", dw, "Float", dh,
            "Float", sx, "Float", sy, "Float", sw, "Float", sh,
            "Int", 2, "Ptr", attr, "Ptr", 0, "Ptr", 0)
    } finally {
        if attr
            DllCall("gdiplus\GdipDisposeImageAttributes", "Ptr", attr)
    }
}

Gdip_CreatePen(argb, width, unit := 2) {
    if DllCall("gdiplus\GdipCreatePen1", "UInt", argb, "Float", width, "Int", unit, "Ptr*", &pen := 0)
        return 0
    return pen
}

Gdip_BrushCreateSolid(argb := 0xff000000) {
    if DllCall("gdiplus\GdipCreateSolidFill", "UInt", argb, "Ptr*", &brush := 0)
        return 0
    return brush
}

Gdip_DeletePen(pen) => pen ? DllCall("gdiplus\GdipDeletePen", "Ptr", pen) : 2
Gdip_DeleteBrush(brush) => brush ? DllCall("gdiplus\GdipDeleteBrush", "Ptr", brush) : 2

Gdip_DrawCurve(g, pen, points, tension := 0.5) {
    if !IsObject(points)
        points := StrSplit(points, [",", "|"])
    ; Callers pass flat x,y pairs. Accept native arrays and the project's
    ; ordered collection class without assuming a particular Length method.
    count := 0
    for idx, value in points
        count++
    if count < 4 || Mod(count, 2)
        return 2
    packed := Buffer(count * 4)
    pos := 0
    for idx, value in points {
        NumPut("Float", value, packed, pos)
        pos += 4
    }
    if count = 4 || tension = 0
        return DllCall("gdiplus\GdipDrawLines", "Ptr", g, "Ptr", pen, "Ptr", packed, "Int", count // 2)
    return DllCall("gdiplus\GdipDrawCurve2", "Ptr", g, "Ptr", pen,
        "Ptr", packed, "Int", count // 2, "Float", tension)
}

Gdip_FillRectangle(g, brush, x, y, w, h := 0) {
    return DllCall("gdiplus\GdipFillRectangle", "Ptr", g, "Ptr", brush, "Float", x,
        "Float", y, "Float", w, "Float", h > 0 ? h : w)
}

Gdip_FillRectangleC(g, brush, cx, cy, rx, ry := "") {
    if ry = ""
        ry := rx
    return Gdip_FillRectangle(g, brush, cx - rx, cy - ry, 2 * rx, 2 * ry)
}

Gdip_FillEllipseC(g, brush, cx, cy, rx, ry := "") {
    if ry = ""
        ry := rx
    return DllCall("gdiplus\GdipFillEllipse", "Ptr", g, "Ptr", brush, "Float", cx - rx,
        "Float", cy - ry, "Float", 2 * rx, "Float", 2 * ry)
}

Gdip_FillRoundedRectangle(g, brush, x, y, w, h, radius, corners := "") {
    if w <= 0 || h <= 0
        return 2
    if !IsObject(corners)
        corners := [1, 1, 1, 1]
    r := Min(radius, w / 2, h / 2)
    if r <= 0 || !(corners[1] || corners[2] || corners[3] || corners[4])
        return Gdip_FillRectangle(g, brush, x, y, w, h)
    if DllCall("gdiplus\GdipCreatePath", "Int", 0, "Ptr*", &path := 0)
        return 2
    try {
        ; Visit top-left, top-right, bottom-right, bottom-left in clockwise
        ; order. Exile UI indexes the corners in row-major order.
        d := 2 * r
        for i, corner in [1, 2, 4, 3] {
            right := corner = 2 || corner = 4
            bottom := corner > 2
            px := right ? x + w : x, py := bottom ? y + h : y
            if corners[corner]
                DllCall("gdiplus\GdipAddPathArc", "Ptr", path, "Float", px - (right ? d : 0),
                    "Float", py - (bottom ? d : 0), "Float", d, "Float", d,
                    "Float", 90 * (i + 1), "Float", 90)
            else
                DllCall("gdiplus\GdipAddPathLine", "Ptr", path, "Float", px,
                    "Float", py, "Float", px, "Float", py)
        }
        DllCall("gdiplus\GdipClosePathFigure", "Ptr", path)
        return DllCall("gdiplus\GdipFillPath", "Ptr", g, "Ptr", brush, "Ptr", path)
    } finally DllCall("gdiplus\GdipDeletePath", "Ptr", path)
}

; The skill-tree renderer draws mastery indices with x, y and s options.
Gdip_TextToGraphics(g, text, options, font := "Arial") {
    x := RegExMatch(options, "i)x([-\d.]+)", &match) ? match[1] : 0
    y := RegExMatch(options, "i)y([-\d.]+)", &match) ? match[1] : 0
    size := RegExMatch(options, "i)s(\d+)", &match) ? match[1] : 12
    layout := Buffer(16, 0)
    NumPut("Float", x, "Float", y, layout)
    if DllCall("gdiplus\GdipCreateFontFamilyFromName", "WStr", font, "Ptr", 0, "Ptr*", &family := 0)
        return 2
    handle := brush := 0
    try {
        if DllCall("gdiplus\GdipCreateFont", "Ptr", family, "Float", size, "Int", 0, "Int", 2, "Ptr*", &handle)
            return 2
        brush := Gdip_BrushCreateSolid()
        DllCall("gdiplus\GdipSetTextRenderingHint", "Ptr", g, "Int", 4)
        return DllCall("gdiplus\GdipDrawString", "Ptr", g, "WStr", text, "Int", -1,
            "Ptr", handle, "Ptr", layout, "Ptr", 0, "Ptr", brush)
    } finally {
        if handle
            DllCall("gdiplus\GdipDeleteFont", "Ptr", handle)
        Gdip_DeleteBrush(brush)
        DllCall("gdiplus\GdipDeleteFontFamily", "Ptr", family)
    }
}

; Bitmap effects used by OCR and Quick PoB
Gdip_CreateEffect(which, a, b, c := 0) {
    static ids := Map(
        1, "{633C80A4-1843-482B-9EF2-BE2834C5FDD4}", ; Blur
        2, "{63CBF3EE-C526-402C-8F71-62C540BF5142}", ; Sharpen
        5, "{D3A1DBE1-8EC4-4C17-9F4C-EA97AD1C343D}", ; Brightness/contrast
        6, "{8B2DD6C3-EB07-4D87-A5F0-7108E26A9C5F}", ; Hue/saturation/lightness
        7, "{99C354EC-2A31-4F3A-8C34-17A803B33A25}", ; Levels
        8, "{1077AF00-2848-4441-9489-44AD4C2D7A2C}", ; Tint
        9, "{537E597D-251E-48DA-9664-29CA496B70F8}", ; Color balance
        11, "{DD6A0022-58E4-4A67-9D9B-D48EB881A53D}") ; Color curve
    which := Integer(which)
    if !ids.Has(which) || DllCall("gdiplus\GdipCreateEffect", "Ptr", ExileGuid(ids[which]), "Ptr*", &effect := 0)
        return 0
    params := Buffer(12, 0)
    NumPut(which <= 2 ? "Float" : "Int", a, which = 2 ? "Float" : "Int", b, "Int", c, params)
    if DllCall("gdiplus\GdipSetEffectParameters", "Ptr", effect, "Ptr", params, "UInt", which <= 5 || which = 8 ? 8 : 12) {
        Gdip_DisposeEffect(effect)
        return 0
    }
    return effect
}

Gdip_BitmapApplyEffect(bmp, effect) {
    if !bmp || !effect
        return 2
    return DllCall("gdiplus\GdipBitmapApplyEffect", "Ptr", bmp, "Ptr", effect, "Ptr", 0,
        "Int", 0, "Ptr", 0, "Ptr", 0)
}

Gdip_DisposeEffect(effect) => effect ? DllCall("gdiplus\GdipDeleteEffect", "Ptr", effect) : 2

; Image search, adapted for v2 from MasterFocus, 02/APRIL/2013, with help
; from guest3456. http://www.autohotkey.com/board/topic/71100-gdip-imagesearch/
; Licensed under CC BY-SA 3.0, http://creativecommons.org/licenses/by-sa/3.0/
; Original author's waiver of Share Alike applies exclusively to tic,
; Rseding91 and guest3456.
;
; Exile UI requests just one match, scanning left-to-right from the top.
; The bitmap data handles own their GDI+ locks until the search is complete.
Gdip_ImageSearch(haystack, needle, &output := "", x1 := 0, y1 := 0, x2 := 0, y2 := 0,
                 variation := 0, trans := "", direction := 1, instances := 1) {
    output := ""
    if !haystack || !needle
        return -1001
    if variation < 0 || variation > 255
        return -1002
    if x1 < 0 || y1 < 0
        return -1003
    if trans != "" || instances != 1
        throw ValueError("Only single-match, alpha-aware bitmap searches are supported.")
    if Gdip_GetImageDimensions(haystack, &hw, &hh)
        return -1004
    if Gdip_GetImageDimensions(needle, &nw, &nh)
        return -1005
    ; The end coordinates are exclusive. Pass only in-bounds starting
    ; positions to the native comparison routine, including the last one.
    x1 := Integer(x1), y1 := Integer(y1)
    x2 := (x2 ? Min(hw, Integer(x2)) : hw) - nw + 1
    y2 := (y2 ? Min(hh, Integer(y2)) : hh) - nh + 1
    if x2 <= x1 || y2 <= y1
        return 0
    if direction < 1 || direction > 8
        direction := 1
    if !Gdip_LockRead(haystack, hw, hh, &hay)
        return -1004
    try {
        if !Gdip_LockRead(needle, nw, nh, &ref)
            return -1005
        try {
            status := DllCall(Gdip_SearchRoutine(), "Int*", &x := 0, "Int*", &y := 0,
                "Ptr", NumGet(hay, 16, "Ptr"), "Ptr", NumGet(ref, 16, "Ptr"), "Int", nw, "Int", nh,
                "Int", NumGet(hay, 8, "Int"), "Int", NumGet(ref, 8, "Int"),
                "Int", x1, "Int", y1, "Int", x2, "Int", y2, "Int", variation, "Int", direction, "CDecl Int")
            if status
                return 0
            output := x "," y
            return 1
        } finally DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", needle, "Ptr", ref)
    } finally DllCall("gdiplus\GdipBitmapUnlockBits", "Ptr", haystack, "Ptr", hay)
}

Gdip_LockRead(bmp, w, h, &data) {
    rect := Buffer(16, 0)
    NumPut("Int", w, "Int", h, rect, 8)
    data := Buffer(32, 0)
    return !DllCall("gdiplus\GdipBitmapLockBits", "Ptr", bmp, "Ptr", rect, "UInt", 1,
        "Int", 0x26200A, "Ptr", data)
}

Gdip_SearchRoutine() {
    ; Unchanged x64 half of MasterFocus's original MCode_ImageSearch routine.
    ; Keep it in dedicated pages rather than changing the protection of
    ; AHK heap storage. The memory becomes read/execute only after copying.
    static entry := 0
    if entry
        return entry
    hex := "
    (LTrim Join
    4c894c24204c89442418488954241048894c24085355565741544155415641574883ec188b8424c80000004d8bd94d8bd048
    8bda83f8010f85b3010000448b8c24a800000044890c24443b8c24b80000000f8d66010000448bac24900000008b9424c000
    0000448b8424b00000008bbc2480000000448b9424a0000000418bcd410fafc9894c24040f1f84000000000044899424c800
    0000453bd00f8dfb000000468d2495000000000f1f800000000033ed448bf933f6660f1f8400000000003bac24880000000f
    8d1701000033db85ff7e7e458bf4448bce442bf64503f7904d63c14d03c34180780300745a450fb65002438d040e4c63d84c
    035c2470410fb64b028d0411443bd07f572bca443bd17c50410fb64b01450fb650018d0411443bd07f3e2bca443bd17c3741
    0fb60b450fb6108d0411443bd07f272bca443bd17c204c8b5c2478ffc34183c1043bdf7c8fffc54503fd03b42498000000e9
    5effffff8b8424c8000000448b8424b00000008b4c24044c8b5c2478ffc04183c404898424c8000000413bc00f8c20ffffff
    448b0c24448b9424a000000041ffc14103cd44890c24894c2404443b8c24b80000000f8cd8feffff488b5c2468488b4c2460
    b85ff0ffffc701ffffffffc703ffffffff4883c418415f415e415d415c5f5e5d5bc38b8424c8000000e9860b000083f8020f
    858c010000448b8c24b800000041ffc944890c24443b8c24a80000007cab448bac2490000000448b8424c00000008b9424b0
    0000008bbc2480000000448b9424a0000000418bc9410fafcd418bc5894c2404f7d8894424080f1f400044899424c8000000
    443bd20f8d02010000468d2495000000000f1f80000000004533f6448bf933f60f1f840000000000443bb424880000000f8d
    56ffffff33db85ff0f8e81000000418bec448bd62bee4103ef4963d24903d3807a03007460440fb64a02418d042a4c63d84c
    035c2470410fb64b02428d0401443bc87f5d412bc8443bc97c55410fb64b01440fb64a01428d0401443bc87f42412bc8443b
    c97c3a410fb60b440fb60a428d0401443bc87f29412bc8443bc97c214c8b5c2478ffc34183c2043bdf7c8a41ffc64503fd03
    b42498000000e955ffffff8b8424c80000008b9424b00000008b4c24044c8b5c2478ffc04183c404898424c80000003bc20f
    8c19ffffff448b0c24448b9424a0000000034c240841ffc9894c240444890c24443b8c24a80000000f8dd0feffffe933feff
    ff83f8030f85c4010000448b8c24b800000041ffc944898c24c8000000443b8c24a80000000f8c0efeffff8b842490000000
    448b9c24b0000000448b8424c00000008bbc248000000041ffcb418bc98bd044895c24080fafc8f7da890c24895424048b94
    24a0000000448b542404458beb443bda0f8c13010000468d249d0000000066660f1f84000000000033ed448bf933f6660f1f
    8400000000003bac24880000000f8d0801000033db85ff0f8e96000000488b4c2478458bf4448bd6442bf64503f70f1f8400
    000000004963d24803d1807a03007460440fb64a02438d04164c63d84c035c2470410fb64b02428d0401443bc87f63412bc8
    443bc97c5b410fb64b01440fb64a01428d0401443bc87f48412bc8443bc97c40410fb60b440fb60a428d0401443bc87f2f41
    2bc8443bc97c27488b4c2478ffc34183c2043bdf7c8a8b842490000000ffc54403f803b42498000000e942ffffff8b9424a0
    0000008b8424900000008b0c2441ffcd4183ec04443bea0f8d11ffffff448b8c24c8000000448b542404448b5c240841ffc9
    4103ca44898c24c8000000890c24443b8c24a80000000f8dc2feffffe983fcffff488b4c24608b8424c8000000448929488b
    4c2468890133c0e981fcffff83f8040f857f010000448b8c24a800000044890c24443b8c24b80000000f8d48fcffff448bac
    2490000000448b9424b00000008b9424c0000000448b8424a00000008bbc248000000041ffca418bcd4489542408410fafc9
    894c2404669044899424c8000000453bd00f8cf8000000468d2495000000000f1f800000000033ed448bf933f6660f1f8400
    000000003bac24880000000f8df7fbffff33db85ff7e7e458bf4448bce442bf64503f7904d63c14d03c34180780300745a45
    0fb65002438d040e4c63d84c035c2470410fb64b028d0411443bd07f572bca443bd17c50410fb64b01450fb650018d041144
    3bd07f3e2bca443bd17c37410fb60b450fb6108d0411443bd07f272bca443bd17c204c8b5c2478ffc34183c1043bdf7c8fff
    c54503fd03b42498000000e95effffff8b8424c8000000448b8424a00000008b4c24044c8b5c2478ffc84183ec04898424c8
    000000413bc00f8d20ffffff448b0c24448b54240841ffc14103cd44890c24894c2404443b8c24b80000000f8cdbfeffffe9
    defaffff83f8050f85ab010000448b8424a000000044890424443b8424b00000000f8dc0faffff8b9424c0000000448bac24
    98000000448ba424900000008bbc2480000000448b8c24a8000000428d0c8500000000898c24c800000044894c2404443b8c
    24b80000000f8d09010000418bc4410fafc18944240833ed448bf833f6660f1f8400000000003bac24880000000f8d050100
    0033db85ff0f8e87000000448bf1448bce442bf64503f74d63c14d03c34180780300745d438d040e4c63d84d03da450fb650
    02410fb64b028d0411443bd07f5f2bca443bd17c58410fb64b01450fb650018d0411443bd07f462bca443bd17c3f410fb60b
    450fb6108d0411443bd07f2f2bca443bd17c284c8b5c24784c8b542470ffc34183c1043bdf7c8c8b8c24c8000000ffc54503
    fc4103f5e955ffffff448b4424048b4424088b8c24c80000004c8b5c24784c8b54247041ffc04103c4448944240489442408
    443b8424b80000000f8c0effffff448b0424448b8c24a800000041ffc083c10444890424898c24c8000000443b8424b00000
    000f8cc5feffffe946f9ffff488b4c24608b042489018b442404488b4c2468890133c0e945f9ffff83f8060f85aa01000044
    8b8c24a000000044894c2404443b8c24b00000000f8d0bf9ffff8b8424b8000000448b8424c0000000448ba424900000008b
    bc2480000000428d0c8d00000000ffc88944240c898c24c80000006666660f1f840000000000448be83b8424a80000000f8c
    02010000410fafc4418bd4f7da891424894424084533f6448bf833f60f1f840000000000443bb424880000000f8df9000000
    33db85ff0f8e870000008be9448bd62bee4103ef4963d24903d3807a03007460440fb64a02418d042a4c63d84c035c247041
    0fb64b02428d0401443bc87f64412bc8443bc97c5c410fb64b01440fb64a01428d0401443bc87f49412bc8443bc97c41410f
    b60b440fb60a428d0401443bc87f30412bc8443bc97c284c8b5c2478ffc34183c2043bdf7c8a8b8c24c800000041ffc64503
    fc03b42498000000e94fffffff8b4424088b8c24c80000004c8b5c247803042441ffcd89442408443bac24a80000000f8d17
    ffffff448b4c24048b44240c41ffc183c10444894c2404898c24c8000000443b8c24b00000000f8ccefeffffe991f7ffff48
    8b4c24608b4424048901488b4c246833c0448929e992f7ffff83f8070f858d010000448b8c24b000000041ffc944894c2404
    443b8c24a00000000f8c55f7ffff8b8424b8000000448b8424c0000000448ba424900000008bbc2480000000428d0c8d0000
    0000ffc8890424898c24c8000000660f1f440000448be83b8424a80000000f8c02010000410fafc4418bd4f7da8954240c89
    44240833ed448bf833f60f1f8400000000003bac24880000000f8d4affffff33db85ff0f8e89000000448bf1448bd6442bf6
    4503f74963d24903d3807a03007460440fb64a02438d04164c63d84c035c2470410fb64b02428d0401443bc87f63412bc844
    3bc97c5b410fb64b01440fb64a01428d0401443bc87f48412bc8443bc97c40410fb60b440fb60a428d0401443bc87f2f412b
    c8443bc97c274c8b5c2478ffc34183c2043bdf7c8a8b8c24c8000000ffc54503fc03b42498000000e94fffffff8b4424088b
    8c24c80000004c8b5c24780344240c41ffcd89442408443bac24a80000000f8d17ffffff448b4c24048b042441ffc983e904
    44894c2404898c24c8000000443b8c24a00000000f8dcefeffffe9e1f5ffff83f8080f85ddf5ffff448b8424b000000041ff
    c84489442404443b8424a00000000f8cbff5ffff8b9424c0000000448bac2498000000448ba424900000008bbc2480000000
    448b8c24a8000000428d0c8500000000898c24c800000044890c24443b8c24b80000000f8d08010000418bc4410fafc18944
    240833ed448bf833f6660f1f8400000000003bac24880000000f8d0501000033db85ff0f8e87000000448bf1448bce442bf6
    4503f74d63c14d03c34180780300745d438d040e4c63d84d03da450fb65002410fb64b028d0411443bd07f5f2bca443bd17c
    58410fb64b01450fb650018d0411443bd07f462bca443bd17c3f410fb603450fb6108d0c10443bd17f2f2bc2443bd07c284c
    8b5c24784c8b542470ffc34183c1043bdf7c8c8b8c24c8000000ffc54503fc4103f5e955ffffff448b04248b4424088b8c24
    c80000004c8b5c24784c8b54247041ffc04103c44489042489442408443b8424b80000000f8c10ffffff448b442404448b8c
    24a800000041ffc883e9044489442404898c24c8000000443b8424a00000000f8dc6feffffe946f4ffff8b442404488b4c24
    6089018b0424488b4c2468890133c0e945f4ffff
    )"
    bytes := StrLen(hex) // 2
    dest := DllCall("VirtualAlloc", "Ptr", 0, "UPtr", bytes, "UInt", 0x3000, "UInt", 4, "Ptr")
    if !dest
        throw OSError()
    try {
        if !DllCall("crypt32\CryptStringToBinaryW", "WStr", hex, "UInt", 0, "UInt", 12,
            "Ptr", dest, "UInt*", &bytes, "Ptr", 0, "Ptr", 0)
            throw OSError()
        if !DllCall("VirtualProtect", "Ptr", dest, "UPtr", bytes, "UInt", 0x20, "UInt*", &old := 0)
            throw OSError()
        DllCall("FlushInstructionCache", "Ptr", -1, "Ptr", dest, "UPtr", bytes)
        entry := dest
        return entry
    } catch as err {
        DllCall("VirtualFree", "Ptr", dest, "UPtr", 0, "UInt", 0x8000)
        throw err
    }
}

; Optical character recognition via Windows Runtime. Port of the helpers by
; malcev and teadrinker: https://www.autohotkey.com/boards/viewtopic.php?t=72674
; ComValue wrappers own the native references. Only the IRandomAccessStream
; pointer returned to the OCR worker needs an explicit ObjRelease there.
HBitmapToRandomAccessStream(hBitmap) {
    static pictureIID := ExileGuid("{7BF80980-BF32-101A-8BBB-00AA00300CAB}")
    static streamIID := ExileGuid("{905A0FE1-BC53-11DF-8C49-001E4FC686DA}")
    DllCall("ole32\CreateStreamOnHGlobal", "Ptr", 0, "Int", 1, "Ptr*", &pStream := 0, "HRESULT")
    stream := ComValue(13, pStream, 1)
    desc := Buffer(24, 0)
    NumPut("UInt", 24, "UInt", 1, "Ptr", hBitmap, desc)
    DllCall("oleaut32\OleCreatePictureIndirect", "Ptr", desc, "Ptr", pictureIID, "Int", 0,
        "Ptr*", &pPicture := 0, "HRESULT")
    picture := ComValue(13, pPicture, 1)
    ComCall(15, picture, "Ptr", pStream, "Int", 1, "UInt*", &size := 0) ; IPicture.SaveAsFile
    ComCall(5, stream, "Int64", 0, "UInt", 0, "Ptr", 0) ; IStream.Seek
    DllCall("shcore\CreateRandomAccessStreamOverStream", "Ptr", pStream, "UInt", 0,
        "Ptr", streamIID, "Ptr*", &result := 0, "HRESULT")
    return result
}

ExileHString(value) {
    DllCall("combase\WindowsCreateString", "WStr", value, "UInt", StrLen(value), "Ptr*", &result := 0, "HRESULT")
    return result
}

ExileActivationFactory(name, iid) {
    key := ExileHString(name)
    try DllCall("combase\RoGetActivationFactory", "Ptr", key, "Ptr", ExileGuid(iid),
        "Ptr*", &factory := 0, "HRESULT")
    finally DllCall("combase\WindowsDeleteString", "Ptr", key)
    return ComValue(13, factory, 1)
}

ExileAsyncResult(pOperation) {
    operation := ComValue(13, pOperation, 1)
    info := ComObjQuery(operation, "{00000036-0000-0000-C000-000000000046}") ; IAsyncInfo
    started := A_TickCount
    loop {
        ComCall(7, info, "UInt*", &status := 0)
        if status = 1
            break
        if status != 0
            throw Error("Windows OCR operation failed", , status)
        if A_TickCount - started > 15000 {
            ComCall(9, info) ; Cancel
            throw Error("Windows OCR timed out.")
        }
        Sleep(10)
    }
    ComCall(8, operation, "Ptr*", &result := 0)
    return ComValue(13, result, 1)
}

ExileOcrEngine(language) {
    static engineFactory := ExileActivationFactory("Windows.Media.Ocr.OcrEngine", "{5BFFA85A-3384-3540-9940-699120D428A8}")
    static current := "", engine := 0
    if current = language && engine
        return engine
    if language = "FirstAvailable"
        ComCall(10, engineFactory, "Ptr*", &ptr := 0) ; TryCreateFromUserProfileLanguages
    else {
        static languageFactory := ExileActivationFactory("Windows.Globalization.Language", "{9B0252AC-0C27-44F8-B792-9793FB66C63E}")
        key := ExileHString(language)
        try ComCall(6, languageFactory, "Ptr", key, "Ptr*", &pLanguage := 0)
        finally DllCall("combase\WindowsDeleteString", "Ptr", key)
        lang := ComValue(13, pLanguage, 1)
        ComCall(9, engineFactory, "Ptr", pLanguage, "Ptr*", &ptr := 0) ; TryCreateFromLanguage
    }
    if !ptr
        throw Error("Install an OCR language pack in Windows language settings.", , language)
    current := language, engine := ComValue(13, ptr, 1)
    return engine
}

ocr_uwp(stream, language := "FirstAvailable") {
    static decoderFactory := ExileActivationFactory("Windows.Graphics.Imaging.BitmapDecoder", "{438CCB26-BCEF-4E95-BAD6-23A822E58D01}")
    engine := ExileOcrEngine(language)
    ComCall(14, decoderFactory, "Ptr", stream, "Ptr*", &operation := 0) ; CreateAsync
    decoder := ExileAsyncResult(operation)
    frame := ComObjQuery(decoder, "{FE287C9A-420C-4963-87AD-691436E08383}") ; IBitmapFrameWithSoftwareBitmap
    ComCall(6, frame, "Ptr*", &operation) ; GetSoftwareBitmapAsync
    bitmap := ExileAsyncResult(operation)
    ComCall(6, engine, "Ptr", ComObjValue(bitmap), "Ptr*", &operation) ; RecognizeAsync
    result := ExileAsyncResult(operation)
    ComCall(6, result, "Ptr*", &pLines := 0)
    lines := ComValue(13, pLines, 1)
    ComCall(7, lines, "UInt*", &count := 0)
    text := ""
    loop count {
        ComCall(6, lines, "UInt", A_Index - 1, "Ptr*", &pLine := 0)
        line := ComValue(13, pLine, 1)
        ComCall(7, line, "Ptr*", &hText := 0)
        try {
            chars := DllCall("combase\WindowsGetStringRawBuffer", "Ptr", hText, "UInt*", &length := 0, "Ptr")
            text .= StrGet(chars, length, "UTF-16") Chr(10)
        } finally DllCall("combase\WindowsDeleteString", "Ptr", hText)
    }
    return text
}

; Base64 by jNizM, adapted to return a v2 Buffer and accept PoB's URL-safe alphabet.
; https://github.com/jNizM/AHK_Scripts/blob/master/src/encoding_decoding/base64.ahk
Base64Dec(b64, &bin) {
    bin := Buffer(0)
    b64 := StrReplace(StrReplace(b64, "-", "+"), "_", "/")
    if !DllCall("crypt32\CryptStringToBinaryW", "WStr", b64, "UInt", StrLen(b64), "UInt", 1,
        "Ptr", 0, "UInt*", &size := 0, "Ptr", 0, "Ptr", 0)
        return 0
    bin := Buffer(size)
    if !DllCall("crypt32\CryptStringToBinaryW", "WStr", b64, "UInt", StrLen(b64), "UInt", 1,
        "Ptr", bin, "UInt*", &size, "Ptr", 0, "Ptr", 0) {
        bin := Buffer(0)
        return 0
    }
    return size
}

; Based on shajul's zlib wrapper, http://www.autohotkey.com/forum/viewtopic.php?t=68170
; Never pass a source length larger than the actual compressed buffer.
; Retry Z_BUF_ERROR with a larger destination, bounded for untrusted imports.
zlib_Decompress(&decompressed, compressed, dataLen, originalSize := -1) {
    decompressed := Buffer(1, 0)
    dataLen := Min(compressed.Size, dataLen)
    if dataLen <= 0
        return 0
    limit := 100 * 1024 * 1024
    capacity := Min(limit, originalSize > 0 ? originalSize : Max(4096, dataLen * 10))
    loop {
        dst := Buffer(capacity + 1, 0)
        size := capacity
        status := DllCall(A_WorkingDir "\data\zlib1.dll\uncompress", "Ptr", dst, "UInt*", &size,
            "Ptr", compressed, "UInt", dataLen, "CDecl Int")
        if !status {
            dst.Size := size + 1
            decompressed := dst
            return size
        }
        if status != -5 || capacity >= limit
            return 0
        capacity := Min(limit, capacity * 2)
    }
}
