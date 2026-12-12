local r=require("@lune/roblox")
local fs=require("@lune/fs")
local mode=require("@lune/process").args[1]
local function make(parent,cls,name,props)
    local o=r.Instance.new(cls)
    o.Name=name
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local game=r.Instance.new("DataModel")
local w=game:GetService("Workspace")
w.StreamingEnabled=false
local rs=game:GetService("ReplicatedStorage")
local ss=game:GetService("ServerScriptService")
local light=game:GetService("Lighting")
light.Technology=r.Enum.Technology.Unified
light.LightingStyle=r.Enum.LightingStyle.Realistic
light.ClockTime=15.4
light.ExposureCompensation=-.12
local chat=game:GetService("TextChatService")
chat.ChatVersion=r.Enum.ChatVersion.TextChatService
chat.CreateDefaultTextChannels=true
chat.CreateDefaultCommands=true
light.GeographicLatitude=22
light.Brightness=2.05
light.Ambient=r.Color3.fromRGB(105,119,145)
light.OutdoorAmbient=r.Color3.fromRGB(158,174,186)
light.GlobalShadows=true
make(light,"Atmosphere","Brezza",{Density=.235,Offset=.12,Color=r.Color3.fromHex("d8efff"),Decay=r.Color3.fromHex("7097bf"),Glare=.15,Haze=1.2})
make(light,"ColorCorrectionEffect","Mare",{Contrast=.06,Saturation=.06,TintColor=r.Color3.fromHex("fff8ef")})
make(light,"BloomEffect","Bagliore",{Intensity=.17,Size=20,Threshold=1.5})
local starter=game:GetService("StarterPlayer")
starter.CameraMaxZoomDistance=38
starter.CameraMinZoomDistance=4
local sp=make(starter,"StarterPlayerScripts","StarterPlayerScripts")
make(rs,"RemoteEvent","VoyageEvent")
local function source(parent,kind,name,path)
    make(parent,kind,name,{Source=fs.readFile(path)})
end
source(rs,"ModuleScript","Voyage","src/Voyage.luau")
source(rs,"ModuleScript","Motion","src/Motion.luau")
source(ss,"Script","Harbor","src/Harbor.server.luau")
source(sp,"LocalScript","Logbook","src/Logbook.client.luau")
require("./world")(make,w,rs)
if mode=="test" then
    source(ss,"Script","SeaTrial","tests/SeaTrial.server.luau")
    source(sp,"LocalScript","FirstMate","tests/FirstMate.client.luau")
end
local bytes=r.serializePlace(game)
local out=mode=="test" and ".tools/trial.rbxl" or "Pirates of the Second North - 0.2.rbxl"
local check=r.deserializePlace(bytes)
assert(check:GetService("Workspace"):FindFirstChild("Cala Guscio"))
assert(check:GetService("StarterPlayer").StarterPlayerScripts.Logbook.Source==fs.readFile("src/Logbook.client.luau"))
if mode~="test" then
    assert(not check:GetService("ServerScriptService"):FindFirstChild("SeaTrial"))
    if fs.isFile(out..".lock") then error("Chiudi il file aperto in Studio prima della build") end
    if fs.isFile(out) and fs.readFile(out)~=bytes then
        fs.writeFile(".tools/backup-"..tostring(os.time())..".rbxl",fs.readFile(out))
    end
end
fs.writeFile(out,bytes)
print(out,#bytes,"bytes",#w:GetDescendants(),"objects")
