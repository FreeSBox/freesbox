local SPAWNZONE_COLOR = Color(0, 255, 0)
local DELAY_BEFORE_SPAWN_PROTECT = 3 -- for how many seconds must we be at spawn for spawn protection to kick in

local spawnzones =
{
	["gm_construct"] = {
		min = Vector(1024, -896, -144),
		max = Vector(640, 800, 64),
		shoud_draw = true
	},
	["gm_construct_in_flatgrass"] = {
		min = Vector(1664, -224, -8600),
		max = Vector(2048, -1920, -8380),
		shoud_draw = true
	},
	["gm_york_remaster"] = {
		min = Vector(384, -6272, 8),
		max = Vector(2880, -7960, 820),
		shoud_draw = true
	},
	["gm_mobenix_v3_final"] = {
		min = Vector(-9900, -1064, 10760),
		max = Vector(-8900, -2779, 10370),
		shoud_draw = false
	},
	["gm_mobenix_winter"] = {
		min = Vector(-9900, -1064, 10760),
		max = Vector(-8900, -2779, 10370),
		shoud_draw = false
	},
	["gm_genesis"] = {
		min = Vector(2640, -10352, -8832),
		max = Vector(432, -7856, -8340),
		shoud_draw = true
	},
	["gm_excess_construct_13"] = {
		min = Vector(1792, 3328, 0),
		max = Vector(1344, 2624, 208),
		shoud_draw = true
	},
	["gm_novenka_improved"] = {
		min = Vector(2048, 7168, -185),
		max = Vector(1406, 7976, -390),
		shoud_draw = true,
	},
	["gm_vyten"] = {
		min = Vector(-9707, -10448, 13187),
		max = Vector(-11650, -8980, 12300),
		shoud_draw = true,
	},
	["gm_flatgrass_abs_v3c"] = {
		min = Vector(4413, 8318, -3645),
		max = Vector(350, 6055, -4100),
		shoud_draw = false,
	}
}

local fsb_draw_spawnzone = CreateClientConVar("fsb_draw_spawnzone", "1", true, false)

local current_zone = spawnzones[game.GetMap()]
if current_zone == nil then
	print("FIXME: Current map has no spawnzone!")
	return
end

if SERVER then
	local allowed_classes = {
		["gmod_hands"] = true,
		["predicted_viewmodel"] = true,
		["physgun_beam"] = true,
		["hl2mp_ragdoll"] = true,
		["starfall_hologram"] = true, -- Petition #1835
		["gmod_wire_hologram"] = true, --
	}
	local disallowed_classes = {
		["monster_snark"] = true,
		["grenade_helicopter"] = true,
		["combine_mine"] = true,
		["weapon_striderbuster"] = true,
	}

	local function isEntityDisallowedAtSpawn(ent)
		local class = ent:GetClass()

		if allowed_classes[class] then
			return false
		end
		if disallowed_classes[class] then
			return true
		end

		return ent:CPPIGetOwner() ~= nil and
			not ent:CreatedByMap() and
			not ent.NoDeleting and
			not ent:IsWeapon()
	end

	timer.Create("check_spawnzone_ents", 0.5, 0, function()
		for _, ent in ipairs(ents.FindInBox(current_zone.min, current_zone.max)) do
			if isEntityDisallowedAtSpawn(ent) then
				print("Bad entity at spawn, removing:", ent)
				ent:Remove()
			end
		end
	end)

	timer.Create("check_spawnzone_ply", 0.1, 0, function()
		for _, ply in ipairs(player.GetAll()) do
			if ply:GetPos():WithinAABox(current_zone.min, current_zone.max) then
				if not ply.at_spawn then
					ply.at_spawn = true
					timer.Simple(DELAY_BEFORE_SPAWN_PROTECT, function ()
						if ply.at_spawn then
							ply.spawn_protected = true
						end
					end)
				end
			else
				ply.at_spawn = false
				ply.spawn_protected = false
			end
		end
	end)

	hook.Add("PlayerSpawn", "apply_spawn_protection", function (player, transition)
		player.spawn_protected = true
	end)

	local function canSpawnSent(ply, class)
		if ply:GetPos():WithinAABox(current_zone.min, current_zone.max) and disallowed_classes[class] then
			return false
		end
	end
	local function canSpawnObject(ply)
		if ply:GetPos():WithinAABox(current_zone.min, current_zone.max) then
			return false
		end
	end

	--HACK: For some reason this hook doesn't work until we reload the file.
	--I don't know why, but this is an attemt to make it work adding this hook on a loaded server.
	--Every other hook in this file works fine. What the fuck?
	hook.Add("PlayerInitialSpawn", "init_block_check", function (player, transition)
		hook.Remove("PlayerInitialSpawn", "init_block_check")
		hook.Add("PlayerSpawnObject", "block_spawn_in_spawnzone", canSpawnObject)
	end)
	-- This works without the hack above, I don't even care to find out why this is the case.
	-- And yes, I have checked the above hook still doesn't work without it.
	hook.Add("PlayerSpawnSENT", "block_spawn_in_spawnzone", canSpawnSent)

	hook.Add("EntityTakeDamage", "block_damage_in_spawnzone", function(target, dmg)
		local attacker = dmg:GetAttacker()
		if attacker:IsPlayer() and attacker:GetPos():WithinAABox(current_zone.min, current_zone.max) then
			return true
		end
		if target:GetPos():WithinAABox(current_zone.min, current_zone.max) and target.spawn_protected then
			return true
		end
	end)
else
	hook.Add("PreDrawTranslucentRenderables", "draw_spawnzone", function(bDrawingDepth, bDrawingSkybox, isDraw3DSkybox)
		if current_zone.shoud_draw and fsb_draw_spawnzone:GetBool() and not isDraw3DSkybox then
			render.DrawWireframeBox(vector_origin, angle_zero, current_zone.min, current_zone.max, SPAWNZONE_COLOR, true)
		end
	end)
end
