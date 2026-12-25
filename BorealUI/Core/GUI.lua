local T, C, L = unpack(BorealUI)

-- Spells lists initialization
C.filger.buff_spells_list = {}
C.filger.proc_spells_list = {}
C.filger.debuff_spells_list = {}
C.filger.aura_bar_spells_list = {}
C.filger.aura_bar_player_spells_list = {}
C.filger.cd_spells_list = {}
C.filger.ignore_spells_list = {}
C.raidframe.plugins_debuffs_list = {}
C.announcements.spells_list = {}
C.raidcooldown.spells_list = {}
C.raidcooldown.spells_list_ver = 1
C.enemycooldown.spells_list = {}
C.enemycooldown.spells_list_ver = 1
C.pulsecooldown.spells_list = {}
C.nameplate.debuffs_list = {}
C.nameplate.buffs_list = {}
C.nameplate.ignore_list = {}
C.nameplate.cast_color_list = {}
C.nameplate.mob_color_list = ""
C.nameplate.mob_color_alt_list = ""
C.combattext.spells_list = {}
C.chat.spam_list = ""
C.font.global_font = false
C.media.profile = "-- Insert Your code here\n"
C.general.choose_profile = 1
C.general.profile_name = "1"
C.options = {}

if not C_AddOns.IsAddOnLoaded("BorealUI_Config") then return end

----------------------------------------------------------------------------------------
--	This Module loads new user settings if BorealUI_Config is loaded
----------------------------------------------------------------------------------------
-- Create the profile boolean
if not BorealUIOptionsGlobal then BorealUIOptionsGlobal = {} end
if BorealUIOptionsGlobal[T.realm] == nil then BorealUIOptionsGlobal[T.realm] = {} end
if BorealUIOptionsGlobal[T.realm][T.name] == nil then BorealUIOptionsGlobal[T.realm][T.name] = false end
if BorealUIOptionsGlobal[T.realm]["Current_Profile"] == nil then BorealUIOptionsGlobal[T.realm]["Current_Profile"] = {} end

-- Create the main options table
if BorealUIOptions == nil then BorealUIOptions = {} end

-- Determine which settings to use
local profile
if BorealUIOptionsGlobal[T.realm][T.name] == true then
	if BorealUIOptionsPerChar == nil then
		BorealUIOptionsPerChar = BorealUIOptions
		BorealUIOptionsGlobal[T.realm]["Current_Profile"][T.name] = BorealUIOptionsGlobal["Current_Profile"] or 1
	end

	BorealUIOptionsGlobal[T.realm]["Current_Profile"][T.name] = BorealUIOptionsGlobal[T.realm]["Current_Profile"][T.name] or 1
	local i = tostring(BorealUIOptionsGlobal[T.realm]["Current_Profile"][T.name])
	BorealUIOptionsPerChar[i] = BorealUIOptionsPerChar[i] or {}
	profile = BorealUIOptionsPerChar[i]
else
	BorealUIOptionsGlobal["Current_Profile"] = BorealUIOptionsGlobal["Current_Profile"] or 1
	local i = tostring(BorealUIOptionsGlobal["Current_Profile"])
	BorealUIOptions[i] = BorealUIOptions[i] or {}
	profile = BorealUIOptions[i]
end

-- Migrate the old green-item toggle without enabling automatic disenchanting.
if profile.loot and profile.loot.auto_greed == true then
	profile.automation = profile.automation or {}
	if profile.automation.loot_roll_uncommon == nil then
		profile.automation.loot_roll_uncommon = "GREED"
	end
end

-- Preserve the style of profiles saved before the style dropdown.
if profile.skins then
	if profile.skins.style == nil and profile.skins.shestak_style == true then
		profile.skins.style = "ShestakUI"
	end
	profile.skins.shestak_style = nil
end

-- Geometry defaults depend on the active style and screen. Keep explicit
-- profile values even when they happen to match today's defaults.
local geometry = {
	actionbar = {button_size=true, bar7_size=true, bar7_row=true, bar7_enable=true, bottombars=true, rightbars_mouseover=true},
	chat = {height=true,width=true},
	minimap = {size=true,on_top=true},
	unitframe = {player_width=true,portrait_enable=true},
}
local skins = profile.skins or {}
if (skins.style or C.skins.style) == "BorealUI" and (skins.layout_preset or C.skins.layout_preset) == "BOREAL_DEFAULT" then
	local scale = T.screenWidth/T.screenHeight <= 1.8 and .8 or 1
	local general = profile.general or {}
	local auto = general.auto_scale
	if auto == nil then auto = C.general.auto_scale end
	local height = auto and T.screenHeight/(T.screenHeight >= 2400 and 3 or T.screenHeight >= 1600 and 2 or 1) or 768/(general.uiscale or C.general.uiscale)
	local k = math.min(1,height/1097)
	local function size(n) return math.floor(n*k*scale+.5) end
	C.chat.width, C.chat.height = size(350), math.floor(200*k)
	C.minimap.size, C.minimap.on_top = size(250), true
	C.unitframe.player_width, C.unitframe.portrait_enable = size(217), true
	local bars = C.actionbar
	bars.button_size, bars.bar7_size = size(38), size(38)
	bars.bottombars, bars.bar7_enable, bars.bar7_row = 3, true, 1
	bars.rightbars_mouseover = false
	T.borealLayoutScale = k*scale
elseif (skins.style or C.skins.style) == "ElvUI" and (skins.layout_preset or C.skins.layout_preset) == "ELVUI" then
	C.actionbar.bottombars, C.actionbar.bar7_enable = 3, true
end

-- Apply or remove saved settings as needed
for group, options in pairs(profile) do
	if C[group] then
		for option, value in pairs(options) do
			if C[group][option] == nil or (C[group][option] == value and not (geometry[group] and geometry[group][option])) then
				-- remove saved vars if they do not exist in lua config anymore, or are the same as the lua config
				profile[group][option] = nil
			else
				C[group][option] = value
			end
		end
	else
		-- profile[group] = nil
	end
end

-- Add global options variable
C.options = profile

-- Load edited profile code
loadstring("local T, C, L = unpack(BorealUI)\n"..C["media"].profile)()