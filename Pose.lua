-- Local joint controls, evaluated from source cues rather than played from
-- a matrix track. Parent composition and skinning remain in RenderBatch.
local rig=require("PoseRig")
local sin,cos,pi=math.sin,math.cos,math.pi
local function S(a,b,t)
  if t<=a then return 0 end
  if t>=b then return 1 end
  local q=(t-a)/(b-a)
  return q*q*(3-2*q)
end
local function bell(t,m,w) return math.exp(-(((t-m)/w)^2)) end

-- Interpolate the source GLB rotation clip, then layer the actor's intent.
local function clip(keys,t)
  local lo,hi=1,#keys//5
  t=t%keys[#keys-4]
  while hi-lo>1 do
    local m=(hi+lo)//2
    if keys[5*m-4]>t then hi=m else lo=m end
  end
  local a,x,y,z,w,b,X,Y,Z,W=table.unpack(keys,lo*5-4,lo*5+5)
  local f=(t-a)/(b-a)
  local dot=x*X+y*Y+z*Z+w*W
  if dot<0 then dot,X,Y,Z,W=-dot,-X,-Y,-Z,-W end
  local p,q=1-f,f
  if dot<.9999999 then
    local th=math.acos(dot)
    p,q=sin(th*p)/sin(th),sin(th*q)/sin(th)
  end
  x,y,z,w=x*p+X*q,y*p+Y*q,z*p+Z*q,w*p+W*q
  return math.atan(2*(x*w-y*z),1-2*(x*x+y*y)),math.asin(2*(x*z+y*w)),
    math.atan(2*(w*z-x*y),1-2*(y*y+z*z))
end
local fmt="<ffffffffffffffff"
local offsets,out={},{}
local blank=string.rep("\0",64)
for _,id in ipairs({6,41,74,60,91,105,106,148,159,182,213,218}) do
  offsets[id]=#out
  for j=1,#rig[id] do out[#out+1]=blank end
end
local function turn(id,j,x,y,z,yxz,tx,ty,tz)
  local a,b,c,d,e,f=cos(x),sin(x),cos(y),sin(y),cos(z),sin(z)
  local A,B,C,D,E,F,G,H,I
  if yxz then
    A,B,C=c*e+d*b*f,-c*f+d*b*e,d*a
    D,E,F=a*f,a*e,-b
    G,H,I=-d*e+c*b*f,d*f+c*b*e,c*a
  else
    A,B,C=c*e,-c*f,d
    D,E,F=a*f+b*d*e,a*e-b*d*f,-b*c
    G,H,I=b*f-a*d*e,b*e+a*d*f,a*c
  end
  local u,v,w=table.unpack(rig[id][j])
  out[offsets[id]+j]=string.pack(fmt,A,D,G,0,B,E,H,0,C,F,I,0,
    (tx or u)-A*u-B*v-C*w,(ty or v)-D*u-E*v-F*w,(tz or w)-G*u-H*v-I*w,1)
end

local function mul(a,b,c,d,x,y,z,w)
  return a*w+d*x+b*z-c*y,b*w+d*y+c*x-a*z,c*w+d*z+a*y-b*x,d*w-a*x-b*y-c*z
end
local function quat(id,j,x,y,z,w)
  turn(id,j,math.atan(2*(x*w-y*z),1-2*(x*x+y*y)),math.asin(math.max(-1,math.min(1,2*(x*z+y*w)))),
    math.atan(2*(w*z-x*y),1-2*(y*y+z*z)))
end
-- The forearm and palm targets are absolute, so subtract the
-- parent orientation to avoid double bends during the inhale.
local function clasp(i,side,breath,grip)
  local function reach(x,y,z)
    local w=math.sqrt(x*x+y*y+z*z)+x*side
    local h=math.sqrt(y*y+z*z+w*w)
    return 0,-side*z/h,side*y/h,w/h
  end
  local j=30+i*3
  local a,b,c,d=reach(side*.098,-.214,.044)
  local x,y,z,w=reach(-side*(.144+.01*side),.07+side*.007,.117+.014*breath-side*.016)
  quat(6,j,a,b,c,d)
  quat(6,j+1,mul(-a,-b,-c,d,x,y,z,w))
  local angle=(i==0 and -.254+grip*.074 or .104-grip*.042)*.5
  local roll=(i==1 and -.128-.136*grip or .038)*.5
  local s=math.sqrt(.5)
  quat(6,j+2,mul(-x,-y,-z,w,mul(0,0,sin(angle),cos(angle),mul(0,sin(roll),0,cos(roll),0,s,s,0))))
end
local function clinic(t)
  local close=t>=2
  local u=close and (t-2)/3.2 or (t*1.25/(95/30))%1
  local cycle=u*2*pi-.43
  local breath=sin(cycle)+.145*sin(2*cycle-1.18)
  local grip=close and S(.14,.37,u)*(1-S(.42,.84,u)) or 0
  local wake=close and S(.462,.689,u) or 0
  local shock=close and S(.584,.666,u)*(1-S(.675,.761,u)) or 0
  turn(6,1,.069+.04*breath-.097*wake,.075-.144*wake+.009*shock,-.068+.063*grip+.094*wake)
  local seek,settle,fix=S(.611,.642,u),S(.697,.727,u),S(.819,.856,u)
  for i=0,1 do
    local side=1-2*i
    clasp(i,side,breath,grip)
    turn(6,2+i,close and .019-.024*seek+.013*settle-.01*fix or 0,
      close and -.069+.132*seek-.073*settle+.012*fix or 0,0)
    for r=0,11 do
      local j,d=r%3,r//3
      local z=-side*(.037+.101*j+.012*d+grip*(.082+.031*j))
      local y=j==0 and side*(1.5-d)*(.023-.014*grip) or 0
      turn(6,4+i*12+r,0,y,z)
    end
    turn(6,28+i,0,side*(.47+.11*grip),0)
  end
end
local avenue={{41,.71,10.47,1},{74,1.26,10.7,-1},{60,3.18,10.92,-1},{91,1.75,10.36,1},{105,2.12,11.63,1},{106,3.731,10.44,-1}}
local street={{41,.057,10.96,1},{74,2.56,10.17,-1},{60,1.47,10.56,1},{91,4.81,9.46,-1}}
-- Rotate the real bind axis onto the requested
-- direction. Elbow targets are specified relative to the shoulder frame.
local function aim(id,j,x,y,z)
  local p,q=rig[id][j],rig[id][j+1]
  local a,b,c=q[1]-p[1],q[2]-p[2],q[3]-p[3]
  local u,v,w=b*z-c*y,c*x-a*z,a*y-b*x
  local h=math.sqrt((a*a+b*b+c*c)*(x*x+y*y+z*z))+a*x+b*y+c*z
  if h<1e-12 then u,v,w,h=-b,a,0,0 end
  local scale=1/math.sqrt(u*u+v*v+w*w+h*h)
  u,v,w,h=u*scale,v*scale,w*scale,h*scale
  turn(id,j,math.atan(2*(u*h-v*w),1-2*(u*u+v*v)),math.asin(2*(u*w+v*h)),
    math.atan(2*(h*w-u*v),1-2*(v*v+w*w)))
  return u,v,w,h
end
local function arms(id,j,a,b,c,x,y,z)
  local u,v,w,h=aim(id,j,a,b,c)
  local i,k,l=2*(v*z-w*y),2*(w*x-u*z),2*(u*y-v*x)
  aim(id,j+1,x-h*i+v*l-w*k,y-h*k+w*i-u*l,z-h*l+u*k-v*i)
end
local function base(keys,j,t)
  if not keys[j] then return 0,0,0 end
  return clip(keys[j],t)
end
local function hand(id,j,d,keys,t,grip)
  turn(id,j+7,.04,-.065*d,-.061*d)
  for r=8,10 do turn(id,j+r,base(keys,j+r,t)) end
  for r=11,22 do
    local x,y=base(keys,j+r,t)
    turn(id,j+r,x,y,-d*grip*(r%3==0 and 1.31 or .94))
  end
end
local function runLimbs(id,k)
  local keys=rig.Sprint
  local t=k/(2*pi)*keys[5][#keys[5]-4]
  turn(id,5,clip(keys[5],t))
  local model=id==105 and 74 or id==106 and 41 or id
  local track=rig.Stride[model]
  local step=(t%rig.Hips[#rig.Hips-4])*30
  local index=math.floor(step)
  local mix=step-index
  local a,b,c,d,e,f=table.unpack(track,index*3+1,index*3+6)
  local _,yaw,roll=clip(rig.Hips,t)
  turn(id,52,.17+.042*sin(k*2),yaw,roll,false,a+(d-a)*mix,b+(e-b)*mix,c+(f-c)*mix)
  local secondary=rig.Secondary[model]
  if secondary then for j=1,#secondary do turn(id,j+52,clip(secondary[j],t)) end end
  for i=0,1 do
    local d,j=1-2*i,6+23*i
    local hip,y,z=clip(keys[j],t)
    turn(id,j,hip,y,z)
    local knee,y1,z1=clip(keys[j+1],t)
    turn(id,j+1,knee,y1,z1)
    local shin=hip+knee+.17+.042*sin(k*2)
    local _,yf,zf=clip(keys[j+2],t)
    turn(id,j+2,(-shin+.047+.92*S(.138,1.58,shin))*.794,yf,zf)
    turn(id,j+3,clip(keys[j+3],t))
    turn(id,j+4,clip(keys[j+4],t))
    local opposite=clip(keys[35-j],t)
    local swing=math.max(-1,math.min(1,(hip-opposite)*.75))
    arms(id,j+5,.198*d,-.903,.96*swing+.29,.059*d,.77*swing+.073,.94)
    hand(id,j,d,keys,t,.819)
  end
end
local function vault(id,t,hit,recoil)
  local gymnast=id==105
  local keys,pose=rig.Vault[id],gymnast and .4 or .69
  local arc=sin(pi*math.max(0,math.min(1,(t+.027)/1.192)))
  turn(id,5,base(keys,5,pose))
  if gymnast then turn(id,52,.038,.02,0) else turn(id,52,.052,-.082,.027) end
  for j=53,#rig[id] do turn(id,j,base(keys,j,pose)) end
  for i=0,1 do
    local d,j=1-2*i,6+23*i
    turn(id,j+3,0,0,0)
    turn(id,j+4,base(keys,j+4,pose))
    if gymnast then
      turn(id,j,-(i==1 and 1.69 or .786)*arc-.173*hit,.022*d,.061*d)
      turn(id,j+1,(i==1 and 2.29 or 1.71)*arc+.148,0,0)
      turn(id,j+2,.496*arc,0,0)
      arms(id,j+5,.237*d,-.857,-.37-.239*d+.103*hit,-.139*d,.457+.397*d,.88+.15*d)
    else
      turn(id,j,-.351+.301*d-.1*hit,.023*d,.196*d)
      turn(id,j+1,.558-.196*d+.059*hit,0,0)
      turn(id,j+2,-.18-.107*d,0,0)
      arms(id,j+5,.528*d,-.972,.311+.06*hit+.21*d,-.431*d,.443+.256*d+.415*recoil,.966-.508*hit)
    end
    hand(id,j,d,keys,pose,gymnast and .942 or .882)
  end
end
local function sprint(id,t,p,h,look)
  local k=p+t*h
  runLimbs(id,k)
  turn(id,1,-.342+.043*sin(2*k-.25),look+.089*cos(k),.058*sin(k+.6))
  turn(id,2,.063,.093*cos(k),.037*sin(k))
  turn(id,3,.14,.097*sin(k),.037*sin(k))
  turn(id,4,.111,-.143*sin(k),0)
end
local function crowd(f,t)
  if f<442 then
    local u=(t-5.2)/3.28
    t=3.28*(f<344 and .019*S(.575,1,(t-2)/3.2) or u+.019*(1-S(0,.18,u)))
    for _,q in ipairs(avenue) do sprint(q[1],t,q[2],q[3],.173*sin(t*5+q[2])) end
  elseif f<514 then
    t=t-8.48
    for _,q in ipairs(street) do sprint(q[1],t,q[2],q[3],-q[4]*.279*cos(t*3.14+q[2])) end
    local hit,recoil,landing=S(.21,.515,t),S(.435,.719,t),S(.704,1.393,t)
    vault(105,t,hit,recoil)
    vault(106,t,hit,recoil)
    turn(105,1,-.249+.106*hit,-.137-.056*recoil,-.074)
    turn(105,2,.179,.166,.029)
    turn(105,3,.214+.112*hit-.127*recoil,-.000397051,-.000002069)
    turn(105,4,.089,0,.000083194)
    turn(106,1,.129+.197*hit-.52*recoil+.41*landing,.142,.057)
    turn(106,2,.163-.312*recoil,0,.004033117)
    turn(106,3,.051-.175*recoil+.084*landing,.007699277,.000068216)
    turn(106,4,.047-.107*hit,0,-.001613243)
  else sprint(60,t-12.48,.26,10.52,-.34) end
end
-- The same Idle/Jog/Walk layers drive both escape and elevator, with
-- shot-specific torso accents and delayed silk/hair follow-through.
local function redBody(actor,id,t,u,flight)
  local walking=id==12
  local keys=flight and rig.Jog or walking and rig.Walk or rig.Idle
  local at=actor==148 and t*(flight and .923 or .77) or t+(walking and .18 or .82)
  turn(actor,2,clip(keys[2],at))
  turn(actor,3,clip(keys[3],at))
  turn(actor,5,clip(keys[5],at))
  local x,y,z=clip(keys[4],at)
  if actor==148 then
    if flight then
      local beat=sin(2*pi*(t-2.02)/.461)
      local brace=S(.368,.417,u)-S(.452,.528,u)
      local listen=S(.698,.786,u)-S(.844,.971,u)
      local age=t-(t<3 and 1.94 or 3.32)
      local exhale=S(-.112,.066,age)*(1-S(.125,t<3 and .52 or .57,age))
      x=x+.101+.027*beat+.056*brace-.055*listen+.041*exhale
      y=y+.089*sin(t*6.811)
    elseif id==6 then
      if u<.532 then x=x+.04-.068*S(.54,.908,t)
      else
        local glance=S(.526,.838,u)
        x=x+.139-.161*glance+.031*(.5+.5*sin(t*5.75+.31*sin(t*2.31)))
        z=z+.141*sin(pi*glance)
      end
    elseif id==7 then
      z=z+.063+.032*sin(t*3.7)-.167*S(.406,.69,u)*(1-S(.765,.926,u))
    end
    for j=6,17 do turn(actor,j,clip(keys[j],at)) end
  else
    x,z=x+.012*sin(t*3.42+.47),z+.011*sin(t*2.53+.34)
    if id==12 then z=z+.037*sin(pi*S(.203,.743,u))
    elseif id==14 then
      local pose=u+((math.floor(t*15)+.5)/18-u)*(S(.329,.40,u)-S(.704,.817,u))
      local kick=S(.058,.218,u)-.093*sin(pi*S(0,.132,u))-.071*S(.291,.459,pose)-.929*S(.463,.83,pose)
      x,y,z=x+.22*kick,y+.11*(1-S(.028,.193,u))-.367*kick,z-.437*kick
    elseif id==15 then
      x=.29-.108*S(0,.54,u)+.164*(.75*S(.358,.5,u)-.50*S(.564,.818,u))
    elseif id==18 then
      y=y-.172-.057*S(.562,.712,u)
      z=z+.047*(S(.017,.089,u)-S(.098,.277,u))
    elseif id==21 or id==23 then
      y=-.119-.188*(id==23 and 1 or S(.086,.538,u))
      x=x+(id==23 and 0 or .05*sin(pi*S(.13,.609,u)))
    elseif id==25 or id==26 then
      local breath=.013*sin(3.14*t+.37)
      if id==26 then
        breath=breath*(1-S(2.91,3.39,t))-.022*(S(3.39,4.093,t)-S(4.204,4.831,t))+.006*S(4.227,4.814,t)
      end
      x,y=x+.041+breath,-.045
    end
    local rush=id==14 and S(.11,.38,u)*(1-S(.43,1,u)) or id==18 and sin(pi*S(.02,.6,u)) or 0
    for i=0,1 do
      local sign,j=1-2*i,6+3*i
      local p,q,r=clip(keys[j],at)
      local a,b,c=clip(keys[j+1],at)
      local l,m,n=clip(keys[j+2],at)
      if id~=11 then
        local phase=t*3.2+sign*.21
        p,r=p+.085*sin(phase)+.27*rush,r+sign*.045+.048*sin(phase-.46)
        c=c+.09*sin(phase-.93)+.18*rush
        l,n=l+.139*sin(phase-.61)+.25*rush,n+.06*cos(phase-.34)+sign*(walking and .245 or .095)
        if walking then
          local v=u-i*.028
          local function whip(d) return S(.447+d,.573+d,v)-1.25*S(.585+d,.748+d,v)+.25*S(.752+d,.914+d,v) end
          l=l+.411+.22*S(.431,.823,u)+.14*sin(pi*S(.203,.743,u))+.098*sin(5.4*t)+.425*whip(0)
          n,p,a=n+sign*.173*whip(.025),p+.199*whip(.044),a+.31*whip(.093)
        end
      end
      turn(actor,j,p,q,r)
      turn(actor,j+1,a,b,c)
      turn(actor,j+2,l,m,n)
    end
  end
  turn(actor,4,x,y,z)
end
local function chase(id,t,u)
  local flight=id==5 and u>=.307
  local x,y,z=clip(flight and rig.RedwingJog or rig.RedwingIdle,t*(flight and .923 or .77))
  if id==7 then
    local notice=S(.277,.339,u)-S(.427,.568,u)
    local echo=S(.825,.876,u)-S(.9,.979,u)
    y=y+.321+.05*sin(t*4)+.323*S(.322,.534,u)-1.281*S(.562,.848,u)
    x=x+.005-.051*sin(t*4.3)+S(.816,1.011,u)*.186+.084*notice
    z=z-.038*notice+.037*echo
  elseif id==6 and u>=.532 then
    local glance=S(.526,.838,u)
    y=y+.009+.963*S(.501,.77,u)
    x=x-.073+.104*sin(pi*glance)
    z=z+.023*glance
  else
    x=x-.089+.023*(.5+.5*sin(t*5.75+.31*sin(t*2.31)))
    if flight then
      local brace=S(.368,.417,u)-S(.452,.528,u)
      local listen=S(.698,.786,u)-S(.844,.971,u)
      local age=t-(t<3 and 1.94 or 3.32)
      local exhale=S(-.112,.066,age)*(1-S(.125,t<3 and .52 or .57,age))
      y=y+.035*sin(6*t)+.086*S(.363,.523,u)
      x=x+.067*brace-.049*listen-.071*exhale
      z=z-.041*brace+.048*listen
    else y=y+(id==5 and .325-.124*S(.079,.221,u) or .006) end
  end
  redBody(148,id,t,u,flight)
  turn(148,1,x,y,z)
end
local function wuyun(t)
  local x,y,z=clip(rig.WuyunIdle,1.84+.49*t)
  local open,watch=S(1.67,2.166,t),S(1.801,2.079,t)
  local release,ease=S(2.471,2.821,t),S(2.965,3.325,t)
  turn(159,1,x+.28-.142*open-.046*release+.019*ease+.013*sin(t*2.28),y-.294+.104*watch+.018*release,z)
end
local function memory(u)
  local wave=sin(4.3*u-.84)
  local tease=S(.303,.467,u)
  local laugh=.81*bell(u,.637,.075)+.48*bell(u,.777,.063)
  local smile,reply=S(.394,.61,u),S(.545,.794,u)
  local settle,ease=S(.762,.992,u),S(.82,.978,u)
  turn(213,1,-.026-.064*tease+.108*bell(u,.793,.087)+.002*ease,
    .346+.046*tease-.179*reply+.032*ease,.057+.015*wave-.055*reply,true)
  turn(218,1,.051-.057*tease-.087*laugh+.10*settle,-.458+.114*smile+.032*settle,.074+.05*wave+.091*reply,true)
end
local beats={{11,27.946667,3.733333},{12,31.68,3.2},{14,36.08,1.2},{15,37.28,2.053333},
  {18,41.866667,3.68},{21,46.826667,.853333},{23,50.24,1.2},{25,52.808889,2.133333},{26,54.942222,5.333333}}
local function lift(id,t,u)
  local x,y,z=clip(id==12 and rig.RedwingWalk or rig.RedwingIdle,t+(id==12 and .18 or .82))
  x=x-.008*sin(t*3.42+.47)
  if id==11 then
    x=x+.144-.224*S(.189,.591,u)
    y=y+.182*S(.375,.707,u)
  elseif id==12 then
    local chin=u+(.647-u)*(S(.591,.632,u)-S(.666,.724,u))
    y=y-.078-.075*S(.431,.823,u)+.127*S(.713,.917,u)
    x=x+.235+.133*sin(pi*S(.203,.743,chin))-.316*S(.397,.719,chin)+.053*S(.839,.984,chin)
  elseif id==14 then
    local pose=u+((math.floor(t*15)+.5)/18-u)*(S(.329,.40,u)-S(.704,.817,u))
    local retract=S(.463,.83,pose)
    local impact=S(.195,.256,u)-S(.305,.526,pose)
    local kick=S(.058,.218,u)-.093*sin(pi*S(0,.132,u))-.071*S(.291,.459,pose)-.929*retract
    x,y=.195+.079*impact-.16*retract,-.21-.234*kick
  elseif id==15 then
    local snap=.75*S(.358,.5,u)-.50*S(.564,.818,u)
    local tremor=.013*sin(t*24)*(S(.354,.449,u)-S(.468,.531,u))
    x,z=-.247+.213*snap+tremor,-.094-.129*snap
  elseif id==18 then
    local close,back=S(.562,.712,u),S(.753,.926,u)
    x=.207+.057*S(.037,.442,u)-.136*close-.081*back+.012*sin(3*t)
    y,z=y+.756-.022*close+.394*back,z+.082*close
  elseif id==21 then
    local recoil,swing=sin(pi*S(.13,.609,u)),S(.086,.538,u)
    y=-.919-.342*S(.086,.657,u)-.027*recoil-.032*(S(.077,.243,u)-S(.243,.621,u))
    x,z=.075-.092*swing-.018*recoil+.028*S(.609,.858,u),.011+.058*swing
  elseif id==23 then
    x,y,z=-.017+.026*S(.21,.448,u)+.03*S(.562,.827,u),-1.261+.045-.047*S(.532,.813,u),.069
  elseif id==25 then
    x,y=.18-.015*u,.028-.044*S(.039,.38,u)
  elseif id==26 then
    local brace=S(.33,.99,t)
    local down=S(2.82,3.16,t)-S(3.615,3.732,t)
    local rise,follow=S(3.751,4.27,t),S(4.624,4.912,t)
    local held=sin(3.14*t+.37)*(1-S(2.91,3.39,t))
    x=.166+.032*brace+.009*held+.018*down-.092*rise+.013*follow
    y=.028-.041*brace+.019*(S(1.426,1.81,t)-S(2,2.43,t))+.024*rise+.016*follow
    z=z+.018*(S(1.95,2.49,t)-S(2.79,3.11,t))-.012*down+.009*rise-.012*follow
  end
  redBody(182,id,t,u,false)
  turn(182,1,x,y,z)
end
return function(f)
  for j=1,#out do out[j]=blank end
  local t=f/30-6.2523
  if f<344 then clinic(t) end
  if f>=303 and f<514 or f>=602 and f<629 then crowd(f,t) end
  if f>=562 and f<690 then chase(5,t-12.48,(t-12.48)/4.266667)
  elseif f>=690 and f<810 then chase(6,t-16.746667,(t-16.746667)/4)
  elseif f>=810 and f<878 then chase(7,t-20.746667,(t-20.746667)/2.266667)
  elseif f>=926 and f<1026 then wuyun(t-24.613333)
  elseif f>=1026 then
    if f>=1615 and f<=1698 then
      if f<1618 then memory(.019*S(0,.108,47.68-t)/2.56)
      elseif f<1695 then memory((t-47.68)/2.56)
      else memory(1-.021*S(0,.138,t-50.24)/2.56) end
    end
    for _,beat in ipairs(beats) do
      local id,start,dur=beat[1],beat[2],beat[3]
      if t>=start and t<start+dur then lift(id,t-start,(t-start)/dur);break end
    end
  end
  return table.concat(out)
end
