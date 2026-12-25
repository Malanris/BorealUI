local T, C, L = unpack(BorealUI)
if T.blizzardStyle then return end
if C.actionbar.enable ~= true then return end

----------------------------------------------------------------------------------------
--	MultiBar6
----------------------------------------------------------------------------------------
local bar = CreateFrame("Frame", "Bar7Holder", UIParent)
local NumRow = ceil(C.actionbar.bar7_num / C.actionbar.bar7_row)
bar:SetWidth((C.actionbar.bar7_size * C.actionbar.bar7_row) + (C.actionbar.button_space * (C.actionbar.bar7_row - 1)))
bar:SetHeight((C.actionbar.bar7_size * NumRow) + (C.actionbar.button_space * (NumRow - 1)))
if T.elvGrid then
	bar:SetSize(T.elvGrid.lowerCount*(T.elvGrid.lower+1)-1,T.elvGrid.lower)
	bar:SetPoint("TOP",ActionBarAnchor,"BOTTOM",0,-T.elvGrid.lowerDrop)
elseif T.borealLayoutScale and not C.actionbar.editor and C.actionbar.rightbars > 0 then
	bar:SetPoint("TOPRIGHT",RightActionBarAnchor,"TOPLEFT",-C.actionbar.button_space,0)
elseif T.referenceLayout then
	local offset = not C.actionbar.editor and C.actionbar.bottombars == 3 and (C.actionbar.button_size + C.actionbar.button_space) or 0
	bar:SetPoint("TOP", ActionBarAnchor, "BOTTOM", 0, -offset-C.actionbar.button_space)
else
	bar:SetPoint("BOTTOM", ActionBarAnchor, "TOP", 0, 3)
end
MultiBar6:SetParent(bar)

bar:RegisterEvent("PLAYER_ENTERING_WORLD")
bar:SetScript("OnEvent", function()
	local NumPerRows = C.actionbar.bar7_row
	local NextRowButtonAnchor = _G["MultiBar6Button1"]
	for i = 1, 12 do
		local b = _G["MultiBar6Button"..i]
		local b2 = _G["MultiBar6Button"..i-1]
		b:ClearAllPoints()
		if T.elvGrid and i <= C.actionbar.bar7_num then
			T.elvGrid.Place(b, i, 7, bar)
		elseif i <= C.actionbar.bar7_num then
			if i == 1 then
				b:SetPoint("TOPLEFT", bar, "TOPLEFT", 0, 0)
			elseif i == NumPerRows + 1 then
				b:SetPoint("TOPLEFT", NextRowButtonAnchor, "BOTTOMLEFT", 0, -C.actionbar.button_space)

				NumPerRows = NumPerRows + C.actionbar.bar7_row
				NextRowButtonAnchor = _G["MultiBar6Button"..i]
			else
				b:SetPoint("LEFT", b2, "RIGHT", T.Scale(C.actionbar.button_space), 0)
			end
		else
			b:SetPoint("TOP", UIParent, "TOP", 0, 200)
		end
	end
end)

-- Leave the enabled bar's visibility under Blizzard Edit Mode.
if not C.actionbar.bar7_enable then
	bar:Hide()
end

-- Mouseover bar
if C.actionbar.bar7_mouseover then
	SetupMouseOver("MultiBar6Button", Bar7MouseOver, bar)
end
