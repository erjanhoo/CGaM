extends RefCounted

const DESIGN := Vector2(1672.0, 941.0)
const PAPER := Color("#edd4ae")
const GOLD := Color("#cc984e")

static var serif: SystemFont


static func face() -> SystemFont:
	if serif == null:
		serif = SystemFont.new()
		serif.font_names = PackedStringArray(["Georgia", "Noto Serif", "DejaVu Serif"])
	return serif


static func add_art_label(parent: Control, value: String, area: Rect2, design_size: float,
		color: Color = PAPER, alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = value
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.add_theme_font_override("font", face())
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	label.anchor_left = area.position.x / DESIGN.x
	label.anchor_top = area.position.y / DESIGN.y
	label.anchor_right = area.end.x / DESIGN.x
	label.anchor_bottom = area.end.y / DESIGN.y
	var resize := func(): label.add_theme_font_size_override("font_size", maxi(7, roundi(design_size * parent.size.x / DESIGN.x)))
	label.resized.connect(resize)
	resize.call()
	return label
