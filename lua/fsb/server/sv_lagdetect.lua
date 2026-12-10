---@diagnostic disable: inject-field
if util.IsBinaryModuleInstalled("tickrate") then
	require("tickrate")
else
	MsgN("gmsv_tickrate is not installed, MSPT display may not be accurate")
	local last_ticktime = 0
	local last_delta = 0

	--This implementation is worse then the tickrate module
	--because if it took less then `engine.TickInterval()` to process the tick
	--this will still return `engine.TickInterval()`,
	function GetFrameDelta()
		return last_delta*1000
	end

	hook.Add("Tick", "mspt_counter", function()
		local sys_time = SysTime()
		last_delta = sys_time-last_ticktime
		last_ticktime = sys_time
	end)
end

local fsb_lag_autoban = CreateConVar("fsb_lag_autoban", "1", {FCVAR_ARCHIVE}, "Allow automatic ghostban of potential crashers")
local fsb_lag_autoban_infractions = CreateConVar("fsb_lag_autoban_infractions", "3", {FCVAR_ARCHIVE}, "How many times does a player need to trigger the anti-lag to get auto banned")
local fsb_lag_autoban_time = CreateConVar("fsb_lag_autoban_time", "300", {FCVAR_ARCHIVE}, "For how many seconds do we automatically ban a suspected crasher")
local fsb_lag_extinguish_threshold = CreateConVar("fsb_lag_extinguish_threshold", "100", {FCVAR_ARCHIVE}, "MSPT for the server to extinguish all the fires")
local fsb_lag_physlag_threshold = CreateConVar("fsb_lag_physlag_threshold", "50", {FCVAR_ARCHIVE}, "How long a physics simulation has too take for FSB to start searching for issues")
local fsb_lag_penetration_threshold = CreateConVar("fsb_lag_penetration_threshold", "1", {FCVAR_ARCHIVE}, "How many penetrating props until collisions start disabling")
local fsb_lag_penetration_limit = CreateConVar("fsb_lag_penetration_limit", "8", {FCVAR_ARCHIVE}, "How many penetrating props a player is allowed to have")
local fsb_lag_max_entities_per_tick = CreateConVar("fsb_lag_max_entities_per_tick", "15", {FCVAR_ARCHIVE}, "How many entities a player can spawn in 1 tick")
local sv_hibernate_think = GetConVar("sv_hibernate_think")
local NUM_FRAMES = 6 -- the avarage of this number of frames is checked against the threashold

cvars.AddChangeCallback("fsb_lag_physlag_threshold", function (_, _, new_value)
	if physenv.SetLagThreshold == nil then return end

	physenv.SetLagThreshold(fsb_lag_physlag_threshold:GetInt())
end)

---This will freeze all props that are owned by players.
function FSB.FreezeAllProps()
	for _, ent in ipairs(ents.GetAll()) do
		if IsValid(ent) and ent:CPPIGetOwner() then
			local phys_object = ent:GetPhysicsObject()
			if IsValid(phys_object) then
				phys_object:EnableMotion(false)
			end
		end
	end
end

local last_frames = {}

local function resetLastFrames()
	for i = 1, NUM_FRAMES do
		last_frames[i] = engine.TickInterval()*1000
	end
end

-- Fill the structure with ideal data initially.
resetLastFrames()

local function pushMSPT(framerate)
	for i = 1, NUM_FRAMES-1 do
		last_frames[i] = last_frames[i+1]
	end
	last_frames[NUM_FRAMES] = framerate
end

local function getAverageMSPT()
	local sum = 0
	for i = 1, NUM_FRAMES do
		sum = sum + last_frames[i]
	end
	return sum/NUM_FRAMES
end

function FSB.GetAverageMSPT()
	return getAverageMSPT()
end

local function stopAllChips()
	FSB.PushLog("Stopping all chips")
	local chips = FSB.FindChips()

	for _, chip in ipairs(chips) do
		local class = chip:GetClass()
		if class == "gmod_wire_expression2" then
			chip:Error("Stopping chip due to server lag", "stopped due to server lag")
		elseif class == "gmod_wire_fpga" then
			chip:ThrowExecutionError("Stopping chip due to server lag", "stopped due to server lag")
		elseif class == "starfall_processor" then
			chip:Error({message="stopped due to server lag", traceback=""})
		end
	end
end
local function safeNick(ply)
	if IsValid(ply) then
		return ply:Nick()
	else
		return "Disconnected/World"
	end
end
local function safeSteamID(ply)
	if IsValid(ply) then
		return ply:SteamID()
	else
		return "UNK"
	end
end

-- Many fires can lag the game so we store them here and remove them when the server lags.
local fire_ents = {}
hook.Add("OnEntityCreated", "store_fires", function (ent)
	if ent:GetClass() ~= "entityflame" then return end
	fire_ents[ent:EntIndex()] = ent
end)
hook.Add("EntityRemoved", "remove_fire_from_list", function (ent, fullUpdate)
	if ent:GetClass() ~= "entityflame" then return end
	fire_ents[ent:EntIndex()] = nil
end)

local function logCleanupFrames()
	local msg = "dump of the last " .. tostring(NUM_FRAMES) .. " frames:\n"
	for i = 1, NUM_FRAMES do
		msg = msg .. tostring(last_frames[i]) .. "\n"
	end
	FSB.PushLogWithConsole(msg)
end

local last_ticktime = 0
hook.Add("Think", "lag_detect", function()
	local sys_time = SysTime()
	pushMSPT(GetFrameDelta())
	local not_from_hybernation = player.GetCount() > 0 -- GetCount doesn't count loading players.
	local should_run_cleanup_logic = ( sv_hibernate_think:GetBool() or not_from_hybernation ) and last_ticktime ~= 0 and not FSB.IsCleanUpInProgress() and game.MaxPlayers() ~= 1
	if should_run_cleanup_logic then
		local mspt = getAverageMSPT()
		if mspt > fsb_lag_extinguish_threshold:GetInt() then
			local counter = 0
			for fire_id, fire in pairs(fire_ents) do
				counter = counter + 1
				fire:Remove()
			end
			if counter >= 4 then
				FSB.PushLogWithConsole("Extinguishing fire due to lag, count: %i", counter)
			end
		end
	end
	last_ticktime = sys_time

	for _, v in ipairs(player.GetHumans()) do
		v.ents_this_tick = 0
	end
end)


local model_blacklist =
{
	["models/props_combine/combine_citadel001.mdl"] = true,
}


local function handle_blacklist(ply, model, skin)
	if model_blacklist[model] then
		FSB.PushLog("Blocking blacklisted prop: model %s | ply: %s | plysteam: %s", model, ply:Name(), ply:SteamID())
		return false
	end
end

hook.Add("PlayerSpawnObject", "blocked_props", handle_blacklist)

local function handle_ratelimit(ply)
	if ply.spawns_blocked then return false end
	if ply.ents_this_tick > fsb_lag_max_entities_per_tick:GetInt() then
		ply.spawns_blocked = true
		return false
	end
	ply.ents_this_tick = ply.ents_this_tick + 1
end


hook.Add("PlayerSpawnProp", "blocked_props", handle_ratelimit)
hook.Add("PlayerSpawnRagdoll", "blocked_props", handle_ratelimit)
hook.Add("PlayerSpawnNPC", "blocked_props", handle_ratelimit)
hook.Add("PlayerSpawnVehicle", "blocked_props", handle_ratelimit)

hook.Add("PlayerSpawnSENT", "blocked_props", handle_ratelimit)

hook.Add("PlayerInitialSpawn", "init_ent_counter", function (player, transition)
	player.likely_crasher = 0
	player.ents_this_tick = 0
	player.spawns_blocked = false
end)

timer.Create("reset_likely_crasher", 300, 0, function ()
	for _, ply in ipairs(player.GetHumans()) do
		ply.likely_crasher = 0
	end
end)

timer.Create("reset_spawn_blocked", 1, 0, function ()
	for _, v in ipairs(player.GetHumans()) do
		if v.spawns_blocked then
			FSB.SendLocalizedMessage("lag.too_many_props", v:Nick())
			local msg = string.format("More then %i ents were spawned in one tick: ply %s | plysteam: %s", fsb_lag_max_entities_per_tick:GetInt(), v:Nick(), v:SteamID())
			FSB.PushLogWithConsole(msg)
			v.spawns_blocked = false
		end
	end
end)

-- This won't save us, as we need at least one prop to unfreeze
-- before phys:IsPenetrating starts working
-- but it may prevent someone from unfreezing a house or something
local ratelimit_table = {}
hook.Add("CanPlayerUnfreeze", "prevent_crash_dupe", function (player, entity, phys)
	if entity.CFW_GetContraption == nil then return end
	if not FSB.RatelimitCheck(ratelimit_table, player, 0.5) then
		return false
	end
	local contraption = entity:CFW_GetContraption()
	if contraption == nil then return end
	local num_penetrating = phys:IsPenetrating() and 1 or 0
	for ent in pairs(contraption.ents) do
		if not IsValid(ent) then goto CONTINUE end
		local phys_object = ent:GetPhysicsObject()
		if IsValid(phys_object) and phys_object:IsPenetrating() and ent:GetCollisionGroup() ~= COLLISION_GROUP_WORLD then
			num_penetrating = num_penetrating + 1
		end
		::CONTINUE::
	end
	local allow = num_penetrating < fsb_lag_penetration_limit:GetInt()
	if not allow then
		FSB.RatelimitSet(ratelimit_table, player)
	end
	return allow
end)

-- HolyLib exclusive code below
if physenv.SetLagThreshold == nil then return end

physenv.SetLagThreshold(fsb_lag_physlag_threshold:GetInt())
hook.Add("HolyLib:OnPhysicsLag", "holy_lag_detect", function (delta, phys1, phys2, recalcPhys, callerFunc)
	FSB.PushLog("Physics lag detected")
	return physenv.IVP_SkipSimulation
end)
hook.Add("HolyLib:PostPhysicsLag", "holy_lag_prevent", function(delta)
	local num_penetrations_per_player = {}
	local num_penetrations = 0
	for _, ent in ents.Iterator() do
		if IsValid(ent) then
			local phys_object = ent:GetPhysicsObject()
			if IsValid(phys_object) and phys_object:IsPenetrating() and ent:GetCollisionGroup() ~= COLLISION_GROUP_WORLD and phys_object:IsMotionEnabled() then
				ent:SetCollisionGroup(COLLISION_GROUP_WORLD)
				num_penetrations = num_penetrations + 1
				local owner = ent:CPPIGetOwner()
				if owner then
					num_penetrations_per_player[owner] = (num_penetrations_per_player[owner] or 0) + 1
					FSB.PushLogWithConsole("Nocolliding penetrating prop: %s | ply: %s | plysteam: %s", ent:GetModel(), safeNick(owner), safeSteamID(owner))
				end
			end
		end
	end
	for ply, penetrations in pairs(num_penetrations_per_player) do
		if not IsValid(ply) or penetrations < fsb_lag_penetration_threshold:GetInt() then goto PENETRATINGPROPS_IGNORE end
		ply:SendLocalizedHint("lag.you_have_penetrating_props", NOTIFY_GENERIC)
		FSB.PushLogWithConsole("penetrating props, count: %i | ply: %s | plysteam: %s", penetrations, safeNick(ply), safeSteamID(ply))
		if penetrations > fsb_lag_penetration_limit:GetInt() then
			ply.likely_crasher = (ply.likely_crasher or 0) + 1
			FSB.PushLogWithConsole("likely_crasher status increased, status: %i | ply %s | plysteam %s", ply.likely_crasher, safeNick(ply), safeSteamID(ply))
			FSB.SendLocalizedMessage("lag.print_penetrating", safeNick(ply), penetrations)

			if ply.likely_crasher >= fsb_lag_autoban_infractions:GetInt() and fsb_lag_autoban:GetBool() then
				local autoban_time = fsb_lag_autoban_time:GetInt()
				FSB.GhostBan(ply, os.time()+autoban_time, "lag autoban")
				FSB.SendLocalizedMessage("lag.autobanned", safeNick(ply), autoban_time)
				NADMOD.CleanPlayer(Player(0), ply)
				FSB.TelemetryLikelyCrasher(ply, penetrations)
				FSB.PushLogWithConsole("Anticrash autoban, time: %i | ply %s | plysteam %s", autoban_time, safeNick(ply), safeSteamID(ply))
			end
		end
		::PENETRATINGPROPS_IGNORE::
	end
end)
