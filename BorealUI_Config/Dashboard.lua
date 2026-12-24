local _, ns = ...
local ru = GetLocale() == "ruRU"
local function L(en, russian)
	if ru then return russian end
	return en
end

ns.dashboardTitle = L("Dashboard", "Дашборд")
local db, player, window, render
local events = CreateFrame("Frame")
local unknown = "|cff999999"..L("No data", "Нет данных").."|r"
local done = "|cff71de99"..L("Cleared", "Пройдено").."|r"
local available = "|cffffcd73"..L("Available", "Доступно").."|r"

local RefreshPages
local function ResetAt()
	return GetServerTime() + C_DateAndTime.GetSecondsUntilWeeklyReset()
end

local function InitAccount()
	db.hidden, db.pinned = db.hidden or {}, db.pinned or {}
	db.archive, db.tasks = db.archive or {}, db.tasks or {}
	db.nextTask = db.nextTask or 0
end

local function Weekly(char, now)
	if char.weekly and char.weekly.expires > now then return char.weekly end
end

-- Blizzard statistic IDs by reward item and difficulty. Counts are separate
-- from observed attempts: the game cannot tell us whether loot was eligible.
local killStats = {
	[186642] = {[17]=15173,[14]=15174,[15]=15175,[16]=15176},
	[166518] = {[17]=13371,[14]=13372,[15]=13373,[16]=13374},
	[166705] = {[17]=13379,[14]=13380,[15]=13381,[16]=13382},
	[50818] = {[6]=4688},
	[32458] = {[4]=1088},
	[95059] = {[3]=8169,[4]=8170,[5]=8171,[6]=8172},
	[137575] = {[16]=10980},
	[152789] = {[16]=11986},
	[123890] = {[16]=10252},
	[174872] = {[16]=14138},
}
local mountItems = {[1471]=186642,[1217]=166518,[1219]=166705}
-- Build a session-local index from the same categories as Blizzard's Statistics tab.
-- Keep IDs in SavedVariables only for explicit overrides and per-character counts.
local statIndex, scanning, retryAfter
local lowerRU = {}
do
	local letters = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
	local pos = 1
	for ch in ("АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"):gmatch("..") do
		lowerRU[ch]=letters:sub(pos,pos+1)
		pos=pos+2
	end
end
local function Normalize(text)
	text = (text or ""):gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r",""):gsub("|n"," ")
	if ru then text=text:gsub("[\208\209][\128-\191]",lowerRU) end
	text = text:gsub("[A-Z]",strlower):gsub("ё","е"):gsub("’","'"):gsub("[\001-\047\058-\064\091-\096\123-\126]+"," ")
	return (text:gsub("^ +",""):gsub(" +$",""))
end

local function Stem(word)
	if ru and #word >= 8 then
		for _, suffix in ipairs({"ого","его","ому","ему","ым","им","ом","ем","ой","ей","ая","яя","ый","ий","ие","ых","ов","а","я","у","ю","ы","и","ь"}) do
			if #word-#suffix >= 6 and word:sub(-#suffix)==suffix then return word:sub(1,-#suffix-1) end
		end
	end
	return word
end

local function Words(name)
	local words = {}
	for word in name:gmatch("[^ ]+") do
		if word~="the" and word~="of" and word~="и" and word~="над" then words[Stem(word)] = true end
	end
	return words
end

local function ContainsBoss(words, wanted)
	local count, longest = 0, 0
	for word in pairs(wanted) do
		if not words[word] then return false end
		count, longest = count+1, math.max(longest,#word)
	end
	return count>1 or longest >= (ru and 8 or 4)
end

local function ParseStat(id,title)
	local head = Normalize(title:match("^[^(]+"))
	local boss = head:match("^убийства (.+)") or head:match("^победы над (.+)") or head:match("^побед над (.+)")
		or head:match("^количество убийств (.+)") or head:match("^число убийств (.+)") or head:match("^убийств (.+)")
		or head:match("^victories over (.+)") or head:match("^kills of (.+)") or head:match("^(.+) kills$")
		or head:match("^(.+) defeated$") or head:match("^побеждено (.+)")
	if not boss then return end
	local context = Normalize(title:match("%((.+)%)"))
	local function has(s) return context:find(s,1,true) end
	local mode
	if has("поиск рейда") or has("raid finder") or has("lfr") then mode="finder"
	elseif has("эпох") or has("mythic") then mode="mythic"
	elseif has("героич") or has("heroic") then mode="heroic"
	elseif has("обыч") or has("normal") then mode="normal"
	elseif has("путешеств") or has("timewalking") then mode="timewalking" end
	local size = context:match("%f[%d](%d+)%f[%D]")
	return {id=id, title=title, boss=boss, words=Words(boss), context=context, mode=mode, size=tonumber(size)}
end

local difficulties = {
	[1]="normal",[2]="heroic",[3]="normal",[4]="normal",[5]="heroic",[6]="heroic",
	[7]="finder",[9]="normal",[14]="normal",[15]="heroic",[16]="mythic",[17]="finder",
	[23]="mythic",[24]="timewalking",[33]="timewalking",
}
local sizes = {[3]=10,[4]=25,[5]=10,[6]=25,[9]=40}
local matchesByGoal = setmetatable({}, {__mode="k"})
local function Resolve(g)
	if not statIndex then return end
	local cached = matchesByGoal[g]
	if cached and cached.boss==g.boss and cached.mode==g.difficulty and cached.instance==g.instance and cached.reward==g.reward then
		return cached.id, cached.options
	end
	local name, zone = Normalize(g.boss), Normalize(g.instance)
	local words = Words(name)
	local source, sourceWords = "", {}
	if name=="" and g.kind=="mount" and C_MountJournal.GetMountInfoExtraByID then
		local _,_,text = C_MountJournal.GetMountInfoExtraByID(g.reward)
		source = " "..Normalize(text).." "
		sourceWords = Words(source)
	end
	local options, best, points, tie, specific = {}, nil, 0, false, false
	local mode = difficulties[g.difficulty]
	for _, s in ipairs(statIndex) do
		local exact = name==s.boss
		local fromSource = name=="" and #s.boss>=5 and (source:find(" "..s.boss.." ",1,true) or ContainsBoss(sourceWords,s.words))
		if exact or fromSource or ContainsBoss(words,s.words) or ContainsBoss(s.words,words) then
			local zoneMatch = zone~="" and s.context:find(zone,1,true)
			if s.mode or s.size then specific=true end
			local score = (exact and 8 or 2) + (zoneMatch and 8 or 0)
			local valid = (not s.mode or not mode or s.mode==mode) and
				(not s.size or not sizes[g.difficulty] or s.size==sizes[g.difficulty])
			if valid then
				options[#options+1]=s
				if s.mode and mode then score=score+4 end
				if s.size and sizes[g.difficulty] then score=score+2 end
				if score>points then best,points,tie=s,score,false
				elseif score==points and best.id~=s.id then tie=true end
			end
		end
	end
	if best and not best.mode and not best.size and specific and mode and mode~="normal" then best=nil end
	if tie then best=nil end
	if name=="" and #options~=1 then best=nil end
	best=best and best.id
	if source~="  " then
		matchesByGoal[g]={boss=g.boss,mode=g.difficulty,instance=g.instance,reward=g.reward,id=best,options=options}
	end
	return best,options
end

local ReadStatistics
local function SaveStatistic(id, value)
	if not canaccessvalue(value) then return end
	local n = type(value)=="number" and value or type(value)=="string" and tonumber((value:gsub("[^0-9]", "")))
	if n then
		player.kills = player.kills or {}
		player.kills[id] = n
	end
end

local function KillTotal(goal,id)
	local total, known, eligible = 0, 0, 0
	for index, guid in ipairs(db.order) do
		if goal.limit == 0 or index <= goal.limit then
			local c = db.characters[guid]
			local n = c.kills and c.kills[id]
			eligible = eligible + 1
			if n then total, known = total+n, known+1 end
		end
	end
	return known>0 and total or "—", known, eligible
end

local function StartIndex()
	if scanning or statIndex or not GetStatisticsCategoryList or not GetCategoryNumAchievements
		or not GetAchievementInfo or not C_Timer or (retryAfter and GetServerTime()<retryAfter) then return end
	local categories = GetStatisticsCategoryList()
	if not categories or #categories==0 then return end
	scanning=true
	local result, seen, category, index, count = {}, {}, 1, 1, nil
	local function Step()
		if InCombatLockdown() then scanning=false; return end
		for i=1,60 do
			local cat=categories[category]
			if not cat then
				scanning=false
				if #result==0 then retryAfter=GetServerTime()+30; return end
				statIndex=result
				ReadStatistics()
				if window and window:IsShown() then render() end
				return
			end
			count=count or GetCategoryNumAchievements(cat) or 0
			if index>count then
				category,index,count=category+1,1,nil
			else
				local value,skip,id=GetStatistic(cat,index)
				index=index+1
				if id and id>0 and not skip and not seen[id] then
					seen[id]=true
					local _,title=GetAchievementInfo(id)
					local s=title and ParseStat(id,title)
					if s then
						result[#result+1]=s
						SaveStatistic(id,value)
					end
				end
			end
		end
		C_Timer.After(0,Step)
	end
	C_Timer.After(0,Step)
end

local function StatID(g)
	if g.statID then return g.statID end
	if not g.boss and g.kind ~= "mount" then return end
	local item = g.item
	if g.kind == "mount" then
		item = mountItems[g.reward]
		if not item then
			for key in pairs(killStats) do
				if C_MountJournal.GetMountFromItem(key) == g.reward then
					item, mountItems[g.reward] = key, key
					break
				end
			end
		end
	end
	local modes = killStats[item]
	if modes and modes[g.difficulty] then return modes[g.difficulty] end
	return Resolve(g)
end

ReadStatistics = function()
	if not GetStatistic or InCombatLockdown() then return end
	StartIndex()
	player.kills = player.kills or {}
	local read = {}
	for _, g in ipairs(db.goals) do
		local id = StatID(g)
		if id and not read[id] then
			read[id] = true
			SaveStatistic(id,GetStatistic(id))
		end
	end
end

local function ReadAccount()
	ReadStatistics()
	local now = GetServerTime()
	local w = Weekly(player, now) or {expires=ResetAt(), checks={}}
	player.weekly = w
	local map = C_MythicPlus.GetOwnedKeystoneChallengeMapID and C_MythicPlus.GetOwnedKeystoneChallengeMapID()
	player.keyName = map and map > 0 and C_ChallengeMode.GetMapUIInfo(map) or nil
	local rating = C_PlayerInfo and C_PlayerInfo.GetPlayerMythicPlusRatingSummary and C_PlayerInfo.GetPlayerMythicPlusRatingSummary("player")
	if rating then player.rating = rating.currentSeasonScore end
	if C_WeeklyRewards then
		local types = Enum.WeeklyRewardChestThresholdType
		local activities = C_WeeklyRewards.GetActivities()
		if activities and #activities > 0 then
			local vault = {slots=0, total=0}
			for _, a in ipairs(activities) do
				local category = a.type == types.Raid and "raid" or a.type == types.Activities and "dungeons"
					or (a.type == types.World or a.type == types.Delve) and "world"
				if category and a.threshold and a.threshold > 0 then
					local progress = a.progress or 0
					vault.total = vault.total + 1
					if progress >= a.threshold then vault.slots = vault.slots + 1 end
					if not vault[category] or vault[category].cap < a.threshold then
						vault[category] = {count=progress, cap=a.threshold}
					end
				end
			end
			if vault.total > 0 then w.vault = vault end
		end
		w.reward = C_WeeklyRewards.HasAvailableRewards()
	end
	if C_MythicPlus.GetRunHistory then
		local runs = C_MythicPlus.GetRunHistory(false, false)
		if runs then w.keys = #runs end
	end
	for _, task in ipairs(db.tasks) do
		if task.quest then w.checks[task.id] = C_QuestLog.IsQuestFlaggedCompleted(task.quest) end
	end
	if C_CurrencyInfo then
		local list = {}
		local function Add(id)
			local c = id and C_CurrencyInfo.GetCurrencyInfo(id)
			if c and c.name and c.discovered ~= false then
				list[#list+1] = {name=c.name, amount=c.quantity, icon=c.iconFileID,
					earned=c.quantityEarnedThisWeek, cap=c.maxWeeklyQuantity, max=c.maxQuantity}
			end
		end
		for i=1, 3 do
			local c = C_CurrencyInfo.GetBackpackCurrencyInfo(i)
			if c then Add(c.currencyTypesID or c.currencyID) end
		end
		if #list == 0 and C_CurrencyInfo.GetCurrencyListSize then
			for i=1,C_CurrencyInfo.GetCurrencyListSize() do
				local info = C_CurrencyInfo.GetCurrencyListInfo(i)
				if info and not info.isHeader and info.quantity and info.quantity > 0 then
					local link = C_CurrencyInfo.GetCurrencyListLink(i)
					if link then Add(tonumber(link:match("currency:(%d+)"))) end
					if #list == 3 then break end
				end
			end
		end
		player.currencies = list
	end
end

local function CountKill(boss, difficulty, map)
	if not map then return end
	local now = GetServerTime()
	for i, guid in ipairs(db.order) do
		if db.characters[guid] == player then
			for _, g in ipairs(db.goals) do
				if (g.limit == 0 or i <= g.limit) and g.map == map and g.difficulty == difficulty
					and (g.boss or g.finalBoss) == boss then
					local s = g.stats or {total=0, first=now}
					g.stats = s
					if not s.expires or s.expires <= now then
						s.expires, s.week, s.chars = ResetAt(), 0, {}
					end
					if not s.chars[guid] or now-s.chars[guid] > 5 then
						s.total, s.week, s.last = s.total+1, s.week+1, now
						s.chars[guid] = now
					end
				end
			end
			break
		end
	end
end

local function RecordBosses()
	if not GetNumSavedWorldBosses then return end
	local bosses = {}
	for i=1, GetNumSavedWorldBosses() do
		local name, _, reset = GetSavedWorldBossInfo(i)
		if name and reset and reset > 0 then bosses[#bosses+1] = {name=name, expires=GetServerTime()+reset} end
	end
	player.worldBosses = bosses
end

-- Older snapshots could capture empty unit data during logout. LiteStats
-- keeps a separate, realm-scoped balance in copper.
local function RepairBalances()
	for _, char in pairs(db.characters) do
		if char.name and (char.gold == nil or (char.gold == 0 and char.ilvl == 0)) then
			local name, realm = char.name:match("^([^-]+)%-(.+)$")
			local roster = realm and BorealUIStats and BorealUIStats[realm]
			local stats = roster and roster[name]
			if stats and type(stats.Gold) == "number" then
				char.gold = math.floor(stats.Gold / 10000)
			end
			if char.ilvl == 0 then char.ilvl = nil end
		end
	end
end

local leavingWorld = false
local function RefreshEquippedLevel()
	if leavingWorld or InCombatLockdown() then return end
	local _, equipped = GetAverageItemLevel()
	if equipped and equipped > 0 then
		player.ilvl = math.floor(equipped + 0.5)
	end
end

local function Snapshot(light)
	if leavingWorld then return end
	local _, equipped = GetAverageItemLevel()
	local money, level = GetMoney(), UnitLevel("player")
	if not level or level <= 0 or not money then return end
	if money == 0 and (not equipped or equipped == 0) and (player.gold or 0) > 0 then return end
	player.level = level
	if equipped and equipped > 0 then player.ilvl = math.floor(equipped + 0.5) end
	player.gold = math.floor(money / 10000)
	player.key = C_MythicPlus.GetOwnedKeystoneLevel()
	player.seen = GetServerTime()
	if not light then ReadAccount() end
	player.items = {}
	for _, goal in ipairs(db.goals) do
		if goal.item then
			player.items[goal.item] = C_Item.GetItemCount(goal.item, true)
		end
	end
end

local function ReadLocks()
	local now = GetServerTime()
	local locks = {}
	for i = 1, GetNumSavedInstances() do
		local name, _, reset, difficulty, locked, extended, _, _, _, _, total, progress, _, map = GetSavedInstanceInfo(i)
		if name and (locked or extended) and reset and reset > 0 then
			local bosses = {}
			for j = 1, total or 0 do
				local boss, _, killed = GetSavedInstanceEncounterInfo(i, j)
				if boss and killed ~= nil then bosses[boss] = killed end
			end
			table.insert(locks, {name = name, map = map, difficulty = difficulty, bosses = bosses,
				total = total or 0, progress = progress or 0, expires = now + reset})
		end
	end
	player.locks = locks
	RecordBosses()
	player.week = now + C_DateAndTime.GetSecondsUntilWeeklyReset()
	player.day = now + GetQuestResetTime()
end

local function Owned(goal)
	if goal.kind == "mount" then return select(11, C_MountJournal.GetMountInfoByID(goal.reward)) end
	if goal.kind == "toy" then return PlayerHasToy(goal.reward) end
	if goal.kind == "look" then
		for _, id in ipairs(C_TransmogCollection.GetAllAppearanceSources(goal.reward) or {}) do
			local source = C_TransmogCollection.GetSourceInfo(id)
			if source and source.isCollected then return true end
		end
	end
end

local function Progress(char, goal, now)
	if goal.kind and not goal.instance then
		return goal.owned and L("Collected", "Получено") or L("Missing", "Не получено")
	end
	if not goal.instance then
		local count = char.items[goal.item]
		if count == nil then return unknown end
		return count > 0 and "|cff71de99"..count.."|r" or "0"
	end
	local run = char.runs and char.runs[goal.map]
	if goal.difficulty == 1 and run and run.expires > now then
		if goal.boss and run.kills[goal.boss] then return done end
		if not goal.boss and run.finished then return done end
	end
	local expires = goal.daily and char.day or char.week
	for _, lock in ipairs(char.locks or {}) do
		local same = lock.map and lock.map > 0 and goal.map and goal.map > 0
		if (same and lock.map == goal.map or not same and lock.name == goal.instance)
			and lock.difficulty == goal.difficulty and lock.expires > now then
			if goal.boss then
				local killed = lock.bosses[goal.boss]
				if killed == nil then return unknown end
				return killed and done or available
			end
			if lock.total == 0 then return unknown end
			if lock.progress >= lock.total then return done end
			return lock.progress.."/"..lock.total
		end
	end
	if goal.difficulty == 1 then return L("Repeatable", "Повторяемое") end
	if not expires or expires <= now then return unknown end
	return available
end

local function Update()
	if window and window:IsShown() then render() end
end

local editingGoal
local function ArchiveMounts()
	if editingGoal or InCombatLockdown() then return end
	for i = #db.goals, 1, -1 do
		local g = db.goals[i]
		local mount = g.kind == "mount" and g.reward or (not g.kind and g.item and C_MountJournal.GetMountFromItem(g.item))
		if mount and mount > 0 and not g.keep then
			local name, _, _, _, _, _, _, _, _, _, collected = C_MountJournal.GetMountInfoByID(mount)
			if name and collected then
				g.archived, g.owned = GetServerTime(), true
				table.insert(db.archive, 1, table.remove(db.goals, i))
				print("|cff80dfffBorealUI|r  "..L("Mount collected", "Маунт получен").." — "..name.." · "..L("Attempts", "Попытки").." "..(g.stats and g.stats.total or 0))
			end
		end
	end
end

events:RegisterEvent("PLAYER_LOGIN")
events:SetScript("OnEvent", function(self, event, ...)
	if event == "PLAYER_LOGIN" then
		BorealUIDashboardDB = BorealUIDashboardDB or {characters = {}, order = {}, goals = {}}
		db = BorealUIDashboardDB
		InitAccount()
		RepairBalances()
		local id = UnitGUID("player")
		if not db.characters[id] then
			table.insert(db.order, id)
			db.characters[id] = {}
		end
		player = db.characters[id]
		player.name = UnitName("player").."-"..GetRealmName()
		player.class = select(2, UnitClass("player"))
		for _, name in ipairs({"PLAYER_ENTERING_WORLD", "PLAYER_LEAVING_WORLD", "UPDATE_INSTANCE_INFO", "PLAYER_LOGOUT",
			"PLAYER_EQUIPMENT_CHANGED", "PLAYER_AVG_ITEM_LEVEL_UPDATE", "PLAYER_MONEY", "BAG_UPDATE_DELAYED", "PLAYER_REGEN_ENABLED",
			"WEEKLY_REWARDS_UPDATE", "QUEST_TURNED_IN", "CURRENCY_DISPLAY_UPDATE", "CHALLENGE_MODE_COMPLETED",
			"ENCOUNTER_END", "NEW_MOUNT_ADDED", "TOYS_UPDATED", "TRANSMOG_COLLECTION_UPDATED", "GET_ITEM_INFO_RECEIVED"}) do
			self:RegisterEvent(name)
		end
	end
	if not player then return end
	if event == "PLAYER_LEAVING_WORLD" or event == "PLAYER_LOGOUT" then
		leavingWorld = true
		return
	end
	if event == "PLAYER_ENTERING_WORLD" then
		leavingWorld = false
		C_Timer.After(6, function()
			if leavingWorld or InCombatLockdown() then return end
			if not statIndex then retryAfter=nil end
			ReadStatistics()
			Update()
		end)
	end
	if leavingWorld then return end
	if event == "PLAYER_AVG_ITEM_LEVEL_UPDATE" then
		if InCombatLockdown() then return end
		RefreshEquippedLevel()
		Update()
		return
	end
	if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_EQUIPMENT_CHANGED" then
		C_Timer.After(2, function()
			if leavingWorld or InCombatLockdown() then return end
			RefreshEquippedLevel()
			if event == "PLAYER_ENTERING_WORLD" then ReadStatistics() end
			Update()
		end)
	end
	if event == "GET_ITEM_INFO_RECEIVED" then
		local itemID, success = ...
		if success and window and window:IsShown() and canaccessvalue(itemID) then
			for _, goal in ipairs(db.goals) do
				if goal.item == itemID then Update(); break end
			end
		end
		return
	end
	if event == "ENCOUNTER_END" then
		local _, boss, difficulty, _, success = ...
		if canaccessvalue(success) and success == 1 and canaccessvalue(boss) and boss and canaccessvalue(difficulty) then
			local map = select(8, GetInstanceInfo())
			if canaccessvalue(map) then CountKill(boss, difficulty, map) end
		end
		if canaccessvalue(difficulty) and difficulty == 1 and canaccessvalue(success) and success == 1
			and canaccessvalue(boss) and boss then
			local map = select(8, GetInstanceInfo())
			if map then
				local now = GetServerTime()
				player.runs = player.runs or {}
				local run = player.runs[map]
				if not run or run.expires <= now then
					run = {expires = now + GetQuestResetTime(), kills = {}}
					player.runs[map] = run
				end
				run.kills[boss] = true
				for _, goal in ipairs(db.goals) do
					if goal.map == map and goal.finalBoss == boss then run.finished = true end
				end
			end
		end
		C_Timer.After(2, function()
			RequestRaidInfo()
		end)
		return
	end
	if event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then RequestRaidInfo() end
	if InCombatLockdown() then return end
	if event == "NEW_MOUNT_ADDED" or event == "PLAYER_ENTERING_WORLD" or event == "PLAYER_REGEN_ENABLED" then ArchiveMounts() end
	if event == "UPDATE_INSTANCE_INFO" then ReadLocks() end
	Snapshot(event == "PLAYER_MONEY" or event == "PLAYER_EQUIPMENT_CHANGED" or event == "BAG_UPDATE_DELAYED")
	Update()
end)

local function Label(parent, x, y, width, text, font)
	local label = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
	label:SetPoint("TOPLEFT", x, -y)
	label:SetSize(width, 22)
	label:SetJustifyH("LEFT")
	label:SetWordWrap(false)
	label:SetText(text)
	return label
end

local function Button(parent, x, y, width, text, click)
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	button:SetPoint("TOPLEFT", x, -y)
	button:SetSize(width, 24)
	button:SetText(text)
	button:SkinButton()
	button:SetScript("OnClick", click)
	return button
end

local function Field(parent, x, y, width, title)
	Label(parent, x, y, width, title, "GameFontNormalSmall")
	local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
	box:SetPoint("TOPLEFT", x, -y - 25)
	box:SetSize(width, 23)
	box:SetAutoFocus(false)
	box:SetNumeric(true)
	box:SetMaxLetters(8)
	box:SetScript("OnEnterPressed", box.ClearFocus)
	box:SetScript("OnEscapePressed", box.ClearFocus)
	BorealUI[1].SkinEditBox(box)
	return box
end

local function GoalName(goal)
	if goal.kind then
		local name = goal.item and C_Item.GetItemNameByID(goal.item) or goal.title
		return (goal.owned and "|cff71de99+ |r" or "")..name
	end
	if not goal.item then return goal.boss or goal.instance end
	local mount = C_MountJournal.GetMountFromItem(goal.item)
	if mount then
		local name, _, _, _, _, _, _, _, _, _, collected = C_MountJournal.GetMountInfoByID(mount)
		if name then return (collected and "|cff71de99+ |r" or "")..name end
	end
	return C_Item.GetItemNameByID(goal.item) or ("ID "..goal.item)
end

local function Difficulty(goal)
	if goal.kind and not goal.instance then return L("Collection", "Коллекция") end
	if not goal.instance then return L("Item count", "Количество") end
	return GetDifficultyInfo(goal.difficulty) or tostring(goal.difficulty)
end

local catalog
local function GetCatalog()
	if catalog then return catalog end
	if not EJ_GetNumTiers then C_AddOns.LoadAddOn("Blizzard_EncounterJournal") end
	if not EJ_GetNumTiers then return {} end
	local previous = EJ_GetCurrentTier and EJ_GetCurrentTier()
	local tiers = {}
	for tier = EJ_GetNumTiers(), 1, -1 do
		EJ_SelectTier(tier)
		local expansion = {name = EJ_GetTierInfo(tier), raids = {}, dungeons = {}}
		for _, raid in ipairs({true, false}) do
			local entries = raid and expansion.raids or expansion.dungeons
			for index = 1, 100 do
				local journal, name, _, _, _, _, _, _, _, _, map = EJ_GetInstanceByIndex(index, raid)
				if not journal then break end
				if name then
					table.insert(entries, {journal = journal, instance = name, map = map, raid = raid, tier = tier})
				end
			end
		end
		table.insert(tiers, expansion)
	end
	if previous and previous > 0 then EJ_SelectTier(previous) end
	if #tiers > 0 then catalog = tiers end
	return tiers
end

local function FindInstance(map)
	for _, expansion in ipairs(GetCatalog()) do
		for _, list in ipairs({expansion.raids, expansion.dungeons}) do
			for _, entry in ipairs(list) do
				if entry.map == map then return CopyTable(entry) end
			end
		end
	end
end

local function JournalReady()
	if InCombatLockdown() or (EncounterJournal and EncounterJournal:IsShown()) then
		UIErrorsFrame:AddMessage(L("Close the Adventure Guide and leave combat first.", "Закройте журнал приключений и выйдите из боя."), 1, .5, .2)
		return false
	end
	return true
end

local function InstanceMenu(owner, choose)
	if not JournalReady() then return end
	MenuUtil.CreateContextMenu(owner, function(_, menu)
		for _, tier in ipairs(GetCatalog()) do
			local expansion = menu:CreateButton(tier.name)
			for _, raid in ipairs({true, false}) do
				local entries = raid and tier.raids or tier.dungeons
				if #entries > 0 then
					local section = expansion:CreateButton(raid and L("Raids", "Рейды") or L("Dungeons", "Подземелья"))
					for _, instance in ipairs(entries) do
						section:CreateButton(instance.instance, function() choose(CopyTable(instance)) end)
					end
				end
			end
		end
	end)
end

local function Encounters(goal, valid)
	local previous = EJ_GetCurrentTier and EJ_GetCurrentTier()
	local selected = EJ_GetCurrentInstance and EJ_GetCurrentInstance()
	if goal.tier then EJ_SelectTier(goal.tier) end
	EJ_SelectInstance(goal.journal)
	if valid and EJ_IsValidInstanceDifficulty then
		for _, id in ipairs(goal.raid and {14,15,16,17,3,4,5,6,7,9,33} or {1,2,23,24}) do
			if EJ_IsValidInstanceDifficulty(id) then table.insert(valid, id) end
		end
	end
	local bosses = {}
	for i = 1, 100 do
		local name = EJ_GetEncounterInfoByIndex(i, goal.journal)
		if not name then break end
		table.insert(bosses, name)
	end
	if previous and previous > 0 then EJ_SelectTier(previous) end
	if selected and selected > 0 then EJ_SelectInstance(selected) end
	return bosses
end
-- Map ID, encounter position in the journal, difficulty, reward item.
local presets = {
	{2450, 10, 16, 186642, L("Vengeance", "Месть")},
	{631, 12, 6, 50818, L("Invincible", "Непобедимый")},
	{550, 4, 4, 32458, L("Ashes of Al'ar", "Пепел Ал'ара")},
	{249, 1, 3, 49636, L("Onyxian Drake", "Дракон Ониксии")},
	{556, 2, 2, 32768, L("Raven Lord", "Повелитель воронов")},
	{1098, 6, 3, 95059, L("Clutch of Ji-Kun", "Потомство Цзи-Кунь")},
}

-- Match actual drops, not just the modes supported by the instance.
local function DropModes(entry, boss, item, mount)
	if not entry.journal or not (item or mount) or InCombatLockdown()
		or (EncounterJournal and EncounterJournal:IsShown()) then return end
	local tier = EJ_GetCurrentTier and EJ_GetCurrentTier()
	local selected = EJ_GetCurrentInstance and EJ_GetCurrentInstance()
	local old = EJ_GetDifficulty and EJ_GetDifficulty()
	local modes, source, multiple = {}, nil, false
	local function Scan()
		EJ_SelectTier(entry.tier)
		EJ_SelectInstance(entry.journal)
		for _, id in ipairs(entry.raid and {14,15,16,17,3,4,5,6,7,9,33} or {1,2,23,24}) do
			if EJ_IsValidInstanceDifficulty(id) then
				EJ_SetDifficulty(id)
				local found = false
				if EJ_GetDifficulty() == id then
					for i = 1, EJ_GetNumLoot() do
						local loot = C_EncounterJournal.GetLootInfoByIndex(i)
						local key = loot and loot.itemID
						if key and (key == item or mount and C_MountJournal.GetMountFromItem(key) == mount) then
							local name = loot.encounterID and EJ_GetEncounterInfo(loot.encounterID)
							if not boss or boss == name then
								found = true
								if source and source ~= name then multiple = true end
								source = name
							end
						end
					end
				end
				if found then table.insert(modes, id) end
			end
		end
	end
	if old and EJ_SetDifficulty and EJ_IsValidInstanceDifficulty and C_EncounterJournal and C_EncounterJournal.GetLootInfoByIndex then
		local ok = pcall(Scan)
		if tier and tier > 0 then EJ_SelectTier(tier) end
		if selected and selected > 0 then EJ_SelectInstance(selected) end
		if old > 0 then EJ_SetDifficulty(old) end
		if ok and #modes > 0 then
			if multiple then source = nil end
			return modes, source
		end
	end
	-- Single-mode presets remain usable when the journal has no loot cached.
	for _, preset in ipairs(presets) do
		if entry.map == preset[1] and (preset[4] == 186642 or preset[4] == 50818 or preset[4] == 32458 or preset[4] == 32768)
			and (item == preset[4] or mount and C_MountJournal.GetMountFromItem(preset[4]) == mount) then
			local name = Encounters(entry)[preset[2]]
			if name and (not boss or name == boss) then return {preset[3]}, name end
		end
	end
end

-- The current character floats above the saved order only in the UI.
-- Hidden characters stay hidden and goal limits still use saved positions.
local function DisplayRoster()
	local view, rank = {}, {}
	for i,id in ipairs(db.order) do
		rank[id] = i
		if db.characters[id] == player then
			table.insert(view,1,id)
		else
			view[#view+1] = id
		end
	end
	return view, rank
end

local function DisplayName(c)
	return c == player and "|cff80dfff> |r"..c.name or c.name
end

local function FarmSummary(g, now)
	local ready, cleared, missing = 0, 0, 0
	for index, id in ipairs(db.order) do
		if g.limit == 0 or index <= g.limit then
			local status = Progress(db.characters[id], g, now)
			if status == done then cleared = cleared + 1
			elseif status == unknown or not g.instance then missing = missing + 1
			else ready = ready + 1 end
		end
	end
	return ready, cleared, missing
end

local function DateText(time)
	return time and date("%d.%m.%y %H:%M", time) or "—"
end

local function Fraction(n, cap)
	if not n or not cap then return "—" end
	return (n >= cap and "|cff71de99" or "|cffffcd73")..n.."/"..cap.."|r"
end

local function SetupPages(shell, farm)
	local pane = CreateFrame("Frame", nil, shell)
	pane:SetAllPoints(farm)
	local mode, page = 2, 1
	local buttons, rows, headers = {}, {}, {}
	local sub = false
	local summary = Label(pane,20,14,655,"","GameFontHighlight")
	local footer = Label(pane,20,501,710,"","GameFontDisableSmall")
	local pages = Label(pane,805,501,82,"")
	local function Flip(delta)
		page = math.max(1,page+delta)
		render()
	end
	Button(pane,758,500,32,"<",function() Flip(-1) end)
	Button(pane,903,500,32,">",function() Flip(1) end)
	pane:EnableMouseWheel(true)
	pane:SetScript("OnMouseWheel",function(_,delta) Flip(-delta) end)
	local function Select(n, secondary)
		mode, sub, page = n, secondary, 1
		farm:SetShown(mode == 2 and not sub)
		pane:SetShown(mode ~= 2 or sub)
		for i,b in ipairs(buttons) do b:SetEnabled(i ~= mode or sub) end
		render()
	end
	for i, title in ipairs({L("Overview","Обзор"),L("Farm","Фарм"),L("Weekly","Еженедельное")}) do
		buttons[i] = Button(shell,310+(i-1)*141,12,135,title,function() Select(i,false) end)
	end
	Button(shell,743,12,146,L("Archive","Архив"),function() Select(2,true) end)
	local toggle = Button(pane,750,12,185,"",function() Select(mode,not sub) end)
	local function Restore(id)
		db.hidden[id] = nil
		table.insert(db.order,id)
		render()
	end
	local manage = Button(pane,596,12,148,L("Hidden","Скрытые"),function(owner)
		MenuUtil.CreateContextMenu(owner,function(_,menu)
			for id in pairs(db.hidden) do
				menu:CreateButton(db.characters[id].name,function() Restore(id) end)
			end
		end)
	end)
	local function InsertCharacter(id)
		local at = 1
		while db.order[at] and db.pinned[db.order[at]] do at = at+1 end
		table.insert(db.order,at,id)
	end
	local function CharacterMenu(owner,id)
		MenuUtil.CreateContextMenu(owner,function(_,menu)
			menu:CreateTitle(db.characters[id].name)
			if mode == 3 then
				for _, task in ipairs(db.tasks) do
					local w = Weekly(db.characters[id],GetServerTime())
					local checked = w and w.checks[task.id]
					local group = menu:CreateButton((checked and "[+] " or "[ ] ")..task.name)
					if not task.quest then
						group:CreateButton(checked and L("Undo","Снять отметку") or L("Complete","Выполнено"),function()
							local c = db.characters[id]
							local current = Weekly(c,GetServerTime()) or {expires=ResetAt(),checks={}}
							c.weekly = current
							current.checks[task.id] = not current.checks[task.id]
							render()
						end)
					end
					group:CreateButton(L("Remove for everyone","Удалить для всех"),function()
						for k,t in ipairs(db.tasks) do
							if t == task then
								table.remove(db.tasks,k)
								for _, c in pairs(db.characters) do if c.weekly then c.weekly.checks[t.id] = nil end end
								break
							end
						end
						render()
					end)
				end
				if #db.tasks == 0 then menu:CreateTitle(L("Add a task above","Добавьте задачу вверху")) end
				return
			end
			menu:CreateButton(db.pinned[id] and L("Unpin","Открепить") or L("Pin","Закрепить"),function()
				for i,key in ipairs(db.order) do if id == key then table.remove(db.order,i); break end end
				db.pinned[id] = not db.pinned[id] or nil
				InsertCharacter(id)
				render()
			end)
			menu:CreateButton(L("Hide","Скрыть"),function()
				for i,key in ipairs(db.order) do if id == key then table.remove(db.order,i); break end end
				db.hidden[id], db.pinned[id] = true, nil
				render()
			end)
		end)
	end
	local task = CreateFrame("EditBox",nil,pane,"InputBoxTemplate")
	task:SetPoint("TOPLEFT",389,-13)
	task:SetSize(349,23)
	task:SetMaxLetters(60)
	task:SetAutoFocus(false)
	task:SetScript("OnEscapePressed",task.ClearFocus)
	BorealUI[1].SkinEditBox(task)
	local function AddTask()
		local name = strtrim(task:GetText()):gsub("|","")
		if name == "" then return end
		local quest = tonumber(name:match("^#(%d+)$"))
		if quest and (quest < 1 or quest > 9999999) then return end
		for _,t in ipairs(db.tasks) do if t.name == name or quest and t.quest == quest then return end end
		db.nextTask = db.nextTask + 1
		if quest then name = name.." "..(C_QuestLog.GetTitleForQuestID(quest) or "") end
		table.insert(db.tasks,{name=name,id=db.nextTask,quest=quest})
		task:SetText("")
		task:ClearFocus()
		if not InCombatLockdown() then ReadAccount() end
		render()
	end
	task:SetScript("OnEnterPressed",AddTask)
	local add = Button(pane,750,12,185,L("+ Weekly task","+ Задача на неделю"),AddTask)
	local overview = {{167,L("Character","Персонаж")},{43,L("Lvl","Ур.")},{56,"ilvl"},{79,L("Rating","Рейтинг")},{209,L("Keystone","Ключ")},{94,L("Vault","Хранилище")},{99,L("Gold","Золото")},{154,L("Last seen","Обновлено")}}
	local weekly = {{175,L("Character","Персонаж")},{72,L("Raid","Рейд")},{105,L("Dungeons","Подземелья")},{62,"M+"},{145,L("World / delves","Мир и вылазки")},{111,L("World bosses","Мир. боссы")},{104,L("Vault","Хранилище")},{118,L("Tasks","Задачи")}}
	local archive = {{234,L("Reward","Награда")},{195,L("Boss","Босс")},{97,L("Attempts","Попытки")},{128,L("First","Первая")},{128,L("Last","Последняя")},{128,L("Collected","Получено")}}
	local currency = {{180,L("Character","Персонаж")},{245,L("Currency 1","Валюта 1")},{245,L("Currency 2","Валюта 2")},{245,L("Currency 3","Валюта 3")}}
	for j=1,8 do headers[j]=Label(pane,0,0,90,"","GameFontNormal") end
	for i=1,10 do
		local row = CreateFrame("Button",nil,pane)
		row:SetPoint("TOPLEFT",16,-(83+(i-1)*40))
		row:SetSize(923,38)
		local bg = row:CreateTexture(nil,"BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(.48,.65,.81,i%2==1 and .11 or .045)
		row.cells = {}
		for j=1,8 do row.cells[j]=Label(row,0,0,90,"","GameFontHighlightSmall") end
		row:SetScript("OnClick",function(self)
			if mode ~= 2 then CharacterMenu(self,self.id); return end
			local g = self.goal
			MenuUtil.CreateContextMenu(self,function(_,menu)
				menu:CreateButton(L("Restore tracking","Вернуть в отслеживание"),function()
					for k,v in ipairs(db.archive) do
						if v == g then
							g.keep = true
							table.insert(db.goals,table.remove(db.archive,k))
							ReadStatistics()
							Select(2,false)
							break
						end
					end
				end)
			end)
		end)
		row:SetScript("OnEnter",function(self)
			GameTooltip:SetOwner(self,"ANCHOR_RIGHT")
			GameTooltip:SetText(self.cells[1]:GetText())
			for _, line in ipairs(self.lines) do GameTooltip:AddLine(line,1,1,1,true) end
			GameTooltip:Show()
		end)
		row:SetScript("OnLeave",GameTooltip_Hide)
		rows[i]=row
	end
	local function Place(label,x,y,width,text)
		label:ClearAllPoints()
		label:SetPoint("TOPLEFT",x,-y)
		label:SetWidth(width-5)
		label:SetText(text or "—")
	end
	local function Values(row,c,now)
		local w = Weekly(c,now)
		local v = w and w.vault
		local vault = v and Fraction(v.slots,v.total) or "—"
		local name = (db.pinned[row.id] and "|cffffcc55* |r" or "")..DisplayName(c)
		local lines = row.lines
		if w and w.reward then vault = vault.." |cff71de99!|r"; lines[#lines+1]=L("Reward available","Награда доступна") end
		if mode == 3 then
			local completed,bosses=0,0
			for _,b in ipairs(c.worldBosses or {}) do
				if b.expires > now then bosses=bosses+1; lines[#lines+1]=b.name end
			end
			for _,lock in ipairs(c.locks or {}) do
				if lock.expires > now then lines[#lines+1]=lock.name.." · "..lock.progress.."/"..lock.total end
			end
			for _, t in ipairs(db.tasks) do
				local check = w and w.checks[t.id]
				if check then completed=completed+1 end
				lines[#lines+1]=(check and "[+] " or "[ ] ")..t.name
			end
			local function Bar(k) return v and v[k] and Fraction(v[k].count,v[k].cap) or "—" end
			return {name,Bar("raid"),Bar("dungeons"),w and w.keys or "—",Bar("world"),c.week and c.week>now and bosses or "—",vault,w and #db.tasks>0 and Fraction(completed,#db.tasks) or "—"}
		end
		if sub then
			local values={name}
			for j,a in ipairs(c.currencies or {}) do
				local text = a.name.."  "..a.amount
				if a.max and a.max>0 then text=text.."/"..a.max end
				if a.cap and a.cap>0 then text=text.."  ·  "..(w and Fraction(a.earned,a.cap) or "—") end
				values[j+1]=text
				lines[#lines+1]=text
			end
			return values
		end
		local key = w and c.key and c.key>0 and "+"..c.key.." "..(c.keyName or "") or "—"
		lines[#lines+1]=key
		return {name,c.level,c.ilvl,c.rating or "—",key,vault,BreakUpLargeNumbers(c.gold or 0),DateText(c.seen)}
	end
	RefreshPages = function(now, roster)
		if mode==2 and not sub then return end
		local schema = mode==2 and archive or mode==3 and weekly or sub and currency or overview
		local list = mode==2 and db.archive or roster
		local count = math.max(1,math.ceil(#list/10))
		page = math.min(count,page)
		pages:SetText(page.." / "..count)
		local seconds=C_DateAndTime.GetSecondsUntilWeeklyReset()
		local reset=L("Reset in ","До сброса ")..math.floor(seconds/86400)..L("d ","д ")..math.floor(seconds/3600%24)..L("h ","ч ")..math.floor(seconds/60%60)..L("m","м")
		toggle:SetShown(mode==1)
		toggle:SetText(sub and L("Overview","К обзору") or L("Currencies","Валюты"))
		manage:SetShown(mode==1)
		manage:SetEnabled(next(db.hidden)~=nil)
		add:SetShown(mode==3)
		task:SetShown(mode==3)
		summary:SetText(mode==3 and L("Task name or #questID","Название задачи или #ID задания") or mode==2 and L("Collected mounts","Получено маунтов").."  "..#list or L("Characters","Персонажи").."  "..#list.."     "..reset)
		footer:SetText(mode==3 and reset..L("   ·   Click a character for tasks","   ·   Нажмите на персонажа для отметки задач") or mode==2 and L("Click a mount to resume tracking","Нажмите на маунта, чтобы вернуть его в отслеживание") or sub and L("Backpack currencies · balance and weekly progress","Валюты рюкзака · запас и недельный прогресс") or L("Click a character to pin or hide · ! Reward available","Нажмите на персонажа для закрепления или скрытия · ! Доступна награда"))
		local x=24
		for j,label in ipairs(headers) do
			local col=schema[j]
			label:SetShown(col~=nil)
			if col then Place(label,x,52,col[1],col[2]); x=x+col[1] end
		end
		for i,row in ipairs(rows) do
			local id=list[(page-1)*10+i]
			row:SetShown(id~=nil)
			if id then
				row.lines,row.id={},id
				local values
				if mode==2 then
					row.goal=id
					local s=id.stats or {}
					values={GoalName(id),id.boss or id.instance or "—",s.total or 0,DateText(s.first),DateText(s.last),DateText(id.archived)}
				else values=Values(row,db.characters[id],now) end
				x=8
				for j,label in ipairs(row.cells) do
					local col=schema[j]
					label:SetShown(col~=nil)
					if col then Place(label,x,8,col[1],values[j]); x=x+col[1] end
				end
			end
		end
	end
	pane:Hide()
	buttons[2]:SetEnabled(false)
	local elapsed = 0
	shell:SetScript("OnUpdate",function(_,dt)
		elapsed = elapsed + dt
		if elapsed < 30 or InCombatLockdown() then return end
		elapsed = 0
		if not Weekly(player,GetServerTime()) then
			ReadAccount()
			RequestRaidInfo()
		end
		render()
	end)
end

local function CreateWindow()
	window = CreateFrame("Frame", "BorealUIDashboard", UIParent, "BackdropTemplate")
	window:SetSize(956, 598)
	window:SetPoint("CENTER")
	window:SetFrameStrata("DIALOG")
	window:SetTemplate("Overlay")
	window:SetBackdropColor(.055, .065, .08, .99)
	window:SetClampedToScreen(true)
	window:SetMovable(true)
	window:EnableMouse(true)
	window:RegisterForDrag("LeftButton")
	window:SetScript("OnDragStart", window.StartMoving)
	window:SetScript("OnDragStop", window.StopMovingOrSizing)
	table.insert(UISpecialFrames, window:GetName())
	local shell = window
	local window = CreateFrame("Frame",nil,shell)
	window:SetPoint("TOPLEFT",0,-48)
	window:SetSize(956,550)
	local page, first = 1, 1
	local rows, columns = {}, {}
	local pageSize = 10
	Label(shell, 20, 13, 285, "BorealUI   /   "..ns.dashboardTitle, "GameFontNormalLarge")
	Button(shell, 906, 12, 32, "X", function() shell:Hide() end)
	local summary = Label(window, 20, 43, 890, "", "GameFontHighlightSmall")
	local function ChangePage(delta)
		page = math.min(math.max(1, math.ceil(#db.order / pageSize)), math.max(1, page + delta))
		render()
	end
	local function ShiftGoals(delta)
		first = math.max(1, math.min(math.max(1, #db.goals - 2), first + delta))
		render()
	end
	local roster, rank
	local function CanMove(index, delta)
		local a,b = roster[index],roster[index+delta]
		return a ~= nil and b ~= nil and db.characters[a] ~= player and db.characters[b] ~= player
			and db.pinned[a] == db.pinned[b]
	end
	local function Move(index, delta)
		if not CanMove(index, delta) then return end
		local a,b = rank[roster[index]],rank[roster[index+delta]]
		db.order[a],db.order[b] = db.order[b],db.order[a]
		page = math.ceil((index + delta) / pageSize)
		render()
	end

	local editor = CreateFrame("Frame", nil, window, "BackdropTemplate")
	editor:SetAllPoints()
	editor:SetFrameLevel(window:GetFrameLevel() + 20)
	editor:SetTemplate("Overlay")
	editor:SetBackdropColor(.055, .065, .08, 1)
	editor:EnableMouse(true)
	editor:Hide()
	local draft, editing
	local heading = Label(editor, 26, 20, 700, "", "GameFontNormalLarge")
	local feedback = Label(editor, 26, 392, 890, "", "GameFontNormal")
	local item = Field(editor, 30, 290, 300, L("Reward item ID (optional)", "ID предмета или поводьев (необязательно)"))
	local limit = Field(editor, 375, 290, 290, L("First N characters (0 = all)", "Первые N персонажей (0 — все)"))
	local stat = Field(editor, 690, 290, 228, L("WoW stat ID (blank = auto)", "ID статистики (пусто — авто)"))
	limit:SetMaxLetters(3)
	local preview = Label(editor, 30, 344, 820, "", "GameFontHighlightSmall")
	item:SetScript("OnTextChanged", function(self)
		if not draft then return end
		local id = tonumber(self:GetText())
		draft.item = id and id > 0 and id or nil
		preview:SetText(draft.item and GoalName(draft) or "")
	end)
	local instanceButton, bossButton, difficultyButton, presetButton
	local allBosses = L("All bosses", "Все боссы")
	local function ShowDraft()
		presetButton:SetEnabled(not draft.kind)
		instanceButton:SetText(draft.instance or L("Select instance", "Выбрать рейд или подземелье"))
		bossButton:SetText(draft.boss or allBosses)
		bossButton:SetEnabled(draft.instance ~= nil)
		difficultyButton:SetEnabled(draft.instance ~= nil)
		difficultyButton:SetText(draft.difficulty and Difficulty(draft) or "—")
		item:SetText(draft.item and tostring(draft.item) or "")
		feedback:SetText("")
	end
	local function Edit(index)
		editingGoal = true
		editing = index
		draft = index and CopyTable(db.goals[index]) or {}
		heading:SetText(index and L("Edit goal", "Изменить цель") or L("New goal", "Новая цель"))
		limit:SetText(tostring(draft.limit or 0))
		stat:SetText(tostring(draft.statID or ""))
		item:SetEnabled(not draft.kind)
		ShowDraft()
		if draft.kind then preview:SetText(GoalName(draft)) end
		editor:Show()
	end
	local function ChooseInstance(instance)
		instance.kind, instance.reward, instance.title, instance.item = draft.kind, draft.reward, draft.title, draft.item
		draft = instance
		if not draft.item and not draft.kind then draft.difficulty = instance.raid and 16 or 23 end
		local modes, boss = DropModes(draft, nil, draft.kind ~= "look" and draft.item, draft.kind == "mount" and draft.reward)
		if modes then
			draft.boss = boss
			draft.difficulty = #modes == 1 and modes[1] or nil
		end
		ShowDraft()
	end
	Label(editor, 30, 145, 400, L("Raid or dungeon", "Рейд или подземелье"), "GameFontNormalSmall")
	instanceButton = Button(editor, 30, 170, 415, "", function(owner) InstanceMenu(owner, ChooseInstance) end)
	Label(editor, 470, 145, 420, L("Difficulty", "Сложность"), "GameFontNormalSmall")
	difficultyButton = Button(editor, 470, 170, 320, "", function(owner)
		local modes = DropModes(draft, draft.boss, draft.kind ~= "look" and draft.item, draft.kind == "mount" and draft.reward)
		MenuUtil.CreateContextMenu(owner, function(_, menu)
			local ids = modes or (draft.raid and {14, 15, 16, 17, 3, 4, 5, 6, 7, 9, 33} or {1, 2, 23, 24})
			for _, id in ipairs(ids) do
				local name = GetDifficultyInfo(id)
				if name then
					menu:CreateButton(name.." ("..id..")", function()
						draft.difficulty = id
						ShowDraft()
					end)
				end
			end
		end)
	end)
	Label(editor, 30, 216, 400, L("Encounter", "Босс"), "GameFontNormalSmall")
	bossButton = Button(editor, 30, 241, 415, "", function(owner)
		if not JournalReady() then return end
		local bosses = Encounters(draft)
		MenuUtil.CreateContextMenu(owner, function(_, menu)
			menu:CreateButton(allBosses, function() draft.boss = nil; ShowDraft() end)
			for _, boss in ipairs(bosses) do
				menu:CreateButton(boss, function() draft.boss = boss; ShowDraft() end)
			end
		end)
	end)
	Label(editor, 30, 68, 520, L("Mount presets", "Шаблоны для фарма маунтов"), "GameFontNormalSmall")
	presetButton = Button(editor, 30, 92, 415, L("Choose a mount", "Выбрать маунта"), function(owner)
		if draft.kind then return end
		MenuUtil.CreateContextMenu(owner, function(_, menu)
			for _, preset in ipairs(presets) do
				menu:CreateButton(preset[5], function()
					if not JournalReady() then return end
					local instance = FindInstance(preset[1])
					if not instance then
						feedback:SetText(L("Instance unavailable in the journal.", "В журнале нет этого рейда или подземелья."))
						return
					end
					local boss = Encounters(instance)[preset[2]]
					if not boss then
						ChooseInstance(instance)
						feedback:SetText(L("Select the encounter manually.", "Выберите босса вручную."))
						return
					end
					draft = instance
					draft.boss, draft.difficulty, draft.item = boss, preset[3], preset[4]
					stat:SetText("")
					ShowDraft()
				end)
			end
		end)
	end)
	Button(editor, 640, 495, 135, CANCEL, function() editor:Hide() end)
	Button(editor, 788, 495, 138, SAVE or ACCEPT, function()
		if not draft.instance and not draft.item and not draft.kind then
			feedback:SetText(L("Choose an instance or enter an item ID.", "Выберите рейд, подземелье или укажите ID предмета."))
			return
		end
		if draft.instance and draft.kind ~= "look" then
			local modes, boss = DropModes(draft, draft.boss, draft.item, draft.kind == "mount" and draft.reward)
			if modes then
				draft.boss = draft.boss or boss
				if #modes == 1 then draft.difficulty = modes[1] end
				local valid = false
				for _, id in ipairs(modes) do if id == draft.difficulty then valid = true end end
				if not valid then draft.difficulty = nil end
			end
		end
		if draft.instance and not draft.difficulty then
			ShowDraft()
			feedback:SetText(L("Choose a difficulty for this reward.", "Выберите сложность для этой награды."))
			return
		end
		draft.finalBoss = nil
		if draft.difficulty == 1 and not draft.boss then
			if not JournalReady() then return end
			local bosses = Encounters(draft)
			draft.finalBoss = bosses[#bosses]
		end
		draft.limit = tonumber(limit:GetText()) or 0
		local custom = tonumber(stat:GetText())
		if custom and custom > 0 then
			local _, name, _, _, _, _, _, _, flags = GetAchievementInfo(custom)
			if not name or not flags or bit.band(flags, ACHIEVEMENT_FLAGS_STATISTIC or 1) == 0 then
				feedback:SetText(L("Enter a valid statistic ID.", "Укажите ID статистики WoW или очистите поле."))
				return
			end
			draft.statID = custom
		else
			draft.statID = nil
		end
		draft.daily = draft.difficulty == 2
		local index = editing or #db.goals + 1
		local previous = db.goals[index]
		if previous and (previous.item ~= draft.item or previous.boss ~= draft.boss or previous.map ~= draft.map or previous.difficulty ~= draft.difficulty) then
			draft.stats, draft.keep = nil, nil
		end
		db.goals[index] = draft
		first = math.max(1, index - 2)
		editor:Hide()
		if not InCombatLockdown() then ArchiveMounts(); Snapshot() end
		render()
	end)
	Button(window, 714, 12, 181, L("+ Track goal", "+ Добавить цель"), function() Edit() end)
	local left = Button(window, 637, 12, 30, "<", function() ShiftGoals(-1) end)
	local right = Button(window, 672, 12, 30, ">", function() ShiftGoals(1) end)
	local pages = Label(window, 803, 503, 95, "")
	Button(window, 758, 502, 34, "<", function() ChangePage(-1) end)
	Button(window, 903, 502, 34, ">", function() ChangePage(1) end)
	window:EnableMouseWheel(true)
	window:SetScript("OnMouseWheel", function(_, delta)
		if not editor:IsShown() then ChangePage(-delta) end
	end)
	Label(window, 20, 504, 729, L("Log in on each character to update their data. Click a goal heading to edit it.",
		"Зайдите на каждого персонажа для обновления данных. Нажмите на цель для настройки."), "GameFontDisableSmall")
	local empty = Label(window, 485, 89, 440, L("Add a goal to track boss kills.", "Добавьте цель, чтобы отслеживать убийства боссов."), "GameFontDisable")
	for _, col in ipairs({{81, 154, L("Character", "Персонаж")}, {240, 45, L("Lvl", "Ур.")}, {288, 60, "ilvl"}, {350, 82, L("Gold", "Золото")}, {434, 50, L("Key", "Ключ")}}) do
		Label(window, col[1], 89, col[2], col[3], "GameFontNormal")
	end
	for j = 1, 3 do
		local x = 485 + (j - 1) * 153
		local header = Button(window, x, 76, 149, "", function(owner)
			local index = first + j - 1
			MenuUtil.CreateContextMenu(owner, function(_, menu)
				menu:CreateButton(L("Edit", "Изменить"), function() Edit(index) end)
				local goal=db.goals[index]
				local _,options=Resolve(goal)
				if options and #options>0 then
					local group=menu:CreateButton(L("WoW statistics","Статистика WoW"))
					local function Choose(id)
						goal.statID=id
						ReadStatistics()
						render()
					end
					group:CreateButton(L("Automatic","Автоматически"),function() Choose(nil) end)
					for _,s in ipairs(options) do
						group:CreateButton((StatID(goal)==s.id and "+ " or "")..s.title,function() Choose(s.id) end)
					end
				end
				menu:CreateButton(L("Stop tracking", "Снять с отслеживания"), function()
					table.remove(db.goals, index)
					ShiftGoals(0)
				end)
			end)
		end)
		header:SetScript("OnEnter", function(self)
			local goal = db.goals[first + j - 1]
			if not goal then return end
			GameTooltip:SetOwner(self, "ANCHOR_TOP")
			GameTooltip:SetText(GoalName(goal))
			if goal.instance then
				GameTooltip:AddLine(goal.instance.." · "..Difficulty(goal), 1, 1, 1)
				GameTooltip:AddLine(goal.boss or allBosses)
			end
			GameTooltip:AddLine(goal.limit > 0 and L("First ", "Первые ")..goal.limit or L("All characters", "Все персонажи"))
			if goal.item then GameTooltip:AddLine("ID "..goal.item) end
			local statID = StatID(goal)
			if statID then
				local _, title = GetAchievementInfo(statID)
				GameTooltip:AddLine(L("WoW statistics","Статистика WoW").." #"..statID.." · "..(title or ""),.4,.8,1,true)
				local total, known, eligible = KillTotal(goal,statID)
				GameTooltip:AddLine(L("Kills reported","Убийства по данным WoW").."  "..(known > 0 and total or "—").."  ("..known.."/"..eligible..L(" characters)", " персонажей)"))
			end
			if not statID and (goal.kind=="mount" or goal.boss) then
				local _, options=Resolve(goal)
				if scanning then GameTooltip:AddLine(L("Reading WoW statistics…","Загрузка статистики WoW…"))
				elseif options and #options>0 then GameTooltip:AddLine(L("Click to choose a statistic","Нажмите для выбора счётчика WoW"))
				else GameTooltip:AddLine(L("No matching WoW statistic","Подходящий счётчик WoW не найден")) end
			end
			if goal.boss or goal.finalBoss then
				local now, s = GetServerTime(), goal.stats or {}
				local ready, cleared, missing = FarmSummary(goal,now)
				GameTooltip:AddLine(L("Attempts","Попыток").."  "..(s.total or 0).."   ·   "..L("This week","За неделю").."  "..(s.expires and s.expires>now and s.week or 0))
				GameTooltip:AddLine(L("Available","Доступно").."  "..ready.."   ·   "..L("Cleared","Пройдено").."  "..cleared.."   ·   "..L("Unknown","Нет данных").."  "..missing)
				GameTooltip:AddLine(L("First","Первая").."  "..DateText(s.first).."   ·   "..L("Last","Последняя").."  "..DateText(s.last))
			end
			GameTooltip:Show()
		end)
		header:SetScript("OnLeave", GameTooltip_Hide)
		columns[j] = {header = header, detail = Label(window, x + 3, 102, 146, "", "GameFontDisableSmall")}
	end
	for i = 1, pageSize do
		local y = 133 + (i - 1) * 35
		local row = CreateFrame("Frame", nil, window)
		row:SetPoint("TOPLEFT", 16, -y)
		row:SetSize(923, 33)
		local bg = row:CreateTexture(nil, "BACKGROUND")
		bg:SetAllPoints()
		bg:SetColorTexture(.48, .65, .81, i % 2 == 1 and .10 or .045)
		row.up = Button(row, 2, 4, 24, "", function() Move(row.index, -1) end)
		row.down = Button(row, 29, 4, 24, "", function() Move(row.index, 1) end)
		for _,button in ipairs({row.up,row.down}) do
			local up = button==row.up
			local arrow = button:CreateTexture(nil,"OVERLAY")
			arrow:SetPoint("CENTER")
			arrow:SetSize(10,10)
			arrow:SetTexture("Interface\\OPTIONSFRAME\\VoiceChat-Play")
			arrow:SetRotation(up and math.pi/2 or -math.pi/2)
			button:SetScript("OnDisable",function() arrow:SetAlpha(.25) end)
			button:SetScript("OnEnable",function() arrow:SetAlpha(1) end)
			button:SetScript("OnEnter",function(self)
				GameTooltip:SetOwner(self,"ANCHOR_TOP")
				GameTooltip:SetText(up and L("Move up","Переместить выше") or L("Move down","Переместить ниже"))
				GameTooltip:Show()
			end)
			button:SetScript("OnLeave",GameTooltip_Hide)
		end
		row.name = Label(row, 65, 5, 154, "")
		row.level = Label(row, 224, 5, 42, "")
		row.ilvl = Label(row, 272, 5, 55, "")
		row.gold = Label(row, 334, 5, 81, "")
		row.key = Label(row, 418, 5, 44, "")
		row.cells = {}
		for j = 1, 3 do
			row.cells[j] = Label(row, 472 + (j - 1) * 153, 5, 148, "", "GameFontHighlightSmall")
		end
		rows[i] = row
	end
	render = function()
		first = math.min(first, math.max(1, #db.goals - 2))
		local now, gold = GetServerTime(), 0
		roster,rank = DisplayRoster()
		if RefreshPages then RefreshPages(now,roster) end
		page = math.min(page, math.max(1,math.ceil(#db.order / pageSize)))
		for _, id in ipairs(db.order) do gold = gold + (db.characters[id].gold or 0) end
		summary:SetText(L("Characters", "Персонажи").."  "..#db.order.."     |cffffcc55"..BreakUpLargeNumbers(gold).."|r "..L("gold", "золота").."     "..L("Goals", "Цели").."  "..#db.goals)
		pages:SetText(page.." / "..math.max(1,math.ceil(#db.order / pageSize)))
		if #db.goals > 3 then summary:SetText(summary:GetText().."   ("..first.."–"..(first + 2)..")") end
		empty:SetShown(#db.goals == 0)
		left:SetEnabled(first > 1)
		right:SetEnabled(first + 2 < #db.goals)
		for j, column in ipairs(columns) do
			local goal = db.goals[first + j - 1]
			if goal and goal.kind then goal.owned = Owned(goal) or false end
			column.header:SetShown(goal ~= nil)
			column.detail:SetText(goal and Difficulty(goal) or "")
			local statID = goal and StatID(goal)
			if statID then
				local total, known, eligible = KillTotal(goal,statID)
				column.detail:SetText("|cff80dfffWoW  "..total.."|r  ·  "..known.."/"..eligible..L(" chars"," перс."))
			elseif goal and (goal.boss or goal.finalBoss) then
				local s = goal.stats or {}
				local ready = FarmSummary(goal,now)
				column.detail:SetText(L("All ","Все ")..(s.total or 0).." · "..L("wk ","нед ")..(s.expires and s.expires>now and s.week or 0).." · "..L("left ","ост ")..ready)
			end
			if goal then column.header:SetText(GoalName(goal)) end
		end
		for i, row in ipairs(rows) do
			local index = (page - 1) * pageSize + i
			local char = db.characters[roster[index]]
			row:SetShown(char ~= nil)
			if char then
				row.index = index
				row.up:SetEnabled(CanMove(index,-1))
				row.down:SetEnabled(CanMove(index,1))
				local color = RAID_CLASS_COLORS[char.class]
				row.name:SetText(DisplayName(char))
				if color then row.name:SetTextColor(color.r, color.g, color.b) end
				row.level:SetText(char.level)
				row.ilvl:SetText(char.ilvl or "—")
				row.gold:SetText(char.gold and BreakUpLargeNumbers(char.gold) or "—")
				row.key:SetText(char.week and char.week > now and char.key and char.key > 0 and "+"..char.key or "—")
				for j, cell in ipairs(row.cells) do
					local goal = db.goals[first + j - 1]
					local status = ""
					if goal and (goal.limit == 0 or rank[roster[index]] <= goal.limit) then
						status = Progress(char, goal, now)
						local id = StatID(goal)
						if id then
							local n = char.kills and char.kills[id]
							status = status.."  |cff80dfff"..(n or "—").."|r"
						end
						local count = goal.item and char.items[goal.item]
						if goal.instance and count and count > 0 then status = status.."  ×"..count end
					end
					cell:SetText(status)
				end
			end
		end
	end
	editor:SetScript("OnHide", function() editingGoal = nil end)
	window:SetScript("OnHide", function() editor:Hide() end)
	SetupPages(shell,window)
end

-- Collection rewards use their journal identity even when there is no item ID.
local function Tracked(reward)
	for i, goal in ipairs(db.goals) do
		if goal.kind == reward.kind and goal.reward == reward.reward then return i end
		if not goal.kind and goal.item then
			if reward.kind == "mount" and C_MountJournal.GetMountFromItem(goal.item) == reward.reward then return i end
			if reward.kind == "toy" and goal.item == reward.reward then return i end
		end
	end
end

local function ToggleReward(reward, instance, boss, difficulty)
	local index = Tracked(reward)
	if index then
		table.remove(db.goals, index)
	else
		local goal = instance and CopyTable(instance) or {}
		goal.kind, goal.reward, goal.title, goal.item = reward.kind, reward.reward, reward.title, reward.item
		goal.limit, goal.boss, goal.difficulty = 0, boss, difficulty
		goal.daily = difficulty == 2
		if goal.kind == "mount" and Owned(goal) then goal.keep = true end
		table.insert(db.goals, goal)
		ReadStatistics()
	end
	Update()
end

local function Clean(text)
	return strlower((text or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""):gsub("|n", " "))
end

local function Sources(reward)
	local drops = {}
	if reward.kind == "look" then
		for _, id in ipairs(C_TransmogCollection.GetAllAppearanceSources(reward.reward) or {}) do
			for _, drop in ipairs(C_TransmogCollection.GetAppearanceSourceDrops(id) or {}) do
				table.insert(drops, drop)
			end
		end
	else
		table.insert(drops, {text = Clean(reward.text)})
	end
	local matches, seen = {}, {}
	for _, tier in ipairs(GetCatalog()) do
		for _, list in ipairs({tier.raids, tier.dungeons}) do
			for _, entry in ipairs(list) do
				for _, drop in ipairs(drops) do
					local name = Clean(entry.instance)
					if drop.instance and Clean(drop.instance) == name or drop.text and drop.text:find(name, 1, true) then
						local valid = {}
						local bosses = Encounters(entry, valid)
						local best
						local function Add(boss)
							local key = entry.journal..":"..(boss or "")
							if not seen[key] then
								seen[key] = true
								table.insert(matches, {entry = entry, boss = boss, valid = valid, difficulties = drop.difficulties})
							end
						end
						for _, boss in ipairs(bosses) do
							local b = Clean(boss)
							if drop.encounter and Clean(drop.encounter) == b or drop.text and drop.text:find(b, 1, true) then
								if not best or #boss > #best then best = boss end
							end
						end
						Add(best)
					end
				end
			end
		end
	end
	return matches
end

local function RewardMenu(button, reward)
	if Tracked(reward) then ToggleReward(reward); return end
	if not JournalReady() then return end
	local matches = Sources(reward)
	if #matches == 0 and reward.kind == "mount" then
		for _, preset in ipairs(presets) do
			if C_MountJournal.GetMountFromItem(preset[4]) == reward.reward then
				local entry = FindInstance(preset[1])
				if entry then
					local valid = {}
					local boss = Encounters(entry, valid)[preset[2]]
					table.insert(matches, {entry = entry, boss = boss, valid = valid})
				end
				break
			end
		end
	end
	if reward.kind == "mount" or reward.kind == "toy" then
		for _, match in ipairs(matches) do
			local modes, boss = DropModes(match.entry, match.boss, reward.item, reward.kind == "mount" and reward.reward)
			if modes then
				match.confirmed = true
				match.valid = modes
				match.boss = match.boss or boss
				if #matches == 1 and #modes == 1 and match.boss then
					ToggleReward(reward, match.entry, match.boss, modes[1])
					return
				end
			end
		end
	end
	if #matches == 0 then ToggleReward(reward); return end
	MenuUtil.CreateContextMenu(CollectionsJournal, function(_, menu)
		menu:CreateTitle(reward.title)
		for _, match in ipairs(matches) do
			local entry = match.entry
			local group = menu:CreateButton(entry.instance.." · "..(match.boss or L("All bosses", "Все боссы")))
			if reward.kind ~= "look" and not match.confirmed then
				group:CreateTitle(L("Drop difficulty unknown", "Сложность выпадения неизвестна"))
			end
			if match.difficulties and #match.difficulties > 0 then group:CreateTitle(table.concat(match.difficulties, ", ")) end
			local ids = #match.valid > 0 and match.valid or (entry.raid and {14,15,16,17,3,4,5,6,7,9,33} or {1,2,23,24})
			for _, id in ipairs(ids) do
				local name = GetDifficultyInfo(id)
				if name then
					group:CreateButton(name.." ("..id..")", function()
						if not Tracked(reward) then ToggleReward(reward, entry, match.boss, id) end
					end)
				end
			end
		end
		menu:CreateButton(L("Collection only", "Только коллекция"), function()
			if not Tracked(reward) then ToggleReward(reward) end
		end)
	end)
end

local function HoverReward(frame)
	if MountJournal and MountJournal:IsVisible() and frame.mountID then
		local id = frame.mountID
		local title = C_MountJournal.GetMountInfoByID(id)
		if title then return {kind="mount", reward=id, title=title, text=select(3, C_MountJournal.GetMountInfoExtraByID(id))} end
	elseif ToyBox and ToyBox:IsVisible() and frame.itemID then
		local id, title = C_ToyBox.GetToyInfo(frame.itemID)
		if not id then return end
		local lines = {}
		if GameTooltip:GetOwner() == frame then
			for i = 2, GameTooltip:NumLines() do
				local line = _G["GameTooltipTextLeft"..i]
				if line then table.insert(lines, line:GetText() or "") end
			end
		end
		return {kind="toy", reward=id, item=id, title=title or ("ID "..id), text=table.concat(lines, " ")}
	elseif WardrobeCollectionFrame and WardrobeCollectionFrame:IsVisible() and frame.visualInfo and frame.GetSourceInfoForTracking then
		local visual = frame.visualInfo.visualID
		if not visual or visual <= 0 then return end
		local id = (C_TransmogCollection.GetAllAppearanceSources(visual) or {})[1]
		local source = id and C_TransmogCollection.GetSourceInfo(id)
		if source then
			local item = source.itemID
			return {kind="look", reward=visual, item=item, title=item and C_Item.GetItemNameByID(item) or (L("Appearance ", "Облик ")..visual)}
		end
	end
end

-- One independent overlay, without changing Blizzard's recycled buttons or clicks.
local watcher = CreateFrame("Frame")
local function AttachCollections()
	if not CollectionsJournal then return end
	watcher:UnregisterEvent("ADDON_LOADED")
	local target, reward
	local plus = Button(UIParent, 0, 0, 23, "+", function(self)
		if reward and not InCombatLockdown() then RewardMenu(self, reward) end
	end)
	plus:SetFrameStrata("DIALOG")
	plus:Hide()
	plus:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(reward.title)
		GameTooltip:AddLine(Tracked(reward) and L("Remove from dashboard", "Убрать из дашборда") or L("Track on dashboard", "Отслеживать в дашборде"))
		GameTooltip:Show()
	end)
	plus:SetScript("OnLeave", GameTooltip_Hide)
	local elapsed = 0
	local function Reset()
		target, reward = nil, nil
		plus:Hide()
	end
	watcher:SetParent(CollectionsJournal)
	watcher:SetScript("OnHide", Reset)
	watcher:SetScript("OnUpdate", function(_, dt)
		elapsed = elapsed + dt
		if elapsed < .08 then return end
		elapsed = 0
		if not player or InCombatLockdown() then Reset(); return end
		if plus:IsShown() and plus:IsMouseOver() and target and target:IsVisible() then
			plus:SetText(Tracked(reward) and "–" or "+")
			return
		end
		local frame = GetMouseFoci()[1]
		if not frame or not CollectionsJournal:IsMouseOver() then Reset(); return end
		local node = frame
		while node and node ~= CollectionsJournal do node = node:GetParent() end
		if not node then Reset(); return end
		while frame and frame ~= CollectionsJournal do
			if target == frame and reward and
				(reward.kind == "mount" and frame.mountID == reward.reward or
				 reward.kind == "toy" and frame.itemID == reward.reward or
				 reward.kind == "look" and frame.visualInfo and frame.visualInfo.visualID == reward.reward) then
				plus:SetText(Tracked(reward) and "–" or "+")
				return
			end
			local current = HoverReward(frame)
			if current then
				target, reward = frame, current
				plus:ClearAllPoints()
				plus:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -1, -1)
				plus:SetText(Tracked(reward) and "–" or "+")
				plus:Show()
				return
			end
			frame = frame:GetParent()
		end
		Reset()
	end)
end
watcher:RegisterEvent("ADDON_LOADED")
watcher:SetScript("OnEvent", AttachCollections)
AttachCollections()

function ns.OpenDashboard()
	if not player then return end
	if not window then CreateWindow() end
	if not InCombatLockdown() then
		ArchiveMounts()
		Snapshot()
		RequestRaidInfo()
	end
	render()
	window:Show()
end

SLASH_BOREALDASHBOARD1 = "/bui"
SlashCmdList.BOREALDASHBOARD = function()
	if window and window:IsShown() then window:Hide() else ns.OpenDashboard() end
end
