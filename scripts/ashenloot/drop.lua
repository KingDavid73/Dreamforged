-- Local physics resolves each fan position before the global script places it.
local core,self,nearby,util=require('openmw.core'),require('openmw.self'),require('openmw.nearby'),require('openmw.util')
local elapsed,done,origin=0,false,nil
local mask=nearby.COLLISION_TYPE.World+nearby.COLLISION_TYPE.HeightMap+nearby.COLLISION_TYPE.Door
local ray={collisionType=mask}
local lift=util.vector3(0,0,56)
local function findGround()
    local from=origin or self.position-util.vector3(0,0,32)
    local delta=self.position-from
    delta=util.vector3(delta.x,delta.y,0)
    -- Step back toward the corpse when a wall, steep slope or ledge blocks
    -- the preferred position. Short probes avoid roofs and upper storeys.
    for _,step in ipairs({1,.72,.46,.22,0}) do
        local pos=from+delta*step
        local hit=nearby.castRay(pos+lift,pos-util.vector3(0,0,112),ray)
        if hit.hit and hit.hitPos and (not hit.hitNormal or hit.hitNormal.z>=.55) then
            local endPos=hit.hitPos+util.vector3(0,0,20)
            if not nearby.castRay(from+lift,endPos,ray).hit then return hit.hitPos+util.vector3(0,0,8) end
        end
    end
    -- Flying actors and very steep terrain may have no floor in the short probes.
    local below=nearby.castRay(from+lift,from-util.vector3(0,0,2048),ray)
    if below.hit and below.hitPos then return below.hitPos+util.vector3(0,0,8) end
    return from+util.vector3(0,0,8)
end
return {engineHandlers={
    onInit=function(data) origin=data and data.origin end,
    onSave=function() return {origin=origin} end,
    onLoad=function(data) origin=data and data.origin;done=false;elapsed=0 end,
    onUpdate=function(dt)
        if done or not self:isActive() then return end
        elapsed=elapsed+dt
        if elapsed<.05 then return end
        done=true
        core.sendGlobalEvent('AshenLoot_AlignGroundDropResult',{id=self.id,position=findGround()})
    end,
}}
