--!strict
-- Every colour, text size and distance of the interface, from design-system-mapping.md.

local Theme = {}

Theme.colors = {
	ink = Color3.fromHex("#2B2140"),
	inkSoft = Color3.fromHex("#5F5870"),
	paper = Color3.fromHex("#FFF8E7"),
	white = Color3.fromHex("#FFFFFF"),
	primary = Color3.fromHex("#1F7A3D"),
	danger = Color3.fromHex("#B3261E"),
	energy = Color3.fromHex("#006978"),
	alert = Color3.fromHex("#B45309"),
	hitZone = Color3.fromHex("#1F7A3D"),
	xp = Color3.fromHex("#6A4FB3"),
	highlight = Color3.fromHex("#FFE9A8"),
	track = Color3.fromHex("#E0DAD0"),
} :: { [string]: Color3 }

-- Not yet seen in Studio with Vietnamese accents; change it here if some are missing.
Theme.font = Enum.Font.BuilderSans
Theme.boldFont = Enum.Font.BuilderSansBold

Theme.titleSize = 28
Theme.bodySize = 18

Theme.gapSmall = 8
Theme.gap = 16
Theme.corner = 12

Theme.minTouch = 44
Theme.mainButtonHeight = 56

return Theme
