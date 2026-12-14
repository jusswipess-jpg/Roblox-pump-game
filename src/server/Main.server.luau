--!strict
-- Server entry point. Boots every service in Services/ (added from M1 onward).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

print(`[{Config.GAME_NAME}] server v{Config.VERSION} started — Rojo sync works`)
