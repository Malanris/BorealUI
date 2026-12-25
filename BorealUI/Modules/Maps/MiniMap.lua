local T, C, L = unpack(BorealUI)
if C.minimap.enable ~= true then return end

local MinimapAnchor

local heldMap = CreateFrame("Frame", nil, UIParent)
heldMap:SetFrameStrata("HIGH")
heldMap:SetPoint("CENTER", UIParent, "CENTER", 0, UIParent:GetHeight() * 0.055)
heldMap:Hide()

local savedMap
local bindingName = "BOREALUI_HOLD_MINIMAP"

local function IsBindingHeld(binding)
	if not binding then return false end
	if binding:find("SHIFT-", 1, true) and not IsShiftKeyDown() then return false end
	if binding:find("CTRL-", 1, true) and not IsControlKeyDown() then return false end
	if binding:find("ALT-", 1, true) and not IsAltKeyDown() then return false end
	return IsKeyDown((binding:gsub("^.*%-([^%-]+)$", "%1")), true)
end

local function CloseHeldMap()
	if not savedMap then return end
	local state = savedMap
	savedMap = nil
	Minimap:SetParent(state.parent)
	Minimap:ClearAllPoints()
	for _, point in ipairs(state.points) do Minimap:SetPoint(unpack(point, 1, 5)) end
	Minimap:SetScale(state.scale)
	Minimap:SetFrameStrata(state.strata)
	Minimap:SetFrameLevel(state.level)
	Minimap:SetAlpha(state.alpha)
	Minimap:EnableMouse(state.mouse)
	for _, button in ipairs(state.buttons) do
		button.frame:SetAlpha(button.alpha)
		button.frame:EnableMouse(button.mouse)
	end
	heldMap:Hide()
end

function BorealUI_HoldMinimap(keyState)
	if keyState == "up" then
		CloseHeldMap()
		return
	end
	if savedMap or not Minimap:IsVisible() or (MinimapAnchor and Minimap:GetParent() ~= MinimapAnchor)
		or (InCombatLockdown() and Minimap:IsProtected()) then return end

	savedMap = {
		parent = Minimap:GetParent(), points = {}, buttons = {},
		scale = Minimap:GetScale(),
		strata = Minimap:GetFrameStrata(), level = Minimap:GetFrameLevel(),
		alpha = Minimap:GetAlpha(), mouse = Minimap:IsMouseEnabled(),
	}
	for i = 1, Minimap:GetNumPoints() do savedMap.points[i] = {Minimap:GetPoint(i)} end

	local icons = LibStub and LibStub("LibDBIcon-1.0", true)
	if icons and icons.GetButtonList and icons.GetMinimapButton then
		for _, name in ipairs(icons:GetButtonList()) do
			local button = icons:GetMinimapButton(name)
			if button and button:GetParent() == Minimap and not button:IsProtected() then
				tinsert(savedMap.buttons, {frame = button, alpha = button:GetAlpha(), mouse = button:IsMouseEnabled()})
				button:SetAlpha(0)
				button:EnableMouse(false)
			end
		end
	end

	local size = UIParent:GetHeight() * 0.55
	heldMap:SetSize(size, size)
	heldMap:Show()
	Minimap:SetParent(heldMap)
	Minimap:ClearAllPoints()
	Minimap:SetPoint("CENTER", heldMap, "CENTER")
	-- Keep the native map viewport size so the terrain and pins scale together.
	Minimap:SetScale(size / Minimap:GetWidth())
	Minimap:SetFrameStrata("HIGH")
	Minimap:SetFrameLevel(heldMap:GetFrameLevel() + 1)
	Minimap:SetAlpha(C.minimap.hold_opacity / 100)
	Minimap:EnableMouse(false)
end

heldMap:SetScript("OnUpdate", function()
	local first, second = GetBindingKey(bindingName)
	if savedMap and (not (IsBindingHeld(first) or IsBindingHeld(second)) or not savedMap.parent:IsVisible()) then
		CloseHeldMap()
	end
end)
heldMap:RegisterEvent("PLAYER_LEAVING_WORLD")
heldMap:RegisterEvent("PLAYER_ENTERING_WORLD")
heldMap:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_LEAVING_WORLD" then
		CloseHeldMap()
		return
	end
	local settings = BorealUISettingsPerChar
	if not settings or settings.HoldMinimapBindingInitialized or InCombatLockdown() then return end
	local action = GetBindingAction("SHIFT-SPACE")
	if not GetBindingKey(bindingName) and action == "" then
		if not SetBinding("SHIFT-SPACE", bindingName) then return end
		SaveBindings(GetCurrentBindingSet())
	end
	settings.HoldMinimapBindingInitialized = true
end)


SLASH_FARMMODE1 = "/farmmode"
SLASH_FARMMODE2 = "/афкььщву"
SLASH_FARMMODE3 = "/fm"
SLASH_FARMMODE4 = "/аь"

if T.blizzardStyle then
	local normalScale
	SlashCmdList.FARMMODE = function()
		if InCombatLockdown() then return end
		if normalScale then
			MinimapCluster:SetScale(normalScale)
			normalScale = nil
		else
			normalScale = MinimapCluster:GetScale()
			MinimapCluster:SetScale(normalScale * 1.65)
		end
	end
	return
end

----------------------------------------------------------------------------------------
--	Minimap border
----------------------------------------------------------------------------------------
MinimapAnchor = CreateFrame("Frame", "MinimapAnchor", UIParent)
MinimapAnchor:CreatePanel("ClassColor", C.minimap.size, C.minimap.size, unpack(C.position.minimap))
if T.borealStyle then
	T.StyleFrostFrame(MinimapAnchor, {0.45, 0.69, 0.82, 1})
elseif T.elvStyle then
	MinimapAnchor:SetBackdropBorderColor(unpack(C.media.border_color))
	if T.minimapOnTop then
		local strip = CreateFrame("Frame",nil,MinimapAnchor)
		strip:SetTemplate("Default")
		strip:SetPoint("TOPLEFT",MinimapAnchor,"BOTTOMLEFT",0,-2)
		strip:SetPoint("TOPRIGHT",MinimapAnchor,"BOTTOMRIGHT",0,-2)
		strip:SetHeight(22)
		local zone = strip:CreateFontString(nil,"OVERLAY")
		local clock = strip:CreateFontString(nil,"OVERLAY")
		for _,label in ipairs({zone,clock}) do
			label:SetFont(T.borealHeadingFont or C.media.normal_font,14,"OUTLINE")
		end
		clock:SetPoint("RIGHT",-5,0)
		clock:SetTextColor(unpack(C.media.classborder_color))
		zone:SetPoint("LEFT",5,0)
		zone:SetPoint("RIGHT",clock,"LEFT",-5,0)
		zone:SetJustifyH("LEFT")
		zone:SetWordWrap(false)
		local function UpdateStrip()
			if T.referenceLayout then
				zone:SetText(GetGuildInfo("player") or NO_GUILD or GUILD)
				clock:SetText(FRIENDS..": "..C_FriendList.GetNumFriends())
				return
			end
			zone:SetText(GetMinimapZoneText())
			clock:SetText(date("%H:%M"))
		end
		for _,event in ipairs({"PLAYER_ENTERING_WORLD","ZONE_CHANGED","ZONE_CHANGED_INDOORS","ZONE_CHANGED_NEW_AREA"}) do strip:RegisterEvent(event) end
		strip:SetScript("OnEvent",UpdateStrip)
		local elapsed = 0
		strip:SetScript("OnUpdate",function(_,dt)
			elapsed = elapsed+dt
			if elapsed >= 5 then elapsed=0; UpdateStrip() end
		end)
	end
end

-- Disable Minimap Cluster
MinimapCluster:EnableMouse(false)

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event)
	self:UnregisterEvent(event)
	-- Parent Minimap into our frame
	Minimap:SetParent(MinimapAnchor)
	Minimap:ClearAllPoints()
	Minimap:SetPoint("TOPLEFT", MinimapAnchor, "TOPLEFT", 2, -2)
	Minimap:SetPoint("BOTTOMRIGHT", MinimapAnchor, "BOTTOMRIGHT", -2, 2)
	Minimap:SetSize(MinimapAnchor:GetWidth(), MinimapAnchor:GetWidth())

	MinimapBackdrop:ClearAllPoints()
	MinimapBackdrop:SetPoint("TOPLEFT", MinimapAnchor, "TOPLEFT", 2, -2)
	MinimapBackdrop:SetPoint("BOTTOMRIGHT", MinimapAnchor, "BOTTOMRIGHT", -2, 2)
	MinimapBackdrop:SetSize(MinimapAnchor:GetWidth(), MinimapAnchor:GetWidth())

	-- Instance Difficulty icon
	MinimapCluster.InstanceDifficulty:SetParent(Minimap)
	MinimapCluster.InstanceDifficulty:ClearAllPoints()
	MinimapCluster.InstanceDifficulty:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", 1, 3)
	MinimapCluster.InstanceDifficulty.Default.Border:Hide()
	MinimapCluster.InstanceDifficulty.Default.Background:SetSize(28, 28)
	MinimapCluster.InstanceDifficulty.Default.Background:SetVertexColor(0.6, 0.3, 0)

	-- Guild Instance Difficulty icon
	MinimapCluster.InstanceDifficulty.Guild.Border:Hide()
	MinimapCluster.InstanceDifficulty.Guild.Background:SetSize(28, 28)
	MinimapCluster.InstanceDifficulty.Guild.Background:ClearAllPoints()
	MinimapCluster.InstanceDifficulty.Guild.Background:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -1, 0)

	-- Challenge Mode icon
	MinimapCluster.InstanceDifficulty.ChallengeMode.Border:Hide()
	MinimapCluster.InstanceDifficulty.ChallengeMode.Background:SetSize(28, 28)
	MinimapCluster.InstanceDifficulty.ChallengeMode.Background:SetVertexColor(0.8, 0.8, 0)
	MinimapCluster.InstanceDifficulty.ChallengeMode.Background:ClearAllPoints()
	MinimapCluster.InstanceDifficulty.ChallengeMode.Background:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -1, 0)

	-- Move QueueStatus icon
	QueueStatusFrame:SetClampedToScreen(true)
	QueueStatusFrame:SetFrameStrata("TOOLTIP")
	QueueStatusButton:ClearAllPoints()
	QueueStatusButton:SetPoint("TOP", Minimap, "TOP", 1, -1)
	QueueStatusButton:SetParent(Minimap)
	QueueStatusButton:SetFrameStrata("TOOLTIP")
	QueueStatusButton:SetFrameLevel(20)
	QueueStatusButton:SetScale(0.5)

	local fixingQueueStatusPoint = false
	hooksecurefunc(QueueStatusButton, "SetPoint", function(self, _, anchor)
		if fixingQueueStatusPoint then return end
		if anchor ~= Minimap then
			fixingQueueStatusPoint = true
			self:ClearAllPoints()
			self:SetPoint("TOP", Minimap, "TOP", 1, -1)
			fixingQueueStatusPoint = false
		end
	end)

	local fixingQueueStatusScale = false
	hooksecurefunc(QueueStatusButton, "SetScale", function(self, scale)
		if fixingQueueStatusScale then return end
		if scale ~= 0.5 then
			fixingQueueStatusScale = true
			self:SetScale(0.5)
			fixingQueueStatusScale = false
		end
	end)

	-- Invites icon
	local InviteTexture = GameTimeCalendarInvitesTexture
	InviteTexture:ClearAllPoints()
	InviteTexture:SetParent(Minimap)
	InviteTexture:SetPoint("TOPRIGHT", Minimap, "TOPRIGHT", -1, -4)
	GameTimeFrame:Hide()

	-- Create button to show invite tooltip and allow open calendar
	local button = CreateFrame("Button", nil, Minimap)
	button:SetAllPoints(InviteTexture)
	if not GameTimeCalendarInvitesTexture:IsShown() then
		button:Hide()
	end

	button:SetScript("OnEnter", function()
		if InCombatLockdown() then return end
		if InviteTexture:IsShown() then
			GameTooltip:SetOwner(button, "ANCHOR_LEFT")
			GameTooltip:AddLine(GAMETIME_TOOLTIP_CALENDAR_INVITES)
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine(GAMETIME_TOOLTIP_TOGGLE_CALENDAR)
			GameTooltip:Show()
		end
	end)

	button:SetScript("OnLeave", function()
		GameTooltip:Hide()
	end)

	button:SetScript("OnClick", function()
		if InCombatLockdown() then return end
		if InviteTexture:IsShown() then
			ToggleCalendar()
		end
	end)

	hooksecurefunc(InviteTexture, "Show", function()
		button:Show()
	end)

	hooksecurefunc(InviteTexture, "Hide", function()
		button:Hide()
	end)

	-- Move Mail icon
	local MailFrame = MinimapCluster.IndicatorFrame.MailFrame
	hooksecurefunc(MailFrame, "SetPoint", function(self, _, anchor)
		if anchor ~= Minimap then
			self:ClearAllPoints()
			self:SetPoint("BOTTOMRIGHT", Minimap, "BOTTOMRIGHT", 4, -1)
		end
	end)
	MiniMapMailIcon:SetTexture("Interface\\AddOns\\BorealUI\\Media\\Textures\\Mail.tga")
	MiniMapMailIcon:SetSize(16, 16)

	-- Move crafting order icon
	local Crafting = MinimapCluster.IndicatorFrame.CraftingOrderFrame
	hooksecurefunc(Crafting, "SetPoint", function(self, _, anchor)
		if anchor ~= Minimap then
			self:ClearAllPoints()
			self:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, 4)
		end
	end)
end)

-- Adjusting for patch 9.0.1 Minimap.xml
Minimap:SetFrameStrata("LOW")
Minimap:SetFrameLevel(2)

-- Hide Border
MinimapCompassTexture:Hide()
if MinimapCluster.BorderTop then MinimapCluster.BorderTop:StripTextures() end

-- Hide Zoom Buttons
Minimap.ZoomIn:Kill()
Minimap.ZoomOut:Kill()

-- Hide Blob Ring
Minimap:SetArchBlobRingScalar(0)
Minimap:SetQuestBlobRingScalar(0)

-- Blizzard can show the zone button again when updating the minimap layout.
local zoneTextButton = MinimapCluster.ZoneTextButton
zoneTextButton:HookScript("OnShow", function(self)
	self:Hide()
end)
zoneTextButton:Hide()

AddonCompartmentFrame:Kill()

-- Hide coords
if T.newPatch then
C_CVar.SetCVar("minimapShowPlayerCoords", 0)
end

-- Garrison icon
if C.minimap.garrison_icon == true then
	ExpansionLandingPageMinimapButton:SetScale(0.6)
	ExpansionLandingPageMinimapButton:ClearAllPoints()
	ExpansionLandingPageMinimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -3, 1)
	hooksecurefunc(ExpansionLandingPageMinimapButton, "SetPoint", function(_, _, _, _, _, y)
		if y ~= 1 then
			ExpansionLandingPageMinimapButton:ClearAllPoints()
			ExpansionLandingPageMinimapButton:SetPoint("TOPLEFT", Minimap, "TOPLEFT", -3, 1)
		end
	end)
else
	ExpansionLandingPageMinimapButton:SetScale(0.0001)
	ExpansionLandingPageMinimapButton:SetAlpha(0)
end

-- Feedback icon
if FeedbackUIButton then
	FeedbackUIButton:ClearAllPoints()
	FeedbackUIButton:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, 0)
	FeedbackUIButton:SetScale(0.8)
end

-- Streaming icon
if StreamingIcon then
	StreamingIcon:ClearAllPoints()
	StreamingIcon:SetPoint("BOTTOM", Minimap, "BOTTOM", 0, -10)
	StreamingIcon:SetScale(0.8)
	StreamingIcon:SetFrameStrata("BACKGROUND")
end

-- GhostFrame
GhostFrame:StripTextures()
GhostFrame:SetTemplate("Overlay")
GhostFrame:StyleButton()
GhostFrame:ClearAllPoints()
GhostFrame:SetPoint(unpack(C.position.ghost))
GhostFrameContentsFrameIcon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
GhostFrameContentsFrameIcon:SetSize(32, 32)
GhostFrameContentsFrame:SetFrameLevel(GhostFrameContentsFrame:GetFrameLevel() + 2)
GhostFrameContentsFrame:CreateBackdrop("Overlay")
GhostFrameContentsFrame.backdrop:SetPoint("TOPLEFT", GhostFrameContentsFrameIcon, -2, 2)
GhostFrameContentsFrame.backdrop:SetPoint("BOTTOMRIGHT", GhostFrameContentsFrameIcon, 2, -2)

-- DurabilityFrame
hooksecurefunc(DurabilityFrame, "SetPoint", function(self, _, parent)
	if parent and parent ~= UIParent then
		self:SetClampedToScreen(false)
		self:ClearAllPoints()
		self:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", 0, LPSTAT_CONFIG.Durability.man and 200 or -90)
	end
end)

-- Enable mouse scrolling
Minimap:EnableMouseWheel(true)
Minimap:SetScript("OnMouseWheel", function(_, d)
	if d > 0 then
		_G.Minimap.ZoomIn:Click()
	elseif d < 0 then
		_G.Minimap.ZoomOut:Click()
	end
end)

-- Hide Game Time
MinimapAnchor:RegisterEvent("PLAYER_LOGIN")
MinimapAnchor:RegisterEvent("ADDON_LOADED")
MinimapAnchor:SetScript("OnEvent", function(_, _, addon)
	if addon == "Blizzard_TimeManager" then
		TimeManagerClockButton:Kill()
	elseif addon == "Blizzard_HybridMinimap" then
		HybridMinimap:SetFrameStrata("BACKGROUND")
		HybridMinimap:SetFrameLevel(100)
		HybridMinimap.MapCanvas:SetUseMaskTexture(false)
		HybridMinimap.CircleMask:SetTexture("Interface\\BUTTONS\\WHITE8X8")
		HybridMinimap.MapCanvas:SetUseMaskTexture(true)
		C_Timer.After(0.5, function()
			Minimap:SetFrameStrata("LOW")
			Minimap:SetFrameLevel(2)
		end)
	end
end)

----------------------------------------------------------------------------------------
--	Right click menu
----------------------------------------------------------------------------------------
local menuFrame = CreateFrame("Frame", "MinimapRightClickMenu", UIParent, "UIDropDownMenuTemplate")
local guildText = IsInGuild() and ACHIEVEMENTS_GUILD_TAB or LOOKINGFORGUILD
local journalText = T.client == "ruRU" and ENCOUNTER_JOURNAL or ADVENTURE_JOURNAL
local micromenu = {
	{text = CHARACTER_BUTTON, notCheckable = 1, func = function()
		ToggleCharacter("PaperDollFrame")
	end},
	{text = PROFESSIONS_BUTTON, notCheckable = 1, func = function()
		-- if InCombatLockdown() then
			-- print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		-- end
		ToggleProfessionsBook()
	end},
	{text = TALENTS_BUTTON, notCheckable = 1, func = function()
		if T.level >= 10 then
			PlayerSpellsUtil.ToggleClassTalentOrSpecFrame()
		else
			if C.general.error_filter ~= "WHITELIST" then
				UIErrorsFrame:AddMessage(format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10), 1, 0.1, 0.1)
			else
				print("|cffffff00"..format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10).."|r")
			end
		end
	end},
	{text = ACHIEVEMENT_BUTTON, notCheckable = 1, func = function()
		ToggleAchievementFrame()
	end},
	{text = QUESTLOG_BUTTON, notCheckable = 1, func = function()
		ToggleQuestLog()
	end},
	{text = guildText, notCheckable = 1, func = function()
		ToggleGuildFrame()
	end},
	{text = SOCIAL_BUTTON, notCheckable = 1, func = function()
		ToggleFriendsFrame()
	end},
	{text = CHAT_CHANNELS, notCheckable = 1, func = function()
		ToggleChannelFrame()
	end},
	{text = PLAYER_V_PLAYER, notCheckable = 1, func = function()
		if T.level >= 10 then
			TogglePVPUI()
		else
			if C.general.error_filter ~= "WHITELIST" then
				UIErrorsFrame:AddMessage(format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10), 1, 0.1, 0.1)
			else
				print("|cffffff00"..format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10).."|r")
			end
		end
	end},
	{text = GROUP_FINDER, notCheckable = 1, func = function()
		if T.level >= 10 then
			PVEFrame_ToggleFrame("GroupFinderFrame", nil)
		else
			if C.general.error_filter ~= "WHITELIST" then
				UIErrorsFrame:AddMessage(format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10), 1, 0.1, 0.1)
			else
				print("|cffffff00"..format(FEATURE_BECOMES_AVAILABLE_AT_LEVEL, 10).."|r")
			end
		end
	end},
	{text = journalText, notCheckable = 1, func = function()
		if C_AdventureJournal.CanBeShown() then
			ToggleEncounterJournal()
		else
			if C.general.error_filter ~= "WHITELIST" then
				UIErrorsFrame:AddMessage(FEATURE_NOT_YET_AVAILABLE, 1, 0.1, 0.1)
			else
				print("|cffffff00"..FEATURE_NOT_YET_AVAILABLE.."|r")
			end
		end
	end},
	{text = COLLECTIONS, notCheckable = 1, func = function()
		-- if InCombatLockdown() then
			-- print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		-- end
		ToggleCollectionsJournal()
	end},
	{text = HOUSING_MICRO_BUTTON, notCheckable = 1, func = function()
		if Kiosk.IsEnabled() then
			return
		end

		HousingFramesUtil.ToggleHousingDashboard()
	end},
	{text = HELP_BUTTON, notCheckable = 1, func = function()
		ToggleHelpFrame()
	end},
	{text = L_MINIMAP_CALENDAR, notCheckable = 1, func = function()
		ToggleCalendar()
	end},
	{text = BATTLEFIELD_MINIMAP, notCheckable = 1, func = function()
		ToggleBattlefieldMap()
	end},
}

if not IsTrialAccount() and C_StorePublic.IsEnabled() then
	tinsert(micromenu, {text = BLIZZARD_STORE, notCheckable = 1, func = function() StoreMicroButton:Click() end})
end

if T.level == GetMaxPlayerLevel() then
	local name = C_Spell.GetSpellName(1302265)	-- Omnium Folio
	tinsert(micromenu, {text = name, notCheckable = 1, func = function()
		if ExpansionLandingPageMinimapButton then
			ExpansionLandingPageMinimapButton:Click()
		end
	end})

	tinsert(micromenu, {text = RATED_PVP_WEEKLY_VAULT, notCheckable = 1, func = function()
		if not WeeklyRewardsFrame then
			WeeklyRewards_LoadUI()
		end
		ToggleFrame(WeeklyRewardsFrame)
	end})
else
	local frame = CreateFrame("Frame")
	frame:RegisterEvent("GARRISON_SHOW_LANDING_PAGE")
	frame:RegisterEvent("PLAYER_ENTERING_WORLD")
	frame:SetScript("OnEvent", function()
		if ExpansionLandingPageMinimapButton.title then
			tinsert(micromenu, {text = ExpansionLandingPageMinimapButton.title, notCheckable = 1, func = function() ExpansionLandingPageMinimapButton:ToggleLandingPage() end})
			frame:UnregisterAllEvents()
		end
	end)
end

local MinimapArea = CreateFrame("Frame", nil, Minimap)
MinimapArea:SetPassThroughButtons("LeftButton")
MinimapArea:SetPropagateMouseMotion(true)
MinimapArea:SetAllPoints()

MinimapArea:SetScript("OnMouseUp", function(_, button)
	local position = MinimapAnchor:GetPoint()
	if button == "RightButton" then
		if InCombatLockdown() then	-- 12.0.5 we cant open any frame in combat except of battlefield zone map
			_G.UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1.0, 0.2, 0.2, 1.0)
			print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		end
		if position:match("LEFT") then
			EasyMenu(micromenu, menuFrame, "cursor", 0, 0, "MENU")
		else
			EasyMenu(micromenu, menuFrame, "cursor", -160, 0, "MENU")
		end
	elseif button == "MiddleButton" then
		MinimapCluster.Tracking.Button:OpenMenu()
		MinimapCluster.Tracking.Button.menu:ClearAllPoints()
		if position:match("LEFT") then
			MinimapCluster.Tracking.Button.menu:SetPoint("TOPLEFT", Minimap, "RIGHT", 4, 0)
		else
			MinimapCluster.Tracking.Button.menu:SetPoint("TOPRIGHT", Minimap, "LEFT", -4, 0)
		end
	end
end)

-- Set Square Map Mask
local frostMask = [[Interface\AddOns\BorealUI\Media\Textures\FrostMask.tga]]
Minimap:SetMaskTexture(T.borealStyle and frostMask or C.media.blank)
Minimap:SetArchBlobRingAlpha(0)
Minimap:SetQuestBlobRingAlpha(0)

-- For others mods with a minimap button, set minimap buttons position in square mode
function GetMinimapShape() return "SQUARE" end

local buttonRefreshPending = false
local function QueueMinimapButtonRefresh()
	if buttonRefreshPending then return end
	buttonRefreshPending = true
	C_Timer.After(0, function()
		buttonRefreshPending = false
		if Minimap:GetParent() ~= MinimapAnchor then return end
		local icons = LibStub and LibStub("LibDBIcon-1.0", true)
		if not icons or not icons.GetButtonList or not icons.GetMinimapButton or not icons.Refresh then return end
		for _, name in ipairs(icons:GetButtonList()) do
			local button = icons:GetMinimapButton(name)
			if button and button:GetParent() == Minimap and button:IsShown()
				and not button:IsProtected() and not button:GetScript("OnUpdate") then
				icons:Refresh(name)
			end
		end
	end)
end

-- Addons can position buttons before BorealUI applies the minimap size and anchors.
local buttonEvents = CreateFrame("Frame")
buttonEvents:RegisterEvent("PLAYER_ENTERING_WORLD")
buttonEvents:RegisterEvent("ADDON_LOADED")
buttonEvents:SetScript("OnEvent", QueueMinimapButtonRefresh)
Minimap:HookScript("OnSizeChanged", QueueMinimapButtonRefresh)



----------------------------------------------------------------------------------------
--	Hide minimap in combat
----------------------------------------------------------------------------------------
if C.minimap.hide_combat == true then
	MinimapAnchor:RegisterEvent("PLAYER_REGEN_ENABLED")
	MinimapAnchor:RegisterEvent("PLAYER_REGEN_DISABLED")
	MinimapAnchor:HookScript("OnEvent", function(self, event)
		if event == "PLAYER_REGEN_ENABLED" then
			self:Show()
		elseif event == "PLAYER_REGEN_DISABLED" then
			if not T.FarmMode then
				self:Hide()
			end
		end
	end)
end

----------------------------------------------------------------------------------------
--	Tracking icon
----------------------------------------------------------------------------------------
local trackButton = MinimapCluster.Tracking.Button
trackButton:ClearAllPoints()
trackButton:SetPoint("BOTTOMLEFT", MinimapAnchor, "BOTTOMLEFT", 5, 6)
MinimapCluster.Tracking.Background:Hide()

if C.minimap.tracking_icon then
	trackButton:SetHighlightTexture(0)
	trackButton:SetSize(16, 16)

	MinimapCluster.Tracking:CreateBackdrop("ClassColor")
	MinimapCluster.Tracking.backdrop:SetPoint("TOPLEFT", trackButton, -2, 2)
	MinimapCluster.Tracking.backdrop:SetPoint("BOTTOMRIGHT", trackButton, 2, -2)
else
	trackButton:ClearAllPoints()
	trackButton:SetPoint("TOP", UIParent, "BOTTOM")
end

----------------------------------------------------------------------------------------
--	Move minimap on top
----------------------------------------------------------------------------------------
if T.minimapOnTop then
	MinimapAnchor:ClearAllPoints()
	if T.elvLayout then
		MinimapAnchor:SetPoint(unpack(C.position.minimap))
	else
		MinimapAnchor:SetPoint("TOPRIGHT", UIParent, "TOPRIGHT", -21, -21)
	end
	if BuffsAnchor then
		local space = (ButtonCollectFrame and ButtonCollectFrame.col) or 1
		BuffsAnchor:ClearAllPoints()
		BuffsAnchor:SetPoint("TOPRIGHT", MinimapAnchor, "TOPLEFT", -25 * space, 0)
	end

	local frame = CreateFrame("Frame")
	frame:RegisterEvent("PLAYER_ENTERING_WORLD")
	frame:SetScript("OnEvent", function()
		frame:UnregisterEvent("PLAYER_ENTERING_WORLD")
		local positionTable = T.CurrentProfile()
		if TeleportMenu then
			TeleportMenu:ClearAllPoints()
			TeleportMenu:SetPoint("TOPLEFT", MinimapAnchor, "BOTTOMLEFT", 0, -13)
		end
		if RaidBuffsAnchor and not positionTable[RaidBuffsAnchor:GetName()] then
			RaidBuffsAnchor:ClearAllPoints()
			RaidBuffsAnchor:SetPoint("TOPLEFT", MinimapAnchor, "BOTTOMLEFT", 0, -3)
		end
		if not T.borealLayoutScale and not positionTable[VehicleAnchor:GetName()] then
			VehicleAnchor:ClearAllPoints()
			VehicleAnchor:SetPoint("TOP", Minimap, "BOTTOM", 0, -27)
		end
		if TooltipAnchor and not positionTable[TooltipAnchor:GetName()] then
			TooltipAnchor:ClearAllPoints()
			TooltipAnchor:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -21, 20)
		end

		GhostFrame:ClearAllPoints()
		GhostFrame:SetPoint("TOP", Minimap, "BOTTOM", 0, -5)

		if stArchaeologyFrame then
			stArchaeologyFrame:ClearAllPoints()
			stArchaeologyFrame:SetPoint("TOPRIGHT", Minimap, "BOTTOMRIGHT", 2, -5)
		end

		if AutoButtonAnchor and not positionTable[AutoButtonAnchor:GetName()] then
			AutoButtonAnchor:ClearAllPoints()
			AutoButtonAnchor:SetPoint("TOPLEFT", Minimap, "BOTTOMLEFT", -2, -27)
		end

		if AutoButtonAnchor and not positionTable[AutoButtonAnchor:GetName()] then
			AutoButtonAnchor:ClearAllPoints()
			AutoButtonAnchor:SetPoint("TOPLEFT", Minimap, "BOTTOMLEFT", -2, -27)
		end

		if StuffingFrameBags and not positionTable[StuffingFrameBags:GetName()] then
			StuffingFrameBags:ClearAllPoints()
			StuffingFrameBags:SetPoint("BOTTOMRIGHT", UIParent, "BOTTOMRIGHT", -21, 20)
		end

	end)
end

----------------------------------------------------------------------------------------
--	Farm mode for minimap(by Elv22)
----------------------------------------------------------------------------------------
T.FarmMode = false
SlashCmdList.FARMMODE = function()
	if T.FarmMode == false then
		MinimapAnchor:SetSize(C.minimap.size * 1.65, C.minimap.size * 1.65)
		Minimap:SetSize(MinimapAnchor:GetWidth(), MinimapAnchor:GetWidth())
		T.FarmMode = true
	else
		MinimapAnchor:SetSize(C.minimap.size, C.minimap.size)
		Minimap:SetSize(MinimapAnchor:GetWidth(), MinimapAnchor:GetWidth())
		T.FarmMode = false
	end
end


----------------------------------------------------------------------------------------
--	Farm mode mouseover button(by m2jest1c)
----------------------------------------------------------------------------------------
local farm = CreateFrame("Button", "FarmMode", UIParent)
farm:SetTemplate("ClassColor")
if C.actionbar.toggle_mode == true then
	farm:SetPoint("TOPLEFT", Minimap, "TOPRIGHT", 3, -18)
else
	farm:SetPoint("TOPLEFT", Minimap, "TOPRIGHT", 3, 2)
end
farm:SetSize(19, 19)
farm:SetAlpha(0)

farm.t = farm:CreateTexture(nil, "OVERLAY")
farm.t:SetTexture("Interface\\Icons\\inv_misc_map_01")
farm.t:SetTexCoord(0.1, 0.9, 0.1, 0.9)
farm.t:SetPoint("TOPLEFT", farm, 2, -2)
farm.t:SetPoint("BOTTOMRIGHT", farm, -2, 2)

farm:SetScript("OnClick", function()
	SlashCmdList.FARMMODE()
end)

farm:SetScript("OnEnter", function()
	farm:FadeIn()
	GameTooltip:SetOwner(farm, "ANCHOR_LEFT")
	GameTooltip:AddLine(L_MINIMAP_FARM, 0.40, 0.78, 1)
	GameTooltip:Show()
end)

farm:SetScript("OnLeave", function()
	farm:FadeOut()
	GameTooltip:Hide()
end)
