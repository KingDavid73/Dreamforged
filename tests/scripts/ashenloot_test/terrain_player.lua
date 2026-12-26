local self,core,nearby,util=require('openmw.self'),require('openmw.core'),require('openmw.nearby'),require('openmw.util')
local ray={collisionType=nearby.COLLISION_TYPE.World+nearby.COLLISION_TYPE.HeightMap+nearby.COLLISION_TYPE.Door}
local v=util.vector3
local function ground(pos)
    return nearby.castRay(pos+v(0,0,1600),pos-v(0,0,1600),ray)
end
local function findSlope()
    -- Find two points that are on the same face of a real exterior hillside.
    for ring=1,8 do
        for i=1,12 do
            local dir=v(math.cos(i*math.pi/6),math.sin(i*math.pi/6),0)
            local a=ground(self.position+dir*(ring*190))
            if a.hit and a.hitNormal.z>.82 and a.hitPos.z>64 then
                local b=ground(a.hitPos+dir*160)
                if b.hit and b.hitNormal.z>.82 then
                    local rise=b.hitPos.z-a.hitPos.z
                    if math.abs(rise)>15 and math.abs(rise)<44 and
                        not nearby.castRay(a.hitPos+v(0,0,64),b.hitPos+v(0,0,20),ray).hit then
                        core.sendGlobalEvent('DF_Slope',{a=a.hitPos,b=b.hitPos})
                        return
                    end
                end
            end
        end
    end
    core.sendGlobalEvent('DF_Slope',{})
end
return {eventHandlers={DF_FindSlope=findSlope}}
