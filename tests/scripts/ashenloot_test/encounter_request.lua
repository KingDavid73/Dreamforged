local core=require('openmw.core')
return {eventHandlers={AshenLoot_FindSpawn=function(e)
    if e.director and not e.den and not e.denWave then
        core.sendGlobalEvent('EncounterTest_Request',{count=e.count,token=e.token})
    end
end}}
