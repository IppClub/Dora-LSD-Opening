-- Face performance at any point on the cut, with no previous-frame state.
-- Output groups are hero (1), Redwing (8), her live image during memory
-- dissolves (17), and Wuyun (26). Each starts with blink, smile, jaw, soft.
local sin,exp,pi=math.sin,math.exp,math.pi
local function S(a,b,x)
  if x<=a then return 0 end
  if x>=b then return 1 end
  local t=(x-a)/(b-a)
  return t*t*(3-2*t)
end
local function bell(x,m,w) return exp(-(((x-m)/w)^2)) end
local function blink(t,at,duration)
  local p=(t-at)/(duration or .148)
  return S(0,.368,p)*(1-S(.45,1,p))
end
local function lid(rest,close) return rest+(1-rest)*close end

-- Opening the eyes against the light, with a small overshoot.
local function wake(u)
  local close=S(.35,.418,u)*(1-S(.474,.628,u))
  local shock=S(.584,.666,u)*(1-S(.675,.761,u))
  local flutter=.06*S(.406,.439,u)*(1-S(.439,.48,u))
  local rest=1-.851*S(.462,.689,u)-.073*shock+.055*S(.753,.818,u)-.107*S(.839,.947,u)
  return lid(rest,close)-flutter
end

-- Lip openings lead the corresponding breath sounds.
local function exhale(t,start,duration)
  local age=t-start
  return S(-.112,.066,age)*(1-S(.125,duration+.09,age))
end
local function chase(id,t,u)
  local inhale=.5+.5*sin(5.75*t+.31*sin(2.31*t))
  local listen=S(.698,.786,u)-S(.844,.971,u)
  if id==5 then
    if u<.307 then
      local flinch=S(.171,.217,u)*(1-S(.224,.26,u))
      return .041+.959*flinch,.042+.139*S(.194,.302,u)
    end
    local air=t<3 and exhale(t,1.94,.43) or exhale(t,3.32,.48)
    local brace=S(.368,.417,u)-S(.452,.528,u)
    return .083+.879*brace+.106*listen,.176+.094*inhale+.662*air+.093*brace
  elseif id==6 then
    local close=.045+.955*bell(u,.542,.023)+.081*listen
    if u<.532 then
      local hush=S(1.79,1.925,t)
      return close,(.182+.632*exhale(t,.19,.601)+.204*bell(t,1.408,.287))*(1-hush)+.009*hush
    end
    return close,.41-.308*S(.526,.838,u)+.101*inhale
  end
  return .045+.955*S(.648,.698,u)*(1-S(.71,.748,u)),.091+.056*inhale-.08*S(.322,.534,u)
end

-- Look up before releasing smoke, then ease the jaw.
local function alley(t,v)
  local cut,puff=1.78,2.56
  local open=S(cut-.11,cut+.386,t)
  local watch=S(cut+.021,cut+.299,t)
  local release=S(puff-.089,puff+.261,t)
  local ease=S(puff+.405,puff+.765,t)
  v[26]=.94-.86*watch+.064*release+.059*ease
  v[27]=-.18
  v[28]=.068-.057*open+.224*release-.156*ease
end

-- Independent blinking, nod and reply in the same shot.
local function memory(u,v)
  local tease=S(.303,.467,u)
  local laugh=.81*bell(u,.637,.075)+.48*bell(u,.777,.063)
  local smile,reply=S(.394,.61,u),S(.545,.794,u)
  v[1]=.033+.032*tease+.935*S(.681,.76,u)
  v[2]=.313+.355*tease+.303*reply
  v[3]=.023+.075*tease+.172*bell(u,.793,.087)-.074*S(.82,.978,u)
  v[4]=.226
  v[8]=.052+.948*S(.487,.559,u)
  v[9]=.261+.411*smile
  v[10]=.057+.165*smile+.177*laugh-.089*S(.762,.992,u)
  v[11]=1
  v[16]=.045+.366*smile
end

-- The last breath gives way to an alert glance.
local function contact(t)
  local brace=S(.33,.99,t)
  local squint=S(1.95,2.49,t)-S(2.79,3.11,t)
  local close=S(3.018,3.086,t)*(1-S(3.133,3.258,t))
  local breath=S(3.39,4.093,t)-S(4.204,4.831,t)
  local held=sin(3.14*t+.37)*(1-S(2.91,3.39,t))
  local rest=.125+.072*brace+.093*squint+.025*held-.091*S(3.57,4.185,t)
             -.061*S(4.507,4.619,t)+.055*S(4.624,4.912,t)
  return lid(rest,close),.029*(1-brace)+.197*breath
end
local function lift(id,t,u)
  if id==12 then
    local snatch=sin(pi*S(.203,.743,u))
    return 1-S(.568,.629,u)*.92*(1-blink(t,2.71-4/30)),.015+.151*snatch
  elseif id==14 then
    local twos=(math.floor(t*15)+.5)/18
    local pose=u+(twos-u)*(S(.329,.40,u)-S(.704,.817,u))
    local impact=S(.195,.256,u)-S(.305,.526,pose)
    return blink(t,.167),.11+.34*impact-.079*S(.463,.83,pose)
  elseif id==18 then
    local close=S(.562,.712,u)
    return lid(.094*close,blink(t,.91)+blink(t,2.413)),
      (.123*(1-close)+.08*S(.753,.926,u))*(1-S(.732,.901,u))
  elseif id==21 then
    local recoil=sin(pi*S(.13,.609,u))
    local recognise=S(.609,.858,u)
    return lid(.113-.086*recoil+.044*recognise,.52*blink(t,.045,.127)),
      .018+.127*recoil+.056*recognise
  elseif id==23 then
    local focus=S(.482,.743,u)
    return .073+.61*(1-S(.012,.198,u))+.119*focus,.122*(S(.03,.19,u)-S(.212,.448,u))
  elseif id==25 then
    local air=sin(3.14*t+.37)
    local steady=.437*S(.38,1,u)
    return lid(.096+.081*steady+.022*air,blink(t,3.045,.153)),.029+.047*(1-S(.39,.79,u))*(1+air)
  elseif id==26 then
    return contact(t)
  end
  return 0,0
end

-- Cut starts are relative to Depart II, in seconds. Do not snap these to
-- frame boundaries, as the sound cue falls slightly between frames.
local beats={
  {2,2,3.2},{5,12.48,4.266667},{6,16.746667,4},{7,20.746667,2.266667},
  {10,24.613333,3.333333},{11,27.946667,3.733333},{12,31.68,3.2},
  {14,36.08,1.2},{15,37.28,2.053333},{18,41.866667,3.68},
  {21,46.826667,.853333},{22,47.68,2.56},{23,50.24,1.2},
  {25,52.808889,2.133333},{26,54.942222,5.333333}
}
return function(frame,v)
  for i=1,31 do v[i]=0 end
  local time=frame/30-6.2523
  if time<2 then v[1],v[4]=1,.226;return end
  for _,beat in ipairs(beats) do
    local id,start,dur=beat[1],beat[2],beat[3]
    local t=time-start
    if t>=0 and t<dur then
      local u=t/dur
      if id==2 then v[1],v[4]=wake(u),.226
      elseif id<=7 then v[8],v[10]=chase(id,t,u);v[11]=1
      elseif id==10 then alley(t,v)
      elseif id==22 then memory(u,v)
      else
        local slot=8
        if id==21 and dur-t<.108 then
          memory(.019*S(0,.108,dur-t)/2.56,v)
          slot=17
        elseif id==23 and t<.138 then
          memory(1-.021*S(0,.138,t)/2.56,v)
          slot=17
        end
        v[slot],v[slot+2]=lift(id,t,u)
        v[slot+3]=1
      end
      return
    end
  end
end
