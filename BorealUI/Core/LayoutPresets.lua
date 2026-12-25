local T, C = unpack(BorealUI)

-- A layout and a visual style are independent. Freeze the active layout at
-- load time: changing the dropdown only takes effect after a UI reload.
if C.skins.layout_preset ~= "ELVUI" then
	C.skins.layout_preset = "BOREAL_DEFAULT"
end
T.elvLayout = C.skins.layout_preset == "ELVUI" and not T.blizzardStyle
T.minimapOnTop = T.elvLayout or C.minimap.on_top

-- Preserve the legacy key verbatim. Each profile/scope gets a new mover
-- bucket for the ElvUI-inspired arrangement, including its own defaults.
function T.PositionProfileKey(profile)
	local key = tostring(profile)
	return T.elvLayout and key..":ELVUI" or key
end

-- Keep the same profile/scope selection used by the original mover system.
-- On first switching to personal positions, copy rather than alias the
-- account-wide table, so a personal reset/edit cannot affect other scopes.
function T.CurrentProfile(reset)
	if not BorealUIOptionsGlobal then return {} end
	local realm = BorealUIOptionsGlobal[T.realm]
	if not realm then return {} end

	local positions, profile
	if realm[T.name] then
		if not BorealUIPositionsPerChar then
			if not BorealUIPositions then return {} end
			BorealUIPositionsPerChar = CopyTable(BorealUIPositions)
		end
		positions = BorealUIPositionsPerChar
		profile = realm.Current_Profile[T.name]
	else
		positions = BorealUIPositions
		profile = BorealUIOptionsGlobal.Current_Profile
	end
	if not positions then return {} end

	local key = T.PositionProfileKey(profile)
	if reset or not positions[key] then positions[key] = {} end
	if not reset then return positions[key] end
end

if not T.elvLayout then return end

-- Original arrangement inspired by the typical ElvUI DPS layout.
-- Do not change saved options, enable disabled modules, or touch bindings.
-- UIParent/related frame anchors adapt to the current resolution and scale.
local p = C.position
local u = p.unitframes
local minimapSize = C.minimap.enable and C.minimap.size or 0
local rightBarWidth = C.actionbar.enable and C.actionbar.rightbars * (C.actionbar.button_size + C.actionbar.button_space) or 0

p.bottom_bars = {"BOTTOM", UIParent, "BOTTOM", 0, 24}
p.right_bars = {"RIGHT", UIParent, "RIGHT", -18, 0}
p.pet_horizontal = {"BOTTOM", "ActionBarAnchor", "TOP", 0, 5}
p.stance_bar = {"BOTTOM", "ActionBarAnchor", "TOP", 0, C.actionbar.button_size + C.actionbar.button_space + 5}
p.micro_menu = {"TOPLEFT", UIParent, "TOPLEFT", 12, -12}

-- Player and target flank the center; cast bars stay above the main bars.
u.player = {"BOTTOMRIGHT", "ActionBarAnchor", "TOP", -85, 76}
u.target = {"BOTTOMLEFT", "ActionBarAnchor", "TOP", 85, 76}
u.player_castbar = {"BOTTOM", "ActionBarAnchor", "TOP", 0, 45}
u.target_castbar = {"BOTTOM", "oUF_Player_Castbar", "TOP", 0, 6}
u.party_dps = {"TOPLEFT", UIParent, "LEFT", 22, 105}
u.party_heal = {"TOPLEFT", UIParent, "LEFT", 22, 105}
u.raid_dps = {"TOPLEFT", UIParent, "TOPLEFT", 22, -85}
u.raid_heal = {"TOPLEFT", UIParent, "TOPLEFT", 22, -85}
u.boss = {"BOTTOMRIGHT", UIParent, "RIGHT", C.unitframe.boss_on_right and -rightBarWidth - 37 or -23, -96}
u.arena = {"BOTTOMRIGHT", UIParent, "RIGHT", C.unitframe.arena_on_right and -rightBarWidth - 52 or -60, -96}
-- Tank anchor is also used with an optional SplitBarRight relative frame.
-- Keep it relative to the action bars for that existing behavior.
u.tank = {"BOTTOMLEFT", "ActionBarAnchor", "BOTTOMRIGHT", 15, 20}

p.minimap = {"TOPRIGHT", UIParent, "TOPRIGHT", -18, -18}
p.player_buffs = {"TOPRIGHT", UIParent, "TOPRIGHT", -minimapSize - 48, -18}
p.quest = {"TOPRIGHT", UIParent, "TOPRIGHT", -math.max(22, rightBarWidth + 32), -minimapSize - 56}
p.chat = {"BOTTOMLEFT", UIParent, "BOTTOMLEFT", 20, 23}
p.chat_right = {"BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 23}
p.tooltip = {"BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 20}
p.bag = {"BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -20, 20}
p.bank = {"BOTTOMLEFT", UIParent, "BOTTOMLEFT", 20, 20}
p.loot = {"TOPLEFT", UIParent, "CENTER", -160, 150}
p.raid_cooldown = {"TOPLEFT", UIParent, "TOPLEFT", 22, -48}
