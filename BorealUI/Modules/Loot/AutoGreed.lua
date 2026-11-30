local T, C, L = unpack(BorealUI)

local qualityOptions = {
	[Enum.ItemQuality.Uncommon] = "loot_roll_uncommon",
	[Enum.ItemQuality.Rare] = "loot_roll_rare",
	[Enum.ItemQuality.Epic] = "loot_roll_epic",
}

local function RollAndLog(rollID, rollType, label)
	local link = C.automation.loot_roll_log and GetLootRollItemLink(rollID)
	RollOnLoot(rollID, rollType)
	if not canaccessvalue(link) or not link then return end

	local destination = DEFAULT_CHAT_FRAME
	for index = 2, Constants.ChatFrameConstants.MaxChatWindows do
		local chat = _G["ChatFrame"..index]
		local _, _, _, _, _, _, shown = FCF_GetChatWindowInfo(index)
		if chat and shown and GetChatWindowMessages then
			for _, messageType in ipairs({GetChatWindowMessages(index)}) do
				if messageType == "LOOT" then
					destination = chat
					break
				end
			end
			if destination == chat then break end
		end
	end
	destination:AddMessage(("|cff80e6d1BorealUI|r: %s — %s"):format(link, label))
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("START_LOOT_ROLL")
frame:SetScript("OnEvent", function(_, _, rollID)
	if not rollID or UnitLevel("player") ~= GetMaxPlayerLevel() then return end

	local _, _, _, quality, bindOnPickup, _, canGreed, canDisenchant = GetLootRollItemInfo(rollID)
	if not canaccessvalue(quality) or not canaccessvalue(bindOnPickup) or bindOnPickup == nil then return end

	local option = qualityOptions[quality]
	local mode = option and C.automation[option]
	if mode ~= "GREED" and mode ~= "DISENCHANT" then return end

	local binding = C.automation.loot_roll_binding
	if bindOnPickup then
		if binding ~= "BOP" and binding ~= "BOE_BOP" then return end
	else
		if binding ~= "BOE" and binding ~= "BOE_BOP" then return end

		-- The roll flag is also false for items that never bind.
		local link = GetLootRollItemLink(rollID)
		if not canaccessvalue(link) or not link then return end

		local bindType = select(14, C_Item.GetItemInfo(link))
		if not canaccessvalue(bindType) or bindType ~= Enum.ItemBind.OnEquip then return end
	end

	if mode == "DISENCHANT" and canaccessvalue(canDisenchant) and canDisenchant then
		RollAndLog(rollID, 3, ROLL_DISENCHANT or "Disenchant")
	elseif canaccessvalue(canGreed) and canGreed then
		RollAndLog(rollID, 2, GREED or "Greed")
	end
end)
