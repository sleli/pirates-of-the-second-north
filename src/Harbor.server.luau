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
sea.WaterColor=Color3.fromRGB(28,154,170)
sea.WaterReflectance=.27
sea.WaterTransparency=.48
sea.WaterWaveSize=.24
sea.WaterWaveSpeed=9
sea:FillBlock(CFrame.new(0,-16,-360),Vector3.new(2048,32,2048),Enum.Material.Water)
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
local function dropBoat(p)
    local b=boats[p]
    if b then b.model:Destroy() end
    boats[p]=nil
    p:SetAttribute("Afloat",false)
    p:SetAttribute("Pilot",nil)
    local root=rootOf(p)
    if root then
        root.Anchored=false
        root.AssemblyLinearVelocity=Vector3.zero
        root.AssemblyAngularVelocity=Vector3.zero
    end
end
local function land(p,key)
    dropBoat(p)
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
local function begin(p,key)
    local root=rootOf(p)
    if not root or boats[p] then return end
    local d=V.docks[key]
    local target=key=="Cala" and "Porto" or "Cala"
    local z=d.z+(key=="Cala" and -9 or 9)
    local b={origin=key,x=d.x,z=z,yaw=V.bearing(d.x,z,target),throttle=0,steer=0,model=RS.Raft:Clone(),input=os.clock()}
    b.model.Name="Raft_"..p.UserId
    root.Anchored=true
    boats[p]=b
    pose(p,b,root)
    b.model.Parent=workspace
    p:SetAttribute("Afloat",true)
    p:SetAttribute("Harbor",key)
    message(p,"Al timone  /  Prendi il largo o scegli la rotta assistita.")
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
local function join(p)
    if sessions[p] then return end
    local s={data=V.new(),version=0,cool={},loaded=false,air=V.breath}
    sessions[p]=s
    local function spawned(char)
        local root=char:WaitForChild("HumanoidRootPart",12)
        if not root then return end
        local humanoid=char:WaitForChild("Humanoid",10)
        if not humanoid then return end
        s.swimming=false
        setAir(p,s,V.breath)
        humanoid.Died:Connect(function() dropBoat(p) end)
        while sessions[p] and not s.loaded do task.wait() end
        if p.Character~=char or not sessions[p] then return end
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
    s.loaded=true
    sync(p)
end
Players.PlayerAdded:Connect(join)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(join,p) end
Players.PlayerRemoving:Connect(function(p)
    dropBoat(p)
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
    if now<(s.next or 0) then return end
    s.next=now+.025
    local b=boats[p]
    if op=="Rescue" then
        if now<(s.rescue or 0) then return end
        s.rescue=now+3
        land(p,b and b.origin or p:GetAttribute("Harbor") or "Cala")
        return
    end
    if b then
        if op=="Pilot" and s.data.Compass==1 and (arg=="Porto" or arg=="Cala") then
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
            s.data=state
            sync(p)
            p:SetAttribute("Harbor","Cala")
            root.CFrame=CFrame.new(0,8,14)
            message(p,"Diario ripristinato a Cala Guscio.")
        else message(p,"Codice non valido.") end
        return
    end
    if op~="Use" or type(arg)~="string" or #arg>22 then return end
    local n=nodes:FindFirstChild(arg=="Take" and "Shelter" or arg)
    if not n or (n.Position-root.Position).Magnitude>12 then return end
    if now<(s.cool[arg] or 0) then return end
    -- Only a legitimate docking can change island. Swimming or teleporting never unlocks the archive.
    local atPort=p:GetAttribute("Harbor")=="Porto"
    if (arg=="DockPorto" or arg=="Chest" or arg=="Ada")~=atPort then return end
    local action=arg:gsub("%d+$","")
    if action=="DockCala" or action=="DockPorto" then
        if s.data.Raft==1 then begin(p,action:sub(5));return end
        if action=="DockPorto" then message(p,"Costruisci la zattera a Cala Guscio.");return end
        action="Raft"
    elseif action=="Shelter" and s.data.Shelter==1 then action="Store" end
    local changed,msg=V.act(s.data,action)
    if changed then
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
        if not root then dropBoat(p);continue end
        if not b.auto and now-b.input>.6 then b.steer=0;b.throttle=0 end
        local key=V.step(b,math.min(dt,.1))
        if key then land(p,key) else pose(p,b,root) end
    end
end)
print("[SecondNorth] Porto pronto")
