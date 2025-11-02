local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local PLACE_ID = 109983668079237

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SmartServerHopGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.new(0, 220, 0, 50)
button.Position = UDim2.new(0.5, -110, 0.8, 0)
button.BackgroundColor3 = Color3.fromRGB(50, 150, 255)
button.TextColor3 = Color3.new(1, 1, 1)
button.Font = Enum.Font.SourceSansBold
button.TextSize = 22
button.Text = "Smart Server Hop"
button.Parent = screenGui

local function findServer()
	local servers = {}
	local cursor = ""

	while true do
		local success, response = pcall(function()
			local url = string.format(
				"https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100%s",
				PLACE_ID,
				cursor ~= "" and ("&cursor=" .. cursor) or ""
			)
			return HttpService:JSONDecode(game:HttpGet(url))
		end)

		if not success then
			warn("Failed to get server list:", response)
			break
		end

		for _, server in ipairs(response.data) do
			if server.playing < server.maxPlayers and server.id ~= game.JobId then
				table.insert(servers, server)
			end
		end

		if response.nextPageCursor then
			cursor = response.nextPageCursor
		else
			break
		end
	end

	if #servers > 0 then
		local randomServer = servers[math.random(1, #servers)]
		return randomServer.id
	else
		return nil
	end
end

local function tryServerHop(maxRetries)
	for attempt = 1, maxRetries do
		button.Text = ("Searching... (%d/%d)"):format(attempt, maxRetries)
		local serverId = findServer()

		if serverId then
			button.Text = "Joining server..."
			TeleportService:TeleportToPlaceInstance(PLACE_ID, serverId, player)
			return true
		end

		task.wait(2)
	end

	button.Text = "No servers found!"
	task.wait(3)
	button.Text = "Smart Server Hop"
	button.Active = true
	return false
end

button.MouseButton1Click:Connect(function()
	button.Active = false
	tryServerHop(3)
end)
