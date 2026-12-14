local T, C, L = unpack(BorealUI)

----------------------------------------------------------------------------------------
--	First Time Launch and On Login file
----------------------------------------------------------------------------------------
local showLuaErrors = not C.general.hide_lua_errors
if GetCVarBool("scriptErrors") ~= showLuaErrors then
	SetCVar("scriptErrors", showLuaErrors and 1 or 0)
end

if not showLuaErrors then
	local luaErrorWarning = StaticPopupDialogs.TOO_MANY_LUA_ERRORS
	StaticPopup_AddShowCondition(function(dialogInfo)
		return dialogInfo ~= luaErrorWarning
	end)

	if C.general.show_borealui_lua_errors and ScriptErrorsFrame and ScriptErrorsFrame.DisplayMessageInternal then
		local function GetErrorAddon(text)
			if canaccessvalue(text) and type(text) == "string" then
				return text:match("Interface[/\\]AddOns[/\\]([^/\\]+)[/\\]")
			end
		end

		hooksecurefunc(ScriptErrorsFrame, "DisplayMessageInternal", function(frame, message, messageType, stack)
			if messageType ~= 0 or not canaccessvalue(message) or not canaccessvalue(stack) then return end

			local addon = GetErrorAddon(message) or GetErrorAddon(stack)
			if addon ~= "BorealUI" and addon ~= "BorealUI_Config" then return end

			-- Blizzard records errors even when scriptErrors is off.
			local index = frame.seen[string.format("%s\n%s", message, stack or "")]
			if index then
				frame:SetDisplayedIndex(index)
				frame:Show()
			end
		end)
	end
end

local function InstallUI()
	-- Don't need to set CVar multiple time
	SetCVar("screenshotQuality", 8)
	SetCVar("cameraDistanceMaxZoomFactor", 2.6)
	SetCVar("showTutorials", 0)
	SetCVar("gameTip", "0")
	SetCVar("UberTooltips", 1)
	SetCVar("chatMouseScroll", 1)
	SetCVar("removeChatDelay", 1)
	SetCVar("WholeChatWindowClickable", 0)
	SetCVar("WhisperMode", "inline")
	SetCVar("lootUnderMouse", 0)
	SetCVar("autoLootDefault", 1)
	SetCVar("RotateMinimap", 0)
	SetCVar("autoQuestProgress", 1)
	SetCVar("taintLog", 0)
	SetCVar("buffDurations", 1)
	SetCVar("autoOpenLootHistory", 0)
	SetCVar("lossOfControl", 0)
	SetCVar("nameplateShowAll", 1)
	SetCVar("nameplateShowSelf", 0)
	SetCVar("empowerTapControls", 1)

	-- Setting chat frames
	if C.chat.enable == true and not (C_AddOns.IsAddOnLoaded("Prat-3.0") or C_AddOns.IsAddOnLoaded("Chatter")) then
		for i = 1, Constants.ChatFrameConstants.MaxChatWindows do
			local frame = _G[format("ChatFrame%s", i)]
			local chatFrameId = frame:GetID()

			frame:SetSize(C.chat.width, C.chat.height)

			-- Default width and height of chats
			SetChatWindowSavedDimensions(chatFrameId, T.Scale(C.chat.width), T.Scale(C.chat.height))

			-- Move general chat to bottom left
			if i == 1 then
				frame:ClearAllPoints()
				frame:SetPoint(unpack(C.position.chat))
			end

			-- Save new default position and dimension
			FCF_SavePositionAndDimensions(frame)

			-- Rename general and combat log tabs
			if i == 1 then FCF_SetWindowName(frame, GENERAL) end
			if i == 2 then FCF_SetWindowName(frame, GUILD_BANK_LOG) end

			-- Lock them if unlocked
			if not frame.isLocked then FCF_SetLocked(frame, 1) end
		end

		-- Enable classcolor automatically on login and on each character without doing /configure each time
		ToggleChatColorNamesByClassGroup(true, "SAY")
		ToggleChatColorNamesByClassGroup(true, "EMOTE")
		ToggleChatColorNamesByClassGroup(true, "YELL")
		ToggleChatColorNamesByClassGroup(true, "GUILD")
		ToggleChatColorNamesByClassGroup(true, "OFFICER")
		ToggleChatColorNamesByClassGroup(true, "GUILD_ACHIEVEMENT")
		ToggleChatColorNamesByClassGroup(true, "ACHIEVEMENT")
		ToggleChatColorNamesByClassGroup(true, "WHISPER")
		ToggleChatColorNamesByClassGroup(true, "PARTY")
		ToggleChatColorNamesByClassGroup(true, "PARTY_LEADER")
		ToggleChatColorNamesByClassGroup(true, "RAID")
		ToggleChatColorNamesByClassGroup(true, "RAID_LEADER")
		ToggleChatColorNamesByClassGroup(true, "RAID_WARNING")
		ToggleChatColorNamesByClassGroup(true, "INSTANCE_CHAT")
		ToggleChatColorNamesByClassGroup(true, "INSTANCE_CHAT_LEADER")
		ToggleChatColorNamesByClassGroup(true, "CHANNEL1")
		ToggleChatColorNamesByClassGroup(true, "CHANNEL2")
		ToggleChatColorNamesByClassGroup(true, "CHANNEL3")
		ToggleChatColorNamesByClassGroup(true, "CHANNEL4")
		ToggleChatColorNamesByClassGroup(true, "CHANNEL5")
	end

	-- Reset saved variables on char
	BorealUISettingsPerChar = {}

	BorealUISettingsPerChar.Install = true
	BorealUISettingsPerChar.FogOfWar = true
	BorealUISettingsPerChar.Coords = true
	BorealUISettingsPerChar.Archaeology = false
	BorealUISettingsPerChar.BarsLocked = false
	BorealUISettingsPerChar.SplitBars = true
	BorealUISettingsPerChar.RightBars = C.actionbar.rightbars
	BorealUISettingsPerChar.BottomBars = C.actionbar.bottombars

	if C_ClassTrial.IsClassTrialCharacter() and IsWetxius then
		SlashCmdList.ONLY_UI()
	end

	-- Set to default layout of Blizzard Edit Mode
	C_EditMode.SetActiveLayout(1)

	ReloadUI()
end

local function DisableUI()
	C_AddOns.DisableAddOn("BorealUI")
	ReloadUI()
end

----------------------------------------------------------------------------------------
--	Popups
----------------------------------------------------------------------------------------
StaticPopupDialogs.INSTALL_UI = {
	text = L_POPUP_INSTALLUI,
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = InstallUI,
	OnCancel = function() BorealUISettingsPerChar.Install = false end,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = false,
	preferredIndex = 5,
}

StaticPopupDialogs.DISABLE_UI = {
	text = L_POPUP_DISABLEUI,
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = DisableUI,
	showAlert = true,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = true,
	preferredIndex = 5,
}

StaticPopupDialogs.RESET_UI = {
	text = L_POPUP_RESETUI,
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = InstallUI,
	OnCancel = function() BorealUISettingsPerChar.Install = true end,
	showAlert = true,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = true,
	preferredIndex = 5,
}

StaticPopupDialogs.RESET_STATS = {
	text = L_POPUP_RESETSTATS,
	button1 = ACCEPT,
	button2 = CANCEL,
	OnAccept = function() BorealUIStats = {} ReloadUI() end,
	showAlert = true,
	timeout = 0,
	whileDead = 1,
	hideOnEscape = true,
	preferredIndex = 5,
}

SLASH_CONFIGURE1 = "/resetui"
SlashCmdList.CONFIGURE = function() StaticPopup_Show("RESET_UI") end

SLASH_RESETSTATS1 = "/resetstats"
SlashCmdList.RESETSTATS = function() StaticPopup_Show("RESET_STATS") end

SLASH_RESETEDITMODE1 = "/reseteditmode"
SlashCmdList.RESETEDITMODE = function() C_EditMode.SetActiveLayout(1) ReloadUI() end

----------------------------------------------------------------------------------------
--	On logon function
----------------------------------------------------------------------------------------
local OnLogon = CreateFrame("Frame")
OnLogon:RegisterEvent("PLAYER_ENTERING_WORLD")
OnLogon:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_ENTERING_WORLD")

	-- Create empty CVar if they doesn't exist
	if BorealUISettings == nil then BorealUISettings = {} end
	if BorealUIPositions == nil then BorealUIPositions = {} end
	if BorealUISettingsPerChar == nil then BorealUISettingsPerChar = {} end
	if BorealUISettingsPerChar.FogOfWar == nil then BorealUISettingsPerChar.FogOfWar = true end
	if BorealUISettingsPerChar.Coords == nil then BorealUISettingsPerChar.Coords = true end
	if BorealUISettingsPerChar.Archaeology == nil then BorealUISettingsPerChar.Archaeology = false end
	if BorealUISettingsPerChar.BarsLocked == nil then BorealUISettingsPerChar.BarsLocked = false end
	if BorealUISettingsPerChar.SplitBars == nil then BorealUISettingsPerChar.SplitBars = true end
	if BorealUISettingsPerChar.RightBars == nil then BorealUISettingsPerChar.RightBars = C.actionbar.rightbars end
	if BorealUISettingsPerChar.BottomBars == nil then BorealUISettingsPerChar.BottomBars = C.actionbar.bottombars end

	if not T.blizzardStyle then
		if T.screenWidth < 1024 and GetCVar("gxMonitor") == "0" then
			SetCVar("useUiScale", 0)
			StaticPopup_Show("DISABLE_UI")
		else
			SetCVar("useUiScale", 1)
			if C.general.uiscale > 1.28 then C.general.uiscale = 1.28 end

			-- Set our uiScale
			if tonumber(GetCVar("uiScale")) ~= tonumber(C.general.uiscale) then
				SetCVar("uiScale", C.general.uiscale)
			end

			-- Hack for 4K and WQHD Resolution
			if C.general.uiscale < 0.64 then
				UIParent:SetScale(C.general.uiscale)
			end

			-- Install default if we never ran BorealUI on this character
			if not BorealUISettingsPerChar.Install then
				StaticPopup_Show("INSTALL_UI")
			end
		end
	end

	-- Welcome message
	if C.general.welcome_message == true then
		print("|cffffff00"..L_WELCOME_LINE_1..T.version.." "..T.client..", "..T.name..".|r")
		local welcome = L_WELCOME_LINE_2_1
		if T.LinkifyChatUrl then
			welcome = welcome:gsub("https?://%S+", T.LinkifyChatUrl)
		end
		print("|cffffff00"..welcome.." |cffffff00"..L_WELCOME_LINE_2_2.."|r")
	end
end)
