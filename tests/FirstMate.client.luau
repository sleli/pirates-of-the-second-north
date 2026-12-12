local p=game.Players.LocalPlayer
local rs=game:GetService("ReplicatedStorage")
local test=rs:WaitForChild("Trial")
local event=rs:WaitForChild("VoyageEvent")
local function run()
    local function expect(fn,msg,t)
        local started=os.clock()
        repeat
            if fn() then return end
            task.wait(.08)
        until os.clock()-started>(t or 4)
        error("timeout "..msg)
    end
    local function attr(k,val,timeout)
        expect(function() return p:GetAttribute(k)==val end,k.." expected "..tostring(val).." got "..tostring(p:GetAttribute(k)),timeout)
    end
    local function cross(port)
        event:FireServer("Pilot",port)
        expect(function()
            if p:GetAttribute("Enemy") then event:FireServer("Pulse") end
            return p:GetAttribute("Harbor")==port
        end,"crossing to "..port,105)
        attr("Afloat",false)
        attr("Hull",3)
        attr("Life1",0); attr("Life2",0)
        task.wait(.25)
    end
    local function use(key)
        test:FireServer("Go",key)
        local n=workspace.Interactions[key]
        expect(function() return (p.Character.HumanoidRootPart.Position-n.Position).Magnitude<10 end,"move "..key)
        task.wait(.15)
        event:FireServer("Use",key)
        task.wait(.23)
    end
    attr("Ready",true,12)
    if not p.Character then p.CharacterAdded:Wait() end
    local ui=p.PlayerGui:WaitForChild("SecondNorth",8)
    assert(ui and ui:FindFirstChild("OpenMap",true),"HUD missing")
    if test:GetAttribute("Water") then
        use("Wood1")
        attr("Wood",4)
        local old=p.Character
        local h=old:WaitForChild("Humanoid")
        test:FireServer("Swim")
        expect(function() return (p:GetAttribute("Air") or 120)<100 end,"air decreases")
        assert(ui.Breath.Visible,"missing breath HUD")
        use("Fiber1")
        attr("Air",120)
        assert(not ui.Breath.Visible,"breath HUD still shown")
        local start=os.clock()
        test:FireServer("Swim")
        expect(function() return h.Health==0 end,"drowning",15)
        local elapsed=os.clock()-start
        assert(elapsed>11 and elapsed<14,"unexpected time in water: "..elapsed)
        expect(function() return p.Character and p.Character~=old and p.Character:FindFirstChild("HumanoidRootPart") end,"respawn",12)
        attr("Air",120);attr("Harbor","Cala");attr("Wood",4)
        assert(p.Character.HumanoidRootPart.Position.Z>0,"spawn outside home")
        test:FireServer("Done",string.format("PASS swimming, recovery, death after %.2fs and respawn",elapsed))
        return
    end
    event:FireServer("Use","Chest")
    task.wait(.15)
    attr("Chest",0)
    local res=workspace["Cala Guscio"].Resources
    local crab=workspace["Cala Guscio"].GranchioRosso
    local from=crab:GetPivot()
    use("Wood1")
    event:FireServer("Use","Wood1")
    use("Fiber1")
    expect(function() return not res:FindFirstChild("Wood1") and not res:FindFirstChild("Fiber1") end,"picked models hidden")
    attr("Wood",4)
    assert(crab:GetPivot()~=from,"crab stopped")
    for i=2,3 do use("Wood"..i);use("Fiber"..i) end
    attr("Wood",12);attr("Fiber",6)
    use("DockCala");attr("Raft",1)
    use("Shelter");attr("Shelter",1)
    use("Compass");attr("Compass",1)
    use("DockCala");attr("Afloat",true)
    local start=p.Character.HumanoidRootPart.Position
    for _=1,5 do event:FireServer("Drive",1,-.4);task.wait(.12) end
    expect(function() return (start-p.Character.HumanoidRootPart.Position).Magnitude>4 end,"manual steering")
    local raft=workspace:WaitForChild("Raft_"..p.UserId.."_1",3)
    local function oarPos() return raft.Keel.CFrame:ToObjectSpace(raft.Port:GetPivot()) end
    local frame=oarPos()
    task.wait(.18)
    assert((oarPos().RightVector-frame.RightVector).Magnitude>.01,"oar stopped")
    event:FireServer("Rescue")
    attr("Afloat",false)
    use("DockCala");attr("Afloat",true)
    cross("Porto")
    assert(raft.Parent==workspace and raft:GetAttribute("Moored")=="Porto","missing moored boat")
    attr("Air",120)
    assert(res:FindFirstChild("Wood1") and res:FindFirstChild("Fiber1"),"regrowth")
    local head=workspace.Portorame.Ada.Testa
    local pose=head:GetPivot()
    use("Chest");attr("Chest",1)
    assert(pose~=head:GetPivot(),"Ada still")
    use("Ada");attr("Fragment",1)
    use("Ada");attr("Fragment",1)
    use("DockPorto");attr("Afloat",true)
    cross("Cala")
    assert(raft.Parent==workspace and raft:GetAttribute("Moored")=="Cala","missing returned boat")
    use("Wood4");attr("Wood",4)
    use("Shelter");attr("Stored",1);attr("HomeWood",4)
    local code=p:GetAttribute("Checkpoint")
    event:FireServer("Restore","SN1-0-0-0-0-0-0-0-0-0-0")
    attr("Stored",0)
    event:FireServer("Restore",code)
    attr("Stored",1);attr("Compass",1);attr("Fragment",1)
    attr("HomeWood",4)
    print("[TEST] PASS",code)
    test:FireServer("Done","PASS "..code)
end
local ok,msg=pcall(run)
if not ok then warn("[TEST]",msg);test:FireServer("Fail",msg) end
