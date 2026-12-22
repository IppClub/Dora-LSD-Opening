-- World-space stage lighting. Each source is authored as sRGB and converted
-- to linear irradiance before interpolation.
-- Adjust the gains here without rebuilding a scene or changing its materials.
local gains = {key=1,fill=1,edge=1,sky=1,practicals=1,fog=1,shadow=.88}
local shot=require("Timeline").shot
local sin,cos,pi,exp=math.sin,math.cos,math.pi,math.exp
local function S(a,b,t)
  if t<=a then return 0 end
  if t>=b then return 1 end
  local x=(t-a)/(b-a)
  return x*x*(3-2*x)
end
local function mix(a,b,t) return a+(b-a)*t end
local function bell(x,c,w) return exp(-((x-c)/w)^2) end
local function linear(x)
  x=x/255
  if x<=.04045 then return x/12.92 end
  return ((x+.055)/1.055)^2.4
end
local palette=setmetatable({},{__index=function(p,c)
  local rgb={linear(c//65536),linear(c//256%256),linear(c%256)}
  p[c]=rgb
  return rgb
end})
local function rgb(offset,color,gain,other,weight)
  local a=palette[color]
  if other then
    local b=palette[other]
    for j=1,3 do offset[j]=mix(a[j],b[j],weight)*gain end
  else
    for j=1,3 do offset[j]=a[j]*gain end
  end
end
-- Four directional lights, five local lights, hemisphere, shadow and fog.
local values,channels={},{}
local format="<"..string.rep("f",82)
local view
local function color(n,c,g,b,w)
  rgb(channels,c,g,b,w)
  values[n+1],values[n+2],values[n+3]=channels[1],channels[2],channels[3]
end
local function transform(n,x,y,z,w)
  local m=view
  for j=1,3 do values[n+j]=m[j]*x+m[4+j]*y+m[8+j]*z+m[12+j]*w end
end
local function sun(n,x,y,z,c,g,b,w)
  local offset=6*(n-1)
  local r=math.sqrt(x*x+y*y+z*z)
  transform(offset,x/r,y/r,z/r,0)
  color(offset+3,c,g*(n==1 and gains.key or n==2 and gains.fill or gains.edge),b,w)
end
local function lamp(n,x,y,z,c,g,reach,decay,b,w)
  local offset=24+8*(n-1)
  transform(offset,x,y,z,1)
  color(offset+3,c,g*gains.practicals,b,w)
  values[offset+7],values[offset+8]=reach,decay
end
local function sky(c,d,g,up)
  if up then transform(64,0,1,0,0) end
  color(67,c,g*gains.sky)
  color(70,d,g*gains.sky)
end
local function fog(c,d)
  color(77,c,1)
  values[81]=d*gains.fog
end
local function pod(l,x,y,z,c,g,reach,decay,b,w)
  local v=y*sin(-.73)+z*cos(-.73)
  lamp(l,x*cos(-.086)+v*sin(-.086),.94+y*cos(-.73)-z*sin(-.73),
    v*cos(-.086)-x*sin(-.086),c,g,reach,decay,b,w)
end
local pulse={0,.104,.284,.5,.716,.896,1}
local function portraitKey(first,w)
  sun(first,-1.68,1.16,1.62,0xffe5da,.962-.343*w)
  sun(first+1,2,.3,1.28,0xc4c7ff,.208)
end
local function clinic(id,u,t)
  if id==1 then
    u=((t-6.2523)*1.25/(95/30))%1
    local p=.36+.64*S(0,1,math.abs(2*u-1))
    local k,g,w=.84,.32+.57*p,.02
    if t<4.7523 then
      local transfer,release=S(.57,1.33,t),S(1.59,3.08,t)
      k=k*(.145+.585*transfer+.27*release)
      g=g*(.027+.138*transfer+.835*release)
      w=.005+.042*transfer-.027*release
    else
      local align=S(.355,1,.066*S(4.7523,6.6123,t)+.934*S(6.1023,8.2523,t))
      g=g*(1-.69*align)
      w=w+.028*align
    end
    sky(0xd3d5ff,0x695489,.095)
    sun(1,-1,2,1,0xb1dfff,k)
    sun(2,2,.3,.3,0xc4c7ff,.093)
    lamp(1,0,1.68,.18,0x9ee4ee,g,1.75,1.42)
    pod(2,-.104,.545,.244,0xffcbae,w,.48,1.4)
    -- Side bounce comes from the two neighbouring capsules.
    pod(3,.091,.511,.159,0x6c7dff,.077,.416,1.1)
    pod(4,-.134,.626,.105,0x90afea,.074,.595,1.13)
    for j=1,3 do
      values[40+j]=values[40+j]+1.055*view[j]
      values[48+j]=values[48+j]+2.11*view[j]
    end
    fog(0x08071b,.131)
  else
    local f=(120*u)%60
    f=math.min(f,60-f)/5
    local j=math.min(5,math.floor(f))
    local p=mix(pulse[j+1],pulse[j+2],f-j)
    local w=S(.33,.49,u)
    local glint=S(.575,.93,u)
    local hit=S(.67,.737,u)*(1-S(.746,.82,u))
    sky(0xd3d5ff,0x695489,.31-.12*w)
    portraitKey(1,w)
    lamp(1,0,1.68,.18,0x654ffa,mix(.094+.128*p,.035,w),1.75,1.42)
    pod(2,-.104+.231*w,.545-.002*w,.244-.038*w,0xffcbae,mix(.063+.046*p,.016+.073*glint+.018*hit,w),.48,1.4,0xff9548,w)
    pod(3,-.213,.51,.129,0x6c7dff,mix(.139,.06-.016*glint,w),.416,1.1)
    pod(4,.186,.492,-.039,0x8cb4ff,mix(.196+.122*p,.058,w),.595,1.13)
    fog(0x08071b,.03)
  end
end
local function city(id,u,t)
  local function ambient(g) sky(0xb9cdef,0x75626d,g) end
  local flicker=1+.116*sin(21*t)+.087*sin(14*t+.4)+.072*sin(33*t+.9)
  fog(0x151327,.042)
  if id==3 then
    local push=.47*u+.53*S(-.03,1.019,u)
    local boom=.25*bell(u,.07,.044)+.64*bell(u,.259,.046)+.41*bell(u,.4,.043)+.68*bell(u,.664,.046)+2.9*bell(u,.93,.067)
    local gain=.627+.212*flicker+.578*boom*(1-.81*S(.896,.962,u))
    ambient(.47)
    sun(1,1,4,-2,0x658dd7,.865,0xffca84,.34*S(.352,.45,u)*(1-S(.538,.642,u)))
    lamp(1,-3,7,-6,0xff8b3e,489*gain,45,2)
    lamp(2,7-7.3*push,9-6.4*push,-7,0xffa947,173*gain,45,2)
    fog(0x151327,.0115-.0051*push)
  elseif id==4 then
    local a=S(.313,.775,u)
    ambient(.894-.712*a)
    sun(1,-.37,.87,.65,0xffe1bb,1.63,0x244c83,a)
    lamp(1,.4,1.62,-2.24,0xff9a2e,61*flicker*(1-a),45,2)
    lamp(2,-2.347,2.47,-2.73,0xff5c22,59*flicker*(1-a),45,2)
    local weight=S(1.16,1.53,t)*(1-S(2.21,2.54,t))
    -- Place the practical at the intersection of the rotating rescue
    -- craft's search cone and the offset street plane. Hold its last
    -- position after the sweep even when seeking out of order.
    local x,y,z=0,0,0
    if t>1.16 then
      local at=math.min(t,518/30-14.7323)
      local pitch,yaw,bank=.189-.27*S(.474,.589,at/4),pi+.081,.117
      local lx,lz=.62*1.0192,-.54*.98
      local tx,ty=lx*cos(bank)-lz*sin(bank),lx*sin(bank)+lz*cos(bank)
      local sx=cos(yaw)*tx-18.17*(at-2.097)
      local sy=sin(pitch)*sin(yaw)*tx+cos(pitch)*ty+6.68
      local sz=-cos(pitch)*sin(yaw)*tx+sin(pitch)*ty-.827
      local r=2.75/(sy-.012)
      x,y,z=.74+5.73*(1.413-at),2.762,-.59-.61*(at-1.51)
      x,z=mix(x,sx,r),mix(z,sz,r)+.84
    end
    lamp(3,x,y,z,0x97dfff,12*weight,5.8,2)
    fog(0x151327,mix(.079,.008,a))
  elseif id==5 and u<.307 then
    ambient(.34)
    sun(1,.94,.84,1,0x8fbfff,.695,0xffbf8f,S(.12,.279,u))
    lamp(1,.14,1.467,.28,0xffa574,.033*S(.122,.242,u),45,2)
    lamp(2,-.61,1.48,.27,0x5eabff,.691,45,2)
  elseif id<=6 then
    local age=t-(t<3 and 1.94 or 3.32)
    local breath=S(-.112,.066,age)*(1-S(.125,t<3 and .52 or .57,age))
    local g=id==5 and .84*(1-S(.503,.874,u))+.12*breath or .86*bell(u,.483,.166)
    ambient(.419)
    if id==6 and u>=.532 then sun(1,-2,2,3,0x8eacdf,.753)
    else sun(1,-2,2,3,0xa6ccff,.753,0xffddbc,g) end
    lamp(1,.42,1.7,-.46,0xff9438,(.356+g*1.45)*flicker,45,2)
    lamp(2,-.64,1.42,.67,0xff895e,(.082+.974*g)*flicker,45,2)
  elseif id==7 then
    if u>=.553 and u<.813 then
      ambient(.46)
      sun(1,.5,1.1,2,0xc6dafa,.862)
      lamp(1,.716,1.051,-.134,0xff491c,.012+.052*bell(u,.69,.112),45,2)
      lamp(2,.621,1.283,-.146,0x88aeff,.055,45,2)
    else
      local wash=bell(u,.367,.113)
      ambient(.408)
      sun(1,.5,.9,2,0xc6dafa,.669)
      lamp(1,.832,1.48,.016,0xff9947,(.83-.6*S(.816,1.011,u))*flicker,45,2)
      lamp(2,-.493+.321*wash,1.63+.277*wash,-.086,0x76b5ff,.47+.9*wash,45,2)
    end
  elseif id==9 then
    local dead=S(.657,.764,u)
    ambient(.354)
    sun(1,.28,1.06,.618,0xe1b383,.714,0x718bac,dead)
    lamp(1,-.249,1.179,-.063,0xff9753,(.11+.46*(1-S(.008,.229,u))+.106*bell(u,.512,.043))*flicker*(1-.963*dead),45,2)
    lamp(2,-.657+.382*S(.326,.503,u),1.152+.028*S(.014,.643,u),-.049,0x89bdf7,.128-.089*dead,45,2)
  else
    local cast=S(.027,.386,u)
    ambient(.47+.34*cast)
    sun(1,-.71,1.45,2.6,0x718bac,.665+.105*cast,0xbfcde2,cast)
    lamp(1,.81,1.887,-.16,0xff3924,1.18*cast,45,2)
    lamp(2,-.198,1.31,-.76,0xff7136,.26*flicker*cast,45,2)
    local open=S(1.67,2.166,t)
    local scale=.924/360*(1+.407/4.32)
    lamp(3,-165.16*scale-.051-.093*S(.37,1.52,t),1.497-98.06*scale,-.303,0x9bc5ea,.004+.018*S(.06,1.62,t),.658,2)
    lamp(4,.036,1.82,.278,0x65a8cb,.154+.073*open+.009*sin(2.3*t),1.05,2)
    lamp(5,0,0,0,0xff5d18,.002+.008*S(1.14,1.628,t)-.007*open,.313,1.76)
    fog(0x151327,.009)
  end
end
-- Each Robot block contains a column-major transform then its normal matrix.
local function joint(mech,index)
  return string.unpack("<fff",mech,1+4*(25*index+12))
end
local function academy(id,u,t,mech)
  local outside=id==11 or id==20 or id==25
  local kx,ky,kz,kc,k=-2,4,3,0xffefde,outside and .46 or 1.59
  local fx,fy,fz,fc,g=3,1,-3,0x99b5ff,outside and .37 or .71
  local x,y,z,c,p=0,2.6,outside and -2.132 or -1.9,outside and 0xcdddff or 0xfff3db,outside and 18.2 or 1.76
  local a,b,d,h,w=-1.8,1.78,-.54,0xff311f,0
  local ambience,skyColor,beacon,arm=1.22,0xfff6ee,0,0
  local kw,hw,kt,ht
  fog(0x292432,outside and .047 or .023)
  if id==11 then
    local gap=S(.108,.706,u)
    ambience,beacon=.641,10.39-5.15*gap
    x,y,z,c,p=-.16,2.68,-1.56,0xfff2df,3.7+16.9*gap-4.1*S(.738,.965,u)
    a,b,d,h,w=-.517,1.496,.25,0xff9753,2.01*gap
  elseif id==12 then
    local open,reveal=S(.568,.629,u),S(.333,.596,u)
    local snatch,rim=sin(pi*S(.203,.743,u)),S(.465,.57,u)-S(.591,.755,u)
    ambience,p=.602+.195*open,1.14
    kx,ky,kz,kc,k=-3.82,2.347,1.92,0xffe4cd,.82+.824*reveal
    fx,fy,fz,fc,g=2.007,2.64,-3.112,0x849eff,.887+.496*reveal
    a,b,d,h,w=.52-1.73*u,1.81,-2.515,0xff813e,.16+.431*snatch+.34*open+.94*rim
  elseif id==13 or id==15 then
    kx,ky,kz,k=-2.47,3.279,.418,1.35
    c=0x84baff
    local ex,ey,ez=joint(mech,11)
    a,b,d=ex+.249,ey-.109,ez+.314
    if id==13 then
      ambience,w=.798,.091+.23*S(.012,.421,u)+.28*exp(-(t-.827)^2/.0047)
    else
      ambience,w=.647,.198+.104*sin(14*t)
      hw,ht=0x53cbff,S(.413,.49,u)
    end
  elseif id==14 then
    local flash=exp(-(t-.259)^2/.0014)
    kx,ky,kz,k=1.25,4.31,2.91,1.68+.91*flash
    ambience,p=.925,1.16
    a,b,d,h,w=-.389,.927,-1.226,0xff9b47,.087+1.784*flash
  elseif id==16 or id==17 then
    local phase=id==16 and (u-1)*1.111 or u
    local grip,reveal=S(.365,.56,phase),S(-.423,-.031,phase)
    local take,grasp=S(.536,.734,phase),S(-.11,.454,phase)-S(.516,.74,phase)
    local latch=S(-.954,-.622,phase)-S(-.54,-.364,phase)
    local catch=S(.516,.594,phase)-S(.624,.737,phase)
    kx,ky,kz,kc=-2,3.1,1.6,0xffdab5
    ambience,g=.869,1.083
    x,y,z,c,p=-.219+.356*grasp+.49*take,2.09,-2.237,0x9ecaff,.736+.713*reveal+.354*grip
    a,b,d,hw,ht=-.23+.43*reveal,1.316,-1.702,0x519cff,reveal
    w=.095*latch+.078*grip+.025*reveal+.058*grasp+.162*catch
    if id==17 then
      local unlock=S(.363,.459,u)-S(.503,.64,u)
      a,b,d,h,hw,ht=.132+.172*take,1.431,-1.719+.18*take,0x54caff,0xffb54f,catch*(1-unlock)
      local jx,jy,jz=joint(mech,9)
      a,b,d=mix(a,jx+.03,.85*unlock),mix(b,jy+.028,.85*unlock),mix(d,jz+.113,.85*unlock)
      w=w+.081*unlock
    end
  elseif id==18 then
    local kick=sin(pi*S(.64,.745,u))
    arm=.058*S(.311,.56,u)+.089*kick+.036*sin(pi*S(.332,.532,u))
    ambience,p=.94,.78-.239*(S(.439,.766,u)-S(.78,.926,u))
    kx,ky,kz,kc,k=-2.45,2.28,2.8,0xffe4cd,.986+.329*S(.753,.926,u)
    fc,g=0x668bff,1.23
    h,w=0x41d7ff,.086*S(.461,.53,u)+.157*kick
  elseif id==20 then
    local alarm=S(.49,.89,u)
    a,b,d,w=-8.42+8.821*alarm,1.071,1.344,19.3*alarm
    k,ambience,beacon=.347,.409,11.9-5.6*alarm
    fog(0x25304b,.065)
  elseif id==21 or id==23 then
    skyColor,fc=0xfbe2e5,0x978cff
    w=(.56+.41*sin(8*t))*2.74
    if id==21 then
      a,b,d,w=-1.13+.66*S(.086,.538,u),1.817,-2.788,w*.51
      ambience,arm=.611,.087
      kx,ky,kz,kc,k=-3.89,1.74,1.273,0xffdec0,1.38
      fx,fy,fz,g=1.905,2.061,-2.17,1.63
    else
      a,b,d,w=-1.34,1.936,-3.133,w*(.58+.52*S(.275,.871,u))
      kx,ky,kz,kc,k=-1.97,1.86,4.37,0xffe1bd,1.64
      kw,kt=0xb7d7ff,S(.482,.743,u)
      ambience,g=.858,1.17+.227*kt
    end
  elseif id==25 then
    local roll=S(.31,.948,u)
    -- Keep the key near the lens through the door push and into shot 26.
    kx,ky,kz=.68,1.1,4.6
    ambience,beacon=.641,7.219
    kc,k,g=0xffd8ba,.57+.65*roll,.47+.711*roll
    x,y,z,c,p=-.312,2.68,-1.88,0xffdbac,15.6-12.074*roll
    a,b,d,h,w=-.721,1.421,.776,0xff5934,2.218*(1-roll)
    fog(0x292432,.039-.009*roll)
  elseif id==26 then
    local soften=S(3.57,4.185,t)
    local breath=S(3.39,4.093,t)-S(4.204,4.831,t)
    local glass=S(.49,.88,t)*(1-S(3.413,4.04,t))
    ambience=.86+.06*soften
    kx,ky,kz,kc,k=2.18,1.85,3.72,0xffeee0,1.27+.31*breath
    fx,fy,fz,fc,g=-3,1.3,-2,0x9ebaff,1.28
    a,b,d,h,w=-.364,1.581,-.093,0x48caff,.21*glass*(.92+.08*sin(5*t))
    x,y,z,c,p=.338,1.648,-1.307,0xffb677,1.074+.23*soften
  end
  -- Portrait light: lift the shadow side with a warm bounce, keeping
  -- the blue rim and the change of key during the final breath.
  local portrait=0
  if id==25 or id==26 then portrait=1
  elseif id==18 then portrait=S(.14,.39,u)
  elseif id==21 or id==23 then portrait=.85
  elseif id==12 then portrait=S(.35,.68,u) end
  if portrait>0 and id<25 then
    kz=kz+1.15*portrait
    k=k*(1-.16*portrait)
    ambience=ambience+.13*portrait
  end
  sky(skyColor,0xb69096,ambience,true)
  sun(1,kx,ky,kz,kc,k,kw,kt)
  sun(2,fx,fy,fz,fc,g)
  lamp(1,0,3.15,1.12,0x217aff,beacon,6,1.5)
  lamp(2,x,y,z,c,p,5,1.6)
  lamp(3,a,b,d,h,w,4,1.4,hw,ht)
  lamp(4,0,0,0,0x408bff,arm,.848,1.35)
  values[74],values[75],values[76],values[77]=gains.shadow*(1-.68*portrait),-.00023,.012,3
end
return function(i,m,mech)
  if not m then return string.rep("\0",328) end
  view=m
  for j=1,82 do values[j]=0 end
  local id,_,t,duration=shot(i)
  local u=t/duration
  if i<303 then clinic(id,u,t)
  elseif i<1026 then
    if i<344 then id,u=3,.019*S(.575,1,u)
    elseif id==3 then u=u+.019*(1-S(0,.18,u)) end
    city(id,u,id==3 and u*3.28 or t)
    -- During the iris dissolve the street uses slot 1, the face uses 3–4.
    if m.clinic then
      view=m.clinic
      portraitKey(3,1)
      view=m
    end
  elseif i>=1615 and i<1699 then
    if id==21 then u=.019*S(0,.108,duration-t)/2.56
    elseif id==23 then u=1-.021*S(0,.138,t)/2.56 end
    sky(0xf0eafd,0xffddd3,.79,true)
    sun(1,-.42,2.45,3.4,0xffebd2,.79)
    sun(2,1.14,.6,-2.9,0x8faaff,1.02)
    sun(3,-.27,1,-2.4,0xffbd74,1.81)
    sun(4,2,.69,2.2,0xffcdab,.383+.127*bell(u,.677,.172))
  else academy(id,u,t,mech or require("Robot")(i)) end
  return string.pack(format,table.unpack(values))
end
