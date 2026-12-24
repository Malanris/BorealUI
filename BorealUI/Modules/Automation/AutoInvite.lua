local T, C, L = unpack(BorealUI)

----------------------------------------------------------------------------------------
--	Accept invites from guild members or friend list(by ALZA)
----------------------------------------------------------------------------------------
if C.automation.accept_invite == true then
	local function CheckFriend(inviterGUID)
		if not canaccessvalue(inviterGUID) or type(inviterGUID) ~= "string" or not inviterGUID:match("^Player%-%d+%-%x+$") then
			return false
		end
		if C_BattleNet.GetAccountInfoByGUID(inviterGUID) or C_FriendList.IsFriend(inviterGUID) or IsGuildMember(inviterGUID) then
			return true
		end
	end

	local ai = CreateFrame("Frame")
	ai:RegisterEvent("PARTY_INVITE_REQUEST")
	ai:SetScript("OnEvent", function(_, _, name, _, _, _, _, _, previousGUIDSlot, inviterGUID)
		if QueueStatusButton:IsShown() or GetNumGroupMembers() > 0 then return end
		-- isCrossShard moved inviterGUID from the seventh event argument to the eighth.
		if CheckFriend(inviterGUID) or CheckFriend(previousGUIDSlot) then
			AcceptGroup()
			if canaccessvalue(name) and type(name) == "string" then
				RaidWarningUtil.AddMessage(L_INFO_INVITE..name, {r = 0.41, g = 0.8, b = 0.94}, 3)
				print("|cffffff00"..L_INFO_INVITE..name..".|r")
			end
			for i = 1, 4 do
				local frame = _G["StaticPopup"..i]
				if frame:IsVisible() and frame.which == "PARTY_INVITE" then
					frame.inviteAccepted = 1
					StaticPopup_Hide("PARTY_INVITE")
					return
				elseif frame:IsVisible() and frame.which == "PARTY_INVITE_XREALM" then
					frame.inviteAccepted = 1
					StaticPopup_Hide("PARTY_INVITE_XREALM")
					return
				end
			end
		end
	end)
end

----------------------------------------------------------------------------------------
--	Auto invite by whisper(by Tukz)
----------------------------------------------------------------------------------------
local autoinvite = CreateFrame("Frame")
autoinvite:RegisterEvent("CHAT_MSG_WHISPER")
autoinvite:RegisterEvent("CHAT_MSG_BN_WHISPER")
autoinvite:SetScript("OnEvent", function(_, event, message, sender, ...)
	if not C.automation.whisper_invite or not canaccessvalue(message) or not message then return end
	if QueueStatusButton:IsShown() then return end
	if IsInGroup() and not UnitIsGroupLeader("player") and not UnitIsGroupAssistant("player") then return end

	local word = message:match("^%s*(%S+)%s*$")
	if not word then return end
	word = word:lower()

	for keyword in C.automation.invite_keyword:gmatch("%S+") do
		if word == keyword:lower() then
			if event == "CHAT_MSG_WHISPER" then
				if canaccessvalue(sender) and sender then
					C_PartyInfo.InviteUnit(sender)
				end
			else
				local accountID = select(11, ...)
				if not canaccessvalue(accountID) or not accountID then return end
				local account = C_BattleNet.GetAccountInfoByID(accountID)
				local gameAccount = account and account.gameAccountInfo
				if gameAccount and gameAccount.gameAccountID then
					C_BattleNet.InviteFriend(gameAccount.gameAccountID)
				end
			end
			return
		end
	end
end)
