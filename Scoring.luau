--!strict
-- Ten-pin scoring. A game is a flat list of rolls (pins knocked down by each ball).

local Scoring = {}

-- Where the game stands after these rolls.
-- frame: 1..10, ball: ball number within the frame,
-- freshRack: the next ball is the first one on a newly set rack (so knocking
--   all 10 is a strike; all 10 standing after a miss is NOT a fresh rack),
-- pinsLeft: pins standing for the next ball, over: game finished.
export type Position = { frame: number, ball: number, freshRack: boolean, fullRack: boolean, over: boolean, pinsLeft: number }

function Scoring.position(rolls: { number }): Position
	local frame, ball, left, fresh = 1, 1, 10, true
	local tenth: { number } = {}
	for _, r in rolls do
		if frame < 10 then
			if ball == 1 and r == 10 then
				frame += 1
			elseif ball == 1 then
				ball, left, fresh = 2, 10 - r, false
			else
				frame, ball, left, fresh = frame + 1, 1, 10, true
			end
		else
			table.insert(tenth, r)
			left -= r
			fresh = left <= 0
			if left <= 0 then
				left = 10 -- strike or spare in the 10th: new rack
			end
			ball += 1
		end
	end
	local over = false
	if frame == 10 then
		over = #tenth >= 3 or (#tenth == 2 and tenth[1] + tenth[2] < 10)
	end
	return { frame = frame, ball = ball, freshRack = fresh, fullRack = left == 10, over = over, pinsLeft = left }
end

-- Running total per frame; nil where the frame's bonus isn't known yet.
function Scoring.totals(rolls: { number }): { number? }
	local totals: { number? } = {}
	local i, sum = 1, 0
	for f = 1, 10 do
		local a = rolls[i]
		if a == nil then
			break
		end
		local b, c = rolls[i + 1], rolls[i + 2]
		if f == 10 then
			if b == nil then
				break
			end
			if a == 10 or a + b == 10 then
				if c == nil then
					break
				end
				sum += a + b + c
			else
				sum += a + b
			end
			totals[f] = sum
			break
		end
		if a == 10 then
			if b == nil or c == nil then
				break
			end
			sum += 10 + b + c
			i += 1
		else
			if b == nil then
				break
			end
			if a + b == 10 then
				if c == nil then
					break
				end
				sum += 10 + c
			else
				sum += a + b
			end
			i += 2
		end
		totals[f] = sum
	end
	return totals
end

local function digit(n: number): string
	return if n == 0 then "-" else tostring(n)
end

-- Score-sheet marks per frame: "X" strike, "/" spare, "-" miss.
-- Frames 1-9 have two boxes (a strike is shown in the second), the 10th has three.
function Scoring.marks(rolls: { number }): { { string } }
	local out: { { string } } = {}
	local i = 1
	for f = 1, 10 do
		local a = rolls[i]
		if a == nil then
			break
		end
		if f < 10 then
			if a == 10 then
				out[f] = { "", "X" }
				i += 1
			else
				local b = rolls[i + 1]
				local second = if b == nil then "" elseif a + b == 10 then "/" else digit(b)
				out[f] = { digit(a), second }
				i += 2
			end
		else
			local m: { string } = {}
			local left, fresh = 10, true
			for k = 0, 2 do
				local r = rolls[i + k]
				if r == nil then
					break
				end
				if r == 10 and fresh then
					table.insert(m, "X")
				elseif r == left then
					table.insert(m, "/")
				else
					table.insert(m, digit(r))
				end
				left -= r
				fresh = left <= 0
				if left <= 0 then
					left = 10
				end
			end
			out[f] = m
		end
	end
	return out
end

-- Strikes in a row ending with the last roll (for "더블", "터키" call-outs)
function Scoring.strikeStreak(rolls: { number }): number
	local streak = 0
	for n = 1, #rolls do
		local before = Scoring.position(table.move(rolls, 1, n - 1, 1, {}))
		if rolls[n] == 10 and before.freshRack then
			streak += 1
		else
			streak = 0
		end
	end
	return streak
end

return Scoring
