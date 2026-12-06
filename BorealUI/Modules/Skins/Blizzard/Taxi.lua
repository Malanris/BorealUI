local T, C, L = unpack(BorealUI)
if C.skins.blizzard_frames ~= true then return end

----------------------------------------------------------------------------------------
--	Taxi skin
----------------------------------------------------------------------------------------
local function LoadSkin()
	TaxiFrame:StripTextures()
	local title = TaxiFrame.TitleText or (TaxiFrame.NineSlice and TaxiFrame.NineSlice.Text)
	if title then title:SetPoint("TOP", TaxiFrame, "TOP", -4, -25) end
	TaxiRouteMap:CreateBackdrop("Default")
	T.SkinCloseButton(TaxiFrame.CloseButton)
	TaxiFrame.CloseButton:SetPoint("TOPRIGHT", -9, -26)
end

tinsert(T.SkinFuncs["BorealUI"], LoadSkin)