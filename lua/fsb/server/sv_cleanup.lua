local cleanup_in_progress = false

function FSB.CleanUpMap(time_until_cleanup)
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
concommand.Add("gmod_admin_cleanup",function(ply)
	if ply ~= NULL and not ply:IsAdmin() then return end
    local CLEANUP_TIME = 60
    FSB.CleanUpMap(CLEANUP_TIME)
	local nick
	if ply == NULL then
		nick = "[Console]"
	else
		nick = ply:Nick()
	end
    PrintMessage(HUD_PRINTTALK,nick.." started a map cleanup.")
end)
