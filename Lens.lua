-- Scene composition, transitions and print stock. All times are shot-local.
local shot=require("Timeline").shot
local function smooth(a,b,t)
  local u=math.min(1,math.max(0,(t-a)/(b-a)))
  return u*u*(3-2*u)
end
local function cue(id,t,duration)
  local function enter(len) return 1-smooth(0,len,t) end
  local function exit(len) return 1-smooth(0,len,duration-t) end
  local push,light,memory,spill,tint=0,1,0,0,0xffffff
  if id==1 then light=1-.96*enter(.44);push=.046*exit(.24)
  elseif id==2 then push=.045*enter(.21)+.087*exit(.19)
  elseif id==3 then spill=.28*exit(.115);tint=0xffa254
  elseif id==4 then spill=.24*enter(.20);tint=0xffb569;light=1-.39*exit(.142)
  elseif id==5 then light=1-.32*enter(.132)
  elseif id==10 then light=1-.71*exit(.20)
  elseif id==11 then light=1-.71*enter(.21)
  elseif id==14 then push=.028*math.exp(-(((t-.259)/.066)^2))
  elseif id==17 then push=.061*exit(.105)
  elseif id==18 then push=.048*enter(.175)
  elseif id==20 then spill=.146*exit(.30);tint=0xfa3217
  elseif id==21 then memory=exit(.108);spill=.30*memory;push=.047*memory
  elseif id==22 then spill=.30*math.max(enter(.141),exit(.157))
  elseif id==23 then memory=enter(.138);spill=.30*memory;push=.058*exit(.118)
  elseif id==25 then light=1-.56*enter(.184);push=.072*exit(.146)
  elseif id==26 then push=.058*enter(.18);spill=.115*enter(.237);tint=0xffebc0 end
  return {push,light,memory,spill},tint
end
local stocks={
  ward={.003,.005,.021,.43,1.01,1.56,1.05,1.12,1.19,1.25,1.12},
  street={.009,.003,.027,.92,.68,1.82,1.18,1.03,.92,1.25,1.135},
  fire={.009,.004,.019,.62,.74,1.36,1.26,1.045,.86,1.18,1.11},
  alley={.002,.010,.015,.38,1.15,1.04,1.38,.932,.72,1.225,1.19},
  bay={.003,.006,.022,.48,.98,1.62,1.13,1.084,1.06,1.24,1.145},
  amber={.043,.021,.054,1.32,.74,1.27,1.26,1.081,.98,1.054,.928},
  aim={.012,.003,.021,.955,.73,1.45,1.164,1.045,.97,1.167,1.122}
}
local exposure={
  [3]={2.907,2.956,1.24,.088,.009,.188,.594,.94},
  [7]={1.522,1.579,1.08,.053,.015,.047,.467,.839},
  [14]={.233,.295,.89,.021,.073,.081,.239,.94},
  [18]={2.510,2.574,.012,.552,1.14,.041,.278,.955}
}
local sweep={[12]={1.03,1.22,1.36,1.61},[14]={.098,.243,.281,.414},
  [17]={.51,.663,.669,.917},[18]={2.39,2.538,2.548,2.704}}
-- Component 16 is the whip blur strength in the grade uniform block.
local materials={}
for id,w in pairs(sweep) do
  materials[id]=require("Cine3D").material({
    {slot=16,keys={{w[1],0},{w[2],1},{w[3],1},{w[4],0}}}
  })
end
local function rgb(c)
  local x=(c&255)/255
  return x<.04045 and x/12.92 or ((x+.055)/1.055)^2.4
end
local fmt="<"..string.rep("f",64)
local values={}
local function grade(id,t,duration,offscreen)
  local fx,tint=cue(id,t,duration)
  local night=id<12 or id==20 or id==25
  local stock=id<3 and "ward" or id<=4 and "street" or id<10 and "fire" or id==10 and "alley"
    or id==22 and "amber" or id==26 and "aim" or "bay"
  local s=stocks[stock]
  local function field(k,x,y,z,w)
    local i=(k-4)*4
    values[i+1],values[i+2],values[i+3],values[i+4]=x,y or 0,z or 0,w or 0
  end
  field(4,s[1],s[2],s[3]);field(5,s[4],s[5],s[6]);field(6,s[7],s[8],s[9])
  field(7,s[10],s[11],id>=3 and id<=10 and .24 or id>=13 and id<=21 and .13 or id==22 and 0 or .043)
  local h=exposure[id]
  local strike=h and smooth(h[1]-.005,h[1],t)*(1-smooth(h[2],h[2]+.005,t)) or 0
  field(8,strike)
  if h then field(9,h[3],h[4],h[5]);field(10,h[6],h[7],h[8],id)
  else field(9,0);field(10,0) end
  local glare=id==22 and .13 or id==10 and .49 or (id<5 or id==25) and .68 or id==26 and .16 or id==23 and .12 or .38
  local blast=id==3 and smooth(2.96,3.057,t) or 0
  local gain=id==3 and (1-.89*strike)*(1-.38*blast) or 1
  field(11,glare*gain);field(12,table.unpack(fx))
  field(13,rgb(tint>>16),rgb(tint>>8),rgb(tint))
  field(14,(id==22 and .79 or night and .862 or 1)*(1-.661*blast))
  field(15,id==2 and smooth(2.946,3.2,t) or 0)
  if id==22 then field(16,1.06,1.109,1.191)
  elseif night then field(16,1.058,1.143,1.216)
  else field(16,1.015,1.051,1.08) end
  field(17,offscreen and -1 or math.floor(t*24))
  field(18,(night and .51 or id==22 and .283 or .27)*gain)
  field(19,(id==22 and .084 or id==10 and .39 or night and .29 or id==26 and .265 or .165)*gain)
  local result=materials[id] and materials[id](t,values) or values
  return string.pack(fmt,table.unpack(result)),fx[3]
end
-- Each entry is a render target, in execution order. A zero rank hides a pass.
local film={2,1,3,4,5,6,7,8,9}
local empty=string.rep("\0",256)
local ranks={}
return function(i)
  local id,_,t,duration=shot(i)
  local main,blend=grade(id,t,duration,false)
  local flash=empty
  for j=1,24 do ranks[j]=0 end
  local rank=0
  local function pass(target)
    rank=rank+1;ranks[target+1]=rank
  end
  if blend>0 then
    local at=id==21 and (1-blend)*.019 or 2.56-(1-blend)*.021
    flash=grade(22,at,2.56,true)
    for _,p in ipairs(film) do pass(p+12) end
    pass(22)
  end
  if id==2 and t/duration>=.575 then pass(10) end
  if id>=11 and id~=22 then pass(11) end
  for _,p in ipairs(film) do pass(p) end
  pass(0)
  return string.pack("<"..string.rep("f",24),table.unpack(ranks))..main..flash
end
