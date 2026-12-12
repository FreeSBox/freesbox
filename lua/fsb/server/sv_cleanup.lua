local cleanup_in_progress = false
local CLEANUP_TIME = 60 -- Default cleanup time
function FSB.CleanUpMap(time_until_cleanup)
	time_until_cleanup = time_until_cleanup or CLEANUP_TIME
	FSB.PushLog("Cleanup initialized, will cleanup in %f seconds", time_until_cleanup)
	local cur_time = CurTime()
	FSB.BroadcastTimer(cur_time, cur_time+time_until_cleanup, "timer.cleanup")
	cleanup_in_progress = true

	timer.Create("fsb_cleanup_timer", time_until_cleanup, 1, function ()
		game.CleanUpMap()
		physenv.SetPhysicsPaused(false)
		cleanup_in_progress = false
	end)
end

function FSB.CancelCleanUp()
	if not timer.Exists("fsb_cleanup_timer") then return end
	timer.Stop("fsb_cleanup_timer")
	FSB.PushLog("Cleanup cancelled")

	FSB.StopTimer()
	physenv.SetPhysicsPaused(false)
	cleanup_in_progress = false
end

function FSB.IsCleanUpInProgress()
	return cleanup_in_progress
end

-- If you need to cleanup the map fast, just use ulx cleanup 10. Leave some warning atleast, dimwit
concommand.Remove("gmod_admin_cleanup")
concommand.Add("gmod_admin_cleanup",function(ply,_,_,args)
	if ply ~= NULL and not ply:IsAdmin() then
		ply:SendLocalizedHint("no_permission")
		return
	end
	if args ~= "" then
		args = string.Trim(string.lower(args))
		ply:SendLocalizedHint("cleanup.class",NOTIFY_CLEANUP,3,args)
		for _,ent in ents.Iterator() do
			if ent:GetClass() == args then
				ent:Remove()
			end
		end
		return
	end
	FSB.CleanUpMap(CLEANUP_TIME)
	local nick = "[Console]"
	if IsValid(ply) then
		nick = ply:Nick()
	end
	FSB.SendLocalizedMessage("cleanup.start",ply:Nick())
end)
