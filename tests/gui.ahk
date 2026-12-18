#Requires AutoHotkey v2.0.34 64-bit
#SingleInstance Off
#Include ..\data\V2Gui.ahk

; Exercise the actual Windows message queue while keeping all test windows hidden.
DetectHiddenWindows(true)
global calls := 0
try {
    TestGui()
    FileAppend("GUI tests passed`n", "*")
    ExitApp(0)
} catch as err {
    FileAppend(err.Message "`n" err.Stack "`n", "**")
    ExitApp(1)
}

Expect(actual, expected) {
    if actual != expected
        throw Error("Got <" actual ">, expected <" expected ">")
}

WaitForCalls(expected) {
    global calls
    loop 100 {
        if calls >= expected
            break
        Sleep(10)
    }
    Expect(calls, expected)
}

ClickTest(hwnd) {
    global calls
    if A_Gui = "test" && A_GuiControl = "Click Here" && A_GuiControlHwnd = hwnd
        calls += 1
}

NoArgTest() {
    global calls
    calls += 3
}

SnipGuiClose() {
    global calls
    calls += 7
    LLKGui.Destroy("snip")
}

TestGui() {
    window := LLKGui.New("test", "-Caption +LastFound -DPIScale +AlwaysOnTop +ToolWindow +E0x02000000 +E0x00080000")
    Expect(WinExist(), window)
    LLKGui.Color("test", "Black")
    LLKGui.Font("test", "s12 cWhite", "Arial")
    LLKGui.Margin("test", 0, 0)
    button := LLKGui.Add("test", "Button", "xs x2 y3 w100 h30 Border gClickTest", "Click Here")
    Expect(LLKGui.Window("TEST").Hwnd, window)
    LLKGui.GetPos(button, &x, &y, &width, &height)
    Expect(x, 2), Expect(y, 3), Expect(width, 100), Expect(height, 30)
    LLKGui.Control("MoveDraw", button, "x0 y12 w150 h50")
    LLKGui.GetPos(button, &x, &y, &width, &height)
    Expect(x, 0), Expect(y, 12), Expect(width, 150), Expect(height, 50)
    LLKGui.Show("test", "Hide")

    ; Deliver BN_CLICKED twice, rebinding the handler between events.
    id := DllCall("GetDlgCtrlID", "Ptr", button, "Int")
    PostMessage(0x111, id, button,, window)
    WaitForCalls(1)
    Expect(A_Gui, "")
    LLKGui.Control("-g", button)
    Expect(LLKGui.Lookup(button).HasOwnProp("Handler"), false)
    LLKGui.Control("+gNoArgTest", button)
    PostMessage(0x111, id, button,, window)
    WaitForCalls(4)
    LLKGui.Control("-Hidden", button)
    LLKGui.Control("+cRed +gClickTest", button)
    LLKGui.Control("", button, "label")
    Expect(LLKGui.Read("", button), "label")

    for kind in ["DDL", "ComboBox"] {
        list := LLKGui.Add("test", kind, "ys hp cBlack w120", "one|two||three|")
        Expect(LLKGui.Read("", list), "two")
        list := LLKGui.Add("test", kind, "ys hp cBlack w120 AltSubmit", "one|two||three")
        Expect(LLKGui.Read("", list), 2)
    }
    for kind in ["Text", "Progress", "Checkbox", "Link", "Edit", "Pic", "Button", "Slider"] {
        child := LLKGui.Add("test", kind, "ys hp BackgroundTrans Border w100")
        LLKGui.Control("MoveDraw", child)
        LLKGui.Control("+Hidden", child)
    }
    missing := LLKGui.Add("test", "Pic", "xs h18 w18", "HBitmap:*0")
    Expect(LLKGui.Lookup(missing).Type, "Pic")
    handles := Map()
    LLKGui.Add("test", "Text", "ys hp HWNDhwnd1", "hello", handles)
    Expect(LLKGui.Read("", handles["hwnd1"]), "hello")
    for index, caption in ["A", "B", "C"]
        LLKGui.AddIndexed("test", "Text", "ys hp HWNDhwnd" index, caption, index, &h1, &h2, &h3)
    Expect(LLKGui.Read("", h3), "C")

    LLKGui.Configure("test: +E0x20")
    LLKGui.Configure("test: -E0x20")
    LLKGui.Configure("snip: -DPIScale -Caption +AlwaysOnTop +ToolWindow +OwnerTest")
    PostMessage(0x10, 0, 0,, LLKGui.Window("snip").Hwnd)
    WaitForCalls(11)
    LLKGui.Destroy("test")
    Expect(LLKGui.Read("", button), "")
}
