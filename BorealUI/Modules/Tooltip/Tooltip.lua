local T, C, L = unpack(BorealUI)
if C.tooltip.enable ~= true then return end

----------------------------------------------------------------------------------------
--	Based on aTooltip(by ALZA)
----------------------------------------------------------------------------------------
local StoryTooltip = QuestScrollFrame.StoryTooltip
StoryTooltip:SetFrameLevel(4)

local CampaignTooltip = QuestScrollFrame.CampaignTooltip
T.SkinCloseButton(_G.ItemRefTooltip.CloseButton)

local tooltips = {
	GameTooltip,
	ItemRefTooltip,
	ShoppingTooltip1,
	ShoppingTooltip2,
	FriendsTooltip,
	ItemRefShoppingTooltip1,
	ItemRefShoppingTooltip2,
	StoryTooltip,
	ReputationParagonTooltip,
	CampaignTooltip,
	EmbeddedItemTooltip,
	QuickKeybindTooltip,
	SettingsTooltip,
	-- Addons
	AtlasLootTooltip,
	QuestGuru_QuestWatchTooltip,
	TomTomTooltip,
	LibDBIconTooltip,
	AceConfigDialogTooltip,
	BigWigsOptionsTooltip
}

local backdrop = {
	bgFile = C.media.blank, edgeFile = C.media.blank, edgeSize = T.mult,
	insets = {left = -T.mult, right = -T.mult, top = -T.mult, bottom = -T.mult}
}

for _, tt in pairs(tooltips) do
	if not C_AddOns.IsAddOnLoaded("Aurora") then
		tt.NineSlice:SetAlpha(0)

		local bg = CreateFrame("Frame", nil, tt)
		bg:SetPoint("TOPLEFT")
		bg:SetPoint("BOTTOMRIGHT")
		if tt:GetFrameLevel() - 1 >= 0 then
			bg:SetFrameLevel(tt:GetFrameLevel() - 1)
		else
			bg:SetFrameLevel(0)
		end
		bg:SetTemplate("Transparent")

		local header = tt.CompareHeader
		if header then
			header:StripTextures()
			header:CreateBackdrop("Overlay")
			header.backdrop:SetInside(header, 0, 3)
		end

		tt.GetBackdrop = function() return backdrop end
		tt.GetBackdropColor = function() return C.media.backdrop_color[1], C.media.backdrop_color[2], C.media.backdrop_color[3], C.media.backdrop_alpha end
		tt.GetBackdropBorderColor = function() return unpack(C.media.border_color) end
	end
end

-- Aura container skin
AuraContainerInbound.SetTooltipBackdrop({
	backdropInfo = backdrop,
	borderColor = CreateColor(unpack(C.media.border_color)),
	centerColor = CreateColor(C.media.backdrop_color[1], C.media.backdrop_color[2], C.media.backdrop_color[3], C.media.backdrop_alpha)
})

-- LibExtraTip skin
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
	if not C_AddOns.IsAddOnLoaded("Auc-Advanced") then return end

	local LT = LibStub("LibExtraTip-1")
	for _, Tooltip in pairs({GameTooltip, ItemRefTooltip}) do
		Tooltip:HookScript("OnUpdate", function(self)
			if not LT then return end
			local ExtraTip = LT:GetExtraTip(self)
			if ExtraTip then
				if not ExtraTip.IsDone then
					ExtraTip:StripTextures()
					ExtraTip:CreateBackdrop("Transparent")
					ExtraTip.backdrop:SetPoint("TOPLEFT", 0, -3)
					ExtraTip.backdrop:SetPoint("BOTTOMRIGHT", 0, 2)
					ExtraTip:HookScript("OnShow", function()
						ExtraTip.backdrop:SetFrameLevel(0)
					end)
					ExtraTip.IsDone = true
				end
			end
		end)
	end
end)

-- RaiderIO skin
if C_AddOns.IsAddOnLoaded("RaiderIO") then
	PVEFrame:HookScript("OnShow", function()
		if not RaiderIO_ProfileTooltip.styled then
			RaiderIO_ProfileTooltip.NineSlice:SetAlpha(0)
			RaiderIO_ProfileTooltip:CreateBackdrop("Transparent")
			RaiderIO_ProfileTooltip.backdrop:SetPoint("TOPLEFT", 3, 0)
			RaiderIO_ProfileTooltip.backdrop:SetPoint("BOTTOMRIGHT", -2, 0)
			RaiderIO_ProfileTooltip.styled = true

			if DF_Frame and C.skins.blizzard_frames then
				DF_Frame:StripTextures()
				DF_Frame:SetTemplate("Transparent")
				T.SkinEditBox(DF_Frame.minRioEdit, nil, 15)
				T.SkinEditBox(DF_Frame.maxRioEdit, nil, 15)
				T.SkinCheckBox(DF_Frame.showRIO)
				T.SkinCheckBox(DF_Frame.showClass)
				T.SkinCheckBox(DF_Frame.removeSelfRole)
				T.SkinCheckBox(DF_Frame.showPreviousRIO)
				DF_Frame.applyBtn:SkinButton()
			end
		end
	end)
end

local anchor = CreateFrame("Frame", "TooltipAnchor", UIParent)
anchor:SetSize(200, 40)
anchor:SetPoint(unpack(C.position.tooltip))

-- Hide unwanted lines
local validTooltip = {[GameTooltip] = true, [GameTooltipTooltip] = true, [ItemRefTooltip] = true}
local removeLines = {[_G.FACTION_ALLIANCE] = true, [_G.FACTION_HORDE] = true, [_G.PVP] = true}
TooltipDataProcessor.AddLinePreCall(Enum.TooltipDataLineType.None, function(tooltip, lineData)
	if not validTooltip[tooltip] or tooltip:IsForbidden() then return end
	if not tooltip:IsTooltipType(Enum.TooltipDataType.Unit) then return end

	if T.NotSecretValue(lineData.leftText) and removeLines[lineData.leftText] then
		return true
	end
end)

TooltipDataProcessor.AddLinePreCall(Enum.TooltipDataLineType.Blank, function(tooltip)
	if not validTooltip[tooltip] or tooltip:IsForbidden() then return end
	if not tooltip:IsTooltipType(Enum.TooltipDataType.Unit) then return end

	return true
end)

-- Statusbar
GameTooltipStatusBar:SetStatusBarTexture(C.media.texture)
GameTooltipStatusBar:SetHeight(4)
GameTooltipStatusBar:ClearAllPoints()
GameTooltipStatusBar:SetPoint("TOPLEFT", GameTooltip, "BOTTOMLEFT", 2, 6)
GameTooltipStatusBar:SetPoint("TOPRIGHT", GameTooltip, "BOTTOMRIGHT", -2, 6)

-- Raid icon
local ricon = GameTooltip:CreateTexture("GameTooltipRaidIcon", "OVERLAY")
ricon:SetSize(18, 18)
ricon:SetPoint("BOTTOM", GameTooltip, "TOP", 0, 5)
ricon:SetTexture([[Interface\TargetingFrame\UI-RaidTargetingIcons]])
ricon:Hide()

GameTooltip:HookScript("OnHide", function() ricon:Hide() end)

-- Add caster name and spell id line
if T.newPatch then
	C_CVar.SetCVar("tooltipShowAuraCasterNames", C.aura.cast_by and 1 or 0)
	C_CVar.SetCVar("tooltipShowAuraSpellIDs", C.tooltip.spell_id and 1 or 0)
end

----------------------------------------------------------------------------------------
--	Unit tooltip styling
----------------------------------------------------------------------------------------
local function GetColor(unit)
	if not unit then return end
	local r, g, b

	if UnitIsPlayer(unit) or UnitInPartyIsAI(unit) then
		local _, class = UnitClass(unit)
		local color = canaccessvalue(class) and (CUSTOM_CLASS_COLORS or RAID_CLASS_COLORS)[class]
		if color then
			r, g, b = color.r, color.g, color.b
		else
			r, g, b = 1, 1, 1
		end
	elseif UnitIsTapDenied(unit) or UnitIsDead(unit) then
		r, g, b = 0.6, 0.6, 0.6
	else
		local reaction = T.oUF_colors.reaction[UnitReaction(unit, "player")]
		if reaction then
			r, g, b = reaction:GetRGB()
		else
			r, g, b = 1, 1, 1
		end
	end

	return r, g, b
end

if C.tooltip.cursor then
	local cursorAnchor = "ANCHOR_CURSOR_RIGHT"
	local trackedOwner, defaultAnchor, defaultPoint
	local pending = false

	local function UpdateCursorAnchor(tooltip)
		local widgetSetID = tooltip.widgetContainer and tooltip.widgetContainer.widgetSetID
		if not canaccessvalue(widgetSetID) or widgetSetID then return end

		local owner, anchorType = tooltip:GetOwner(), tooltip:GetAnchorType()
		if not canaccessvalue(owner) or owner ~= trackedOwner then return end
		if not canaccessvalue(anchorType) then return end

		if C.tooltip.cursor_shift and not IsShiftKeyDown() then
			if defaultPoint and anchorType == cursorAnchor then
				tooltip:SetAnchorType(defaultAnchor)
				if defaultAnchor == "ANCHOR_NONE" then
					tooltip:ClearAllPoints()
					tooltip:SetPoint(unpack(defaultPoint, 1, 5))
				end
				defaultPoint = nil
			end
			return
		end

		if anchorType ~= defaultAnchor then return end
		if C.tooltip.cursor_shift then
			local point, relativeTo, relativePoint, x, y = tooltip:GetPoint(1)
			if defaultAnchor == "ANCHOR_NONE" and (
				not canaccessvalue(point) or not point or not canaccessvalue(relativeTo)
				or not canaccessvalue(relativePoint) or not canaccessvalue(x) or not canaccessvalue(y)
			) then return end
			defaultPoint = {point, relativeTo, relativePoint, x, y}
		end

		tooltip:SetAnchorType(cursorAnchor, 16, 12)
	end

	local function UpdateShownTooltip()
		local tooltip = GameTooltip
		if trackedOwner and not tooltip:IsForbidden() and tooltip:IsShown() then
			UpdateCursorAnchor(tooltip)
		end
	end

	hooksecurefunc("GameTooltip_SetDefaultAnchor", function(tooltip, owner)
		if tooltip ~= GameTooltip or tooltip:IsForbidden() or not canaccessvalue(owner) or not owner then return end

		local anchorType = tooltip:GetAnchorType()
		if not canaccessvalue(anchorType) or anchorType == cursorAnchor then return end
		trackedOwner, defaultAnchor, defaultPoint = owner, anchorType, nil

		-- World hover refreshes can reset the default anchor before each render.
		if owner == UIParent or owner == WorldFrame then
			UpdateCursorAnchor(tooltip)
		elseif not pending then
			-- Wait for frame-owned tooltips to finish adding their contents and widgets.
			pending = true
			C_Timer.After(0, function()
				pending = false
				UpdateShownTooltip()
			end)
		end
	end)

	-- Item and action tooltips can set their own anchor and refresh while hovered.
	-- Move them in the same update, once their contents have been populated.
	local function UpdateItemOrSpellAnchor(tooltip)
		if tooltip ~= GameTooltip or tooltip:IsForbidden() then return end

		local owner, anchorType = tooltip:GetOwner(), tooltip:GetAnchorType()
		if not canaccessvalue(owner) or not owner or not canaccessvalue(anchorType) or not anchorType then return end
		if anchorType:find("^ANCHOR_CURSOR") then return end

		-- Keep map pins and their embedded rewards on Blizzard's tooltip path.
		local parent = owner
		while parent and parent ~= UIParent do
			if parent == WorldMapFrame or parent:IsForbidden() then return end
			parent = parent:GetParent()
		end

		trackedOwner, defaultAnchor, defaultPoint = owner, anchorType, nil
		UpdateCursorAnchor(tooltip)
	end

	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, UpdateItemOrSpellAnchor)
	TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Spell, UpdateItemOrSpellAnchor)
	hooksecurefunc(GameTooltip, "SetAction", UpdateItemOrSpellAnchor)

	if C.tooltip.cursor_shift then
		local modifier = CreateFrame("Frame")
		modifier:RegisterEvent("MODIFIER_STATE_CHANGED")
		modifier:SetScript("OnEvent", function(_, _, key)
			if key == "LSHIFT" or key == "RSHIFT" then
				UpdateShownTooltip()
			end
		end)
	end
end

if C.tooltip.shift_modifer then
	GameTooltip:HookScript("OnShow", function(self)
		if not IsShiftKeyDown() and not HoverBind.enabled then
			self:Hide()
		end
	end)
end

if C.tooltip.health_value then
	GameTooltipStatusBar:SetScript("OnValueChanged", function(self)
		self:SetStatusBarColor(0, 1, 0)	-- without will gray

		local unit = T.GetUnit(GameTooltip)
		if unit then
			if not self.text then
				self.text = self:CreateFontString(nil, "OVERLAY", "Tooltip_Med")
				self.text:SetPoint("CENTER", GameTooltipStatusBar, 0, 1.5)
			end

			local okCur, cur = pcall(UnitHealth, unit)
			local okMax, max = pcall(UnitHealthMax, unit)

			if okCur and okMax and canaccessvalue(cur) and canaccessvalue(max) and cur and max then
				self.text:Show()
				local hp = T.ShortValue(cur).." / "..T.ShortValue(max)
				self.text:SetText(hp)

				return
			end

			local ok, perc = pcall(UnitHealthPercent, unit, true, CurveConstants.ScaleTo100)
			if ok and (not canaccessvalue(perc) or perc ~= nil) then
				self.text:SetFormattedText("%d%%", perc)
			else
				self.text:SetText("")
			end
		end
	end)
end

if C.tooltip.mount then
	local MountCache = {}
	local frame = CreateFrame("Frame")
	frame:RegisterEvent("PLAYER_LOGIN")
	frame:SetScript("OnEvent", function()
		for _, mountID in ipairs(C_MountJournal.GetMountIDs()) do
			MountCache[select(2, C_MountJournal.GetMountInfoByID(mountID))] = mountID
		end
	end)

	local function checkBuff(self, aura)
		local id = aura and aura.spellId

		if id and MountCache[id] then
			local text = NOT_COLLECTED
			local r, g, b = 1, 0, 0
			local collected = select(11, C_MountJournal.GetMountInfoByID(MountCache[id]))

			if collected then
				text = COLLECTED
				r, g, b = 0, 1, 0
			end

			self:AddLine(" ")
			self:AddLine(text, r, g, b)

			local sourceText = select(3, C_MountJournal.GetMountInfoExtraByID(MountCache[id]))
			self:AddLine(sourceText, 1, 1, 1)
			-- self:AddLine(" ")
			self:Show()
		end
	end

	T.MountSource = function(self, unit)
		if T.IsSecretAuras() or T.unitIsUnit(unit, "player") then return end
		for i = 1, 40 do
			local auraData = C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")
			if auraData then
				if auraData.spellId and canaccessvalue(auraData.spellId) then
					checkBuff(self, auraData)
				end
			else
				break
			end
		end
	end
end

local function GetUnitToken(tt)
	local mouseover = UnitExists("mouseover") and "mouseover"

	local unit = T.GetUnit(tt)
	if unit then
		return (T.NotSecretValue(unit) and UnitExists(unit) and unit) or mouseover or nil
	end

	-- Check focus if not find mousover unit
	local focusUnit = GetMouseFoci()[1] and GetMouseFoci()[1].GetAttribute and GetMouseFoci()[1]:GetAttribute("unit")
	if focusUnit then
		return (T.NotSecretValue(focusUnit) and UnitExists(focusUnit) and focusUnit) or mouseover or nil
	end
end

local OnTooltipSetUnit = function(self)
	if self ~= GameTooltip or self:IsForbidden() then return end
	local lines = self:NumLines()

	local unit = GetUnitToken(self)
	if not unit then return end

	if not canaccessvalue(unit) then return end -- need?

	local name, realm = UnitName(unit)
	local race, englishRace = UnitRace(unit)
	local level = UnitLevel(unit)
	local levelColor = GetCreatureDifficultyColor(level)
	local classification = UnitClassification(unit)
	local creatureType = UnitCreatureType(unit)
	local _, faction = UnitFactionGroup(unit)
	local _, playerFaction = UnitFactionGroup("player")
	local titleName = UnitPVPName(unit)
	local isPlayer = UnitIsPlayer(unit)

	if level and level == -1 then
		if classification == "worldboss" then
			level = "|cffff0000|r"..ENCOUNTER_JOURNAL_ENCOUNTER
		else
			level = "|cffff0000??|r"
		end
	end

	if classification == "rareelite" then classification = " R+"
	elseif classification == "rare" then classification = " R"
	elseif classification == "elite" then classification = "+"
	else classification = "" end


	if titleName and C.tooltip.title then
		name = titleName
	end

	local r, g, b = GetColor(unit)
	_G["GameTooltipTextLeft1"]:SetFormattedText("|cff%02x%02x%02x%s|r", r * 255, g * 255, b * 255, name or "")

	if realm and T.NotSecretValue(realm) and realm ~= "" and C.tooltip.realm then
		self:AddLine(FRIENDS_LIST_REALM.."|cffffffff"..realm.."|r")
	end

	if isPlayer then
		if T.CheckUnitStatus(UnitIsAFK, unit) then
			self:AppendText((" %s"):format("|cffE7E716"..L_CHAT_AFK.."|r"))
		elseif T.CheckUnitStatus(UnitIsDND, unit) then
			self:AppendText((" %s"):format("|cffFF0000"..L_CHAT_DND.."|r"))
		end

		if T.NotSecretValue(englishRace) and (englishRace == "Pandaren" or englishRace == "Dracthyr" or englishRace == "EarthenDwarf" or englishRace == "Harronir") and faction ~= nil and faction ~= playerFaction then
			local hex = "cffff3333"
			if faction == "Alliance" then
				hex = "cff69ccf0"
			end
			self:AppendText((" [|%s%s|r]"):format(hex, faction:sub(1, 2)))
		end

		local guildName, guildRank = GetGuildInfo(unit)
		if guildName then
			_G["GameTooltipTextLeft2"]:SetFormattedText("%s", guildName)
			if UnitIsInMyGuild(unit) then
				_G["GameTooltipTextLeft2"]:SetTextColor(1, 1, 0)
			else
				_G["GameTooltipTextLeft2"]:SetTextColor(0, 1, 1)
			end
			if C.tooltip.rank then
				self:AddLine(RANK..": |cffffffff"..guildRank.."|r")
			end
		end

		local n = guildName and 3 or 2
		-- thx TipTac for the fix above with color blind enabled
		if GetCVar("colorblindMode") == "1" then
			n = n + 1
			local class = UnitClass(unit)
			_G["GameTooltipTextLeft"..n]:SetFormattedText("|cff%02x%02x%02x%s|r %s %s", levelColor.r * 255, levelColor.g * 255, levelColor.b * 255, level, race or UNKNOWN, class or "")
		else
			_G["GameTooltipTextLeft"..n]:SetFormattedText("|cff%02x%02x%02x%s|r %s", levelColor.r * 255, levelColor.g * 255, levelColor.b * 255, level, race or UNKNOWN)
		end
	else
		for i = 2, lines do
			local line = _G["GameTooltipTextLeft"..i]
			if not line or not line:GetText() or UnitIsBattlePetCompanion(unit) then return end
			local text = line:GetText()
			if T.NotSecretValue(text) then
				if (level and text:find("^"..LEVEL)) or (creatureType and text:find("^"..creatureType)) then
					line:SetFormattedText("|cff%02x%02x%02x%s%s|r %s", levelColor.r * 255, levelColor.g * 255, levelColor.b * 255, level, classification, creatureType or "")
					break
				end
			end
		end
	end

	if C.tooltip.target and UnitExists(unit.."target") then
		local r, g, b = GetColor(unit.."target")
		local text = ""

		if UnitIsEnemy("player", unit.."target") then
			r, g, b = T.oUF_colors.reaction[1]:GetRGB()
		elseif not UnitIsFriend("player", unit.."target") then
			r, g, b = T.oUF_colors.reaction[4]:GetRGB()
		end


		if not C_Secrets.ShouldUnitComparisonBeSecret("player", unit.."target") and T.unitIsUnit("player", unit.."target") then
			text = "|cfffed100"..STATUS_TEXT_TARGET..":|r ".."|cffff0000> "..UNIT_YOU.." <|r"
		else
			text = "|cfffed100"..STATUS_TEXT_TARGET..":|r "..UnitName(unit.."target")
		end

		self:AddLine(text, r, g, b)
	end

	if C.tooltip.raid_icon then
		local raidIndex = GetRaidTargetIndex(unit)
		if raidIndex then
			SetRaidTargetIconTexture(ricon, raidIndex)
			ricon:Show()
		else
			ricon:Hide()
		end
	end

	if C.tooltip.mount and isPlayer then T.MountSource(self, unit) end
end

TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, OnTooltipSetUnit)

----------------------------------------------------------------------------------------
--	Hide tooltips in combat for action bars, pet bar and stance bar
----------------------------------------------------------------------------------------
if C.tooltip.hidebuttons then
	local function CombatHideActionButtonsTooltip(self)
		if not IsShiftKeyDown() then
			self:Hide()
		end
	end

	hooksecurefunc(GameTooltip, "SetAction", CombatHideActionButtonsTooltip)
	hooksecurefunc(GameTooltip, "SetPetAction", CombatHideActionButtonsTooltip)
	hooksecurefunc(GameTooltip, "SetShapeshift", CombatHideActionButtonsTooltip)
end

----------------------------------------------------------------------------------------
--	Fix compare tooltips(by Blizzard)(../FrameXML/GameTooltip.lua)
----------------------------------------------------------------------------------------
hooksecurefunc(TooltipComparisonManager, "AnchorShoppingTooltips", function(self, _, secondaryItemShown)
	local tooltip = self.tooltip
	local shoppingTooltip1 = tooltip.shoppingTooltips[1]
	local shoppingTooltip2 = tooltip.shoppingTooltips[2]
	local point = shoppingTooltip1:GetPoint(2)
	if not canaccessvalue(point) then return end
	if secondaryItemShown then
		if point == "TOP" then
			shoppingTooltip1:ClearAllPoints()
			shoppingTooltip2:ClearAllPoints()
			shoppingTooltip1:SetPoint("TOPLEFT", self.anchorFrame, "TOPRIGHT", 3, -10)
			shoppingTooltip2:SetPoint("TOPLEFT", shoppingTooltip1, "TOPRIGHT", 3, 0)
		elseif point == "RIGHT" then
			shoppingTooltip1:ClearAllPoints()
			shoppingTooltip2:ClearAllPoints()
			shoppingTooltip1:SetPoint("TOPRIGHT", self.anchorFrame, "TOPLEFT", -3, -10)
			shoppingTooltip2:SetPoint("TOPRIGHT", shoppingTooltip1, "TOPLEFT", -3, 0)
		end
	else
		if point == "LEFT" then
			shoppingTooltip1:ClearAllPoints()
			shoppingTooltip1:SetPoint("TOPLEFT", self.anchorFrame, "TOPRIGHT", 3, -10)
		elseif point == "RIGHT" then
			shoppingTooltip1:ClearAllPoints()
			shoppingTooltip1:SetPoint("TOPRIGHT", self.anchorFrame, "TOPLEFT", -3, -10)
		end
	end
end)

----------------------------------------------------------------------------------------
--	Fix GameTooltipMoneyFrame font size
----------------------------------------------------------------------------------------
hooksecurefunc("SetTooltipMoney", function() -- BETA need to use new function GameTooltip_AddMoneyLine
	for i = 1, 2 do
		if _G["GameTooltipMoneyFrame"..i] then
			_G["GameTooltipMoneyFrame"..i.."PrefixText"]:SetFontObject("GameTooltipText")
			_G["GameTooltipMoneyFrame"..i.."SuffixText"]:SetFontObject("GameTooltipText")
			_G["GameTooltipMoneyFrame"..i.."GoldButton"]:SetNormalFontObject("GameTooltipText")
			_G["GameTooltipMoneyFrame"..i.."SilverButton"]:SetNormalFontObject("GameTooltipText")
			_G["GameTooltipMoneyFrame"..i.."CopperButton"]:SetNormalFontObject("GameTooltipText")
		end
	end
	for i = 1, 2 do
		if _G["ShoppingTooltip1MoneyFrame"..i] then
			_G["ShoppingTooltip1MoneyFrame"..i.."PrefixText"]:SetFontObject("GameTooltipText")
			_G["ShoppingTooltip1MoneyFrame"..i.."SuffixText"]:SetFontObject("GameTooltipText")
			_G["ShoppingTooltip1MoneyFrame"..i.."GoldButton"]:SetNormalFontObject("GameTooltipText")
			_G["ShoppingTooltip1MoneyFrame"..i.."SilverButton"]:SetNormalFontObject("GameTooltipText")
			_G["ShoppingTooltip1MoneyFrame"..i.."CopperButton"]:SetNormalFontObject("GameTooltipText")
		end
	end

	-- Custom tooltip from MultiItemRef.lua
	if _G["ItemRefTooltipMoneyFrame1"] then
		_G["ItemRefTooltipMoneyFrame1PrefixText"]:SetFontObject("GameTooltipText")
		_G["ItemRefTooltipMoneyFrame1SuffixText"]:SetFontObject("GameTooltipText")
		_G["ItemRefTooltipMoneyFrame1GoldButton"]:SetNormalFontObject("GameTooltipText")
		_G["ItemRefTooltipMoneyFrame1SilverButton"]:SetNormalFontObject("GameTooltipText")
		_G["ItemRefTooltipMoneyFrame1CopperButton"]:SetNormalFontObject("GameTooltipText")
	end

	for i = 2, 4 do
		if _G["ItemRefTooltip"..i.."MoneyFrame1"] then
			_G["ItemRefTooltip"..i.."MoneyFrame1PrefixText"]:SetFontObject("GameTooltipText")
			_G["ItemRefTooltip"..i.."MoneyFrame1SuffixText"]:SetFontObject("GameTooltipText")
			_G["ItemRefTooltip"..i.."MoneyFrame1GoldButton"]:SetNormalFontObject("GameTooltipText")
			_G["ItemRefTooltip"..i.."MoneyFrame1SilverButton"]:SetNormalFontObject("GameTooltipText")
			_G["ItemRefTooltip"..i.."MoneyFrame1CopperButton"]:SetNormalFontObject("GameTooltipText")
		end
	end
end)

----------------------------------------------------------------------------------------
--	Skin GameTooltip.ItemTooltip and EmbeddedItemTooltip
----------------------------------------------------------------------------------------
GameTooltip.ItemTooltip.Icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
hooksecurefunc(GameTooltip.ItemTooltip.IconBorder, "SetVertexColor", function(self, r, g, b)
	if self:IsForbidden() or not canaccessvalue(r) then return end
	if r ~= BAG_ITEM_QUALITY_COLORS[1].r and g ~= BAG_ITEM_QUALITY_COLORS[1].g then
		self:GetParent().backdrop:SetBackdropBorderColor(r, g, b)
	end
	self:SetTexture("")
end)

hooksecurefunc(GameTooltip.ItemTooltip.IconBorder, "Hide", function(self)
	if self:IsForbidden() then return end
	self:GetParent().backdrop:SetBackdropBorderColor(unpack(C.media.border_color))
end)

GameTooltip.ItemTooltip:CreateBackdrop("Default")
GameTooltip.ItemTooltip.backdrop:SetPoint("TOPLEFT", GameTooltip.ItemTooltip.Icon, "TOPLEFT", -2, 2)
GameTooltip.ItemTooltip.backdrop:SetPoint("BOTTOMRIGHT", GameTooltip.ItemTooltip.Icon, "BOTTOMRIGHT", 2, -2)
GameTooltip.ItemTooltip.Count:ClearAllPoints()
GameTooltip.ItemTooltip.Count:SetPoint("BOTTOMRIGHT", GameTooltip.ItemTooltip.Icon, "BOTTOMRIGHT", 1, 0)

BONUS_OBJECTIVE_REWARD_FORMAT = "|T%1$s:16:16:0:0:64:64:5:59:5:59|t %2$s"
BONUS_OBJECTIVE_REWARD_WITH_COUNT_FORMAT = "|T%1$s:16:16:0:0:64:64:5:59:5:59|t |cffffffff%2$d|r %3$s"

local reward = EmbeddedItemTooltip.ItemTooltip
local icon = reward.Icon
if icon then
	icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
	reward:CreateBackdrop("Default")
	reward.backdrop:SetPoint("TOPLEFT", icon, "TOPLEFT", -2, 2)
	reward.backdrop:SetPoint("BOTTOMRIGHT", icon, "BOTTOMRIGHT", 2, -2)

	hooksecurefunc(reward.IconBorder, "SetVertexColor", function(self, r, g, b)
		if self:IsForbidden() or not canaccessvalue(r) then return end
		if r ~= BAG_ITEM_QUALITY_COLORS[1].r and g ~= BAG_ITEM_QUALITY_COLORS[1].g then
			self:GetParent().backdrop:SetBackdropBorderColor(r, g, b)
		end
		self:SetTexture("")
	end)

	hooksecurefunc(reward.IconBorder, "Hide", function(self)
		if self:IsForbidden() then return end
		self:GetParent().backdrop:SetBackdropBorderColor(unpack(C.media.border_color))
	end)
end

hooksecurefunc("GameTooltip_ShowProgressBar", function(tt)
	if not tt or tt:IsForbidden() or not tt.progressBarPool then return end

	local frame = tt.progressBarPool:GetNextActive()
	if (not frame or not frame.Bar) or frame.Bar.backdrop then return end

	local bar = frame.Bar
	local label = bar.Label
	if bar then
		bar:StripTextures()
		bar:CreateBackdrop("Transparent")
		bar.backdrop:SetBackdropColor(0.1, 0.1, 0.1, 1)
		bar:SetStatusBarTexture(C.media.texture)
		label:ClearAllPoints()
		label:SetPoint("CENTER", bar, 0, 0)
		label:SetDrawLayer("OVERLAY")
		label:SetFont(C.media.pixel_font, C.media.pixel_font_size, C.media.pixel_font_style)
	end
end)

hooksecurefunc("GameTooltip_ShowStatusBar", function(tt)
	if not tt or tt:IsForbidden() or not tt.statusBarPool then return end

	local frame = tt.statusBarPool:GetNextActive()

	if frame and not frame.backdrop then
		frame:StripTextures()
		frame:CreateBackdrop("Transparent")
		frame.backdrop:SetBackdropColor(0.1, 0.1, 0.1, 1)
		frame:SetStatusBarTexture(C.media.texture)
	end
end)