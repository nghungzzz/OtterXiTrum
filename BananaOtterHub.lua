repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer
local Http = game:GetService("HttpService")
local key = tostring((getgenv and getgenv().Key) or "")
local hwid = ""
pcall(function() hwid = tostring(gethwid and gethwid() or game:GetService("RbxAnalyticsService"):GetClientId()) end)
local url = "https://banana-otter.pages.dev/scripts/" .. game.GameId .. ".lua?key=" .. Http:UrlEncode(key) .. "&hwid=" .. Http:UrlEncode(hwid) .. "&uid=" .. game.Players.LocalPlayer.UserId
loadstring(game:HttpGet(url))()
