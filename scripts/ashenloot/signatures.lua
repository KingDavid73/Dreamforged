-- Named alternatives within the selected weapon family. No extra reward roll.
local types = require('openmw.types')
local core = require('openmw.core')
local R = require('scripts.ashenloot.rules')
local M = {}
local T = types.Weapon.TYPE
local families = {melee='emberwrit', ranged='reedwake', staff='hushglass'}
local defs = {
    emberwrit = {
        name='Emberwrit', base='dwarven claymore', category=T.LongBladeTwoHand, speed=0.87,
        detail='A slow Dwemer blade. Each stroke leaves the foe open to the next burn.',
        enchant=function(power, effect)
            return {
                effect('weaknesstofire', 18+power, core.magic.RANGE.Touch, 5),
                effect('firedamage', 8+power, core.magic.RANGE.Touch, 2),
                effect('fireshield', 5+power, core.magic.RANGE.Self, 4),
            }
        end,
    },
    reedwake = {
        name='Reedwake', base='chitin short bow', category=T.MarksmanBow, speed=1.22,
        detail='A light Bitter Coast bow. Cast to slow pursuit and slip out of reach.',
        enchant=function(power, effect)
            return {
                effect('drainattribute', 16+power, core.magic.RANGE.Target, 6, 'speed'),
                effect('poison', 5+power, core.magic.RANGE.Target, 3),
                effect('fortifyattribute', 7+math.floor(power/2), core.magic.RANGE.Self, 6, 'speed'),
            }
        end,
    },
    hushglass = {
        name='Hushglass', base='ebony staff', category=T.BluntTwoWide, speed=0.95,
        detail='A staff of the Telvanni isles. Cast to silence a rival and siphon magicka.',
        enchant=function(power, effect)
            return {
                effect('silence', 1, core.magic.RANGE.Target, 3),
                effect('absorbmagicka', 6+power, core.magic.RANGE.Target, 2),
                effect('shockdamage', 14+2*power, core.magic.RANGE.Target, 1),
            }
        end,
    },
}
function M.choose(entry, spec, seed)
    local id = families[entry.category]
    if not id or entry.kind~=types.Weapon or spec.tier<5 then return entry end
    if R.stream(seed,'gear-signature-v1')(100) > (spec.tier==6 and 30 or 20) then return entry end
    -- Overhauls may replace even a stock base with a scripted or unrelated item.
    local def = defs[id]
    local base = types.Weapon.records[def.base]
    if not base or base.mwscript or base.enchant or base.type~=def.category then return entry end
    spec.signature = id
    spec.baseQualityTier = spec.tier+1
    return {kind=types.Weapon, id=base.id, category=entry.category, qualityTier=spec.baseQualityTier}
end

function M.make(base, spec, effect)
    local def = assert(defs[spec.signature])
    local rarity = R.rarities[spec.tier].name
    local level = spec.dropLevel or spec.level
    local power = math.min(12, math.floor((level-1)/8)) + (spec.tier-5)*3
    local strike = def.category==T.LongBladeTwoHand
    local effects = def.enchant(power, effect)
    local damage = strike and 42+power*2 or (def.category==T.MarksmanBow and 22+power*2 or 17+power)
    local draft = {
        template=base, icon='df/'..spec.signature..'.dds', name='['..rarity..'] '..def.name,
        value=0, isMagical=true, speed=base.speed*def.speed,
    }
    local peak = math.max(1, base.chopMaxDamage, base.slashMaxDamage, base.thrustMaxDamage)
    for _,key in ipairs({'chopMinDamage','chopMaxDamage','slashMinDamage','slashMaxDamage','thrustMinDamage','thrustMaxDamage'}) do
        local n = base[key]
        draft[key] = n==0 and 0 or math.max(1, math.floor(n*damage/peak+0.5))
    end
    local details = {def.detail, (strike and 'Cast on strike' or 'Cast on use')..
        ' | Peak damage '..damage..' | Speed '..string.format('%.2f',draft.speed)}
    for _,e in ipairs(effects) do
        local rec = core.magic.effects.records[e.id]
        details[#details+1] = (rec and rec.name or e.id)..(e.affectedAttribute and ' '..e.affectedAttribute or '')
            ..' '..e.magnitudeMin..' for '..e.duration..'s'..(e.range==core.magic.RANGE.Self and ' on self' or '')
    end
    details[#details+1] = 'Drop level '..level
    local world = require('openmw.world')
    draft.enchant = world.createRecord(core.magic.enchantments.createRecordDraft{
        type=strike and core.magic.ENCHANTMENT_TYPE.CastOnStrike or core.magic.ENCHANTMENT_TYPE.CastOnUse,
        cost=1, charge=10000, isAutocalc=false, effects=effects,
    }).id
    local record = world.createRecord(types.Weapon.createRecordDraft(draft))
    return record.id, {name=draft.name, tier=spec.tier, rarity=rarity, signature=spec.signature,
        level=level, dropLevel=level, baseQualityTier=spec.baseQualityTier,
        details=details, source='Dreamforged', baseId=base.id, enchantmentId=draft.enchant,
        itemType='weapon', procs={}, zeroGold=true}
end
return M
