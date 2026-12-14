--!strict
-- Game-wide constants shared by server and client. No secrets here: clients can read this.
local Config = {
	GAME_NAME = "Pumped",
	VERSION = "0.0.1",
}

return table.freeze(Config)
