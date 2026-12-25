local T, C, L = unpack(BorealUI)

----------------------------------------------------------------------------------------
--	Bottom bars anchor
----------------------------------------------------------------------------------------
local BottomBarAnchor = CreateFrame("Frame", "ActionBarAnchor", T_PetBattleFrameHider)
BottomBarAnchor:CreatePanel("Invisible", 1, 1, unpack(C.position.bottom_bars))
BottomBarAnchor:SetWidth((C.actionbar.button_size * 12) + (C.actionbar.button_space * 11))
if C.actionbar.bottombars == 2 then
	BottomBarAnchor:SetHeight((C.actionbar.button_size * 2) + C.actionbar.button_space)
elseif C.actionbar.bottombars == 3 then
	if C.actionbar.split_bars == true then
		BottomBarAnchor:SetHeight((C.actionbar.button_size * 2) + C.actionbar.button_space)
	else
		BottomBarAnchor:SetHeight((C.actionbar.button_size * 3) + (C.actionbar.button_space * 2))
	end
else
	BottomBarAnchor:SetHeight(C.actionbar.button_size)
end
if T.referenceLayout then
	local bars = C.actionbar
	if bars.editor then
		local w, h = 0, 0
		for _, n in ipairs({1,2,5}) do
			if n == 1 or n == 2 and bars.bottombars >= 2 or n == 5 and bars.bottombars == 3 and not bars.split_bars then
				local prefix = "bar"..n.."_"
				local cols = bars[prefix.."row"]
				local step = bars[prefix.."size"] + bars.button_space
				w = math.max(w, cols*step)
				h = h + math.ceil(bars[prefix.."num"]/cols)*step
			end
		end
		BottomBarAnchor:SetSize(w-bars.button_space, h-bars.button_space)
	else
		local grid = T.elvGrid
		BottomBarAnchor:SetSize(grid.width, math.min(2,bars.bottombars)*(grid.main+grid.gap)-grid.gap)
	end
end
BottomBarAnchor:SetFrameStrata("LOW")

----------------------------------------------------------------------------------------
--	Right bars anchor
----------------------------------------------------------------------------------------
local RightBarAnchor = CreateFrame("Frame", "RightActionBarAnchor", T_PetBattleFrameHider)
RightBarAnchor:CreatePanel("Invisible", 1, 1, unpack(C.position.right_bars))
RightBarAnchor:SetHeight((C.actionbar.button_size * 12) + (C.actionbar.button_space * 11))
if C.actionbar.rightbars == 1 then
	RightBarAnchor:SetWidth(C.actionbar.button_size)
elseif C.actionbar.rightbars == 2 then
	RightBarAnchor:SetWidth((C.actionbar.button_size * 2) + C.actionbar.button_space)
elseif C.actionbar.rightbars == 3 then
	RightBarAnchor:SetWidth((C.actionbar.button_size * 3) + (C.actionbar.button_space * 2))
else
	RightBarAnchor:Hide()
end
RightBarAnchor:SetFrameStrata("LOW")

----------------------------------------------------------------------------------------
--	Split bar anchor
----------------------------------------------------------------------------------------
if C.actionbar.split_bars == true then
	local SplitBarLeft = CreateFrame("Frame", "SplitBarLeft", T_PetBattleFrameHider)
	SplitBarLeft:CreatePanel("Invisible", (C.actionbar.button_size * 3) + (C.actionbar.button_space * 3), (C.actionbar.button_size * 2) + C.actionbar.button_space, "BOTTOMRIGHT", ActionBarAnchor, "BOTTOMLEFT", 0, 0)
	SplitBarLeft:SetFrameStrata("LOW")

	local SplitBarRight = CreateFrame("Frame", "SplitBarRight", T_PetBattleFrameHider)
	SplitBarRight:CreatePanel("Invisible", (C.actionbar.button_size * 3) + (C.actionbar.button_space * 3), (C.actionbar.button_size * 2) + C.actionbar.button_space, "BOTTOMLEFT", ActionBarAnchor, "BOTTOMRIGHT", 0, 0)
	SplitBarRight:SetFrameStrata("LOW")
end

----------------------------------------------------------------------------------------
--	Pet bar anchor
----------------------------------------------------------------------------------------
local PetBarAnchor = CreateFrame("Frame", "PetActionBarAnchor", T_PetBattleFrameHider)
if C.actionbar.petbar_horizontal == true then
	PetBarAnchor:CreatePanel("Invisible", (C.actionbar.button_size * 10) + (C.actionbar.button_space * 9), C.actionbar.button_size, unpack(C.position.pet_horizontal))
elseif C.actionbar.rightbars > 0 then
	PetBarAnchor:CreatePanel("Invisible", C.actionbar.button_size + C.actionbar.button_space, (C.actionbar.button_size * 10) + (C.actionbar.button_space * 9), "RIGHT", RightBarAnchor, "LEFT", T.elvGrid and -C.actionbar.button_size-C.actionbar.button_space or T.borealLayoutScale and C.actionbar.bar7_enable and -C.actionbar.bar7_size-C.actionbar.button_space or 0, 0)
else
	PetBarAnchor:CreatePanel("Invisible", (C.actionbar.button_size + C.actionbar.button_space), (C.actionbar.button_size * 10) + (C.actionbar.button_space * 9), unpack(C.position.right_bars))
end
PetBarAnchor:SetFrameStrata("LOW")
RegisterStateDriver(PetBarAnchor, "visibility", "[pet,novehicleui,nopossessbar,nopetbattle] show; hide")

----------------------------------------------------------------------------------------
--	Stance bar anchor
----------------------------------------------------------------------------------------
local StanceAnchor = CreateFrame("Frame", "StanceBarAnchor", T_PetBattleFrameHider)
StanceAnchor:SetFrameStrata("LOW")
if C.actionbar.stancebar_horizontal == true then
	if C.actionbar.petbar_horizontal == true then
		StanceAnchor:SetPoint(C.position.stance_bar[1], C.position.stance_bar[2], C.position.stance_bar[3], C.position.stance_bar[4], C.position.stance_bar[5] - (C.actionbar.button_size + C.actionbar.button_space))
	else
		StanceAnchor:SetPoint(unpack(C.position.stance_bar))
	end
	StanceAnchor:SetWidth((C.actionbar.button_size * 7) + (C.actionbar.button_space * 6))
	StanceAnchor:SetHeight(C.actionbar.button_size)
else
	if C.actionbar.petbar_horizontal == true then
		StanceAnchor:SetPoint("RIGHT", "RightActionBarAnchor", "LEFT", 0, (C.actionbar.button_size / 2) + 2)
	else
		StanceAnchor:SetPoint("RIGHT", PetActionBarAnchor:IsShown() and "PetActionBarAnchor" or "RightActionBarAnchor", "LEFT", 0, (C.actionbar.button_size / 2) + 2)
		PetBarAnchor:HookScript("OnShow", function() if InCombatLockdown() then return end StanceAnchor:SetPoint("RIGHT", "PetActionBarAnchor", "LEFT", 0, (C.actionbar.button_size / 2) + 2) end)
		PetBarAnchor:HookScript("OnHide", function() if InCombatLockdown() then return end StanceAnchor:SetPoint("RIGHT", "RightActionBarAnchor", "LEFT", 0, (C.actionbar.button_size / 2) + 2) end)
	end
	StanceAnchor:SetWidth(C.actionbar.button_size + C.actionbar.button_space)
	StanceAnchor:SetHeight((C.actionbar.button_size * 7) + (C.actionbar.button_space * 6))
end

StanceAnchor:RegisterEvent("PLAYER_LOGIN")
StanceAnchor:RegisterUnitEvent("PLAYER_SPECIALIZATION_CHANGED", "player")
StanceAnchor:SetScript("OnEvent", function(self, event)
	if InCombatLockdown() then
		self:RegisterEvent("PLAYER_REGEN_ENABLED")
		return
	end
	local forms = GetNumShapeshiftForms()
	if forms > 0 then
		if C.actionbar.stancebar_horizontal == true then
			StanceAnchor:SetWidth((C.actionbar.button_size * forms) + (C.actionbar.button_space * (forms - 1)))
		else
			StanceAnchor:SetHeight((C.actionbar.button_size * forms) + (C.actionbar.button_space * (forms - 1)))
		end
	end
	if not StanceAnchor.hook then
		RegisterStateDriver(StanceAnchor, "visibility", GetNumShapeshiftForms() == 0 and "hide" or "show")
		StanceAnchor.hook = true
	end
	if event == "PLAYER_REGEN_ENABLED" then
		self:UnregisterEvent("PLAYER_REGEN_ENABLED")
	end
end)

----------------------------------------------------------------------------------------
--	Bottom line
----------------------------------------------------------------------------------------
if not T.blizzardStyle then
	if C.stats.bottom_line and not T.elvStyle then
		local bottompanel = CreateFrame("Frame", "BottomPanel", UIParent)
		bottompanel:CreatePanel("ClassColor", 1, 1, "BOTTOM", UIParent, "BOTTOM", 0, 20)
		bottompanel:SetPoint("LEFT", UIParent, "LEFT", 21, 0)
		bottompanel:SetPoint("RIGHT", UIParent, "RIGHT", -21, 0)
	end

	----------------------------------------------------------------------------------------
	--	Chat background
	----------------------------------------------------------------------------------------
	if C.chat.enable then
		if C.chat.background == true then
			local chatbd = CreateFrame("Frame", "ChatBackground", UIParent)
			chatbd:CreatePanel("Transparent", C.chat.width + 7, C.chat.height + 4, "TOPLEFT", ChatFrame1, "TOPLEFT", -3, 1)
			chatbd:SetPoint("BOTTOMRIGHT", ChatFrame1, "BOTTOMRIGHT", 4, -3)
			chatbd:SetBackdropBorderColor(unpack(T.elvStyle and C.media.border_color or C.media.classborder_color))
			chatbd:SetBackdropColor(0, 0, 0, C.chat.background_alpha)

			if C.chat.tabs_mouseover ~= true then
				local chattabs = CreateFrame("Frame", "ChatTabsPanel", UIParent)
				chattabs:CreatePanel("Transparent", chatbd:GetWidth(), 20, "BOTTOM", chatbd, "TOP", 0, 3)
				chattabs:SetBackdropBorderColor(unpack(T.elvStyle and C.media.border_color or C.media.classborder_color))
				chattabs:SetBackdropColor(0, 0, 0, C.chat.background_alpha)
			end
		elseif C.stats.bottom_line then
			local leftpanel = CreateFrame("Frame", "LeftPanel", UIParent)
			leftpanel:CreatePanel("ClassColor", 1, C.chat.height - 1, "BOTTOMLEFT", BottomPanel, "LEFT", 0, 0)
		end

		if (T.borealStyle or T.referenceLayout) and C.chat.loot_feed and not C.chat.second_frame then
			-- A separate feed leaves Blizzard's chat docking and saved tabs alone.
			local ru = GetLocale() == "ruRU"
			local panel = CreateFrame("Frame","BorealLootFeed",UIParent)
			local pos = C.position.chat_right
			local inset = not T.minimapOnTop and C.minimap.enable and C.minimap.size+23 or 0
			panel:CreatePanel("Transparent",C.chat.width+7,C.chat.height+4,pos[1],pos[2],pos[3],pos[4]+3-inset,pos[5]+1)
			panel:SetBackdropColor(.06,.06,.06,C.chat.background_alpha)
			if T.borealStyle then panel:SetBackdropBorderColor(unpack(C.media.classborder_color)) end
			local title = CreateFrame("Button",nil,panel)
			title:SetTemplate("Default")
			title:SetPoint("BOTTOMLEFT",panel,"TOPLEFT",0,3)
			title:SetPoint("BOTTOMRIGHT",panel,"TOPRIGHT",0,3)
			title:SetHeight(20)
			local label = title:CreateFontString(nil,"OVERLAY")
			label:SetFont(T.borealHeadingFont or C.media.normal_font,13,"OUTLINE")
			label:SetPoint("LEFT",7,0)
			label:SetText(LOOT)
			local hint = title:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
			hint:SetPoint("RIGHT",-7,0)
			hint:SetText(ru and "ПКМ · Настройки" or "Right-click · Settings")
			label:SetTextColor(unpack(C.media.classborder_color))
			local feed = CreateFrame("ScrollingMessageFrame",nil,panel)
			feed:SetPoint("TOPLEFT",panel,"TOPLEFT",6,-4)
			feed:SetPoint("BOTTOMRIGHT",panel,"BOTTOMRIGHT",-6,4)
			local function SetFontSize()
				feed:SetFont(T.borealTextFont or C.media.normal_font,C.chat.loot_feed_font,"")
			end
			SetFontSize()
			feed:SetShadowOffset(1,-1)
			feed:SetJustifyH("LEFT")
			feed:SetMaxLines(150)
			feed:SetFading(false)
			feed:EnableMouseWheel(true)
			feed:SetScript("OnMouseWheel",function(self,d)
				if d > 0 then self:ScrollUp() else self:ScrollDown() end
			end)
			local function Save(key,value)
				C.options.chat = C.options.chat or {}
				C.options.chat[key] = value
				C.chat[key] = value
			end
			local filters = {
				{"CHAT_MSG_LOOT","loot_feed_items",ru and "Предметы" or "Items"},
				{"CHAT_MSG_MONEY","loot_feed_money",ru and "Деньги" or "Money"},
				{"CHAT_MSG_CURRENCY","loot_feed_currency",ru and "Валюта" or "Currency"},
			}
			local keys = {}
			for _,filter in ipairs(filters) do
				keys[filter[1]] = filter[2]
				feed:RegisterEvent(filter[1])
			end
			feed:SetScript("OnEvent",function(self,event,message)
				if not C.chat[keys[event]] or not canaccessvalue(message) or not message then return end
				local color = ChatTypeInfo[event:sub(10)] or NORMAL_FONT_COLOR
				self:AddMessage(message,color.r,color.g,color.b)
			end)
			title:RegisterForClicks("RightButtonUp")
			title:SetScript("OnClick",function(self)
				MenuUtil.CreateContextMenu(self,function(_,menu)
					menu:CreateTitle(LOOT)
					for _,filter in ipairs(filters) do
						local key = filter[2]
						menu:CreateCheckbox(filter[3],function() return C.chat[key] end,function()
							Save(key,not C.chat[key])
						end)
					end
					local fonts = menu:CreateButton(ru and "Размер текста" or "Text size")
					for size = 10,20,2 do
						local n = size
						fonts:CreateRadio(tostring(n),function() return C.chat.loot_feed_font == n end,function()
							Save("loot_feed_font",n)
							SetFontSize()
						end)
					end
					menu:CreateButton(ru and "Очистить историю" or "Clear history",function() feed:Clear() end)
					menu:CreateButton(ru and "Скрыть окно" or "Hide panel",function()
						Save("loot_feed",false)
						feed:UnregisterAllEvents()
						panel:Hide()
					end)
				end)
			end)
		end
		if T.elvStyle and C.stats.bottom_line then
			for _,right in ipairs({false,true}) do
				local side = right and "BOTTOMRIGHT" or "BOTTOMLEFT"
				local strip = CreateFrame("Frame",nil,UIParent)
				strip:CreatePanel("Default",C.chat.width+7,20,side,UIParent,side,(right and -1 or 1)*(T.referenceLayout and 5 or 17),1)
			end
		end
		if C.chat.second_frame then
			if C.chat.background == true then
				local chatbd = CreateFrame("Frame", "ChatBackgroundRight", UIParent)
				chatbd:CreatePanel("Transparent", C.chat.width + 7, C.chat.height + 4, "TOPLEFT", ChatFrame4, "TOPLEFT", -3, 1)
				chatbd:SetPoint("BOTTOMRIGHT", ChatFrame4, "BOTTOMRIGHT", 4, -3)
				chatbd:SetBackdropBorderColor(unpack(T.elvStyle and C.media.border_color or C.media.classborder_color))
				chatbd:SetBackdropColor(0, 0, 0, C.chat.background_alpha)

				if C.chat.tabs_mouseover ~= true then
					local chattabs = CreateFrame("Frame", "ChatTabsPanelRight", UIParent)
					chattabs:CreatePanel("Transparent", chatbd:GetWidth(), 20, "BOTTOM", chatbd, "TOP", 0, 3)
					chattabs:SetBackdropBorderColor(unpack(T.elvStyle and C.media.border_color or C.media.classborder_color))
					chattabs:SetBackdropColor(0, 0, 0, C.chat.background_alpha)
				end
			elseif C.stats.bottom_line then
				local leftpanel = CreateFrame("Frame", "RightPanel", UIParent)
				leftpanel:CreatePanel("ClassColor", 1, C.chat.height - 1, "BOTTOMRIGHT", BottomPanel, "RIGHT", 0, 0)
			end
		end
	end
end

----------------------------------------------------------------------------------------
--	Top panel
----------------------------------------------------------------------------------------
if C.toppanel.enable ~= true then return end

C.toppanel.height = C.toppanel.height + ((C.font.stats_font_size - 8) * 7)
C.toppanel.width = C.toppanel.width + ((C.font.stats_font_size - 8) * 3)

local toppanelanchor = CreateFrame("Frame", "TopPanelAnchor", T_PetBattleFrameHider)
toppanelanchor:SetPoint(unpack(C.position.top_panel))
toppanelanchor:SetSize(C.toppanel.width, C.toppanel.height / 2)

local toppanel = CreateFrame("Frame", "TopPanel", T_PetBattleFrameHider)
toppanel:SetPoint("CENTER", toppanelanchor, "CENTER", 0, 0)
toppanel:SetSize(C.toppanel.width, C.toppanel.height / 2)
if C.toppanel.mouseover == true then
	toppanel:SetAlpha(0)
	toppanel:SetScript("OnEnter", function()
		if InCombatLockdown() then return end
		toppanel:SetAlpha(1)
	end)
	toppanel:SetScript("OnLeave", function()
		toppanel:SetAlpha(0)
	end)
end

local r, g, b = unpack(C.media.classborder_color)
toppanel.bgl = toppanel:CreateTexture(nil, "BORDER")
toppanel.bgl:SetPoint("RIGHT", toppanel, "CENTER", 0, 0)
toppanel.bgl:SetSize(C.toppanel.width / 2, C.toppanel.height / 2)
toppanel.bgl:SetTexture(C.media.blank)
toppanel.bgl:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, 0.1))

toppanel.bgr = toppanel:CreateTexture(nil, "BORDER")
toppanel.bgr:SetPoint("LEFT", toppanel, "CENTER", 0, 0)
toppanel.bgr:SetSize(C.toppanel.width / 2, C.toppanel.height / 2)
toppanel.bgr:SetTexture(C.media.blank)
toppanel.bgr:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0.1), CreateColor(r, g, b, 0))

toppanel.tbl = toppanel:CreateTexture(nil, "ARTWORK")
toppanel.tbl:SetPoint("RIGHT", toppanel, "TOP", 0, 0)
toppanel.tbl:SetSize(C.toppanel.width / 2, 3)
toppanel.tbl:SetTexture(C.media.blank)
toppanel.tbl:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, 0), CreateColor(0, 0, 0, 1))

toppanel.tcl = toppanel:CreateTexture(nil, "OVERLAY")
toppanel.tcl:SetPoint("RIGHT", toppanel, "TOP", 0, 0)
toppanel.tcl:SetSize(C.toppanel.width / 2, 1)
toppanel.tcl:SetTexture(C.media.blank)
toppanel.tcl:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, 1))

toppanel.tbr = toppanel:CreateTexture(nil, "ARTWORK")
toppanel.tbr:SetPoint("LEFT", toppanel, "TOP", 0, 0)
toppanel.tbr:SetSize(C.toppanel.width / 2, 3)
toppanel.tbr:SetTexture(C.media.blank)
toppanel.tbr:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 0))

toppanel.tcr = toppanel:CreateTexture(nil, "OVERLAY")
toppanel.tcr:SetPoint("LEFT", toppanel, "TOP", 0, 0)
toppanel.tcr:SetSize(C.toppanel.width / 2, 1)
toppanel.tcr:SetTexture(C.media.blank)
toppanel.tcr:SetGradient("HORIZONTAL", CreateColor(r, g, b, 1), CreateColor(r, g, b, 0))

toppanel.bbl = toppanel:CreateTexture(nil, "ARTWORK")
toppanel.bbl:SetPoint("RIGHT", toppanel, "BOTTOM", 0, 0)
toppanel.bbl:SetSize(C.toppanel.width / 2, 3)
toppanel.bbl:SetTexture(C.media.blank)
toppanel.bbl:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, 0), CreateColor(0, 0, 0, 1))

toppanel.bcl = toppanel:CreateTexture(nil, "OVERLAY")
toppanel.bcl:SetPoint("RIGHT", toppanel, "BOTTOM", 0, 0)
toppanel.bcl:SetSize(C.toppanel.width / 2, 1)
toppanel.bcl:SetTexture(C.media.blank)
toppanel.bcl:SetGradient("HORIZONTAL", CreateColor(r, g, b, 0), CreateColor(r, g, b, 1))

toppanel.bbr = toppanel:CreateTexture(nil, "ARTWORK")
toppanel.bbr:SetPoint("LEFT", toppanel, "BOTTOM", 0, 0)
toppanel.bbr:SetSize(C.toppanel.width / 2, 3)
toppanel.bbr:SetTexture(C.media.blank)
toppanel.bbr:SetGradient("HORIZONTAL", CreateColor(0, 0, 0, 1), CreateColor(0, 0, 0, 0))

toppanel.bcr = toppanel:CreateTexture(nil, "OVERLAY")
toppanel.bcr:SetPoint("LEFT", toppanel, "BOTTOM", 0, 0)
toppanel.bcr:SetSize(C.toppanel.width / 2, 1)
toppanel.bcr:SetTexture(C.media.blank)
toppanel.bcr:SetGradient("HORIZONTAL", CreateColor(r, g, b, 1), CreateColor(r, g, b, 0))
