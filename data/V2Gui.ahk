#Requires AutoHotkey v2.0 64-bit
; The overlay modules use a shared window name and store numeric HWNDs in vars.hwnd.
; Keep the native Gui objects alive until a module explicitly retires them.
global A_Gui := "", A_GuiControl := "", A_GuiControlHwnd := "", A_GuiEvent := "", A_EventInfo := 0

class LLKGui {
    static Windows := Map()

    static Window(name) {
        key := StrLower(name)
        if this.Windows.Has(key) {
            win := this.Windows[key]
            ; Destroying an owner also destroys its owned windows.
            try {
                if win.Hwnd
                    return win
            }
            this.Windows.Delete(key)
        }
        return 0
    }

    static Options(opts) {
        if RegExMatch(opts, "i)(?:^|\s)\+Owner(\S+)", &owner) && !IsInteger(owner[1]) {
            parent := this.Window(owner[1])
            opts := StrReplace(opts, "+Owner" owner[1], "+Owner" (parent ? parent.Hwnd : ""))
        }
        return Trim(opts)
    }

    static New(name, opts := "", title := "") {
        this.Destroy(name)
        win := Gui(this.Options(opts), title = "" ? A_ScriptName : title)
        win.Name := name
        this.Windows[StrLower(name)] := win
        if name = "snip"
            win.OnEvent("Close", ObjBindMethod(this, "OnClose"))
        return win.Hwnd
    }

    static OnClose(*) {
        LLKGui.Callback("SnipGuiClose").Call()
        return true
    }

    static Destroy(name) {
        if win := this.Window(name) {
            this.Windows.Delete(StrLower(name))
            win.Destroy()
        }
    }

    static Configure(command, args*) {
        pos := InStr(command, ":")
        name := Trim(SubStr(command, 1, pos - 1))
        opts := Trim(SubStr(command, pos + 1))
        switch StrLower(opts) {
            case "show": return this.Show(name, args*)
            case "hide": return this.Hide(name)
            case "destroy": return this.Destroy(name)
            case "color": return this.Color(name, args*)
        }
        win := this.Window(name)
        if !win
            return this.New(name, opts)
        win.Opt(this.Options(opts))
        return win.Hwnd
    }

    static Hide(name) {
        if win := this.Window(name)
            win.Hide()
    }

    static Show(name, opts := "", title := "") {
        if win := this.Window(name) {
            if title != ""
                win.Title := title
            win.Show(opts)
        }
    }

    static Submit(name, opts := "") {
        if win := this.Window(name)
            return win.Submit(opts != "NoHide")
    }

    static Margin(name, x := "", y := "") {
        win := this.Window(name)
        if x != ""
            win.MarginX := x
        if y != ""
            win.MarginY := y
    }

    static Color(name, color) {
        this.Window(name).BackColor := color
    }

    static Font(name, opts := "", family := "") {
        win := this.Window(name)
        if family != ""
            win.SetFont(opts, family)
        else if opts != ""
            win.SetFont(opts)
        else
            win.SetFont()
    }

    ; Lists use a doubled separator to select the preceding item.
    static Choices(items, &selected) {
        marker := InStr(items, "||")
        selected := marker ? StrSplit(SubStr(items, 1, marker - 1), "|").Length : 0
        return StrSplit(RTrim(StrReplace(items, "||", "|"), "|"), "|")
    }

    static Add(name, kind, opts := "", content := "", handles := 0) {
        win := this.Window(name)
        sender := ""
        if InStr(opts, "hwnd") && RegExMatch(opts, "i)(?:^|\s)\+?HWND(\w+)", &output) {
            sender := output[1]
            opts := StrReplace(opts, output[0], " ")
        }
        action := ""
        if RegExMatch(opts, "i)(?:^|\s)\+?g(\w+)", &event) {
            action := event[1]
            opts := StrReplace(opts, event[0], " ")
        }
        ; v1 silently ignored this option on controls without transparency support.
        if !RegExMatch(kind, "i)^(Text|Pic|Picture|GroupBox)$")
            opts := StrReplace(opts, "BackgroundTrans", "")
        choice := 0
        if kind = "DDL" || kind = "ComboBox" || kind = "DropDownList"
            content := this.Choices(content, &choice)
        ; Newly opened panels may not yet have their optional snapshot.
        if (kind = "Pic" || kind = "Picture") && content != "" {
            if RegExMatch(content, "i)^H(Bitmap|Icon):\*?(0x0+|0*)$")
                content := ""
            else if !RegExMatch(content, "i)^(HBitmap:|HIcon:|\*)") && !FileExist(content)
                content := ""
        }
        ctrl := win.Add(kind, Trim(opts), content)
        if choice
            ctrl.Choose(choice)
        if ctrl.Type = "DDL" || ctrl.Type = "ComboBox"
            ctrl.AltSubmit := InStr(opts, "AltSubmit")
        if action
            this.BindEvent(ctrl, action)
        if handles && sender
            handles[sender] := ctrl.Hwnd
        return ctrl.Hwnd
    }

    static AddIndexed(name, kind, opts, content, index, &first, &second, &third) {
        handle := this.Add(name, kind, opts, content)
        switch index {
            case 1: first := handle
            case 2: second := handle
            case 3: third := handle
        }
        return handle
    }

    static Callback(funcName) {
        global
        return %funcName%
    }

    static BindEvent(ctrl, name) {
        kind := RegExMatch(ctrl.Type, "i)^(Edit|DDL|ComboBox|Slider)$") ? "Change" : "Click"
        if ctrl.HasOwnProp("Handler") {
            ctrl.OnEvent(kind, ctrl.Handler, 0)
            ctrl.DeleteProp("Handler")
        }
        if name != "" {
            ctrl.Handler := ObjBindMethod(this, "Dispatch", this.Callback(name), kind)
            ctrl.OnEvent(kind, ctrl.Handler)
        }
    }

    static Dispatch(handler, kind, ctrl, info := 0, *) {
        global A_Gui, A_GuiControl, A_GuiControlHwnd, A_GuiEvent, A_EventInfo
        previous := [A_Gui, A_GuiControl, A_GuiControlHwnd, A_GuiEvent, A_EventInfo]
        try {
            A_Gui := ctrl.Gui.Name
            A_GuiControl := ctrl.Name != "" ? ctrl.Name : ctrl.Text
            A_GuiControlHwnd := ctrl.Hwnd
            A_GuiEvent := kind = "Click" ? "Normal" : kind
            A_EventInfo := info
            if handler.MaxParams > 0
                handler.Call(ctrl.Hwnd)
            else
                handler.Call()
        } finally {
            A_Gui := previous[1], A_GuiControl := previous[2], A_GuiControlHwnd := previous[3]
            A_GuiEvent := previous[4], A_EventInfo := previous[5]
        }
    }

    static Lookup(handle) {
        return IsInteger(handle) && handle ? GuiCtrlFromHwnd(handle) : 0
    }

    static GetPos(handle, &x, &y, &width, &height) {
        if ctrl := this.Lookup(handle)
            ctrl.GetPos(&x, &y, &width, &height)
        else
            x := y := width := height := ""
    }

    static Read(command, handle) {
        if !(ctrl := this.Lookup(handle))
            return ""
        if RegExMatch(command, "i)(?:^|:)\s*Text$") || (ctrl.HasOwnProp("AltSubmit") && !ctrl.AltSubmit)
            || ctrl.Type = "Button" || ctrl.Type = "Link" || ctrl.Type = "Text"
            return ctrl.Text
        return ctrl.Value
    }

    static Move(ctrl, coords) {
        ctrl.GetPos(&x, &y, &w, &h)
        for item in StrSplit(coords, " ") {
            if RegExMatch(item, "i)^([xywh])(-?[\d.]+)$", &part) {
                switch StrLower(part[1]) {
                    case "x": x := part[2]
                    case "y": y := part[2]
                    case "w": w := part[2]
                    case "h": h := part[2]
                }
            }
        }
        ctrl.Move(x, y, w, h)
    }

    static Control(command, handle, value := "") {
        ; Timer callbacks can arrive after the panel was rebuilt.
        if !(ctrl := this.Lookup(handle))
            return
        switch StrLower(command) {
            case "":
                if ctrl.Type = "Button" || ctrl.Type = "Link" || ctrl.Type = "Text"
                    ctrl.Text := value
                else
                    ctrl.Value := value
            case "text": ctrl.Text := value
            case "focus": ctrl.Focus()
            case "move", "movedraw":
                if value != ""
                    this.Move(ctrl, value)
                if command = "MoveDraw"
                    ctrl.Redraw()
            default:
                if RegExMatch(command, "i)(?:^|\s)([+-])g(\w*)", &event) {
                    this.BindEvent(ctrl, event[1] = "+" ? event[2] : "")
                    command := Trim(StrReplace(command, event[0], " "))
                }
                if command != ""
                    ctrl.Opt(command)
        }
    }
}
