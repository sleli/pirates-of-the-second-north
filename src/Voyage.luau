-- Shared, deterministic rules. The server alone changes player state.
local V = {}
V.docks = {
    Cala = {x=0, z=-76, name="Cala Guscio", cx=0, cz=10},
    Porto = {x=330, z=-644, name="Portorame", cx=330, cz=-730},
}
V.regrow=30
V.breath=12
V.recovery=3
function V.air(seconds,wet,dt)
    return math.clamp(seconds+(wet and -dt or dt*V.recovery),0,V.breath)
end
V.cost = {Shelter={4,2}, Raft={8,4}}
local fields = {"Wood","Fiber","Shelter","Compass","Raft","Chest","Fragment","Stored","HomeWood","HomeFiber"}
function V.new(raw)
    local s={}
    for i,k in ipairs(fields) do
        local v=raw and raw[k]
        local limit=(i<=2 or i>=9) and 99 or 1
        s[k]=type(v)=="number" and math.clamp(math.floor(v),0,limit) or 0
    end
    return s
end

-- Portable checkpoint for unpublished Studio sessions only.
function V.encode(s)
    local parts={"SN1"}
    for _,k in ipairs(fields) do table.insert(parts,tostring(s[k])) end
    return table.concat(parts,"-")
end
function V.decode(code)
    if type(code)~="string" or #code>50 then return end
    local parts=string.split(code,"-")
    if #parts~=#fields+1 or parts[1]~="SN1" then return end
    local s={}
    for i,k in ipairs(fields) do s[k]=tonumber(parts[i+1]) end
    s=V.new(s)
    if V.encode(s)~=code or s.Fragment>s.Chest or s.Stored>s.Fragment or s.Stored>s.Shelter then return end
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
        if s[action]==1 then return false,"Già costruito." end
        local w,f=unpack(V.cost[action])
        if s.Wood<w or s.Fiber<f then
            return false,string.format("Ti mancano %d legni e %d fibre.",math.max(0,w-s.Wood),math.max(0,f-s.Fiber))
        end
        s.Wood-=w
        s.Fiber-=f
        s[action]=1
        return true,action=="Raft" and "Zattera pronta. Sali dal molo." or "Riparo pronto. Rinascerai qui."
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
    b.x=math.clamp(x,-355,650)
    b.z=math.clamp(z,-990,260)
end
return V
