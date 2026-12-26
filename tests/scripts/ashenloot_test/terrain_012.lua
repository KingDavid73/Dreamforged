local core,world,I,util=require('openmw.core'),require('openmw.world'),require('openmw.interfaces'),require('openmw.util')
local v=util.vector3
local elapsed,stage,at=0,0,2
local item,slope
local function place(p,from,to)
    item=world.createObject('p_restore_health_b',1)
    item:teleport(p.cell,v(to.x,to.y,from.z+32))
    I.AshenLoot.getState().director.loose[item.id]={item=item,protected=true}
    item:addScript('scripts/ashenloot/drop.lua',{origin=from})
end
local function update(dt)
    elapsed=elapsed+dt
    local p=world.players[1]
    if not p or elapsed<at or stage==99 then return end
    assert(elapsed<40,'timeout '..stage)
    if stage==0 then
        p:teleport('Dreamforged Depth 01',v(1792,2304,8),{onGround=true})
        stage=1;at=elapsed+2
    elseif stage==1 then
        place(p,v(700,2150,8),v(415,2150,8))
        stage=2;at=elapsed+1.5
    elseif stage==2 then
        local pos=item.position
        assert(pos.x>544 and pos.x<700 and math.abs(pos.z-8)<10,'wall '..tostring(pos))
        assert(not item:hasScript('scripts/ashenloot/drop.lua'),'wall script')
        print('[TERRAIN] PASS x=415 outside wall at 544 corrected to '..pos.x)
        p:teleport(world.getExteriorCell(0,0),v(2400,4096,4000),{onGround=true})
        stage=3;at=elapsed+3
    elseif stage==3 then
        p:sendEvent('DF_FindSlope',{})
        stage=4
    elseif stage==4 and slope then
        assert(slope.a,'missing sloped fixture')
        place(p,slope.a+v(0,0,8),slope.b)
        stage=5;at=elapsed+1.5
    elseif stage==5 then
        local delta=(item.position-(slope.b+v(0,0,8))):length()
        assert(delta<10 and not item:hasScript('scripts/ashenloot/drop.lua'),'slope '..delta)
        print('[TERRAIN] PASS exterior height change '..(slope.b.z-slope.a.z)..', landing error '..delta)
        print('[TERRAIN] ALL PASS');stage=99;core.quit()
    end
end
return {eventHandlers={DF_Slope=function(e) slope=e end},engineHandlers={onUpdate=function(dt)
    local ok,e=pcall(update,dt)
    if not ok then print('[TERRAIN] FAIL '..tostring(e));stage=99;core.quit() end
end}}
