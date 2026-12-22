local art = {
["24-info1"]={632,71,903,102},
["24-info2"]={727,160,1038,228},
["24-info3"]={817,46,1167,66},
["24-logo"]={926,62,1323,88},
["26-gameui1"]={1740,81,2486,116},
["26-gameui2"]={436,130,623,186},
["monitor"]={1280,720,3000,1688},
["bezel"]={1280,720,3000,1688},
["paper"]={1280,721,2998,1688},
["font"]={1800,1300,1800,1300},
}
local D,V=require('Dora'),require('nvg')
local folder='Native/HUD/'
local pi,tau=math.pi,math.pi*2
local ink,red,cream,blue,hot=0xff10162c,0xfffc3448,0xfffff9ec,0xff63fff4,0xffff5b54
local function sat(v) return math.min(1,math.max(0,v)) end
local function S(a,b,u) local x=sat((u-a)/(b-a));return x*x*(3-2*x) end
local function curve(f,k)
  for i=3,#k,2 do
    if f<=k[i] then return k[i-1]+(k[i+1]-k[i-1])*sat((f-k[i-2])/(k[i]-k[i-2])) end
  end
  return k[#k]
end
local function rot(a) V.Rotate(math.deg(a)) end
local function rect(color,x,y,w,h)
  V.BeginPath();V.Rect(x,y,w,h);V.FillColor(color);V.Fill()
end
local function paint(p,x,y,w,h)
  V.BeginPath();V.Rect(x,y,w,h);V.FillPaint(p);V.Fill()
end
local function disk(c,x,y,r)
  V.BeginPath();V.Circle(x,y,r);V.FillColor(c);V.Fill()
end
local function stroke(c,w) V.StrokeColor(c);V.StrokeWidth(w);V.Stroke() end
local function arc(c,r,w,a,len)
  if len and len<=0 then return end
  V.BeginPath()
  if len then V.Arc(0,0,r,a,a+len,'CW') else V.Circle(0,0,r) end
  stroke(c,w)
end
local function poly(c,x,y,...)
  V.BeginPath();V.MoveTo(x,y)
  for i=1,select('#',...),2 do V.LineTo(select(i,...), (select(i+1,...))) end
  V.ClosePath();V.FillColor(c);V.Fill()
end
local function pic(key,x,y,scale,alpha)
  local m=art[key]
  local w,h=m[3]*(scale or 1),m[4]*(scale or 1)
  x,y=x-w/2,y-h/2
  paint(V.ImagePattern(x,y,w,h,0,m.id,alpha or 1),x,y,w,h)
end
local function glyph(u,v,w,h,x,y,s)
  paint(V.ImagePattern(x-u*s,y-v*s,1800*s,1300*s,0,art.font.id,1),x,y,w*s,h*s)
end
local function label(i,x,y,size,n,align)
  local w=n*30.1+4
  glyph(0,i*68,w,68,x-(align or 0)*w*size/50,y-size*1.04,size/50)
end
local function digits(value,x,y,size,row)
  local scale=size/116
  for j=1,3 do
    local n=math.floor(value/10^(3-j))%10
    glyph(n*80,954+row*116,80,116,x+((j-2)*70-40)*scale,y-94*scale,scale)
  end
end
-- Source design units, radians and shot-local time. No tween state survives a seek.
local function aperture(r,phase,amount,fg,accent)
  V.Save();rot(phase)
  for k=1,3 do
    rot(tau/3)
    local a=k==3 and accent or fg
    arc(a,r,r*.044,0,1.584*amount)
    arc(fg,r*.944,r*.007,0,1.76*amount)
    for j=0,2 do arc(a,r,r*.044,(1.635+.074*j)*amount,.042*amount) end
    rect(fg,r*.905,-2,r*.161,4);rect(accent,r*1.056,-5,9,9)
  end
  V.Restore()
end
local function wheel(r,count,w,phase,c)
  V.Save();rot(phase);V.BeginPath()
  for i=0,count-1 do
    V.Rect(r,-w/2,r*(i%12==0 and .066 or i%3==0 and .03 or .012),w)
    rot(tau/count)
  end
  V.FillColor(c);V.Fill();V.Restore()
end
local streams={{-1162,.562},{-1079,0},{-1025,.9},{-966,.349},{1180,.438},{1225,.112},{1298,.663},{924,0},{974,.225},{1029,.787}}
local function recorder(t)
  local u=t/3.2
  local a=1-S(.34,.446,u)
  local f=120*u%60
  local p=curve(math.min(f,60-f),{0,0,5,.104,10,.284,15,.5,20,.716,25,.896,30,1})
  V.GlobalAlpha(a);pic('monitor',0,0)
  V.BeginPath()
  for y=-712+(t*54)%8,599,8 do V.Rect(-830,y,1688,2) end
  V.FillColor(0x09070423);V.Fill()
  V.GlobalAlpha(a*(.04+.18*p))
  paint(V.RadialGradient(-127,-192,45,510,D.Color(0xff916aff),D.Color(0x005433ff)),-830,-715,1688,1315)
  local g=S(.012,.379,u)
  V.GlobalAlpha(a*.61)
  for s=-1,1,2 do
    local x,y=s*(737-463*g),-287+s*(205-119*g)
    V.BeginPath();V.MoveTo(x-57*s,y);V.LineTo(x,y);V.LineTo(x,y-s*31);stroke(0xff89edff,3)
    rect(0xff44ddff,825*s,y,190*s,2);rect(0xff44ddff,1015*s,y-6,12*s,13)
  end
  V.GlobalAlpha(a*.38);rect(0xff53d6ff,-817,381-712*g,1640,2)
  V.GlobalAlpha(a);pic('bezel',0,0);pic('bezel',0,0,1,math.min(1,1.8*p))
  rect(0xff080f2e,-854,631,1692,111);rect(0xffff4954,-828,673,20,20)
  label(0,-772,696,40,20);label(1,808,696,40,34,1)
  V.Save();V.Translate(6,-93)
  local grab,release=S(.016,.239,u),S(.249,.385,u)
  local r=515-grab*175+release*280
  V.GlobalAlpha(a*.75*(1-release))
  aperture(r,-.82+grab*.605+release*.52,1-release,0xff71f6ff,0xffff5e56)
  V.GlobalAlpha(a*.75*(1-release)*.53)
  wheel(r+33,108,3,-grab*.84,0xffadfff5);V.Restore()
  for _,v in ipairs(streams) do
    local k=(u+v[2])%1
    local h,w=236*(1-.769*k),10*(1-.545*k)
    V.GlobalAlpha(a*math.min(1,k*11.2,(1-k)*8.67))
    rect(0xff39ecff,v[1]-w/2,460-894*k-h/2,w,h)
  end
end

local function visor(u)
  local f=200*u
  local release,lock=S(.64,.758,u),S(20,44,f)
  local reading,pin=S(46,108,f),S(108,116,f)
  local peel,out=S(.597,.694,u),S(.653,.757,u)
  local slip=114*(1-S(.191,.264,u))+252*peel^2
  local reticle=curve(f,{20,0,23,1,26,.376,29,1,32,.376,39,1})
  local search=curve(f,{28,0,31,1,34,.188,38,1})
  local telemetry=curve(f,{37,0,39,1,42,.243,45,1})
  local boot=curve(f,{42,0,44,1,47,.341,52,1})
  local zoom=1+.245*release
  V.Scale(zoom,zoom);V.GlobalAlpha(S(17,38,f)*(1-release))
  paint(V.RadialGradient(-6,-10,371,1580,D.Color(0x00151226),D.Color(0xd4060c27)),-1510,-850,3020,1700)
  V.Save();V.Translate(-32+23*release,-4)
  local r=439+137*(1-lock)+221*out
  V.GlobalAlpha(reticle*(1-release))
  arc(0x8ac5fffb,r-38,2);arc(0x8f183151,r+29,2)
  aperture(r,-2.3+lock*.62+.54*u+out*.57,1-.88*out,blue,hot)
  V.GlobalAlpha(search*(1-release)*.79)
  wheel(r+44,132,3,-lock*.36+.21*u,cream)
  for i=0,3 do
    rot(pi/2)
    poly(i%2==1 and cream or blue,r-37,0,r-15,-11,r-15,11)
    rect(cream,r+33,-2,86,4)
  end
  V.GlobalAlpha(telemetry*.955*(1-peel))
  arc(blue,r+79,5,2.4,.04+reading*1.5);arc(blue,r+79,5,-.72,.06+reading*1.64)
  rot(.17+4.2*reading)
  for i=0,1 do arc(cream,r+1,34,i*pi,.058);arc(hot,r+80,7,i*pi,.21) end
  V.Restore()
  V.Save();V.GlobalAlpha(boot*(1-peel));V.Translate(-slip,0)
  for i=0,2 do
    local x=-1332-18*i+S(41,50,f)*33*(1-i/3)-48*(1-S(39+3*i,48+3*i,f))
    V.Save();V.Translate(x,-189+i*105)
    poly(i==0 and blue or 0xc7081126,0,0,349,0,332,73,316,87,-18,87)
    poly(i==0 and cream or 0xffadd3e0,-18,0,-9,0,-27,87,-36,87)
    if i==0 then poly(hot,350,0,395,0,365,87,332,87);poly(ink,273,27,296,44,268,61) end
    rect(i==0 and ink or cream,91,22,3,45)
    label(11+i,14,59,41,10);V.Restore()
  end
  pic('26-gameui1',-133.89,-713.45+30*slip/114,.947,1-release)
  pic('26-gameui2',985.61,680.55+slip,.93,1-release)
  V.Restore()
  local a=telemetry*(1-S(.593,.669,u))
  V.GlobalAlpha(a);V.Translate(slip,0)
  V.BeginPath();V.MoveTo(419,-228);V.LineTo(613,-228);V.LineTo(746,-361);V.LineTo(886,-361);stroke(blue,3)
  rect(cream,608,-234,12,12)
  poly(0xdb080f25,859,-479,1366,-479,1366,-338,1343,-312,859,-312)
  poly(hot,859,-479,988,-479,972,-455,859,-455)
  label(6,886,-384,49,12);label(7,886,-338,27,21)
  for i=0,23 do
    rect(i<math.floor(24*reading+.5) and (pin>.75 and hot or blue) or 0x60f2ffff,859+i*20.3,-287,14,i%6==0 and 29 or 17)
  end
  V.GlobalAlpha(a*.93)
  label(8,859,-193,35,7);digits(math.floor(reading*100+.5),1290,-193,35,2)
  glyph(800,1186,80,114,1321,-221,35/116)
  label(9,859,-132,27,20);label(10,859,-96,27,15)
end
local function shutter(u,close)
  local open=S(-.012,.15,u)
  if open>=1 and close==0 then return end
  local x,r=1-open,1760*open*(1-close)
  V.Translate(-74*x,28*x)
  V.BeginPath();V.Rect(-1610,-986,3220,1972)
  if r>0 then V.Circle(0,0,r);V.PathWinding('Hole') end
  V.FillPaint(V.RadialGradient(0,0,0,1550,D.Color(x>0 and 0xffc64a27 or 0xff202238),D.Color(0xff0a0c18)))
  V.Fill()
  V.Save();rot(r*.00074)
  for j=1,12 do
    rot(tau/12);V.BeginPath();V.MoveTo(r,0);V.QuadTo(r+521,419,r+1826,217)
    V.LineTo(r+1826,977);V.QuadTo(r+498,664,r,0)
    V.FillPaint(V.LinearGradient(0,0,0,95,D.Color(0x7507060f),D.Color(0x0e554d9e)));V.Fill()
    V.BeginPath();V.MoveTo(r,0);V.QuadTo(r+521,419,r+1826,217);stroke(0x3b7a7ea6,3)
  end
  V.Restore()
  arc(0xfff8c891,r+3,5);arc(0xff855361,r+17,3);arc(0x708b928e,r+38,1.7)
  if close>.77 then
    V.GlobalAlpha(S(.77,.997,close))
    for s=-1,1,2 do
      paint(V.LinearGradient(0,0,10*s,0,D.Color(0xedffc587),D.Color(0x3cff764e)),0,-900,10*s,1800)
      paint(V.LinearGradient(10*s,0,91*s,0,D.Color(0x3cff764e),D.Color(0x00c94317)),10*s,-900,81*s,1800)
    end
  end
end
local function loading(u)
  local spin,close=S(.035,.787,u),S(.799,.992,u)
  pic('paper',0,0)
  local scale=(1.17-.17*S(0,.298,u)+.14*close)*(1-close*.19)
  V.Save();V.Scale(scale,scale)
  V.Save();rot(-.72+.38*spin)
  for j=0,16 do
    local k=j*pi/17
    V.Save();rot(.2*math.sin(k*2+2*u));V.BeginPath()
    V.Ellipse(0,0,446,446*math.abs(math.cos(k+u*.97)))
    V.GlobalAlpha(.11+.09*math.sin(2*k));stroke(0xff4a5b63,2);V.Restore()
  end
  V.Restore()
  arc(ink,449,3);arc(ink,489,3);arc(0xff59666e,537,1.2)
  arc(0x66788584,553,1);arc(0x55224364,328,1.5)
  V.Save();rot(-.36*spin)
  for i=0,159 do
    rot(tau/160)
    local major=i%10==0
    rect(major and ink or 0xff505766,-1.5,503,major and 4 or 2,major and 25 or i%5==0 and 14 or 10)
    if i%20==0 then disk(ink,0,553,7) end
  end
  V.Restore()
  disk(0xfffff9ee,0,0,333)
  local a=spin*tau-pi/2
  arc(red,466,41,-pi/2,spin*tau);arc(0xfffffef7,483,7,a-.08,.08);arc(0xff02b8b4,452,6,a,.54)
  aperture(402,-1.65+spin*1.82,S(.062,.354,u),ink,red)
  wheel(351,132,3,.44-spin*1.46,ink)
  for i=0,2 do V.Save();rot(2.094*i+u*.73);poly(ink,336,0,350,-9,350,9);V.Restore() end
  V.GlobalAlpha(S(.036,.249,u)*(1-S(.86,.954,u)))
  local kick=S(.758,.799,u)
  local row=kick>.6 and 1 or 0
  V.Save();V.SkewX(-10);digits(math.floor(100*spin+.5),-3,56,239,row)
  glyph(800,954+row*116,80,116,222,1,62/116);V.Restore()
  poly(kick>.8 and ink or red,-189,102,204,102,185,162,-208,162)
  label(kick>.8 and 3 or 2,0,147,42,kick>.8 and 6 or 7,.5)
  for i=0,2 do
    local x=-99+i*62+((i+spin*3)%3)*4
    poly(i<=math.floor(3*spin) and red or ink,x,-207,x+48,-207,x+36,-180,x-12,-180)
  end
  V.Restore()
  local gate=S(.055,.204,u)*(1-S(.787,.924,u))
  V.GlobalAlpha(gate)
  for s=-1,1,2 do
    V.Save();V.Scale(s,s);V.Translate(911+245*(1-gate),-664)
    poly(ink,0,0,581,0,581,94,360,94,330,64,-35,64)
    for i=0,4 do local x=-65-i*47;poly(red,x,0,x+31,0,x-4,64,x-35,64) end
    V.Restore()
  end
  label(5,1362,-610,39,14,1);label(4,-1362,636,39,13)
  local tx=1-S(.017,.208,u)
  V.GlobalAlpha(S(.096,.175,u)*(1-S(.788,.872,u)))
  pic('24-info2',-937.89-44*tx,-383.5,.684)
  pic('24-info1',960.61+22*tx,442.5,.74)
  pic('24-logo',-781.39,730.5,.85);pic('24-info3',835.61,730.5,.9)
  V.GlobalAlpha(1)
  for s=-1,1,2 do
    V.Save();V.Scale(s,s)
    rect(ink,1302,572,39,39);rect(ink,710,590,551,3);rect(ink,1231-517*spin,582,31,18)
    rect(ink,579,-1,787,2)
    V.BeginPath()
    for j=0,61 do local h=j%10==0 and 27 or 11;V.Rect(708+10*j,-h,2,h*2) end
    V.FillColor(ink);V.Fill();disk(ink,579,0,6);rect(red,707+605*spin,-23,6,46)
    V.Restore()
  end
  shutter(u,close)
end
-- The brush track contains only cubic paths and transforms projected from
-- the original animated joints, indexed by exposure for deterministic seeks.
local brush=D.Content:load(folder..'Brush.bin')
local paths={}
local pos=1
while pos<=#brush do
  local frame,len,start=string.unpack('<I2I4',brush,pos)
  paths[frame]={start,start+len}
  pos=start+len
end
local calls={V.Save,V.Restore,V.Translate,rot,V.Scale,V.BeginPath,V.ClosePath,V.MoveTo,V.LineTo,V.QuadTo,V.BezierTo}
local function drawInk(p)
  local i=p[1]
  while i<p[2] do
    local op=brush:byte(i);i=i+1
    local a,b,c,d,e,f
    if op==12 then
      a,i=string.unpack('<I4',brush,i);V.FillColor(a);V.Fill()
    elseif op==13 then
      a,b,i=string.unpack('<I4f',brush,i);stroke(a,b)
    elseif op==11 then
      a,b,c,d,e,f,i=string.unpack('<ffffff',brush,i);V.BezierTo(a,b,c,d,e,f)
    elseif op==10 then
      a,b,c,d,i=string.unpack('<ffff',brush,i);V.QuadTo(a,b,c,d)
    elseif op==4 then
      a,i=string.unpack('<f',brush,i);rot(a)
    elseif op==3 or op==5 or op==8 or op==9 then
      a,b,i=string.unpack('<ff',brush,i);calls[op](a,b)
    else calls[op]() end
  end
end
local function scan(t,before,after,color)
  local pulse=1-S(0,t<0 and before or after,math.abs(t))
  if pulse==0 then return end
  local y=(t<0 and -1 or 1)*(1-pulse)*710
  V.GlobalAlpha(pulse)
  for s=-1,1,2 do
    paint(V.LinearGradient(0,y,0,y+s*415,D.Color(0x4a000000+color),D.Color(color)),-960,y,1920,s*415)
    paint(V.LinearGradient(0,y,0,y+s*10,D.Color(0x30000000+color),D.Color(color)),-960,y,1920,s*10)
  end
end
local function draw(i)
  local t=i/30-6.2523
  if paths[i] then V.Scale(2/3,2/3);drawInk(paths[i]);return end
  V.Translate(640,360)
  V.Save()
  if i>=248 and i<=290 then V.Scale(1280/3000,1280/3000);recorder(t-2)
  elseif i>=1731 and i<=1771 then V.Scale(1280/2998,1280/2998);loading((t-51.44)/1.368889)
  elseif i>=1850 and i<=1956 then V.Scale(720/1646,720/1646);visor((t-54.942222)/5.333334)
  end
  V.Restore()
  V.Scale(2/3,2/3)
  if i<=253 then scan(t-2,.124,.168,0x78d8ff)
  elseif i<=1735 then scan(t-51.44,.088,.152,0xfffcd2)
  elseif i<=1771 then V.GlobalAlpha(.46*(1-S(0,.151,52.808889-t)));rect(0xff0a101c,-960,-540,1920,1080)
  elseif i>=1990 then V.GlobalAlpha(S(0,.149,t-60.275556+.223));rect(0xff000000,-960,-540,1920,1080) end
end
return function(parent)
  local node=D.VGNode(1280,720,1,1)
  node.surface.blendFunc=D.BlendFunc('One','InvSrcAlpha')
  parent:addChild(node,3)
  node.visible=false
  local ids={}
  node:render(function()
    for key,m in pairs(art) do ids[key]=V.CreateImage(m[1],m[2],folder..key..'.webp',{}) end
  end)
  local function show(i)
    node.visible=paths[i]~=nil or i>=245 and i<=290 or i>=1729 and i<=1771 or i>=1850 and i<=1956 or i>=1990
    if node.visible then
      node:render(function()
        for k,v in pairs(ids) do art[k].id=v end
        V.Save();draw(i);V.Restore()
      end)
    end
  end
  return {show=show,clear=function() node.visible=false end}
end
