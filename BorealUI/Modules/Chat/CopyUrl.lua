local T, C, L = unpack(BorealUI)
if C.chat.enable ~= true then return end

----------------------------------------------------------------------------------------
--	Copy url from chat(module from Gibberish by p3lim)
----------------------------------------------------------------------------------------
local function LinkifyWord(word)
	-- Leave Blizzard chat markup and already linked URLs intact.
	if word:find("|", 1, true) then return word end

	local prefix, address = word:match("^([%(%[<{\"']*)(.*)$")
	local suffix
	address, suffix = address:match("^(.-)([.,;!%]%}>\"']*)$")
	if address:sub(-1) == ")" and not address:find("(", 1, true) then
		address, suffix = address:sub(1, -2), ")"..suffix
	end

	local lower = address:lower()
	if lower:match("^https?://[^/%?#%s]+%.[^/%?#%s]+")
		or lower:match("^www%.[^/%?#%s]+%.[^/%?#%s]+")
		or lower:match("^%d+%.%d+%.%d+%.%d+:?%d*/?%S*$") then
		return prefix.."|cff00ff00|Hurl:"..address.."|h["..address.."]|h|r"..suffix
	end
	return word
end

T.LinkifyChatUrl = LinkifyWord

for _, event in next, {
	"CHAT_MSG_SAY",
	"CHAT_MSG_YELL",
	"CHAT_MSG_WHISPER",
	"CHAT_MSG_WHISPER_INFORM",
	"CHAT_MSG_GUILD",
	"CHAT_MSG_OFFICER",
	"CHAT_MSG_PARTY",
	"CHAT_MSG_PARTY_LEADER",
	"CHAT_MSG_RAID",
	"CHAT_MSG_RAID_LEADER",
	"CHAT_MSG_RAID_WARNING",
	"CHAT_MSG_INSTANCE_CHAT",
	"CHAT_MSG_INSTANCE_CHAT_LEADER",
	"CHAT_MSG_BN_WHISPER",
	"CHAT_MSG_BN_WHISPER_INFORM",
	"CHAT_MSG_CHANNEL",
	"CHAT_MSG_SYSTEM"
} do
	ChatFrameUtil.AddMessageEventFilter(event, function(_, _, message, ...)
		if not canaccessvalue(message) or not message then return end
		local linked = message:gsub("%S+", LinkifyWord)
		if linked ~= message then
			return false, linked, ...
		end
	end)
end

StaticPopupDialogs.BOREALUI_CHAT_URL = {
	text = L_CHAT_COPY_URL,
	button1 = CLOSE,
	hasEditBox = true,
	editBoxWidth = 350,
	timeout = 0,
	whileDead = true,
	hideOnEscape = true,
	OnShow = function(self, address)
		local editBox = self.EditBox
		editBox:SetMaxLetters(0)
		editBox:SetText(address)
		editBox:SetFocus()
		editBox:HighlightText()
	end,
	EditBoxOnEnterPressed = function(self)
		self:GetParent():Hide()
	end,
}

local SetHyperlink = ItemRefTooltip.SetHyperlink
function ItemRefTooltip:SetHyperlink(link, ...)
	if canaccessvalue(link) and type(link) == "string" and link:sub(1, 4) == "url:" then
		StaticPopup_Show("BOREALUI_CHAT_URL", nil, nil, link:sub(5))
		return
	end
	return SetHyperlink(self, link, ...)
end
