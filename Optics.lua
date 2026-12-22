-- Distances to the moving subjects along the camera axis. The seven extra
-- samples are for the independently focused image during the memory dissolve.
local planes=assert(require("Dora").Content:load("Native/Focus.bin"))
assert(#planes==4*(1996+7))
local shot=require("Timeline").shot
local function S(a,b,t)
  local u=math.min(1,math.max(0,(t-a)/(b-a)))
  return u*u*(3-2*u)
end
-- Blur radii in the original 1080-line composition. Front and rear circles
-- of confusion are independent during focus pulls and impact exposures.
local function aperture(id,t,u)
  if id==1 then
    if t<4.7523 then return 2.1+10.9*S(.57,1.33,t),17 end
    local f=.066*S(4.7523,6.6123,t)+.934*S(6.1023,8.2523,t)
    return 13-S(.355,1,f),17
  elseif id==2 then
    local through,rush=S(.304,.536,u),S(.74,1,math.max(0,(u-.43)/.57))
    return 12-through-3*rush,17-4*through-5*rush
  elseif id==3 then
    u=u+.019*(1-S(0,.18,u))
    local intercept=S(.207,.293,u)*(1-S(.334,.423,u))
    local cross=S(.352,.45,u)*(1-S(.538,.642,u))
    return 4.3+5.1*intercept+2*cross,7.3+4.2*S(.52,.8,u)-9.3*S(.9,.939,u)
  elseif id==4 then
    local roof=S(.575,.745,u)
    return 4.7-1.9*roof,10.4-6*roof
  elseif id==5 then
    if u<.307 then return 11.6,14 end
    return 10.8,12
  elseif id==6 then
    if u<.532 then return 11.6,13.5 end
    return 9,11.2
  elseif id==7 then
    if u<.553 then return 10.6,12.3 end
    if u<.813 then return 11,15 end
    return 8.4,11.4
  elseif id==9 then return 12.6,14
  elseif id==10 then
    local follow=S(.91,1.533,t)
    return t<1.78 and 5.5+6*follow or 16,9*follow
  elseif id==11 then return 8+5*S(.57,1.13,u),13
  elseif id==12 then return 12+4*S(.505,1.039,u),12
  elseif id==13 then return 13,11
  elseif id==14 then return 10,8
  elseif id==15 then return 12,14-10*(S(.33,.468,u)-S(.642,.752,u))
  elseif id==16 or id==17 then
    local phase=id==16 and (u-1)*1.111 or u
    return 13+3*S(.536,.734,phase),13
  elseif id==18 then
    local span=1-.967*S(2.505,2.510,t)*(1-S(2.574,2.579,t))
    return 15*span,11*span
  elseif id==20 then return 8,8
  elseif id==21 then return 12,14-4*S(.285,.727,u)
  elseif id==22 then
    if u<.268 then return 13,15 end
    return 9,8,.089
  elseif id==23 then return 15,4
  elseif id==24 then return 0,0
  elseif id==25 then return 8+7*S(.308,.77,u),0
  elseif id==26 then
    local push=.192*S(3.146,4.455,t)+.808*S(3.952,4.765,t)
    return 17.6-2.3*push,10.8+4.8*push
  end
end
local compression={[10]=3.07,[22]=1.98,[23]=1.68,[26]=1.56}
local scale=720/1080
local function focus(index,id,t,u,depth)
  local plane=depth or string.unpack("<f",planes,1+index*4)
  local far,near,tolerance=aperture(id,t,u)
  return string.pack("<fffff",plane,math.min(31,scale*far),math.min(31,scale*near),
    tolerance or .05,compression[id] or 1)
end
-- Horizontal and vertical blur pairs for the narrow and wide highlight lobes.
local bloom=string.pack("<ffffffffffff",3.8/1280,0,.47,0,3.8/720,0,1/91,0,.019,0,1/128,0)
local empty=string.rep("\0",20)
return function(i,depth)
  local id,_,t,duration=shot(i)
  local memory=empty
  if i>=1615 and i<1618 then memory=focus(1996+i-1615,22,0,0)
  elseif i>=1695 and i<1699 then memory=focus(1999+i-1695,22,2.56,1) end
  return focus(i,id,t,t/duration,depth)..memory..bloom
end
