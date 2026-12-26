---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class MatchPlayerPassBetweenPlayers : Data
---@field address Address Memory address wrapper pointing to the player's pass-between-players array (`liveBase + 0x4A`).
---@field totalPlayers integer Total participating players in the team (`11 + totalSubstitutions`).
---@field passes table<integer, integer> Map of teammate participation index (`1..totalPlayers`) to completed passes count.
---@field totalPasses integer Total completed passes distributed across teammates (matches `matchPass.successes`).
---Represents individual player-to-player completed pass connections in PES 6.
local MatchPlayerPassBetweenPlayers = {}
MatchPlayerPassBetweenPlayers.__index = MatchPlayerPassBetweenPlayers

setmetatable(MatchPlayerPassBetweenPlayers, { __index = Data })

---Creates a new `MatchPlayerPassBetweenPlayers` instance.
---@param o? table Optional initial table containing `address` and `totalPlayers`.
---@return MatchPlayerPassBetweenPlayers
function MatchPlayerPassBetweenPlayers:new(o)
    o = o or {}
    o.totalPlayers = o.totalPlayers or 11
    o.passes = {}
    o.totalPasses = 0
    setmetatable(o, self)

    return o
end

---@see Data.setData
function MatchPlayerPassBetweenPlayers:setData()
    self.passes = {}
    self.totalPasses = 0

    for targetIndex = 1, self.totalPlayers do
        local count = self.address:readFieldByIndex(targetIndex) or 0
        if count > 0 then
            self.passes[targetIndex] = count
            self.totalPasses = self.totalPasses + count
        end
    end
end

---@see Root.getSimpleName
function MatchPlayerPassBetweenPlayers:getSimpleName()
    return "MatchPlayerPassBetweenPlayers"
end

return MatchPlayerPassBetweenPlayers