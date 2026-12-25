local T, C = unpack(BorealUI)

local style = C.skins.style
if style ~= "ShestakUI" and style ~= "Blizzard UI" and style ~= "ElvUI" then
	style = "BorealUI"
end
C.skins.style = style
T.blizzardStyle = style == "Blizzard UI"
T.borealStyle = style == "BorealUI"
T.elvStyle = style == "ElvUI"
C.skins.shestak_style = style == "ShestakUI"

if T.borealStyle or T.elvStyle then
	local locale = GetLocale()
	if locale ~= "zhCN" and locale ~= "zhTW" and locale ~= "koKR" then
		T.borealTextFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-Regular.ttf]]
		T.borealHeadingFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-SemiBold.ttf]]
	end
end


-- Called after PixelPerfect has prepared the configured font sizes.
function T.ConfigureStyleMedia()
	if T.borealStyle or T.elvStyle then
		if T.elvStyle then
			C.media.border_color = {0.035, 0.035, 0.035, 1}
			C.media.backdrop_color = {0.09, 0.09, 0.09, 1}
			C.media.texture = C.media.blank
		else
			C.media.border_color = {0.28, 0.40, 0.47, 1}
			C.media.backdrop_color = {0.075, 0.10, 0.12, 1}
			C.media.texture = [[Interface\AddOns\BorealUI\Media\Textures\BorealStatus.tga]]
		end
		local locale = GetLocale()
		if locale ~= "zhCN" and locale ~= "zhTW" and locale ~= "koKR" then
			local bundledPixel = [[Interface\AddOns\BorealUI\Media\Fonts\Pixel.ttf]]
			local pixelFont = C.media.pixel_font
			for key, font in pairs(C.font) do
				if key:match("_font$") and (font == bundledPixel or (font == pixelFont and font ~= C.media.normal_font)) then
					C.font[key] = T.borealHeadingFont
					local size = C.font[key.."_size"]
					if size then C.font[key.."_size"] = math.max(10, size) end
					C.font[key.."_style"] = "OUTLINE"
				end
			end
			if pixelFont == bundledPixel then
				C.media.pixel_font = T.borealHeadingFont
				C.media.pixel_font_size = math.max(10, C.media.pixel_font_size)
				C.media.pixel_font_style = "OUTLINE"
			end
		end
	end
end
