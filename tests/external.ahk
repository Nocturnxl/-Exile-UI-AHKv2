#Requires AutoHotkey v2.0.34 64-bit
#NoTrayIcon
#Include ..\data\V2Objects.ahk
#Include ..\data\External Functions.ahk

; Run with AutoHotkey64.exe /ErrorStdOut tests\external.ahk.
; Append --ocr to also exercise the Windows English OCR engine.
; All images come from this script. No game or clipboard required.
SetWorkingDir(A_ScriptDir "\..")
try {
    testToken := Gdip_Startup(1)
    try {
        TestBitmaps()
        TestDrawing()
        TestWindowCapture()
        TestImport()
    } finally Gdip_Shutdown(testToken)
    FileAppend("External helper tests passed." Chr(10), "*")
} catch as failure {
    FileAppend(failure.Message " " failure.Extra Chr(10) failure.Stack Chr(10), "**")
    ExitApp(1)
}

Check(condition, label) {
    if !condition
        throw Error("Test failed: " label)
}

TestBitmaps() {
    bmp := Gdip_CreateBitmap(40, 20)
    Check(bmp, "create bitmap")
    Check(!Gdip_SetPixel(bmp, 37, 17, 0xff123abc), "set pixel")
    Check(!Gdip_SetPixel(bmp, 39, 19, 0xff112233), "set edge pixel")
    Check(Gdip_GetPixelColor(bmp, 37, 17, 4) = "123abc", "RGB format")
    Check(Gdip_GetPixelColor(bmp, 39, 19, 1) = "0xff112233", "ARGB format")
    part := Gdip_CloneBitmapArea(bmp, 37, 17, 3, 3)
    Check(part && !Gdip_GetImageDimensions(part, &w, &h) && w = 3 && h = 3, "crop")
    Check(Gdip_ImageSearch(bmp, part, &pos) = 1 && pos = "37,17", "find at last possible pixel")
    Check(!Gdip_ImageSearch(bmp, part, , 0, 0, 39, 19), "search bounds")
    Gdip_SetPixel(part, 0, 0, 0xff133bbd)
    Check(!Gdip_ImageSearch(bmp, part, &pos) && pos = "", "different colors")
    Check(Gdip_ImageSearch(bmp, part, &pos, 37, 17, 40, 20, 1) = 1 && pos = "37,17", "channel tolerance")
    Gdip_DisposeBitmap(part)
    resized := Gdip_ResizeBitmap(bmp, 30, 30, 1, 7, 1)
    Check(!Gdip_GetImageDimension(resized, &w, &h) && w = 30 && h = 15, "keep aspect ratio")
    Gdip_DisposeBitmap(resized)
    hbm := Gdip_CreateHBITMAPFromBitmap(bmp)
    copy := Gdip_CreateBitmapFromHBITMAP(hbm)
    Check(hbm && Gdip_GetImageWidth(copy) = 40, "HBITMAP conversion")
    DeleteObject(hbm)
    Gdip_DisposeBitmap(copy)
    for extension in ["bmp", "png", "jpg"] {
        filename := A_Temp "\exile-ui-test-" DllCall("GetCurrentProcessId") "." extension
        try {
            Check(!Gdip_SaveBitmapToFile(bmp, filename, 90), "save " extension)
            copy := Gdip_CreateBitmapFromFile(filename)
            Check(Gdip_GetImageWidth(copy) = 40, "load " extension)
            Gdip_DisposeImage(copy)
        } finally {
            if FileExist(filename)
                FileDelete(filename)
        }
    }
    effect := Gdip_CreateEffect(5, 0, 10)
    Check(effect && !Gdip_BitmapApplyEffect(bmp, effect), "brightness/contrast")
    Gdip_DisposeEffect(effect)
    Gdip_DisposeImage(bmp)
}

TestDrawing() {
    bmp := Gdip_CreateBitmap(800, 120)
    g := Gdip_GraphicsFromImage(bmp, , 4)
    pen := Gdip_CreatePen(0xffff0000, 2)
    brush := Gdip_BrushCreateSolid(0xffffffff)
    Check(!Gdip_FillRectangle(g, brush, 0, 0, 800, 120), "fill")
    Check(!Gdip_DrawCurve(g, pen, V1Array(0, 0, 5, 30, 30, 30)), "curve")
    Check(!Gdip_DrawCurve(g, pen, [0, 0, 40, 20]), "line")
    Check(!Gdip_FillRoundedRectangle(g, brush, 30, 20, 50, 30, 4, V1Array(0, 1, 0, 1)), "rounded corners")
    Check(!Gdip_FillEllipseC(g, brush, 0, 0, 5), "ellipse")
    Check(!Gdip_TextToGraphics(g, "Exile UI Windows test", "x75 y28 s60"), "text")
    Gdip_DeletePen(pen)
    Gdip_DeleteBrush(brush)
    Gdip_DeleteGraphics(g)
    dc := CreateCompatibleDC()
    hbm := CreateDIBSection(800, 120)
    prev := SelectObject(dc, hbm)
    g := Gdip_GraphicsFromHDC(dc)
    Check(!Gdip_DrawImage(g, bmp, 0, 0, 800, 120, 0, 0, 800, 120, 0.5), "opacity")
    Gdip_DeleteGraphics(g)
    overlay := Gui("-DPIScale -Caption +ToolWindow +E0x80000")
    overlay.Show("Hide w800 h120")
    try Check(UpdateLayeredWindow(overlay.Hwnd, dc, 0, 0, 800, 120), "layered window")
    finally overlay.Destroy()
    SelectObject(dc, prev)
    DeleteDC(dc)
    DeleteObject(hbm)
    if A_Args.Length && A_Args[1] = "--ocr" {
        ; Optional. Requires Windows English OCR.
        render := Gdip_CreateHBITMAPFromBitmap(bmp)
        stream := HBitmapToRandomAccessStream(render)
        try Check(InStr(ocr_uwp(stream, "en"), "EXILE"), "recognize text")
        finally {
            ObjRelease(stream)
            DeleteObject(render)
        }
    }
    Gdip_DisposeBitmap(bmp)
}

TestWindowCapture() {
    window := Gui("-DPIScale -Caption +ToolWindow")
    window.AddText("x5 y10", "Exile UI")
    window.Show("Hide w250 h100")
    try {
        bmp := Gdip_BitmapFromHWND(window.Hwnd, 1)
        try Check(!Gdip_GetImageDimensions(bmp, &w, &h) && w = 250 && h = 100, "capture test window")
        finally Gdip_DisposeBitmap(bmp)
    } finally window.Destroy()
}

TestImport() {
    ; Compressed UTF-8 sample using the URL-safe Base64 alphabet without padding.
    sample := "eJztwTEBAAAAwqCa65_EFH5AAQAAAABvA_HBtxs"
    bytes := Base64Dec(sample, &packed)
    Check(bytes && bytes = packed.Size, "base64 buffer size")
    length := zlib_Decompress(&output, packed, bytes)
    Check(length = 5000 && StrGet(output, length, "UTF-8") = StrReplace(Format("{:5000}", ""), " ", "X"), "inflate and resize")
    Check(!zlib_Decompress(&output, packed, 5), "truncated import")
    Check(!Base64Dec("??", &packed), "invalid input")
}
