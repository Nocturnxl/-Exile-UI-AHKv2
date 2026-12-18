; AutoHotkey v2 backing store for the mixed lists and dictionaries used by Exile UI.
; An item can have a numeric index and/or named siblings. One-variable loops
; must enumerate keys even for a list, so an Array alone cannot represent it.
V1InstallPrimitives()

V1InstallPrimitives() {
	; A missing branch in an optional setting reads as "" all the way down.
	; Keep the normal v2 exceptions for writes and unsupported method calls.
	define := {}.DefineProp
	define(Primitive.Prototype, "__Get", {Call: (*) => ""})
	define(Primitive.Prototype, "__Item", {Get: (*) => ""})
	define(Primitive.Prototype, "__Enum", {Call: (self, n) => [].__Enum(n)})
	define(Primitive.Prototype, "__Call", {Call: V1MissingMethod})
}

V1MissingMethod(self, name, args) {
	switch name, false {
		case "HasKey", "Length", "Count":
			return 0
		case "MinIndex", "MaxIndex", "Clone", "Delete", "RemoveAt", "Pop":
			return ""
		default:
			throw MethodError("Unknown method on a scalar", -1, name)
	}
}

V1Split(text, delimiters?, omit?, maxParts?) {
	if IsSet(delimiters) && delimiters is V1Map
		delimiters := delimiters.ToArray()
	return V1Array(StrSplit(text, delimiters?, omit?, maxParts?)*)
}

V1Ensure(root, keys*) {
	local key
	for key in keys {
		child := root[key]
		if !(child is V1Map)
			root[key] := child := V1Map()
		root := child
	}
	return root
}

class V1Map {
	__New(pairs*) {
		this.DefineProp("__items", {Value: Map()})
		this.DefineProp("__high", {Value: ""})
		this.__items.CaseSense := "Locale"
		if Mod(pairs.Length, 2)
			throw ValueError("Expected key/value pairs")
		loop pairs.Length // 2
			this[pairs[A_Index * 2 - 1]] := pairs[A_Index * 2]
	}

	; Numeric variables, numeric property names and integer subscripts address
	; the same item, including the zero-based and negative indexes used by PoE.
	static KeyOf(key) => (key is String && IsInteger(key)) ? Integer(key) : key

	__Item[key, rest*] {
		get {
			current := this.__items.Get(V1Map.KeyOf(key), "")
			for part in rest
				current := current[part]
			return current
		}
		set {
			if rest.Length {
				last := rest.Pop()
				V1Ensure(this, key, rest*)[last] := value
				return
			}
			key := V1Map.KeyOf(key)
			this.__items[key] := value
			if key is Integer && (this.__high == "" || key > this.__high)
				this.__high := key
		}
	}

	__Get(name, params) => this[name, params*]
	__Set(name, params, value) => this[name, params*] := value
	__Enum(n) => this.__items.__Enum(n)
	; The item-checker uses "base" as an ordinary field.
	Base {
		get => this["base"]
		set => this["base"] := value
	}

	HasKey(key) => this.__items.Has(V1Map.KeyOf(key))
	Count() => this.__items.Count
	Length() => this.__high == "" ? 0 : Max(0, this.__high)
	MaxIndex() => this.__high
	MinIndex() {
		local key
		for key in this.__items
			if key is Integer
				return key
		return ""
	}

	Clone() {
		copy := super.Clone()
		copy.__items := this.__items.Clone()
		return copy
	}

	ToArray() {
		items := []
		loop this.Length()
			items.Push(this[A_Index])
		return items
	}

	Push(values*) {
		last := this.__high == "" ? 0 : this.__high
		loop values.Length {
			last++
			if values.Has(A_Index)
				this.__items[last] := values[A_Index], this.__high := last
		}
		return last
	}

	Pop() => this.__high == "" ? "" : this.Delete(this.__high)

	Delete(key, last?) {
		key := V1Map.KeyOf(key)
		if IsSet(last) {
			last := V1Map.KeyOf(last), removed := 0
			for k in this.__items.Clone()
				if Type(k) = Type(key) && k >= key && k <= last
					this.__items.Delete(k), removed++
			this.__refreshHigh()
			return removed
		}
		if !this.__items.Has(key)
			return ""
		old := this.__items.Delete(key)
		if key == this.__high
			this.__refreshHigh()
		return old
	}

	__refreshHigh() {
		this.__high := ""
		for k in this.__items {
			if !(k is Integer)
				break
			this.__high := k
		}
	}

	; Shift integer keys only. This also allows RemoveAt(0) to rebase the
	; passive tree's orbit arrays when there was no key zero to begin with.
	InsertAt(pos, values*) {
		pos := Integer(pos)
		moving := []
		for k in this.__items
			if k is Integer && k >= pos
				moving.Push(k)
		while moving.Length {
			k := moving.Pop()
			this[k + values.Length] := this.__items.Delete(k)
		}
		loop values.Length
			if values.Has(A_Index)
				this[pos + A_Index - 1] := values[A_Index]
	}

	RemoveAt(pos, count?) {
		local key
		pos := Integer(pos), n := IsSet(count) ? Integer(count) : 1
		if n < 1
			return 0
		old := this[pos], removed := 0
		for key, item in this.__items.Clone() {
			if !(key is Integer) || key < pos
				continue
			this.__items.Delete(key)
			if key < pos + n
				removed++
			else
				this.__items[key - n] := item
		}
		this.__refreshHigh()
		return IsSet(count) ? removed : old
	}
}

class V1Array extends V1Map {
	__New(values*) {
		super.__New()
		this.Push(values*)
	}
}
