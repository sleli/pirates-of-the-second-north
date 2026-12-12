local t=game:GetService("StudioTestService")
local players=game:GetService("Players")
local rs=game:GetService("ReplicatedStorage")
local test=Instance.new("RemoteEvent")
test.Name="Trial"
test.Parent=rs
local scenario=t:GetTestArgs()
test:SetAttribute("Water",scenario=="Water")
local count=tonumber(scenario) or 1
local results={}
local finished=false
rs.VoyageEvent.OnServerEvent:Connect(function(p,op,id)
    local n=op=="Use" and workspace.Interactions:FindFirstChild(id)
    if n then print("[DISTANCE]",id,(n.Position-p.Character.HumanoidRootPart.Position).Magnitude) end
end)
local function finish(message)
    if finished then return end
    finished=true
    print("[TEST]",message)
    t:EndTest(message)
end
task.delay(265,function() finish("TIMEOUT players="..#players:GetPlayers()) end)
test.OnServerEvent:Connect(function(p,cmd,id)
    if cmd=="Swim" then
        local root=p.Character.HumanoidRootPart
        root:SetNetworkOwner(nil)
        root.AssemblyLinearVelocity=Vector3.zero
        root.CFrame=CFrame.new(12,-.4,-104)
    elseif cmd=="Go" then
        local n=workspace.Interactions:FindFirstChild(id)
        local root=p.Character.HumanoidRootPart
        root:SetNetworkOwner(nil)
        root.AssemblyLinearVelocity=Vector3.zero
        root.CFrame=CFrame.new(n.Position+Vector3.new(0,2,0))
    elseif cmd=="Done" then
        table.insert(results,id)
        if #results>=count then finish(table.concat(results," / ")) end
    elseif cmd=="Fail" then finish("FAIL "..id) end
end)
