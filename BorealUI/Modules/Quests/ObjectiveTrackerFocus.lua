local T = unpack(BorealUI)

local focusHeader = ObjectiveTrackerFrame.Header
-- The native tracker hides itself when no objectives remain after filtering.
local parent = T.blizzardStyle and UIParent or ObjectiveTrackerAnchor
local focusButton = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
focusButton:SetSize(56, 18)
focusButton:SetText(L_TRACKER_FOCUS)
if T.blizzardStyle then
	focusButton:SetFrameStrata(ObjectiveTrackerFrame:GetFrameStrata())
	focusButton:SetFrameLevel(ObjectiveTrackerFrame:GetFrameLevel() + 5)
	focusButton:SetClampedToScreen(true)
else
	focusButton:SkinButton()
end
focusButton:RegisterForClicks("LeftButtonUp", "RightButtonUp")

local focus = false
local localQuests = {}
local modules = {QuestObjectiveTracker, CampaignQuestObjectiveTracker, WorldQuestObjectiveTracker}

local function UpdateFocusButton()
	local headerVisible = focusHeader:IsVisible()
	focusButton:ClearAllPoints()
	if T.blizzardStyle and not headerVisible then
		focusButton:SetPoint("TOPRIGHT", ObjectiveTrackerFrame, "TOPRIGHT", -24, 0)
	else
		focusButton:SetPoint("RIGHT", focusHeader.MinimizeButton, "LEFT", -4, 0)
	end
	focusButton:SetShown(focus or headerVisible)
end

local function GetLocationMap(mapID)
	local info = mapID and C_Map.GetMapInfo(mapID)
	while info and info.mapType == Enum.UIMapType.Micro and info.parentMapID > 0 do
		info = C_Map.GetMapInfo(info.parentMapID)
	end
	return info and info.mapID
end

local function RefreshFocus()
	wipe(localQuests)
	local playerMap = C_Map.GetBestMapForUnit("player")
	local locationMap = GetLocationMap(playerMap)
	if focus and locationMap then
		for _, mapID in ipairs({locationMap, playerMap ~= locationMap and playerMap or nil}) do
			local quests = C_QuestLog.GetQuestsOnMap(mapID)
			if canaccessvalue(quests) then
				for _, quest in ipairs(quests or {}) do
					local id = quest.questID
					if canaccessvalue(id) and id then localQuests[id] = true end
				end
			end
		end
	end
	localQuests.mapID = locationMap
	for _, tracker in ipairs(modules) do tracker:MarkDirty() end
	UpdateFocusButton()
	if focus then focusButton:GetFontString():SetTextColor(1, 0.82, 0)
	else focusButton:GetFontString():SetTextColor(1, 1, 1) end
end

local function ShouldShowQuest(id)
	local superTrackedQuestID = C_SuperTrack.GetSuperTrackedQuestID()
	if canaccessvalue(superTrackedQuestID) and superTrackedQuestID == id then
		return true
	end

	local settings = BorealUISettingsPerChar or {}
	local complete = C_QuestLog.ReadyForTurnIn(id)
	if not canaccessvalue(complete) then return true end
	if complete then return settings.TrackerFocusCompleted == true end
	if settings.TrackerFocusInProgress == false then return false end
	local pins = settings.TrackerFocusPins and settings.TrackerFocusPins.quest
	if pins and pins[id] then return true end
	if not localQuests.mapID or localQuests[id] then return true end
	local mapID = GetQuestUiMapID and GetQuestUiMapID(id, true)
	if not canaccessvalue(mapID) then return true end
	return GetLocationMap(mapID) == localQuests.mapID
end

for _, tracker in ipairs(modules) do
	local layout = tracker.LayoutBlock
	tracker.LayoutBlock = function(self, block, ...)
		local id = block.id
		if focus and canaccessvalue(id) and type(id) == "number" and not ShouldShowQuest(id) then
			block.used = nil
			return true
		end
		return layout(self, block, ...)
	end
end

local function ToggleFilter(key, default)
	BorealUISettingsPerChar = BorealUISettingsPerChar or {}
	local current = BorealUISettingsPerChar[key]
	if current == nil then current = default end
	BorealUISettingsPerChar[key] = not current
	RefreshFocus()
end

focusButton:SetScript("OnClick", function(self, button)
	if button == "RightButton" then
		MenuUtil.CreateContextMenu(self, function(_, menu)
			menu:CreateTitle(L_TRACKER_FOCUS_FILTERS)
			local pinsMenu = menu:CreateButton(L_TRACKER_FOCUS_PINS)
			local hasQuests = false
			for index = 1, C_QuestLog.GetNumQuestWatches() do
				local id = C_QuestLog.GetQuestIDForQuestWatchIndex(index)
				if canaccessvalue(id) and id then
					local title = C_QuestLog.GetTitleForQuestID(id)
					if canaccessvalue(title) and title then
						hasQuests = true
						pinsMenu:CreateCheckbox(title, function(questID)
							local saved = BorealUISettingsPerChar and BorealUISettingsPerChar.TrackerFocusPins
							return saved and saved.quest and saved.quest[questID] == true
						end, function(questID)
							BorealUISettingsPerChar = BorealUISettingsPerChar or {}
							local settings = BorealUISettingsPerChar
							settings.TrackerFocusPins = settings.TrackerFocusPins or {}
							local saved = settings.TrackerFocusPins
							saved.quest = saved.quest or {}
							saved.quest[questID] = not saved.quest[questID] or nil
							RefreshFocus()
						end, id)
					end
				end
			end
			if not hasQuests then pinsMenu:SetEnabled(false) end
			menu:CreateCheckbox(L_TRACKER_FOCUS_IN_PROGRESS, function()
				return not BorealUISettingsPerChar or BorealUISettingsPerChar.TrackerFocusInProgress ~= false
			end, function() ToggleFilter("TrackerFocusInProgress", true) end)
			menu:CreateCheckbox(L_TRACKER_FOCUS_COMPLETED, function()
				return BorealUISettingsPerChar and BorealUISettingsPerChar.TrackerFocusCompleted == true
			end, function() ToggleFilter("TrackerFocusCompleted", false) end)
		end)
	else
		focus = not focus
		BorealUISettingsPerChar = BorealUISettingsPerChar or {}
		BorealUISettingsPerChar.TrackerFocusEnabled = focus
		RefreshFocus()
	end
end)
focusButton:SetScript("OnEnter", function(self)
	GameTooltip:SetOwner(self, "ANCHOR_LEFT")
	GameTooltip:AddLine(L_TRACKER_FOCUS_HELP, 1, 1, 1, true)
	GameTooltip:Show()
end)
focusButton:SetScript("OnLeave", GameTooltip_Hide)
focusHeader:HookScript("OnShow", UpdateFocusButton)
focusHeader:HookScript("OnHide", UpdateFocusButton)
UpdateFocusButton()

local focusEvents = CreateFrame("Frame")
for _, event in ipairs({"PLAYER_ENTERING_WORLD", "ZONE_CHANGED", "ZONE_CHANGED_INDOORS", "ZONE_CHANGED_NEW_AREA", "QUEST_LOG_UPDATE", "QUEST_POI_UPDATE", "SUPER_TRACKING_CHANGED"}) do
	focusEvents:RegisterEvent(event)
end
focusEvents:SetScript("OnEvent", function(_, event)
	if event == "PLAYER_ENTERING_WORLD" then
		focus = BorealUISettingsPerChar and BorealUISettingsPerChar.TrackerFocusEnabled == true or false
	end
	if focus then RefreshFocus() end
end)
