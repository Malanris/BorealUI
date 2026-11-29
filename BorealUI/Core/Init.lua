----------------------------------------------------------------------------------------
--	Initiation of BorealUI
----------------------------------------------------------------------------------------
-- Including system
local _, engine = ...
engine[1] = {}	-- T, Functions
engine[2] = {}	-- C, Config
engine[3] = {}	-- L, Localization

BorealUI = engine	-- Allow other addons to use Engine

--[[
	This should be at the top of every file inside of the BorealUI AddOn:
	local T, C, L = unpack(BorealUI)

	This is how another addon imports the BorealUI engine:
	local T, C, L, _ = unpack(BorealUI)
]]