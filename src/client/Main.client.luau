--!strict
-- Client entry point. Boots every controller in Controllers/ (added from M1 onward).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

print(`[{Config.GAME_NAME}] client v{Config.VERSION} started`)
