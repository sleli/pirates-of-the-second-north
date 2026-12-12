local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local Run=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local p=Players.LocalPlayer
local gui=p:WaitForChild("PlayerGui")
local core=game:GetService("StarterGui")
core:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList,false)
task.spawn(function()
    for _=1,20 do
        if pcall(function() core:SetCore("ChatActive",false) end) then break end
        task.wait(.25)
    end
end)
local V=require(RS:WaitForChild("Voyage"))
local Motion=require(RS:WaitForChild("Motion"))
local event=RS:WaitForChild("VoyageEvent")
local nodes=workspace:WaitForChild("Interactions")
local function get(k) return p:GetAttribute(k) end
local function has(k) return get(k)==1 end
local function send(...) event:FireServer(...) end
local function color(hex) return Color3.fromHex(hex) end
local ink=color("102c3c")
local navy=color("123548")
local teal=color("106c71")
local mint=color("97ecda")
local sand=color("f5e1b5")
local cream=color("fff7de")
local gold=color("ffbf52")
local rust=color("a54026")
local serif=Enum.Font.Garamond
local bold=Enum.Font.GothamBold
local normal=Enum.Font.GothamMedium
local center=Vector2.new(.5,.5)
local function make(cls,parent,props)
    local obj=Instance.new(cls)
    for k,v in pairs(props) do obj[k]=v end
    obj.Parent=parent
    return obj
end
local off=UDim2.fromOffset
local function block(parent,x,y,w,h,c,round)
    local o=make("Frame",parent,{BackgroundColor3=c or navy,BackgroundTransparency=c and 0 or 1,
        BorderSizePixel=0,Position=off(x,y),Size=off(w,h)})
    if round then make("UICorner",o,{CornerRadius=UDim.new(0,round)}) end
    return o
end
local function outline(o,c,t)
    make("UIStroke",o,{Color=c,Thickness=t or 1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
end
local function label(parent,text,x,y,w,h,size,c,font,left)
    local l=make("TextLabel",parent,{Position=off(x,y),Size=off(w,h),BackgroundTransparency=1,Text=text,
        TextColor3=c or cream,Font=font or normal,TextSize=size,TextWrapped=true,
        TextXAlignment=left and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center})
    return l
end
local function button(parent,text,x,y,w,h,bg,fg)
    local b=make("TextButton",parent,{Position=off(x,y),Size=off(w,h),Text=text,BackgroundColor3=bg or teal,
        TextColor3=fg or cream,Font=bold,TextSize=15,TextWrapped=true,BorderSizePixel=0})
    make("UICorner",b,{CornerRadius=UDim.new(0,9)})
    return b
end
local screen=make("ScreenGui",gui,{Name="SecondNorth",ResetOnSpawn=false,DisplayOrder=8,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
local function anchor(o,x,y,dx,dy)
    o.AnchorPoint=Vector2.new(x,y)
    o.Position=UDim2.new(x,dx,y,dy)
end
local scaled={}
local function adapt(o)
    local scale=make("UIScale",o,{Scale=1})
    table.insert(scaled,scale)
    return o
end
local panel=adapt(block(screen,0,0,326,105,ink,13))
anchor(panel,0,0,14,12)
panel.BackgroundTransparency=.065
block(panel,0,14,4,36,gold,2)
local chapter=label(panel,"MARE DELLE TRACCE",16,6,297,21,12,gold,bold,true)
local quest=label(panel,"Risveglio a Cala Guscio",16,26,298,45,17,cream,bold,true)
local stats=label(panel,"",16,73,298,23,14,mint,normal,true)
local mapButton=button(panel,"CARTA   M",0,113,128,40,sand,ink)
mapButton.Name="OpenMap"
local needleBox=adapt(block(screen,0,0,122,122,ink,61))
anchor(needleBox,1,0,-18,17)
outline(needleBox,gold,2)
outline(block(needleBox,6,6,110,110,navy,55),teal,1.5)
local dial=block(needleBox,0,0,122,122)
for i=0,31 do
    local a=i*math.pi/16
    local digit=block(dial,61+49*math.sin(a),61-49*math.cos(a),2,i%4==0 and 8 or 4,i%4==0 and sand or teal)
    digit.AnchorPoint=center;digit.Rotation=math.deg(a)
end
local north=block(needleBox,0,0,122,122)
label(north,"N",50,6,22,22,15,cream,bold)
block(north,59,28,4,46,cream,2)
local fork=block(needleBox,0,0,122,122)
block(fork,59,26,4,38,gold,2)
for _,i in ipairs({-1,1}) do block(fork,59+i*4,15,4,15,gold,2).Rotation=i*28 end
block(needleBox,55,55,12,12,gold,6)
block(needleBox,58,58,6,6,ink,3)
block(needleBox,58,-6,6,14,mint,3)
local bearingBg=block(needleBox,-12,128,146,30,ink,8)
local bearingText=label(bearingBg,"",0,0,146,30,14,sand,bold)
local toast=adapt(block(screen,0,0,410,52,ink,11))
anchor(toast,.5,0,0,12)
local notice=label(toast,"",12,0,386,52,16,gold,bold)
toast.Visible=false
local toastID=0
local function say(msg)
    toastID+=1
    local id=toastID
    notice.Text=msg
    toast.Visible=true
    task.delay(3.6,function() if toastID==id then toast.Visible=false end end)
end
local prompt=adapt(block(screen,0,0,290,54,ink,12))
anchor(prompt,.5,1,0,-42)
local use=button(prompt,"",4,4,282,46,gold,ink)
use.Name="Use"
local take=button(prompt,"Ritira scorte",61,-43,168,39,navy)
local build=button(prompt,"B  +  8 legni, 4 fibre",3,-47,176,43,teal)
local cycle=button(prompt,"Q  Cambia",183,-47,104,43,navy)
local selected
local function boatsAt(port)
    return V.moored(get("Fleet") or "",port)
end
local function choose(port,nextBoat)
    local list=boatsAt(port)
    local at=selected and table.find(list,selected)
    if not at then selected=list[1]
    elseif nextBoat then selected=list[at%#list+1] end
    return #list
end
local dot=block(screen,0,0,15,15,gold,8)
outline(dot,ink,2)
dot.AnchorPoint=center
local mark=block(screen,0,0,150,29,ink,9)
mark.AnchorPoint=center
local tag=label(mark,"",0,0,150,29,13,sand,bold)
local keys=adapt(block(screen,0,0,350,112))
anchor(keys,.5,1,0,-14)
local pilot=button(keys,"Rotta assistita",0,0,196,45,gold,ink)
pilot.Name="Pilot"
local land=button(keys,"Sbarca",204,0,146,45,navy)
local combat=block(keys,0,-52,350,48,ink,9)
local hull=label(combat,"",5,0,180,48,16,cream,bold)
local pulse=button(combat,"F  Impulso",186,4,160,40,teal)
keys.Visible=false
prompt.Visible=false
local held={}
local directions={{"A","Sinistra"},{"W","Avanti"},{"S","Indietro"},{"D","Destra"}}
for i,pair in ipairs(directions) do
    local btn=button(keys,pair[2],(i-1)*89,53,83,49,teal)
    btn.InputBegan:Connect(function(io)
        if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then
            held[pair[1]]=true
            local conn
            conn=io.Changed:Connect(function()
                if io.UserInputState==Enum.UserInputState.End or io.UserInputState==Enum.UserInputState.Cancel then
                    held[pair[1]]=false
                    conn:Disconnect()
                end
            end)
        end
    end)
    btn.MouseLeave:Connect(function() held[pair[1]]=false end)
end
-- Carta e diario.
local shade=block(screen,0,0,0,0,ink)
shade.Size=UDim2.fromScale(1,1)
shade.BackgroundTransparency=.28
shade.Visible=false
shade.Active=true
local book=block(shade,0,0,582,420,sand,15)
anchor(book,.5,.5,0,0)
local bookScale=make("UIScale",book,{Scale=1})
outline(book,ink,3)
label(book,"Mare delle Tracce",22,7,450,47,38,ink,serif,true)
local close=button(book,"×",520,12,47,42,ink)
local chart=block(book,19,62,544,177,color("9ed4c6"),10)
local function isle(x,y,name,place)
    block(chart,x-48,y-17,96,39,cream,24)
    block(chart,x-36,y-20,72,35,teal,22)
    if place=="Porto" then
        for _,k in ipairs({-15,15}) do
            block(chart,x+k-10,y-35,20,28,sand)
            block(chart,x+k-10,y-44,20,20,navy).Rotation=45
        end
    else
        block(chart,x-2,y-31,5,28,rust).Rotation=15
        for _,d in ipairs({-1,1}) do block(chart,x-10+d*11,y-34,28,8,teal,6).Rotation=d*24 end
    end
    local btn=button(chart,name,x-75,y+6,150,40,ink)
    btn.Name=place
    return btn
end
for j=0,14 do block(chart,185+j*12,113-j*4.4,6,3,navy,2).Rotation=-20 end
for _,x in ipairs({227,321}) do
    local danger=block(chart,x-9,x==227 and 88 or 54,18,18,rust,9)
    label(danger,"!",0,0,18,18,15,cream,bold)
end
label(chart,"!   Kraken   •   Schiva o usa F",163,144,238,25,14,ink,bold)
local home=isle(112,114,"Cala Guscio","Cala")
local port=isle(434,63,"Portorame","Porto")
local hint=label(book,"",21,244,540,40,16,ink,bold,true)
local log=label(book,"",21,283,536,50,16,ink,normal,true)
local rescue=button(book,"Rientra al molo",20,350,167,47,rust)
local code=make("TextBox",book,{Position=off(199,348),Size=off(249,47),ClearTextOnFocus=false,Text="",TextColor3=ink,Font=Enum.Font.Code,TextSize=13,BackgroundColor3=cream,BorderSizePixel=0})
local loadCode=button(book,"Ripristina",455,348,108,47,teal)
local codeText=label(book,"Studio  •  Copia il codice prima di uscire",198,395,362,21,13,ink)
code.Visible=Run:IsStudio()
loadCode.Visible=code.Visible
codeText.Visible=code.Visible
local target
local function refreshBook()
    local unlocked=has("Compass")
    home.BackgroundColor3=target=="Cala" and rust or ink
    port.BackgroundColor3=target=="Porto" and rust or ink
    hint.Text=not unlocked and "Cerca la bussola nella grotta, a est della spiaggia." or
        "Tocca un’isola  •  "..(target and "Rotta per "..V.docks[target].name or "Scegli una rotta")
    log.Text=has("Fragment") and "1/3  •  Frammento della vela. La firma di papà è sul registro, ma manca la data del ritorno. Prossimo indizio: Campanaria." or
        "0/3  •  Sono sopravvissuto al tradimento della ciurma. Mi resta la carta strappata di papà. Riconosco i tetti verdi a nord-est."
    if has("Shelter") then
        hint.Text..="  •  Covo: "..get("HomeWood").." legni, "..get("HomeFiber").." fibre"
    end
    hint.Text..=string.format("  •  Zattere a Cala %d, a Porto %d",#boatsAt("Cala"),#boatsAt("Porto"))
    if not code:IsFocused() then code.Text=get("Checkpoint") or "" end
end
local function toggle()
    shade.Visible=not shade.Visible
    if shade.Visible then refreshBook();table.clear(held) end
end
local function pick(key)
    if not has("Compass") then hint.Text="Trova la bussola nella grotta per seguire questa rotta.";return end
    target=key
    if get("Pilot") then send("Drive",0,0) end
    shade.Visible=false
    say("Rotta  /  "..V.docks[key].name.."  •  Segui la forcella dorata.")
end
home.Activated:Connect(function() pick("Cala") end)
port.Activated:Connect(function() pick("Porto") end)
mapButton.Activated:Connect(toggle)
close.Activated:Connect(toggle)
rescue.Activated:Connect(function() shade.Visible=false;send("Rescue") end)
loadCode.Activated:Connect(function()
    if get("Afloat") then shade.Visible=false;say("Attracca prima di ripristinare.");return end
    send("Restore",code.Text);target=nil;shade.Visible=false
end)
local function auto()
    if get("Pilot") then send("Drive",0,0)
    elseif not has("Compass") then say("Recupera la bussola nella grotta.")
    elseif not target then toggle()
    else send("Pilot",target) end
end
pilot.Activated:Connect(auto)
land.Activated:Connect(function() send("Land") end)
local current
local function interact()
    if current and not shade.Visible then
        local dock=current=="DockCala" or current=="DockPorto"
        if dock and selected then send("Use",current,selected) else send("Use",current) end
    end
end
local function extraBoat()
    if current=="DockCala" and not shade.Visible then send("Build") end
end
local function changeBoat()
    if current and current:sub(1,4)=="Dock" and not shade.Visible then choose(current:sub(5),true) end
end
local function cast()
    if get("Afloat") and not shade.Visible then send("Pulse") end
end
build.Activated:Connect(extraBoat)
cycle.Activated:Connect(changeBoat)
pulse.Activated:Connect(cast)
use.Activated:Connect(interact)
take.Activated:Connect(function() send("Use","Take") end)
Input.InputBegan:Connect(function(input,used)
    if used or Input:GetFocusedTextBox() then return end
    local k=input.KeyCode.Name
    if k=="M" then toggle()
    elseif not shade.Visible and k=="E" then
        if get("Afloat") then send("Land") else interact() end
    elseif k=="B" then extraBoat()
    elseif k=="Q" then changeBoat()
    elseif k=="F" then cast()
    elseif not shade.Visible and k=="R" and get("Afloat") then auto() end
end)
local air=adapt(block(screen,0,0,282,58,ink,12))
air.Name="Breath"
anchor(air,.5,1,0,-103)
local airText=label(air,"",10,2,262,29,15,cream,bold)
local bar=block(air,15,35,252,11,teal,6)
local meter=block(bar,0,0,252,11,mint,6)
local function refreshAir()
    local value=(get("Air") or V.breath*10)/10
    air.Visible=value<V.breath and not get("Afloat")
    meter.Size=UDim2.fromScale(value/V.breath,1)
    meter.BackgroundColor3=value<4.5 and color("ff694b") or mint
    airText.Text=value<=0 and "Fiato esaurito" or ("Fiato  "..math.ceil(value).." s   •   Torna a riva")
end
refreshAir()
p:GetAttributeChangedSignal("Air"):Connect(refreshAir)
p:GetAttributeChangedSignal("Afloat"):Connect(refreshAir)
local cooldown={}
event.OnClientEvent:Connect(function(op,a)
    if op=="Message" then say(a)
    elseif op=="Pulse" then Motion.impact(p,a)
    elseif op=="Impact" then
        Motion.impact(p)
        if a>0 then say("Scafo colpito!  •  Restano "..a.." su 3") end
    elseif op=="Cooldown" then
        cooldown[a]=os.clock()+V.regrow
        Motion.collect(p,a,V.regrow)
    end
end)
local function layout()
    local v=screen.AbsoluteSize
    local scale=math.clamp(math.min((v.X-54)/475,v.Y/480),.6,1)
    for _,s in ipairs(scaled) do s.Scale=scale end
    bookScale.Scale=math.clamp(math.min((v.X-16)/582,(v.Y-18)/420),.4,1)
    local narrow=v.X<1150
    anchor(toast,.5,0,0,narrow and math.floor(113*scale+12) or 12)
    if narrow then
        local shift=math.min(65,math.max(0,(v.X-416*scale)/2-12))
        anchor(toast,.5,0,shift,math.floor(113*scale+12))
        if v.X<500 then anchor(toast,.5,0,0,math.floor(166*scale+12)) end
    end
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
local function resetCamera(char)
    local root=char:WaitForChild("HumanoidRootPart",10)
    if not root then return end
    task.wait(.18)
    workspace.CurrentCamera.CFrame=CFrame.lookAt(root.Position+Vector3.new(0,5,13),root.Position+Vector3.new(0,-1,-11))
end
p.CharacterAdded:Connect(resetCamera)
if p.Character then task.spawn(resetCamera,p.Character) end
while not get("Ready") do task.wait() end
local shelter=RS:WaitForChild("Shelter"):Clone()
local arch=workspace:WaitForChild("Portorame"):WaitForChild("Archivio")
local compass=workspace:WaitForChild("Cala Guscio"):WaitForChild("Bussola")
local function updateWorld()
    shelter.Parent=has("Shelter") and workspace or nil
    compass.Parent=not has("Compass") and workspace["Cala Guscio"] or nil
    arch.Parent=not has("Chest") and workspace.Portorame or nil
    if has("Fragment") and not has("Stored") and has("Compass") then target="Cala" end
end
for _,k in ipairs({"Shelter","Compass","Chest","Fragment"}) do p:GetAttributeChangedSignal(k):Connect(updateWorld) end
updateWorld()
local descriptions={
    Wood="Legno",Fiber="Fibre",Compass="Bussola",DockCala="Molo",DockPorto="Molo",
    Shelter="Covo",Chest="Forziere",Ada="Ada",
}
local cooldownLabels={Wood="Raccogli 4 legni",Fiber="Raccogli 2 fibre",Compass="Prendi la bussola",
    Chest="Recupera la cassa",Ada="Parla con Ada",DockPorto="Sali sulla zattera"}
local function desc(id)
    if id=="Shelter" then return has("Shelter") and "Deposita nel covo" or "Riparo  •  4 legni, 2 fibre" end
    if id=="DockCala" or id=="DockPorto" then
        if not selected then return id=="DockCala" and "Costruisci  •  8 legni, 4 fibre" or "Nessuna zattera al molo" end
        local _,hp=V.ship(get("Fleet"),selected)
        return "Sali sulla n. "..selected.."  •  Scafo "..hp.."/3"
    end
    return cooldownLabels[id]
end
local function atRange(index)
    local g=V.guardians[index]
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    return root and (root.Position.X-g.x)^2+(root.Position.Z-g.z)^2<=V.reach^2
end
local function helm()
    local i=get("Enemy")
    local hp=get("Hull") or 3
    hull.Text="Scafo "..hp.."/3"..(i and "   Kraken "..(get("Life"..i) or 3).."/3" or "")
    hull.TextColor3=hp==1 and color("ff9874") or cream
    local waitTime=(get("ReadyAt") or 0)-workspace:GetServerTimeNow()
    local canCast=i and atRange(i)
    pulse.Text=not i and "Nessun bersaglio" or not canCast and "Fuori portata" or
        waitTime>0 and string.format("Ricarica  %.1f",waitTime) or "F   /   Impulso"
    pulse.BackgroundColor3=canCast and waitTime<=0 and gold or navy
    pulse.TextColor3=canCast and waitTime<=0 and ink or mint
end
local function objective(atSea,atPort)
    if atSea then
        local enemy=get("Enemy")
        if enemy then
            local strike=get("Strike")
            if strike then
                return ("Colpo tra %.1f s  •  F o vira subito!"):format(math.max(0,strike-workspace:GetServerTimeNow()))
            end
            return atRange(enemy) and "Usa F per colpire il kraken o vira!" or "Kraken in vista! Vira o preparati a usare F."
        end
        if not has("Compass") then return "Torna al molo per cercare la bussola." end
        if not target then return "Apri la carta e scegli la destinazione." end
        return get("Pilot") and "Rotta assistita per "..V.docks[target].name or "Allinea la forcella con la prua."
    end
    if atPort then
        if not has("Chest") then return "Cerca la cassa sotto il pontile, vicino alla scaletta.","Chest" end
        if not has("Fragment") then return "Consegna la cassa ad Ada, la cartografa.","Ada" end
        return "Riporta il frammento a Cala Guscio.","DockPorto"
    end
    if has("Fragment") and not has("Stored") and has("Shelter") then return "Deposita il bottino nel riparo.","Shelter" end
    local atHome=#boatsAt("Cala")>0
    if not has("Shelter") or not atHome then
        local w=not has("Shelter") and 4 or 8
        local f=w/2
        if get("Wood")<w then return "Raccogli legno per "..(w==4 and "il riparo." or "la zattera."),"Wood" end
        if get("Fiber")<f then return "Raccogli fibre dalle piante rosse.","Fiber" end
        if not has("Shelter") then return "Costruisci il riparo sulla pedana.","Shelter" end
    end
    if not has("Compass") then return "Entra nella grotta e trova la bussola.","Compass" end
    if not atHome then return "Costruisci la zattera al molo.","DockCala" end
    if has("Stored") then return "Prima traversata compiuta. Sei libero di esplorare." end
    if target~="Porto" then return "Apri la carta e tocca Portorame.","DockCala" end
    return "Sali sulla zattera in fondo al molo.","DockCala"
end
local function guide(root,goal)
    local nearest,focus,dist,best=nil,nil,10.7,math.huge
    for _,n in ipairs(nodes:GetChildren()) do
        local name=n.Name
        local id=name:gsub("%d+$","")
        if (cooldown[name] or 0)>os.clock() or (id=="Compass" or id=="Chest") and has(id) then continue end
        local d=(n.Position-root.Position).Magnitude
        if id==goal and d<best then best=d;focus=n end
        if d<dist then nearest=n;dist=d end
    end
    local action=focus and best<=10.7 and focus or nearest
    current=action and action.Name
    prompt.Visible=current~=nil
    if current then
        local id=current:gsub("%d+$","")
        local dock=id=="DockCala" or id=="DockPorto"
        local count=dock and choose(id:sub(5)) or 0
        build.Visible=id=="DockCala" and count>0
        cycle.Visible=count>1
        use.Text=(Input.TouchEnabled and "" or "E   /   ")..desc(id)
        take.Visible=id=="Shelter" and has("Shelter")
    end
    mark.Visible=focus~=nil and best>10.7
    dot.Visible=mark.Visible
    if mark.Visible then
        local v=screen.AbsoluteSize
        local camera=workspace.CurrentCamera
        local pos=camera:WorldToScreenPoint(focus.Position+Vector3.new(0,.35,0))
        local x,y=pos.X,pos.Y
        if pos.Z<0 then
            local rel=camera.CFrame:PointToObjectSpace(focus.Position)
            x=rel.X>0 and v.X or 0
            y=v.Y*.58
        end
        x=math.clamp(x,80,math.max(80,v.X-80))
        y=math.clamp(y,math.min(201,v.Y*.5),math.max(210,v.Y-109))
        mark.Position=off(x,y-27);dot.Position=off(x,y)
        tag.Text=descriptions[goal].."  ·  "..math.floor(best).." st"
    end
end
local function down(key)
    return held[key] or Input:IsKeyDown(Enum.KeyCode[key])
end
local dtInput=0
local moving=false
local dtUI=0
local following=false
Run.RenderStepped:Connect(function(dt)
    local root=p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local afloat=get("Afloat")
    local pos=root.Position
    local camera=workspace.CurrentCamera
    if afloat then
        local forward=root.CFrame.LookVector
        local desired=CFrame.lookAt(pos-forward*18+Vector3.new(0,9,0),pos+forward*11)
        camera.CameraType=Enum.CameraType.Scriptable
        camera.CFrame=following and camera.CFrame:Lerp(desired,1-math.exp(-11*dt)) or desired
        camera.Focus=CFrame.new(pos)
        following=true
    elseif following then
        following=false
        camera.CameraType=Enum.CameraType.Custom
        camera.CameraSubject=p.Character:FindFirstChildOfClass("Humanoid")
    end
    local atPort=get("Harbor")=="Porto"
    local heading=(afloat and root.CFrame or workspace.CurrentCamera.CFrame).LookVector
    local yaw=math.atan2(heading.X,-heading.Z)
    needleBox.Visible=has("Compass")
    dial.Rotation=-math.deg(yaw)
    north.Rotation=dial.Rotation
    fork.Visible=target~=nil
    if target then
        fork.Rotation=math.deg(V.bearing(pos.X,pos.Z,target)-yaw)
        bearingText.Text=V.docks[target].name..(afloat and (" · "..math.ceil(V.distance(pos.X,pos.Z,target))) or "")
    else bearingText.Text="Scegli rotta" end
    if afloat then
        dtInput+=dt
        if dtInput>.08 then
            dtInput=0
            local thrust=(down("W") and 1 or 0)-(down("S") and 1 or 0)
            local turn=(down("D") and 1 or 0)-(down("A") and 1 or 0)
            if shade.Visible or Input:GetFocusedTextBox() then thrust=0;turn=0 end
            if thrust~=0 or turn~=0 or moving then send("Drive",thrust,turn) end
            moving=thrust~=0 or turn~=0
        end
    else moving=false end
    dtUI+=dt
    if dtUI<.06 then return end
    dtUI=0
    keys.Visible=afloat==true
    if afloat then
        helm()
        current=nil;prompt.Visible=false;mark.Visible=false;dot.Visible=false
        pilot.Text=get("Pilot") and "Ferma la zattera" or "Rotta assistita"
    end
    local title,goal=objective(afloat,atPort)
    chapter.Text=get("SaveError") and "SALVATAGGIO NON RIUSCITO" or (afloat and "IN MARE  /  AL TIMONE" or (atPort and "PORTORAME" or "CALA GUSCIO")).."   /   "..(has("Fragment") and "1" or "0").." DI 3"
    quest.Text=title
    stats.Text=string.format("Legno  %d     Fibre  %d     %s",get("Wood"),get("Fiber"),has("Fragment") and "Vela" or has("Chest") and "Cassa" or "Carta")
    if not afloat then guide(root,goal) end
    if mapButton.Text=="CARTA   M" and Input.TouchEnabled then mapButton.Text="CARTA" end
end)
task.spawn(Motion.start,p)
print("[SecondNorth] Diario pronto")
