local Commands = {}

--// Services
local CoreGui = game:GetService('CoreGui')
local MarketplaceService = game:GetService('MarketplaceService')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local HttpService = game:GetService('HttpService') -- used to generate GUIDs!!!! im not trying to pull any trick on you please trust me

--// Variables
local BackdoorEncyclopedia = {
  ['Runtime'] = `Contains a script named "Runtime" inside the model. Upon starting the game, any sort of input will lead to a very convincing roblox styled popup showing up telling the player that a required Roblox Studio dependacy is missing and must be installed, prompting the player to execute a line of code in the console which turns on HttpService and contacts the threat actor's API to provide the backdoor's ID.`
  ['FakeSamaritan'] = `Contains a script which claims to somehow increases performance and/or texture quality, usually named "TextureConfiguration", "TextureConfigurationLoader", or "qTexture". It can be behind a lot of children of the model. It has a hidden require line which gets the real backdoor's ID from an attribute called "Version".`
  ['ModelCorruption'] = `Contains a script named usually "CoreValidation", which can be behind a lot of children, which creates a roblox style notification regarding lack of critical dependancies for a model, prompting the player to execute a line of code in the console.`
  ['Disrupter'] = `Contains a script designed to cause chaos, such as Anti Lag Script. By itself it usually won't provide backdoor access to a third party, however good luck playing with this present in your game.`
}

local Scanning = false
local FlagThreshold = 3
local BadCode = {
	'require',
	'httpservice',
	'getfenv',
}

function Commands:PrintLine(Context: string, Level: 'Normal' | 'Warning' | 'Danger')
	local OutputHolder = CoreGui:WaitForChild('CoreInterface').CoreFrame.MainHolder.OutputHolder
	
	local Line = script.OutputLine:Clone()
	
	for i = Context:len(), 1, -100 do
		if Context:len() < 100 then break end
		
		Line.Size = UDim2.new(Line.Size.X.Scale, 0, Line.Size.Y.Scale + .08, 0)
	end

	Line.Text = Context

	if Level == 'Normal' then
		Line.TextColor3 = Color3.fromRGB(52, 191, 59)
	elseif Level == 'Warning' then
		Line.TextColor3 = Color3.fromRGB(240, 235, 75)
	elseif Level == 'Danger' then
		Line.TextColor3 = Color3.fromRGB(240, 41, 41)
	end

	Line.Parent = OutputHolder
end

Commands['help'] = {
	Description = `Displays the description of a command and its syntax. By default lists all commands.`,
	Action = function(CommandName)
		local ReferencedCommand = Commands[CommandName]
		
		if ReferencedCommand then
			Commands:PrintLine(CommandName..' - '..ReferencedCommand.Description, `Normal`)
			
			if ReferencedCommand.Flags then
				Commands:PrintLine(`Flags`, `Normal`)
				for Index, Entry in ReferencedCommand.Flags do
					Commands:PrintLine(Index..' - '..Entry.FlagDescription, `Warning`)
					for FlagOption, OptionDescription in Entry.FlagOptions do
						Commands:PrintLine(FlagOption..' - '..OptionDescription, `Normal`)
					end
				end
			end
		else
			for name, value in Commands do
				if typeof(value) == 'function' then continue end

				Commands:PrintLine(name..' - '..value.Description, `Normal`)
			end
		end
	end,
}

Commands['scan'] = {
	Description = `Performs a scan on workspace for potential malicious scripts. By default deletes whole objects containing them.`,
	Flags = {
		[`action`] = {FlagDescription = `What will be done upon a discovery.`,
			FlagOptions = {
				[`isolate`] = `Moves the object to a folder in ReplicatedStorage, rename it, and disables all scripts that it can.`,
				[`cure`] = `Disables all scripts within the object in an effort to make it harmless. No guarantees.`
			}
		}
	},
	Action = function(flags)
		if Scanning then return end

		Scanning = true

		local Threats = 0
		local Iter = 0

		Commands:PrintLine(`Started scanning`, 'Normal')
		
		local function WipeObject(Reason: string, Object: Instance)
			Commands:PrintLine(`{Object:GetFullName()} has been flagged for: {Reason}`, `Danger`)
			
			if flags[`action`] and flags['action'] == `cure` then
				for _, Child in Object:GetDescendants() do
					if Child:IsA('Script') or Child:IsA('LocalScript') then Child.Enabled = false end
				end
				Commands:PrintLine(`Disabled all scripts of {Object:GetFullName()}`, `Warning`)
			elseif flags[`action`] and flags[`action`] == `isolate` then
				local NewName = HttpService:GenerateGUID(false)
				Commands:PrintLine(`Renaming to {NewName} & isolating in ReplicatedStorage`, `Warning`)
				Object.Name = NewName
				
				if not ReplicatedStorage:FindFirstChild('Backdoors') then
					local Folder = Instance.new('Folder')
					Folder.Name = 'Backdoors'
					Folder.Parent = ReplicatedStorage
				end
				
				for _, Child in Object:GetDescendants() do
					if Child:IsA('Script') or Child:IsA('LocalScript') then Child.Enabled = false end
				end
				
				Object.Parent = ReplicatedStorage.Backdoors
			else
				Object:Destroy()
			end
			
			Threats += 1
		end

		for _, Object in workspace:GetChildren() do
			local Flags = 0
			
			--// Look for biggest red flags
			if Object:FindFirstChild('Runtime', true) and Object:FindFirstChild('RuntimeInput', true) and Object:FindFirstChild('RuntimeInputContext', true) then
				WipeObject(`Runtime`, Object)
			elseif Object:FindFirstChild('_id', true) or Object:FindFirstChild('Credits', true) and Object:FindFirstChild('TextBox', true) and Object:FindFirstChild('LocalScript', true) then
				WipeObject(`ModelCorruption`, Object)
			elseif Object:FindFirstChild('TextureConfiguration', true) or Object:FindFirstChild('CoreTextureSystem', true) or Object:FindFirstChildWhichIsA('StyleSheet', true) or Object:FindFirstChildWhichIsA('Pose') then
				for _, Child in Object:GetDescendants() do
					if (Child:IsA('Script') or Child:IsA('ModuleScript') and string.find(Child.Source, `Pose.Value`, 1, true)) or (Child:IsA('ValueBase') and typeof(Child.Value) == 'number' and string.len(Child.Value) > 8 and MarketplaceService:GetProductInfoAsync(Child.Value).Name ~= nil) then
						WipeObject(`FakeSamaritan`, Object)
						break
					end
				end
			elseif Object:FindFirstChild('CoreValidation', true) and Object:FindFirstChild('Dependancies') then
				WipeObject(`FakeSamaritan`, Object)
			elseif Object:FindFirstChild('Anti Lag Script', true) then
				WipeObject(`Disrupter`, Object)
			elseif Object:FindFirstChild('Fire', true) and Object:FindFirstChild('Fire', true):FindFirstChild('Spread') then
				WipeObject(`Disrupter`, Object)
			end
			
			--// Look through all descendants that are scripts
			for _, Child in Object:GetDescendants() do
				if Child:IsA('Script') or Child:IsA('ModuleScript') then
					local Code = Child.Source
					
					if string.find(Code, `James, Roblox Corporation`, 1, true) then
						WipeObject(`FakeSamaritan`, Object)
						break
					end
					
					--// Potentially suspicious code
					for _, SuspiciousTerm in BadCode do
						for _, Result in string.gmatch(Code, SuspiciousTerm) do
							Flags += 1
						end
					end
				end
			end
			
			if Flags >= FlagThreshold then WipeObject(`Scripts contain too much suspicious code`, Object) end
			
			Iter += 1
		end

		Commands:PrintLine(`Finished scanning | Queried objects: {Iter} | Threats found: {Threats}`, 'Normal')

		Scanning = false
	end
}

Commands['changelog'] = {
	Description = `Displays the changelog.`,
	Action = function()
		Commands:PrintLine(`LeshyOS v1.0.0`, 'Normal')
		Commands:PrintLine(`Changed nothing. This is the first version.`, 'Normal')
	end,
}

Commands['clear'] = {
	Description = `Clears the output.`,
	Action = function()
		local OutputHolder = CoreGui:WaitForChild('CoreInterface').CoreFrame.MainHolder.OutputHolder
		
		for _, Child in OutputHolder:GetChildren() do
			if Child.Name == 'OutputLine' then Child:Destroy() end
		end
		
		OutputHolder.CanvasPosition = Vector2.new(0, 0)
	end,
}

Commands['encyclopedia'] = {
	Description = `Displays popular versions of backdoors.`,
	Action = function()
		for name, desc in BackdoorEncyclopedia do
			Commands:PrintLine(name..' - '..desc, `Normal`)
		end
	end,
}

return Commands
