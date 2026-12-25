local T, C, L = unpack(BorealUI)
if not C.nameplate.enable or not (C.nameplate.quests or C.nameplate.quest_border) then return end

----------------------------------------------------------------------------------------
--	Show quest icon on nameplates (based on code from ElvUI)
----------------------------------------------------------------------------------------
local _, ns = ...
local oUF = ns.oUF or oUF
assert(oUF, "oUF not loaded")

local QuestIcon = {
	activeQuests = {} --[questTitle] = questID
}

local ScanTooltip = CreateFrame("GameTooltip", "oUF_QuestIconTooltip", UIParent, "GameTooltipTemplate")
local ThreatTooltip = THREAT_TOOLTIP:gsub("%%d", "%%d-")
local KillIcon = "Interface\\TargetingFrame\\UI-RaidTargetingIcon_8"

local function CheckTextForQuest(text)
	local x, y = strmatch(text, "(%d+)/(%d+)")
	if x and y then
		return floor(y - x)
	elseif not strmatch(text, ThreatTooltip) then
		-- Ignore per-kill bonuses such as (+2.50%), including separate tooltip lines.
		local totals = text:gsub("%+%s*%d+[.,]?%d*%s*%%", "")
		local value = strmatch(totals, "(%d+[.,]?%d*)%s*%%")
		local progress = value and tonumber((value:gsub(",", ".")))
		if progress and progress <= 100 then
			return ceil(100 - progress), true
		end
	end
end

local tracked = setmetatable({}, {__mode = "k"})
local function GetQuests(unitID)
	local _, instanceType = IsInInstance()
	if instanceType == "arena" or instanceType == "pvp" or instanceType == "raid" or C_ChallengeMode.IsChallengeModeActive() then return end

	if not canaccessvalue(unitID) or not unitID or IsInInstance() then return end -- BETA secret error in dungeon
	ScanTooltip:SetOwner(_G.UIParent, "ANCHOR_NONE")
	ScanTooltip:SetUnit(unitID)
	ScanTooltip:Show()

	local QuestList, notMyQuest, activeID
	for i = 3, ScanTooltip:NumLines() do
		local str = _G["oUF_QuestIconTooltipTextLeft" .. i]
		local text = str and str:GetText()
		if not canaccessvalue(text) then break end
		if text and text ~= "" and UnitIsPlayer(text) then
			notMyQuest = text ~= T.name
			activeID = nil
		elseif text and text ~= "" and not notMyQuest then
			local count, percent = CheckTextForQuest(text)

			-- this line comes from one line up in the tooltip
			local activeQuest = QuestIcon.activeQuests[text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")]
			if activeQuest then activeID = activeQuest end

			if count then
				local type, texture, _
				if activeID then
					local index = C_QuestLog.GetLogIndexForQuestID(activeID)
					if index then
						_, texture = GetQuestLogSpecialItemInfo(index)
					end
					for _, objective in ipairs(C_QuestLog.GetQuestObjectives(activeID) or {}) do
						if not objective.finished and (objective.type == "item" or objective.type == "object") then
							type = "LOOT_ITEM"
						elseif not objective.finished and objective.type == "monster" and not percent and not type then
							type = "KILL"
						end
					end
				end

				if texture then
					type = "QUEST_ITEM"
				end

				if not QuestList then QuestList = {} end
				QuestList[#QuestList + 1] = {
					isPercent = percent,
					questID = activeID,
					objective = percent and text:match("^(.-)%d+[.,]?%d*%s*%%"),
					itemTexture = texture,
					objectiveCount = count,
					questType = type or "DEFAULT",
				}
			end
		end
	end

	ScanTooltip:Hide()
	return QuestList
end

local function hideIcons(element)
	tracked[element] = nil
	element:Hide()
	element.Border:Hide()
	element.Item:Hide()
	element.Text:SetText("")
end

local function Update(self, event, arg1)
	local element = self.QuestIcon
	if not element then return end

	local unit = (event == "UNIT_NAME_UPDATE" and arg1) or self.__unit
	if unit ~= self.__unit then return end

	if element.PreUpdate then
		element:PreUpdate()
	end

	hideIcons(element)

	local isQuestUnit
	if C.nameplate.quest_border and canaccessvalue(unit) and unit and C_QuestLog.UnitIsRelatedToActiveQuest then
		local canAttack = UnitCanAttack("player", unit)
		if canaccessvalue(canAttack) and canAttack then
			local related = C_QuestLog.UnitIsRelatedToActiveQuest(unit)
			if canaccessvalue(related) then
				isQuestUnit = related
				element.Border:SetShown(related)
			end
		end
	end

	if not C.nameplate.quests and isQuestUnit == true then return end

	local QuestList = GetQuests(unit)
	if not QuestList then return end

	for i = 1, #QuestList do
		local quest = QuestList[i]
		local objectiveCount = quest.objectiveCount
		local questType = quest.questType
		local isPercent = quest.isPercent

		if isPercent or objectiveCount > 0 then
			if C.nameplate.quest_border and objectiveCount > 0 and (isQuestUnit == nil or isPercent) then
				element.Border:Show()
			end
			if C.nameplate.quests then
				element:Show()
				if isPercent then
					tracked[element] = quest
					element.Text:SetFormattedText("%d%%", objectiveCount)
					element.Text:SetTextColor(0.2, 1, 1)
				else
					tracked[element] = nil
					element.Text:SetText(objectiveCount)
					element.Text:SetTextColor(1, 0.82, 0)
				end
				local icon = quest.itemTexture
				if questType == "LOOT_ITEM" then
					icon = 133639
				elseif questType == "KILL" then
					icon = KillIcon
				end
				element.Item:SetTexture(icon)
				element.Item:SetShown(icon ~= nil)
			end
		end
	end

	if element.PostUpdate then
		return element:PostUpdate()
	end
end

local QueueSync
local function Path(self, ...)
	QueueSync()
	return (self.QuestIcon.Override or Update) (self, ...)
end

local function ForceUpdate(element)
	return Path(element.__owner, "ForceUpdate", element.__owner.unit)
end

-- Quest tooltips can lag behind the log by one kill. Read each bar once
-- after the event burst, then update all visible plates for that objective.
local pending
local function SyncProgress()
	pending = false
	local remaining, fallback = {}, {}
	for element, quest in pairs(tracked) do
		if element:IsVisible() then
			local id = quest.questID
			local key = id or (quest.objective ~= "" and quest.objective)
			if id and not remaining[id] and GetQuestProgressBarPercent then
				local value = GetQuestProgressBarPercent(id)
				if canaccessvalue(value) and type(value) == "number" and value > 0 and value <= 100 then
					remaining[id] = ceil(100 - value)
				end
			end
			if key then
				-- Bonus objectives may have no quest log entry.
				fallback[key] = math.min(fallback[key] or 100, quest.objectiveCount)
			end
		end
	end
	for element, quest in pairs(tracked) do
		local count = remaining[quest.questID] or fallback[quest.questID or quest.objective]
		if count and element:IsVisible() then
			element.Text:SetFormattedText("%d%%", count)
		end
	end
end

QueueSync = function()
	if pending then return end
	pending = true
	C_Timer.After(0.2, SyncProgress)
end

local function Enable(self)
	local element = self.QuestIcon
	if element then
		element.__owner = self
		element.ForceUpdate = ForceUpdate

		self:RegisterEvent("QUEST_LOG_UPDATE", Path, true)
		self:RegisterEvent("UNIT_NAME_UPDATE", Path, true)
		self:RegisterEvent("PLAYER_ENTERING_WORLD", Path, true)

		SetCVar("showQuestTrackingTooltips", 1)

		return true
	end
end

local function Disable(self)
	local element = self.QuestIcon
	if element then
		hideIcons(element)

		self:UnregisterEvent("QUEST_LOG_UPDATE", Path)
		self:UnregisterEvent("UNIT_NAME_UPDATE", Path)
		self:UnregisterEvent("PLAYER_ENTERING_WORLD", Path)
	end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("QUEST_ACCEPTED")
frame:RegisterEvent("QUEST_WATCH_UPDATE")
frame:RegisterEvent("QUEST_LOG_UPDATE")
frame:RegisterEvent("QUEST_REMOVED")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:SetScript("OnEvent", function(self, event)
	QueueSync()
	if event == "QUEST_WATCH_UPDATE" then return end
	wipe(QuestIcon.activeQuests)

	for i = 1, C_QuestLog.GetNumQuestLogEntries() do
		local id = C_QuestLog.GetQuestIDForLogIndex(i)
		if id and id > 0 then
			local title = C_QuestLog.GetTitleForLogIndex(i)
			if title then QuestIcon.activeQuests[title] = id end
		end
	end

end)

oUF:AddElement("QuestIcon", Path, Enable, Disable)
