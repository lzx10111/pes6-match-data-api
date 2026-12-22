---@diagnostic disable: duplicate-doc-field

local Data = require("Data")
local MatchStats = require("MatchStats")

---@class MatchResultsAway : Data
---@field matchStats MatchStats Detailed match statistics and heatmaps for the away team (`baseAddress = "010D0D8C"`).
---Static entry point representing the away team's "Match Results" ("Resultados del partido - Visitante") statistics menu in PES 6.
MatchResultsAway = {}
MatchResultsAway.__index = MatchResultsAway

setmetatable(MatchResultsAway, { __index = Data })

MatchResultsAway.matchStats = MatchStats:new({ baseAddress = "010D0D8C", side = "away" })

---@see Data.setData
function MatchResultsAway:setData()
    if self.matchStats then
        self.matchStats:setData()
    end
end

---@see Root.getSimpleName
function MatchResultsAway:getSimpleName()
    return "MatchResultsAway"
end

return MatchResultsAway