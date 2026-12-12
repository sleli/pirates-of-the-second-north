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
local gui={}
local function character()
    local h={Health=100,Died=signal(),FloorMaterial=E.Material.Sand,GetState=function(self) return self.state end}
    local root={Position=r.Vector3.new(0,7,0)}
    local char={Humanoid=h,HumanoidRootPart=root,FindFirstChildOfClass=child,FindFirstChild=child,WaitForChild=child}
    return char
end
local p={CharacterAdded=signal(),
    SetAttribute=function(_,k,v) gui[k]=v end,GetAttribute=function(_,k) return gui[k] end}
local game={GetService=function(_,key) return services[key] end}
lua.load(fs.readFile("src/Harbor.server.luau"),{environment={
    game=game,workspace=world,require=function(mod) return mod end,task={spawn=function(f,...) f(...) end},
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
