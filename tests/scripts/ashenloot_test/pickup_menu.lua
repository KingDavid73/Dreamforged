local menu,core=require('openmw.menu'),require('openmw.core')
local pending
return {eventHandlers={DF_SavePickup=function()
    menu.saveGame('Dreamforged pickup test')
    pending=2
end},engineHandlers={onFrame=function(dt)
    if pending then
        pending=pending-dt
        if pending<=0 then pending=nil;print('[PICKUP] SAVED');core.quit() end
    end
end}}
