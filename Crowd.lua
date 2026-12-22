-- Independent morph weights for six fleeing citizens and two foreground
-- fighters. The runner who crosses the camera in 05 reuses the boy's slot.
local sin,cos,max=math.sin,math.cos,math.max
local function S(a,b,t)
  if t<=a then return 0 end
  if t>=b then return 1 end
  local x=(t-a)/(b-a)
  return x*x*(3-2*x)
end
local format="<"..string.rep("f",40)
local w={}
local function face(i,blink,open,sharp)
  local k=5*i
  w[k-4],w[k-2],w[k]=blink,open,sharp
end
-- Phase and speed belong to each costume, not draw order.
local avenue={{.71,10.47},{1.26,10.7},{3.18,10.92},{1.75,10.36},{2.12,11.63},{3.731,10.44}}
local paths={{.057,10.96},{2.56,10.17},{1.47,10.56},{4.81,9.46}}
local function sprint(i,t,phase,speed)
  local k=phase+t*speed
  face(i,max(0,cos(k*.48+phase))^85,.47+.191*sin(k+.48),.63)
end
local function vault(t)
  local hit,recoil=S(.21,.515,t),S(.435,.719,t)
  face(5,.7*S(.45,.521,t)*(1-S(.54,.694,t)),.19+.49*hit-.318*recoil,.896)
  face(6,.76*hit*(1-S(.676,.779,t)),.27,.61)
end
-- The younger fighter flinches first, then both follow the beam.
local function duel(t)
  local guard,recoil,punch=S(.048,.346,t),S(.354,.626,t),S(.985,1.233,t)
  local cower=S(1.03,1.132,t)-S(1.153,1.275,t)
  local young,adult=S(1.211,1.317,t),S(1.411,1.517,t)
  local blink=S(1.049,1.086,t)*(1-S(1.104,1.159,t))
  face(7,blink+(1-blink)*(.031+.969*cower),math.min(1,.155+.35*guard+.232*recoil-.519*cower-.22*young),.05)
  blink=S(.27,.307,t)*(1-S(.325,.38,t))
  face(8,blink+(1-blink)*(.107+.062*punch-.115*adult),math.min(1,.439+.523*guard-.25*recoil+.264*punch+.063*sin(16*t)-.464*adult),.391)
end
return function(i)
  for j=1,40 do w[j]=0 end
  local t=i/30
  if i>=303 and i<442 then
    local u=(t-11.4523)/3.28
    t=3.28*(i<344 and .019*S(.575,1,(t-8.2523)/3.2) or u+.019*(1-S(0,.18,u)))
    for j,q in ipairs(avenue) do sprint(j,t,q[1],q[2]) end
  elseif i>=442 and i<514 then
    t=t-14.7323
    for j,q in ipairs(paths) do sprint(j,t,q[1],q[2]) end
    vault(t)
    if t<4*.59 then duel(t) end
  elseif i>=562 and i<690 then
    t=t-18.7323
    if t>.307*4.266667 and t<.52*4.266667 then sprint(3,t,.26,10.52) end
  end
  return string.pack(format,table.unpack(w))
end
