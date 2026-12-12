-- Local visual effects. Gameplay decisions, including harvest availability and
-- boarding, come from Harbor. No external animation IDs or published assets.
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local T,A=CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local Motion={}
local collecting=0
local function animateAvatar(p)
    local joints,original={},{}
    local function bind(char)
        table.clear(joints);table.clear(original)
        local function track(j)
            if j:IsA("Motor6D") then joints[j]=j.Name:gsub(" ","") end
        end
        char.DescendantAdded:Connect(track)
        for _,j in ipairs(char:GetDescendants()) do track(j) end
    end
    p.CharacterAdded:Connect(bind)
    if p.Character then bind(p.Character) end
    -- Layer poses over Roblox locomotion, clearing our contribution before the next Animator step.
    Run.PreAnimation:Connect(function()
        for j,cf in pairs(original) do
            if j.Parent then j.Transform=cf end
        end
        table.clear(original)
    end)
    Run.PreSimulation:Connect(function()
        local reach=math.clamp(1-(collecting-os.clock())/.55,0,1)
        local boat=workspace:FindFirstChild("Raft_"..p.UserId)
        if reach>=1 and not boat then return end
        local stroke=boat and (boat:GetAttribute("Stroke") or 0) or 0
        local beat=sin(workspace:GetServerTimeNow()*4.6)*stroke
        local bend=sin(reach*math.pi)
        for j,id in pairs(joints) do
            if not j.Parent then joints[j]=nil; continue end
            local pitch,roll=0,0
            if id=="RightShoulder" or id=="LeftShoulder" then
                local side=id=="RightShoulder" and 1 or -1
                pitch=boat and .92+.44*beat or bend*(side==1 and 1.2 or .63)
                roll=side*(boat and .44 or -.16*bend)
            elseif id=="Waist" or id=="RootJoint" then
                pitch=boat and -.1-.16*beat or -.48*bend
            elseif id=="Neck" then
                pitch=boat and .08*beat or -.26*bend
            else continue end
            -- Express the pose in torso axes so R6 and R15 shoulder frames agree.
            local basis=j.C0.Rotation
            original[j]=j.Transform
            j.Transform=basis:Inverse()*A(pitch,0,roll)*basis*j.Transform
        end
    end)
end

function Motion.collect(player,item,duration)
    collecting=os.clock()+.55
    local model=workspace["Cala Guscio"].Resources:FindFirstChild(item)
    if not model then return end
    local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    local container=model.Parent
    local parts={}
    local started=os.clock()
    for _,obj in ipairs(model:GetChildren()) do
        if obj:IsA("BasePart") then
            parts[obj]={cf=obj.CFrame,size=obj.Size,collision=obj.CanCollide}
            obj.CanCollide=false
        end
    end
    task.spawn(function()
        while os.clock()-started<.48 and root and root.Parent do
            local k=math.clamp((os.clock()-started)/.48,0,1)
            local target=root.Position+root.CFrame.RightVector*.7
            for obj,b in pairs(parts) do
                obj.CFrame=b.cf:Lerp(T(target)*b.cf.Rotation,k*k)+Vector3.new(0,2*sin(k*math.pi),0)
                obj.Size=b.size*(1-.94*k*k)
                obj.Transparency=k^5
            end
            Run.RenderStepped:Wait()
        end
        model.Parent=nil
        task.wait(math.max(0,duration-(os.clock()-started)))
        for obj,b in pairs(parts) do
            obj.CFrame=b.cf
            obj.Size=b.size
            obj.Transparency=1
            obj.CanCollide=b.collision
            Tween:Create(obj,TweenInfo.new(.32),{Transparency=0}):Play()
        end
        model.Parent=container
    end)
end

local function person(actor)
    local head,arm,other,body=actor.Testa,actor.Saluto,actor.Braccio,actor.Busto
    local neck,shoulder,elbow,waist=head:GetPivot(),arm:GetPivot(),other:GetPivot(),body:GetPivot()
    local eyes={}
    for _,v in ipairs(head:GetChildren()) do
        if v.Name=="Occhio" then table.insert(eyes,v) end
    end
    local greeting=0
    return function(t,pos,dt)
        local offset=pos-neck.Position
        if offset.Magnitude>125 then return end
        local close=offset.Magnitude<20 and offset.Z>0
        greeting+=( (close and 1 or 0)-greeting)*math.min(1,dt*6)
        local turn=close and math.clamp(math.atan2(offset.X,offset.Z),-.74,.74) or sin(t*.72)*.17
        local lift=Vector3.new(0,.046*sin(t*2.4),0)
        body:PivotTo(waist+lift)
        head:PivotTo((neck+lift)*A(.055*cos(t*2.4),turn,.045*sin(t*1.6)))
        for _,eye in ipairs(eyes) do eye.Size=Vector3.new(.123,t%4.5<.14 and .035 or .22,.07) end
        arm:PivotTo((shoulder+lift)*A(-.23-.13*sin(t*1.9),0,.12+greeting*(2.14+.35*sin(t*6.8))))
        other:PivotTo((elbow+lift)*A(-.4+.22*cos(t*2),0,-.12))
    end
end

local function raft(model)
    local keel=model:WaitForChild("Keel")
    local paddles,wake={},{}
    for _,s in ipairs({-1,1}) do
        local oar=model:WaitForChild(s==1 and "Starboard" or "Port")
        paddles[s]=oar
        local function attach(x)
            local a=Instance.new("Attachment")
            a.Position=Vector3.new(x,0,5)
            a.Parent=keel
            return a
        end
        local foam=Instance.new("Trail")
        foam.Name="Schiuma"
        foam.Attachment0=attach(4.4*s)
        foam.Attachment1=attach(5.5*s)
        foam.Lifetime=1.1
        foam.Color=ColorSequence.new(Color3.fromRGB(228,255,255))
        foam.Transparency=NumberSequence.new(.2,1)
        foam.LightEmission=.45
        foam.Enabled=false
        foam.Parent=keel
        table.insert(wake,foam)
    end
    return function(t)
        local stroke=model:GetAttribute("Stroke") or 0
        local cf=keel.CFrame
        for s,oar in pairs(paddles) do
            local reach=stroke*sin(t*4.6)
            local dip=.34+.36*math.abs(stroke)*cos(t*4.6)
            oar:PivotTo(cf*T(5.4*s,1.8,1)*A(0,-.65*s*reach,-dip*s))
        end
        for _,trail in ipairs(wake) do trail.Enabled=stroke~=0 end
    end
end

function Motion.start(p)
    animateAvatar(p)
    local town=workspace:WaitForChild("Portorame")
    local home=workspace:WaitForChild("Cala Guscio")
    local ada=person(town:WaitForChild("Ada"))
    local merchant=person(town:WaitForChild("Velaio"))
    local crab=home:WaitForChild("GranchioRosso")
    local burrow=crab:GetPivot()
    local flags,boats={},{}
    for _,folder in ipairs({home,town}) do
        for _,v in ipairs(folder:GetChildren()) do
            if v.Name=="Gagliardetto" then flags[v]={v.CFrame,v:GetAttribute("Segment")} end
        end
    end
    local function addBoat(m)
        if m:IsA("Model") and m.Name:match("^Raft_") then boats[m]=raft(m) end
    end
    workspace.ChildAdded:Connect(addBoat)
    for _,m in ipairs(workspace:GetChildren()) do addBoat(m) end
    Run.RenderStepped:Connect(function(dt)
        local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local t=workspace:GetServerTimeNow()
        local pos=root.Position
        ada(t,pos,dt);merchant(t+1.25,pos,dt)
        if (pos-burrow.Position).Magnitude<115 then
            local f=sin(t*.72)
            crab:PivotTo(burrow*T(3.1*f,.065*math.abs(sin(11*t)),.55*sin(t*1.44))*A(0,.29*f,.06*sin(11*t)))
        end
        for v,info in pairs(flags) do
            local phase=t*4.2-info[2]*.74
            v.CFrame=info[1]*T(0,.09*sin(phase),.12*info[2]*cos(phase))*A(0,.28*sin(phase),0)
        end
        for m,update in pairs(boats) do
            if m.Parent then update(t) else boats[m]=nil end
        end
    end)
end
return Motion
