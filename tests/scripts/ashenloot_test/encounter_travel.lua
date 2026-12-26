local core,world,I=require('openmw.core'),require('openmw.world'),require('openmw.interfaces')
local storage,util,types=require('openmw.storage'),require('openmw.util'),require('openmw.types')
local C=require('scripts.ashenloot.config')
local function set(k,v) storage.globalSection(C.groupKey(k)):set(k,v) end
local t,nextStep,stage,requested=0,0,0,0
local function step(dt)
    t=t+dt
    local p=world.players[1]
    if not p or not I.AshenLoot then return end
    local state=I.AshenLoot.getState()
    local d=state.director
    if stage==0 and t>=2 then
        set('settlementSuppression',false)
        set('creatureVariety',0)
        set('worldBosses',false)
        set('exteriorBudget',0)
        p:teleport(world.getExteriorCell(0,0),util.vector3(2400,4096,4000),{onGround=true})
        stage=1
        nextStep=t+2
    elseif stage>0 and t>=nextStep then
        nextStep=t+2
        if t<36 then p:teleport(p.cell,p.position+util.vector3(220,0,40),{onGround=true}) end
        if stage==1 and t>=12 then
            assert(requested==0 and not next(d.dens),'outdoor budget zero did not prevent requests')
            print('[TRAVEL] PASS no requests with zero outdoor budget')
            set('exteriorBudget',6)
            d.outdoor.pressure=100
            stage=2
        elseif stage==2 then
            local living,ordinary,threat=0,0,0
            for _,a in ipairs(world.activeActors) do
                if d.generated[a.id]=='director' and a.enabled and not types.Actor.isDead(a) then
                    assert(a.recordId~='guar_pack','pack guar selected')
                    if state.elites[a.id]==false then ordinary=ordinary+1 end
                    living=living+1
                    threat=threat+(d.directorCosts[a.id] or 1)
                end
            end
            assert(threat<=9.001,'living threat exceeded default limit')
            if requested>=5 and living>=3 and ordinary>=2 then
                print('[TRAVEL] ALL PASS requested='..requested..' living='..living..' ordinaryPrepared='..ordinary..' threat='..threat)
                stage=3
                core.quit()
            end
        end
    end
    if t>60 and stage~=3 then error('travel timeout '..tostring(d.outdoor.debug and d.outdoor.debug.detail)) end
end
return {engineHandlers={onUpdate=function(dt)
    local ok,err=pcall(step,dt)
    if not ok then print('[TRAVEL] FAIL '..tostring(err));core.quit() end
end},eventHandlers={EncounterTest_Request=function(e)
    requested=math.max(requested,e.count)
    print('[TRAVEL] requested '..e.count..' actors')
end}}
