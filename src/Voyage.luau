-- Shared, deterministic rules. The server alone changes player state.
local V = {}
V.docks = {
    Cala = {x=0, z=-76, name="Cala Guscio", cx=0, cz=10},
    Porto = {x=570, z=-1164, name="Portorame", cx=570, cz=-1250},
}
V.regrow=30
V.breath=12
V.recovery=3
function V.air(seconds,wet,dt)
    return math.clamp(seconds+(wet and -dt or dt*V.recovery),0,V.breath)
end
V.cost = {Shelter={4,2}, Raft={8,4}}
local fields = {"Wood","Fiber","Shelter","Compass","Raft","Chest","Fragment","Stored","HomeWood","HomeFiber"}
-- One digit per permanent hull ID. 0 = sunk, 1..3 = Cala, 4..6 = Porto.
-- The compact string can travel through attributes, DataStore and the Studio diary.
function V.ship(fleet,id)
    if type(id)~="number" or id%1~=0 or id<1 or id>#fleet then return end
    local n=tonumber(fleet:sub(id,id))
    if n and n>0 then return n>3 and "Porto" or "Cala",(n-1)%3+1 end
end
function V.moored(fleet,port)
    local ids={}
    for i=1,#fleet do
        if V.ship(fleet,i)==port then table.insert(ids,i) end
    end
    return ids
end
function V.updateShip(s,id,port,hp)
    local digit=hp==0 and 0 or hp+(port=="Porto" and 3 or 0)
    s.Fleet=(s.Fleet:sub(1,id-1)..digit..s.Fleet:sub(id+1)):gsub("0+$","")
    s.Raft=#s.Fleet>0 and 1 or 0
end
function V.new(raw)
    local s={}
    for i,k in ipairs(fields) do
        local v=raw and raw[k]
        local limit=(i<=2 or i>=9) and 99 or 1
        s[k]=type(v)=="number" and math.clamp(math.floor(v),0,limit) or 0
    end
    local fleet=raw and raw.Fleet
    s.Fleet=type(fleet)=="string" and fleet:match("^[0-6]*$") or (s.Raft==1 and "3" or "")
    s.Fleet=s.Fleet:gsub("0+$","")
    s.Raft=#s.Fleet>0 and 1 or 0
    return s
end

-- Portable checkpoint for unpublished Studio sessions only. Read 0.2 diaries too.
function V.encode(s,legacy)
    local parts={legacy and "SN1" or "SN2"}
    for _,k in ipairs(fields) do table.insert(parts,tostring(s[k])) end
    if not legacy then table.insert(parts,s.Fleet) end
    return table.concat(parts,"-")
end
function V.decode(code)
    if type(code)~="string" or #code>4096 then return end
    local parts=string.split(code,"-")
    local legacy=parts[1]=="SN1"
    if not legacy and parts[1]~="SN2" or #parts~=#fields+(legacy and 1 or 2) then return end
    local s={Fleet=parts[#fields+2]}
    for i,k in ipairs(fields) do s[k]=tonumber(parts[i+1]) end
    s=V.new(s)
    if V.encode(s,legacy)~=code or s.Fragment>s.Chest or s.Stored>s.Fragment or s.Stored>s.Shelter then return end
    return s
end

function V.act(s,action)
    if action=="Wood" or action=="Fiber" then
        local n=action=="Wood" and 4 or 2
        if s[action]>=99 then return false,"Zaino pieno. Deposita al riparo." end
        local added=math.min(n,99-s[action])
        s[action]+=added
        return true,"+"..added..(action=="Wood" and " legno" or " fibre")
    elseif V.cost[action] then
        if action=="Shelter" and s.Shelter==1 then return false,"Già costruito." end
        local w,f=unpack(V.cost[action])
        if s.Wood<w or s.Fiber<f then
            return false,string.format("Ti mancano %d legni e %d fibre.",math.max(0,w-s.Wood),math.max(0,f-s.Fiber))
        end
        s.Wood-=w
        s.Fiber-=f
        if action=="Raft" then
            local id=s.Fleet:find("0") or #s.Fleet+1
            V.updateShip(s,id,"Cala",3)
            return true,"Zattera "..id.." ormeggiata  •  −8 legni, −4 fibre",id
        end
        s.Shelter=1
        return true,"Riparo pronto. Rinascerai qui."
    elseif action=="Compass" and s.Compass==0 then
        s.Compass=1
        return true,"Bussola di papà • Apri la carta e scegli la rotta."
    elseif action=="Chest" and s.Chest==0 then
        s.Chest=1
        return true,"Cassa dell’archivio • Portala ad Ada."
    elseif action=="Ada" then
        if s.Chest==0 then return false,"Ada  /  Cerca la cassa sotto il pontile, dove si riflettono i tetti." end
        if s.Fragment==1 then return false,"Ada  /  Nel registro manca la data del suo ritorno…" end
        s.Fragment=1
        return true,"Ada  /  È la firma di tuo padre! Prendi il frammento della vela."
    elseif action=="Store" then
        if s.Shelter==0 then return false,"Prima costruisci il riparo." end
        for _,k in ipairs({"Wood","Fiber"}) do
            local amount=math.min(99-s["Home"..k],s[k])
            s[k]-=amount
            s["Home"..k]+=amount
        end
        if s.Fragment==1 and s.Stored==0 then
            s.Stored=1
            return true,"Rotta completata • Il frammento è al sicuro nella carta."
        end
        return true,"Scorte al sicuro nel covo."
    elseif action=="Take" and s.Shelter==1 then
        for _,k in ipairs({"Wood","Fiber"}) do
            local amount=math.min(99-s[k],s["Home"..k])
            s[k]+=amount
            s["Home"..k]-=amount
        end
        return true,"Scorte trasferite nello zaino."
    end
    return false,"Hai già recuperato questo oggetto."
end

function V.bearing(x,z,key)
    local d=V.docks[key]
    return math.atan2(d.x-x,z-d.z)
end
function V.distance(x,z,key)
    local d=V.docks[key]
    return math.sqrt((d.x-x)^2+(d.z-z)^2)
end
-- Approach a tangent when a headland is between the raft and the dock.
local function safeHeading(b)
    local heading=V.bearing(b.x,b.z,b.auto)
    local distance=V.distance(b.x,b.z,b.auto)
    for _,d in pairs(V.docks) do
        local dx,dz=d.cx-b.x,b.z-d.cz
        local range=math.sqrt(dx*dx+dz*dz)
        local along=dx*math.sin(heading)+dz*math.cos(heading)
        local across=dx*math.cos(heading)-dz*math.sin(heading)
        if along>0 and along<distance and math.abs(across)<79 then
            local tangent=math.asin(math.min(1,80/range))
            return math.atan2(dx,dz)+(across>0 and -tangent or tangent)
        end
    end
    return heading
end
function V.step(b,dt)
    local drift=b.steer
    if b.auto then
        local a=safeHeading(b)-b.yaw
        local delta=math.atan2(math.sin(a),math.cos(a))
        drift=math.clamp(delta*2,-1,1)
        b.throttle=math.abs(delta)<.6 and 1 or 0
    end
    b.yaw+=drift*dt*1.65
    local speed=b.throttle*(b.throttle<0 and 9 or 17)
    local x=b.x+math.sin(b.yaw)*dt*speed
    local z=b.z-math.cos(b.yaw)*dt*speed
    for key,d in pairs(V.docks) do
        if V.distance(x,z,key)<15 and (b.auto==key or not b.auto and (b.left or key~=b.origin)) then return key end
        local dx,dz=x-d.cx,z-d.cz
        local r=math.sqrt(dx*dx+dz*dz)
        if r<73 then
            x=d.cx+dx*73/r
            z=d.cz+dz*73/r
        end
    end
    if V.distance(x,z,b.origin)>22 then b.left=true end
    b.x=math.clamp(x,-535,950)
    b.z=math.clamp(z,-1510,260)
end

-- Each crew faces its own two guardians. Time and damage are server-owned.
V.guardians={}
for i,f in ipairs({.34,.66}) do
    local a,b=V.docks.Cala,V.docks.Porto
    V.guardians[i]={x=a.x+(b.x-a.x)*f,z=a.z+(b.z-a.z)*f}
end
V.warning=190
V.reach=125
V.danger=82
V.windup=4
V.recharge=1
function V.encounter(b,now)
    for i,g in ipairs(V.guardians) do
        local d=math.sqrt((g.x-b.x)^2+(g.z-b.z)^2)
        if b.life[i]>0 and d<=V.warning then
            b.enemy=i
            if d<=V.danger then
                b.strike=b.strike or now+V.windup
                if now>=b.strike then
                    b.strike=now+V.windup
                    b.hull-=1
                    return true
                end
            else b.strike=nil end
            return false
        end
    end
    b.enemy=nil
    b.strike=nil
    return false
end
function V.pulse(b,now)
    local i=b.enemy
    if not i or now<(b.ready or 0) then return false end
    local g=V.guardians[i]
    if (b.x-g.x)^2+(b.z-g.z)^2>V.reach^2 then return false end
    b.ready=now+V.recharge
    b.life[i]-=1
    if b.life[i]==0 then b.enemy=nil; b.strike=nil end
    return true
end
return V
