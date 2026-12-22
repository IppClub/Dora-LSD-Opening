-- One mixed stream drives camera, animation, HUD and effects in seconds.
-- The source clock stays aligned through stalls, pauses and arbitrary seeks.
local D = require('Dora')
local score = {duration = 1996 / 30}
local source
local cursor, running = 0, false

local function release()
  if source then
    source:stop()
    source:removeFromParent()
    source = nil
  end
  running = false
end

function score.now()
  if not running then return cursor end
  if not source.playing then
    -- The audio backend resets its cursor to zero on natural completion.
    cursor = score.duration
    release()
  else
    cursor = math.min(score.duration, math.max(cursor, source.currentTime))
  end
  return cursor
end

function score.pause()
  if running then
    source.paused = true
    score.now()
    running = false
  end
  return cursor
end

function score.play(t)
  if t == nil then t = score.now() end
  t = math.max(0, math.min(score.duration, t))
  if t == score.duration then
    release()
    cursor = t
    return true
  end
  if source and source.playing and cursor == t then
    source.paused = false
    running = true
    return true
  end
  -- A fresh voice on a jump keeps pre-seek Vorbis blocks out of the mix.
  release()
  cursor = t
  local voice = D.AudioSource('Native/Score.ogg', false)
  if not voice then return false end
  voice:addTo(D.Director.postNode)
  voice:slot('Cleanup', function()
    voice:stop()
    if source == voice then source, running = nil, false end
  end)
  source = voice
  if t > 0 then voice.volume = 0 end
  if not voice:playBackground() then release(); return false end
  if t > 0 then
    voice:seek(t)
    voice.volume = 1
  end
  running = true
  return true
end

function score.stop()
  release()
  cursor = 0
end

return score
