-- The scene owns all 3D resources. Only the hand-drawn overlay lives above
-- it in Dora's 2D scene graph. Frame indices are zero-based throughout.
local camera = require("Acting")
local D = require("Dora")
local timeline=require("Timeline")
local marks=timeline.marks
-- Warmup covers one material variant per set, plus shadow, iris and dissolve passes.
local warm={76,248,303,330,432,442,492,499,562,832,964,1003,1026,1138,1234,1278,1421,1554,1593,1615,1639,1836}
local overlayStart,overlayEnd
for j,mark in ipairs(marks) do
  if mark.id==24 then overlayStart,overlayEnd=mark.first,marks[j+1].first end
end
-- Keep the audio clock and cut points unchanged. Hold both ink and scene
-- on the same drawings, then catch up inside this shot. Index by absolute
-- film frame so seeking and reverse playback give the same result.
local exposure={}
local function accent(first,hold,exit)
  local release=first+hold
  for i=first,release-1 do
    exposure[i]=i<first+math.floor(hold*.5) and first or first+1
  end
  for i=release,exit-1 do
    local u=(i-release)/(exit-release)
    exposure[i]=i-math.floor((hold-2)*(1-u)+.5)
  end
end
accent(431,4,442)   -- blast
accent(856,4,878)   -- lock
accent(1277,5,1298) -- kick
accent(1519,5,1546) -- gauntlet

return function(parent, async)
  local generated = require("Character").build() .. require("District").build() .. require("Aircraft").build() .. require("Turbulence")()
  local batch, reason = D.RenderBatch.load("Native/Opening.scene","Native/Programs/",generated)
  assert(batch,reason)
  local count,w,h=batch:info()
  local rate=30
  assert(count==1996 and w*9==h*16 and #marks==24)
  local step=async and 0 or #warm
  local function ready()
    if step==#warm then return true,1 end
    local progress=batch:prepare(8)
    if progress<1 then return false,progress*.6 end
    step=step+1
    batch:submit(warm[step],0,0,camera(warm[step]))
    return false,.6+.4*step/#warm
  end
  local hud = require("HUD")(parent)
  local view, frame, offset, draws
  local function show(i, shift)
    shift=shift or 0
    i=math.min(count-1,math.max(0,math.floor(i)))
    i=exposure[i] or i
    if i==frame and shift==offset then return view.visible and draws or 0 end
    -- Shot 24 is entirely opaque UI. Pre-render the next shot behind
    -- it so its first frame is ready for the cut.
    local hidden=i>=overlayStart and i<overlayEnd
    local target=hidden and overlayEnd or i
    local texture
    if not (view and frame>=overlayStart and frame<overlayEnd and target==overlayEnd and shift==0) then
      texture, draws = batch:submit(target,hidden and 0 or shift,0,camera(target))
    end
    if not view then
      view = D.Sprite(texture)
      view.scaleX,view.scaleY = 1280/w,720/h
      parent:addChild(view)
    end
    view.visible=not hidden
    hud.show(i)
    frame,offset=i,shift
    return hidden and 0 or draws
  end
  local function close()
    if batch then batch:close();batch=nil end
  end
  parent:slot("Cleanup",close)
  return {ready=ready,count=count,rate=rate,marks=marks,show=show,close=close,shot=timeline.shot}
end
