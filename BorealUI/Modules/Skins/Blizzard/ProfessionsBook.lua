local T, C, L = unpack(BorealUI)
if C.skins.blizzard_frames ~= true then return end

----------------------------------------------------------------------------------------
--	ProfessionsBook skin
----------------------------------------------------------------------------------------
local function LoadSkin()
	local frame = _G.ProfessionsBookFrame
	T.SkinFrame(frame)

	ProfessionsBookFrameTutorialButton.Ring:Hide()
	ProfessionsBookFrameTutorialButton:SetPoint("TOPLEFT", ProfessionsBookFrame, "TOPLEFT", -10, 15)

	local content = frame.ProfessionsContentFrame or frame
	local function SkinSpell(button)
		if not button then return end
		local icon = button.IconTexture or _G[(button:GetName() or "").."IconTexture"]
		if icon then icon:SkinIcon() end
		local rank = button.SubSpellName
		if rank then rank:SetTextColor(1, 1, 1) end
	end

	for _, name in ipairs({
		"PrimaryProfession1", "PrimaryProfession2",
		"SecondaryProfession1", "SecondaryProfession2", "SecondaryProfession3",
	}) do
		local profession = content[name] or _G[name]
		if profession then
			local icon = profession.icon or _G[name.."Icon"]
			local border = profession.IconBorder or _G[name.."IconBorder"]
			if icon then icon:SkinIcon() end
			if border then border:Hide() end

			local missing = profession.missingHeader or _G[name.."Missing"]
			if missing then
				missing:SetTextColor(1, 0.8, 0)
				missing:SetShadowColor(0, 0, 0)
				missing:SetShadowOffset(1, -1)
			end
			if profession.missingText then profession.missingText:SetTextColor(0.6, 0.6, 0.6) end

			SkinSpell(profession.SpellButton1 or _G[name.."SpellButtonTop"] or _G[name.."SpellButtonLeft"])
			SkinSpell(profession.SpellButton2 or _G[name.."SpellButtonBottom"] or _G[name.."SpellButtonRight"])

			local status = profession.StatusBar or _G[name.."StatusBar"]
			if status then
				status:StripTextures()
				status:SetStatusBarTexture(C.media.texture)
				status:SetStatusBarColor(0, 0.8, 0)
				status:CreateBackdrop("Overlay")
				if status.rankText then
					status.rankText:ClearAllPoints()
					status.rankText:SetPoint("CENTER")
				end
			end
		end
	end
end

T.SkinFuncs["Blizzard_ProfessionsBook"] = LoadSkin