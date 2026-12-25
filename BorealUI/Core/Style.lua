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

-- Style overrides belong to this session, never to the saved profile.
if T.elvStyle then
	for _, key in ipairs({"media","font","unitframe","chat","actionbar","minimap","nameplate","stats"}) do
		local copy = {}
		for k,v in pairs(C[key]) do copy[k] = v end
		C[key] = copy
	end
	C.media.backdrop_alpha = .8
	C.chat.background = true
	C.chat.tabs_mouseover = false
	C.chat.background_alpha = .8
	C.actionbar.classcolor_border = false
	if C.skins.layout_preset ~= "ELVUI" and C.actionbar.button_space == 3 then C.actionbar.button_space = 2 end
	if C.skins.layout_preset ~= "ELVUI" and C.actionbar.button_size == 25 then C.actionbar.button_size = 32 end
	if C.unitframe.player_width == 217 then C.unitframe.player_width = 270 end
	if C.minimap.size == 130 then C.minimap.size = 175 end
	if C.nameplate.width == 120 then C.nameplate.width = 150 end
	if C.nameplate.height == 9 then C.nameplate.height = 12 end
end

if T.borealStyle or T.elvStyle then
	local locale = GetLocale()
	if locale ~= "zhCN" and locale ~= "zhTW" and locale ~= "koKR" then
		T.borealTextFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-Regular.ttf]]
		T.borealHeadingFont = [[Interface\AddOns\BorealUI\Media\Fonts\IBMPlexSans-SemiBold.ttf]]
		if T.elvStyle then
			T.borealTextFont = [[Interface\AddOns\BorealUI\Media\Fonts\PT_Sans-Narrow-Web-Regular.ttf]]
			T.borealHeadingFont = [[Interface\AddOns\BorealUI\Media\Fonts\PT_Sans-Narrow-Web-Bold.ttf]]
		end
	end
end


-- Called after PixelPerfect has prepared the configured font sizes.
function T.ConfigureStyleMedia()
	if T.borealStyle or T.elvStyle then
		if T.elvStyle then
			C.media.border_color = {0, 0, 0, 1}
			C.media.backdrop_color = {0.1, 0.1, 0.1, 1}
			C.media.texture = [[Interface\AddOns\BorealUI\Media\Textures\ElvBar.tga]]
		else
			C.media.border_color = {0.28, 0.40, 0.47, 1}
			C.media.backdrop_color = {0.075, 0.10, 0.12, 1}
			C.media.texture = [[Interface\AddOns\BorealUI\Media\Textures\BorealStatus.tga]]
		end
		local locale = GetLocale()
		if locale ~= "zhCN" and locale ~= "zhTW" and locale ~= "koKR" then
			local bundledPixel = [[Interface\AddOns\BorealUI\Media\Fonts\Pixel.ttf]]
			local pixelFont = C.media.pixel_font
			if T.elvStyle then
				for _,part in ipairs({"unit_frames","action_bars","chat_tabs","auras","nameplates","stats","bags","cooldown_timers","raid_cooldowns"}) do
					local key = part.."_font"
					if C.font[key] then
						C.font[key] = T.borealHeadingFont
						C.font[key.."_size"] = math.max(part=="cooldown_timers" and 15 or 12,C.font[key.."_size"] or 0)
						C.font[key.."_style"] = "OUTLINE"
					end
				end
				C.media.normal_font = T.borealTextFont
				C.font.chat_font = T.borealTextFont
			end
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
