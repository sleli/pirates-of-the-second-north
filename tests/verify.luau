local fs=require("@lune/fs")
local r=require("@lune/roblox")
local data=r.deserializePlace(fs.readFile("Pirates of the Second North - 0.3.rbxl"))
local scripts={Harbor="Harbor.server",Voyage="Voyage",Motion="Motion",Logbook="Logbook.client"}
local count=0
for _,o in data:GetDescendants() do
    if o:IsA("LuaSourceContainer") then
        count+=1
        assert(fs.readFile("src/"..scripts[o.Name]..".luau")==o.Source)
        print(o.Name,o.ClassName)
    end
end
assert(count==4)
local w=data:GetService("Workspace")
for _,id in ipairs({"Wood1","Wood2","Wood3","Fiber1","Fiber2","Fiber3","Compass","Chest","Ada","DockCala","DockPorto","Shelter"}) do assert(w.Interactions:FindFirstChild(id)) end
print("OK",data:GetService("Lighting").Technology)
local v=require("../src/Voyage")
local home=w["Cala Guscio"]
assert(#home.Resources:GetChildren()==12)
local n=0
for _,o in w:GetDescendants() do
    if o:IsA("BasePart") and table.find({"TroncoPalma","Scoglio","Cresta","Fasciame","Chiglia","Barile","Torre","Corpo","Banco","Legna"},o.Name) then
        n+=1
        assert(o.CanCollide and o.CanQuery,o.Name)
    end
end
assert(n>120)
for _,name in ipairs({"Ada","Velaio"}) do
    local actor=w.Portorame[name]
    local low,high=1e6,-1e6
    for _,obj in actor:GetDescendants() do
        if obj:IsA("BasePart") then
            low=math.min(low,obj.CFrame.Position.Y-obj.Size.Y/2)
            high=math.max(high,obj.CFrame.Position.Y+obj.Size.Y/2)
        end
    end
    print(name,high-low,"studs")
    assert(high-low<6 and high-low>4.8)
end
local dock=w.Interactions.DockPorto.CFrame.Position
assert(v.distance(dock.X,dock.Z,"Porto")<10)
print("solid parts",n)
assert((w.Interactions.DockCala.CFrame.Position-dock).Magnitude>1200)
local rs=data:GetService("ReplicatedStorage")
assert(rs.Raft.PrimaryPart==rs.Raft.Keel and rs.Kraken.PrimaryPart==rs.Kraken.Tide)
local arms=0
for _,o in rs.Kraken:GetChildren() do
    if o:IsA("Model") then
        assert(o.PrimaryPart and o:GetAttribute("Side") and o:GetAttribute("Index"))
        arms+=1
    end
end
assert(arms==6)
assert(w.SeaPreview.CFrame.Position.Z==-640)
print("PASS: docks, sea, raft and kraken")
