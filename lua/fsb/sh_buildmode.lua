local PVP_TIMER = 20 -- seconds until we can use noclip again

local BUILD_WEAPONS =
{
	["gmod_tool"] = true,
	["gmod_camera"] = true,
	["weapon_medkit"] = true,
	["weapon_armorkit"] = true,
	["weapon_physgun"] = true,
	["weapon_physcannon"] = true,
	["laserpointer"] = true,
	["remotecontroller"] = true,
	["weapon_bugbait"] = true,
	["weapon_hands"] = true,
	["weapon_lookathands"] = true,
	["none"] = true,
	["weapon_vrmod_empty"] = true,
	["heineken"] = true,
	["weapon_cigarro"] = true,
	["weapon_cigarrobase"] = true,
	["weapon_petition"] = true,
	["glide_repair"] = true, -- Petition #1070
}

local BUILD_VEHICLES =
{
	--Glide
	["gtav_airbus"] = true,
	["gtav_bati801"] = true,
	["gtav_blazer"] = true,
	["gtav_dinghy"] = true,
	["gtav_dukes"] = true,
	["gtav_trailer_flat"] = true,
	["gtav_gauntlet_classic"] = true,
	["gtav_hauler"] = true,
	["gtav_infernus"] = true,
	["gtav_stunt"] = true,
	["gtav_police_cruiser"] = true,
	["gtav_sanchez"] = true,
	["gtav_seashark"] = true,
	["gtav_speedo"] = true,
	["gtav_wolfsbane"] = true,
	["glide_jetsanchez"] = true, -- Petition #1819

	--GTAV Helicopters
	["glide_gtav_blimp"] = true,
	["glide_gtav_blimp2"] = true,
	["glide_gtav_buzzard"] = true,
	["glide_gtav_cargobob"] = true,
	["glide_gtav_frogger"] = true,
	["glide_gtav_havok"] = true,
	["glide_gtav_maverick"] = true,
	["glide_gtav_polmav2"] = true,
	["glide_gtav_polmav"] = true,
	["glide_gtav_skylift"] = true,
	["glide_gtav_skylift2"] = true,
	["glide_gtav_supervol"] = true,
	["glide_gtav_swift"] = true,
	["glide_gtav_swiftdeluxe"] = true,
	["glide_gtav_thruster"] = true,

	--Styled's Experiments - Petition #1292
	["glide_experiments_blazer_aqua"] = true,
	["glide_experiments_caddy"] = true, 
	["glide_experiments_deluxo"] = true,
	["glide_experiments_hot_rod_super"] = true,
	["glide_experiments_nicoles_car"] = true,
	["glide_experiments_tubile"] = true,
	
	--GTA IV vehicles
	["albany_manana"] = true,
	["declasse_granger_retro_fdlc"] = true,
	["declasse_impaler_sz"] = true,
	["brute_tugmaster_b8_lcpd"] = true,
	["brute_stockade_lcpd"] = true,
	["declasse_granger_retro"] = true,
	["vapid_speedo_lcpd"] = true,
	["brute_stockade"] = true,
	["declasse_merit_lcpd_dark"] = true,
	["vapid_stanier_ii_lcpd_dark"] = true,
	["patriot_lcpd"] = true,
	["seashark_lcpd"] = true,
	["vapid_stanier_retro"] = true,
	["declasse_impaler_lx"] = true,
	["declasse_impaler_sz_lctaxi"] = true,
	["vapid_speedo_lcpd_dark"] = true,
	["vapid_sadler_truck_lcpd"] = true,
	["vapid_stanier_ii_lctaxi"] = true,
	["patriot"] = true,
	["vapid_riata_classic_lcpd_dark"] = true,
	["vapid_sadler_ambulance"] = true,
	["brute_school_bus"] = true,
	["brute_bastion_fdlc"] = true,
	["sovereign"] = true,
	["vapid_bobcat_lcpd_dark"] = true,
	["brute_binmaster_b8"] = true,
	["vapid_stanier_ii"] = true,
	["benefactor_panto_citi_lcpd_dark"] = true,
	["mtl_firetruck_ladder"] = true,
	["vapid_scout_lcpd"] = true,
	["declasse_alamo_lcpd_dark"] = true,
	["vapid_stanier_lcpd"] = true,
	["vapid_stanier_lcpd_dark"] = true,
	["brute_tugmaster_b8_lcpd_dark"] = true,
	["vapid_bobcat_lcpd_old"] = true,
	["declasse_merit_lcpd"] = true,
	["brute_boxville_lcpd"] = true,
	["vapid_sandking_ambulance"] = true,
	["brute_boxville_postop"] = true,
	["maverick"] = true,
	["vapid_sandking_utility_lcpd"] = true,
	["vapid_stanier"] = true,
	["declasse_impaler_lx_lcpd_dark"] = true,
	["vapid_scout"] = true,
	["nagasaki_pegion_lcpd"] = true,
	["declasse_impaler_sz_lcpd_old"] = true,
	["albany_emperor"] = true,
	["buffalo"] = true,
	["declasse_merit_lctaxi"] = true,
	["brute_ambulance"] = true,
	["hvy_ripley"] = true,
	["buffalo_lcpd_dark"] = true,
	["patriot_lcpd_dark"] = true,
	["mtl_hazmat_truck_fdlc"] = true,
	["nagasaki_pegion"] = true,
	["maverick_lcpd"] = true,
	["brute_boxville_lcpd_dark2"] = true,
	["vapid_interceptor_lcpd"] = true,
	["vapid_stanier_retro_lcpd"] = true,
	["vapid_riata_classic_lcpd"] = true,
	["benefactor_panto_citi"] = true,
	["declasse_yosemite_1500_lcpd"] = true,
	["vapid_sadler_truck_lcpd_dark"] = true,
	["vapid_schyster"] = true,
	["vapid_stanier_retro_lctaxi"] = true,
	["vapid_1500_steed_fdlc"] = true,
	["romero_hearse"] = true,
	["vapid_stanier_retro_lcpd_old"] = true,
	["vapid_riata_classic_lcpd_old"] = true,
	["nagasaki_pegion_lcpd_dark"] = true,
	["vapid_1500_steed"] = true,
	["brute_boxville_lcpd_old"] = true,
	["brute_stockade_gruppe6"] = true,
	["vapid_scout_lcpd_dark"] = true,
	["vapid_benson"] = true,
	["brute_boxville_mrtasty"] = true,
	["vapid_sandking_utility_lcpd_dark"] = true,
	["vapid_bobcat"] = true,
	["albany_manana_cabriolet"] = true,
	["brute_boxville_lsd"] = true,
	["maverick_tour"] = true,
	["vapid_schyster_lctaxi"] = true,
	["benefactor_panto_citi_lcpd"] = true,
	["brute_stockade_fdlc_rescue"] = true,
	["vapid_stanier_ii_lcpd"] = true,
	["brute_boxville_fdlc"] = true,
	["brute_boxville_lcpd_dark1"] = true,
	["mtl_firetruck_tiller_trailer"] = true,
	["vapid_stanier_ii_fdlc"] = true,
	["vapid_bobcat_lcpd"] = true,
	["declasse_alamo_lcpd"] = true,
	["mtl_firetruck1"] = true,
	["brute_bastion"] = true,
	["declasse_alamo"] = true,
	["mtl_firetruck_tiller"] = true,
	["brute_bus"] = true,
	["vapid_stanier_lcnoose"] = true,
	["predator_lcpd"] = true,
	["vapid_sandking_utility"] = true,
	["mtl_truck_lcpd"] = true,
	["buffalo_lcpd"] = true,
	["declasse_merit"] = true,
	["seashark"] = true,
	["declasse_yosemite_1500"] = true,
	["mtl_firetruck2"] = true,
	["sovereign_lcpd"] = true,
	["declasse_impaler_lx_lcpd_old"] = true,
	["brute_boxville"] = true,
	["declasse_impaler_sz_lcpd_dark"] = true,
	["vapid_speedo"] = true,
	["brute_refuser"] = true,
	["vapid_stanier_retro_lcpd_dark"] = true,
	["patriot_lcnoose"] = true,
	["mtl_pounder"] = true,
	["brute_prison_bus"] = true,
	["declasse_impaler_sz_lcpd"] = true,
	["vapid_interceptor_lcpd_dark"] = true,
	["declasse_yosemite_1500_lcpd_dark"] = true,
	["vapid_interceptor"] = true,
	["brute_trashmaster"] = true,
	["vapid_riata_classic"] = true,
	["albany_emperor_rusty"] = true,
	["maibatsu_mule"] = true,
	["vapid_stanier_lctaxi"] = true,

	--L4D2 Glide
	["l4d_apfuel"] = true,
	["l4d_apcart"] = true,
	["l4d_apbag"] = true,
	["l4d_apcat"] = true,
	["l4d_69charger"] = true,
	["l4d_69sedan"] = true,
	["l4d_pickup_b_78"] = true,
	["l4d_pickup_78"] = true,
	["l4d_82hatchback"] = true,
	["l4d_84sedan"] = true,
	["l4d_95sedan"] = true,
	["l4d_suv_2001"] = true,
	["l4d_pickup_truck_2004"] = true,
	["l4d_boat_trailer_20ft"] = true,
	["l4d_boat_trailer_35ft"] = true,
	["l4d_crownvic"] = true,
	["l4d_motorhome"] = true,
	["l4d_pickup_4x4"] = true,
	["l4d_pickup_dually"] = true,
	["l4d_pickup_regcab"] = true,
	["l4d_nuke_car"] = true,
	["l4d_van"] = true,
	["l4d_ambulance"] = true,
	["l4d_fire_truck"] = true,
	["l4d_apcat2"] = true,
	["l4d_truck_nuke"] = true,
	["l4d_cement_truck"] = true,
	["l4d_deliveryvan"] = true,
	["l4d_flatnose_truck"] = true,
	["l4d_longnose_truck"] = true,
	["l4d_utility_truck_m"] = true,
	["l4d_van_m"] = true,
	["l4d_generator"] = true,
	["l4d_semi_trailer"] = true,
	["l4d_semi_truck"] = true,
	["l4d_tankerdestruction_trailer"] = true,
	["l4d_tanker_trailer"] = true,
	["l4d_utility_truck"] = true,
	["l4d_bus2"] = true,
	["l4d_bus"] = true,
	["l4d_church_bus"] = true,
	["l4d_news_van"] = true,
	["l4d_taxi_old"] = true,
	["l4d_taxi_rural"] = true,
	["l4d_taxi_city"] = true,
	["l4d_tractor"] = true,
	["l4d_tractor01"] = true,
	["l4d_racecar"] = true,
	["l4d_racecar_d"] = true,

	--Vanilla
	["prop_vehicle_prisoner_pod"] = true,
	["prop_vehicle_airboat"] = true,
	["prop_vehicle_jeep"] = true,

}

local IN_PVP_MAGIC_VALUE = 0xFFAAAC -- Don't push this value too far, it's transmited as a 32bit float.
local PVP_NET_FLOAT = "PVPModeEnd"
local function isRasstrelHappeningRightNow()
    return os.time() >= 1798561200 and os.time() < 1800423600
end
---@class Player
local PLAYER = FindMetaTable("Player")

---@return boolean
function PLAYER:InPVPMode()
	return self:GetNWFloat(PVP_NET_FLOAT) > CurTime() or isRasstrelHappeningRightNow()
end

---@return number
function PLAYER:PVPModeEndTime()
	return self:GetNWFloat(PVP_NET_FLOAT)
end

---@return boolean
function PLAYER:IsNoClipping()
	return self:GetMoveType() == MOVETYPE_NOCLIP and not self:InVehicle()
end

---This will throw the player into the PVP mode, it will not deactivate until the player drops a PVP weapon,
---or abuses the backdoor(buildmode_button)
function PLAYER:PutIntoPVP()
	local old_value = self:GetNWFloat(PVP_NET_FLOAT)
	if old_value == IN_PVP_MAGIC_VALUE then return end

	if hook.Run("FSBEnterPVP", self) == false then return end

	self:SetNWFloat(PVP_NET_FLOAT, IN_PVP_MAGIC_VALUE)
	if self:IsNoClipping() then
		self:SetMoveType(MOVETYPE_WALK)
	end

	self:SendLocalizedHint("pvp.entered_pvp", NOTIFY_GENERIC, 3)
end

---Removes all weapons and calls MarkAsReadyForBuild
function PLAYER:PutIntoBUILD()
	if isRasstrelHappeningRightNow() then
		self:SendLocalizedMessage("pvp.dvizuha")
		return
	end
	local player_weapons = self:GetWeapons()
	for _, weapon in ipairs(player_weapons) do
		if not BUILD_WEAPONS[weapon:GetClass()] then
			weapon:Remove()
		end
	end

	self:MarkAsReadyForBuild()
end

---This will set the PVP timer to 50 seconds in the future.
function PLAYER:MarkAsReadyForBuild()
	if self:GetNWFloat(PVP_NET_FLOAT) ~= IN_PVP_MAGIC_VALUE then
		return
	end

	if hook.Run("FSBReadyForBuild", self) == false then return end

	self:SetNWFloat(PVP_NET_FLOAT, CurTime()+PVP_TIMER)
end


function PLAYER:HasPVPWeapons(excluded_class)
	for _, weapon in ipairs(self:GetWeapons()) do
		local class = weapon:GetClass()
		if not BUILD_WEAPONS[class] and class ~= excluded_class then
			return true
		end
	end

	return false
end

---@param seat Vehicle
---@return Vehicle vehicle Glide vehicle if this is a seat, otherwise seat is returned.
function FSB.GetGlideVehicleFromSeat(seat)
	if seat:GetClass() == "prop_vehicle_prisoner_pod" and seat.GlideSeatIndex ~= nil then
		local parent = seat:GetParent()
		---@diagnostic disable-next-line: return-type-mismatch
		return IsValid(parent) and parent or seat
	end

	return seat
end

if SERVER then
	---@param target Player
	hook.Add("EntityTakeDamage", "block_damage_to_build", function (target, dmg)
		local is_player = target:IsPlayer()
		if not is_player then
			if target.IsGlideVehicle and not BUILD_VEHICLES[target:GetClass()] then
				return
			end
			target = target:CPPIGetOwner()
		end
		if not IsValid( target ) then return end
		if target:IsGhostBanned() then return end

		local attacker = dmg:GetAttacker()
		if attacker == target then return end
		if not attacker:IsPlayer() then
			attacker = attacker:CPPIGetOwner()
		end
		if attacker == target then return end

		if not target:InPVPMode() then
			return true
		end
	end)

	hook.Add("EntityTakeDamage", "block_damage_from_build", function (target, dmg)
		local attacker = dmg:GetAttacker()
		if not attacker:IsPlayer() then
			attacker = attacker:CPPIGetOwner()
		end
		if not target:IsPlayer() then
			target = target:CPPIGetOwner()
		end
		if not IsValid( attacker ) then return end
		if not IsValid( target ) then return end
		if attacker == target then return end
		if target:IsGhostBanned() then return end
		if attacker:IsPlayer() and not attacker:InPVPMode() then
			return true
		end
	end)

	-- Malicious compliance with #143
	hook.Add("PlayerButtonDown", "buildmode_button", function (ply, button)
		if button == KEY_XBUTTON_DOWN then
			ply:SetNWFloat(PVP_NET_FLOAT, CurTime())
		end
	end)

	hook.Add("WeaponEquip", "activate_pvp", function (weapon, owner)
		if BUILD_WEAPONS[weapon:GetClass()] then return end

		owner:PutIntoPVP()
	end)

	hook.Add("PlayerLeaveVehicle", "deactivate_glide_pvp", function (ply, veh)
		if ply:HasPVPWeapons() then return end

		ply:MarkAsReadyForBuild()
	end)

	hook.Add("PlayerEnteredVehicle", "activate_glide_pvp", function (ply, veh, role)
		if BUILD_VEHICLES[FSB.GetGlideVehicleFromSeat(veh):GetClass()] then return end

		ply:PutIntoPVP()
	end)

	---@param owner Player
	hook.Add("PlayerDroppedWeapon", "deactivate_pvp", function (owner, dropped_weapon)
		if not BUILD_WEAPONS[dropped_weapon:GetClass()] then
			dropped_weapon.SpawnedOnGround = true
		end

		if not owner:IsPlayer() then return end

		local dropped_class = dropped_weapon:GetClass()
		if owner:HasPVPWeapons(dropped_class) then return end

		owner:MarkAsReadyForBuild()
	end)

	hook.Add("PlayerCanPickupWeapon", "block_build_pickups", function (ply, weapon)
		if ply:InPVPMode() then return end
		if not weapon.SpawnedOnGround then return end

		return false
	end)

	hook.Add("PlayerSpawnedSWEP", "mark_weapon_as_given", function (ply, weapon)
		weapon.SpawnedOnGround = true
	end)

	hook.Add("AllowPlayerPickup", "pickup_weapon_in_build", function (ply, ent)
		if ply:InPVPMode() then return end
		if not ent:IsWeapon() then return end

		return false
	end)

	hook.Add("PostPlayerDeath", "reset_pvp_on_death", function (ply)
		ply:MarkAsReadyForBuild()
	end)

	concommand.Add("build", function (ply, cmd, args, argStr)
		ply:PutIntoBUILD()
	end)
end

local lastmsg = 0
hook.Add("PlayerNoClip", "prevent_noclip_in_pvp", function (ply, enable_noclip)
	if not SERVER and ply ~= LocalPlayer() then return end
	local T = FSB.Translate
	local curtime = CurTime()

	if enable_noclip and ply:InPVPMode() then
		if CLIENT and not math.IsNearlyEqual(lastmsg, curtime, 4) then
			local end_time = ply:PVPModeEndTime()
			lastmsg = curtime
			if isRasstrelHappeningRightNow() then
				FSB.Notify("pvp.dvizuha", NOTIFY_ERROR, 5)
				return
			end
			if end_time == IN_PVP_MAGIC_VALUE then
				FSB.Notify("pvp.no_noclip", NOTIFY_ERROR, 10)
			else
				FSB.Notify("pvp.no_noclip_time", NOTIFY_GENERIC, 5, ply:PVPModeEndTime()-curtime)
			end
		end
		return false
	end
end)
