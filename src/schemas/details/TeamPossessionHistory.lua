---@diagnostic disable: duplicate-doc-field

local Data = require("Data")

---@class TeamPossessionHistory : Data
---@field address Address Memory address wrapper pointing to the team's possession percentages (`+0`) and timeline history (`+20`/`+130`).
---@field side "home"|"away" Team side identifier used to compute total ball possession percentage.
---@field percentages integer[] 10-element array of team possession percentages across match intervals (`0–15`, `15–30`, `30–45`, `45–60`, `60–75`, `75–90`, `0–45`, `45–90`, `90–105`, `105–120`).
---@field history integer[] 60-element array representing possession percentages across 6 horizontal pitch lanes (top-to-bottom bands) for each of the 10 match intervals (`6 lanes × 10 intervals`).
---@field totalPercentage integer Overall match ball possession percentage (`0–100`) for the team.
---Represents ball possession percentages and match timeline history for a single team (home or away) in PES 6.
local TeamPossessionHistory = {}
TeamPossessionHistory.__index = TeamPossessionHistory

setmetatable(TeamPossessionHistory, { __index = Data })

---Creates a new `TeamPossessionHistory` instance.
---@param o? table Optional initial table containing `address` and `side`.
---@return TeamPossessionHistory
function TeamPossessionHistory:new(o)
    o = o or {}
    setmetatable(o, self)
    return o
end

---@see Data.setData
function TeamPossessionHistory:setData()
    self.percentages = self:getPercentages()
    self.history = self:getHistory()
    self.totalPercentage = self:getTotalPercentage()
end

---@see Root.getSimpleName
function TeamPossessionHistory:getSimpleName()
    return "TeamPossessionHistory"
end

---Calculates overall team ball possession percentage (`0–100`) from `pes6.exe+CD04BA` based on `self.side`.
---@return integer
function TeamPossessionHistory:getTotalPercentage()
    local localPercentage = readByte("pes6.exe+CD04BA") or 0

    if self.side == "home" then
        return localPercentage
    elseif self.side == "away" then
        return 100 - localPercentage
    else
        return 0
    end
end

---Reads the 10 interval possession percentages for the team (field index 1).
---@return integer[]
function TeamPossessionHistory:getPercentages()
    local address = self.address:addOffsetToAddress(1)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 10, 1, 1)
end

---Reads the 60-point possession timeline history array for the team (field index 2).
---@return integer[]
function TeamPossessionHistory:getHistory()
    local address = self.address:addOffsetToAddress(2)
    if not address then
        return {}
    end

    return self:getArrayFromAddress(address, 60, 2, 1)
end

return TeamPossessionHistory