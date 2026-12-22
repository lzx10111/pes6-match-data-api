---@diagnostic disable: duplicate-doc-field, duplicate-doc-alias

local Data = require("Data")
local Address = require("Address")

---@alias ShotStep { team: integer, playerId: integer, playerPosition: integer, flag: integer, actionType: integer, startX: number, startY: number, endX: number, endY: number, targetX: number, targetY: number }
---Single touch/action node inside a shot buildup sequence (`32 bytes` per step):
---* `team`: `0` = Home, `1` = Away.
---* `playerId`: Player ID matching `MatchPlayers`.
---* `playerPosition`: `0` = GK (`PT`), `1` = DF (`DE`), `2` = MF (`ME`), `3` = FW (`DL`).
---* `flag`: Contact/dribble state flag.
---* `actionType`: Action code (low pass, shot, loose ball, etc.).
---* `startX`, `startY`, `endX`, `endY`, `targetX`, `targetY`: Pitch float coordinates for the ball trajectory.

---@alias ShotRecord { shooterNodeIndex: integer, assistNodeIndex: integer, homeScore: integer, awayScore: integer, distance: integer, minute: integer, stepsCount: integer, steps: ShotStep[] }
---Detailed shot event record (`12 bytes` header + dynamic `steps` array):
---* `shooterNodeIndex`: 0-based index into `steps` identifying the shooter's action node.
---* `assistNodeIndex`: 0-based index into `steps` identifying the assister's action node.
---* `homeScore`, `awayScore`: Match score at the moment of the shot.
---* `distance`: Shot distance to goal.
---* `minute`: Match minute when the shot occurred.
---* `stepsCount`: Number of buildup nodes in `steps`.
---* `steps`: Ordered list of `ShotStep` nodes leading up to and including the shot.

---@class TeamShotsOnGoal : Data
---@field address Address Memory address wrapper pointing to the shared match shots buffer (`pes6.exe+CD31F4`).
---@field countAddr Address Memory address wrapper pointing to the total match shots counter (`pes6.exe+CD31F0`).
---@field side "home"|"away" Team side identifier used to filter shots belonging to this team.
---@field shots ShotRecord[] Filtered list of shot records taken by the team.
---@field totalShots integer Total number of shots taken by the team (`#self.shots`).
---Filters and decodes play-by-play shot sequences (including buildup passes and ball coordinates) for a single team in PES 6.
local TeamShotsOnGoal = {}
TeamShotsOnGoal.__index = TeamShotsOnGoal

setmetatable(TeamShotsOnGoal, { __index = Data })

local SIDE_TO_TEAM_FLAG = {
    home = 0,
    away = 1
}

---Creates a new `TeamShotsOnGoal` instance.
---@param o? table Optional initial table containing `address`, `countAddr`, and `side`.
---@return TeamShotsOnGoal
function TeamShotsOnGoal:new(o)
    o = o or {}
    setmetatable(o, self)
    return o
end

---@see Data.setData
function TeamShotsOnGoal:setData()
    self.countAddr:refresh()
    self.address:refresh()

    self.shots = self:getShots()
    self.totalShots = #self.shots
end

---@see Root.getSimpleName
function TeamShotsOnGoal:getSimpleName()
    return "TeamShotsOnGoal"
end

---Reads the 32-byte buildup action nodes (`stepsCount` entries) starting at `stepsPtrDec`.
---@param stepsPtrDec integer Decimal memory pointer to the shot's step array.
---@param stepsCount integer Number of buildup steps to read.
---@return ShotStep[] steps Ordered list of buildup nodes.
function TeamShotsOnGoal:buildShotSteps(stepsPtrDec, stepsCount)
    local steps = {}
    local stepsBaseHex = string.format("%X", stepsPtrDec)

    for j = 0, stepsCount - 1 do
        local stepAddr = Address:create(
            stepsBaseHex,
            { 0, 1, 2, 3, 4, 8, 12, 16, 20, 24, 28 },
            { 1, 1, 1, 1, 1, 5, 5, 5, 5, 5, 5 },
            j * 32
        )

        table.insert(steps, {
            team           = stepAddr:readFieldByIndex(1), -- +0x00: 0 = Home, 1 = Away
            playerId       = stepAddr:readFieldByIndex(2), -- +0x01: ID exacto en MatchPlayers (04 = Abidal, 09 = Nasri...)
            playerPosition = stepAddr:readFieldByIndex(3), -- +0x02: 0 = PT, 1 = DE, 2 = ME, 3 = DL
            flag           = stepAddr:readFieldByIndex(4), -- +0x03: Flag de contacto/conducción
            actionType     = stepAddr:readFieldByIndex(5), -- +0x04: Tipo de acción (Pase bajo, Disparo, Balón suelto...)
            startX         = stepAddr:readFieldByIndex(6),
            startY         = stepAddr:readFieldByIndex(7),
            endX           = stepAddr:readFieldByIndex(8),
            endY           = stepAddr:readFieldByIndex(9),
            targetX        = stepAddr:readFieldByIndex(10),
            targetY        = stepAddr:readFieldByIndex(11)
        })
    end

    return steps
end

---Iterates through all recorded match shots and returns only those taken by `self.side`.
---@return ShotRecord[] shotsList Filtered shot records for the team.
function TeamShotsOnGoal:getShots()
    local shotsList = {}
    local targetTeamFlag = SIDE_TO_TEAM_FLAG[self.side] or 0
    local totalMatchShots = self.countAddr:readFieldByIndex(1) or 0

    for i = 0, totalMatchShots - 1 do
        local shotAddr = Address:create(
            self.address.address,
            { 0, 1, 2, 3, 4, 6, 7, 8 },
            { 1, 1, 1, 1, 2, 1, 1, 3 },
            i * 12
        )

        local shotNodeIndex = shotAddr:readFieldByIndex(1) or 0
        local stepsCount    = shotAddr:readFieldByIndex(7) or 0
        local stepsPtrDec   = shotAddr:readFieldByIndex(8) or 0
        local steps         = self:buildShotSteps(stepsPtrDec, stepsCount)

        local shooterNode  = steps[shotNodeIndex + 1]
        local shotTeamFlag = shooterNode and shooterNode.team or 0

        if shotTeamFlag == targetTeamFlag then
            table.insert(shotsList, {
                shooterNodeIndex = shotNodeIndex,
                assistNodeIndex  = shotAddr:readFieldByIndex(2),
                homeScore        = shotAddr:readFieldByIndex(3),
                awayScore        = shotAddr:readFieldByIndex(4),
                distance         = shotAddr:readFieldByIndex(5),
                minute           = shotAddr:readFieldByIndex(6),
                stepsCount       = stepsCount,
                steps            = steps
            })
        end
    end

    return shotsList
end

return TeamShotsOnGoal