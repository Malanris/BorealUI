local T, C, L, _ = unpack(BorealUI)
if C.bag.enable ~= true then return end

----------------------------------------------------------------------------------------
--	Based on Stuffing(by Hungtar, editor Tukz)
----------------------------------------------------------------------------------------
local BAGS_BACKPACK = {0, 1, 2, 3, 4, 5}
local BAGS_BANK = {6, 7, 8, 9, 10, 11}
local BAGS_BANK_1 = {6, 7, 8}
local BAGS_BANK_2 = {9, 10, 11}
local BAGS_WARBAND = {12, 13, 14, 15, 16}
local BAGS_WARBAND_1 = {12, 13, 14}
local BAGS_WARBAND_2 = {15, 16}
local ST_NORMAL = 1
local ST_FISHBAG = 2
local ST_SPECIAL = 3
local bag_bars = 0
local unusable
local ru = T.client == "ruRU"
local bagFont, bagFontSize, bagFontStyle = C.font.bags_font, C.font.bags_font_size, C.font.bags_font_style
local bagTextFont = T.borealTextFont or C.media.normal_font
if T.blizzardStyle then
	bagFont, bagFontSize, bagFontStyle = GameFontHighlightSmall:GetFont()
	bagTextFont = GameFontHighlight:GetFont()
end
local junkRules = {
	{"poor", ru and "Серые предметы" or "Poor-quality items"},
	{"weapon", C_Item.GetItemClassInfo(Enum.ItemClass.Weapon)},
	{"armor", C_Item.GetItemClassInfo(Enum.ItemClass.Armor)},
}

local COLLECTIONS, WARBAND_GEAR, OLD_GEAR_TOKENS = -1, 249, 250
local VENDOR_REJECTED, OLD_MATERIALS, JUNK, OTHER, EMPTY = 251, 252, 253, 254, 255

local function BagCategoryName(category)
	if category == COLLECTIONS then return ru and "Питомцы и маунты" or "Pets and mounts" end
	if category == WARBAND_GEAR then return ru and "Экипировка отряда" or "Warband gear" end
	if category == OLD_GEAR_TOKENS then return ru and "Токены старой экипировки" or "Legacy gear tokens" end
	if category == OLD_MATERIALS then return ru and "Реагенты прошлых дополнений" or "Previous expansion materials" end
	if category == VENDOR_REJECTED then return ru and "Не нужно торговцу" or "Unsellable junk" end
	if category == JUNK then return ru and "Мусор" or "Junk" end
	if category == OTHER then return L_BOREAL_BAG_OTHER end
	if category == EMPTY then return L_BOREAL_BAG_FREE end
	return C_Item.GetItemClassInfo(category)
end

local defaultJunkExceptions = {
	[49040] = ru and "Дживс" or "Jeeves",
	[40772] = ru and "Гномский армейский нож" or "Gnomish Army Knife",
	[114943] = ru and "Образцовый гномский армейский нож" or "Ultimate Gnomish Army Knife",
	[132523] = ru and "Батарея скверноботика" or "Reaves Battery",
	[144341] = ru and "Перезаряжаемая батарея скверноботика" or "Rechargeable Reaves Battery",
	[109599] = ru and "Нейроглушитель" or "Neural Silencer",
	[198247] = ru and "Нейроглушитель Mk3" or "Neural Silencer Mk3",
	[87216] = ru and "Термическая наковальня" or "Thermal Anvil",
}

local function GetBagPreferences()
	local settings = BorealUISettingsPerChar
	if not settings.BagPreferences then
		settings.BagPreferences = {collapsed = {}, poor = true, level = 300}
	end
	settings.BagPreferences.collapsed = settings.BagPreferences.collapsed or {}
	settings.BagPreferences.vendorRejected = settings.BagPreferences.vendorRejected or {}
	settings.BagPreferences.hidden = settings.BagPreferences.hidden or {}
	settings.BagPreferences.junkExceptions = settings.BagPreferences.junkExceptions or {}
	settings.BagPreferences.junkExceptionNames = settings.BagPreferences.junkExceptionNames or {}
	return settings.BagPreferences
end

local function IsJunkException(preferences, itemID)
	local override = preferences.junkExceptions[itemID]
	if override ~= nil then return override end
	return defaultJunkExceptions[itemID] ~= nil
end

local function ToggleJunkException(owner, preferences, itemID)
	local enabled = not IsJunkException(preferences, itemID)
	if enabled == (defaultJunkExceptions[itemID] ~= nil) then
		preferences.junkExceptions[itemID] = nil
	else
		preferences.junkExceptions[itemID] = enabled
	end
	owner:LayoutBackpackCategories()
	return enabled
end

-- Unfit-1.0 Library
if T.class == "DEATHKNIGHT" then
	unusable = { -- weapon, armor, dual-wield
		{Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Staff, Enum.ItemWeaponSubclass.Unarmed, Enum.ItemWeaponSubclass.Dagger, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Shield}
	}
elseif T.class == "DEMONHUNTER" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Mace1H, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Staff, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield}
	}
elseif T.class == "DRUID" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe1H, Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Sword1H, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield},
		true
	}
elseif T.class == "EVOKER" then
	unusable = {
		{Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield},
		true
	}
elseif T.class == "HUNTER" then
	unusable = {
		{Enum.ItemWeaponSubclass.Mace1H, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield}
	}
elseif T.class == "MAGE" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe1H, Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Mace1H, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Unarmed, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow},
		{Enum.ItemArmorSubclass.Leather, Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield},
		true
	}
elseif T.class == "MONK" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Dagger, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield}
	}
elseif T.class == "PALADIN" then
	unusable = {
		{Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Staff, Enum.ItemWeaponSubclass.Unarmed, Enum.ItemWeaponSubclass.Dagger, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{},
		true
	}
elseif T.class == "PRIEST" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe1H, Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword1H, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Unarmed, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow},
		{Enum.ItemArmorSubclass.Leather, Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield},
		true
	}
elseif T.class == "ROGUE" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Staff, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield}
	}
elseif T.class == "SHAMAN" then
	unusable = {
		{Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword1H, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow, Enum.ItemWeaponSubclass.Wand},
		{Enum.ItemArmorSubclass.Plate}
	}
elseif T.class == "WARLOCK" then
	unusable = {
		{Enum.ItemWeaponSubclass.Axe1H, Enum.ItemWeaponSubclass.Axe2H, Enum.ItemWeaponSubclass.Bows, Enum.ItemWeaponSubclass.Guns, Enum.ItemWeaponSubclass.Mace1H, Enum.ItemWeaponSubclass.Mace2H, Enum.ItemWeaponSubclass.Polearm, Enum.ItemWeaponSubclass.Sword2H, Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Unarmed, Enum.ItemWeaponSubclass.Thrown, Enum.ItemWeaponSubclass.Crossbow},
		{Enum.ItemArmorSubclass.Leather, Enum.ItemArmorSubclass.Mail, Enum.ItemArmorSubclass.Plate, Enum.ItemArmorSubclass.Shield},
		true
	}
elseif T.class == "WARRIOR" then
	unusable = {{Enum.ItemWeaponSubclass.Warglaive, Enum.ItemWeaponSubclass.Wand}, {}}
else
	unusable = {{}, {}}
end

local _unusable = {}

for i, class in ipairs({Enum.ItemClass.Weapon, Enum.ItemClass.Armor}) do
	local list = {}
	for _, subclass in ipairs(unusable[i]) do
		list[subclass] = true
	end

	_unusable[class] = list
end

local function IsClassUnusable(class, subclass, slot)
	if class and subclass and _unusable[class] then
		return slot ~= "" and _unusable[class][subclass] or slot == "INVTYPE_WEAPONOFFHAND" and unusable[3]
	end
end

local function IsItemUnusable(...)
	if ... then
		local slot, _,_, class, subclass = select(9, C_Item.GetItemInfo(...))
		return IsClassUnusable(class, subclass, slot)
	end
end

Stuffing = CreateFrame("Frame", nil, UIParent)
Stuffing:RegisterEvent("ADDON_LOADED")
Stuffing:RegisterEvent("PLAYER_ENTERING_WORLD")
Stuffing:SetScript("OnEvent", function(this, event, ...)
	if T.anotherBags then return end
	Stuffing[event](this, ...)
end)

-- Drop down menu stuff from Postal
local Stuffing_DDMenu = CreateFrame("Frame", "StuffingDropDownMenu")
Stuffing_DDMenu.displayMode = "MENU"
Stuffing_DDMenu.info = {}
Stuffing_DDMenu.HideMenu = function()
	if UIDROPDOWNMENU_OPEN_MENU == Stuffing_DDMenu then
		CloseDropDownMenus()
	end
end

local function Stuffing_OnShow()
	Stuffing:PLAYERBANKSLOTS_CHANGED(29)

	for i = 0, #BAGS_BACKPACK - 1 do
		Stuffing:BAG_UPDATE(i)
	end

	Stuffing:Layout()
	Stuffing:SearchReset()
	PlaySound(SOUNDKIT.IG_BACKPACK_OPEN)
end

local nativeBankActive
local nativeBankScale, nativeBankAlpha

local function StuffingBank_OnHide() -- close bank frame
	if nativeBankActive then return end
	if Stuffing.warbandFrame and Stuffing.warbandFrame:IsShown() then return end	-- fallback when switch layout
	C_Bank.CloseBankFrame()
	if Stuffing.frame:IsShown() then
		Stuffing.frame:Hide()
	end
	PlaySound(SOUNDKIT.IG_BACKPACK_CLOSE)
end

local function StuffingWarband_OnHide() -- close account warband frame
	if nativeBankActive then return end
	if Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then return end	-- fallback when switch layout
	C_Bank.CloseBankFrame()
	if Stuffing.frame:IsShown() then
		Stuffing.frame:Hide()
	end
	PlaySound(SOUNDKIT.IG_BACKPACK_CLOSE)
end

local function Stuffing_OnHide() -- close main bags
	if Stuffing.warbandFrame and Stuffing.warbandFrame:IsShown() then
		C_Bank.CloseBankFrame()
		Stuffing.warbandFrame:Hide()
	end
	if Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then
		Stuffing.bankFrame:Hide()
	end
	PlaySound(SOUNDKIT.IG_BACKPACK_CLOSE)
end

local function Stuffing_Open() -- open main bags
	if not Stuffing.frame:IsShown() then
		Stuffing.frame:Show()
	end
end

local function Stuffing_Close() -- call Stuffing_OnHide()
	C_Timer.After(0.01, function() -- fix showing GameMenu when pressing ESC
		if Stuffing.frame:IsShown() then
			Stuffing.frame:Hide()
		end
	end)
end

local function Stuffing_Toggle() -- toggle main bags
	if Stuffing.frame:IsShown() then
		Stuffing.frame:Hide()
	else
		Stuffing.frame:Show()
	end
end

-- Bag slot stuff
local trashButton = {}
local trashBag = {}

local ItemDB = {}
local function _getRealItemLevel(link, bag, slot)
	if ItemDB[link] then return ItemDB[link] end

	local realItemLevel = C_Item.GetCurrentItemLevel(ItemLocation:CreateFromBagAndSlot(bag, slot))
	if canaccessvalue(realItemLevel) and realItemLevel and realItemLevel > 0 then
		ItemDB[link] = realItemLevel
		return realItemLevel
	end
end

local itemSpellID = {
	-- Deposit Anima: Infuse (value) stored Anima into your covenant's Reservoir.
	[347555] = 3,
	[345706] = 5,
	[336327] = 35,
	[336456] = 250,

	-- Deliver Relic: Submit your findings to Archivist Roh-Suir to generate (value) Cataloged Research.
	[356931] = 6,
	[356933] = 1,
	[356934] = 8,
	[356935] = 16,
	[356936] = 48,
	[356937] = 26,
	[356938] = 100,
	[356939] = 150,
	[356940] = 300
}

function Stuffing:SlotUpdate(b)
	local info = C_Container.GetContainerItemInfo(b.bag, b.slot)
	local count, locked, quality, clink
	if info then
		count, locked, quality, clink = info.stackCount, info.isLocked, info.quality, info.hyperlink
	end
	local texture = info and info.iconFileID or 0
	local questData = C_Container.GetContainerItemQuestInfo(b.bag, b.slot)
	local isQuestItem, questId, isActiveQuest = questData.isQuestItem, questData.questID, questData.isActive
	local itemIsUpgrade

	-- Set all slot color to default BorealUI on update
	if not b.frame.lock then
		b.frame:SetBackdropBorderColor(unpack(C.media.border_color))
	end

	self:UpdateCooldowns(b)

	if C.bag.ilvl == true then
		b.frame.text:SetText("")
	end

	b.frame.Azerite:Hide()
	b.frame.Conduit:Hide()
	b.frame.Conduit2:Hide()
	b.frame.Cosmetic:Hide()
	b.frame.profQuality:Hide()

	b.frame:UpdateItemContextMatching() -- Update Scrap items

	if b.frame.UpgradeIcon then
		b.frame.UpgradeIcon:SetPoint("TOPLEFT", C.bag.button_size/2.7, -C.bag.button_size/2.7)
		b.frame.UpgradeIcon:SetSize(C.bag.button_size/1.7, C.bag.button_size/1.7)
		-- Use Pawn's (third-party addon) function if present; else fallback to Blizzard's.
		-- 10.0.2 Build 46658 No longer have IsContainerItemAnUpgrade
		itemIsUpgrade = PawnIsContainerItemAnUpgrade and PawnIsContainerItemAnUpgrade(b.frame:GetParent():GetID(), b.frame:GetID())
		b.frame.UpgradeIcon:SetShown(itemIsUpgrade or false)
	end

	if C_AddOns.IsAddOnLoaded("CanIMogIt") then
		CIMI_AddToFrame(b.frame, ContainerFrame_CIMIUpdateIcon)
		ContainerFrame_CIMIUpdateIcon(b.frame.CanIMogItOverlay)
	end

	if clink then
		b.name, _, _, b.itemlevel, b.level, _, _, _, _, _, _, b.itemClassID, b.itemSubClassID = C_Item.GetItemInfo(clink)
		_, b.spellID = C_Item.GetItemSpell(clink) -- for anima

		if C.bag.ilvl then
			if info.itemID == 82800 then -- pet
				local _, petLevel, petName = strmatch(clink, "|H%w+:(%d+):(%d+):.-|h%[(.-)%]|h")
				b.name = petName
				b.itemlevel = petLevel
				b.frame.text:SetText(b.itemlevel)
			elseif info.itemID == 180653 or info.itemID == 187786 or info.itemID == 151086 then -- keystone
				b.itemlevel = strmatch(clink, "%d+:%d+:(%d+)")
				b.itemlevel = tonumber(b.itemlevel) or 0
				b.frame.text:SetText(b.itemlevel)
			else
				local _, _, _, equipLoc, _, classID, subclassID = C_Item.GetItemInfoInstant(clink)
				local gear = canaccessvalue(classID) and (classID == Enum.ItemClass.Weapon or classID == Enum.ItemClass.Armor)
				local artifactRelic = canaccessvalue(classID) and canaccessvalue(subclassID) and classID == Enum.ItemClass.Gem and subclassID == 11
				if (gear and canaccessvalue(equipLoc) and equipLoc and equipLoc ~= "" and equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE") or artifactRelic then
					local level = _getRealItemLevel(clink, b.bag, b.slot)
					if not level or level == 0 then level = C_Item.GetDetailedItemLevelInfo(clink) end
					if not canaccessvalue(level) or not level or level == 0 then level = b.itemlevel end
					if canaccessvalue(level) and level and level > 0 then
						b.itemlevel = level
						b.frame.text:SetText(level)
					elseif canaccessvalue(info.itemID) and info.itemID then
						self.itemLevelPending = self.itemLevelPending or {}
						if not self.itemLevelPending[info.itemID] then
							self.itemLevelPending[info.itemID] = true
							C_Item.RequestLoadItemDataByID(info.itemID)
						end
					end
				end
			end
		end

		if not b.name then	-- Keystone doesn't have name
			b.name = clink:match("%[(.-)%]") or ""
		end

		if C_AzeriteEmpoweredItem.IsAzeriteEmpoweredItemByID(clink) then
			b.frame.Azerite:SetAtlas("AzeriteIconFrame")
			b.frame.Azerite:Show()
		elseif C_Item.IsCosmeticItem(clink) then
			b.frame.Cosmetic:Show()
		elseif C_Soulbinds.IsItemConduitByItemInfo(clink) then
			b.frame.Conduit:SetAtlas("ConduitIconFrame")
			b.frame.Conduit:Show()
			local color = BAG_ITEM_QUALITY_COLORS[quality]
			if color then
				b.frame.Conduit:SetVertexColor(color.r, color.g, color.b)
			end
			b.frame.Conduit2:SetAtlas("ConduitIconFrame-Corners")
			b.frame.Conduit2:Show()
		end

		local profQual = C_TradeSkillUI.GetItemReagentQualityInfo(clink) or C_TradeSkillUI.GetItemCraftedQualityInfo(clink)
		if profQual and profQual.iconInventory then
			b.frame.profQuality:SetAtlas(profQual.iconInventory, TextureKitConstants.UseAtlasSize)
			b.frame.profQuality:Show()
		end

		if (IsItemUnusable(clink) or b.level and b.level > T.level) and not locked then
			_G[b.frame:GetName().."IconTexture"]:SetVertexColor(1, 0.1, 0.1)
		else
			_G[b.frame:GetName().."IconTexture"]:SetVertexColor(1, 1, 1)
		end

		-- Color slot according to item quality
		if not b.frame.lock and quality and quality > 1 and not (isQuestItem or questId) then
			local R, G, B = C_Item.GetItemQualityColor(quality)
			if b.frame then
				b.frame:SetBackdropBorderColor(R, G, B)
			end
		elseif questId and not isActiveQuest then
			b.frame:SetBackdropBorderColor(1, 0.3, 0.3)
		elseif questId or isQuestItem then
			b.frame:SetBackdropBorderColor(1, 1, 0)
		end
	else
		b.name, b.level = nil, nil
	end

	SetItemButtonTexture(b.frame, texture)
	SetItemButtonCount(b.frame, count)
	SetItemButtonDesaturated(b.frame, locked)

	local mult = itemSpellID[b.spellID]
	if mult and count and b.count then
		b.count:SetText(mult * count) -- replace item count with anima count
		b.count:SetTextColor(1, 1, 0)
	end

	if C.bag.new_items then
		local IsNewItem = C_NewItems.IsNewItem(b.bag, b.slot)
		if IsNewItem then
			if not b.frame.Animation then
				b.frame.Animation = b.frame:CreateAnimationGroup()
				b.frame.Animation:SetLooping("BOUNCE")

				b.frame.Animation.FadeOut = b.frame.Animation:CreateAnimation("Alpha")
				b.frame.Animation.FadeOut:SetFromAlpha(1)
				b.frame.Animation.FadeOut:SetToAlpha(0.6)
				b.frame.Animation.FadeOut:SetDuration(0.4)
				b.frame.Animation.FadeOut:SetSmoothing("IN_OUT")
				b.frame:HookScript("OnEnter", function()
					local IsNewItem = C_NewItems.IsNewItem(b.bag, b.slot)

					if not IsNewItem and b.frame.Animation:IsPlaying() then
						b.frame.Animation:Stop()
					end
				end)
			end

			if not b.frame.Animation:IsPlaying() then
				b.frame.Animation:Play()
			end
		end
	end

	b.frame:SetShown(not b.categoryHidden)
end

function Stuffing:BagSlotUpdate(bag)
	if not self.buttons then
		return
	end

	for _, v in ipairs(self.buttons) do
		if v.bag == bag then
			self:SlotUpdate(v)
		end
	end
end

function Stuffing:UpdateCooldowns(b)
	if b.cooldown and StuffingFrameBags and StuffingFrameBags:IsShown() then
		local start, duration, enable = C_Container.GetContainerItemCooldown(b.bag, b.slot)
		if canaccessvalue(start) and canaccessvalue(duration) and canaccessvalue(enable) then
			CooldownFrame_Set(b.cooldown, start, duration, enable)
		end
	end
end

local function AddBankTabSettingsToTooltip(tooltip, depositFlags)
	if not tooltip or not depositFlags then return end

	if FlagsUtil.IsSet(depositFlags, Enum.BagSlotFlags.ExpansionCurrent) then
		GameTooltip_AddNormalLine(tooltip, BANK_TAB_EXPANSION_ASSIGNMENT:format(BANK_TAB_EXPANSION_FILTER_CURRENT))
	elseif FlagsUtil.IsSet(depositFlags, Enum.BagSlotFlags.ExpansionLegacy) then
		GameTooltip_AddNormalLine(tooltip, BANK_TAB_EXPANSION_ASSIGNMENT:format(BANK_TAB_EXPANSION_FILTER_LEGACY))
	end

	local filterList = ContainerFrameUtil_ConvertFilterFlagsToList(depositFlags)
	if filterList then
		GameTooltip_AddNormalLine(tooltip, BANK_TAB_DEPOSIT_ASSIGNMENTS:format(filterList), true)
	end
end

local emptyBagSlotTexture = "Interface\\PaperDoll\\UI-PaperDoll-Slot-Bag"

local function PutCursorItemInBagSlot(button)
	if CursorHasItem() then
		PutItemInBag(button:GetID())
	end
end

function Stuffing:BagFrameSlotNew(p, slot)
	for _, v in ipairs(self.bagframe_buttons) do
		if v.slot == slot then
			return v, false
		end
	end

	local ret = {}

	-- Bank and Account
	if slot > 5 then
		ret.slot = slot
		local name = slot >= 12 and "StuffingABag" or "StuffingBBag"
		slot = slot >= 12 and slot - 11 or slot - 5
		ret.frame = CreateFrame("ItemButton", name..slot.."Slot", p, "")
		Mixin(ret.frame, BackdropTemplateMixin)

		ret.frame:SetID(ret.slot)
		ret.frame.bagID = slot

		_G[ret.frame:GetName().."IconTexture"]:SetTexture(136511)

		local tooltip_show = function(self)
			if not BankFrame.BankPanel.purchasedBankTabData then return end
			local data = BankFrame.BankPanel.purchasedBankTabData[self.bagID]
			if not data then return end

			GameTooltip:SetOwner(self, "ANCHOR_LEFT", 19, 7)
			GameTooltip:ClearLines()
			GameTooltip_SetTitle(GameTooltip, data.name, NORMAL_FONT_COLOR)
			AddBankTabSettingsToTooltip(GameTooltip, data.depositFlags)
			GameTooltip_AddInstructionLine(GameTooltip, BANK_TAB_TOOLTIP_CLICK_INSTRUCTION)
			GameTooltip:Show()
		end

		ret.frame:HookScript("OnEnter", tooltip_show)
		ret.frame:HookScript("OnLeave", function() GameTooltip:Hide() end)

		table.insert(self.bagframe_buttons, ret)
	else
		ret.frame = CreateFrame("ItemButton", "StuffingFBag"..(slot + 1).."Slot", p, "")
		Mixin(ret.frame, BackdropTemplateMixin)

		ret.frame.ID = C_Container.ContainerIDToInventoryID(slot + 1)
		local bag_tex = GetInventoryItemTexture("player", ret.frame.ID)
		_G[ret.frame:GetName().."IconTexture"]:SetTexture(bag_tex or emptyBagSlotTexture)
		ret.frame:SetID(ret.frame.ID)

		ret.frame:EnableMouse(true)
		ret.frame:RegisterForClicks("LeftButtonUp")
		ret.frame:RegisterForDrag("LeftButton")
		ret.frame:SetScript("OnDragStart", function(self)
			if not GetCursorInfo() then
				PickupBagFromSlot(self:GetID())
			end
		end)
		ret.frame:SetScript("OnClick", PutCursorItemInBagSlot)
		ret.frame:SetScript("OnReceiveDrag", PutCursorItemInBagSlot)

		local tooltip_show = function(self)
			GameTooltip:SetOwner(self, "ANCHOR_LEFT", 19, 7)
			GameTooltip:ClearLines()
			if GetInventoryItemLink("player", ret.frame.ID) then
				GameTooltip:SetInventoryItem("player", self:GetID())
			else
				local text = ret.slot == 4 and EQUIP_CONTAINER_REAGENT or EQUIP_CONTAINER
				GameTooltip:AddLine(text)
				GameTooltip:Show()
			end
		end

		ret.frame:HookScript("OnEnter", tooltip_show)
		ret.frame:HookScript("OnLeave", function() GameTooltip:Hide() end)

		local quality = GetInventoryItemQuality("player", ret.frame.ID)
		if quality then
			ret.frame.quality = quality
		-- else
			-- C_Timer.After(1, function() -- NOTE: Test it if quality not returned after first open
				-- ret.frame.quality = GetInventoryItemQuality("player", ret.frame.ID)
			-- end)
		end

		ret.slot = slot
		table.insert(self.bagframe_buttons, ret)
	end

	ret.frame:StyleButton()
	ret.frame:SetTemplate("Default")
	ret.frame:SetNormalTexture((0))

	ret.icon = _G[ret.frame:GetName().."IconTexture"]
	ret.icon:CropIcon()

	-- C_Timer.After(2, function() -- NOTE: Test it if quality not returned after first open
	if ret.frame.quality and ret.frame.quality > 1 then
		local r, g, b = C_Item.GetItemQualityColor(ret.frame.quality)
		ret.frame:SetBackdropBorderColor(r, g, b)
	end
	-- end)

	return ret
end

function Stuffing:SlotNew(bag, slot)
	for _, v in ipairs(self.buttons) do
		if v.bag == bag and v.slot == slot then
			v.lock = false
			return v, false
		end
	end

	local tpl = "ContainerFrameItemButtonTemplate"

	if bag == -1 then
		tpl = "BankItemButtonGenericTemplate"
	end

	local ret = {}

	if #trashButton > 0 then
		local f = -1
		for i, v in ipairs(trashButton) do
			local b, s = v:GetName():match("(%d+)_(%d+)")

			b = tonumber(b)
			s = tonumber(s)

			if b == bag and s == slot then
				f = i
				break
			else
				v:Hide()
			end
		end

		if f ~= -1 then
			ret.frame = trashButton[f]
			table.remove(trashButton, f)
			ret.frame:Show()
		end
	end

	if not ret.frame then
		ret.frame = CreateFrame("ItemButton", "StuffingBag"..bag.."_"..slot, self.bags[bag], tpl)
		ret.frame:StyleButton()
		ret.frame:SetTemplate("Default")
		ret.frame:SetNormalTexture(0)
		ret.frame:SetFrameStrata("HIGH")
		ret.frame:SetFrameLevel(20)
		if C.bag.categories and bag >= 0 and bag <= Enum.BagIndex.ReagentBag then
			-- Preserve Blizzard's item-use handler and observe only Ctrl+left-click.
			ret.frame:HookScript("OnClick", function(button, mouseButton)
				if mouseButton == "LeftButton" and IsControlKeyDown() and not IsShiftKeyDown() and not IsAltKeyDown()
					and not InCombatLockdown() and not CursorHasItem() then
					local itemID = C_Container.GetContainerItemID(button:GetParent():GetID(), button:GetID())
					if canaccessvalue(itemID) and itemID then
						local preferences = GetBagPreferences()
						local name = C_Item.GetItemNameByID(itemID)
						if not canaccessvalue(name) or not name then
							local link = C_Container.GetContainerItemLink(button:GetParent():GetID(), button:GetID())
							name = canaccessvalue(link) and link and link:match("|h%[(.-)%]|h")
						end
						local enabled = ToggleJunkException(self, preferences, itemID)
						if enabled and name and not defaultJunkExceptions[itemID] then
							preferences.junkExceptionNames[itemID] = name
						elseif not enabled then
							preferences.junkExceptionNames[itemID] = nil
						end
						name = name or defaultJunkExceptions[itemID] or (ru and "Предмет" or "Item")
						local message = enabled and (ru and "Исключён из мусора: %s" or "Excluded from junk: %s")
							or (ru and "Исключение снято: %s" or "Junk exception removed: %s")
						print(message:format(name))
					end
				end
			end)
		end

		ret.icon = _G[ret.frame:GetName().."IconTexture"]
		ret.icon:CropIcon()

		ret.count = _G[ret.frame:GetName().."Count"]
		ret.count:SetFont(bagFont, bagFontSize, bagFontStyle)
		ret.count:SetShadowOffset(C.font.bags_font_shadow and 1 or 0, C.font.bags_font_shadow and -1 or 0)
		ret.count:SetPoint("BOTTOMRIGHT", 1, 1)

		if C.bag.ilvl == true then
			ret.frame.text = ret.frame:CreateFontString(nil, "ARTWORK")
			ret.frame.text:SetFont(bagFont, bagFontSize, bagFontStyle)
			ret.frame.text:SetPoint("TOPLEFT", 1, -1)
			ret.frame.text:SetTextColor(1, 1, 0)
		end

		ret.frame.Azerite = ret.frame:CreateTexture(nil, "ARTWORK")
		ret.frame.Azerite:SetAtlas("AzeriteIconFrame")
		ret.frame.Azerite:SetPoint("TOPLEFT", ret.frame, 1, -1)
		ret.frame.Azerite:SetPoint("BOTTOMRIGHT", ret.frame, -1, 1)
		ret.frame.Azerite:Hide()

		ret.frame.Conduit = ret.frame:CreateTexture(nil, "ARTWORK")
		ret.frame.Conduit:SetAtlas("ConduitIconFrame")
		ret.frame.Conduit:SetPoint("TOPLEFT", ret.frame, 2, -2)
		ret.frame.Conduit:SetPoint("BOTTOMRIGHT", ret.frame, -2, 2)
		ret.frame.Conduit:Hide()

		ret.frame.Conduit2 = ret.frame:CreateTexture(nil, "ARTWORK")
		ret.frame.Conduit2:SetAtlas("ConduitIconFrame-Corners")
		ret.frame.Conduit2:SetPoint("TOPLEFT", ret.frame, 2, -2)
		ret.frame.Conduit2:SetPoint("BOTTOMRIGHT", ret.frame, -2, 2)
		ret.frame.Conduit2:Hide()

		ret.frame.Cosmetic = ret.frame:CreateTexture(nil, "ARTWORK")
		ret.frame.Cosmetic:SetAtlas("CosmeticIconFrame")
		ret.frame.Cosmetic:SetPoint("TOPLEFT", ret.frame, 2, -2)
		ret.frame.Cosmetic:SetPoint("BOTTOMRIGHT", ret.frame, -2, 2)
		ret.frame.Cosmetic:Hide()

		ret.frame.profQuality = ret.frame:CreateTexture(nil, "ARTWORK")
		ret.frame.profQuality:SetPoint("TOPLEFT", ret.frame, 0, 0)
		ret.frame.profQuality:Hide()

		local Battlepay = _G[ret.frame:GetName()].BattlepayItemTexture
		if Battlepay then
			Battlepay:SetAlpha(0)
		end
	end

	ret.bag = bag
	ret.slot = slot
	ret.frame:SetID(slot)

	ret.cooldown = _G[ret.frame:GetName().."Cooldown"]
	ret.cooldown:Show()

	self:SlotUpdate(ret)

	return ret, true
end

-- From OneBag
local BAGTYPE_PROFESSION = 0x0008 + 0x0010 + 0x0020 + 0x0040 + 0x0080 + 0x0200 + 0x0400 + 0x10000
local BAGTYPE_FISHING = 32768

function Stuffing:BagType(bag)
	local bagType = select(2, C_Container.GetContainerNumFreeSlots(bag))

	if bagType and bit.band(bagType, BAGTYPE_FISHING) > 0 then
		return ST_FISHBAG
	elseif bagType and bit.band(bagType, BAGTYPE_PROFESSION) > 0 then
		return ST_SPECIAL
	end

	return ST_NORMAL
end

function Stuffing:BagNew(bag, f)
	for _, v in pairs(self.bags) do
		if v:GetID() == bag then
			v.bagType = self:BagType(bag)
			return v
		end
	end

	local ret

	if #trashBag > 0 then
		local f = -1
		for i, v in pairs(trashBag) do
			if v:GetID() == bag then
				f = i
				break
			end
		end

		if f ~= -1 then
			ret = trashBag[f]
			table.remove(trashBag, f)
			ret:Show()
			ret.bagType = self:BagType(bag)
			return ret
		end
	end

	ret = CreateFrame("Frame", "StuffingBag"..bag, f)
	ret.bagType = self:BagType(bag)

	ret:SetID(bag)
	return ret
end

local bind = {
	[0] = "",
	[1] = "bop bound"..ITEM_BIND_ON_PICKUP,
	[2] = "boe"..ITEM_BIND_ON_EQUIP,
	[3] = ITEM_BIND_ON_USE,
	[4] = ITEM_BIND_QUEST,
	[8] = ITEM_BIND_TO_ACCOUNT,
	[9] = ITEM_BIND_TO_ACCOUNT_UNTIL_EQUIP
}

local bindAccount = {
	[ITEM_ACCOUNTBOUND] = true,
	[ITEM_BIND_TO_ACCOUNT] = true,
	[ITEM_BNETACCOUNTBOUND] = true,
}

local function BagNameMatches(name, query, queryLength)
	if not canaccessvalue(name) or not name or name == "" then return false end
	if name:find(query, 1, true) then return true end

	-- Compare only at UTF-8 character boundaries so the client can fold Cyrillic and other scripts.
	local starts = {}
	for offset in name:gmatch("()[^\128-\191]") do
		starts[#starts + 1] = offset
	end
	starts[#starts + 1] = #name + 1
	for index = 1, #starts - queryLength do
		local candidate = name:sub(starts[index], starts[index + queryLength] - 1)
		if strcmputf8i(candidate, query) == 0 then return true end
	end
	return false
end

function Stuffing:SearchUpdate(str)
	if C.bag.categories then
		str = str:match("^%s*(.-)%s*$")
		self.categoryQuery = str ~= "" and str or nil
		self:LayoutBackpackCategories()
		return
	end
	str = string.lower(str)

	for _, b in ipairs(self.buttons) do
		if b.frame and not b.name then
			if str == "" then
				b.frame.searchOverlay:Hide()
			else
				b.frame.searchOverlay:Show()
			end
		end
		if b.name then
			local ilink = C_Container.GetContainerItemLink(b.bag, b.slot)
			if ilink then
				local _, setName = C_Container.GetContainerItemEquipmentSetInfo(b.bag, b.slot)
				setName = setName or ""
				local _, _, _, _, minLevel, class, subclass, _, equipSlot, _, _, _, _, bindType = C_Item.GetItemInfo(ilink)
				class = class or ""
				subclass = subclass or ""
				equipSlot = _G[equipSlot] or ""
				bindType = bind[bindType] or ""
				minLevel = minLevel or 1
				local isBoA = false
				if str and (str == "boa" or str == "bow") then
					local data = C_TooltipInfo.GetBagItem(b.bag, b.slot)
					if data then
						for j = 2, 5 do
							local lineData = data.lines[j]
							if not lineData then break end
							local title = lineData.leftText
							if title and bindAccount[title] then
								isBoA = true
								break
							end
						end
					end
				end

				if not isBoA and not string.find(string.lower(b.name), str) and not string.find(string.lower(setName), str) and not string.find(string.lower(class), str) and not string.find(string.lower(subclass), str) and not string.find(string.lower(equipSlot), str) and not string.find(string.lower(bindType), str) then
					if IsItemUnusable(b.name) or minLevel > T.level then
						_G[b.frame:GetName().."IconTexture"]:SetVertexColor(0.5, 0.5, 0.5)
					end
					SetItemButtonDesaturated(b.frame, true)
					b.frame.searchOverlay:Show()
				else
					if IsItemUnusable(b.name) or minLevel > T.level then
						_G[b.frame:GetName().."IconTexture"]:SetVertexColor(1, 0.1, 0.1)
					end
					SetItemButtonDesaturated(b.frame, false)
					b.frame.searchOverlay:Hide()
				end
			end
		end
	end
end

function Stuffing:SearchReset()
	for _, b in ipairs(self.buttons) do
		if IsItemUnusable(b.name) or (b.level and b.level > T.level) then
			_G[b.frame:GetName().."IconTexture"]:SetVertexColor(1, 0.1, 0.1)
		end
		b.frame.searchOverlay:Hide()
		SetItemButtonDesaturated(b.frame, false)
	end

	self.frame.editbox:SetText("")
	self.frame.editbox:ClearFocus()
	self.frame.detail:Show()
	if C.bag.categories then
		if self.categoryQuery or self.categoryFilter then
			self.categoryQuery = nil
			self.categoryFilter = nil
			self.frame.BorealCategoryPicker:SetText(ru and "Категории" or "Categories")
			self:LayoutBackpackCategories()
		end
	else
		self.frame.editbox:Hide()
	end
end

function Stuffing:ToggleSlots(frame, first)
	local slotShow, slotHide, tabSelected, tabEmpty
	if frame == "bank" then
		slotShow = first and BAGS_BANK_1 or BAGS_BANK_2
		slotHide = first and BAGS_BANK_2 or BAGS_BANK_1
		tabSelected = first and StuffingFrameBankTab1 or StuffingFrameBankTab2
		tabEmpty = first and StuffingFrameBankTab2 or StuffingFrameBankTab1
		self.frame.bank_first = first
	else
		slotShow = first and BAGS_WARBAND_1 or BAGS_WARBAND_2
		slotHide = first and BAGS_WARBAND_2 or BAGS_WARBAND_1
		tabSelected = first and StuffingFrameWarbandTab1 or StuffingFrameWarbandTab2
		tabEmpty = first and StuffingFrameWarbandTab2 or StuffingFrameWarbandTab1
		self.frame.warband_first = first
	end

	for _, x in ipairs(slotHide) do
		for _, v in ipairs(self.buttons) do
			if v.bag == x then
				v.frame:Hide()
			end
		end
	end

	for _, x in ipairs(slotShow) do
		for _, v in ipairs(self.buttons) do
			if v.bag == x then
				v.frame:Show()
			end
		end
	end

	tabSelected.overlay:SetVertexColor(0.4, 0.4, 0.4, 1)
	tabEmpty.overlay:SetVertexColor(0.1, 0.1, 0.1, 1)
end

local function DragFunction(self, mode)
	for index = 1, select("#", self:GetChildren()) do
		local frame = select(index, self:GetChildren())
		if frame:GetName() and frame:GetName():match("StuffingBag") then
			if mode then
				frame:Hide()
			else
				frame:Show()
			end
		end
	end
end

StaticPopupDialogs.BOREALUI_BAG_JUNK_LEVEL = {
	text = ru and "Считать выбранную экипировку мусором ниже этого уровня предмета:" or "Treat selected gear below this item level as junk:",
	button1 = ACCEPT,
	button2 = CANCEL,
	hasEditBox = true,
	editBoxWidth = 100,
	timeout = 0,
	hideOnEscape = true,
	preferredIndex = 3,
	OnShow = function(dialog)
		local edit = dialog.EditBox
		edit:SetNumeric(true)
		edit:SetMaxLetters(4)
		edit:SetText(tostring(GetBagPreferences().level))
		edit:SetFocus()
		edit:HighlightText()
	end,
	OnAccept = function(dialog)
		local level = tonumber(dialog.EditBox:GetText())
		if level then
			GetBagPreferences().level = level
			Stuffing:LayoutBackpackCategories()
		end
	end,
}

function T.OpenBagVisibilityMenu(owner)
	local preferences = GetBagPreferences()
	local categoryIDs = {COLLECTIONS, WARBAND_GEAR, OLD_GEAR_TOKENS, OLD_MATERIALS, VENDOR_REJECTED, JUNK, OTHER, EMPTY}
	local seen = {}
	for _, category in pairs(Enum.ItemClass) do
		if category >= 0 and category < OLD_MATERIALS and not seen[category] then
			tinsert(categoryIDs, category)
			seen[category] = true
		end
	end
	table.sort(categoryIDs)
	MenuUtil.CreateContextMenu(owner, function(_, menu)
		menu:CreateTitle(ru and "Отображаемые категории" or "Visible categories")
		menu:SetScrollMode(430)
		for _, id in ipairs(categoryIDs) do
			local category = id
			local name = BagCategoryName(category)
			if name and name ~= "" then
				menu:CreateCheckbox(name, function()
					if category == EMPTY then return preferences.showEmpty == true end
					return not preferences.hidden[category]
				end, function()
					if category == EMPTY then
						preferences.showEmpty = not preferences.showEmpty
					else
						preferences.hidden[category] = not preferences.hidden[category] or nil
					end
					Stuffing:LayoutBackpackCategories()
				end)
			end
		end
	end)
end

function Stuffing:OpenBagJunkMenu(owner)
	if InCombatLockdown() then return end
	local preferences = GetBagPreferences()
	MenuUtil.CreateContextMenu(owner, function(_, menu)
		menu:CreateTitle(ru and "Правила мусора" or "Junk rules")
		local exceptions = menu:CreateButton(ru and "Исключения" or "Exceptions")
		exceptions:SetScrollMode(330)
		exceptions:CreateTitle(ru and "Ctrl+левый клик по предмету меняет исключение" or "Ctrl+left-click an item to toggle its exception")
		local itemIDs, seen = {}, {}
		for itemID in pairs(defaultJunkExceptions) do
			seen[itemID] = true
			tinsert(itemIDs, itemID)
		end
		for itemID, enabled in pairs(preferences.junkExceptions) do
			if enabled and not seen[itemID] then tinsert(itemIDs, itemID) end
		end
		table.sort(itemIDs)
		for _, id in ipairs(itemIDs) do
			local itemID = id
			local name = C_Item.GetItemNameByID(itemID)
			if not canaccessvalue(name) or not name then
				C_Item.RequestLoadItemDataByID(itemID)
				name = preferences.junkExceptionNames[itemID] or defaultJunkExceptions[itemID]
					or (ru and "Предмет загружается…" or "Loading item…")
			end
			exceptions:CreateCheckbox(name, function() return IsJunkException(preferences, itemID) end, function()
				ToggleJunkException(self, preferences, itemID)
			end)
		end
		menu:CreateCheckbox(ru and "Расходники прошлых дополнений" or "Previous expansion consumables", function()
			return preferences.oldConsumables == true
		end, function()
			preferences.oldConsumables = not preferences.oldConsumables
			self:LayoutBackpackCategories()
		end)
		for _, rule in ipairs({
			{"otherClassTokens", ru and "Старые токены для других классов" or "Legacy tokens for other classes"},
			{"allLegacyTokens", ru and "Все токены старой экипировки" or "All legacy gear tokens"},
		}) do
			local key = rule[1]
			menu:CreateCheckbox(rule[2], function() return preferences[key] == true end, function()
				preferences[key] = not preferences[key]
				self:LayoutBackpackCategories()
			end)
		end
		for _, rule in ipairs(junkRules) do
			local key = rule[1]
			local label = rule[2]
			if key ~= "poor" then
				label = label .. (ru and " ниже порога" or " below threshold")
			end
			menu:CreateCheckbox(label, function() return preferences[key] end, function()
				preferences[key] = not preferences[key]
				self:LayoutBackpackCategories()
			end)
		end
		menu:CreateButton((ru and "Порог уровня предмета: %d" or "Item level threshold: %d"):format(preferences.level), function()
			StaticPopup_Show("BOREALUI_BAG_JUNK_LEVEL")
		end)
	end)
end

function Stuffing:CreateBagFrame(w)
	local n = "StuffingFrame"..w
	local f = CreateFrame("Frame", n, UIParent)
	if w ~= "Warband" then
		f:EnableMouse(true)
		f:SetMovable(true)
		f:SetFrameStrata("HIGH")
		f:SetFrameLevel(10)
		f:RegisterForDrag("LeftButton")
		local dragFromBackground = w == "Bags" and C.bag.categories
		f:SetScript("OnDragStart", function(self)
			if dragFromBackground or IsAltKeyDown() or IsShiftKeyDown() then
				self:StartMoving()
				if not dragFromBackground then DragFunction(self, true) end
				f.moved = true
			end
		end)

		f:SetScript("OnDragStop", function(self)
			if f.moved then	-- prevent false register without modifier key
				self:StopMovingOrSizing()
				if not dragFromBackground then DragFunction(self, false) end
				local ap, p, rp, x, y = f:GetPoint()
				if not p then p = UIParent end
				local positionTable = T.CurrentProfile()
				positionTable[f:GetName()] = {ap, p:GetName(), rp, x, y}
				f.moved = nil
			end
		end)

		f:SetScript("OnMouseDown", function(_, button)
			if IsControlKeyDown() and button == "RightButton" then
				f:ClearAllPoints()
				if w == "Bank" then
					f:SetPoint(unpack(C.position.bank))
				else
					f:SetPoint(unpack(C.position.bag))
				end
				f:SetUserPlaced(false)
				local positionTable = T.CurrentProfile()
				positionTable[f:GetName()] = nil
			elseif w == "Bags" and C.bag.categories and button == "RightButton" then
				Stuffing:OpenBagJunkMenu(f)
			end
		end)

		local positionTable = T.CurrentProfile()
		if positionTable[f:GetName()] then
			f:SetPoint(unpack(positionTable[f:GetName()]))
		else
			if w == "Bank" then
				f:SetPoint(unpack(C.position.bank))
			else
				f:SetPoint(unpack(C.position.bag))
			end
		end
	end

	-- Create the bags frame
	local fb = CreateFrame("Frame", n.."BagsFrame", f)
	fb:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 0, 3)
	fb:SetFrameStrata("HIGH")
	f.bags_frame = fb

	if w == "Bank" or w == "Warband" then
		-- Switch layout button
		f.b_switch = CreateFrame("Button", "StuffingSwitchButton"..w, f, T.blizzardStyle and "UIPanelButtonTemplate" or nil)
		f.b_switch:SetSize(95, 20)
		f.b_switch:SetPoint("TOPLEFT", 10, -4)
		f.b_switch:RegisterForClicks("AnyUp")
		if not T.blizzardStyle then f.b_switch:SkinButton() end
		f.b_switch:FontString("text", bagFont, bagFontSize, bagFontStyle)
		f.b_switch.text:SetPoint("CENTER")
		f.b_switch.text:SetText(w == "Bank" and ACCOUNT_BANK_PANEL_TITLE or BANK)
		f.b_switch:SetWidth(f.b_switch.text:GetWidth() + 15)
		f.b_switch:SetFontString(f.b_switch.text)

		if w == "Bank" then
			f.b_switch:SetScript("OnClick", function()
				self.warbandFrame:Show()
				self.bankFrame:Hide()
				BankFrame.BankPanel:SetBankType(Enum.BankType.Account or 2)
				if C.bag.categories or bag_bars == 1 then
					Stuffing:Layout("warband")
				end
				PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
			end)
		else
			f.b_switch:SetScript("OnClick", function()
				self.bankFrame:Show()
				self.warbandFrame:Hide()
				BankFrame.BankPanel:SetBankType(Enum.BankType.Character or 0)
				if C.bag.categories or bag_bars == 1 then
					Stuffing:Layout("bank")
				end
				PlaySound(SOUNDKIT.IG_CHARACTER_INFO_TAB)
			end)
		end

		-- Deposit button
		f.b_deposit = CreateFrame("Button", nil, f, T.blizzardStyle and "UIPanelButtonTemplate" or nil)
		f.b_deposit:SetSize(170, 20)
		f.b_deposit:SetPoint("TOPLEFT", f.b_switch, "TOPRIGHT", 3, 0)
		f.b_deposit:RegisterForClicks("AnyUp")
		if not T.blizzardStyle then f.b_deposit:SkinButton() end
		f.b_deposit:FontString("text", bagFont, bagFontSize, bagFontStyle)
		f.b_deposit.text:SetShadowOffset(C.font.bags_font_shadow and 1 or 0, C.font.bags_font_shadow and -1 or 0)
		f.b_deposit.text:SetTextColor(1, 1, 1)
		f.b_deposit.text:SetText(w == "Bank" and CHARACTER_BANK_DEPOSIT_BUTTON_LABEL or ACCOUNT_BANK_DEPOSIT_BUTTON_LABEL)
		f.b_deposit:SetWidth(f.b_deposit.text:GetWidth() + 15)
		f.b_deposit:SetFontString(f.b_deposit.text)

		if w == "Bank" then
			f.b_deposit:SetScript("OnClick", function()
				-- BankPanel.AutoDepositFrame.DepositButton:OnClick()
				C_Bank.AutoDepositItemsIntoBank(Enum.BankType.Character)
			end)
		else
			local tooltip_show = function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 7)
				GameTooltip:ClearLines()
				if GetCVarBool("bankAutoDepositReagents") then
					GameTooltip:SetText(BANK_DEPOSIT_INCLUDE_REAGENTS_CHECKBOX_LABEL.."|cff55ff55: "..L_STATS_ON.."|r")
				else
					GameTooltip:SetText(BANK_DEPOSIT_INCLUDE_REAGENTS_CHECKBOX_LABEL.."|cffff5555: "..strupper(OFF).."|r")
				end
			end

			f.b_deposit:HookScript("OnEnter", tooltip_show)
			f.b_deposit:HookScript("OnLeave", function() GameTooltip:Hide() end)

			f.b_deposit:SetScript("OnClick", function(_, btn)
				if btn == "RightButton" then
					local isOn = GetCVarBool("bankAutoDepositReagents")
					SetCVar("bankAutoDepositReagents", isOn and 0 or 1)
					f.b_deposit:GetScript("OnEnter")(f.b_deposit)
				else
					-- BankPanel.AutoDepositFrame.DepositButton:OnClick()
					C_Bank.AutoDepositItemsIntoBank(Enum.BankType.Account)
				end
			end)
		end

		-- The grid uses two pages. The category view combines the bank tabs.
		local pageCount = C.bag.categories and 0 or 2
		for i = 1, pageCount do
			f.tab = CreateFrame("Button", n.."Tab"..i, f, "")
			f.tab:SetSize(17 + bagFontSize, 17 + bagFontSize)
			f.tab:SetTemplate("Overlay")
			f.tab:EnableMouse(true)
			f.tab.text = f.tab:CreateFontString(nil, "ARTWORK")
			f.tab.text:SetFont(bagFont, bagFontSize, bagFontStyle)
			f.tab.text:SetPoint("CENTER", 1, 0)
			f.tab.text:SetTextColor(1, 1, 1)
			if i == 1 then
				f.tab:SetPoint("TOPLEFT", f, "TOPRIGHT", 3, 0)
				f.tab.overlay:SetVertexColor(0.4, 0.4, 0.4, 1)
				f.tab.text:SetText("1")
			else
				f.tab:SetPoint("TOPLEFT", _G[n.."Tab"..i-1], "BOTTOMLEFT", 0, -3)
				f.tab.text:SetText("2")
			end

			f.tab:RegisterForClicks("AnyUp")
			f.tab:SetScript("OnClick", function()
				if i == 1 then
					if w == "Bank" then
						Stuffing:ToggleSlots("bank", true)
					else
						Stuffing:ToggleSlots("warband", true)
					end
				else
					if w == "Bank" then
						if not f.tab.bank then	-- need only one time, save cpu
							Stuffing:Layout("bank_2")
							f.tab.bank = true
						end
						Stuffing:ToggleSlots("bank", false)
					else
						if not f.tab.warband then
							Stuffing:Layout("warband_2")
							f.tab.warband = true
						end
						Stuffing:ToggleSlots("warband", false)
					end
				end
				PlaySound(SOUNDKIT.IG_MAINMENU_OPTION)
			end)
		end

		-- Buy button
		fb.b_purchase = CreateFrame("ItemButton", "StuffingPurchaseButton"..w, fb)
		fb.b_purchase:SetFrameLevel(15)
		Mixin(fb.b_purchase, BackdropTemplateMixin)
		fb.b_purchase:RegisterForClicks("LeftButtonUp")
		fb.b_purchase:SetScript("OnClick", function()
			if InCombatLockdown() or not BankFrame:IsShown() then return end
			nativeBankActive = true
			BankFrame:SetScale(nativeBankScale)
			BankFrame:SetAlpha(nativeBankAlpha)
			Stuffing.bankFrame:Hide()
			Stuffing.warbandFrame:Hide()
		end)

		fb.b_purchase:SetSize(C.bag.button_size, C.bag.button_size)
		fb.b_purchase:SetPoint("RIGHT", fb, "RIGHT", -10, 0)

		fb.b_purchase:StyleButton()
		fb.b_purchase:SetTemplate("Default")
		fb.b_purchase:SetBackdropBorderColor(1, 1, 0)
		fb.b_purchase:SetNormalTexture((0))

		fb.b_purchase.icon = _G[fb.b_purchase:GetName().."IconTexture"]
		fb.b_purchase.icon:CropIcon()
		fb.b_purchase.icon:SetTexture(135769)

		if C_Bank.CanPurchaseBankTab(w == "Bank" and Enum.BankType.Character or Enum.BankType.Account) then
			fb.b_purchase:Show()
		else
			fb.b_purchase:Hide()
		end
	end

	if w == "Warband" then
		f:ClearAllPoints()
		f:SetPoint("TOPLEFT", _G["StuffingFrameBank"], "TOPLEFT", 0, 0)
		if not T.blizzardStyle then T.SkinIconSelectionFrame(BankPanel.TabSettingsMenu) end

		-- Gold ammount
		local goldText = f:CreateFontString(nil, "ARTWORK")
		if T.blizzardStyle then
			goldText:SetFont(bagFont, bagFontSize, bagFontStyle)
		else
			goldText:SetFont(C.font.stats_font, C.font.stats_font_size, C.font.stats_font_style)
		end
		goldText:SetShadowOffset(C.font.stats_font_shadow and 1 or 0, C.font.stats_font_shadow and -1 or 0)
		goldText:SetPoint("RIGHT", f, "TOPRIGHT", -25, -13)
		goldText:SetText(T.FormatGold(5, C_Bank.FetchDepositedMoney(Enum.BankType.Account) or 0))

		local goldButton = CreateFrame("Button", nil, f)
		goldButton:SetAlpha(0)
		goldButton:SetAllPoints(goldText)
		goldButton:RegisterForClicks("AnyUp")
		goldButton:SetScript("OnClick", function(_, btn)
			if btn == "RightButton" then
				BankPanel.MoneyFrame.DepositButton:OnClick()
			else
				BankPanel.MoneyFrame.WithdrawButton:OnClick()
			end
		end)

		local tooltip_show = function(self)
			GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", 0, 11)
			GameTooltip:ClearLines()
			GameTooltip:SetText(LEFT_BUTTON_STRING..": |cffff5555"..BANK_WITHDRAW_MONEY_BUTTON_LABEL.."|r\n"..RIGHT_BUTTON_STRING..": |cff55ff55"..BANK_DEPOSIT_MONEY_BUTTON_LABEL.."|r")
		end

		goldButton:HookScript("OnEnter", tooltip_show)
		goldButton:HookScript("OnLeave", function() GameTooltip:Hide() end)

		goldButton:RegisterEvent("PLAYER_MONEY")
		goldButton:RegisterEvent("ACCOUNT_MONEY")
		goldButton:SetScript("OnEvent", function()
			goldText:SetText(T.FormatGold(5, C_Bank.FetchDepositedMoney(Enum.BankType.Account) or 0))
		end)
	end

	-- Close button
	f.b_close = CreateFrame("Button", "StuffingCloseButton"..w, f, "UIPanelCloseButton")
	if not T.blizzardStyle then T.SkinCloseButton(f.b_close, nil, nil, true) end
	f.b_close:SetSize(15, 15)
	f.b_close:RegisterForClicks("AnyUp")
	f.b_close:SetScript("OnClick", function(self, btn)
		if btn == "RightButton" then
			if Stuffing_DDMenu.initialize ~= Stuffing.Menu then
				CloseDropDownMenus()
				Stuffing_DDMenu.initialize = Stuffing.Menu
			end
			ToggleDropDownMenu(nil, nil, Stuffing_DDMenu, self:GetName(), 0, 0)
			return
		elseif btn == "LeftButton" and IsShiftKeyDown() then
			if InCombatLockdown() then
				print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
			end
			Stuffing:SetBagsForSorting("d")
			Stuffing:Restack()
			return
		elseif btn == "MiddleButton" and IsShiftKeyDown() then
			if InCombatLockdown() then
				print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
			end
			SlashCmdList.CHEAPDESTROY()
			return
		end
		self:GetParent():Hide()
	end)

	local tooltip_show = function(self)
		GameTooltip:SetOwner(self, "ANCHOR_LEFT", 19, 7)
		GameTooltip:ClearLines()
		GameTooltip:SetText(L_BAG_RIGHT_CLICK_CLOSE)
	end

	f.b_close:HookScript("OnEnter", tooltip_show)
	f.b_close:HookScript("OnLeave", function() GameTooltip:Hide() end)

	return f
end

function Stuffing:InitBank()
	if self.bankFrame then
		return
	end

	local f = self:CreateBagFrame("Bank")
	f:SetScript("OnHide", StuffingBank_OnHide)
	self.bankFrame = f

	if self.warbandFrame then return end
	local f = self:CreateBagFrame("Warband")
	f:Hide()
	f:SetScript("OnHide", StuffingWarband_OnHide)
	self.warbandFrame = f

	-- Update bank bags icon
	hooksecurefunc(BankFrame.BankPanel, "RefreshBankTabs", function(self)
		if not self.purchasedBankTabData then return end


		for _, data in pairs(self.purchasedBankTabData) do
			if data.ID >= 12 then
				local slot = data.ID - 11
				if _G["StuffingABag"..slot.."Slot"] then
					_G["StuffingABag"..slot.."SlotIconTexture"]:SetTexture(data.icon)
				end
			else
				local slot = data.ID - 5
				if _G["StuffingBBag"..slot.."Slot"] then
					_G["StuffingBBag"..slot.."SlotIconTexture"]:SetTexture(data.icon)
				end
			end
		end
	end)
end

function Stuffing:InitBags()
	if self.frame then return end

	self.buttons = {}
	self.bags = {}
	self.bagframe_buttons = {}
	self.bags_num = {}

	local f = self:CreateBagFrame("Bags")
	f:SetScript("OnShow", Stuffing_OnShow)
	f:SetScript("OnHide", function(frame)
		if frame.moved then frame:GetScript("OnDragStop")(frame) end
		Stuffing_OnHide()
	end)

	-- Search editbox (tekKonfigAboutPanel.lua)
	local editbox = CreateFrame("EditBox", nil, f)
	editbox:Hide()
	editbox:SetAutoFocus(false)
	editbox:SetHeight(32)
	editbox:CreateBackdrop("Overlay")
	editbox.backdrop:SetPoint("TOPLEFT", -2, 1)
	editbox.backdrop:SetPoint("BOTTOMRIGHT", 2, -1)

	local fullReset = function()
		Stuffing:SearchReset()
	end

	local clearFocus = function(self)
		self:HighlightText(0, 0)
		self:ClearFocus()
		if C.bag.categories then f.detail:SetShown(self:GetText() == "") end
	end

	local gainFocus = function(self)
		self:HighlightText()
		if C.bag.categories then f.detail:Hide() end
	end

	local updateSearch = function(self, t)
		if t == true then
			local text = self:GetText()
			if C.bag.categories then
				f.detail:SetShown(text == "" and not self:HasFocus())
			end
			Stuffing:SearchUpdate(text)
		end
	end

	editbox:SetScript("OnEscapePressed", fullReset)
	editbox:SetScript("OnEnterPressed", clearFocus)
	editbox:SetScript("OnEditFocusLost", clearFocus)
	editbox:SetScript("OnEditFocusGained", gainFocus)
	editbox:SetScript("OnTextChanged", updateSearch)

	local detail = f:CreateFontString(nil, "ARTWORK", "GameFontHighlightLarge")
	detail:SetPoint("TOPLEFT", f, 12, -8)
	if C.bag.categories then
		detail:ClearAllPoints()
		detail:SetPoint("LEFT", editbox, 6, 0)
		detail:SetPoint("RIGHT", editbox, -6, 0)
		detail:SetTextColor(0.68, 0.76, 0.83)
		editbox:SetPoint("TOPLEFT", f, 120, -5)
		editbox:SetHeight(20)
		editbox:SetTextInsets(6, 6, 0, 0)
		editbox:Show()
	else
		detail:SetPoint("RIGHT", f, -150, -8)
		editbox:SetAllPoints(detail)
	end
	detail:SetHeight(13)
	detail:SetShadowColor(0, 0, 0, 0)
	detail:SetJustifyH("LEFT")
	detail:SetText(C.bag.categories and SEARCH or "|cff9999ff"..SEARCH.."|r")

	if not C.bag.categories then
		local buttons = {}
		local filterTable = {
			[1] = {3566860, C_Item.GetItemClassInfo(0)},	-- Consumable
			[2] = {135280, C_Item.GetItemClassInfo(2)},		-- Weapon
			[3] = {132341, C_Item.GetItemClassInfo(4)},		-- Armor
			[4] = {132281, C_Item.GetItemClassInfo(7)},		-- Tradeskill
			[5] = {236667, ITEM_BIND_QUEST},				-- Quest
			[6] = {133784, ITEM_BIND_ON_EQUIP},				-- BoE
		}
		for i = 1, #filterTable do
			local button = CreateFrame("Button", "BagsFilterButton"..i, C.bag.filter and f or editbox)
			button:SetSize(25, 25)
			button:SetTemplate("Overlay")
			button:EnableMouse(true)
			button:RegisterForClicks("AnyUp")
			if i == 1 then
				button:SetPoint("TOPRIGHT", f, "TOPLEFT", -1, 0)
			else
				button:SetPoint("TOP", buttons[i-1], "BOTTOM", 0, -1)
			end
			buttons[i] = button
			local icon, text = unpack(filterTable[i])
			button.Icon = button:CreateTexture(nil, "OVERLAY")
			button.Icon:SetTexture(icon)
			button.Icon:SetTexCoord(0.1, 0.9, 0.1, 0.9)
			button.Icon:SetPoint("TOPLEFT", button, 2, -2)
			button.Icon:SetPoint("BOTTOMRIGHT", button, -2, 2)
			button:SetScript("OnClick", function()
				if editbox:GetText() == text then
					Stuffing:SearchReset()
				else
					detail:Hide()
					editbox:Show()
					editbox:SetText(text)
					Stuffing:SearchUpdate(text)
				end
			end)

			local tooltip_show = function(self)
				GameTooltip:SetOwner(self, "ANCHOR_TOPRIGHT", -5, 5)
				GameTooltip:ClearLines()
				GameTooltip:SetText(text)
			end

			button:SetScript("OnEnter", tooltip_show)
			button:SetScript("OnLeave", function() GameTooltip:Hide() end)
		end
	end

	local button = CreateFrame("Button", nil, f)
	button:EnableMouse(true)
	button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	button:SetAllPoints(detail)
	button.ttText = L_BAG_RIGHT_CLICK_SEARCH
	button:SetScript("OnClick", function(self, btn)
		if btn == "RightButton" then
			self:GetParent().detail:Hide()
			self:GetParent().editbox:Show()
			self:GetParent().editbox:HighlightText()
			self:GetParent().editbox:SetFocus()
		else
			if self:GetParent().editbox:IsShown() then
				Stuffing:SearchReset()
			end
		end
	end)

	local tooltip_show = function(self)
		GameTooltip:SetOwner(self, "ANCHOR_TOPLEFT", -12, 11)
		GameTooltip:ClearLines()
		GameTooltip:SetText(self.ttText)
	end

	button:SetScript("OnEnter", tooltip_show)
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)

	if C.bag.categories then
		button:Hide()
		local picker = self:CreateCategoryPicker(f, self, function() self:LayoutBackpackCategories() end)
		picker:SetPoint("TOPLEFT", 10, -5)
		f.BorealCategoryPicker = picker

		local junkButton = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
		junkButton:SetPoint("TOPRIGHT", f, -32, -5)
		junkButton:SetSize(118, 20)
		junkButton:SetText(ru and "Правила мусора" or "Junk rules")
		if not T.blizzardStyle then junkButton:SkinButton() end
		junkButton:SetScript("OnClick", function(owner) Stuffing:OpenBagJunkMenu(owner) end)
		editbox:SetPoint("TOPRIGHT", junkButton, "TOPLEFT", -7, 0)
	end

	f.editbox = editbox
	f.detail = detail
	f.button = button
	self.frame = f
	f:Hide()
end

local function TabOnClick(self, btn)
	if not BankFrame.BankPanel.purchasedBankTabData then return end

	local data = BankFrame.BankPanel.purchasedBankTabData[self.bagID]
	if not data then return end

	if btn == "RightButton" then
		local menu = BankFrame.BankPanel.TabSettingsMenu
		if menu then
			if menu:IsShown() then menu:Hide() end
			menu:SetParent(UIParent)
			menu:ClearAllPoints()
			menu:SetPoint("CENTER", 0, 100)
			menu:EnableMouse(true)
			menu:SetFrameStrata("DIALOG")
			menu:OnOpenTabSettingsRequested(self:GetID())
		end
	end
end

-- Category layout inspired by ArkInventory (https://github.com/arkayenro/arkinventory).
-- Categories group existing physical slots without sorting or moving the items.
local function GetLegacyTokenTooltip(link)
	local tooltip = C_TooltipInfo.GetHyperlink(link)
	if not canaccessvalue(tooltip) or not tooltip or not canaccessvalue(tooltip.lines) or not tooltip.lines then return end
	local classPrefix = ITEM_CLASSES_ALLOWED:match("^(.-)%%s")
	local isSetToken, playerAllowed
	for _, line in ipairs(tooltip.lines) do
		local text = line.leftText
		if canaccessvalue(text) and text then
			text = text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
			if text:find("предмет из комплекта", 1, true) or text:find("class set item", 1, true) then
				isSetToken = true
			end
			if classPrefix and classPrefix ~= "" and text:sub(1, #classPrefix) == classPrefix then
				for label in text:sub(#classPrefix + 1):gmatch("[^,]+") do
					label = label:match("^%s*(.-)%s*$")
					for class, localized in pairs(LOCALIZED_CLASS_NAMES_MALE) do
						local female = LOCALIZED_CLASS_NAMES_FEMALE[class]
						if strcmputf8i(label, localized) == 0 or (female and strcmputf8i(label, female) == 0) then
							playerAllowed = playerAllowed == true or class == T.class
							break
						end
					end
				end
			end
		end
	end
	return isSetToken, playerAllowed
end

function Stuffing:GetBackpackItemCategory(entry, item, preferences, currentExpansion)
	local itemID = item.itemID
	local _, _, _, equipLoc, _, class, subclass = C_Item.GetItemInfoInstant(itemID)
	if not canaccessvalue(class) or not class then return OTHER end

	local junkAllowed = not IsJunkException(preferences, itemID)
	if junkAllowed and preferences.vendorRejected[itemID] then return VENDOR_REJECTED end
	local classes = Enum.ItemClass
	local misc = Enum.ItemMiscellaneousSubclass
	if class == classes.Battlepet or (class == classes.Miscellaneous and canaccessvalue(subclass)
		and (subclass == misc.CompanionPet or subclass == misc.Mount)) then
		return COLLECTIONS
	end

	local gear = (class == classes.Weapon or class == classes.Armor) and canaccessvalue(equipLoc)
		and equipLoc and equipLoc ~= "" and equipLoc ~= "INVTYPE_NON_EQUIP_IGNORE"
	if gear and not entry.guild then
		local location = ItemLocation:CreateFromBagAndSlot(entry.bag, entry.slot)
		local warbandGear = C_Item.IsBoundToAccountUntilEquip(location)
		if canaccessvalue(warbandGear) and warbandGear then return WARBAND_GEAR end
	end

	local reagent = class == classes.Tradegoods or class == classes.Reagent
	local oldConsumableRule = junkAllowed and class == classes.Consumable and preferences.oldConsumables
	local possibleToken = class == classes.Miscellaneous or class == classes.Reagent
	if reagent or oldConsumableRule or possibleToken then
		local _, _, _, _, _, _, _, _, _, _, _, _, _, _, expansion, _, crafting = C_Item.GetItemInfo(itemID)
		if canaccessvalue(expansion) then
			if not expansion then
				self.categoryItemsPending[itemID] = true
				C_Item.RequestLoadItemDataByID(itemID)
			elseif expansion < currentExpansion then
				if possibleToken then
					local contextToken = class == classes.Reagent and canaccessvalue(subclass)
						and subclass == Enum.ItemReagentSubclass.ContextToken
					local isSetToken, playerAllowed
					if (not contextToken or preferences.otherClassTokens) and canaccessvalue(item.hyperlink) and item.hyperlink then
						isSetToken, playerAllowed = GetLegacyTokenTooltip(item.hyperlink)
					end
					if contextToken or isSetToken then
						if junkAllowed and (preferences.allLegacyTokens or (preferences.otherClassTokens and playerAllowed == false)) then
							return JUNK
						end
						return OLD_GEAR_TOKENS
					end
				end
				if oldConsumableRule then return JUNK end
				if class == classes.Tradegoods or (canaccessvalue(crafting) and crafting) then return OLD_MATERIALS end
			end
		end
	end

	if junkAllowed and preferences.poor and canaccessvalue(item.quality) and item.quality == Enum.ItemQuality.Poor then
		return JUNK
	end
	if junkAllowed and gear and ((class == classes.Weapon and preferences.weapon) or (class == classes.Armor and preferences.armor))
		and canaccessvalue(item.hyperlink) and item.hyperlink then
		local level = C_Item.GetDetailedItemLevelInfo(item.hyperlink)
		if canaccessvalue(level) then
			if level and level > 0 and level < preferences.level then return JUNK end
			if not level then
				self.categoryItemsPending[itemID] = true
				C_Item.RequestLoadItemDataByID(itemID)
			end
		end
	end
	return class
end

local function GetJunkSaleItem(entry)
	local item = C_Container.GetContainerItemInfo(entry.bag, entry.slot)
	if canaccessvalue(item) and item and canaccessvalue(item.hyperlink) and item.hyperlink == entry.link
		and canaccessvalue(item.itemID) and item.itemID and canaccessvalue(item.stackCount) and item.stackCount then
		return item
	end
end

function T.SellCategorizedJunk(isEnabled)
	if not C.bag.categories or T.anotherBags then return false end

	local self = Stuffing
	local preferences = GetBagPreferences()
	local expansion = LE_EXPANSION_MIDNIGHT or GetExpansionLevel()
	local sale = {slots = {}, index = 1}
	self.junkSale = sale
	for _, bag in ipairs(BAGS_BACKPACK) do
		for slot = 1, C_Container.GetContainerNumSlots(bag) do
			local link = C_Container.GetContainerItemLink(bag, slot)
			if canaccessvalue(link) and link then
				tinsert(sale.slots, {bag = bag, slot = slot, link = link})
			end
		end
	end

	local function Ready(resume)
		if self.junkSale ~= sale then return false end
		if not C.automation.auto_sell_junk or not MerchantFrame or not MerchantFrame:IsShown() then
			self.junkSale = nil
			return false
		end
		if not isEnabled() or MerchantFrame.selectedTab ~= 1 or InCombatLockdown() or CursorHasItem() then
			C_Timer.After(0.25, resume)
			return false
		end
		return true
	end

	local function Finish()
		self.junkSale = nil
		self:LayoutBackpackCategories()
	end

	local function ProcessNext()
		if not Ready(ProcessNext) then return end
		local entry = sale.slots[sale.index]
		while entry do
			local item = GetJunkSaleItem(entry)
			if item and canaccessvalue(item.isLocked) then
				self.categoryItemsPending = self.categoryItemsPending or {}
				local category = self:GetBackpackItemCategory(entry, item, preferences, expansion)
				local price = category == JUNK and select(11, C_Item.GetItemInfo(entry.link))
				if category == JUNK and ((canaccessvalue(item.hasNoValue) and item.hasNoValue)
					or (canaccessvalue(price) and price == 0)) then
					preferences.vendorRejected[item.itemID] = true
				elseif category == JUNK and canaccessvalue(price) and price and price > 0 and not item.isLocked then
					local itemID, count = item.itemID, item.stackCount
					local deadline = GetTime() + 1.2
					sale.waiting, sale.rejected = true, false
					C_Container.UseContainerItem(entry.bag, entry.slot)
					local function CheckSale()
						if not Ready(CheckSale) then return end
						local current = GetJunkSaleItem(entry)
						if current and current.stackCount == count then
							if sale.rejected then
								preferences.vendorRejected[itemID] = true
							elseif GetTime() < deadline then
								C_Timer.After(0.1, CheckSale)
								return
							end
						end
						sale.waiting = false
						sale.index = sale.index + 1
						ProcessNext()
					end
					C_Timer.After(0.1, CheckSale)
					return
				elseif category == JUNK and canaccessvalue(price) and price and price > 0 then
					entry.unlockDeadline = entry.unlockDeadline or (GetTime() + 1.2)
					if GetTime() < entry.unlockDeadline then
						C_Timer.After(0.1, ProcessNext)
						return
					end
				elseif not entry.retried and (self.categoryItemsPending[item.itemID]
					or (category == JUNK and canaccessvalue(price) and price == nil)) then
					entry.retried = true
					C_Item.RequestLoadItemDataByID(item.itemID)
					C_Timer.After(0.25, ProcessNext)
					return
				end
			end
			sale.index = sale.index + 1
			entry = sale.slots[sale.index]
		end
		Finish()
	end

	C_Timer.After(0, ProcessNext)
	return true
end

function Stuffing:MERCHANT_CLOSED()
	self.junkSale = nil
end

function Stuffing:UI_ERROR_MESSAGE(_, message)
	local sale = self.junkSale
	if sale and sale.waiting and canaccessvalue(message) and message
		and (message == ERR_VENDOR_DOESNT_BUY or message == ERR_CANT_SELL_ITEM) then
		sale.rejected = true
	end
end

function Stuffing:CreateCategoryPicker(parent, view, refresh)
	local picker = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	picker:SetSize(103, 20)
	picker:SetText(ru and "Категории" or "Categories")
	if not T.blizzardStyle then picker:SkinButton() end
	picker:SetScript("OnClick", function(owner)
		MenuUtil.CreateContextMenu(owner, function(_, menu)
			menu:SetScrollMode(380)
			local function AddCategory(label, category)
				menu:CreateRadio(label, function() return view.categoryFilter == category end, function()
					view.categoryFilter = category
					picker:SetText(category and (ru and "Категория ✓" or "Category ✓") or (ru and "Категории" or "Categories"))
					refresh()
				end)
			end
			AddCategory(ru and "Все категории" or "All categories")
			if view ~= self then
				menu:CreateCheckbox(L_BOREAL_BAG_FREE, function() return view.showEmpty end, function()
					view.showEmpty = not view.showEmpty
					refresh()
				end)
			end
			for _, category in ipairs(view.bagPickerCategories or {}) do
				AddCategory(BagCategoryName(category) or L_BOREAL_BAG_OTHER, category)
			end
		end)
	end)
	return picker
end

function Stuffing:LayoutCategories(frame, view, entries, readItem, columns, size, gap, top, showEmpty, refresh)
	local other, free = OTHER, EMPTY
	local preferences = GetBagPreferences()
	local query = view.categoryQuery
	local queryLength = query and strlenutf8(query)
	local selectedCategory = view.categoryFilter
	local filtering = query or selectedCategory
	local availableCategories, categoryMatches = {}, {}
	local currentExpansion = LE_EXPANSION_MIDNIGHT or GetExpansionLevel()
	local categories, order = {}, {}
	self.categoryItemsPending = self.categoryItemsPending or {}
	for _, entry in ipairs(entries) do
		local item = readItem(entry)
		local classID = other
		if canaccessvalue(item) then
			if not item then
				classID = free
			elseif canaccessvalue(item.itemID) and item.itemID then
				classID = self:GetBackpackItemCategory(entry, item, preferences, currentExpansion)
			end
		end
		local visible = classID and not preferences.hidden[classID] and (classID ~= free or showEmpty)
		if visible then availableCategories[classID] = true end
		local include = visible and (not selectedCategory or selectedCategory == classID) and (classID ~= free or not query)
		if include and query and categoryMatches[classID] == nil then
			categoryMatches[classID] = BagNameMatches(BagCategoryName(classID), query, queryLength)
		end
		if include and query and not categoryMatches[classID] then
			include = false
			if canaccessvalue(item) and item then
				local link, itemID = item.hyperlink, item.itemID
				local name = canaccessvalue(link) and link and link:match("|h%[(.-)%]|h")
				if not name and canaccessvalue(itemID) and itemID then
					name = C_Item.GetItemNameByID(itemID)
					if canaccessvalue(name) and not name then
						self.categoryItemsPending[itemID] = true
						C_Item.RequestLoadItemDataByID(itemID)
					end
				end
				include = BagNameMatches(name, query, queryLength)
			end
		end
		entry.categoryHidden = not include or (not filtering and preferences.collapsed[classID])
		entry.frame:SetShown(not entry.categoryHidden)
		if include then
			if not categories[classID] then
				categories[classID] = {}
				tinsert(order, classID)
			end
			tinsert(categories[classID], entry)
		end
	end
	local half = floor(columns / 2)
	local function IsShort(category)
		return category ~= JUNK and #categories[category] <= half - 1
	end
	table.sort(order, function(a, b)
		if a == JUNK then return false end
		if b == JUNK then return true end
		local aShort, bShort = IsShort(a), IsShort(b)
		if aShort ~= bShort then return aShort end
		return a < b
	end)
	view.bagPickerCategories = {}
	for category in pairs(availableCategories) do
		tinsert(view.bagPickerCategories, category)
	end
	table.sort(view.bagPickerCategories)

	local headers = frame.BorealCategoryHeaders or {}
	frame.BorealCategoryHeaders = headers
	local pitch, y = size + gap, top
	local index = 1
	while index <= #order do
		local nextClass = order[index + 1]
		local paired = nextClass and IsShort(order[index]) and IsShort(nextClass)
		local count = paired and 2 or 1
		local rowHeight = 16
		for position = 0, count - 1 do
			local classID = order[index + position]
			local x = 10 + position * half * pitch
			local rowColumns = paired and half or columns
			local header = headers[index + position]
			if not header then
				header = CreateFrame("Button", nil, frame)
				header:SetFrameLevel(25)
				header:SetHeight(16)
				header:RegisterForClicks("LeftButtonUp", "RightButtonUp")
				header.label = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				header.label:SetPoint("LEFT")
				header.label:SetPoint("RIGHT")
				header.label:SetTextColor(0.60, 0.81, 0.93)
				header.label:SetJustifyH("LEFT")
				header.label:SetWordWrap(false)
				header:SetScript("OnClick", function(button, mouseButton)
					if mouseButton == "RightButton" then
						self:OpenBagJunkMenu(button)
					elseif not InCombatLockdown() then
						preferences.collapsed[button.category] = not preferences.collapsed[button.category] or nil
						self:LayoutBackpackCategories()
					end
				end)
				headers[index + position] = header
			end
			header:ClearAllPoints()
			header:SetPoint("TOPLEFT", frame, "TOPLEFT", x, -y)
			local collapsed = not filtering and preferences.collapsed[classID]
			local entries = categories[classID]
			local name = BagCategoryName(classID) or L_BOREAL_BAG_OTHER
			header.category = classID
			header.label:SetText(("%s %s (%d)"):format(collapsed and "+" or "-", name, #entries))
			local width = header.label:GetUnboundedStringWidth()
			local maxWidth = rowColumns * pitch - gap
			header:SetWidth(canaccessvalue(width) and math.min(maxWidth, math.max(1, width)) or maxWidth)
			header:Show()

			if not collapsed then
				table.sort(entries, function(a, b)
					if a.bag == b.bag then return a.slot < b.slot end
					return a.bag < b.bag
				end)
				for index, entry in ipairs(entries) do
					local slot = index - 1
					entry.frame:ClearAllPoints()
					entry.frame:SetPoint("TOPLEFT", frame, "TOPLEFT", x + (slot % rowColumns) * pitch, -y - 16 - floor(slot / rowColumns) * pitch)
				end
				rowHeight = math.max(rowHeight, 16 + ceil(#entries / rowColumns) * pitch + 5)
			end
		end
		y = y + rowHeight
		index = index + count
	end
	for index = #order + 1, #headers do headers[index]:Hide() end
	local noResults = #order == 0 and (filtering ~= nil or view ~= self)
	frame.BorealBagNoResults:SetShown(noResults)
	return y + (noResults and 25 or 0)
end

local function ReadContainerCategoryItem(entry)
	return C_Container.GetContainerItemInfo(entry.bag, entry.slot)
end

function Stuffing:CreateBankCategoryView(parent, top, bottom, refresh)
	local view = {showEmpty = true}
	local scroll = CreateFrame("ScrollFrame", parent:GetName().."BorealCategoryScroll", parent, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", parent, 0, -top)
	scroll:SetPoint("BOTTOMRIGHT", parent, -27, bottom)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(1, 1)
	scroll:SetScrollChild(content)
	view.scroll, view.content = scroll, content

	local picker = self:CreateCategoryPicker(parent, view, refresh)
	picker:SetPoint("BOTTOMLEFT", scroll, "TOPLEFT", 10, 4)
	view.picker = picker
	local search = CreateFrame("EditBox", nil, parent, "SearchBoxTemplate")
	search:SetAutoFocus(false)
	search:SetHeight(20)
	search:SetPoint("LEFT", picker, "RIGHT", 8, 0)
	local junkButton = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	junkButton:SetSize(118, 20)
	junkButton:SetPoint("RIGHT", scroll, "TOPRIGHT", -1, 14)
	junkButton:SetText(ru and "Правила мусора" or "Junk rules")
	if not T.blizzardStyle then junkButton:SkinButton() end
	junkButton:SetScript("OnClick", function(owner) self:OpenBagJunkMenu(owner) end)
	view.junkButton = junkButton
	search:SetPoint("RIGHT", junkButton, "LEFT", -7, 0)
	search:HookScript("OnTextChanged", function(box)
		local query = box:GetText():match("^%s*(.-)%s*$")
		view.categoryQuery = query ~= "" and query or nil
		scroll:SetVerticalScroll(0)
		refresh()
	end)
	search:SetScript("OnEscapePressed", function(box)
		box:SetText("")
		box:ClearFocus()
	end)
	view.search = search

	local message = content:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	message:SetPoint("TOPLEFT", 10, -8)
	message:SetText(ru and "Ничего не найдено" or "No items found")
	message:Hide()
	content.BorealBagNoResults = message
	return view
end

local function SetCategoryScrollHeight(view, height)
	view.content:SetSize(math.max(1, view.scroll:GetWidth()), math.max(1, height))
	view.scroll:UpdateScrollChildRect()
	view.scroll:SetVerticalScroll(math.min(view.scroll:GetVerticalScroll(), view.scroll:GetVerticalScrollRange()))
end

function Stuffing:LayoutBankCategories(frame)
	local view = frame and frame.categoryView
	if not view or not frame:IsShown() or InCombatLockdown() then return end
	local slots, free = 0, 0
	for _, bag in ipairs(view.bags) do
		slots = slots + math.max(self.bags_num[bag] or 0, 0)
		free = free + (C_Container.GetContainerNumFreeSlots(bag) or 0)
	end
	local entries = {}
	for _, entry in ipairs(self.buttons) do
		if entry.bag >= view.bags[1] and entry.bag <= view.bags[#view.bags] then
			if entry.slot <= (self.bags_num[entry.bag] or 0) then
				tinsert(entries, entry)
			else
				entry.categoryHidden = true
				entry.frame:Hide()
			end
		end
	end
	local height = self:LayoutCategories(view.content, view, entries, ReadContainerCategoryItem,
		C.bag.bank_columns, C.bag.button_size, C.bag.button_space, 2, view.showEmpty, view.refresh)
	view.space:SetText((ru and "Занято: %d/%d · Свободно: %d" or "Used: %d/%d · Free: %d"):format(slots - free, slots, free))
	frame:SetHeight(math.max(132, math.min(540, UIParent:GetHeight() * 0.8, height + 85)))
	SetCategoryScrollHeight(view, height)
end

local function ReadGuildCategoryItem(entry)
	local link = GetGuildBankItemLink(entry.bag, entry.slot)
	local texture, _, _, _, quality = GetGuildBankItemInfo(entry.bag, entry.slot)
	if not canaccessvalue(link) or not canaccessvalue(texture) then return {} end
	if not link then return texture and {} or nil end
	local itemID = C_Item.GetItemInfoInstant(link)
	return {itemID = itemID, hyperlink = link, quality = quality}
end

function Stuffing:LayoutGuildBankCategories()
	local frame = GuildBankFrame
	local view = self.guildCategoryView
	if not view then return end
	local active = frame:IsShown() and frame.mode == "bank" and frame.Columns[1]:IsShown()
	view.scroll:SetShown(active)
	view.picker:SetShown(active)
	view.search:SetShown(active)
	view.junkButton:SetShown(active)
	if not active or InCombatLockdown() then return end
	local tab = GetCurrentGuildBankTab()
	if view.tab ~= tab then
		view.tab = tab
		view.scroll:SetVerticalScroll(0)
		for _, entry in ipairs(view.entries) do entry.bag = tab end
	end
	local size = view.entries[1].frame:GetWidth()
	local gap = C.bag.button_space
	local columns = math.max(1, floor((view.scroll:GetWidth() - 18) / (size + gap)))
	local height = self:LayoutCategories(view.content, view, view.entries, ReadGuildCategoryItem,
		columns, size, gap, 2, view.showEmpty, view.refresh)
	SetCategoryScrollHeight(view, height)
end

function Stuffing:InitGuildBankCategories()
	local frame = GuildBankFrame
	if not C.bag.categories or InCombatLockdown() or not frame or not frame.Columns or self.guildCategoryView then return end
	local function Refresh() self:LayoutGuildBankCategories() end
	local view = self:CreateBankCategoryView(frame, 84, 62, Refresh)
	self.guildCategoryView = view
	view.refresh = Refresh
	view.entries = {}
	for _, column in ipairs(frame.Columns) do
		-- Keep the original slot buttons and their parent IDs for Blizzard's item actions.
		column:SetParent(view.content)
		if column.Background then column.Background:SetAlpha(0) end
		for _, button in ipairs(column.Buttons) do
			tinsert(view.entries, {slot = #view.entries + 1, frame = button, guild = true})
		end
	end
	if GuildItemSearchBox then
		GuildItemSearchBox:SetText("")
		GuildItemSearchBox:Hide()
	end
	hooksecurefunc(frame, "Update", Refresh)
	frame:HookScript("OnShow", Refresh)
	Refresh()
end

function Stuffing:LayoutBackpackCategories()
	local frame = self.frame
	if C.bag.categories and frame and frame:IsShown() and frame.BorealBagSpace then
		local footerHeight = self:UpdateBagCategoryFooter()
		local inCombat = InCombatLockdown()
		local canLayout = not inCombat or not frame:IsProtected()
		local entries = {}
		for _, entry in ipairs(self.buttons) do
			if entry.bag <= 5 and entry.slot <= (self.bags_num[entry.bag] or 0) then
				if inCombat and entry.frame:IsProtected() then
					canLayout = false
					break
				end
				tinsert(entries, entry)
			end
		end
		if canLayout then
			local height = self:LayoutCategories(frame, self, entries, ReadContainerCategoryItem,
				C.bag.bag_columns, C.bag.button_size, C.bag.button_space, 30, GetBagPreferences().showEmpty,
				function() self:LayoutBackpackCategories() end)
			frame:SetHeight(height + footerHeight)
		end
	end
	self:LayoutBankCategories(self.bankFrame)
	self:LayoutBankCategories(self.warbandFrame)
	self:LayoutGuildBankCategories()
end

function Stuffing:UpdateBagCategoryFooter()
	local frame = self.frame
	local total, free, reagentTotal, reagentFree = T.GetBagSlotCounts(frame.bags_frame.freeCounts)
	local bags = ru and "Сумки: %d/%d · Свободно: %d" or "Bags: %d/%d · Free: %d"
	local reagents = ru and "Реагенты: %d/%d · Свободно: %d" or "Reagents: %d/%d · Free: %d"
	frame.BorealBagSpace:SetText(bags:format(total - free, total, free) .. "\n" ..
		reagents:format(reagentTotal - reagentFree, reagentTotal, reagentFree))

	local currencies = {}
	local index = 1
	while true do
		local currency = C_CurrencyInfo.GetBackpackCurrencyInfo(index)
		if not canaccessvalue(currency) or not currency then break end
		local icon, quantity = currency.iconFileID, currency.quantity
		if canaccessvalue(icon) and canaccessvalue(quantity) and icon and quantity then
			tinsert(currencies, ("|T%d:14:14|t %s"):format(icon, AbbreviateNumbers(quantity)))
		end
		index = index + 1
	end
	frame.BorealBagCurrencies:SetText(table.concat(currencies, "   "))
	frame.BorealBagCurrencies:SetShown(#currencies > 0)
	local gold = _G.LP_Gold
	frame.BorealBagCurrencies:ClearAllPoints()
	if gold and gold:GetParent() == frame then
		frame.BorealBagCurrencies:SetPoint("LEFT", gold, "RIGHT", 12, 0)
	else
		frame.BorealBagCurrencies:SetPoint("LEFT", frame, "BOTTOMLEFT", 10, 17.5)
	end
	frame.BorealBagCurrencies:SetPoint("RIGHT", frame.BorealBagSpace, "LEFT", -10, 0)
	return 39
end

function Stuffing:Layout(type)
	local slots = 0
	local rows = 0
	local off = 20
	local cols, f, bsf, bs
	local mult = 0

	if type == "bank" then
		bsf = BAGS_BANK
		bs = BAGS_BANK_1
		cols = C.bag.bank_columns
		f = self.bankFrame
	elseif type == "bank_2" then
		bsf = BAGS_BANK
		bs = BAGS_BANK_2
		cols = C.bag.bank_columns
		f = self.bankFrame
	elseif type == "warband" then
		bsf = BAGS_WARBAND
		bs = BAGS_WARBAND_1
		cols = C.bag.bank_columns
		f = self.warbandFrame
	elseif type == "warband_2" then
		bsf = BAGS_WARBAND
		bs = BAGS_WARBAND_2
		cols = C.bag.bank_columns
		f = self.warbandFrame
	else
		bsf = BAGS_BACKPACK
		bs = BAGS_BACKPACK
		cols = C.bag.bag_columns
		f = self.frame
		mult = 1

		f.editbox:SetFont(T.blizzardStyle and bagTextFont or C.media.normal_font, bagFontSize + 3, "")
		f.detail:SetFont(bagFont, bagFontSize, bagFontStyle)
		f.detail:SetShadowOffset(C.font.bags_font_shadow and 1 or 0, C.font.bags_font_shadow and -1 or 0)
	end

	f:SetClampedToScreen(1)
	f:SetTemplate("Transparent")

	-- Bag frame stuff
	local fb = f.bags_frame
	local grouped = not type and C.bag.categories
	local bankGrouped = type and C.bag.categories
	local slotParent = f
	if bankGrouped then
		bs = bsf
		if not f.categoryView then
			local function Refresh() self:LayoutBankCategories(f) end
			local view = self:CreateBankCategoryView(f, 55, 24, Refresh)
			view.bags, view.refresh = bsf, Refresh
			view.space = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			view.space:SetPoint("BOTTOMLEFT", f, 10, 7)
			f.categoryView = view
		end
		slotParent = f.categoryView.content
	end
	if type then
		local bankType = f == self.bankFrame and Enum.BankType.Character or Enum.BankType.Account
		fb.b_purchase:SetShown(C_Bank.CanPurchaseBankTab(bankType))
	end
	local statusIconSize, statusIconGap = 19, 3
	if grouped then
		local size, gap = statusIconSize, statusIconGap
		fb:ClearAllPoints()
		fb:SetPoint("BOTTOMRIGHT", f, -9, 8)
		fb:SetFrameLevel(21)
		fb:SetSize(6 * size + 5 * gap, size)
		fb:Show()
		if not fb.freeCounts then
			fb.freeCounts = {}
			local backpack = fb:CreateTexture(nil, "ARTWORK")
			backpack:SetSize(size, size)
			backpack:SetPoint("LEFT", 0, 0)
			backpack:SetTexture(133633)
			fb.backpack = backpack
			local backpackCount = fb:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			backpackCount:SetPoint("BOTTOMRIGHT", backpack, -1, 1)
			fb.freeCounts[0] = backpackCount

			f.BorealBagNoResults = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			f.BorealBagNoResults:SetPoint("TOPLEFT", f, 10, -32)
			f.BorealBagNoResults:SetText(ru and "Ничего не найдено" or "No items found")
			f.BorealBagNoResults:Hide()
			f.BorealBagSpace = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			f.BorealBagSpace:SetPoint("BOTTOMRIGHT", fb, "BOTTOMLEFT", -10, -2)
			f.BorealBagSpace:SetJustifyH("RIGHT")
			f.BorealBagCurrencies = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			f.BorealBagCurrencies:SetFont(bagTextFont, 13, "")
			f.BorealBagCurrencies:SetJustifyH("LEFT")
			f.BorealBagCurrencies:SetWordWrap(false)
		end
		fb.backpack:SetSize(size, size)
	elseif bag_bars == 1 or bankGrouped then
		fb:SetClampedToScreen(1)
		fb:SetTemplate("Transparent")

		local bsize = C.bag.button_size

		local w = 2 * 10
		w = w + ((#bsf - mult) * bsize) + ((#bsf - 1 - mult) * C.bag.button_space)

		fb:SetHeight(2 * 10 + bsize)
		fb:SetWidth(bankGrouped and w + bsize + C.bag.button_space or w)
		fb:Show()
	else
		fb:Hide()
	end

	local idx = grouped and 1 or 0
	for _, v in ipairs(bsf) do
		if (not type and v <= 4) or (type and v ~= -1) then
			local bsize = grouped and statusIconSize or C.bag.button_size
			local gap = grouped and statusIconGap or C.bag.button_space
			local b, isNew = self:BagFrameSlotNew(fb, v)
			local xoff = (grouped and 0 or 10) + idx * (bsize + gap)

			b.frame:ClearAllPoints()
			b.frame:SetPoint("LEFT", fb, "LEFT", xoff, 0)
			b.frame:SetSize(bsize, bsize)

			if grouped and not fb.freeCounts[v + 1] then
				local count = b.frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				count:SetPoint("BOTTOMRIGHT", -1, 1)
				fb.freeCounts[v + 1] = count
			end

			if isNew then
				local btns = self.buttons
				local bag = type and v or v + 1
				b.frame:HookScript("OnEnter", function()
					for _, entry in ipairs(btns) do
						entry.frame.searchOverlay:SetShown(entry.bag ~= bag)
					end
				end)
				b.frame:HookScript("OnLeave", function()
					for _, entry in ipairs(btns) do
						entry.frame.searchOverlay:Hide()
					end
				end)
			end

			if type then
				b.frame:SetScript("OnClick", TabOnClick)
			end
			if bankGrouped then
				b.frame:SetShown(C_Container.GetContainerNumSlots(v) > 0)
			end

			idx = idx + 1
		end
	end

	for _, i in ipairs(bs) do
		local x = C_Container.GetContainerNumSlots(i)
		if x > 0 then
			if not self.bags[i] then
				self.bags[i] = self:BagNew(i, slotParent)
			end

			slots = slots + C_Container.GetContainerNumSlots(i)
		end
		self.bags_num[i] = x
	end
	if not type then
		for _, entry in ipairs(self.buttons) do
			local capacity = self.bags_num[entry.bag]
			if entry.bag >= 0 and entry.bag <= Enum.BagIndex.ReagentBag and capacity and entry.slot > capacity then
				entry.frame:Hide()
			end
		end
	end
	if type and not bankGrouped then
		local first, second = _G[f:GetName().."Tab1"], _G[f:GetName().."Tab2"]
		local hasSecondPage = false
		for i = 4, #bsf do
			if C_Container.GetContainerNumSlots(bsf[i]) > 0 then hasSecondPage = true break end
		end
		first:SetShown(hasSecondPage)
		second:SetShown(hasSecondPage)
	end

	rows = floor(slots / cols)
	if (slots % cols) ~= 0 then
		rows = rows + 1
	end

	local width = cols * C.bag.button_size + (cols - 1) * C.bag.button_space + 20
	if bankGrouped then
		f:SetWidth(math.max(width + 27, 365, f.b_switch:GetWidth() + f.b_deposit:GetWidth() + 118))
		f:SetHeight(math.max(f:GetHeight(), 132))
	elseif grouped then
		f:SetWidth(math.max(width, 490))
	else
		f:SetWidth(width)
	end
	if not grouped and not bankGrouped then
		f:SetHeight(rows * C.bag.button_size + (rows - 1) * C.bag.button_space + off + 10 * 2)
	end

	local idx = 0
	for _, i in ipairs(bs) do
		local bag_cnt = C_Container.GetContainerNumSlots(i)
		local specialType = select(2, C_Container.GetContainerNumFreeSlots(i))
		if bag_cnt > 0 then
			self.bags[i] = self:BagNew(i, slotParent)
			local bagType = self.bags[i].bagType

			self.bags[i]:Show()
			for j = 1, bag_cnt do
				local b, isnew = self:SlotNew(i, j)
				local xoff
				local yoff
				local x = (idx % cols)
				local y = floor(idx / cols)

				if isnew then
					table.insert(self.buttons, idx + 1, b)
				end

				xoff = 10 + (x * C.bag.button_size) + (x * C.bag.button_space)
				yoff = off + 10 + (y * C.bag.button_size) + ((y - 1) * C.bag.button_space)
				yoff = yoff * -1

				if not grouped and not bankGrouped then
					b.frame:ClearAllPoints()
					b.frame:SetPoint("TOPLEFT", f, "TOPLEFT", xoff, yoff)
					if not type then b.frame:Show() end
				elseif isnew then
					b.categoryHidden = true
					b.frame:Hide()
				end
				b.frame:SetSize(C.bag.button_size, C.bag.button_size)
				b.frame.lock = false
				b.frame:SetAlpha(1)

				if bagType == ST_FISHBAG then
					b.frame:SetBackdropBorderColor(1, 0, 0)	-- Tackle
					b.frame.lock = true
				elseif bagType == ST_SPECIAL then
					if specialType == 0x0008 then			-- Leatherworking
						b.frame:SetBackdropBorderColor(0.8, 0.7, 0.3)
					elseif specialType == 0x0010 then		-- Inscription
						b.frame:SetBackdropBorderColor(0.3, 0.3, 0.8)
					elseif specialType == 0x0020 then		-- Herbs
						b.frame:SetBackdropBorderColor(0.3, 0.7, 0.3)
					elseif specialType == 0x0040 then		-- Enchanting
						b.frame:SetBackdropBorderColor(0.6, 0, 0.6)
					elseif specialType == 0x0080 then		-- Engineering
						b.frame:SetBackdropBorderColor(0.9, 0.4, 0.1)
					elseif specialType == 0x0200 then		-- Gems
						b.frame:SetBackdropBorderColor(0, 0.7, 0.8)
					elseif specialType == 0x0400 then		-- Mining
						b.frame:SetBackdropBorderColor(0.4, 0.3, 0.1)
					elseif specialType == 0x10000 then		-- Cooking
						b.frame:SetBackdropBorderColor(0.9, 0, 0.1)
					end
					b.frame.lock = true
				elseif i == 5 then 		-- Reagent
					b.frame:SetBackdropBorderColor(0.5, 0.25, 0.1)
					b.frame.lock = true
				end

				idx = idx + 1
			end
		end
	end
	if not type then
		self:LayoutBackpackCategories()
	elseif bankGrouped then
		self:LayoutBankCategories(f)
	end
end

function Stuffing:SetBagsForSorting(c)
	Stuffing_Open()

	self.sortBags = {}

	local cmd = ((c == nil or c == "") and {"d"} or {strsplit("/", c)})
	-- TODO: add check for tab?
	local targetBags = (self.bankFrame and self.bankFrame:IsShown()) and BAGS_BANK or (self.warbandFrame and self.warbandFrame:IsShown()) and BAGS_WARBAND or BAGS_BACKPACK

	for _, s in ipairs(cmd) do
		if s == "c" then
			self.sortBags = {}
		elseif s == "d" then
			for _, i in ipairs(targetBags) do
				if self.bags[i] and self.bags[i].bagType == ST_NORMAL then
					table.insert(self.sortBags, i)
				end
			end
		elseif s == "p" then
			for _, i in ipairs(targetBags) do
				if self.bags[i] and self.bags[i].bagType == ST_SPECIAL then
					table.insert(self.sortBags, i)
				end
			end
		else
			table.insert(self.sortBags, tonumber(s))
		end
	end
end

local function InBags(x)
	if not Stuffing.bags[x] then
		return false
	end

	for _, v in ipairs(Stuffing.sortBags) do
		if x == v then
			return true
		end
	end
	return false
end

local BS_bagGroups
local BS_itemSwapGrid

local function BS_clearData()
	BS_itemSwapGrid = {}
	BS_bagGroups = {}
end

function Stuffing:SortOnUpdate(elapsed)
	self.elapsed = (self.elapsed or 0) + elapsed

	if self.elapsed < 0.05 then
		return
	end

	self.elapsed = 0

	local changed = false
	local blocked = false

	for bagIndex in pairs(BS_itemSwapGrid) do
		for slotIndex in pairs(BS_itemSwapGrid[bagIndex]) do
			local destinationBag = BS_itemSwapGrid[bagIndex][slotIndex].destinationBag
			local destinationSlot = BS_itemSwapGrid[bagIndex][slotIndex].destinationSlot

			local _, _, locked1 = GetContainerItemInfo(bagIndex, slotIndex)
			local _, _, locked2 = GetContainerItemInfo(destinationBag, destinationSlot)

			if locked1 or locked2 then
				blocked = true
			elseif bagIndex ~= destinationBag or slotIndex ~= destinationSlot then
				C_Container.PickupContainerItem(bagIndex, slotIndex)
				C_Container.PickupContainerItem(destinationBag, destinationSlot)

				local tempItem = BS_itemSwapGrid[destinationBag][destinationSlot]
				BS_itemSwapGrid[destinationBag][destinationSlot] = BS_itemSwapGrid[bagIndex][slotIndex]
				BS_itemSwapGrid[bagIndex][slotIndex] = tempItem

				changed = true
				return
			end
		end
	end

	if not changed and not blocked then
		self:SetScript("OnUpdate", nil)
		BS_clearData()
	end
end

function Stuffing:SortBags()
	BS_clearData()

	local bagList
	if Stuffing.warbandFrame and Stuffing.warbandFrame:IsShown() then
		if self.frame.warband_first then
			bagList = {14, 13, 12}
		else
			bagList = {16, 15}
		end
	elseif Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then
		if self.frame.bank_first then
			bagList = {8, 7, 6}
		else
			bagList = {11, 10, 9}
		end
	else
		bagList = {4, 3, 2, 1, 0}
	end

	for _, slotNum in pairs(bagList) do
		if C_Container.GetContainerNumSlots(slotNum) > 0 then
			BS_itemSwapGrid[slotNum] = {}
			local family = select(2, C_Container.GetContainerNumFreeSlots(slotNum))
			if family then
				if family == 0 then family = "Default" end
				if not BS_bagGroups[family] then
					BS_bagGroups[family] = {}
					BS_bagGroups[family].bagSlotNumbers = {}
				end
				table.insert(BS_bagGroups[family].bagSlotNumbers, slotNum)
			end
		end
	end

	for _, group in pairs(BS_bagGroups) do
		group.itemList = {}
		for _, bagSlot in pairs(group.bagSlotNumbers) do
			for itemSlot = 1, C_Container.GetContainerNumSlots(bagSlot) do
				local itemLink = C_Container.GetContainerItemLink(bagSlot, itemSlot)
				if itemLink ~= nil then
					local newItem = {}

					local n, _, q, iL, rL, c1, c2, _, Sl, _, _, classID = C_Item.GetItemInfo(itemLink)
					local p = 1
					-- Hearthstone
					if n == C_Item.GetItemInfo(6948) or n == C_Item.GetItemInfo(110560) or n == C_Item.GetItemInfo(140192) then
						p = 99
					elseif n == C_Item.GetItemInfo(141605) then -- Flight Master's Whistle
						p = 98
					elseif n == C_Item.GetItemInfo(128353) then -- Admiral's Compass
						p = 97
					end
					-- Fix for battle pets
					if not n then
						n = itemLink
						q = select(4, GetContainerItemInfo(bagSlot, itemSlot))
						iL = 1
						rL = 1
						c1 = "Pet"
						c2 = "Pet"
						Sl = ""
					end

					-- Keystone
					local ks = strmatch(itemLink, "keystone:(%d+)")
					if ks then
						p = 10
					end

					if classID == 0 then	-- Consumable
						p = 9
					elseif classID == 2 or classID == 4 then	-- Weapon and Armor
						p = 8
					end

					newItem.sort = p..q..c1..c2..rL..n..iL..Sl

					tinsert(group.itemList, newItem)

					BS_itemSwapGrid[bagSlot][itemSlot] = newItem
					newItem.startBag = bagSlot
					newItem.startSlot = itemSlot
				end
			end
		end

		table.sort(group.itemList, function(a, b)
			return a.sort > b.sort
		end)

		for index, item in pairs(group.itemList) do
			local gridSlot = index
			for _, bagSlotNumber in pairs(group.bagSlotNumbers) do
				if gridSlot <= C_Container.GetContainerNumSlots(bagSlotNumber) then
					BS_itemSwapGrid[item.startBag][item.startSlot].destinationBag = bagSlotNumber
					BS_itemSwapGrid[item.startBag][item.startSlot].destinationSlot = C_Container.GetContainerNumSlots(bagSlotNumber) - gridSlot + 1
					break
				else
					gridSlot = gridSlot - C_Container.GetContainerNumSlots(bagSlotNumber)
				end
			end
		end
	end

	self:SetScript("OnUpdate", Stuffing.SortOnUpdate)
end

function Stuffing:RestackOnUpdate(e)
	if not self.elapsed then
		self.elapsed = 0
	end

	self.elapsed = self.elapsed + e

	if self.elapsed < 0.1 then return end

	self.elapsed = 0
	self:Restack()
end

function Stuffing:Restack()
	local st = {}
	local did_restack = false

	if not (Stuffing.bankFrame and Stuffing.bankFrame:IsShown()) then
		Stuffing_Open()
	end

	for _, v in pairs(self.buttons) do
		if InBags(v.bag) then
			local _, cnt, _, _, _, _, clink = GetContainerItemInfo(v.bag, v.slot)
			if clink then
				local n, _, _, _, _, _, _, s = C_Item.GetItemInfo(clink)

				if n and cnt ~= s then
					if not st[clink] then
						st[clink] = {{item = v, size = cnt, max = s}}
					else
						table.insert(st[clink], {item = v, size = cnt, max = s})
					end
				end
			end
		end
	end
	for _, v in pairs(st) do
		if #v > 1 then
			for j = 2, #v, 2 do
				local a, b = v[j - 1], v[j]
				local _, _, l1 = GetContainerItemInfo(a.item.bag, a.item.slot)
				local _, _, l2 = GetContainerItemInfo(b.item.bag, b.item.slot)

				if l1 or l2 then
					did_restack = true
				else
					C_Container.PickupContainerItem(a.item.bag, a.item.slot)
					C_Container.PickupContainerItem(b.item.bag, b.item.slot)
					did_restack = true
				end
			end
		end
	end

	if did_restack then
		self:SetScript("OnUpdate", Stuffing.RestackOnUpdate)
	else
		self:SetScript("OnUpdate", nil)
	end
end

function Stuffing.Menu(self, level)
	if not level then return end

	local info = self.info

	wipe(info)

	if level ~= 1 then return end

	wipe(info)
	info.text = BAG_FILTER_CLEANUP.." Blizzard"
	info.notCheckable = 1
	info.func = function()
		if Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then
			C_Container.SortBankBags()
		elseif Stuffing.warbandFrame and Stuffing.warbandFrame:IsShown() then
			C_Container.SortAccountBankBags()
		else
			C_Container.SortBags()
		end
	end
	UIDropDownMenu_AddButton(info, level)

	wipe(info)
	info.text = BAG_FILTER_CLEANUP
	info.notCheckable = 1
	info.func = function()
		if InCombatLockdown() then
			print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		end
		Stuffing:SortBags()
	end
	UIDropDownMenu_AddButton(info, level)

	wipe(info)
	info.text = L_BAG_STACK_MENU
	info.notCheckable = 1
	info.func = function()
		if InCombatLockdown() then
			print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		end
		Stuffing:SetBagsForSorting("d")
		Stuffing:Restack()
	end
	UIDropDownMenu_AddButton(info, level)

	-- TODO: need more testing
	-- wipe(info)
	-- info.text = HOUSING_DECOR_STORAGE_ITEM_DESTROY
	-- info.notCheckable = 1
	-- info.func = function()
		-- if InCombatLockdown() then
			-- print("|cffffff00"..ERR_NOT_IN_COMBAT.."|r") return
		-- end
		-- SlashCmdList.CHEAPDESTROY()
	-- end
	-- UIDropDownMenu_AddButton(info, level)

	if not C.bag.categories then
		wipe(info)
		info.text = L_BAG_SHOW_BAGS
		info.checked = function()
			return bag_bars == 1
		end

		info.func = function()
			if bag_bars == 1 then
				bag_bars = 0
			else
				bag_bars = 1
			end
			Stuffing:Layout()
			if Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then
				Stuffing:Layout("bank")
			elseif Stuffing.warbandFrame and Stuffing.warbandFrame:IsShown() then
				Stuffing:Layout("warband")
			end
		end
		UIDropDownMenu_AddButton(info, level)
	end

	for _, setting in ipairs({
		{"auto_repair", L_STATS_AUTO_REPAIR},
		{"auto_sell_junk", ru and "Автопродажа мусора" or "Auto-sell junk"},
	}) do
		local option = setting[1]
		wipe(info)
		info.text = setting[2]
		info.checked = function() return C.automation[option] end
		info.keepShownOnClick = true
		info.func = function() T.SetMerchantAutomation(option, not C.automation[option]) end
		UIDropDownMenu_AddButton(info, level)
	end

	wipe(info)
	info.disabled = nil
	info.notCheckable = 1
	info.text = CLOSE
	info.func = self.HideMenu
	info.tooltipTitle = CLOSE
	UIDropDownMenu_AddButton(info, level)
end

function Stuffing:ADDON_LOADED(addon)
	if addon == "Blizzard_GuildBankUI" then self:InitGuildBankCategories() end
	if addon ~= "BorealUI" then return nil end
	if C_AddOns.IsAddOnLoaded("Blizzard_GuildBankUI") then self:InitGuildBankCategories() end

	self:RegisterEvent("BAG_UPDATE")
	self:RegisterEvent("ITEM_LOCK_CHANGED")
	self:RegisterEvent("BANKFRAME_OPENED")
	self:RegisterEvent("BANKFRAME_CLOSED")
	self:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_SHOW")
	self:RegisterEvent("PLAYER_INTERACTION_MANAGER_FRAME_HIDE")
	self:RegisterEvent("PLAYERBANKSLOTS_CHANGED")
	self:RegisterEvent("BAG_CLOSED")
	self:RegisterEvent("BAG_UPDATE_COOLDOWN")
	self:RegisterEvent("BAG_CONTAINER_UPDATE")
	self:RegisterEvent("BAG_UPDATE_DELAYED")
	if C.bag.categories then
		self:RegisterEvent("MERCHANT_CLOSED")
		self:RegisterEvent("UI_ERROR_MESSAGE")
		self:RegisterEvent("CURRENCY_DISPLAY_UPDATE")
	end
	if C.bag.categories or C.bag.ilvl then self:RegisterEvent("GET_ITEM_INFO_RECEIVED") end
	self:RegisterEvent("PLAYER_REGEN_ENABLED")

	self:InitBags()

	tinsert(UISpecialFrames, "StuffingFrameBags")

	ToggleBackpack = Stuffing_Toggle
	ToggleBag = Stuffing_Toggle
	ToggleAllBags = Stuffing_Toggle
	OpenAllBags = Stuffing_Open
	OpenBackpack = Stuffing_Open

	hooksecurefunc("CloseAllBags", Stuffing_Close)
	hooksecurefunc("CloseBackpack", Stuffing_Close)

	OpenAllBagsMatchingContext = function()
		local count = 0
		for i = 0, NUM_BAG_FRAMES do
			if ItemButtonUtil.GetItemContextMatchResultForContainer(i) == ItemButtonUtil.ItemContextMatchResult.Match then
				Stuffing_Open()
				count = count + 1
			end
		end
		return count
	end

	-- Keep the native bank available for purchases that require a real click.
	nativeBankScale, nativeBankAlpha = BankFrame:GetScale(), BankFrame:GetAlpha()
	BankFrame:SetScale(0.0001)
	BankFrame:SetAlpha(0)
end

function Stuffing:PLAYER_ENTERING_WORLD()
	Stuffing:UnregisterEvent("PLAYER_ENTERING_WORLD")
	ToggleBackpack()
	ToggleBackpack()
end

function Stuffing:PLAYERBANKSLOTS_CHANGED()
	if self.bankFrame and self.bankFrame:IsShown() then
		self:BagSlotUpdate(-1)
	end
end

local function UpdateTab(id)
	if Stuffing.bankFrame and Stuffing.bankFrame:IsShown() then
		if id > 8 and Stuffing.frame.bank_first then
			Stuffing:ToggleSlots("bank", true)
		elseif id < 9 and not Stuffing.frame.bank_first then
			Stuffing:ToggleSlots("bank", false)
		end
	end
end

function Stuffing:BAG_UPDATE(id)
	self:BagSlotUpdate(id)
	if not C.bag.categories then UpdateTab(id) end -- prevent changing grid page
end

function Stuffing:BAG_UPDATE_DELAYED()
	if C.bag.categories then
		local frame, bank = self.bankFrame, "bank"
		if self.warbandFrame and self.warbandFrame:IsShown() then
			frame, bank = self.warbandFrame, "warband"
		end
		if frame and frame:IsShown() and frame.categoryView then
			for _, bag in ipairs(frame.categoryView.bags) do
				if self.bags_num[bag] ~= C_Container.GetContainerNumSlots(bag) then
					self:Layout(bank)
					for _, bankBag in ipairs(frame.categoryView.bags) do self:BagSlotUpdate(bankBag) end
					break
				end
			end
		end
	end
	for _, i in ipairs(BAGS_BACKPACK) do
		local numSlots = C_Container.GetContainerNumSlots(i)
		if self.bags_num[i] and self.bags_num[i] ~= numSlots then
			self:Layout()
			return
		end
	end
	self:LayoutBackpackCategories()
end

function Stuffing:CURRENCY_DISPLAY_UPDATE()
	self:LayoutBackpackCategories()
end

function Stuffing:GET_ITEM_INFO_RECEIVED(itemID, success)
	if not canaccessvalue(itemID) or not itemID or not canaccessvalue(success) then return end
	if self.itemLevelPending and self.itemLevelPending[itemID] then
		C_Timer.After(0, function()
			if success then
				for _, entry in ipairs(self.buttons) do
					local currentID = C_Container.GetContainerItemID(entry.bag, entry.slot)
					if canaccessvalue(currentID) and currentID == itemID then self:SlotUpdate(entry) end
				end
			end
			self.itemLevelPending[itemID] = nil
		end)
	end
	if not success or not self.categoryItemsPending or not self.categoryItemsPending[itemID] then return end
	self.categoryItemsPending[itemID] = nil
	if self.categoryRefreshPending then return end
	self.categoryRefreshPending = true
	C_Timer.After(0, function()
		self.categoryRefreshPending = nil
		self:LayoutBackpackCategories()
	end)
end

function Stuffing:PLAYER_REGEN_ENABLED()
	self:InitGuildBankCategories()
	self:LayoutBackpackCategories()
end

function Stuffing:ITEM_LOCK_CHANGED(bag, slot)
	if slot == nil then return end
	for _, v in ipairs(self.buttons) do
		if v.bag == bag and v.slot == slot then
			self:SlotUpdate(v)
			break
		end
	end
end

function Stuffing:BANKFRAME_OPENED()
	if not self.bankFrame then
		self:InitBank()
	end

	self:Layout("bank")
	for _, x in ipairs(BAGS_BANK) do
		self:BagSlotUpdate(x)
	end

	self.bankFrame:Show()
	Stuffing_Open()

	self:Layout("warband")
	for _, x in ipairs(BAGS_WARBAND) do
		self:BagSlotUpdate(x)
	end

	-- Reset selected tab
	if C.bag.categories then
		self:LayoutBankCategories(self.bankFrame)
	else
		Stuffing:ToggleSlots("bank", true)
		Stuffing:ToggleSlots("warband", true)
	end

	-- If open via Warband Bank Distance Inhibitor
	if not C_Bank.CanViewBank(Enum.BankType.Character) and C_Bank.CanViewBank(Enum.BankType.Account) then
		StuffingSwitchButtonBank:Click()
	end
end

function Stuffing:BANKFRAME_CLOSED()
	if nativeBankActive then
		nativeBankActive = nil
		BankFrame:SetScale(0.0001)
		BankFrame:SetAlpha(0)
		return
	end
	if self.warbandFrame then
		self.warbandFrame:Hide()
	end
	if self.bankFrame then
		self.bankFrame:Hide()
	end
	BankPanel:Hide() -- fix taint UseContainerItem() after close bank
end

function Stuffing:PLAYER_INTERACTION_MANAGER_FRAME_SHOW(...)
	local type = ...
	if type == 10 then	-- Guild bank
		self:InitGuildBankCategories()
		Stuffing_Open()
	elseif type == 40 then	-- ScrappingMachine
		for i = 0, #BAGS_BACKPACK - 1 do
			Stuffing:BAG_UPDATE(i)
		end
	end
end

function Stuffing:PLAYER_INTERACTION_MANAGER_FRAME_HIDE(...)
	local type = ...
	if type == 10 then	-- Guild bank
		Stuffing_Close()
	end
end

function Stuffing:BAG_CLOSED(id)
	local b = self.bags[id]
	if b then
		self.bags[id] = nil
		b:Hide()
		table.insert(trashBag, #trashBag + 1, b)
		self.bags_num[id] = -1
	end

	while true do
		local changed = false

		for i, v in ipairs(self.buttons) do
			if v.bag == id then
				v.frame:Hide()
				v.frame.lock = false

				table.insert(trashButton, #trashButton + 1, v.frame)
				table.remove(self.buttons, i)

				v = nil
				changed = true
			end
		end

		if not changed then
			break
		end
	end
	if id > 5 then
		Stuffing_Close() -- prevent graphical bug with empty slots
	end
end

function Stuffing:BAG_UPDATE_COOLDOWN()
	for _, v in pairs(self.buttons) do
		self:UpdateCooldowns(v)
	end
end

function Stuffing:BAG_CONTAINER_UPDATE()
	for _, v in ipairs(self.bagframe_buttons) do
		if v.frame and v.slot < 5 then -- exclude bank
			v.frame.ID = C_Container.ContainerIDToInventoryID(v.slot + 1)

			local slotLink = GetInventoryItemLink("player", v.frame.ID)
			v.frame:SetBackdropBorderColor(unpack(C.media.border_color))
			if slotLink then
				local _, _, quality = C_Item.GetItemInfo(slotLink)
				if quality and quality > 1 then
					local r, g, b = C_Item.GetItemQualityColor(quality)
					v.frame:SetBackdropBorderColor(r, g, b)
				end
			end

			local bag_tex = GetInventoryItemTexture("player", v.frame.ID)
			v.icon:SetTexture(bag_tex or emptyBagSlotTexture)
		end
	end
end

-- Kill Blizzard functions
LootWonAlertFrame_OnClick = T.dummy
LootUpgradeFrame_OnClick = T.dummy
LegendaryItemAlertFrame_OnClick = T.dummy
