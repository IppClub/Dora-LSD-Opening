-- Keep the feet planted while the housing recoils.
local shot=require("Timeline").shot
local sin,cos,pi=math.sin,math.cos,math.pi
local function S(a,b,t)
  local v=math.min(1,math.max(0,(t-a)/(b-a)))
  return v*v*(3-2*v)
end
local function joint(parent,x,y,z,rx,ry,rz)
  local a,b,c,d,e,f=cos(rx or 0),sin(rx or 0),cos(ry or 0),sin(ry or 0),cos(rz or 0),sin(rz or 0)
  local m={c*e,a*f+b*d*e,b*f-a*d*e,0,-c*f,a*e-b*d*f,b*e+a*d*f,0,d,-b*c,a*c,0,x,y,z,1}
  if parent then
    for j=1,16,4 do
      local i,k,l,w=m[j],m[j+1],m[j+2],m[j+3]
      for r=1,3 do m[j+r-1]=parent[r]*i+parent[r+4]*k+parent[r+8]*l+parent[r+12]*w end
    end
  end
  return m
end
local function rgb(v)
  local x=v/255
  return x<.04045 and x/12.92 or ((x+.055)/1.055)^2.4
end
local function matrix(m)
  -- All chassis parts are rigid. The upper 3x3 doubles as the normal matrix.
  return string.pack("<fffffffffffffffffffffffff",m[1],m[2],m[3],m[4],m[5],m[6],m[7],m[8],
    m[9],m[10],m[11],m[12],m[13],m[14],m[15],m[16],m[1],m[2],m[3],m[5],m[6],m[7],m[9],m[10],m[11])
end
local active={[11]=true,[13]=true,[14]=true,[15]=true,[16]=true,[17]=true,[21]=true,[25]=true}
local empty=string.rep("\0",4*(19*25+10))
local cabinetStop=.369
return function(i)
  local id,_,t,duration=shot(i)
  if not active[id] then return empty end
  local u=t/duration
  local x,y,z,yaw=-1.10,0,-2.28,.18
  local pitch,bank,turn,open=0,0,0,0
  local pedal=(id==11 or id==13 or id==14) and .662 or .546
  local power,pupil,accept=.52+.09*cos(t*4),.31,0
  if id==11 or id==25 then
    local wake=S(.582,.897,u)
    if id==25 then x,z=-1.327,-1.973 end
    yaw=id==11 and .163+.178*wake or .46
    pitch=id==11 and .083-.061*wake or .042
    power,pupil,accept=id==11 and .246+.614*wake or .662,.427-.121*wake,id==25 and 1 or 0
  elseif id==13 or id==15 then
    local function check(at) return S(at-.068,at+.04,t)-S(at+.044,at+.218,t) end
    x,z=-.81,-2.78
    if id==13 then
      local rise=S(.012,.421,u)
      y=-.173*(1-rise)+.028*sin(pi*S(.392,.688,u))
      yaw=.236+.364*S(.1,.61,u)-.061*S(.61,1,u)
      pitch,bank=.131*(1-rise)-.044*check(.823),-.117*sin(pi*S(.14,.88,u))
      pupil=.487-.286*(S(.329,.48,u)-.52*S(.571,.867,u))
      power=.126+.63*rise+.31*math.exp(-((t-.827)^2)/.0047)
    else
      local nod=check(.42)+.64*check(.92)
      pitch=.113*nod-.028-.081*(S(.418,.509,u)-S(.521,.651,u))
      bank=.092*(1-S(.392,.707,u))-.045*nod
      yaw,turn=.576-.394*S(.641,.984,u),.43*S(.622,1.04,u)
      accept=S(.413,.49,u)
      power,pupil=.44+.5*accept-.28*nod,.49-.29*accept-.102*nod
    end
  elseif id==14 then
    x,z,yaw=-.955,-1.89,1.03
    local twos=(math.floor(t*15)+.5)/18
    local pose=u+(twos-u)*(S(.329,.40,u)-S(.704,.817,u))
    local hit=S(.195,.256,u)-S(.305,.526,pose)
    pedal=pedal-.022*S(.17,.224,u)-.094*S(.458,.602,u)
    local delay=math.max(0,t-.259)
    local wobble=math.exp(-6.31*delay)*sin(delay*23)
    pitch,bank=-.132*hit-.101*wobble,.051*hit+.081*wobble
    power,pupil=.95-.91*hit,.34+.08*wobble
  elseif id==16 or id==17 then
    x,z,yaw=0,-2.43,0
    turn=id==17 and 1 or .43+.57*S(-.04,cabinetStop,u)
    open=id==17 and 1 or S(.53,.987,u)
    power,pupil,accept=.94,.2,1
  elseif id==21 then x,z=.343,-3.113 end

  local root=joint(nil,x,y,z,0,yaw)
  local bearing=joint(root,0,1.071,0,pitch,0,bank)
  local head=joint(bearing,0,-1.071,0,0,-5*pi/6*turn)
  local rack=joint(head,0,0,0,0,pi)
  local unlock,release=S(0,.11,open),S(.462,.773,t)
  local shutter=joint(rack,0,.705*math.max(0,open-.11)/.89,.016)
  local lock=joint(shutter,0,1.486,.429)
  local wheel=joint(lock,0,0,0,0,0,-.5*pi*math.max(unlock,release))
  local eye=joint(head,0,1.826,.468)
  local function jaw(j)
    local r=id==17 and S(.446+j*.027,.528+j*.027,u) or 0
    return joint(rack,.084+(2*j-1)*(.078+.048*r),1.537,.278,0,0,(2*j-1)*.223*r)
  end
  local function catch(s)
    return joint(rack,s*(.061+.108*unlock),1.109-.017*unlock,.378-.018*unlock)
  end
  local function tint(a,b) return rgb(a)*(1-accept)+rgb(b)*accept end
  local signals=string.pack("<ffffffffff",pupil,power,t,accept,.058+.26*power,.12+.61*power^2,
    .16+.436*sin(pi*release)+.14*unlock,tint(255,40),tint(38,232),tint(61,255))
  return table.concat({matrix(root),matrix(joint(root,.024,.808,pedal)),matrix(head),matrix(rack),
    matrix(shutter),matrix(catch(-1)),matrix(catch(1)),matrix(lock),matrix(wheel),matrix(jaw(0)),matrix(jaw(1)),
    matrix(eye),matrix(joint(eye,0,0,.0193)),matrix(joint(lock,0,0,.047)),matrix(joint(head,0,1.696,.458)),
    matrix(joint(eye,0,0,.029)),matrix(joint(eye,0,0,.031)),matrix(joint(nil,x,.013,z,-pi/2)),matrix(bearing),signals})
end
