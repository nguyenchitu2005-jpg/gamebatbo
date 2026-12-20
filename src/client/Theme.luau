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

-- Always shown together with the tier's name and stars, never alone.
Theme.tierColors = {
	common = { background = Color3.fromHex("#5E6B73"), text = Theme.colors.white },
	uncommon = { background = Color3.fromHex("#2E7D32"), text = Theme.colors.white },
	rare = { background = Color3.fromHex("#1565C0"), text = Theme.colors.white },
	epic = { background = Color3.fromHex("#7B1FA2"), text = Theme.colors.white },
	legendary = { background = Color3.fromHex("#FFC233"), text = Theme.colors.ink },
} :: { [string]: { background: Color3, text: Color3 } }

-- Not yet seen in Studio with Vietnamese accents; change it here if some are missing.
Theme.font = Enum.Font.BuilderSans
Theme.boldFont = Enum.Font.BuilderSansBold

Theme.wood = Color3.fromHex("#7A4A26")

-- A picture above the words of these buttons, by text key.
Theme.icons = {
	["bag.open"] = "🎒",
	["book.open"] = "📖",
	["shop.hud"] = "🛒",
	["home.goTo"] = "🏠",
	["home.open"] = "🏡",
	["sneak.off"] = "🤫",
	["hand.putAway"] = "✋",
	["duel.menu"] = "⚔️",
	["hud.menu"] = "📋",
} :: { [string]: string }

Theme.titleSize = 28
Theme.bodySize = 18

Theme.gapSmall = 8
Theme.gap = 16
Theme.corner = 12

Theme.minTouch = 44
Theme.mainButtonHeight = 56

return Theme
