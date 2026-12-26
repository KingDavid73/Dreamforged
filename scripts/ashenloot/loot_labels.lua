-- Only the global director knows which physical stacks are unclaimed rewards.
-- Keep these short-lived HUD handles out of save data.
local self,ui,util=require('openmw.self'),require('openmw.ui'),require('openmw.util')
local nearby,I=require('openmw.nearby'),require('openmw.interfaces')
local C=require('scripts.ashenloot.config')
local Display=require('scripts.ashenloot.loot_display')
local View=require('scripts.ashenloot.delve_view')
local M={}
local list,widgets={},{}
local view,elapsed,probe=nil,0,1
local collision={collisionType=nearby.COLLISION_TYPE.World+nearby.COLLISION_TYPE.HeightMap+nearby.COLLISION_TYPE.Door}
local lift=util.vector3(0,0,18)
local function hide(id)
    local row=widgets[id]
    if row then row.element:destroy();widgets[id]=nil end
end
local function clear()
    for id in pairs(widgets) do hide(id) end
end
function M.reset()
    clear();list={};view=nil;probe=1
end
function M.receive(event)
    if not self.cell or event.cell~=self.cell.id then return end
    local known={}
    for _,r in ipairs(list) do if r.item and r.item:isValid() then known[r.item.id]=r.clear end end
    list=event.rows
    for _,r in ipairs(list) do if r.item and r.item:isValid() then r.clear=known[r.item.id] end end
    if #list==0 then clear() end
end
function M.capture()
    if #list==0 or not C.groundLabels or I.UI.getMode() then view=nil;return end
    view=View.capture(1)
end
local function draw(r,x,y)
    local item=r.item
    local id=item.id
    local row=widgets[id]
    if not row or row.count~=item.count then
        if row then hide(id) end
        local name=item.type.record(item).name or ''
        name=name:gsub('^Dreamforged ','')
        if item.count>1 then name=name..' x'..item.count end
        local c=Display.color(r.tier)
        local layout={layer='HUD',template=I.MWUI.templates.boxTransparent,
            props={position=util.vector2(x,y),anchor=util.vector2(0.5,1)},
            content=ui.content{{type=ui.TYPE.Text,template=I.MWUI.templates.textNormal,
                props={text=name,textColor=util.color.rgb(c[1],c[2],c[3])}}}}
        widgets[id]={element=ui.create(layout),x=x,y=y,count=item.count}
    elseif row.x~=x or row.y~=y then
        row.x,row.y=x,y
        row.element.layout.props.position=util.vector2(x,y)
        row.element:update()
    end
end
local function valid(item)
    return item and item:isValid() and item.count>0 and item.enabled and not item.parentContainer
        and item.cell and (item.cell==self.cell or (item.cell.isExterior and self.cell.isExterior))
end
function M.frame(dt)
    if #list==0 then return end
    if not view or not self.cell or not C.enabled or not C.groundLabels or I.UI.getMode() then clear();return end
    elapsed=elapsed+dt
    if elapsed<1/30 then return end
    elapsed=0
    -- Stagger wall tests even when a large wave dies at once. Use the player's
    -- sight line so cutaway isometric roofs don't hide everything underneath.
    local origin=self.position+util.vector3(0,0,65)
    for _=1,math.min(2,#list) do
        if probe>#list then probe=1 end
        local row=list[probe];probe=probe+1
        row.clear=valid(row.item) and not nearby.castRay(origin,row.item.position+lift,collision).hit
    end
    local screen=ui.screenSize()
    local used,shown={},{}
    for _,r in ipairs(list) do
        if #used>=6 then break end
        if r.clear and valid(r.item) then
            local d=r.item.position+lift-view.position
            local depth=d:dot(view.forward)
            if depth>1 then
                local x=math.floor(screen.x*(.5+.5*d:dot(view.right)/(depth*view.horizontal)))
                local y=math.floor(screen.y*(.5-.5*d:dot(view.up)/(depth*view.vertical)))
                if x>40 and x<screen.x-40 and y>32 and y<screen.y then
                    x=math.max(math.min(184,screen.x/2),math.min(screen.x-184,x))
                    local base=y
                    for _=1,3 do
                        local clash=false
                        for _,u in ipairs(used) do
                            if math.abs(x-u.x)<335 and math.abs(y-u.y)<32 then clash=true;break end
                        end
                        if not clash then break end
                        y=y-33
                    end
                    if y>32 and base-y<99 then
                        used[#used+1]={x=x,y=y};shown[r.item.id]=true;draw(r,x,y)
                    end
                end
            end
        end
    end
    for id in pairs(widgets) do if not shown[id] then hide(id) end end
end
function M.status()
    local ids={}
    for id in pairs(widgets) do ids[#ids+1]=id end
    return {tracked=#list,visible=ids}
end
return M
