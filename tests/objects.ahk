#Requires AutoHotkey v2.0.34 64-bit
#NoTrayIcon
#SingleInstance Off
#Include ..\data\V2Objects.ahk
#Include ..\data\JSON.ahk
#Include ..\data\Class_CustomFont.ahk

Assert(value, msg) {
	if !value
		throw Error("Failed: " msg)
}

TestObjects() {
	o := V1Map("key", "a", "N", 1, "sub", V1Array(V1Array(3), 3), "zero", 0)
	Assert(o.key == "a" && o.KEY == "a" && o.n == 1 && o["n"] == 1 && o["KEY"] == "a", "case insensitive lookup")
	Assert(o.bad == "" && o.bad.stillbad[4].none == "" && o.bad.Count() == 0 && !o.HasKey("bad"), "missing reads")
	Assert(o.sub.1.1 == 3 && o.sub[1,1] == 3 && o["sub",1,1] == 3, "numeric nested reads")
	o.other[3,4] := 8
	o["inner", "step", "sub", 1] := "Yes"
	o.base := 49
	Assert(o.other[3,4] == 8 && o.inner.step.sub.1 == "Yes" && o.base == 49, "nested writes")
	o.other[3,4] += 2
	Assert(o.other.3.4 == 10, "nested compound assignment")
	a := V1Array("x","y")
	a.InsertAt(1,"z")
	Assert(a.Count() == 3 && a.Pop() == "y" && a.Length() == 2 && a[2] == "x", "array mutation")
	a.RemoveAt(0)
	Assert(a[0] == "z" && a[1] == "x" && a.MinIndex() == 0 && a.MaxIndex() == 1, "zero rebase")
	a[4] := "B", a.extra := "other", a[-2] := 7
	Assert(a.RemoveAt(2,2) == 0 && a[2] == "B" && a.extra == "other" && a[-2] == 7, "sparse array")
	b := a.Clone()
	b.Delete(2), b.Delete(-2)
	Assert(a.Count() == 5 && b.Count() == 3 && b.MaxIndex() == 1 && b.MinIndex() == 0, "clone")
	s := V1Split("Dog - cat - mouse", " - ")
	Assert(s.Count() == 3 && s.3 == "mouse" && s["1"] == "Dog", "split")
	for i in s
		Assert(i == A_Index, "keys")
	for i,v in s
		Assert(v == s[i], "values")
	for i,v in o.none
		Assert(false, "missing enum")
}

TestJSON() {
	Assert(JSON.Load("") == "" && JSON.Load(" `t") == "", "Missing bookmark")
	data := JSON.Load('{"arr":[1,-2.3e+2,true,false,null,"a\\b\n\t\"/\u00e9\uD83D\uDC15"],"empty":{},"list":[]}')
	Assert(data.arr.Count() == 6 && data.arr[2] == -230 && data.arr[3] == 1 && data.arr[4] == 0 && data.arr[5] == "" && data.arr[6] == "a\b`n`t`"/é🐕", "JSON parse")
	encoded := JSON.Dump(data,,2)
	Assert(JSON.Load(encoded).arr[6] == data.arr[6], "round trip")
	Assert(JSON.Dump(V1Array(JSON.True, JSON.False)) == "[true,false]", "booleans")
	Assert(JSON.Dump(V1Map("Name", "001")) == '{"Name":"001"}', "Numeric string")
	Assert(JSON.Dump(V1Map()) == "{}" && JSON.Dump(V1Array()) == "[]", "Empty containers")
	filtered := JSON.Load('{"keep":1,"drop":0}', (obj, key, val) => key == "drop" ? JSON.Undefined : val)
	Assert(JSON.Dump(filtered) == '{"keep":1}', "Reviver")
	for bad in ["[1,]", "{", "[", "true false", "1x", "01", '"\z"'] {
		try {
			JSON.Load(bad)
			throw Error("Accepted invalid JSON: " bad)
		}
		catch ValueError {
		}
	}
}

TestDatabaseFixtures(root, full) {
	docs := 0
	Loop Files root "\data\*.json", "FR" {
		if !full && !RegExMatch(A_LoopFileName, "i)^(versions|help tooltips|\[leveltracker\] default guide( 2)?)\.json$")
			continue
		data := JSON.Load(FileRead(A_LoopFileFullPath, "UTF-8"))
		if A_LoopFileName = "versions.json"
			Assert(IsInteger(data._release.1), "Release metadata")
		dump := JSON.Dump(data)
		reparsed := JSON.Load(dump)
		Assert(data.Count() == reparsed.Count() && dump == JSON.Dump(reparsed), "Round trip failed for " A_LoopFileName)
		docs++
	}
	Assert(docs >= 4, "Missing bundled JSON files")
	return docs
}

TestFont(root) {
	path := root "\data\Fontin-SmallCaps.ttf"
	font := CustomFont(path)
	Assert(font.file != "" || font.resource, "Private file font")
	font := ""
	font := CustomFont("res:" path, "Fontin SmallCaps", 24)
	g := Gui()
	try {
		t := g.AddText("w150 h40", "Font test")
		font.ApplyTo(t.Hwnd)
		Assert(SendMessage(0x31, 0, 0, t.Hwnd) == font.hFont, "Private font handle")
	} finally
		g.Destroy()
}

try {
	root := A_ScriptDir "\.."
	TestObjects()
	TestJSON()
	TestFont(root)
	checkedFiles := TestDatabaseFixtures(root, A_Args.Length && A_Args[1] == "--all")
	FileAppend("Object, font and JSON checks passed (" checkedFiles " fixtures)`n", "*")
	ExitApp(0)
} catch Error as failure {
	FileAppend(failure.Message " " failure.Extra " at " failure.File ":" failure.Line "`n" failure.Stack "`n", "**")
	ExitApp(1)
}
