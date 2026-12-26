local self, types = require('openmw.self'), require('openmw.types')
return {eventHandlers={GearTest_Equip=function(data)
    local slots=types.Actor.EQUIPMENT_SLOT
    types.Actor.setEquipment(self,{[slots.Cuirass]=data.armor,[slots.LeftRing]=data.ring})
end}}
