local t=game:GetService("StudioTestService")
print("RUN",#workspace:GetDescendants())
local result=t:ExecutePlayModeAsync("1")
print("RESULT",result)
