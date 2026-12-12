local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local V=require(RS:WaitForChild("Voyage"))
local event=RS:WaitForChild("VoyageEvent")
local nodes=workspace:WaitForChild("Interactions")
local studio=Run:IsStudio()
local sessions={}
local boats={}
local sea=workspace.Terrain
sea.WaterColor=Color3.fromRGB(10,53,82)
sea.WaterReflectance=.39
sea.WaterTransparency=.32
sea.WaterWaveSize=.43
sea.WaterWaveSpeed=12
sea:FillBlock(CFrame.new(160,-16,-640),Vector3.new(2048,32,2048),Enum.Material.Water)
workspace.SeaPreview:Destroy()
local store
if not studio and game.GameId~=0 then
    store=game:GetService("DataStoreService"):GetDataStore("SecondNorth_01")
end
local function message(p,str)
    event:FireClient(p,"Message",str)
end
local function sync(p)
    local s=sessions[p]
    for k,v in pairs(s.data) do p:SetAttribute(k,v) end
    if studio then p:SetAttribute("Checkpoint",V.encode(s.data)) end
    p:SetAttribute("Ready",true)
end

-- Optimistic version check prevents a stale server overwriting another session.
local function save(p)
    local s=sessions[p]
    if not store or not s or not s.loaded then return end
    while s.saving do task.wait(.1) end
    if not s.dirty then return end
    s.saving=true
    local snapshot=V.new(s.data)
    local version=s.version
    s.dirty=false
    local ok,result=pcall(function()
        return store:UpdateAsync("u"..p.UserId,function(old)
            if (old and old.version or 0)~=version then return nil end
            return {version=version+1,record=snapshot}
        end)
    end)
    if ok and result then s.version+=1 else
        s.dirty=true
        warn("SecondNorth: salvataggio non riuscito",p.UserId)
        p:SetAttribute("SaveError",true)
    end
    s.saving=false
end
local function rootOf(p)
    local c=p.Character
    local h=c and c:FindFirstChildOfClass("Humanoid")
    if h and h.Health>0 then return c:FindFirstChild("HumanoidRootPart") end
end
-- A berth belongs to a physical model, across all players on this server.
local berths={Cala={},Porto={}}
local function release(model)
    local key=model:GetAttribute("Moored")
    if key then
        berths[key][model:GetAttribute("Berth")]=nil
        model:SetAttribute("Moored",nil)
    end
end
local function moor(model,key)
    release(model)
    local slots=berths[key]
    local n=1
    while slots[n] do n+=1 end
    slots[n]=model
    local d=V.docks[key]
    local side=n%2==1 and -1 or 1
    local x=side*(20+math.floor((n-1)%12/2)*19)
    local z=math.floor((n-1)/12)*17-4
    local outward=key=="Cala" and -1 or 1
    model:SetAttribute("Stroke",0)
    model:SetAttribute("Berth",n)
    model:SetAttribute("Moored",key)
    model:PivotTo(CFrame.new(d.x+x,.16,d.z+outward*z)*CFrame.Angles(0,key=="Cala" and 0 or math.pi,0))
end
local function launch(p,s,id)
    local port,hp=V.ship(s.data.Fleet,id)
    if not port then return end
    local model=RS.Raft:Clone()
    model.Name="Raft_"..p.UserId.."_"..id
    model:SetAttribute("Owner",p.UserId)
    model:SetAttribute("ShipId",id)
    model:SetAttribute("Hull",hp)
    s.fleet[id]=model
    moor(model,port)
    model.Parent=workspace
end
local function clearFleet(s)
    for _,model in pairs(s.fleet) do release(model);model:Destroy() end
    table.clear(s.fleet)
end
local function loadFleet(p,s)
    for id=1,#s.data.Fleet do launch(p,s,id) end
end
local function encounterUI(p,b)
    p:SetAttribute("Hull",b.hull)
    p:SetAttribute("Enemy",b.enemy)
    p:SetAttribute("Strike",b.strike)
    p:SetAttribute("ReadyAt",b.ready)
    p:SetAttribute("Life1",b.life[1])
    p:SetAttribute("Life2",b.life[2])
end
local function stop(p,key)
    local b=boats[p]
    if not b then return end
    local s=sessions[p]
    boats[p]=nil
    if b.hull>0 then
        key=key or b.origin
        moor(b.model,key)
        V.updateShip(s.data,b.id,key,b.hull)
        s.dirty=true
        sync(p)
    end
    p:SetAttribute("Afloat",false)
    p:SetAttribute("ActiveShip",nil)
    p:SetAttribute("Pilot",nil)
    p:SetAttribute("Enemy",nil)
    p:SetAttribute("Strike",nil)
    local root=rootOf(p)
    if root then
        root.Anchored=false
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
        local h=p.Character:FindFirstChildOfClass("Humanoid")
        h.AutoRotate=b.rotate
        h:ChangeState(Enum.HumanoidStateType.Running)
    end
end
local function hit(p,b)
    local s=sessions[p]
    V.updateShip(s.data,b.id,b.origin,b.hull)
    s.dirty=true
    sync(p)
    b.model:SetAttribute("Hull",b.hull)
    event:FireClient(p,"Impact",b.hull)
    if b.hull>0 then return end
    s.fleet[b.id]=nil
    stop(p)
    p:SetAttribute("Harbor","Cala")
    message(p,"Zattera affondata! Apri la carta e rientra al molo.")
    local wreck=b.model
    wreck.Name="Relitto"
    wreck:SetAttribute("Stroke",0)
    local cf=wreck:GetPivot()
    task.spawn(function()
        local start=os.clock()
        while os.clock()-start<2.4 do
            local f=(os.clock()-start)/2.4
            wreck:PivotTo(cf*CFrame.new(0,-17*f*f,0)*CFrame.Angles(f*.84,0,f*1.3))
            task.wait(.04)
        end
        wreck:Destroy()
    end)
end
local function land(p,key)
    stop(p,key)
    local root=rootOf(p)
    if root then
        local d=V.docks[key]
        local orient=key=="Cala" and 1 or -1
        local pos=Vector3.new(d.x,7.5,d.z+orient*12)
        root.CFrame=CFrame.lookAt(pos,pos+Vector3.new(0,0,orient))
    end
    p:SetAttribute("Harbor",key)
    message(p,"Approdo  /  "..V.docks[key].name)
end
local function pose(p,b,root)
    local t=workspace:GetServerTimeNow()
    local cf=CFrame.new(b.x,.16+math.sin(t*2.15)*.16,b.z)*CFrame.Angles(0,-b.yaw,0)
        *CFrame.Angles(.025*math.cos(t*2.15),0,.037*math.sin(t*1.72))
    if b.lastThrottle~=b.throttle then
        b.model:SetAttribute("Stroke",b.throttle)
        b.lastThrottle=b.throttle
    end
    b.model:PivotTo(cf)
    root.CFrame=cf*CFrame.new(0,4.6,1)
end
local function begin(p,key,id)
    local root=rootOf(p)
    if not root or boats[p] then return end
    local s=sessions[p]
    local port,hp=V.ship(s.data.Fleet,id)
    if port~=key or not s.fleet[id] then return end
    local d=V.docks[key]
    local target=key=="Cala" and "Porto" or "Cala"
    local z=d.z+(key=="Cala" and -9 or 9)
    local b={origin=key,x=d.x,z=z,yaw=V.bearing(d.x,z,target),throttle=0,steer=0,model=s.fleet[id],
        id=id,hull=hp,life={3,3},input=os.clock()}
    release(b.model)
    local h=p.Character:FindFirstChildOfClass("Humanoid")
    b.rotate=h.AutoRotate
    h.AutoRotate=false
    root.Anchored=true
    h:ChangeState(Enum.HumanoidStateType.Physics)
    boats[p]=b
    pose(p,b,root)
    encounterUI(p,b)
    p:SetAttribute("ActiveShip",id)
    p:SetAttribute("Afloat",true)
    p:SetAttribute("Harbor",key)
    message(p,"Schiva i kraken o colpiscili con 3 impulsi.")
end
-- Keep the air counter on the server. A jump above the waves is not dry land.
local function setAir(p,s,value)
    s.air=value
    local tenths=math.ceil(value*10)
    if tenths~=p:GetAttribute("Air") then p:SetAttribute("Air",tenths) end
end
local function breathe(p,s,dt)
    local root=rootOf(p)
    if not root or not s.loaded then return end
    local h=p.Character:FindFirstChildOfClass("Humanoid")
    local wet=not boats[p] and (root.Position.Y<1.6 or h:GetState()==Enum.HumanoidStateType.Swimming)
    local dry=boats[p] or (h.FloorMaterial~=Enum.Material.Air and h.FloorMaterial~=Enum.Material.Water)
    if wet then
        s.swimming=true
    elseif dry then
        s.swimming=false
    end
    if not s.swimming and s.air==V.breath then return end
    setAir(p,s,V.air(s.air,s.swimming,dt))
    if s.air<=0 then
        h.Health=0
        message(p,"Fiato esaurito. Riparti dal covo con le tue scorte.")
    end
end
-- If all surviving boats are at Portorame, start there to avoid stranding the player.
local function spawnPort(s)
    return s.data.Raft==1 and #V.moored(s.data.Fleet,"Cala")==0 and "Porto" or "Cala"
end
local function join(p)
    if sessions[p] then return end
    local s={data=V.new(),fleet={},version=0,cool={},loaded=false,air=V.breath}
    sessions[p]=s
    local function spawned(char)
        local root=char:WaitForChild("HumanoidRootPart",12)
        if not root then return end
        local humanoid=char:WaitForChild("Humanoid",10)
        if not humanoid then return end
        s.swimming=false
        setAir(p,s,V.breath)
        humanoid.Died:Connect(function() if p.Character==char then stop(p) end end)
        while sessions[p] and not s.loaded do task.wait() end
        if p.Character~=char or not sessions[p] then return end
        if spawnPort(s)=="Porto" then land(p,"Porto");return end
        p:SetAttribute("Harbor","Cala")
        if s.data.Shelter==1 then root.CFrame=CFrame.new(-26,8,18) end
    end
    p.CharacterAdded:Connect(spawned)
    if p.Character then task.spawn(spawned,p.Character) end
    if store then
        local ok,record=pcall(function() return store:GetAsync("u"..p.UserId) end)
        if not ok then
            p:Kick("Salvataggio non disponibile. Riprova tra poco per proteggere i progressi.")
            return
        end
        if record then s.data=V.new(record.record); s.version=record.version end
    end
    if sessions[p]~=s then return end
    loadFleet(p,s)
    s.loaded=true
    sync(p)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
    stop(p)
    if sessions[p] then clearFleet(sessions[p]) end
    save(p)
    sessions[p]=nil
end)
if store then
    task.spawn(function()
        while task.wait(45) do for p in pairs(sessions) do task.spawn(save,p) end end
    end)
    game:BindToClose(function()
        local n=0
        for p in pairs(sessions) do
            n+=1
            task.defer(function() save(p); n-=1 end)
        end
        while n>0 do task.wait(.1) end
    end)
end
local function command(p,op,arg,turn)
    local s=sessions[p]
    local root=rootOf(p)
    if not s or not s.loaded or not root then return end
    local now=os.clock()
    -- Keep continuous helm input from swallowing a discrete pulse or landing.
    local channel=op=="Drive" and "driveAt" or "next"
    if now<(s[channel] or 0) then return end
    s[channel]=now+.025
    local b=boats[p]
    if op=="Rescue" then
        if now<(s.rescue or 0) then return end
        s.rescue=now+3
        land(p,b and b.origin or p:GetAttribute("Harbor") or "Cala")
        return
    end
    if b then
        if op=="Pulse" then
            local index=b.enemy
            if V.pulse(b,workspace:GetServerTimeNow()) then
                encounterUI(p,b)
                event:FireClient(p,"Pulse",index)
                if not b.enemy then message(p,"Kraken sconfitto  •  Via libera!") end
            end
        elseif op=="Pilot" and s.data.Compass==1 and (arg=="Porto" or arg=="Cala") then
            b.auto=arg
            p:SetAttribute("Pilot",arg)
        elseif op=="Drive" and type(arg)=="number" and type(turn)=="number" and math.abs(arg)<=1 and math.abs(turn)<=1 then
            b.auto=nil
            p:SetAttribute("Pilot",nil)
            b.throttle=arg; b.steer=turn; b.input=now
        elseif op=="Land" then
            for key in pairs(V.docks) do
                if V.distance(b.x,b.z,key)<24 then land(p,key);return end
            end
            message(p,"Avvicinati alla lanterna del molo.")
        end
        return
    end
    if op=="Restore" and studio then
        local state=V.decode(arg)
        if state then
            clearFleet(s)
            s.data=state
            loadFleet(p,s)
            sync(p)
            land(p,spawnPort(s))
            message(p,"Diario e flotta ripristinati.")
        else message(p,"Codice non valido.") end
        return
    end
    local build=op=="Build"
    if build then op="Use";arg="DockCala" end
    if op~="Use" or type(arg)~="string" or #arg>22 then return end
    local n=nodes:FindFirstChild(arg=="Take" and "Shelter" or arg)
    if not n or (n.Position-root.Position).Magnitude>12 then return end
    if now<(s.cool[arg] or 0) then return end
    -- Only a legitimate docking can change island. Swimming or teleporting never unlocks the archive.
    local atPort=p:GetAttribute("Harbor")=="Porto"
    if (arg=="DockPorto" or arg=="Chest" or arg=="Ada")~=atPort then return end
    local action=arg:gsub("%d+$","")
    if action=="DockCala" or action=="DockPorto" then
        local key=action:sub(5)
        local first=V.moored(s.data.Fleet,key)[1]
        if not build and first then begin(p,key,turn or first);return end
        if turn~=nil then return end
        if action=="DockPorto" then message(p,"Costruisci la zattera a Cala Guscio.");return end
        action="Raft"
    elseif action=="Shelter" and s.data.Shelter==1 then action="Store" end
    local changed,msg,id=V.act(s.data,action)
    if changed then
        if id then launch(p,s,id) end
        s.dirty=true
        sync(p)
        if action=="Wood" or action=="Fiber" then
            s.cool[arg]=now+V.regrow
            event:FireClient(p,"Cooldown",arg)
        else s.cool[arg]=now+.45 end
    end
    message(p,msg)
end
event.OnServerEvent:Connect(command)
Run.Heartbeat:Connect(function(dt)
    local now=os.clock()
    for p,s in pairs(sessions) do breathe(p,s,dt) end
    for p,b in pairs(boats) do
        local root=rootOf(p)
        if not root then stop(p);continue end
        if not b.auto and now-b.input>.6 then b.steer=0;b.throttle=0 end
        local key=V.step(b,math.min(dt,.1))
        if key then land(p,key);continue end
        pose(p,b,root)
        local enemy,strike=b.enemy,b.strike
        local damage=V.encounter(b,workspace:GetServerTimeNow())
        if damage or enemy~=b.enemy or strike~=b.strike then encounterUI(p,b) end
        if damage then hit(p,b) end
    end
end)
print("[SecondNorth] Porto pronto")
