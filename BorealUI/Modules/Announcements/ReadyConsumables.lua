local T, C = unpack(BorealUI)

local checks = {
	{key = "ready_flask", text = L_READY_FLASK, buffs = "Flask"},
	{key = "ready_food", text = L_READY_FOOD, buffs = "Food"},
	{key = "ready_rune", text = L_READY_RUNE, spell = 1264426},
}

local panel = CreateFrame("Frame", nil, UIParent, "BackdropTemplate")
panel:SetTemplate("Overlay")
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetWidth(234)
panel:Hide()

local header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
header:SetPoint("TOPLEFT", 12, -10)
header:SetText(READY_CHECK)
for _, check in ipairs(checks) do
	local line = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	line:SetPoint("LEFT", 12, 0)
	line:SetPoint("RIGHT", -12, 0)
	line:SetJustifyH("LEFT")
	check.line = line
end

local function Update()
	local byName, byID = {}, {}
	local unavailable = false
	AuraUtil.ForEachAura("player", "HELPFUL", nil, function(aura)
		local name, id, expiration = aura.name, aura.spellId, aura.expirationTime
		if not canaccessvalue(name) or not canaccessvalue(id) then
			unavailable = true
			return
		end
		local value = canaccessvalue(expiration) and expiration or true
		if name then byName[name] = value end
		if id then byID[id] = value end
	end, true)

	local y, now = 30, GetTime()
	for _, check in ipairs(checks) do
		local line = check.line
		line:SetShown(C.announcements[check.key])
		if C.announcements[check.key] then
			local expiration = check.spell and byID[check.spell]
			if check.buffs then
				for _, buff in ipairs(T.ReminderBuffs and T.ReminderBuffs[check.buffs] or {}) do
					expiration = byID[buff[3]] or byName[buff[1]]
					if expiration then break end
				end
			end
			local status = "|cff76dd83"..OKAY
			if not expiration then
				status = unavailable and "|cffaaaaaa"..L_READY_UNKNOWN or "|cffff6666"..L_READY_MISSING
			elseif expiration == true then
				status = "|cffaaaaaa"..L_READY_UNKNOWN
			elseif expiration > 0 and expiration - now <= 600 then
				status = "|cffffbb55"..L_READY_EXPIRING:format(math.max(1, math.ceil((expiration - now) / 60)))
			end
			line:SetPoint("TOP", panel, "TOP", 0, -y)
			line:SetText(check.text.."  ·  "..status.."|r")
			y = y + 16
		end
	end
	panel:SetHeight(y + 6)
end

local events = CreateFrame("Frame")
events:RegisterEvent("READY_CHECK")
events:RegisterEvent("READY_CHECK_FINISHED")
events:RegisterEvent("READY_CHECK_CONFIRM")
events:RegisterUnitEvent("UNIT_AURA", "player")
local active = false
events:SetScript("OnEvent", function(_, event, unit)
	if event == "READY_CHECK" then
		active = true
		if not (C.announcements.ready_flask or C.announcements.ready_food or C.announcements.ready_rune) then return end
		C_Timer.After(0, function()
			if not active then return end
			local popup = StaticPopup_FindVisible("READY_CHECK")
			panel:ClearAllPoints()
			if popup then
				panel:SetPoint("TOP", popup, "BOTTOM", 0, -6)
			else
				panel:SetPoint("CENTER", UIParent, "CENTER", 0, 142)
			end
			Update()
			panel:Show()
		end)
	elseif event == "READY_CHECK_FINISHED" or (event == "READY_CHECK_CONFIRM" and unit == "player") then
		active = false
		panel:Hide()
	elseif event == "UNIT_AURA" and panel:IsShown() then
		Update()
	end
end)
