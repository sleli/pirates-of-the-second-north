-- Simulate the Animator injecting a freefall pose before PreSimulation.
local r=require("@lune/roblox")
local fs=require("@lune/fs")
local lua=require("@lune/luau")
local V=require("../src/Voyage")
local function signal()
    return {Connect=function(self,f) self.fire=f end}
end
local run={PreAnimation=signal(),PreSimulation=signal()}
local services={RunService=run,ReplicatedStorage={WaitForChild=function() return V end}}
local game={GetService=function(_,key) return services[key] end}
local time=1
local world={
    FindFirstChild=function(_,key)
        assert(key=="Raft_15_2")
        return {GetAttribute=function() return 1 end}
    end,
    GetServerTimeNow=function() return time end,
}
local motion=lua.load(fs.readFile("src/Motion.luau"),{environment={
    game=game,workspace=world,require=function(m) return m end,CFrame=r.CFrame,Color3=r.Color3
}})()
local char={DescendantAdded=signal()}
local joints={}
local falling=r.CFrame.Angles(.7,.44,-.1)
for _,name in ipairs({"Left Hip","LeftKnee","RightShoulder","Right Shoulder","Waist","RootJoint"}) do
    joints[name]={Name=name,Parent=char,IsA=function() return true end,
        Transform=falling,C0=r.CFrame.identity}
end
function char:GetDescendants() return {joints["Left Hip"],joints.LeftKnee,joints.RightShoulder,joints["Right Shoulder"],joints.Waist,joints.RootJoint} end
local p={UserId=15,Character=char,CharacterAdded=signal(),GetAttribute=function(self,k) return self[k] end}
motion.animateAvatar(p)
run.PreSimulation.fire()
assert(joints.LeftKnee.Transform==falling)
p.ActiveShip=2
p.Afloat=true
run.PreSimulation.fire()
assert(joints.LeftKnee.Transform==r.CFrame.identity and joints["Left Hip"].Transform==r.CFrame.identity)
local arm=joints.RightShoulder.Transform
assert(arm~=falling and joints["Right Shoulder"].Transform==arm)
run.PreAnimation.fire()
time+=.5
run.PreSimulation.fire()
assert(arm~=joints.RightShoulder.Transform and joints.LeftKnee.Transform==r.CFrame.identity)
p.Afloat=false
p.ActiveShip=nil
run.PreAnimation.fire()
run.PreSimulation.fire()
for _,joint in pairs(joints) do assert(joint.Transform==falling) end
print("PASS: R6 and R15 joints override simulated falling, row and return to normal movement")
