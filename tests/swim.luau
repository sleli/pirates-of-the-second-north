-- Headless server harness. Drive the real heartbeat callback with a simulated
-- Humanoid: water at the surface and at depth, jump, recovery, death and respawn.
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local r=require("@lune/roblox")
local V=require("../src/Voyage")
local function signal()
    return {Connect=function(self,callback) self.fire=callback end}
end
local E=r.Enum
local function child(self,name) return self[name] end
local players={PlayerAdded=signal(),PlayerRemoving=signal(),GetPlayers=function() return {} end}
local run={IsStudio=function() return true end,Heartbeat=signal()}
local remote={OnServerEvent=signal(),FireClient=function() end}
local services={Players=players,RunService=run,ReplicatedStorage={WaitForChild=child,Voyage=V,VoyageEvent=remote}}
local world={WaitForChild=child,Interactions={FindFirstChild=child},Terrain={FillBlock=function() end},SeaPreview={Destroy=function() end}}
local time=0
local function now() return time end
world.GetServerTimeNow=now
local ships={}
services.ReplicatedStorage.Raft={Clone=function()
    local model={
        GetAttribute=child,SetAttribute=function(self,k,v) self[k]=v end,
        PivotTo=function(self,cf) self.cf=cf end,GetPivot=function(self) return self.cf end,
        Destroy=function(self) self.Parent=nil;self.destroyed=true end,
    }
    table.insert(ships,model)
    return model
end}
for key,dock in pairs(V.docks) do
    world.Interactions["Dock"..key]={Position=r.Vector3.new(dock.x,6,dock.z)}
end
local gui={}
local function character()
    local h={AutoRotate=true,ChangeState=function(self,state) self.state=state end,Health=100,Died=signal(),FloorMaterial=E.Material.Sand,GetState=function(self) return self.state end}
    local root={Position=r.Vector3.new(0,7,0)}
    local char={Humanoid=h,HumanoidRootPart=root,FindFirstChildOfClass=child,FindFirstChild=child,WaitForChild=child}
    return char
end
local p={UserId=12,CharacterAdded=signal(),
    SetAttribute=function(_,k,v) gui[k]=v end,GetAttribute=function(_,k) return gui[k] end}
local game={GetService=function(_,key) return services[key] end}
lua.load(fs.readFile("src/Harbor.server.luau"),{environment={
    os={clock=now},game=game,workspace=world,require=function(mod) return mod end,task={spawn=function(f,...) f(...) end,wait=function(dt) time+=dt end},
    Enum=E,Color3=r.Color3,CFrame=r.CFrame,Vector3=r.Vector3
}})()
players.PlayerAdded.fire(p)
p.Character=character()
p.CharacterAdded.fire(p.Character)
local root=p.Character.HumanoidRootPart
local h=p.Character.Humanoid
local function simulate(y,state,material,frames)
    root.Position=r.Vector3.new(0,y,-124)
    h.state=E.HumanoidStateType[state]
    h.FloorMaterial=E.Material[material]
    for _=1,frames do run.Heartbeat.fire(1/60) end
end
local function swim(n) simulate(1,"Swimming","Water",n) end
simulate(7,"Running","Sand",900)
assert(gui.Air==120)
swim(300)
assert(gui.Air>=70 and gui.Air<=71)
simulate(6,"Freefall","Air",60)
assert(gui.Air<=61)
simulate(7,"Running","Sand",140)
assert(gui.Air==120 and h.Health==100)
simulate(-6,"Running","Water",60)
swim(658)
assert(h.Health==100)
swim(4)
assert(h.Health==0 and gui.Air==0)
h.Died.fire()
p.Character=character()
p.CharacterAdded.fire(p.Character)
assert(gui.Air==120 and gui.Harbor=="Cala")
print("PASS: shore, swim, jump, recovery, exhaustion and respawn")

-- Run the real server callbacks with a controlled clock, simulated parts and humanoid.
root=p.Character.HumanoidRootPart
h=p.Character.Humanoid
local function request(...)
    time+=.6
    remote.OnServerEvent.fire(p,...)
end
local function tick()
    time+=.05
    run.Heartbeat.fire(.05)
end
local function go(port)
    root.Position=world.Interactions["Dock"..port].Position
end
request("Restore","SN1-16-8-1-1-0-0-0-0-0-0")
request("Build")
assert(#ships==0,"build away from pier")
go("Cala")
request("Use","DockCala")
assert(#ships==1 and gui.Wood==8 and gui.Fiber==4)
request("Build")
request("Build")
assert(#ships==2 and gui.Wood==0 and gui.Fiber==0 and gui.Fleet=="33")
local first,second=ships[1],ships[2]
assert(first.Parent==world and second.Parent==world and first.Berth~=second.Berth)
request("Use","DockCala",9)
assert(not gui.Afloat)
request("Use","DockCala",2)
assert(gui.ActiveShip==2 and root.Anchored and not h.AutoRotate and h.state==E.HumanoidStateType.Physics)
request("Rescue")
assert(not gui.Afloat and second.Moored=="Cala" and not root.Anchored and h.AutoRotate)
request("Use","DockCala",2)
request("Pilot","Porto")
for _=1,2000 do
    tick()
    if gui.Enemy and time>=(gui.ReadyAt or 0) then remote.OnServerEvent.fire(p,"Pulse") end
    if not gui.Afloat then break end
end
assert(gui.Harbor=="Porto" and second.Moored=="Porto" and first.Moored=="Cala")
assert(gui.Fleet=="36" and gui.Life1==0 and gui.Life2==0 and h.AutoRotate)
local checkpoint=gui.Checkpoint
go("Porto")
request("Use","DockPorto",1)
assert(not gui.Afloat,"cannot summon a distant hull")
request("Use","DockPorto",2)
request("Pilot","Cala")
for _=1,2000 do
    tick()
    if not gui.Afloat then break end
end
assert(second.destroyed and not first.destroyed and gui.Fleet=="3" and gui.Hull==0)
assert(not root.Anchored and h.AutoRotate)
request("Restore",checkpoint)
assert(first.destroyed and gui.Fleet=="36" and ships[3].Moored=="Cala" and ships[4].Moored=="Porto")
go("Cala")
request("Use","DockCala",1)
request("Pilot","Porto")
for _=1,2000 do
    tick()
    if gui.Hull==2 then break end
end
request("Rescue")
assert(gui.Fleet=="26" and ships[3].Moored=="Cala" and ships[3].Hull==2)
request("Use","DockCala",1)
h.Health=0
h.Died.fire()
assert(ships[3].Parent==world and ships[3].Moored=="Cala" and gui.Fleet=="26")
players.PlayerRemoving.fire(p)
assert(ships[3].destroyed and ships[4].destroyed)
print("PASS: build costs, berths, boarding, physics state, rescue, both krakens, sinking, restore, death and leave")
