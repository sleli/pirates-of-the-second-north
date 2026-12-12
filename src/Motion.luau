-- Local visual effects. Gameplay decisions, including harvest availability and
-- boarding, come from Harbor. No external animation IDs or published assets.
local Run=game:GetService("RunService")
local Tween=game:GetService("TweenService")
local T,A=CFrame.new,CFrame.Angles
local sin,cos=math.sin,math.cos
local RS=game:GetService("ReplicatedStorage")
local V=require(RS:WaitForChild("Voyage"))
local Motion={}
local collecting=0
function Motion.animateAvatar(p)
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
        local active=p:GetAttribute("ActiveShip")
        local aboard=active and p:GetAttribute("Afloat")
        if reach>=1 and not aboard then return end
        local boat=aboard and workspace:FindFirstChild("Raft_"..p.UserId.."_"..active)
        local stroke=boat and (boat:GetAttribute("Stroke") or 0) or 0
        local beat=sin(workspace:GetServerTimeNow()*4.6)*stroke
        local bend=sin(reach*math.pi)
        for j,id in pairs(joints) do
            if not j.Parent then joints[j]=nil; continue end
            local pitch,roll=0,0
            if id=="RightShoulder" or id=="LeftShoulder" then
                local side=id=="RightShoulder" and 1 or -1
                pitch=aboard and .92+.44*beat or bend*(side==1 and 1.2 or .63)
                roll=side*(aboard and .44 or -.16*bend)
            elseif id=="Waist" or id=="RootJoint" then
                pitch=aboard and -.1-.16*beat or -.48*bend
            elseif id=="Neck" then
                pitch=aboard and .08*beat or -.26*bend
            elseif not aboard then continue end
            -- Express the pose in torso axes so R6 and R15 shoulder frames agree.
            local basis=j.C0.Rotation
            original[j]=j.Transform
            -- At the helm replace locomotion on every joint, including hips and knees.
            -- On shore, collection still layers over normal walking.
            j.Transform=basis:Inverse()*A(pitch,0,roll)*basis*(aboard and CFrame.identity or j.Transform)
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

local function raft(model,p)
    local keel=model:WaitForChild("Keel")
    local paddles,wake={},{}
    local tag
    if model:GetAttribute("Owner")==p.UserId then
        tag=Instance.new("BillboardGui")
        tag.Size=UDim2.fromOffset(130,26)
        tag.StudsOffset=Vector3.new(0,5,0)
        tag.MaxDistance=85
        tag.Parent=keel
        local title=Instance.new("TextLabel")
        title.Size=UDim2.fromScale(1,1)
        title.BackgroundTransparency=.22
        title.BackgroundColor3=Color3.fromRGB(16,44,60)
        title.TextColor3=Color3.fromRGB(255,230,174)
        title.TextSize=14
        title.Font=Enum.Font.GothamBold
        title.Text="Zattera "..model:GetAttribute("ShipId")
        title.Parent=tag
    end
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
        if tag then tag.Enabled=model:GetAttribute("Moored")~=nil end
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

-- Effects are local to the crossing. Only Harbor can resolve a hit.
local function flash(cf,size,goal,color,duration)
    local f=Instance.new("Part")
    f.Name="Spuma"
    f.Anchored=true
    f.CanCollide=false
    f.CanTouch=false
    f.CanQuery=false
    f.CastShadow=false
    f.Material=Enum.Material.Neon
    f.Transparency=.25
    f.Color=color
    f.Shape=Enum.PartType.Ball
    f.CFrame=cf
    f.Size=size
    f.Parent=workspace
    Tween:Create(f,TweenInfo.new(duration),{Size=goal,Transparency=1}):Play()
    game:GetService("Debris"):AddItem(f,duration)
end
local spray=Color3.fromRGB(145,232,240)
local flame=Color3.fromRGB(255,103,54)
local beasts={}
function Motion.impact(p,index)
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local pos=root.Position
    local beast=beasts[index]
    if beast then
        local aim=beast:GetPivot().Position+Vector3.new(0,6,0)
        local cf=CFrame.lookAt((pos+aim)*.5,aim)
        local dist=(aim-pos).Magnitude
        flash(cf,Vector3.new(.45,.45,dist),Vector3.new(3,3,dist),spray,.36)
        flash(T(aim),Vector3.one,Vector3.one*23,spray,.45)
    else
        flash(T(pos-Vector3.new(0,3,0)),Vector3.new(8,1,8),Vector3.new(27,8,27),flame,.52)
    end
end
local function guardian(p,index,g)
    local m=RS:WaitForChild("Kraken"):Clone()
    beasts[index]=m
    local arms={}
    for _,a in ipairs(m:GetChildren()) do
        if a:IsA("Model") then
            table.insert(arms,{a,m:GetPivot():ToObjectSpace(a:GetPivot()),a:GetAttribute("Side"),a:GetAttribute("Index")})
        end
    end
    local height=-24
    local nextFoam=0
    local origin=Vector3.new(g.x,0,g.z)
    local lane=Vector3.new(V.docks.Porto.x,0,V.docks.Porto.z-V.docks.Cala.z).Unit
    local side=Vector3.new(lane.Z,0,-lane.X)*(index==1 and 1 or -1)
    return function(t,pos,dt,look)
        local target=Vector3.new(pos.X,0,pos.Z)
        local distance=(origin-target).Magnitude
        local live=(p:GetAttribute("Life"..index) or 0)>0
        if not p:GetAttribute("Afloat") or distance>265 or (not live and height< -23) then
            m.Parent=nil
            height=-24
            return
        end
        -- Emerge beside the keel, leaving the central channel clear.
        local base=origin+side*24
        local strike=p:GetAttribute("Enemy")==index and p:GetAttribute("Strike")
        local wind=math.clamp(strike and 1-(strike-t)/V.windup or 0,0,1)
        local chase=math.clamp((155-distance)/65,0,1)
        -- Stay off the bow while attacking so the skipper can see the wind-up.
        local forward=Vector3.new(look.X,0,look.Z).Unit
        local flank=Vector3.new(forward.Z,0,-forward.X)*(index==1 and 1 or -1)
        local approach=target+forward*(35-15*wind^5)+flank*19
        base=base:Lerp(approach,chase*chase*(3-2*chase))
        local delta=target-base
        local dir=delta.Magnitude>.01 and delta.Unit or lane
        height+=((live and 0 or -24)-height)*math.min(1,dt*3)
        local center=base+Vector3.new(0,height+.63*sin(2.6*t)+3*wind,0)
        local cf=CFrame.lookAt(center,center-dir)*A(.09*sin(t*2),0,.085*cos(t*1.6))
        m:PivotTo(cf)
        m.Parent=workspace
        for _,info in ipairs(arms) do
            local phase=t*2.7+info[4]*1.3+info[3]
            info[1]:PivotTo(cf*info[2]*A(.28*sin(phase)+1.2*wind^6,0,info[3]*.27*cos(phase)))
        end
        if t>=nextFoam then
            nextFoam=t+.32
            flash(T(base+Vector3.new(0,.27,0)),Vector3.new(17,.7,17),Vector3.new(44,.15,44),spray,.9)
            if strike then
                local radius=31-20*wind
                flash(T(target+Vector3.new(0,.48,0)),Vector3.new(radius,.4,radius),Vector3.new(radius+3,.2,radius+3),flame,.42)
            end
        end
    end
end

function Motion.start(p)
    Motion.animateAvatar(p)
    local sea={}
    for i,g in ipairs(V.guardians) do sea[i]=guardian(p,i,g) end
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
        if m:IsA("Model") and m.Name:match("^Raft_") then boats[m]=raft(m,p) end
    end
    workspace.ChildAdded:Connect(addBoat)
    for _,m in ipairs(workspace:GetChildren()) do addBoat(m) end
    Run.RenderStepped:Connect(function(dt)
        local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local t=workspace:GetServerTimeNow()
        local pos=root.Position
        for _,update in ipairs(sea) do update(t,pos,dt,root.CFrame.LookVector) end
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
