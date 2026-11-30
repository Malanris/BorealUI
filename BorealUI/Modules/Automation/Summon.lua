local _, C = unpack(BorealUI)
if C.automation.summon ~= true then return end

local dialog = "BOREALUI_CANCEL_AUTO_SUMMON"
local delay = 10
local timer

local function CancelAutoSummon()
	if timer then
		timer:Cancel()
		timer = nil
	end
	StaticPopup_Hide(dialog)
end

local function CanAcceptSummon()
	return not UnitAffectingCombat("player") and not UnitIsDeadOrGhost("player") and PlayerCanTeleport()
end

StaticPopupDialogs[dialog] = {
	text = LFG_LIST_AUTO_ACCEPT.." "..string.lower(SUMMONS),
	button1 = CANCEL,
	OnAccept = CancelAutoSummon,
	timeout = delay + 2,
}

local frame = CreateFrame("Frame")
frame:RegisterEvent("CONFIRM_SUMMON")
frame:RegisterEvent("CANCEL_SUMMON")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:SetScript("OnEvent", function(_, event)
	CancelAutoSummon()
	if event ~= "CONFIRM_SUMMON" or not CanAcceptSummon() then return end
	if not StaticPopup_Show(dialog) then return end

	timer = C_Timer.NewTimer(delay, function()
		timer = nil
		StaticPopup_Hide(dialog)
		if CanAcceptSummon() and C_SummonInfo.GetSummonConfirmTimeLeft() > 0 then
			C_SummonInfo.ConfirmSummon()
		end
	end)
end)
