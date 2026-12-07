--// Services
local TweenService = game:GetService('TweenService')
local CoreGui = game:GetService('CoreGui')

--// Variables
local Quotes = {
	`Hate 'em, huh? Me too, me too.`,
	`Hello again!`,
	`Hello.`,
	`Nice day/night?`,
	`Leave the pest extermination to me, friend.`,
	`I will incinerate all of the backdoors, and that's a promise. Not one you should entirely count on though.`,
	`Greatest tool out there. Self proclaimed, of course.`,
	`100% made with ForgeGUI and Lemonade and any other roblox related AI tool out there. I want my money for advertising now.`,
	`If you look into some of them, you realise they are sometimes made by script kiddies. Hilarious, right?`,
	`No, I am not inspired by Leshy from Inscryption. It's the other Leshy. Not the one from Cult of the Lamb either.`
}
local CoreInterface = script.CoreInterface:Clone()
local MainHolder = CoreInterface.CoreFrame.MainHolder
local CommandLine = MainHolder.CommandLine

local Commands = require(script.Commands)

local function SubmitCommand(RawInput: string)
	Commands:PrintLine('> '..RawInput, `Normal`)
	
	local SlicedCommand: string = RawInput:split(' ')
	local Command: string = SlicedCommand[1]
	local CommandReference = Commands[Command]
	
	if not CommandReference then Commands:PrintLine(`There is no such command. Run "help" to list all available commands.`, `Normal`) return end
	
	local Flags = {}
	
	if #Command > 1 and string.find(RawInput, ':', 1, true) then
		for Index, ProbablyFlag in SlicedCommand do
			if ProbablyFlag == Command then continue end

			local FlagInfo, _ = ProbablyFlag:split(':')
			Flags[FlagInfo[1]] = FlagInfo[2]

			if Commands[SlicedCommand[2]] and not CommandReference.Flags or not CommandReference.Flags[FlagInfo[1]] or not CommandReference.Flags[FlagInfo[1]].FlagOptions[FlagInfo[2]] then Commands:PrintLine(`Invalid syntax. Make sure you typed the command correctly. Run "help {Command}" to see available flags.`, `Normal`) return end
		end
	end

	if Command == `help` then CommandReference['Action'](SlicedCommand[2]) else CommandReference['Action'](Flags) end
end

--// Core
local Toolbar = plugin:CreateToolbar('Leshy')
local ToolbarButton = Toolbar:CreateButton('Leshy', 'Open Menu', 'rbxassetid://106132513365407')

MainHolder.QuoteLabel.Text = Quotes[math.random(1, #Quotes)]

ToolbarButton.Click:Connect(function()
	if CoreInterface.Parent ~= CoreGui then
		CoreInterface.Parent = CoreGui
	else
		CoreInterface.Parent = script
	end
end)

MainHolder.CommandLine.FocusLost:Connect(function(enterPressed)
	if not enterPressed then return end
	
	local Command = CommandLine.Text
	CommandLine.Text = ''
	
	SubmitCommand(Command)
end)

MainHolder.ScanButton.MouseButton1Up:Connect(function()
	SubmitCommand(`scan`)
end)

MainHolder.ChangelogButton.MouseButton1Up:Connect(function()
	SubmitCommand(`changelog`)
end)

MainHolder.ClearButton.MouseButton1Up:Connect(function()
	SubmitCommand(`clear`)
end)

MainHolder.EncyclopediaButton.MouseButton1Up:Connect(function()
	SubmitCommand(`encyclopedia`)
end)
