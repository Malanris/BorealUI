local T, C = unpack(BorealUI)

-- A layout and a visual style are independent. Freeze the active layout at
-- load time: changing the dropdown only takes effect after a UI reload.
if C.skins.layout_preset ~= "ELVUI" then
	C.skins.layout_preset = "BOREAL_DEFAULT"
end
T.elvLayout = C.skins.layout_preset == "ELVUI" and not T.blizzardStyle
T.referenceLayout = T.elvLayout and T.elvStyle
T.minimapOnTop = T.elvLayout or C.minimap.on_top

-- Preserve the legacy key verbatim. Each profile/scope gets a new mover
-- bucket for the ElvUI-inspired arrangement, including its own defaults.
function T.PositionProfileKey(profile)
	local key = tostring(profile)
	if T.referenceLayout then return key..":ELVUI:Wide" end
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

if T.borealLayoutScale then
	local p = C.position
	local k = T.borealLayoutScale
	local top = T.minimapOnTop and C.minimap.size + 60*k or 30
	p.right_bars = {"TOPRIGHT",UIParent,"TOPRIGHT",-21,-top}
	p.quest = {"TOPRIGHT",UIParent,"TOPRIGHT",-math.max(C.minimap.size+40,336*k),-169*k}
	p.unitframes.raid_dps = {"TOPLEFT",UIParent,"TOPLEFT",22,-214*k}
	p.unitframes.boss = {"BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-306*k,387*k}
	p.unitframes.arena = {"BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-306*k,386*k}
	p.vehicle = {"BOTTOMRIGHT",UIParent,"BOTTOMRIGHT",-20,149*k}
	p.bag = {"RIGHT",UIParent,"RIGHT",-429*k,59*k}
end
if not T.elvLayout then return end

if T.elvStyle then
	-- Apply the combined preset to the style's private runtime tables only.
	-- UIParent still has the login scale here. Use the scale applied by Launch.
	local scale = math.min(1.28, C.general.uiscale)
	if C.general.auto_scale then
		local factor = T.screenHeight >= 2400 and 3 or T.screenHeight >= 1600 and 2 or 1
		scale = math.max(.2, 768/T.screenHeight)*factor
	end
	local height = 768/scale
	local k = math.min(height/1080, height*T.screenWidth/T.screenHeight/2280)
	local function size(n) return math.floor(n*k+.5) end
	T.refSize = size
	C.chat.width, C.chat.height = size(525)-7, size(288)-49
	local bars = C.actionbar
	if not bars.editor then
		bars.split_bars, bars.toggle_mode = false, false
		-- Reference grid: two rows of eight, twelve utility slots and nine centered below.
		local width = size(450)
		local gap = 1
		local grid = {width=width, gap=gap, drop=size(57), lowerGap=size(15)}
		T.elvGrid = grid
		grid.main = (width-7*gap)/8
		grid.utility = (width-11*gap)/12
		grid.lower = (width*.85-8*gap)/9
		grid.lowerCount = math.min(9,bars.bar7_num)
		bars.bar7_size, bars.bar7_row = grid.lower, 9
		function grid.Place(button, index, row, holder)
			local count = row == 5 and 12 or row == 7 and grid.lowerCount or 8
			local side = row == 5 and grid.utility or row == 7 and grid.lower or grid.main
			if index > count then
				-- Keep every overflow slot usable without splitting the lower rows.
				local offset = (row == 1 and 0 or row == 2 and 4 or 8) + index-count-1
				side = bars.button_size
				button:SetPoint("TOPRIGHT",RightActionBarAnchor,"TOPLEFT",-bars.button_space,-offset*(side+bars.button_space))
			else
				button:SetPoint("BOTTOM",holder,"BOTTOM",(index-(count+1)/2)*(side+gap),row == 2 and side+gap or 0)
			end
			button:SetSize(side,side)
		end
	end
	C.minimap.size = size(250)
	C.unitframe.player_width = size(300)
	C.unitframe.portrait_enable, C.unitframe.portrait_type = true, "3D"
	C.unitframe.portrait_classcolor_border = false
	C.font.stats_font_size = 12
	C.font.chat_tabs_font_size = 12
	C.font.action_bars_font_size = 12
	C.font.unit_frames_font_size = 13
end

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

if T.referenceLayout then
	local size = T.refSize
	local bars = C.actionbar
	local spacing = bars.button_space
	local extra = bars.bar7_enable and math.ceil(bars.bar7_num/bars.bar7_row)*(bars.bar7_size+spacing) or 0
	p.bottom_bars[5] = size(7) + extra
	if not bars.editor and bars.bottombars == 3 then
		p.bottom_bars[5] = p.bottom_bars[5] + bars.button_size + spacing
	end
	if T.elvGrid then
		local grid = T.elvGrid
		grid.lowerDrop = grid.drop + (bars.bottombars == 3 and grid.utility + grid.lowerGap or 0)
		p.bottom_bars[5] = size(7) + grid.lowerDrop + grid.lower
		rightBarWidth = rightBarWidth + bars.button_size + spacing
	end
	p.right_bars[4], p.right_bars[5] = -5, size(14)
	p.minimap[4], p.minimap[5] = -5, -5
	p.player_buffs[4], p.player_buffs[5] = -minimapSize-12, -5
	p.quest[4] = -rightBarWidth-18
	p.chat[4], p.chat_right[4] = 8, -8
	u.player = {"TOPRIGHT", "ActionBarAnchor", "TOPLEFT", -6, size(12)}
	u.target = {"TOPLEFT", "ActionBarAnchor", "TOPRIGHT", 6, size(12)}
	u.player_castbar[5] = 2*(C.actionbar.button_size+1)+10
end
