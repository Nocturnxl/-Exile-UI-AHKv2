; AutoHotkey v2 implementation of the JSON.Load and JSON.Dump interface used
; by Exile UI. Original library by cocobelgica, v2.1.3 (WTFPL).
; https://github.com/cocobelgica/AutoHotkey-JSON
; As in the original, true/false load as 1/0 and null loads as "".
class JSON {
	static Undefined := {}
	static True := {}
	static False := {}

	static Load(text, reviver := "") {
		pos := 1
		; Optional INI records such as stash bookmarks may be absent.
		if this.NextChar(&text, &pos) == ""
			return ""
		value := this.ReadValue(&text, &pos, 0)
		if this.NextChar(&text, &pos) != ""
			this.Invalid(&text, pos, "Unexpected trailing data")
		return IsObject(reviver) ? this.Walk(V1Map("", value), "", reviver) : value
	}

	static Walk(holder, key, reviver) {
		value := holder[key]
		if value is V1Map {
			for k in value.Clone() {
				result := this.Walk(value, k, reviver)
				if result == this.Undefined
					value.Delete(k)
				else
					value[k] := result
			}
		}
		return reviver.Call(holder, key, value)
	}

	static Invalid(&text, pos, message) {
		line := StrSplit(SubStr(text, 1, pos - 1), "`n")
		throw ValueError(message " at line " line.Length ", column " (StrLen(line[-1]) + 1), -1, SubStr(text, pos, 32))
	}

	static NextChar(&text, &pos) {
		while (ch := SubStr(text, pos, 1)) != "" && InStr(" `t`r`n", ch, true)
			pos++
		return ch
	}

	static ReadValue(&text, &pos, depth) {
		local key
		if depth > 256
			this.Invalid(&text, pos, "JSON nesting too deep")
		ch := this.NextChar(&text, &pos)
		if ch == '"'
			return this.ReadString(&text, &pos)
		if ch == "{" || ch == "[" {
			list := ch == "[", closing := list ? "]" : "}"
			result := list ? V1Array() : V1Map()
			pos++
			if this.NextChar(&text, &pos) == closing {
				pos++
				return result
			}
			loop {
				if list
					result.Push(this.ReadValue(&text, &pos, depth + 1))
				else {
					if this.NextChar(&text, &pos) != '"'
						this.Invalid(&text, pos, "Expected quoted key")
					key := this.ReadString(&text, &pos)
					if this.NextChar(&text, &pos) != ":"
						this.Invalid(&text, pos, "Expected colon")
					pos++
					result[key] := this.ReadValue(&text, &pos, depth + 1)
				}
				ch := this.NextChar(&text, &pos)
				if ch == closing {
					pos++
					return result
				}
				if ch != ","
					this.Invalid(&text, pos, "Expected comma or " closing)
				pos++
			}
		}
		if !RegExMatch(text, "\G(?:true|false|null|-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?)", &token, pos)
			this.Invalid(&text, pos, "Expected JSON value")
		pos += token.Len
		switch token[0] {
			case "true":  return true
			case "false": return false
			case "null":  return ""
			default:      return Number(token[0])
		}
	}

	static ReadString(&text, &pos) {
		static escapes := Map('"', '"', "\", "\", "/", "/", "b", "`b", "f", "`f", "n", "`n", "r", "`r", "t", "`t")
		start := ++pos, out := ""
		loop {
			endPos := RegExMatch(text, '["\\\x00-\x1F]',, pos)
			if !endPos
				this.Invalid(&text, start - 1, "Unterminated string")
			out .= SubStr(text, pos, endPos - pos)
			ch := SubStr(text, endPos, 1), pos := endPos + 1
			if ch == '"'
				return out
			if ch != "\"
				this.Invalid(&text, endPos, "Unescaped control character")
			escape := SubStr(text, pos++, 1)
			if escapes.Has(escape)
				out .= escapes[escape]
			else if escape == "u" && RegExMatch(text, "\G[0-9a-fA-F]{4}",, pos) {
				code := Integer("0x" SubStr(text, pos, 4)), pos += 4
				if code >= 0xD800 && code <= 0xDBFF && RegExMatch(text, "\G\\u[dD][c-fC-F][0-9a-fA-F]{2}",, pos) {
					low := Integer("0x" SubStr(text, pos + 2, 4)), pos += 6
					code := 0x10000 + (code - 0xD800) * 1024 + low - 0xDC00
				}
				out .= Chr(code)
			} else
				this.Invalid(&text, endPos, "Invalid string escape")
		}
	}

	static Dump(value, replacer := "", space := "") {
		gap := IsInteger(space) ? SubStr("          ", 1, Min(10, Abs(space))) : SubStr(space, 1, 10)
		return this.Encode(V1Map("", value), "", replacer, gap, "", 0)
	}

	static Encode(holder, key, replacer, gap, indent, depth) {
		if depth > 256
			throw ValueError("JSON nesting too deep or circular reference")
		value := holder[key]
		if IsObject(replacer)
			value := replacer.Call(holder, key, value)
		if !IsObject(value)
			return value is Number ? String(value) : this.Quote(value)
		if value == this.True
			return "true"
		if value == this.False
			return "false"
		if value == this.Undefined
			return ""
		if value is Array
			value := V1Array(value*)
		else if Type(value) == "Object" {
			props := V1Map()
			for name, prop in value.OwnProps()
				props[name] := prop
			value := props
		}
		if !(value is V1Map || value is Map)
			return ""
		; Only consecutive, one-based keys form a JSON array. Do not drop named
		; properties mixed with array indices, or turn an empty object into [].
		list := value is V1Map && (value.Count() ? value.MinIndex() == 1 && value.MaxIndex() == value.Count() : value is V1Array)
		if list
			for k in value
				if k != A_Index {
					list := false
					break
				}
		padding := indent gap, line := gap != "" ? "`n" padding : "", body := ""
		for k in value {
			part := this.Encode(value, k, replacer, gap, padding, depth + 1)
			if part == "" && !list
				continue
			body .= (body == "" ? "" : ",") line
			if !list
				body .= this.Quote(k) (gap != "" ? ": " : ":")
			body .= part == "" ? "null" : part
		}
		if body != "" && gap != ""
			body .= "`n" indent
		return list ? "[" body "]" : "{" body "}"
	}

	static Quote(s) {
		s := StrReplace(s, "\", "\\")
		s := StrReplace(s, '"', '\"')
		s := StrReplace(s, "`b", "\b")
		s := StrReplace(s, "`f", "\f")
		s := StrReplace(s, "`n", "\n")
		s := StrReplace(s, "`r", "\r")
		s := StrReplace(s, "`t", "\t")
		; Keep JSON sent through legacy INI files and interprocess messages ASCII.
		start := 1, out := '"'
		while pos := RegExMatch(s, "[^\x20-\x7e]", &m, start) {
			out .= SubStr(s, start, pos - start)
			cp := Ord(m[0])
			if cp > 0xFFFF {
				cp -= 0x10000
				out .= Format("\u{:04x}\u{:04x}", 0xD800 + (cp >> 10), 0xDC00 + (cp & 1023))
			} else
				out .= Format("\u{:04x}", cp)
			start := pos + m.Len
		}
		return out SubStr(s, start) '"'
	}
}
