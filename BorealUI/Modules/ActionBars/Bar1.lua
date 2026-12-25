local T, C, L = unpack(BorealUI)
if T.blizzardStyle then return end
if C.actionbar.enable ~= true then return end

----------------------------------------------------------------------------------------
--	ActionBar(by Tukz)
----------------------------------------------------------------------------------------
local bar = CreateFrame("Frame", "Bar1Holder", ActionBarAnchor, "SecureHandlerStateTemplate")
if C.actionbar.editor then
	local NumRow = ceil(C.actionbar.bar1_num / C.actionbar.bar1_row)
	bar:SetWidth((C.actionbar.bar1_size * C.actionbar.bar1_row) + (C.actionbar.button_space * (C.actionbar.bar1_row - 1)))
	bar:SetHeight((C.actionbar.bar1_size * NumRow) + (C.actionbar.button_space * (NumRow - 1)))
	bar:SetPoint("BOTTOMLEFT", ActionBarAnchor, 0, 0)
else
	bar:SetAllPoints(ActionBarAnchor)
end

-- Use WoW's secure page controls so keybinds and the bar state driver stay in sync.
local pager = CreateFrame("Frame", nil, bar)
if T.referenceLayout then pager:Hide() end
pager:SetSize(15, 34)
pager:SetPoint("RIGHT", ActionButton1, "LEFT", -5, 0)

local pageNumber = pager:CreateFontString(nil, "OVERLAY")
pageNumber:SetPoint("CENTER")
pageNumber:SetFont(C.media.pixel_font, C.media.pixel_font_size, C.media.pixel_font_style)

local function UpdatePageNumber()
	pageNumber:SetText(C_ActionBar.GetActionBarPage())
end
pager:RegisterEvent("PLAYER_LOGIN")
pager:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
pager:SetScript("OnEvent", UpdatePageNumber)

local function CreatePageButton(point, action, rotation)
	local button = CreateFrame("Button", nil, pager, "SecureActionButtonTemplate")
	button:SetSize(15, 11)
	button:SetPoint(point, pager, point)
	button:RegisterForClicks("LeftButtonUp")
	button:SetAttribute("useOnKeyDown", false)
	button:SetAttribute("type", "actionbar")
	button:SetAttribute("action", action)
	button:SetTemplate("Transparent")
	button:SetBackdropBorderColor(unpack(C.media.classborder_color))
	button:StyleButton(nil, 1)

	local arrow = button:CreateTexture(nil, "OVERLAY")
	arrow:SetPoint("CENTER")
	arrow:SetSize(10, 10)
	arrow:SetTexture("Interface\\OPTIONSFRAME\\VoiceChat-Play")
	arrow:SetRotation(rotation)
end

CreatePageButton("TOP", "increment", math.pi / 2)
CreatePageButton("BOTTOM", "decrement", -math.pi / 2)

local Page = {
	["DRUID"] = "[bonusbar:1,nostealth] 7; [bonusbar:1,stealth] 8; [bonusbar:2] 8; [bonusbar:3] 9; [bonusbar:4] 10;",
	["EVOKER"] = "[bonusbar:1] 7;",
	["ROGUE"] = "[bonusbar:1] 7;",
	["DEFAULT"] = "[vehicleui] vehicle; [overridebar] override; [shapeshift] temporary; [possessbar] possess; [bonusbar:5] bonus; [bar:2] 2; [bar:3] 3; [bar:4] 4; [bar:5] 5; [bar:6] 6;",
}

local function GetBar()
	local condition = Page["DEFAULT"]
	local class = T.class
	local page = Page[class]
	if page then
		condition = condition.." "..page
	end
	condition = condition.." 1"
	return condition
end

local refreshQueued
local normalCountdownMinimum = {}
local function RefreshActionButtons()
	refreshQueued = nil
	local hasVehicleBar = C_ActionBar.HasVehicleActionBar()
	local hasPossessBar = C_ActionBar.IsPossessBarVisible()
	local hasSpecialBar = hasVehicleBar or hasPossessBar
		or C_ActionBar.HasOverrideActionBar() or C_ActionBar.HasTempShapeshiftActionBar()
	local alpha = 1
	if hasVehicleBar or hasPossessBar or ActionBarController_GetCurrentActionBarState() == LE_ACTIONBAR_STATE_OVERRIDE then
		alpha = 0
	end

	for i = 1, 12 do
		local button = _G["ActionButton"..i]
		local cooldown = button.cooldown
		if hasSpecialBar then
			if normalCountdownMinimum[i] == nil then
				normalCountdownMinimum[i] = cooldown:GetMinimumCountdownDuration()
			end
			cooldown:SetMinimumCountdownDuration(0)
			cooldown:SetHideCountdownNumbers(false)
		elseif normalCountdownMinimum[i] ~= nil then
			cooldown:SetMinimumCountdownDuration(normalCountdownMinimum[i])
			normalCountdownMinimum[i] = nil
			ActionButton_UpdateCooldownNumberHidden(button)
		end

		-- Refresh quest icons without invoking Blizzard's protected cooldown update.
		local action = button.action
		if hasSpecialBar and canaccessvalue(action) and type(action) == "number" and action >= 120 then
			local texture = C_ActionBar.GetActionTexture(action)
			if canaccessvalue(texture) then
				button.icon:SetTexture(texture)
				button.icon:SetShown(texture ~= nil)
			end
		end
		button:GetCheckedTexture():SetAlpha(alpha)
	end
end

bar:RegisterEvent("PLAYER_LOGIN")
bar:RegisterEvent("UPDATE_VEHICLE_ACTIONBAR")
bar:RegisterEvent("UPDATE_OVERRIDE_ACTIONBAR")
bar:RegisterEvent("UPDATE_POSSESS_BAR")
bar:RegisterEvent("UPDATE_BONUS_ACTIONBAR")
bar:RegisterEvent("PLAYER_MOUNT_DISPLAY_CHANGED")
bar:RegisterEvent("PLAYER_REGEN_ENABLED")
bar:SetScript("OnEvent", function(self, event)
	if event == "PLAYER_LOGIN" then
		T.CheckBarActions("BeforeBar1")
		local NumPerRows = C.actionbar.bar1_row
		local NextRowButtonAnchor = _G["ActionButton1"]
		for i = 1, 12 do
			local b = _G["ActionButton"..i]
			b:SetSize(C.actionbar.button_size, C.actionbar.button_size)
			b:ClearAllPoints()
			if T.elvGrid then
				T.elvGrid.Place(b, i, 1, bar)
			elseif C.actionbar.editor then
				if i <= C.actionbar.bar1_num then
					if i == 1 then
						b:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
					elseif i == NumPerRows + 1 then
						b:SetPoint("TOPLEFT", NextRowButtonAnchor, "BOTTOMLEFT", 0, -C.actionbar.button_space)

						NumPerRows = NumPerRows + C.actionbar.bar1_row
						NextRowButtonAnchor = _G["ActionButton"..i]
					else
						b:SetPoint("LEFT", _G["ActionButton"..i-1], "RIGHT", T.Scale(C.actionbar.button_space), 0)
					end
				else
					b:SetPoint("TOP", UIParent, "TOP", 0, 200)
				end
			else
				if i == 1 then
					b:SetPoint("BOTTOMLEFT", Bar1Holder, 0, 0)
				else
					local previous = _G["ActionButton"..i-1]
					b:SetPoint("LEFT", previous, "RIGHT", T.Scale(C.actionbar.button_space), 0)
				end
			end

			self:SetFrameRef("ActionButton"..i, b)
			b:SetParent(Bar1Holder)
		end

		T.CheckBarActions("Bar1Parent")
		self:Execute([[
			buttons = table.new()
			initialPage = true
			for i = 1, 12 do
				table.insert(buttons, self:GetFrameRef("ActionButton"..i))
			end
		]])

		self:SetAttribute("_onstate-page", [[
			local page = tonumber(newstate)
			if not page then
				-- Quest forms and vehicles use the active page supplied by the client.
				if HasVehicleActionBar() then
					page = GetVehicleBarIndex()
				elseif HasOverrideActionBar() then
					page = GetOverrideBarIndex()
				elseif HasTempShapeshiftActionBar() then
					page = GetTempShapeshiftBarIndex()
				elseif HasBonusActionBar() then
					page = GetBonusBarIndex()
				elseif newstate == "possess" then
					page = GetVehicleBarIndex()
				else
					page = GetActionBarPage()
				end
			end
			for _, button in ipairs(buttons) do
				-- Native player pages already fall back to GetActionBarPage.
				-- Don't trigger OnAttributeChanged for an unchanged slot on login.
				local old = button:GetAttribute("actionpage")
				if old ~= page and not (initialPage and old == nil and page == 1) then
					button:SetAttribute("actionpage", page)
				end
			end
			initialPage = false
		]])

		RegisterStateDriver(self, "page", GetBar())
		T.CheckBarActions("Bar1Driver")
		refreshQueued = true
		C_Timer.After(0, RefreshActionButtons)
	elseif not refreshQueued then
		-- Refresh from the secure button page after the action bar events settle.
		refreshQueued = true
		C_Timer.After(0, RefreshActionButtons)
	end
end)

-- Mouseover bar
if C.actionbar.bottombars_mouseover then
	SetupMouseOver("ActionButton", BottomBarMouseOver)
end

if C.actionbar.editor and C.actionbar.bar1_mouseover then
	SetupMouseOver("ActionButton", Bar1MouseOver, bar)
end
