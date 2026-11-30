local _, C = unpack(BorealUI)

local panel, title, details, lootHeading, rows
local run, completed, pendingRewards
local function CreatePanel()
	panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
	panel:SetTemplate("Overlay")
	panel:SetFrameStrata("DIALOG")
	panel:SetClampedToScreen(true)
	panel:SetPoint("TOP", UIParent, "TOP", 0, -150)
	panel:SetSize(345, 126)
	panel:EnableMouse(true)

	local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
	close:SetPoint("TOPRIGHT")
	close:SetScript("OnClick", function() panel:Hide() end)
	title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	title:SetPoint("TOPLEFT", 12, -14)
	title:SetPoint("RIGHT", -32, 0)
	title:SetJustifyH("LEFT")
	details = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	details:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -9)
	lootHeading = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	lootHeading:SetPoint("TOPLEFT", details, "BOTTOMLEFT", 0, -13)
	lootHeading:SetText(L_KEYSTONE_LOOT)
	rows = {}
end

local function Update()
	if not panel then CreatePanel() end
	local label = completed.onTime and L_KEYSTONE_IN_TIME or L_KEYSTONE_OVER_TIME
	title:SetText(("%s +%d · %s"):format(completed.name, completed.level, label))
	local seconds = math.floor(completed.time / 1000)
	details:SetFormattedText(L_KEYSTONE_STATS, ("%d:%02d"):format(math.floor(seconds / 60), seconds % 60), tostring(completed.deaths or "—"))

	local y = 75
	local count = #completed.order
	for index = 1, math.max(1, count) do
		local row = rows[index]
		if not row then
			row = CreateFrame("Button", nil, panel)
			row:SetHeight(19)
			row:SetPoint("TOPLEFT", 12, -y)
			row:SetPoint("RIGHT", -12, 0)
			row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			row.text:SetAllPoints()
			row.text:SetJustifyH("LEFT")
			row.text:SetWordWrap(false)
			row:SetScript("OnEnter", function(self)
				if not self.item then return end
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetHyperlink(self.item)
			end)
			row:SetScript("OnLeave", GameTooltip_Hide)
			rows[index] = row
		end
		local id = completed.order[index]
		local item = id and completed.items[id]
		row.item = item and (item.link or ("item:"..id))
		row.text:SetText(item and (item.link or select(2, C_Item.GetItemInfo(id)) or ("#"..id)) or L_KEYSTONE_NO_LOOT)
		row:Show()
		y = y + 19
	end
	for i = math.max(1, count) + 1, #rows do rows[i]:Hide() end
	panel:SetHeight(y + 10)
end

local function AddLoot(result, id, link)
	if not canaccessvalue(id) or not id or not C_Item.IsEquippableItem(id) then return end
	local item = result.items[id]
	if not item then
		item = {}
		result.items[id] = item
		tinsert(result.order, id)
	end
	if link then item.link = link end
end

local function ApplyRewards(result, rewards)
	for _, reward in ipairs(rewards or {}) do
		if not reward.isCurrency then AddLoot(result, reward.rewardID) end
	end
end

local function NewRun()
	return {items = {}, order = {}, instanceID = select(8, GetInstanceInfo())}
end

local frame = CreateFrame("Frame")
for _, event in ipairs({
	"CHALLENGE_MODE_START", "CHALLENGE_MODE_RESET", "CHALLENGE_MODE_DEATH_COUNT_UPDATED",
	"CHALLENGE_MODE_COMPLETED", "CHALLENGE_MODE_COMPLETED_REWARDS", "CHAT_MSG_LOOT",
	"GET_ITEM_INFO_RECEIVED", "PLAYER_ENTERING_WORLD",
}) do
	frame:RegisterEvent(event)
end
frame:SetScript("OnEvent", function(_, event, ...)
	if not C.announcements.keystone_summary then return end
	if event == "CHALLENGE_MODE_START" then
		run = NewRun()
		pendingRewards = nil
		if panel then panel:Hide() end
	elseif event == "CHALLENGE_MODE_RESET" then
		run, pendingRewards = nil, nil
	elseif event == "PLAYER_ENTERING_WORLD" then
		if C_ChallengeMode.IsChallengeModeActive() and not run then
			run = NewRun()
			run.deaths = C_ChallengeMode.GetDeathCount()
		end
	elseif event == "CHALLENGE_MODE_DEATH_COUNT_UPDATED" then
		if run then run.deaths = C_ChallengeMode.GetDeathCount() end
	elseif event == "CHALLENGE_MODE_COMPLETED" then
		local info = C_ChallengeMode.GetChallengeCompletionInfo()
		if not info or info.level < 1 or info.practiceRun then return end
		completed = run or NewRun()
		run = nil
		completed.deaths = C_ChallengeMode.GetDeathCount() or completed.deaths
		completed.time, completed.level, completed.onTime = info.time, info.level, info.onTime
		completed.mapID = info.mapChallengeModeID
		completed.name = C_ChallengeMode.GetMapUIInfo(info.mapChallengeModeID) or L_KEYSTONE_SUMMARY
		completed.lootUntil = GetTime() + 180
		if pendingRewards and pendingRewards.mapID == completed.mapID and pendingRewards.time == completed.time then
			ApplyRewards(completed, pendingRewards.rewards)
		end
		pendingRewards = nil
		Update()
		panel:Show()
	elseif event == "CHALLENGE_MODE_COMPLETED_REWARDS" then
		local mapID, _, time, _, rewards = ...
		if run or not completed or completed.mapID ~= mapID or completed.time ~= time then
			pendingRewards = {mapID = mapID, time = time, rewards = rewards}
			return
		end
		ApplyRewards(completed, rewards)
		if panel and panel:IsShown() then Update() end
	elseif event == "CHAT_MSG_LOOT" then
		if run or not completed or GetTime() > completed.lootUntil or select(8, GetInstanceInfo()) ~= completed.instanceID then return end
		local message, guid = ..., select(12, ...)
		local playerGUID = UnitGUID("player")
		if not canaccessvalue(message) or not canaccessvalue(guid) or not canaccessvalue(playerGUID) then return end
		if not guid or guid == "" then
			local prefix = LOOT_ITEM_SELF and LOOT_ITEM_SELF:match("^(.-)%%")
			if not prefix or prefix == "" or message:sub(1, #prefix) ~= prefix then return end
		elseif guid ~= playerGUID then
			return
		end
		local link = message:match("(|c%x+|Hitem:[^|]+|h.-|h|r)") or message:match("(|Hitem:[^|]+|h.-|h)")
		if not link then return end
		AddLoot(completed, C_Item.GetItemInfoInstant(link), link)
		if panel and panel:IsShown() then Update() end
	elseif event == "GET_ITEM_INFO_RECEIVED" then
		local id = ...
		if panel and panel:IsShown() and completed and canaccessvalue(id) and id and completed.items[id] then Update() end
	end
end)

SLASH_BOREALUIKEYSUMMARY1 = "/borealkey"
SlashCmdList.BOREALUIKEYSUMMARY = function()
	if not C.announcements.keystone_summary or not completed then return end
	Update()
	panel:Show()
end
