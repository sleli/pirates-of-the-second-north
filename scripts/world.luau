local r=require("@lune/roblox")
local voyage=require("../src/Voyage")
local V,CF,E=r.Vector3.new,r.CFrame,r.Enum
local T,A=CF.new,CF.Angles
local pi=math.pi
local R=math.random
local wood="995835"
local dark="543530"
local plank="cb8951"
local rope="efc891"
local red="c64530"
local gold="ffbc48"
local teal="218e82"
local reef="34beb4"
local stone="526676"
local cream="fff1c5"
local leaf="27855b"
local lime="76b942"
local function rgb(hex) return r.Color3.fromHex(hex) end
return function(make,w,rs)
math.randomseed(1979)
local group
-- The artist coordinates for Portorame share one translation with its interaction nodes.
local portOffset=T(voyage.docks.Porto.cx-146,0,voyage.docks.Porto.cz+328)
local offset=T()
local solids={Chiglia=true,Fasciame=true,Relitto=true,Picchetto=true,Forziere=true,
    Coperchio=true,Scoglio=true,Cresta=true,Letto=true,Lanterna=true,
    Marcapiano=true,Cornice=true,Trave=true,Terra=true,Legna=true,
    ["Rame ossidato"]=true}
local function part(n,size,cf,c,m,solid,shape)
    if solid==nil and solids[n] then solid=true end
    local p=make(group,"Part",n,{Size=size,CFrame=offset*cf,Color=rgb(c),Material=E.Material[m or "SmoothPlastic"],
        Anchored=true,CanCollide=solid==true,CanTouch=false,CanQuery=solid==true,
        TopSurface=E.SurfaceType.Smooth,BottomSurface=E.SurfaceType.Smooth})
    if shape then p.Shape=E.PartType[shape] end
    return p
end
local function disc(n,cf,radius,h,c,m,solid)
    return part(n,V(h,radius*2,radius*2),cf*A(0,0,pi/2),c,m,solid,"Cylinder")
end
local function beam(a,b,d,c,m)
    local delta=b-a
    local mid=(a+b)*.5
    local unit=delta.Unit
    local v=math.abs(unit.Y)>.95 and V(1,0,0) or V(0,1,0)
    return part(m=="Fabric" and "Cima" or "TroncoPalma",V(delta.Magnitude,d,d),CF.fromMatrix(mid,unit,unit:Cross(v).Unit),c,m or "Wood",true,"Cylinder")
end
local function node(name,x,y,z)
    local p=part(name,V(1,1,1),T(x,y,z),gold)
    p.Transparency=1
    p.Parent=w.Interactions
end
local function glow(cf,size,color,range)
    local p=part("Luce",size,cf,color,"Neon")
    make(p,"PointLight","Lume",{Brightness=1.6,Range=range,Color=rgb(color)})
    return p
end
local function lamp(x,y,z)
    local cf=T(x,y,z)
    part("Lanterna",V(1.3,.35,1.3),cf,dark,"Wood",group.Name~="Raft")
    glow(cf*T(0,.82,0),V(.92,1.35,.92),"ffce74",11)
    part("Tetto",V(1.45,.38,1.45),cf*T(0,1.6,0),dark,"Metal")
    for _,q in ipairs({-.48,.48}) do part("Ottone",V(.14,1.5,.14),cf*T(q,.8,.47),gold,"Metal") end
end
local function pennant(x,y,z,h)
    local cf=T(x,y,z)
    disc("Asta",cf*T(0,h/2,0),.15,h,dark,"Wood")
    for i=1,5 do
        local flag=part("Gagliardetto",V(.92,2.4-i*.32,.16),cf*T(i*.82-.34,h-1+.15*math.sin(i),.3*math.sin(i)),red,"Fabric")
        flag:SetAttribute("Segment",i)
    end
    disc("Pomolo",cf*T(0,h,0),.25,.4,gold,"Metal")
end
local function palm(x,y,z,h,rot)
    local base=T(x,y,z)*A(0,rot,0)
    local last=V(x,y-1,z)
    for i=1,6 do
        local pos=(base*T(h*.24*(i/6)^2,h*i/6,0)).Position
        beam(last,pos,2.25-i*.17,i%2==1 and wood or "83502b")
        last=pos
    end
    for i=1,10 do
        local cf=T(last)*A(0,i*pi/5,0)
        local k=i%2==0 and 1 or .73
        local c=({lime,leaf,"3b9c50","14694b"})[i%4+1]
        local bend=k==1 and .18 or .57
        local b=cf*A(0,0,bend)
        part("Fronda",V(6*k,.65,2.6),b*T(3*k,0,0),c,"Grass")
        local d=b*T(6*k,0,0)*A(0,0,-.52)
        part("Fronda",V(5*k,.6,3.8),d*T(2.4*k,0,0),c,"Grass")
        part("Punta",V(4*k,.52,1.75),d*T(5.9*k,-.6,0)*A(0,0,-.47),c,"Grass")
    end
    for i=1,3 do part("Cocco",V(1.6,1.8,1.6),T(last)*A(0,i*2.1,0)*T(1,-.8,0),"7c541f","Wood",false,"Ball") end
end
local function fern(x,y,z,k)
    for j=1,7 do
        local b=T(x,y,z)*A(0,j*2.4,0)*A(0,0,.4+(j%3)*.33)
        part("Foglia",V(3*k,.35*k,1.15*k),b*T(1.5*k,0,0),j%2==0 and lime or leaf,"Grass")
    end
end
local function barrel(x,y,z)
    disc("Barile",T(x,y+1.6,z),1.4,3.2,wood,"WoodPlanks",true)
    for _,h in ipairs({.42,2.8}) do disc("Cerchio",T(x,y+h,z),1.45,.23,"384555","Metal") end
    disc("Coperchio",T(x,y+3.22,z),1.2,.1,plank,"Wood")
end
local function chest(cf)
    part("Forziere",V(4,2.35,2.5),cf*T(0,1.2,0),wood,"WoodPlanks")
    part("Coperchio",V(4.1,2.45,2.45),cf*T(0,2.1,0),plank,"Wood",false,"Cylinder")
    for _,d in ipairs({-1.42,1.42}) do
        part("Fascia",V(.38,2.5,2.65),cf*T(d,1.25,0),gold,"Metal")
        part("Fascia",V(.38,2.62,2.62),cf*T(d,2.1,0),gold,"Metal",false,"Cylinder")
    end
    glow(cf*T(0,1.7,1.38),V(.76,.85,.16),gold,7)
end
local function shore(x,z)
    -- Submerged sand shelves fade into deeper water outside the surf.
    disc("Bassofondo",T(x,-5.4,z),92,2,"518e95","Sand",false)
    disc("Banco di sabbia",T(x,-3.3,z),78,1.8,"92bdac","Sand",false)
    for i,t in ipairs({{69,-3,6,"ddb77b"},{65,.38,1.35,"ebc88e"},{61,1.48,1,"f2d89e"},{56,2.43,.95,"f6dda4"},{50,3.33,.94,"f5d69c"}}) do
        disc("Spiaggia"..i,T(x,t[2],z),t[1],t[3],t[4],"Sand",true)
    end
    for i=1,47 do
        local a=R()*2*pi
        local k=R(30,54)
        local pos=T(x,0,z)*A(0,a,0)*T(k,k>50 and 2.93 or 3.8,0)
        part("Ciottolo",V(R(5,16)/10,.3,R(4,9)/10),pos,i%2==0 and "c2986d" or "ffe5ae","Sand")
    end
end
local function pier(x,z,sign)
    for i=0,20 do
        local zz=z+sign*i*2
        part("Asse",V(12,.6,1.97),T(x,3.55,zz),i%3==0 and "ba794b" or plank,"Wood",true)
        if i%5==0 then
            for _,s in ipairs({-1,1}) do
                local xx=x+s*5.7
                disc("Palo",T(xx,.1,zz),.54,11,dark,"Wood",true)
                disc("Cima",T(xx,4.87,zz),.59,.48,rope,"Fabric")
                if i==20 or i==0 then lamp(xx,5.6,zz) end
            end
        end
    end
end
make(w,"Folder","Interactions")
group=w
local preview=part("SeaPreview",V(2400,12,2400),T(160,-6,-640),"0a3552","Glass")
preview.Reflectance=.24
local cam=make(w,"Camera","Camera",{CFrame=CF.lookAt(V(2,12,32),V(3,6,-34)),Focus=T(0,5,0),FieldOfView=70})
w.CurrentCamera=cam
group=make(w,"Folder","Cala Guscio")
shore(0,10)
pier(0,-35,-1)
node("DockCala",0,5,-70)
pennant(-6,4,-47,10)
make(group,"SpawnLocation","Risveglio",{Anchored=true,Transparency=1,CanCollide=false,Size=V(3,.5,3),CFrame=T(0,4.1,14),Duration=0,Neutral=true})
for i=0,14 do
    local angle=i*pi/14
    local x,z=math.cos(angle)*43,math.sin(angle)*41+12
    disc("Sottobosco",T(x,3.4,z),10,1.1,i%2==0 and "6da842" or "95bd49","Grass",false)
    if i%2==0 then palm(x,3.6,z,R(15,27),R()*6) end
    fern(x-4,3.9,z-2,1.55)
end
for _,p in ipairs({{-31,-14,19,.3},{-46,-9,24,1},{35,-14,23,3.3},{45,2,19,4},{-16,34,25,4}}) do palm(p[1],3.5,p[2],p[3],p[4]) end
-- Broken rowboat, keel and a strip of red cloth.
local wreck=T(-15,4,0)*A(.16,-.6,-.2)
for i=-3,3 do
    part("Chiglia",V(1,1,11+R()*3),wreck*T(i,0,0),plank,"Wood")
end
for _,s in ipairs({-1,1}) do
    for i=1,3 do
        part("Fasciame",V(.6,1.12,12-i*.6),wreck*T(s*(3+i*.3),i,0)*A(0,0,-s*.28),i==3 and dark or wood,"Wood")
    end
end
for i=1,4 do part("Relitto",V(5.5,.42,1.3),T(-11+i,4,5+i)*A(0,i*.7,0),wood,"Wood") end
pennant(-14,4,-4,8)
barrel(-22,3.8,6)
-- Tunnel facing the central beach.
for i=-1,1 do
    for j=-1,1,2 do
        part("Parete",V(7,15,8),T(29+i*6,7,5+j*9)*A(.13*i,.1*i,.11*j),i==0 and stone or "627982","Slate",true)
    end
end
part("Fondo",V(6,16,19),T(39,7,5),stone,"Slate",true)
part("Volta",V(23,7,24),T(30,15,5)*A(.07,0,.13),stone,"Slate",true)
part("Muschio",V(20,1.2,22),T(31,18.55,5)*A(.07,0,.13),leaf,"Grass")
for i=1,4 do fern(25+i*2,18.75,3+i,1.4) end
for _,z in ipairs({-7,14}) do fern(18,3.82,z,1.7) end
disc("Piedistallo",T(31,4.85,5),2,2.1,stone,"Slate",true)
local relic=make(group,"Model","Bussola")
local prev=group
group=relic
local compass=T(31,6.6,5)*A(0,0,pi/4)
disc("Ottone",compass,1.25,.42,gold,"Metal")
disc("Quadrante",compass*T(0,.24,0),1.07,.1,"153649")
glow(compass*T(0,.33,0),V(.14,.08,1.85),cream,12)
glow(compass*T(0,.39,0)*A(0,1,0),V(.19,.08,1.87),gold,14)
group=prev
node("Compass",29.7,6.8,5)
local resources=make(prev,"Folder","Resources")
for i,p in ipairs({{-6,1},{11,-12},{-18,-20},{18,22},{-32,12},{14,-25}}) do
    local x,z=unpack(p)
    group=make(resources,"Model","Wood"..i)
    local base=T(x,4.22,z)*A(0,i*.7,0)
    for j=-1,1 do
        local cf=base*T(0,j==0 and .7 or 0,j*.57)
        part("Legna",V(4.5,.91,.91),cf,wood,"Wood",true,"Cylinder")
        for _,k in ipairs({-1,1}) do part("Taglio",V(.07,.77,.77),cf*T(k*2.27,0,0),rope,"Wood",false,"Cylinder") end
    end
    node("Wood"..i,x,5.35,z)
end
for i,p in ipairs({{7,1},{-9,-14},{28,18},{-25,10},{12,25},{-15,-28}}) do
    local x,z=unpack(p)
    group=make(resources,"Model","Fiber"..i)
    fern(x,3.8,z,1.3)
    for j=1,3 do part("Fiore",V(.62,.85,.62),T(x+math.sin(j*2),6.2,z+math.cos(j*2)),red,"SmoothPlastic",false,"Ball") end
    node("Fiber"..i,x,6.35,z)
end
group=prev
node("Shelter",-26,5,24)
for _,dx in ipairs({-6,6}) do
    for _,dz in ipairs({-5,5}) do disc("Picchetto",T(-26+dx,4.45,27+dz),.26,1.6,dark,"Wood") end
end
part("Pavimento",V(13,.55,11),T(-26,4,27),plank,"WoodPlanks",true)
-- Client-visible shelter belongs to each player.
group=make(rs,"Model","Shelter")
for _,dir in ipairs({1,-1}) do
    part("Tenda",V(10,.5,13),T(-26+dir*3.4,7.8,27)*A(0,0,-dir*.8),dir==1 and cream or "e6b866","Fabric",true)
    part("Bordo",V(.4,.6,13),T(-26+dir*6.8,4.45,27),red,"Fabric")
end
part("Trave",V(.6,.65,15),T(-26,11.35,27),wood,"Wood")
part("Letto",V(4,.65,7),T(-24,4.62,28),red,"Fabric")
chest(T(-28,4.3,25)*A(0,pi,0))
lamp(-32,5,21)
pennant(-26,11,22,6)
-- Spring, outcrops and the crab that leads to the cave.
group=prev
local function rock(x,y,z,k)
    local cf=T(x,y,z)*A(.16,R()*4,.18)
    part("Scoglio",V(4*k,3*k,3.6*k),cf,stone,"Slate")
    part("Cresta",V(3.5*k,1.3*k,3*k),cf*T(.35*k,1.4*k,0),"748881","Rock")
end
for j=1,12 do
    local x=21+R()*18
    rock(x,5,-12+R()*4,1+R()*1.7)
    fern(x,7,-10,1.8)
    if j%3==0 then rock(x,11,-7,R()+1) end
end
for _,z in ipairs({-4,14}) do
    rock(20,5,z,1.45)
    rock(19,9,z,1.07)
    fern(18,10,z,1.32)
end
for j=1,7 do
    rock(20+R()*18,16,-4+R()*16,R()+.7)
end
disc("Sorgente",T(15,3.86,12),4,.13,reef,"Glass")
for j=1,3 do
    part("Cascata",V(1.7,6,.45),T(18+.5*j,6.6,10+j)*A(0,1.57,-.3),j==2 and "97ece3" or reef,"Glass").Transparency=.22
end
for j=1,8 do
    part("Schiuma",V(R()+.3,.28,R()+.4),T(15+R()*3,4,10+R()*4),"cbfff7",nil,false,"Ball")
end
for j=1,6 do
    rock(11+j*1.6,3.81,15+R(),.3+R()*.22)
end
group=make(prev,"Model","GranchioRosso")
local crab=T(10,4.24,8)*A(0,-.8,0)
part("Granchio",V(1.8,.87,1.21),crab,red,nil,false,"Ball")
for _,dir in ipairs({1,-1}) do
    part("Chela",V(.72,.68,.72),crab*T(1.2*dir,.31,.52),red,nil,false,"Ball")
    for j=-1,1 do part("Zampa",V(1.1,.15,.13),crab*T(.93*dir,-.22,.39*j)*A(0,j*.32,-dir*.26),red) end
    part("Occhio",V(.26,.26,.26),crab*T(.42*dir,.39,.33),dark,nil,false,"Ball")
end
group=prev
-- Timber posts and sagging mooring lines along both docks.
for _,p in ipairs({{0,-35,-1},{146,-285,1}}) do
    if p[1]==146 then offset=portOffset end
    for _,side in ipairs({-1,1}) do
        for i=0,3 do
            if not (p[1]==146 and side==1 and i==1) then
                local x,z=p[1]+side*5.7,p[2]+p[3]*i*10
                local mid=V(x,4.25,z+p[3]*5)
                beam(V(x,5.1,z),mid,.17,rope,"Fabric")
                beam(mid,V(x,5.1,z+p[3]*10),.17,rope,"Fabric")
            end
        end
    end
end
-- Port and walkable pier.
group=make(w,"Folder","Portorame")
shore(146,-328)
pier(146,-285,1)
node("DockPorto",146,5,-250)
pennant(140,4,-260,10)
part("Piazza",V(70,1,39),T(146,3.48,-299),plank,"WoodPlanks",true)
for x=113,179,6 do disc("Palo",T(x,0,-280),.46,8.5,dark,"Wood") end
for i=1,13 do
    local a=i*pi/14
    local x,z=146+47*math.cos(a),-328-45*math.sin(a)
    part("Colle",V(26,R(22,37),26),T(x,6,z)*A(0,a,.2),i%2==0 and leaf or "629548","Grass",true,"Ball")
    rock(x,4,z,3.5)
    fern(x,11,z,2.4)
    if i%2==1 then palm(x,17,z,R(16,23),a) end
end
for _,s in ipairs({-1,1}) do
    local x,z=146+21*s,-332
    part("Torre",V(24,33,23),T(x,20,z),cream,"Sandstone",true)
    for i=0,11 do
        local width=34-i*2.7
        part("Rame ossidato",V(width,1.9,width),T(x,37+i*1.76,z),i%3==0 and "1e887c" or "33b59d","Metal")
    end
    pennant(x,58,z,8)
    for _,y in ipairs({5,18,35}) do part("Marcapiano",V(25,1.2,24),T(x,y,z),dark,"Wood") end
    for j=-1,1 do
        local xx=x+j*7.5
        for _,y in ipairs({11,26}) do
            part("Cornice",V(5,8,1),T(xx,y,z+11.5),dark,"Wood")
            part("Vetro",V(4,7,.25),T(xx,y,z+12.1),y==11 and "17626a" or "f6c26c","Glass")
            part("Croce",V(.38,7,.3),T(xx,y,z+12.3),wood,"Wood")
            part("Croce",V(4,.38,.3),T(xx,y,z+12.3),wood,"Wood")
        end
    end
    for j=-1,1,2 do part("Trave",V(1.45,33,1.45),T(x+j*11.7,20,z+11.4),wood,"Wood") end
    palm(x+21*s,3,-309,23,s)
    for j=1,4 do barrel(x+6*s+j,4,-310+j*3) end
end
for _,x in ipairs({130,164}) do
    for j=-4,4 do
        local color=j%2==0 and cream or (x==130 and red or teal)
        part("Tenda",V(2,1,12),T(x+j*2,13,-298)*A(.21,0,0),color,"Fabric")
        part("Balza",V(2,1.65,.4),T(x+j*2,11.35,-292),color,"Fabric")
    end
    for _,x1 in ipairs({x-8,x+8}) do
        disc("Pilastro",T(x1,9,-293),.38,11,wood,"Wood",true)
        lamp(x1,7.6,-291)
    end
    part("Banco",V(14,2.1,3),T(x,5.04,-294),wood,"WoodPlanks",true)
    part("Tavolo",V(15,.32,3.35),T(x,6.23,-294),plank,"Wood",true)
end
for i=1,5 do part("Tela",V(3,1.6,1.6),T(157+2.55*i,7.19,-294)*A(0,pi/2,0),i%2==0 and red or cream,"Fabric",false,"Cylinder") end
part("Carta",V(5,.12,2.6),T(130,6.46,-294),cream,"Fabric")
-- Adult block figures, about the height of a standard Roblox character.
local function villager(name,x,isAda)
    local market=group
    local actor=make(market,"Model",name)
    local base=T(x,4,-297)
    local function segment(id,y,dx)
        group=make(actor,"Model",id)
        local pivot=part("Pivot",V(.1,.1,.1),base*T(dx or 0,y,0),dark)
        pivot.Transparency=1
        group.PrimaryPart=pivot
    end
    local skin=isAda and "de996c" or "a96442"
    local hair=isAda and "e6dfc9" or "38272a"
    local jacket=isAda and red or teal
    group=actor
    local body=part("Corpo",V(2.35,4.95,1.35),base*T(0,2.48,0),dark,nil,true)
    body.Transparency=1
    for _,dir in ipairs({-1,1}) do
        part("Pantaloni",V(.82,1.78,.86),base*T(dir*.46,1.03,0),"273c50","Fabric")
        part("Stivale",V(.89,.7,1.08),base*T(dir*.46,.36,.1),dark,"Leather")
    end
    segment("Busto",1.94)
    part("Giacca",V(1.9,1.94,1),base*T(0,2.85,0),jacket,"Fabric")
    part("Camicia",V(.65,1.72,.1),base*T(0,3,.52),cream,"Fabric")
    part("Cintura",V(1.97,.34,1.08),base*T(0,2.22,0),wood,"Leather")
    part("Fibbia",V(.5,.3,.12),base*T(0,2.22,.58),gold,"Metal")
    part("Fazzoletto",V(1.84,.23,1.06),base*T(0,3.74,0),isAda and teal or red,"Fabric")
    for _,dir in ipairs({-1,1}) do
        segment(dir==1 and "Saluto" or "Braccio",3.58,1.32*dir)
        local arm=base*T(1.32*dir,3.58,0)
        part("Manica",V(.72,1.34,.83),arm*T(0,-.43,0),cream,"Fabric")
        part("Polsino",V(.76,.19,.87),arm*T(0,-1.02,0),jacket,"Fabric")
        part("Mano",V(.66,.65,.76),arm*T(0,-1.43,0),skin)
    end
    segment("Testa",3.84)
    part("Viso",V(1.7,1.39,1.34),base*T(0,4.52,0),skin)
    part("Capelli",V(1.83,.44,1.55),base*T(0,5.11,-.03)*A(0,0,.045),hair)
    part("Nuca",V(1.78,1.05,.44),base*T(0,4.68,-.58),hair)
    for _,dir in ipairs({-1,1}) do
        part("Ciocca",V(.18,.67,.91),base*T(dir*.84,4.79,.03),hair)
        part("Occhio",V(.123,.22,.07),base*T(dir*.36,4.55,.69),"271e28")
        part("Sorriso",V(.24,.055,.05),base*T(dir*.106,4.15,.69)*A(0,0,dir*.25),dark)
        if isAda then
            for i=0,11 do
                local a=i*pi/6
                part("Occhiali",V(.17,.055,.07),base*T(dir*.36+.296*math.cos(a),4.54+.296*math.sin(a),.75)*A(0,0,a+pi/2),gold,"Metal")
            end
        end
    end
    if isAda then
        part("Ponte",V(.17,.06,.09),base*T(0,4.55,.75),gold,"Metal")
        part("Chignon",V(.95,.88,.94),base*T(-.31,5.29,-.45),hair,nil,false,"Ball")
    else
        part("Bandana",V(1.94,.39,1.62),base*T(0,5.03,0),red,"Fabric")
        part("Nodo",V(.49,.59,.63),base*T(.98,4.88,-.54),red,"Fabric")
    end
    group=market
end
villager("Ada",130,true)
villager("Velaio",164,false)
node("Ada",130,7,-292)
local town=group
group=make(town,"Model","Archivio")
chest(T(152.5,.1,-271)*A(0,.72,0))
node("Chest",152.5,3.8,-271)
group=town
for i=1,7 do part("Gradino",V(5,.4,1.55),T(154,3.7-i*.47,-277+i*1.4),plank,"Wood",true) end
-- Distant landmarks outside the first playable sea.
offset=T(-518,0,-825)
group=make(w,"Folder","Denti di Sale")
for i=-1,1 do
    local x,z=-247+i*38,-312-22*math.abs(i)
    disc("Secca",T(x,-1,z),38,5,"edd3a1","Sand",true)
    for j=0,6 do
        local h=i==0 and 15 or 10
        part("Sale",V(40-5*j,h+6,39-5*j),T(x+i*j*1.5,j*h,z)*A(.16,j*.7,.12),"f1ead8","Limestone",true)
    end
end
-- Raft template faces -Z. Origin is the waterline.
offset=T()
-- A crest of luminous spots and articulated arms break the surface as the ship nears.
group=make(rs,"Model","Kraken")
local kraken=group
local pivot=part("Tide",V(1,1,1),T(),"114566")
pivot.Transparency=1
kraken.PrimaryPart=pivot
for i=0,9 do
    local h=math.sin(i*pi/11)
    local radius=6+2.6*h-math.max(0,i-5)*1.13
    disc("Mantello",T(0,1.45*i,-i*.34),radius,1.8,i<3 and "352048" or (i<7 and "593468" or "844369"))
end
disc("Corona",T(0,14.4,-3.4),2.1,1.4,"a75678")
for _,dir in ipairs({-1,1}) do
    local face=T(dir*3.6,6.6,5.8)*A(0,dir*.44,dir*.25)
    part("Orbita",V(4.4,4.2,2.4),face,"291c3b",nil,false,"Ball")
    part("Occhio",V(3.6,3.2,1.8),face*T(0,0,.68),"ff993f","Neon",false,"Ball")
    part("Iride",V(.72,2.6,.6),face*T(0,0,1.53),"2d193b",nil,false,"Ball")
    part("Sopracciglio",V(5,.9,2.3),face*T(0,1.55,.55),"963e60")
    for j=0,4 do
        part("Perla",V(.86,.64,.92),T(dir*(5.6-j*.81),8.6+j,4.13-j*1.14),"59e4dc","Neon",false,"Ball")
    end
    for i=1,3 do
        group=make(kraken,"Model","Braccio")
        local base=T(dir*(5+i*3),-.7,11-i*5)*A(0,dir*(i-2)*.4,0)
        local peg=part("Perno",V(.4,.4,.4),base,"40274d")
        group.PrimaryPart=peg
        group:SetAttribute("Side",dir)
        group:SetAttribute("Index",i)
        local tip=base
        for j=1,10 do
            local d=4.4-.33*j
            tip=tip*A(0,0,dir*(j==1 and -.82 or .245))
            part("Spira",V(d,2.36,d),tip*T(0,1,0),j<6 and "65346c" or "a74969")
            part("Ventosa",V(d*.54,1,d*.4),tip*T(0,1,d*.47),"ffc395",nil,false,"Ball")
            tip=tip*T(0,1.85,0)
        end
    end
end
group=make(rs,"Model","Raft")
local root=part("Keel",V(1,1,1),T(),wood)
root.Transparency=1
group.PrimaryPart=root
for i=-4,4 do
    part("Tronco",V(13-math.abs(i)*.45,1.35,1.35),T(i*1.3,.67,0)*A(0,pi/2,0),i%2==0 and plank or wood,"Wood",false,"Cylinder")
end
for _,z in ipairs({-4,4}) do
    part("Cima",V(11.9,1.56,1.56),T(0,.66,z),rope,"Fabric",false,"Cylinder")
    part("Traversa",V(11.9,.45,1.2),T(0,1.56,z),dark,"Wood")
end
pennant(-4.3,1.7,-3.9,9)
lamp(4.3,1.7,-4)
for _,s in ipairs({-1,1}) do
    local raft=group
    group=make(raft,"Model",s==1 and "Starboard" or "Port")
    local base=T(5.4*s,1.8,1)
    local peg=part("Perno",V(.24,.24,.24),base,dark)
    group.PrimaryPart=peg
    base=base*A(0,-.45*s,-.48*s)
    part("Remo",V(6,.22,.22),base,wood,"Wood")
    part("Pala",V(2.6,.32,1.15),base*T(2.6*s,0,0),plank,"Wood")
    group=raft
end
end
