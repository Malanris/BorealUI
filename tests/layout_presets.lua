-- Run from repository root with Lua 5.1. No WoW installation required.
local function run(path)
	local file = assert(io.open(path, "rb"))
	local source = file:read("*a")
	file:close()
	-- WoW accepts UTF-8 BOMs in addon source; standalone Lua 5.1 does not.
	source = source:gsub("^\239\187\191", "")
	assert(loadstring(source, "@"..path))()
end

function CopyTable(value)
	if type(value) ~= "table" then return value end
	local copy = {}
	for key, item in pairs(value) do copy[key] = CopyTable(item) end
	return copy
end

UIParent = {}
Minimap = {}
ChatFrame1 = {}
ActionButton1 = {}
ActionButton12 = {}
UIWidgetTopCenterContainerFrame = {}
local locale = "ruRU"
function GetLocale() return locale end

local count = 0
local function check(value, msg)
	assert(value, msg)
	count = count + 1
end

local function setup(style, preset, onTop)
	local T = {screenWidth=3440, screenHeight=1440, realm = "Realm", name = "Player"}
	local C = {general={uiscale=.7},chat={},stats={},nameplate={},
		skins = {style = style, layout_preset = preset},
		minimap = {enable = true, on_top = onTop or false, size = 130},
		actionbar = {enable = true, rightbars = 2, bar7_num=12, bottombars=3, button_size = 25, button_space = 3},
		unitframe = {boss_on_right = true, arena_on_right = true},
		media = {
			blank = "flat", texture = "original",
			border_color = {0.37, 0.3, 0.3, 1}, backdrop_color = {0, 0, 0, 1},
			normal_font = "normal", pixel_font = [[Interface\AddOns\BorealUI\Media\Fonts\Pixel.ttf]], pixel_font_size = 8,
		},
		font = {action_bars_font = [[Interface\AddOns\BorealUI\Media\Fonts\Pixel.ttf]], action_bars_font_size = 8, chat_font = "custom"},
	}
	BorealUI = {T,C,{}}
	run("BorealUI/Config/Positions.lua")
	run("BorealUI/Core/Style.lua")
	run("BorealUI/Core/LayoutPresets.lua")
	T.ConfigureStyleMedia()
	return T, C
end

local T, C = setup("BorealUI")
check(T.borealStyle and not T.elvStyle and not T.elvLayout, "Default style/layout regression")
check(C.position.minimap[1] == "BOTTOMRIGHT", "Original minimap changed")
check(C.media.texture:find("BorealStatus", 1, true), "Original texture changed")
check(T.PositionProfileKey(1) == "1", "Old stored key must remain intact")
T, C = setup("ShestakUI")
check(C.skins.shestak_style and C.media.texture == "original", "Legacy style changed")
T, C = setup("Blizzard UI", "ELVUI")
check(T.blizzardStyle and not T.elvLayout and T.PositionProfileKey(1) == "1", "Blizzard layout must be untouched")
T, C = setup("ElvUI")
check(T.elvStyle and not T.borealStyle and not T.elvLayout, "Style is independent")
check(C.media.texture:find("ElvBar.tga", 1, true) and C.media.border_color[1] == 0, "Flat palette missing")
check(C.font.action_bars_font_size == 12 and C.font.chat_font == T.borealTextFont, "ElvUI fonts missing")
check(C.position.minimap[1] == "BOTTOMRIGHT", "Style alone changed coordinates")
T, C = setup("BorealUI", "ELVUI")
check(T.borealStyle and T.elvLayout and T.minimapOnTop, "Layout is independent")
check(C.position.minimap[1] == "TOPRIGHT" and C.position.quest[1] == "TOPRIGHT", "Top-right anchors missing")
check(C.position.bottom_bars[1] == "BOTTOM" and C.position.unitframes.player[4] == -C.position.unitframes.target[4], "Combat layout not centered")
check(C.position.unitframes.raid_dps[1] == "TOPLEFT" and C.position.unitframes.raid_heal[1] == "TOPLEFT", "Raid layout missing")
check(C.minimap.on_top == false and C.actionbar.rightbars == 2, "Preset changed existing options")
check(T.PositionProfileKey(2) == "2:ELVUI", "Separate saved key missing")

BorealUIOptionsGlobal = {Realm = {Player = false, Current_Profile = {Player = 1}}, Current_Profile = 1}
local original = {ChatFrame1 = {"BOTTOMLEFT", "UIParent", "BOTTOMLEFT", 13, 14}}
BorealUIPositions = {["1"] = original, ["2"] = {Other = {"CENTER"}}}
BorealUIPositionsPerChar = nil
local elv = T.CurrentProfile()
elv.ChatFrame1 = {"BOTTOMLEFT", "UIParent", "BOTTOMLEFT", 55, 66}
check(BorealUIPositions["1"] == original and original.ChatFrame1[4] == 13, "Elv changes clobbered legacy position")
C.skins.layout_preset = "BOREAL_DEFAULT"
check(T.CurrentProfile() == elv, "Pending dropdown changed active bucket before reload")
BorealUIOptionsGlobal.Current_Profile = 2
check(next(T.CurrentProfile()) == nil and BorealUIPositions["2"].Other, "Profiles are not independent")
BorealUIOptionsGlobal.Current_Profile = 1
T.CurrentProfile(true)
check(next(T.CurrentProfile()) == nil and original.ChatFrame1[4] == 13, "Reset clobbered original layout")
BorealUIOptionsGlobal.Realm.Player = true
T.CurrentProfile().ChatFrame1 = {"CENTER"}
check(BorealUIPositionsPerChar ~= BorealUIPositions and next(BorealUIPositions["1:ELVUI"]) == nil, "Personal profile aliased global profile")
T.CurrentProfile(true)
check(BorealUIPositions["1"] == original, "Personal reset changed global positions")
BorealUIOptionsGlobal.Realm.Player = false
T, C = setup("ElvUI", "BOREAL_DEFAULT", true)
check(T.CurrentProfile() == original and T.minimapOnTop, "Original layout/position was not recoverable")
T, C = setup("Bogus", "Bogus")
check(T.borealStyle and C.skins.layout_preset == "BOREAL_DEFAULT", "Unknown setting fallback broken")
T, C = setup("ElvUI", "ELVUI")
check(T.elvGrid and T.elvGrid.lowerCount == 9, "Reference grid missing")
check(T.PositionProfileKey(1) == "1:ELVUI:Wide", "Combined layout positions missing")
check(math.abs(T.elvGrid.main*8+7-T.elvGrid.utility*12-11)<.01, "Row widths differ")
locale = "zhCN"
T, C = setup("ElvUI", "ELVUI")
check(not T.borealHeadingFont and C.font.action_bars_font:find("Pixel.ttf", 1, true), "CJK font fallback broken")
print(count.." layout/style checks passed")
