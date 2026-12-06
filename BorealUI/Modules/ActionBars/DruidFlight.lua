local T, C = unpack(BorealUI)
if (not T.blizzardStyle and not C.actionbar.enable) or not C.automation.druid_flight_button or T.class ~= "DRUID" then return end

local travelSpellID = 783
local groundTravelFormID = 3
local initializer = CreateFrame("Frame")
initializer:RegisterEvent("PLAYER_LOGIN")
initializer:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	local spellName = C_Spell.GetSpellName(travelSpellID)
	if not spellName then return end

	local button = CreateFrame("Button", "BorealUIDruidFlightButton", UIParent, "SecureActionButtonTemplate,SecureHandlerStateTemplate")
	button:Hide()
	button:SetPoint("BOTTOMRIGHT", ExtraButtonAnchor or ExtraAbilityContainer or UIParent, "TOPRIGHT", 0, 6)
	button:SetSize(34, 34)
	button:SetTemplate("Transparent")
	button:SetBackdropBorderColor(unpack(C.media.classborder_color))
	button:StyleButton(nil, 1)
	button:RegisterForClicks("LeftButtonUp")
	button:SetAttribute("useOnKeyDown", false)
	button:SetAttribute("type", "macro")

	local icon = button:CreateTexture(nil, "ARTWORK")
	icon:SetPoint("TOPLEFT", 2, -2)
	icon:SetPoint("BOTTOMRIGHT", -2, 2)
	icon:SetTexture(C_Spell.GetSpellTexture(33943) or C_Spell.GetSpellTexture(travelSpellID))
	icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	local binding = button:CreateFontString(nil, "OVERLAY")
	binding:SetPoint("TOPRIGHT", -1, -1)
	binding:SetFont(T.blizzardStyle and GameFontHighlightSmall:GetFont() or C.font.action_bars_font, C.font.action_bars_font_size, "OUTLINE")
	binding:SetText("M3")

	-- Release the temporary mouse binding even if combat begins before the next update.
	button:SetAttribute("_onstate-blocked", [[
		if newstate == "yes" then
			self:ClearBindings()
			self:Hide()
		end
	]])
	RegisterStateDriver(button, "blocked", "[combat][petbattle][flying] yes; no")

	local function UpdateFlightButton()
		if InCombatLockdown() then return end

		local form = GetShapeshiftFormID()
		local shouldShow = canaccessvalue(form) and form == groundTravelFormID
			and IsOutdoors() and IsFlyableArea() and not IsFlying() and not IsSwimming()
			and not C_PetBattles.IsInBattle()

		if shouldShow and not button:IsShown() then
			local stance = GetShapeshiftForm(true)
			if not canaccessvalue(stance) or not stance or stance == 0 then return end

			local macro = "/stopmacro [combat][indoors][noflyable][flying][swimming][petbattle][noform:%d]\n/cancelform\n/cast !%s"
			button:SetAttribute("macrotext", macro:format(stance, spellName))
			SetOverrideBindingClick(button, false, "BUTTON3", button:GetName(), "LeftButton")
			button:Show()
		elseif not shouldShow and button:IsShown() then
			ClearOverrideBindings(button)
			button:Hide()
		end
	end

	-- Flyability can change within a zone without a shapeshift event.
	UpdateFlightButton()
	C_Timer.NewTicker(0.2, UpdateFlightButton)
end)
