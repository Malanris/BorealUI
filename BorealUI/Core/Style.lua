local T, C = unpack(BorealUI)

local style = C.skins.style
if style ~= "ShestakUI" and style ~= "Blizzard UI" then
	style = "BorealUI"
end
C.skins.style = style
T.blizzardStyle = style == "Blizzard UI"
T.borealStyle = style == "BorealUI"
C.skins.shestak_style = style == "ShestakUI"

if T.borealStyle then
	local locale = GetLocale()
	if locale ~= "zhCN" and locale ~= "zhTW" and locale ~= "koKR" then
		T.borealTextFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-Regular.ttf]]
		T.borealHeadingFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-SemiBold.ttf]]
	end
end
