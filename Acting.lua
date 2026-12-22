-- All controls use absolute frames so seeking and warmup need no history.
local city = require("City")
local camera = require("ShotCamera")
local performance = require("Performance")
local movement = require("Pose")
local flight = require("Flight")
local cloth = require("Cloth")
local crowd = require("Crowd")
local lens = require("Lens")
local optics = require("Optics")
local robot = require("Robot")
local light = require("Light")
local names = {"hero","man","boy","girl","woman","gymnast","guard","young","adult",
  "run","wuyun","redwing","double","iris","memory"}
local face = {hero=1,redwing=8,overlap=17,wuyun=26}
local channel = {blink=0,smile=1,mouth=2,soft=3,sharp=4}
-- Additive controls, in degrees for pitch/yaw and unit weights for expressions.
-- Example: redwing={yaw={1920,0,1960,5,1995,0},blink={1950,0,1953,1,1956,0}}
local edits = {}
local function sample(keys,f)
  if not keys or f<keys[1] or f>keys[#keys-1] then return 0 end
  local lo,hi=1,#keys//2
  while lo<hi do
    local m=(lo+hi+1)//2
    if keys[2*m-1]<=f then lo=m else hi=m-1 end
  end
  local i=2*lo
  if keys[i-1]==f then return keys[i] end
  return keys[i]+(keys[i+2]-keys[i])*(f-keys[i-1])/(keys[i+1]-keys[i-1])
end
local joints=require("Joints")
local models={"Yulingling","Man","Boy","Girl","Woman","Girl","Man","Boy","Man",
  "Redwing","Wuyun","Redwing","Redwing","Iris","Redwing"}
-- Rig directory, one byte offset from the end of the input per actor.
-- IK targets and bend poles are in the same space as the unposed model.
-- Example: ik={{joint="J_Bip_R_Hand",target={-.32,1.3,.21},
--   pole={-.52,1,-.38},weight={1836,0,1890,.7,1910,0}}}
local function curve(v)
  if type(v)=="table" then return function(f) return sample(v,f) end end
  return v
end
local layer
if next(edits) then
  layer=require("Clip")(edits,names,models,curve)
else
  local directory=string.rep("\0",4*#names)
  layer=function(_,localPose) return directory,localPose end
end
local neutral=string.rep(string.pack("<ffff",1,0,1,0),128*#names)
local controls={}
for i,name in ipairs(names) do
  local e=edits[name]
  if e then
    local function bind(label,keys)
      local id=assert(joints[models[i]][label],label)
      controls[#controls+1]={offset=((i-1)*128+id)*16,keys=keys}
    end
    if e.pitch or e.yaw then bind("J_Bip_C_Head",e) end
    for label,keys in pairs(e.bones or {}) do bind(label,keys) end
  end
end
table.sort(controls,function(a,b) return a.offset<b.offset end)
local function pose(f)
  if #controls==0 then return neutral end
  local out,pos={},0
  for _,c in ipairs(controls) do
    assert(c.offset>=pos,"Duplicate joint control")
    out[#out+1]=neutral:sub(pos+1,c.offset)
    local x=math.rad(sample(c.keys.pitch,f))
    local y=math.rad(sample(c.keys.yaw,f))
    out[#out+1]=string.pack("<ffff",math.cos(x),math.sin(x),math.cos(y),math.sin(y))
    pos=c.offset+16
  end
  out[#out+1]=neutral:sub(pos+1)
  return table.concat(out)
end
local values={}
local fmt="<"..string.rep("f",31)
return function(f)
  local matrices,effects,plane=city(f)
  performance(f,values)
  for name,start in pairs(face) do
    local e=edits[name]
    if e then
      for field,d in pairs(channel) do
        if e[field] then values[start+d]=math.min(1,math.max(0,values[start+d]+sample(e[field],f))) end
      end
    end
  end
  matrices=matrices or camera(f)
  local aircraft=""
  if f>=479 and f<=522 then
    for j=17,192 do matrices[j]=((j-1)%16)%5==0 and 1 or 0 end
    aircraft=flight(f,matrices)
  end
  local mech=robot(f)
  -- Fixed bindings first, then mutually exclusive city/cloth streams.
  -- The engine addresses local joint controls relative to the end.
  return matrices,table.concat({string.pack(fmt,table.unpack(values)),pose(f),
    lens(f),crowd(f),optics(f,plane),mech,light(f,matrices,mech),effects or "",aircraft,cloth(f),layer(f,movement(f))})
end
