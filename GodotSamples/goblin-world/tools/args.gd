## Shared helpers for generators: KEY=VALUE arg parsing and property setting.
extends RefCounted

## Returns {key: [values...]}.
static func parse(argv: PackedStringArray) -> Dictionary:
	var d := {}
	for s in argv:
		var i := s.find("=")
		if i < 1:
			continue
		var k := s.substr(0, i)
		if not d.has(k):
			d[k] = []
		d[k].append(s.substr(i + 1))
	return d

static func one(d: Dictionary, key: String, default := "") -> String:
	return d[key][0] if d.has(key) else default

static func all(d: Dictionary, key: String) -> Array:
	return d.get(key, [])

## Convert text to a Variant: res:// -> resource, else Godot syntax, else raw string.
static func to_value(text: String) -> Variant:
	if text.begins_with("res://"):
		return load(text)
	var v: Variant = str_to_var(text)
	if v == null and text != "null":
		return text
	return v

## Set obj.prop from text. Returns "" or an error message.
static func set_prop(obj: Object, prop: String, text: String) -> String:
	var known := false
	for p in obj.get_property_list():
		if p["name"] == prop:
			known = true
			break
	if not known:
		return "%s has no property '%s'" % [obj.get_class(), prop]
	obj.set(prop, to_value(text))
	return ""
