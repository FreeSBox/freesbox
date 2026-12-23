-- Fixes those stupid fucking elements that map authors thought would be funny to add.
local BAD_ENTS = {
    ["gm_novenka_improved"] = {
        ["trigger_physics_trap"] = true,
        ["lua_run"] = true,
    },
    ["gm_bigcity_winter"] = {
        ["*174"] = true, -- The "screamer" blinder
    },
}
local list = BAD_ENTS[game.GetMap()]
if not list then return end
local function cleanupBad()
    for _,ent in ents.Iterator() do
        if list[ent:GetClass()] or list[ent:GetModel()] then
            Msg("The author of this map thought it would be a great idea to add "..tostring(ent).."\n")
            ent:Remove()
        end
    end
    Msg("Removed map garbage.\n")
end
hook.Add("PostCleanupMap","RemoveStupidMapElementsOnCleanup",cleanupBad)
hook.Add("InitPostEntity","RemoveStupidMapElementsOnInit",cleanupBad)
