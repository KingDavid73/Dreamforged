local core,types,self,I=require('openmw.core'),require('openmw.types'),require('openmw.self'),require('openmw.interfaces')
local debug=require('openmw.debug')
local t=0
return {engineHandlers={onFrame=function(dt)
    t=t+dt
    local hp=types.Actor.stats.dynamic.health(self)
    hp.base=100000;hp.current=100000
    if I.UI.getMode()==I.UI.MODE.Interface then I.UI.removeMode(I.UI.MODE.Interface) end
    if t>.25 then
        t=0
        core.sendGlobalEvent('DF_LabelSample',I.AshenLootUI.getLootLabels())
    end
end},eventHandlers={DF_CaptureLoot=function()
    if debug.takeScreenshot then debug.takeScreenshot() end
end}}
