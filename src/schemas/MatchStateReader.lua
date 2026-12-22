---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias, duplicate-set-field

local Data = require("Data")

---@class MatchStateReader : Data
---@field phase MatchPhase Current match lifecycle phase identifier from `MatchStateReader.Phases`.
---@field isMatchActive boolean Whether gameplay is actively running (clock ticking and within match duration bounds).
---@field isInterval boolean Whether the match is currently in a half-time / interval menu screen.
---@field preMatchMenuState integer Raw byte from `pes6.exe+A8634C` (`1` when the pre-match formation menu is active).
---@field firstHalfEnd integer Flag (`1` = true, `0` = false) indicating the end of the first half.
---@field secondHalfEnd integer Flag (`1` = true, `0` = false) indicating the end of regular second half.
---@field extraTimeFirstHalfEnd integer Flag (`1` = true, `0` = false) indicating the end of the first extra time period.
---@field extraTimeSecondHalfEnd integer Flag (`1` = true, `0` = false) indicating the end of the second extra time period.
---@field penaltyShootoutEnd integer Flag (`1` = true, `0` = false) indicating the end of the penalty shootout.
---@field fullTime integer Flag (`1` = true, `0` = false) indicating the match has completely concluded.
---@field intervalMenuState integer Raw byte from `pes6.exe+CCF404` (`5` indicates interval/half-time menu is visible).
---@field matchTimer integer Current match elapsed time in internal engine ticks.
---@field matchInterval integer Encoded current interval index (`0`–`5`) derived from period end flags.
---@field inMatch integer Flag (`1` = in match, `0` = outside match) from game memory.
---@field periodIndicator integer Current period index (`0` = 1st Half, `1` = 2nd Half, `2` = ET 1st, `3` = ET 2nd, `4` = Penalties).
---@field timeScaleFactor number Float multiplier governing match clock speed relative to real-time duration.
---@field engineClockState integer Game engine clock state (`1` = clock running, `0` = stopped/paused).
---Tracks match lifecycle phases, period flags, timers, and menu states using a finite-state transition machine in PES 6.
local MatchStateReader = {}
MatchStateReader.__index = MatchStateReader

setmetatable(MatchStateReader, { __index = Data })

---@enum MatchPhase
MatchStateReader.Phases = {
    PRE_MATCH                          = "PRE_MATCH",
    MATCH_START                        = "MATCH_START",

    FIRST_HALF_START                   = "FIRST_HALF_START",
    FIRST_HALF_IN_PROGRESS             = "FIRST_HALF_IN_PROGRESS",
    FIRST_HALF_END                     = "FIRST_HALF_END",
    FIRST_HALF_INTERVAL                = "FIRST_HALF_INTERVAL",

    SECOND_HALF_START                  = "SECOND_HALF_START",
    SECOND_HALF_IN_PROGRESS            = "SECOND_HALF_IN_PROGRESS",
    SECOND_HALF_END                    = "SECOND_HALF_END",
    SECOND_HALF_INTERVAL               = "SECOND_HALF_INTERVAL",

    EXTRA_TIME_FIRST_HALF_START        = "EXTRA_TIME_FIRST_HALF_START",
    EXTRA_TIME_FIRST_HALF_IN_PROGRESS  = "EXTRA_TIME_FIRST_HALF_IN_PROGRESS",
    EXTRA_TIME_FIRST_HALF_END          = "EXTRA_TIME_FIRST_HALF_END",
    EXTRA_TIME_FIRST_HALF_INTERVAL     = "EXTRA_TIME_FIRST_HALF_INTERVAL",

    EXTRA_TIME_SECOND_HALF_START       = "EXTRA_TIME_SECOND_HALF_START",
    EXTRA_TIME_SECOND_HALF_IN_PROGRESS = "EXTRA_TIME_SECOND_HALF_IN_PROGRESS",
    EXTRA_TIME_SECOND_HALF_END         = "EXTRA_TIME_SECOND_HALF_END",
    EXTRA_TIME_SECOND_HALF_INTERVAL    = "EXTRA_TIME_SECOND_HALF_INTERVAL",

    PENALTY_SHOOTOUT_START             = "PENALTY_SHOOTOUT_START",
    PENALTY_SHOOTOUT_IN_PROGRESS       = "PENALTY_SHOOTOUT_IN_PROGRESS",
    PENALTY_SHOOTOUT_END               = "PENALTY_SHOOTOUT_END",

    FULL_TIME                          = "FULL_TIME",
    POST_MATCH                         = "POST_MATCH",
    MATCH_PAUSED                       = "MATCH_PAUSED"
}

MatchStateReader.phase = MatchStateReader.Phases.PRE_MATCH
MatchStateReader.isMatchActive = false
MatchStateReader.isInterval = false

---Reads the pre-match formation menu state (`pes6.exe+A8634C`).
---@return integer
function MatchStateReader:getPreMatchMenuState()
    return readByte("pes6.exe+A8634C")
end

---Reads the current elapsed match timer in engine ticks (`pes6.exe+37E098C`).
---@return integer
function MatchStateReader:getMatchTimer()
    return readInteger("pes6.exe+37E098C")
end

---Reads whether the game is currently inside a match session (`pes6.exe+36635CC`).
---@return integer
function MatchStateReader:getInMatch()
    return readByte("pes6.exe+36635CC")
end

---Reads the current period index (`pes6.exe+37E148D`).
---@return integer
function MatchStateReader:getPeriodIndicator()
    return readByte("pes6.exe+37E148D")
end

---Reads the float time scale factor governing match clock speed (`pes6.exe+37E147C`).
---@return number
function MatchStateReader:getTimeScaleFactor()
    return readFloat("pes6.exe+37E147C")
end

---Reads the engine clock running state (`pes6.exe+C104F4`).
---@return integer
function MatchStateReader:getEngineClockState()
    return readByte("pes6.exe+C104F4")
end

---Reads the first-half end flag (`pes6.exe+3689F3F`).
---@return integer
function MatchStateReader:getFirstHalfEnd()
    return readByte("pes6.exe+3689F3F")
end

---Reads the second-half end flag (`pes6.exe+3689F40`).
---@return integer
function MatchStateReader:getSecondHalfEnd()
    return readByte("pes6.exe+3689F40")
end

---Reads the extra-time first-half end flag (`pes6.exe+3689F41`).
---@return integer
function MatchStateReader:getExtraTimeFirstHalfEnd()
    return readByte("pes6.exe+3689F41")
end

---Reads the extra-time second-half end flag (`pes6.exe+3689F42`).
---@return integer
function MatchStateReader:getExtraTimeSecondHalfEnd()
    return readByte("pes6.exe+3689F42")
end

---Reads the penalty shootout end flag (`pes6.exe+3689F43`).
---@return integer
function MatchStateReader:getPenaltyShootoutEnd()
    return readByte("pes6.exe+3689F43")
end

---Reads the full-time match conclusion flag (`pes6.exe+3689F44`).
---@return integer
function MatchStateReader:getFullTime()
    return readByte("pes6.exe+3689F44")
end

---Reads the interval/halftime menu state byte (`pes6.exe+CCF404`).
---@return integer
function MatchStateReader:getIntervalMenuState()
    return readByte("pes6.exe+CCF404")
end

---Checks whether the match clock is actively ticking and within valid match duration bounds.
---@return boolean
function MatchStateReader:isMatchActiveForKickoff()
    if self.engineClockState ~= 1 then
        return false
    end

    if not self.timeScaleFactor or self.timeScaleFactor == 0 or not self.matchTimer then
        return false
    end

    local totalMatchDuration = 162000 / self.timeScaleFactor
    return self.matchTimer > 0 and self.matchTimer < totalMatchDuration
end

---Derives a numeric interval index (`0`–`5`) from the current period end flags.
---@return integer
function MatchStateReader:getMatchInterval()
    if self.fullTime == 1 then
        return 4
    end

    if self.firstHalfEnd == 1 then
        return 0
    end

    if self.secondHalfEnd == 1 then
        return 1
    end

    if self.extraTimeFirstHalfEnd == 1 then
        return 2
    end

    if self.extraTimeSecondHalfEnd == 1 then
        return 3
    end

    return 5
end

---@see Data.setData
function MatchStateReader:setData()
    self.firstHalfEnd = self:getFirstHalfEnd()
    self.secondHalfEnd = self:getSecondHalfEnd()
    self.extraTimeFirstHalfEnd = self:getExtraTimeFirstHalfEnd()
    self.extraTimeSecondHalfEnd = self:getExtraTimeSecondHalfEnd()
    self.penaltyShootoutEnd = self:getPenaltyShootoutEnd()
    self.fullTime = self:getFullTime()
    self.intervalMenuState = self:getIntervalMenuState()

    self.preMatchMenuState = self:getPreMatchMenuState()
    self.matchTimer = self:getMatchTimer()
    self.matchInterval = self:getMatchInterval()
    self.inMatch = self:getInMatch()
    self.periodIndicator = self:getPeriodIndicator()
    self.timeScaleFactor = self:getTimeScaleFactor()
    self.engineClockState = self:getEngineClockState()

    self.isMatchActive = self:isMatchActiveForKickoff()
    self.isInterval = (self.inMatch == 1 and self.intervalMenuState == 5)

    self:updatePhase()
end

local Phases = MatchStateReader.Phases

local TRANSITIONS = {
    { from = Phases.PRE_MATCH,                          to = Phases.MATCH_START,                        flag = "preMatchMenuState",      val = 1 },

    -- 1st Half
    { from = Phases.FIRST_HALF_START,                   to = Phases.FIRST_HALF_IN_PROGRESS,             active = true },
    { from = Phases.FIRST_HALF_IN_PROGRESS,             to = Phases.FIRST_HALF_END,                     flag = "firstHalfEnd",           val = 1 },
    { from = Phases.FIRST_HALF_END,                     to = Phases.FIRST_HALF_INTERVAL,                interval = true },
    { from = Phases.FIRST_HALF_INTERVAL,                to = Phases.SECOND_HALF_START,                  interval = false,                notFlag = "firstHalfEnd" },

    -- 2nd Half
    { from = Phases.SECOND_HALF_START,                  to = Phases.SECOND_HALF_IN_PROGRESS,            active = true,                   notFlag = "firstHalfEnd" },
    { from = Phases.SECOND_HALF_IN_PROGRESS,            to = Phases.SECOND_HALF_END,                    flag = "secondHalfEnd",          val = 1 },
    { from = Phases.SECOND_HALF_END,                    to = Phases.SECOND_HALF_INTERVAL,               interval = true },
    { from = Phases.SECOND_HALF_INTERVAL,               to = Phases.EXTRA_TIME_FIRST_HALF_START,        interval = false,                notFlag = "secondHalfEnd" },

    -- Extra Time 1st Half
    { from = Phases.EXTRA_TIME_FIRST_HALF_START,        to = Phases.EXTRA_TIME_FIRST_HALF_IN_PROGRESS,  active = true,                   notFlag = "secondHalfEnd" },
    { from = Phases.EXTRA_TIME_FIRST_HALF_IN_PROGRESS,  to = Phases.EXTRA_TIME_FIRST_HALF_END,          flag = "extraTimeFirstHalfEnd",  val = 1 },
    { from = Phases.EXTRA_TIME_FIRST_HALF_END,          to = Phases.EXTRA_TIME_FIRST_HALF_INTERVAL,     interval = true },
    { from = Phases.EXTRA_TIME_FIRST_HALF_INTERVAL,     to = Phases.EXTRA_TIME_SECOND_HALF_START,       interval = false,                notFlag = "extraTimeFirstHalfEnd" },
    -- Extra Time 2nd Half
    { from = Phases.EXTRA_TIME_SECOND_HALF_START,       to = Phases.EXTRA_TIME_SECOND_HALF_IN_PROGRESS, active = true,                   notFlag = "extraTimeFirstHalfEnd" },
    { from = Phases.EXTRA_TIME_SECOND_HALF_IN_PROGRESS, to = Phases.EXTRA_TIME_SECOND_HALF_END,         flag = "extraTimeSecondHalfEnd", val = 1 },
    { from = Phases.EXTRA_TIME_SECOND_HALF_END,         to = Phases.EXTRA_TIME_SECOND_HALF_INTERVAL,    interval = true },
    { from = Phases.EXTRA_TIME_SECOND_HALF_INTERVAL,    to = Phases.PENALTY_SHOOTOUT_START,             interval = false,                notFlag = "extraTimeSecondHalfEnd" },
    -- Penalty Shootout
    { from = Phases.PENALTY_SHOOTOUT_START,             to = Phases.PENALTY_SHOOTOUT_IN_PROGRESS,       active = true,                   notFlag = "extraTimeSecondHalfEnd" },
    { from = Phases.PENALTY_SHOOTOUT_IN_PROGRESS,       to = Phases.PENALTY_SHOOTOUT_END,               flag = "penaltyShootoutEnd",     val = 1 },
}

---Evaluates reset conditions and advances self.phase according to TRANSITIONS.
function MatchStateReader:updatePhase()
    if self:handleMatchReset() then
        return
    end
    -- 1. Only advance from PRE_MATCH to MATCH_START when the pre-match formation menu opens (pes6.exe+A8634C == 1)
    if self.phase == Phases.PRE_MATCH then
        if self.preMatchMenuState == 1 then
            self.phase = Phases.MATCH_START
        end
        return
    end
    -- 2. Once validated in MATCH_START, move to FIRST_HALF_START as soon as the stadium/match loads (inMatch == 1)
    if self.phase == Phases.MATCH_START and self.inMatch == 1 and not self.isMatchActive then
        self.phase = Phases.FIRST_HALF_START
        return
    end
    for _, rule in ipairs(TRANSITIONS) do
        if self.phase == rule.from and self:canTransition(rule) then
            self.phase = rule.to
            return
        end
    end
end

---Resets self.phase back to PRE_MATCH when exiting a match or after full-time concludes.
---@return boolean resetApplied true if a phase reset occurred.
function MatchStateReader:handleMatchReset()
    -- Do not reset back to PRE_MATCH while loading the stadium right after confirming MATCH_START
    local isOutOfMatch = (
        self.inMatch == 0
        and self.periodIndicator == 0
        and self.preMatchMenuState == 0
        and self.phase ~= Phases.MATCH_START
    )
    if isOutOfMatch then
        self.phase = Phases.PRE_MATCH
        return true
    end
    local isLastPhase = (self.phase == Phases.SECOND_HALF_END or
        self.phase == Phases.EXTRA_TIME_SECOND_HALF_END or
        self.phase == Phases.PENALTY_SHOOTOUT_END or
        self.phase == Phases.SECOND_HALF_IN_PROGRESS or
        self.phase == Phases.EXTRA_TIME_SECOND_HALF_IN_PROGRESS or
        self.phase == Phases.PENALTY_SHOOTOUT_IN_PROGRESS)
    if self.fullTime == 1 and isLastPhase then
        self.phase = Phases.PRE_MATCH
        return true
    end
    return false
end

---Evaluates whether all conditions of a given transition rule are satisfied.
---@param rule table Transition rule entry from TRANSITIONS.
---@return boolean allowed true if the transition is permitted.
function MatchStateReader:canTransition(rule)
    if rule.flag and self[rule.flag] ~= rule.val then
        return false
    end
    if rule.notFlag and self[rule.notFlag] == 1 then
        return false
    end
    if rule.interval ~= nil and self.isInterval ~= rule.interval then
        return false
    end
    if rule.active then
        if self.isInterval or not self.isMatchActive then
            return false
        end
    end
    return true
end

---@see Root.getSimpleName
function MatchStateReader:getSimpleName()
    return "MatchStateReader"
end

return MatchStateReader