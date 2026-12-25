local T, C, L = unpack(BorealUI)

----------------------------------------------------------------------------------------
--	LiteStats configuration file
--	BACKUP THIS FILE BEFORE UPDATING!
----------------------------------------------------------------------------------------
local cBN = C_AddOns.IsAddOnLoaded("cargBags_Nivaya")
local function class(string)
	return format("|cff%02x%02x%02x%s|r", C.media.classborder_color[1] * 255, C.media.classborder_color[2] * 255, C.media.classborder_color[3] * 255, string or "")
end

LPSTAT_FONT = {
	font = T.borealTextFont or C.font.stats_font,				-- Path to your font
	color = {1, 1, 1},						-- {red, green, blue} or "CLASS"
	size = C.font.stats_font_size,			-- Point font size
	alpha = 1,								-- Alpha transparency
	outline = 3,							-- Thin outline. 0 = no outline.
	shadow = {alpha = C.font.stats_font_shadow and 1 or 0, x = 1, y = -1},	-- Font shadow = 1
}

LTIPICONSIZE = 14							-- Icon sizes in info tips

LPSTAT_CONFIG = {
-- Bottomleft block
	Clock = {
		enabled = C.stats.clock,	-- Local time and the 24 hour clock can be enabled in-game via time manager (right-click)
		AM = class"A", PM = class"P", colon = class":",	-- These values apply to the displayed clock
		anchor_frame = "UIParent", anchor_to = "left", anchor_from = "bottomleft",
		x_off = 20, y_off = 11, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Latency = {
		enabled = C.stats.latency,
		fmt = "[color]%d|r"..class"ms",	-- "77ms", [color] inserts latency color code
	 	anchor_frame = "Clock", anchor_to = "left", anchor_from = "right",
		x_off = C.stats.clock and 8 or 0, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	FPS = {
		enabled = C.stats.fps,
		fmt = "%d "..class"FPS",
		max_addons = nil,	-- Holding Alt reveals hidden addons
		anchor_frame = C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Friends = {
		enabled = C.stats.friend,
		fmt = class(T.client == "ruRU" and "Друзья: " or "Friends: ").."%d/%d",
		maxfriends = nil,	-- Set max friends listed, nil means no limit
		anchor_frame = C.stats.fps and "FPS" or C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Guild = {
		enabled = C.stats.guild,
		fmt = class(T.client == "ruRU" and "Гильдия: " or "Guild: ").."%d/%d",
		maxguild = nil,	-- Set max members listed, nil means no limit. Alt-key reveals hidden members
		threshold = 1,	-- Minimum level displayed (1-90)
		show_xp = true,	-- Show guild experience
		sorting = "class",	-- Default roster sorting: name, level, class, zone, rank, note
		anchor_frame = C.stats.friend and "Friends" or C.stats.fps and "FPS" or C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Durability = {
		enabled = C.stats.durability,
		fmt = class(T.client == "ruRU" and "Прочность: " or "Durability: ").."[color]%d|r%%",
		man = true,	-- Hide bliz durability man
		ignore_inventory = false,	-- Ignore inventory gear when auto-repairing
		gear_icons = false,	-- Show your gear icons in the tooltip
		anchor_frame = C.stats.guild and "Guild" or C.stats.friend and "Friends" or C.stats.fps and "FPS" or C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Experience = {
		enabled = C.stats.experience,
			-- Experience & Played tags:
			--	Player Level [level]
			--	Current XP [curxp]				Max XP [totalxp]				Current/Max% [cur%]
			--	Remaining XP [remainingxp]		Remaining% [remaining%]
			--	Session Gained [sessiongained]	Session Rate [sessionrate]		Session Time To Level [sessionttl]
			--	Level Rate [levelrate]			Level Time To Level [levelttl]
			--	Rested XP [rest]				Rested/Level% [rest%]
			--	Quests To Level [questsleft]	Kills To Level [killsleft]
			--	Total Played [playedtotal]		Level Played [playedlevel]		Session Played [playedsession]
		xp_normal_fmt = "[curxp]([cur%]%)"..class"XP",	-- XP string used when not rested
		xp_rested_fmt = "[curxp]([cur%]%)"..class"XP ".." [restxp]([rest%]%)"..class"R",	-- XP string used when rested
		played_fmt = class(T.client == "ruRU" and "В сети: " or "Online: ").."[playedsession]",	-- Played time format
		short = true, thousand = "k", million = "m", billion = "b",	-- Short numbers ("4.5m" "355.3k")
			-- Faction tags:
			--	Faction name [repname]
			--	Standing Color Code [repcolor]	Standing Name [standing]
			--	Current Rep [currep]			Current Rep Percent [rep%]
			--	Rep Left [repleft]				Max. Rep [maxrep]
		faction_fmt = "[repname]: [repcolor][currep]/[maxrep]|r",
		faction_subs = {
		--	["An Very Long Rep Name"] = "Shortened",
			["The Wyrmrest Accord"] = "Wyrmrest",
			["Knights of the Ebon Blade"] = "Ebon Blade",
			["Клан Громового Молота"] = "Громовой Молот",
			["Защитники Тол Барада"] = "Тол Барад",
			["Гидраксианские Повелители Вод"] = "Повелители Вод",
		},
		anchor_frame = C.stats.durability and "Durability" or C.stats.guild and "Guild" or C.stats.friend and "Friends" or C.stats.fps and "FPS" or C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	Talents = {
		enabled = C.stats.talents,
		anchor_frame = C.stats.experience and "Experience" or C.stats.durability and "Durability" or C.stats.guild and "Guild" or C.stats.friend and "Friends" or C.stats.fps and "FPS" or C.stats.latency and "Latency" or "Clock", anchor_to = "left", anchor_from = "right",
		x_off = 8, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMLEFT", tip_x = 21, tip_y = 20
	},
	MovementSpeed = {
		enabled = C.stats.movement_speed,
		width = math.max(48, C.font.stats_font_size * 4),
		height = math.max(14, C.font.stats_font_size + 2),
		anchor_frame = C.actionbar.enable and "ExtraButtonAnchor" or "UIParent",
		anchor_to = "bottomright",
		anchor_from = C.actionbar.enable and "bottomleft" or "bottom",
		x_off = C.actionbar.enable and -12 or -300,
		y_off = C.actionbar.enable and -5 or 8,
	},
-- Bottomright block
	BagStatus = {
		enabled = true,
		anchor_frame = C.stats.damage and "Damage" or C.stats.location and "Location" or C.stats.coords and "Coords" or "UIParent",
		anchor_to = "right",
		anchor_from = (C.stats.damage or C.stats.location or C.stats.coords) and "left" or "bottomright",
		x_off = (C.stats.damage or C.stats.location or C.stats.coords) and -8 or -17,
		y_off = (C.stats.damage or C.stats.location or C.stats.coords) and 0 or 11,
	},
	Coords = {
		enabled = C.stats.coords,
		fmt = "%.0f,%.0f",
		anchor_frame = "UIParent", anchor_to = "right", anchor_from = "bottomright",
		x_off = -17, y_off = 11
	},
	Location = {
		enabled = C.stats.location,
		subzone = true,	-- Set to false to display the main zone's name instead of the subzone
		truncate = 0,	-- Max number of letters for location text, set to 0 to disable
		coord_fmt = "%.0f,%.0f",
		anchor_frame = "Coords", anchor_to = "right", anchor_from = "left",
		x_off = C.stats.coords and -3 or 0, y_off = 0, tip_frame = "UIParent", tip_anchor = "BOTTOMRIGHT", tip_x = -21, tip_y = 20
	},
	Damage = {
		enabled = C.stats.damage,
		fmt = class"%s: ".."%d",
		alt_fmt = class"%s: ".."%s",
		anchor_frame = C.bag.enable and "Location" or "Gold", anchor_to = "right", anchor_from = "left",
		x_off = C.stats.coords and -3 or 0, y_off = 0
	},
-- MiniMap block
	Ping = {
		enabled = true,
		fmt = "|cffff5555*|r %s |cffff5555*|r",	-- "* PlayerName *"
		hide_self = true,	-- Hide player's ping
		anchor_frame = "Minimap", anchor_to = "bottom", anchor_from = "bottom",
		x_off = 0, y_off = 25,
	},
-- Bags block
	Gold = {
		enabled = true,
		style = 1,	-- Display styles: [1] 55g 21s 11c [2] 8829.4g [3] 823.55.94 [4] with texture
		anchor_frame = cBN and "NivayacBniv_Bag" or C.bag.enable and "StuffingFrameBags" or "Location",
		anchor_to = not cBN and C.bag.enable and C.bag.categories and "left" or "right",
		anchor_from = cBN and "bottom" or C.bag.enable and (C.bag.categories and "bottomleft" or "topright") or "left",
		x_off = cBN and 15 or C.bag.enable and (C.bag.categories and 10 or -25) or -3,
		y_off = cBN and 8 or C.bag.enable and (C.bag.categories and 17.5 or -13) or 0,
		tip_frame = cBN and "NivayacBniv_Bag" or C.bag.enable and "StuffingFrameBags" or "UIParent",
		tip_anchor = cBN and "TOPRIGHT" or C.bag.enable and "TOPRIGHT" or "BOTTOMRIGHT",
		tip_x = cBN and 0 or C.bag.enable and -50 or -21,
		tip_y = cBN and 85 or C.bag.enable and 0 or 20,
		strata = cBN and "DIALOG" or "HIGH"
	},
-- Top block
	Stats = {
		enabled = C.toppanel.enable,
			-- Available stat tags:
			--	Power [power]			MP5 [manaregen]
			--	Haste [haste]%			Crit [crit]%			Mastery [mastery]%			Versatility [versatility]%
			--	Armor [armor]			Dodge [dodge]%			Parry [parry]%				Block [block]%
			--	Avoidance [avoidance]% 	Leech [leech]%			Resilience [resilience]%
		fmt = class"Crit: ".."[crit]%"..class"  Haste: ".."[haste]%"..class"  Mastery: ".."[mastery]%"..class"  Vers: ".."[versatility]%",
		anchor_frame = "TopPanel", anchor_to = "center", anchor_from = "center",
		x_off = 0, y_off = 6,
	},
	Stat = {
		enabled = C.toppanel.enable,
		spec1fmt = class"Power: ".."[power]",	-- Spec #1 string
		spec2fmt = class"Power: ".."[power]",	-- Spec #2 string
		spec3fmt = class"Power: ".."[power]",	-- Spec #3 string
		spec4fmt = class"Power: ".."[power]",	-- Spec #4 string
		spec5fmt = class"Power: ".."[power]",	-- Spec #5 string
		anchor_frame = "Stats", anchor_to = "topleft", anchor_from = "bottomleft",
		x_off = 30, y_off = -5,
	},
	Bags = {
		enabled = C.toppanel.enable,
		fmt = class"B: ".."%d/%d",
		anchor_frame = "Stat", anchor_to = "left", anchor_from = "right",
		x_off = 3, y_off = 0,
	},
	Loot = {
		enabled = C.toppanel.enable,
		fmt = class"L: ".."%s",
		anchor_frame = "Bags", anchor_to = "left", anchor_from = "right",
		x_off = 3, y_off = 0,
	},
	Nameplates = {
		enabled = C.toppanel.enable,
		fmt = class"N: ".."%s",
		anchor_frame = "Loot", anchor_to = "left", anchor_from = "right",
		x_off = 3, y_off = 0,
	},
}

if T.referenceLayout then
	-- Keep speed below the player frame, clear of the centered action bars.
	local speed = LPSTAT_CONFIG.MovementSpeed
	local width = T.elvGrid and T.elvGrid.width or 12*C.actionbar.button_size + 11*C.actionbar.button_space
	speed.anchor_frame, speed.anchor_to, speed.anchor_from = "UIParent", "bottomright", "bottom"
	speed.x_off, speed.y_off = -width/2 - T.refSize(12), 6
end

if T.elvStyle or T.borealStyle then
	-- Only scale the two footer rows, leaving floating stats and bag windows alone.
	local size = math.max(LPSTAT_FONT.size, 16 * T.mult)
	for _, name in ipairs({"Clock", "Latency", "FPS", "Friends", "Guild", "Durability", "Experience", "Talents",
		"Coords", "Location", "Damage", "BagStatus"}) do
		local stat = LPSTAT_CONFIG[name]
		if stat then stat.size = size end
	end
end

if T.blizzardStyle then
	LPSTAT_FONT.font, LPSTAT_FONT.size, LPSTAT_FONT.flags = GameFontHighlightSmall:GetFont()
	LPSTAT_CONFIG.Gold.enabled = C.bag.enable

	local function AnchorRow(names, edge, side, nextSide, inset)
		local previous
		for _, name in ipairs(names) do
			local stat = LPSTAT_CONFIG[name]
			if stat.enabled then
				stat.anchor_frame = previous or "UIParent"
				stat.anchor_to = side
				stat.anchor_from = previous and nextSide or edge
				stat.x_off = previous and inset / 2 or inset
				stat.y_off = previous and 0 or 8
				previous = name
			end
		end
	end

	AnchorRow({"Clock", "Latency", "FPS", "Friends", "Guild", "Durability", "Experience", "Talents"},
		"bottomleft", "left", "right", 16)
	AnchorRow({"Coords", "Location", "Damage", "BagStatus"}, "bottomright", "right", "left", -16)

	local speed = LPSTAT_CONFIG.MovementSpeed
	speed.anchor_frame, speed.anchor_to, speed.anchor_from = "UIParent", "bottom", "bottom"
	speed.x_off, speed.y_off = 0, 8
end

-- Show armor for tanks instead of power
local Armor = class"Armor: ".."[armor]"
LPSTAT_PROFILES = {
	DEATHKNIGHT = {
		Stat = {spec1fmt = Armor}	-- Blood
	},
	DEMONHUNTER = {
		Stat = {spec2fmt = Armor}	-- Vengeance
	},
	DRUID = {
		Stat = {spec3fmt = Armor}	-- Guardian
	},
	MONK = {
		Stat = {spec1fmt = Armor}	-- Brewmaster
	},
	PALADIN = {
		Stat = {spec2fmt = Armor}	-- Protection
	},
	WARRIOR = {
		Stat = {spec3fmt = Armor}	-- Protection
	},
}
