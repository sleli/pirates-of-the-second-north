local V=require("../src/Voyage")
local s=V.new()
assert(not V.act(s,"Raft"))
assert(not V.act(s,"Store"))
assert(not V.act(s,"Ada"))
for _=1,3 do assert(V.act(s,"Wood")); assert(V.act(s,"Fiber")) end
assert(V.act(s,"Raft"));assert(not V.act(s,"Raft"))
assert(V.act(s,"Shelter"));assert(s.Wood==0 and s.Fiber==0)
assert(V.act(s,"Chest"));assert(V.act(s,"Ada"));assert(not V.act(s,"Ada"))
assert(V.act(s,"Compass"))
assert(V.act(s,"Wood"));assert(V.act(s,"Store"))
assert(s.Stored==1 and s.HomeWood==4)
assert(V.act(s,"Take") and s.Wood==4 and s.HomeWood==0)
assert(V.encode(V.decode(V.encode(s)))==V.encode(s))
assert(not V.decode("SN1-0-0-0-0-0-0-0-1-0-0"))
assert(not V.decode("SN1-999-0-0-0-0-0-0-0-0-0"))
local failed=0
local count=0
for _,origin in ipairs({"Cala","Porto"}) do
    local target=origin=="Cala" and "Porto" or "Cala"
    local dock=V.docks[origin]
    for i=0,35 do
        for _,dest in ipairs({origin,target}) do
            local a=math.rad(i*10)
            local b={x=dock.cx+90*math.sin(a),z=dock.cz+90*math.cos(a),yaw=a,origin=origin,auto=dest,left=true}
            local result
            count+=1
            for _=1,5400 do
                result=V.step(b,1/60)
                if result then break end
            end
            if result~=dest then print(origin,i,dest,result,math.floor(b.x),math.floor(b.z));failed+=1 end
        end
    end
end
print("routes",count,"failed",failed)
assert(failed==0)
local distance=V.distance(V.docks.Cala.x,V.docks.Cala.z,"Porto")
assert(distance>620)
assert(V.air(12,true,12)==0 and V.air(1,false,10)==12 and V.air(7,false,1)==10)
print("dock distance",distance)

assert(distance>1200)
local fleet=V.new({Wood=24,Fiber=12})
for id=1,3 do
    local ok,_,ship=V.act(fleet,"Raft")
    assert(ok and ship==id and fleet.Wood==24-id*8 and fleet.Fiber==12-id*4)
end
assert(not V.act(fleet,"Raft") and fleet.Fleet=="333")
V.updateShip(fleet,1,"Porto",2)
V.updateShip(fleet,2,"Cala",0)
local saved=V.decode(V.encode(fleet))
assert(saved.Fleet=="503" and V.moored(saved.Fleet,"Cala")[1]==3)
assert(V.decode("SN1-4-3-1-1-1-0-0-0-0-0").Fleet=="3")
assert(V.decode(V.encode(V.new())).Fleet=="")
assert(not V.decode("SN2-4-3-1-1-1-0-0-0-0-0-7"))
local g=V.guardians[1]
local b={x=g.x,z=g.z,hull=3,life={3,3}}
assert(not V.encounter(b,1) and b.strike==5)
assert(V.pulse(b,1) and not V.pulse(b,1.9))
b.x=g.x+V.danger+2
assert(not V.encounter(b,5) and not b.strike and b.hull==3)
b.x=g.x+V.reach+1
V.encounter(b,6)
assert(not V.pulse(b,6))
-- Steer off the direct route, keep a parallel course, then rejoin the harbor.
local d=V.docks.Cala
local a=V.bearing(d.x,d.z,"Porto")
b={origin="Cala",x=d.x,z=d.z-9,yaw=a,steer=0,throttle=1,hull=3,life={3,3}}
local landed
for tick=1,6000 do
    local t=tick/60
    if t<15 then b.steer=b.yaw<a+.65 and 1 or 0
    elseif t<52 then b.steer=b.yaw>a and -1 or 0
    else b.auto="Porto" end
    landed=V.step(b,1/60)
    V.encounter(b,t)
    if landed then break end
end
assert(landed=="Porto" and b.hull==3 and b.life[1]==3 and b.life[2]==3)
print("PASS: construction, fleet IDs, save migration, pulse cooldown, dodge and detour")
