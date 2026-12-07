<img width="320" height="320" alt="leshy" src="https://github.com/user-attachments/assets/01399da7-b421-4dba-9f3e-cd7780ffd3f2" />

> # Leshy - Backdoor Reconnaissance Utility

Wanted to find backdoors in the good old toolbox? Too lazy to do it yourself? Maybe you want to scan your CURRENT game for backdoors? Guess what, there's now a plugin just for that.

Link: https://create.roblox.com/store/asset/112153955712367/Leshy

> ## Changelog
Version 1.0.0
- I mean, what am I supposed to put here? This is the release.

> ## Usage / Commands
Usage is CLI-styled. You will have to manually insert commands, as they contain flags that modify how they behave. I've inserted however buttons for some commands that you'll likely use a lot. Not that you'll use this plugin anyway, ahem ahem. Flags can be used with the following syntax:
`command flag:option`, ex. `scan action:isolate`

`help`
Displays the description of a command and its syntax. By default lists all commands.

`scan`
Performs a scan on workspace for potential malicious scripts. By default deletes whole objects containing them.

**action** - What will be done upon a discovery.

Options
isolate - Moves the object to a folder in ReplicatedStorage, renames it, and disables all scripts that it can.
cure - Disables all scripts that it can within the object in an effort to make it harmless.

`changelog`
Displays the changelog.

`clear`
Clears the output.

`encyclopedia`
Displays information regarding some of the more popular backdoors as of recent.

> ## FAQ
### Is this reliable?
probably, it caught a lot of backdoors when i was testing it out in the field (toolbox)
id still watch out for false positives tho just in case
### Can I leave my scripts in workspace during a scan?
I do not recommend it, as the plugin may target one for excessive usage of require or HttpService.
### I'm concerned regarding the quality of the script.
i made this in 2 days lmao
Leave a reply here if you find a bug.

### Can I make my own versions of this?
go ahead, you can even use the ui, no credit needed but appreciated
just have it stay free

> ### AI Disclosure
The project utilised AI assistance in the following forms:
- i asked claude regarding magic characters because im too special to understand the documentation
- i asked claude what class had a guaranteed value property after searching on google
