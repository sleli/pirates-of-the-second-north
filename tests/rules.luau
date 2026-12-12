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
