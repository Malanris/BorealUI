local T, C = unpack(BorealUI)

local enchantSlots = {
	[INVSLOT_HEAD] = true, [INVSLOT_SHOULDER] = true, [INVSLOT_CHEST] = true,
	[INVSLOT_LEGS] = true, [INVSLOT_FEET] = true, [INVSLOT_FINGER1] = true,
	[INVSLOT_FINGER2] = true, [INVSLOT_MAINHAND] = true,
}

function T.GetEquipmentWarnings(link, slot, checkEnchant, checkSockets)
	if not canaccessvalue(link) or not link then return end
	local enchant, gem1, gem2, gem3, gem4 = link:match("item:%d+:([^:]*):([^:]*):([^:]*):([^:]*):([^:|]*)")
	local missingEnchant = checkEnchant and enchantSlots[slot] and enchant
		and (enchant == "" or enchant == "0")
	local missingSockets
	if checkSockets and enchant then
		local sockets, gems = 0, 0
		local stats = C_Item.GetItemStats(link)
		if canaccessvalue(stats) and stats then
			for stat, count in pairs(stats) do
				if stat:find("^EMPTY_SOCKET_") and canaccessvalue(count) then
					sockets = sockets + count
				end
			end
			for _, gem in ipairs({gem1 or "", gem2 or "", gem3 or "", gem4 or ""}) do
				if gem ~= "" and gem ~= "0" then gems = gems + 1 end
			end
			if sockets > 0 then
				missingSockets = math.max(0, sockets - gems)
			end
		end
	end
	return missingEnchant, missingSockets
end

local equipment = {
	{"HeadSlot", {"INVTYPE_HEAD"}},
	{"NeckSlot", {"INVTYPE_NECK"}},
	{"ShoulderSlot", {"INVTYPE_SHOULDER"}},
	{"BackSlot", {"INVTYPE_CLOAK"}},
	{"ChestSlot", {"INVTYPE_CHEST", "INVTYPE_ROBE"}},
	{"WristSlot", {"INVTYPE_WRIST"}},
	{"HandsSlot", {"INVTYPE_HAND"}},
	{"WaistSlot", {"INVTYPE_WAIST"}},
	{"LegsSlot", {"INVTYPE_LEGS"}},
	{"FeetSlot", {"INVTYPE_FEET"}},
	{"Finger0Slot", {"INVTYPE_FINGER"}},
	{"Finger1Slot", {"INVTYPE_FINGER"}},
	{"Trinket0Slot", {"INVTYPE_TRINKET"}},
	{"Trinket1Slot", {"INVTYPE_TRINKET"}},
	{"MainHandSlot", {"INVTYPE_WEAPON", "INVTYPE_WEAPONMAINHAND", "INVTYPE_2HWEAPON", "INVTYPE_RANGED", "INVTYPE_RANGEDRIGHT"}},
	{"SecondaryHandSlot", {"INVTYPE_WEAPONOFFHAND", "INVTYPE_SHIELD", "INVTYPE_HOLDABLE"}},
}
local equipSlots = {}
for _, entry in ipairs(equipment) do
	entry.id = GetInventorySlotInfo(entry[1])
	entry.label = _G[entry[1]:upper()] or _G[entry[2][1]] or entry[1]
	for _, equipType in ipairs(entry[2]) do
		equipSlots[equipType] = equipSlots[equipType] or {}
		tinsert(equipSlots[equipType], entry.id)
	end
end

local primaryKeys = {
	[1] = {"ITEM_MOD_STRENGTH_SHORT", "ITEM_MOD_AGILITY_OR_STRENGTH_SHORT", "ITEM_MOD_INTELLECT_OR_STRENGTH_SHORT", "ITEM_MOD_AGILITY_STRENGTH_INTELLECT_SHORT"},
	[2] = {"ITEM_MOD_AGILITY_SHORT", "ITEM_MOD_AGILITY_OR_STRENGTH_SHORT", "ITEM_MOD_AGILITY_OR_INTELLECT_SHORT", "ITEM_MOD_AGILITY_STRENGTH_INTELLECT_SHORT"},
	[4] = {"ITEM_MOD_INTELLECT_SHORT", "ITEM_MOD_INTELLECT_OR_STRENGTH_SHORT", "ITEM_MOD_AGILITY_OR_INTELLECT_SHORT", "ITEM_MOD_AGILITY_STRENGTH_INTELLECT_SHORT"},
}
local secondaryKeys = {
	"ITEM_MOD_CRIT_RATING_SHORT", "ITEM_MOD_HASTE_RATING_SHORT", "ITEM_MOD_MASTERY_RATING_SHORT", "ITEM_MOD_VERSATILITY",
}

local primaryNames = {[1] = L_AUDIT_STRENGTH, [2] = L_AUDIT_AGILITY, [4] = L_AUDIT_INTELLECT}
local statNames = {L_AUDIT_CRIT, L_AUDIT_HASTE, L_AUDIT_MASTERY, L_AUDIT_VERS}

local function ActiveSpec()
	local index = C_SpecializationInfo.GetSpecialization()
	if index then return C_SpecializationInfo.GetSpecializationInfo(index) end
end

local function GetPriority(specID)
	local priorities = BorealUISettingsPerChar and BorealUISettingsPerChar.StatPriorities
	return priorities and priorities[specID]
end

local function GetPrimaryStat(stats, primary)
	for _, key in ipairs(primaryKeys[primary] or {}) do
		local value = stats[key]
		if not canaccessvalue(value) then return end
		if value then return value end
	end
	return 0
end

local function AddVerdict(tooltip, text, r, g, b)
	tooltip:AddLine(text, r or 1, g or 0.82, b or 0, true)
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tooltip)
	if not C.misc.spec_item_verdict or InCombatLockdown() or tooltip ~= GameTooltip or tooltip:IsForbidden() then return end
	local _, link = TooltipUtil.GetDisplayedItem(tooltip)
	if not canaccessvalue(link) or not link then return end

	local _, _, _, equipType = C_Item.GetItemInfoInstant(link)
	local slots = canaccessvalue(equipType) and equipSlots[equipType]
	if not slots then return end

	local specID, specName, _, _, _, primary = ActiveSpec()
	if not specID or not specName or not primaryKeys[primary] then return end

	local stats = C_Item.GetItemStats(link)
	local level = C_Item.GetDetailedItemLevelInfo(link)
	if not canaccessvalue(stats) or not stats or not canaccessvalue(level) or not level then return end

	local specTable = C_Item.GetItemSpecInfo(link)
	if not canaccessvalue(specTable) then return end
	local primaryValue = GetPrimaryStat(stats, primary)
	local fit = specTable and #specTable > 0 and tContains(specTable, specID)
	local strength, agility, intellect = GetPrimaryStat(stats, 1), GetPrimaryStat(stats, 2), GetPrimaryStat(stats, 4)
	if not primaryValue or not strength or not agility or not intellect then return end
	local hasPrimary = strength > 0 or agility > 0 or intellect > 0
	if (specTable and #specTable > 0 and not fit) or (hasPrimary and primaryValue == 0) then
		tooltip:AddLine(" ")
		tooltip:AddLine(L_CHARACTER_AUDIT_SPEC:format(specName), 0.5, 0.9, 0.82)
		AddVerdict(tooltip, L_CHARACTER_AUDIT_WRONG, 1, 0.36, 0.36)
		return
	end

	local current, currentLevel
	for _, id in ipairs(slots) do
		local equipped = GetInventoryItemLink("player", id)
		if not canaccessvalue(equipped) or equipped == link then return end
		if not equipped then
			current, currentLevel = nil, 0
		elseif currentLevel ~= 0 then
			local equippedLevel = C_Item.GetDetailedItemLevelInfo(equipped)
			if not canaccessvalue(equippedLevel) or not equippedLevel then return end
			if not currentLevel or equippedLevel < currentLevel then
				current, currentLevel = equipped, equippedLevel
			end
		end
	end

	tooltip:AddLine(" ")
	tooltip:AddLine(L_CHARACTER_AUDIT_SPEC:format(specName), 0.5, 0.9, 0.82)
	if equipType == "INVTYPE_TRINKET" or select(16, C_Item.GetItemInfo(link)) or (current and select(16, C_Item.GetItemInfo(current))) then
		AddVerdict(tooltip, L_CHARACTER_AUDIT_FIT, 0.45, 0.9, 0.52)
		AddVerdict(tooltip, L_CHARACTER_AUDIT_EFFECT)
		return
	end
	if slots[1] == INVSLOT_MAINHAND or slots[1] == INVSLOT_OFFHAND then
		AddVerdict(tooltip, L_CHARACTER_AUDIT_FIT, 0.45, 0.9, 0.52)
		AddVerdict(tooltip, L_CHARACTER_AUDIT_WEAPONS)
		return
	end
	if not current then
		AddVerdict(tooltip, L_CHARACTER_AUDIT_NO_ITEM, 0.45, 0.9, 0.52)
		return
	end
	local equippedStats = C_Item.GetItemStats(current)
	if not canaccessvalue(equippedStats) or not equippedStats then return end

	local equippedPrimary = GetPrimaryStat(equippedStats, primary)
	if not equippedPrimary then return end
	if primaryValue > equippedPrimary then
		AddVerdict(tooltip, L_AUDIT_PRIMARY_GOOD:format(primaryNames[primary]), 0.45, 0.9, 0.52)
		return
	elseif primaryValue < equippedPrimary then
		AddVerdict(tooltip, L_AUDIT_PRIMARY_BAD:format(primaryNames[primary]), 1, 0.36, 0.36)
		return
	end
	local improves, loses = level > currentLevel, level < currentLevel
	local deltas = {}
	for i, key in ipairs(secondaryKeys) do
		local new, old = stats[key], equippedStats[key]
		if not canaccessvalue(new) or not canaccessvalue(old) then return end
		local delta = (new or 0) - (old or 0)
		deltas[i] = delta
		improves = improves or delta > 0
		loses = loses or delta < 0
	end
	if improves and not loses then
		AddVerdict(tooltip, L_CHARACTER_AUDIT_UPGRADE, 0.45, 0.9, 0.52)
	elseif loses and not improves then
		AddVerdict(tooltip, L_CHARACTER_AUDIT_DOWNGRADE, 1, 0.36, 0.36)
	else
		local order = GetPriority(specID)
		local score = 0
		if order then
			for rank, index in ipairs(order) do
				score = score + (5 - rank) * deltas[index]
			end
		end
		if score > 0 then
			AddVerdict(tooltip, L_AUDIT_PRIORITY_GOOD, 0.45, 0.9, 0.52)
		elseif score < 0 then
			AddVerdict(tooltip, L_AUDIT_PRIORITY_BAD, 1, 0.36, 0.36)
		else
			AddVerdict(tooltip, L_CHARACTER_AUDIT_TRADEOFF)
		end
	end
end)

local function CreateAuditPanel()
	local character = CharacterFrame
	if not character or BorealUICharacterAudit or not CharacterFrameTab3 then return end
	local panel = CreateFrame("Frame", "BorealUICharacterAudit", character, "BackdropTemplate")
	panel:SetPoint("TOPLEFT", character, "TOPLEFT", 11, -28)
	panel:SetPoint("BOTTOMRIGHT", character, "BOTTOMRIGHT", -11, 11)
	panel:SetTemplate("Overlay")
	panel:SetBackdropColor(C.media.backdrop_color[1], C.media.backdrop_color[2], C.media.backdrop_color[3], 1)
	panel:SetFrameLevel(character:GetFrameLevel() + 15)
	panel:EnableMouse(true)
	panel:Hide()

	-- Keep addon frames out of the native subframe list read before ShowUIPanel.
	local tab = CreateFrame("Button", "BorealUICharacterAuditTab", character, "CharacterFrameTabTemplate")
	tab:SetText(L_CHARACTER_AUDIT_TAB)
	tab:SetPoint("TOPLEFT", CharacterFrameTab3, "TOPRIGHT", 1, 0)
	local previousSubframe
	tab:SetScript("OnClick", function()
		if panel:IsShown() then
			character:ShowSubFrame(previousSubframe)
			character:UpdateTitle()
			return
		end

		previousSubframe = character.activeSubframe or "PaperDollFrame"
		-- Hide the native content without registering the audit as a Blizzard subframe.
		character:ShowSubFrame(nil)
		character:SetTitle(L_CHARACTER_AUDIT_TITLE)
		panel:Show()
	end)
	PanelTemplates_TabResize(tab, 0)
	if not T.blizzardStyle and C.skins.blizzard_frames then
		tab.selectedTextY = tab.deselectedTextY or 2
		if not tab.backdrop then T.SkinTab(tab) end
	end
	hooksecurefunc(character, "ShowSubFrame", function()
		panel:Hide()
	end)
	character:HookScript("OnHide", function()
		if panel:IsShown() then
			character:ShowSubFrame(previousSubframe)
			character:UpdateTitle()
		end
	end)

	local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
	title:SetPoint("TOPLEFT", 10, -8)
	local titleFont, _, titleFlags = title:GetFont()
	title:SetFont(titleFont, 12, titleFlags)
	title:SetText(L_CHARACTER_AUDIT_TITLE)
	local priority = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
	priority:SetHeight(20)
	priority:SetText(L_AUDIT_PRIORITY)
	priority:SkinButton()
	priority:SetNormalFontObject(GameFontHighlightSmall)
	priority:SetHighlightFontObject(GameFontHighlightSmall)
	priority:SetPoint("TOPRIGHT", panel, "TOPRIGHT", -10, -7)
	priority:SetWidth(math.ceil(priority:GetFontString():GetStringWidth()) + 16)
	title:SetPoint("RIGHT", priority, "LEFT", -8, 0)
	title:SetWordWrap(false)
	title:SetJustifyH("LEFT")
	priority:SetScript("OnClick", function(self)
		local specID, specName, _, _, _, primary = ActiveSpec()
		if not specID or specID == 0 or not specName or not primaryNames[primary] then return end
		BorealUISettingsPerChar = BorealUISettingsPerChar or {}
		BorealUISettingsPerChar.StatPriorities = BorealUISettingsPerChar.StatPriorities or {}
		local saved = BorealUISettingsPerChar.StatPriorities
		MenuUtil.CreateContextMenu(self, function(_, menu)
			menu:CreateTitle(specName)
			menu:CreateTitle("1. "..primaryNames[primary])
			menu:CreateButton(L_AUDIT_PRIORITY_CLEAR, function() saved[specID] = nil end)
			for i = 1, 4 do
				local rank = i
				local order = saved[specID]
				local submenu = menu:CreateButton(("%d. %s"):format(rank + 1, order and statNames[order[rank]] or "—"))
				for index, label in ipairs(statNames) do
					submenu:CreateButton(label, function(choice)
						local current = saved[specID] or {1, 2, 3, 4}
						for position, existing in ipairs(current) do
							if existing == choice then
								current[position], current[rank] = current[rank], choice
								break
							end
						end
						saved[specID] = current
					end, index)
				end
			end
		end)
	end)
	local levelText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	levelText:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -7)
	local summarySpacing = 5
	local statusText = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	statusText:SetPoint("TOPLEFT", levelText, "BOTTOMLEFT", 0, -summarySpacing)

	local function ColumnHeader(text)
		local label = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		label:SetText(text)
		return label
	end
	local slotHeader = ColumnHeader(L_CHARACTER_AUDIT_SLOT)
	slotHeader:SetPoint("TOPLEFT", statusText, "BOTTOMLEFT", 0, -summarySpacing)
	local itemHeader = ColumnHeader(L_CHARACTER_AUDIT_ITEM)
	itemHeader:SetPoint("TOPLEFT", slotHeader, "TOPLEFT", 90, 0)
	local statusHeader = ColumnHeader(L_CHARACTER_AUDIT_STATUS)
	statusHeader:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
	statusHeader:SetPoint("TOP", slotHeader, "TOP", 0, 0)

	local rows = {}
	for i, slot in ipairs(equipment) do
		local row = CreateFrame("Button", nil, panel)
		row:SetHeight(17)
		row:SetPoint("TOPLEFT", slotHeader, "BOTTOMLEFT", 0, -4 - (i - 1) * 17)
		row:SetPoint("RIGHT", panel, "RIGHT", -10, 0)
		row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
		local label = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		label:SetPoint("LEFT")
		label:SetWidth(85)
		label:SetJustifyH("LEFT")
		label:SetText(slot.label)
		row.item = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		row.item:SetPoint("LEFT", 90, 0)
		row.item:SetJustifyH("LEFT")
		row.item:SetWordWrap(false)
		row.status = row:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
		row.status:SetPoint("RIGHT")
		row.item:SetPoint("RIGHT", row.status, "LEFT", -8, 0)
		row:SetScript("OnEnter", function(self)
			if self.link then
				GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
				GameTooltip:SetHyperlink(self.link)
			end
		end)
		row:SetScript("OnLeave", GameTooltip_Hide)
		rows[i] = row
	end

	local function UpdateAudit()
		local _, equipped = GetAverageItemLevel()
		levelText:SetFormattedText(L_CHARACTER_AUDIT_LEVEL, equipped or 0)
		local enchants, sockets = 0, 0
		for i, slot in ipairs(equipment) do
			local row = rows[i]
			local link = GetInventoryItemLink("player", slot.id)
			row.link = canaccessvalue(link) and link or nil
			row.item:SetText(row.link or L_CHARACTER_AUDIT_EMPTY)
			local enchant, open = T.GetEquipmentWarnings(row.link, slot.id, true, true)
			local warnings = {}
			if enchant then
				enchants = enchants + 1
				tinsert(warnings, L_CHARACTER_AUDIT_ENCHANT)
			end
			if open and open > 0 then
				sockets = sockets + open
				tinsert(warnings, L_CHARACTER_AUDIT_SOCKETS:format(open))
			end
			local checked = enchant ~= nil or open ~= nil
			local status = row.link and (checked and L_CHARACTER_AUDIT_OK or "—") or ""
			if #warnings > 0 then status = table.concat(warnings, " · ") end
			row.status:SetText(status)
			row.status:SetTextColor(1, #warnings > 0 and 0.56 or 0.9, #warnings > 0 and 0.28 or 0.68)
		end
		statusText:SetFormattedText(L_CHARACTER_AUDIT_SUMMARY, enchants, sockets)
	end

	panel:SetScript("OnShow", UpdateAudit)
	panel:RegisterEvent("PLAYER_EQUIPMENT_CHANGED")
	panel:RegisterEvent("SOCKET_INFO_UPDATE")
	panel:RegisterEvent("GET_ITEM_INFO_RECEIVED")
	panel:SetScript("OnEvent", function(self)
		if self:IsVisible() then UpdateAudit() end
	end)
	local function AnchorAuditTab()
		local previous = CharacterFrameTab3:IsShown() and CharacterFrameTab3 or CharacterFrameTab2
		tab:ClearAllPoints()
		tab:SetPoint("TOPLEFT", previous, "TOPRIGHT", 1, 0)
	end
	CharacterFrameTab3:HookScript("OnShow", AnchorAuditTab)
	CharacterFrameTab3:HookScript("OnHide", AnchorAuditTab)
	AnchorAuditTab()
end

local initializer = CreateFrame("Frame")
initializer:RegisterEvent("PLAYER_LOGIN")
initializer:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	CreateAuditPanel()
end)
