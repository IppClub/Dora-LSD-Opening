-- Indexed topology is shared with the scene.
-- The fuselage's +X axis points toward the nose. Sections are tail to nose.
local pi,cos,sin,abs,sqrt=math.pi,math.cos,math.sin,math.abs,math.sqrt
local pack,unpack=string.pack,table.unpack
local dark,metal,edge=0x142136,0x5d7691,0xb4c7d5
local fleet={
 -- enamel, trim, light, nacelle offset, wingspan, skin / glass / lamp streams
 {0xf3f6ff,0xff6229,0x69eaff,.93,1.59,303,305,304},
 {0x126c8a,0x67ffd1,0x76ffe1,.84,1.79,241,245,243},
 {0xffac27,0x242b4a,0xffbc69,.91,1.23,242,246,244},
 {0xe34a30,0xffefd2,0x80deff,1.03,1.73,362,nil,363}
}
local function quantize(x,s)
 local f=math.floor(x*s)
 local d=x*s-f
 return (f+((d>.5 or d==.5 and f%2==1) and 1 or 0))/s
end
local function q(x,scale)
 return quantize(quantize(x,8192),scale)
end
local function linear(channel)
 local v=(channel&255)/255
 return q(v<.04045 and v*.0773993808 or (v*.9478672986+.0521327014)^2.4,1024)
end
local function add(dst,color,x,y,z,rx,ry,rz)
 x,y,z=x or 0,y or 0,z or 0
 local A,B,C,D,E,F=cos(rx or 0),sin(rx or 0),cos(ry or 0),sin(ry or 0),cos(rz or 0),sin(rz or 0)
 local R,G,H=linear(color>>16),linear(color>>8),linear(color)
 local function rotate(a,b,c)
  b,c=A*b-B*c,B*b+A*c
  a,c=C*a+D*c,C*c-D*a
  return E*a-F*b,F*a+E*b,c
 end
 return function(a,b,c,i,j,k)
  a,b,c=rotate(a,b,c)
  a,b,c=string.unpack("<fff",pack("<fff",a+x,b+y,c+z))
  a,b,c=quantize(a,8192),quantize(b,8192),quantize(c,8192)
  if dst.lamp then
   dst[#dst+1]=pack("<ffffff",a,b,c,R,G,H)
  else
   i,j,k=rotate(i,j,k)
   dst[#dst+1]=pack("<fffffffff",a,b,c,q(q(i,1024),256),q(q(j,1024),256),q(q(k,1024),256),R,G,H)
  end
 end
end
-- Three orthogonal face pairs, each retaining separate edge normals.
local function block(dst,color,x,y,z,l,h,w,rx,ry,rz)
 local v=add(dst,color,x,y,z,rx,ry,rz)
 for s=1,-1,-2 do
  for t=1,-1,-2 do for u=1,-1,-2 do v(s*l/2,t*h/2,s*u*w/2,s,0,0) end end
 end
 for s=1,-1,-2 do
  for t=1,-1,-2 do for u=-1,1,2 do v(u*l/2,s*h/2,-s*t*w/2,0,s,0) end end
 end
 for s=1,-1,-2 do
  for t=1,-1,-2 do for u=-1,1,2 do v(s*u*l/2,t*h/2,s*w/2,0,0,s) end end
 end
end
local function cylinder(dst,color,x,y,z,r,h,axial)
 local v=add(dst,color,x,y,z,0,0,axial and pi/2 or 0)
 for s=1,-1,-2 do
  for j=0,28 do
   local a=j*pi/14
   v(r*sin(a),s*h/2,r*cos(a),sin(a),0,cos(a))
  end
 end
 for s=1,-1,-2 do
  for j=1,28 do v(0,s*h/2,0,0,s,0) end
  for j=0,28 do
   local a=j*pi/14
   v(r*sin(a),s*h/2,r*cos(a),0,s,0)
  end
 end
end
local function lamp(dst,x,y,z)
 local v=add(dst,0xfffbec,x,y,z)
 for j=0,8 do
  local a=j*pi/8
  for k=0,12 do
   local b=k*pi/6
   v(-.104*cos(b)*sin(a),.104*cos(a),.104*sin(a)*sin(b))
  end
 end
end
local function curved(x) return (x<0 and -1 or 1)*abs(x)^.78 end
local function triangle(a,b,c)
 local ax,ay,az=a[1]-b[1],a[2]-b[2],a[3]-b[3]
 local cx,cy,cz=c[1]-b[1],c[2]-b[2],c[3]-b[3]
 local i,j,k=cy*az-cz*ay,cz*ax-cx*az,cx*ay-cy*ax
 a[4],a[5],a[6]=a[4]+i,a[5]+j,a[6]+k
 b[4],b[5],b[6]=b[4]+i,b[5]+j,b[6]+k
 c[4],c[5],c[6]=c[4]+i,c[5]+j,c[6]+k
end
local function shell(v,rows,a,b,n,deform)
 local count=a and n+1 or n
 a,b=a or -pi,b or pi
 local p={}
 for _,r in ipairs(rows) do
  local x,y,h,w=unpack(r)
  for k=0,count-1 do
   local angle=a+(b-a)*k/n
   local u,t,m=x,y+h*curved(cos(angle)),w*curved(sin(angle))
   -- The shared shell grid uses float32 positions before normal calculation.
   u,t,m=string.unpack("<fff",pack("<fff",u,t,m))
   if deform then u,t,m=deform(u,t,m) end
   p[#p+1]={u,t,m,0,0,0}
  end
 end
 for i=2,#rows do
  for j=0,n-1 do
   local k,l=(i-1)*count+1+j,(i-1)*count+1+(j+1)%count
   triangle(p[k-count],p[l-count],p[k])
   triangle(p[l-count],p[l],p[k])
  end
 end
 for _,r in ipairs(p) do
  local x,y,z,i,j,k=unpack(r)
  local len=sqrt(i*i+j*j+k*k)
  if len==0 then len=1 end
  v(x,y,z,i/len,j/len,k/len)
 end
end
local body={{-2.12,.06,0,0},{-2.03,.04,.2,.39},{-1.82,.04,.31,.56},{-1.29,.025,.379,.677},
 {-.52,.01,.419,.718},{.38,0,.422,.716},{.97,-.02,.373,.68},{1.51,-.043,.283,.578},
 {1.89,-.06,.185,.452},{2.13,-.06,.122,.29},{2.22,-.06,.049,.127},{2.24,-.06,0,0}}
local cabin={{-1.47,.29,.025,.121},{-1.24,.345,.129,.348},{-.87,.391,.239,.522},
 {-.43,.412,.283,.566},{.13,.413,.293,.571},{.52,.386,.265,.56},{.94,.323,.184,.537},
 {1.27,.263,.105,.476},{1.59,.161,.051,.383},{1.72,.098,.026,.202}}
local pod={{-1.78,.05,.236,.237},{-1.66,.05,.305,.319},{-1.28,.05,.35,.338},
 {-.65,.05,.367,.339},{-.25,.05,.35,.318},{.32,.034,.297,.289},{.85,.008,.23,.235},
 {1.22,-.033,.172,.167},{1.38,-.05,.103,.112},{1.43,-.05,.002,.006}}
local function ship(id,config,streams)
 local base,trim,light,span,wing,bid,wid,lid=unpack(config,1,8)
 local swift,cab,rescue=id==2,id==3,id==4
 local skin,lit,hood={},{lamp=true},{}
 streams[bid],streams[lid]=skin,lit
 local function box(x,y,z,l,h,w,color,pitch,yaw,dst)
  block(dst or skin,color,x,y,z,l,h,w,0,yaw,pitch)
 end
 shell(add(skin,base),body,nil,nil,24)
 for i,r in ipairs(cabin) do
  local x,y,h,w=unpack(r)
  hood[i]={x*(swift and .79 or cab and 1.05 or 1)+(swift and .24 or 0),y,h*(cab and 1.35 or 1),w}
 end
 if wid then
  streams[wid]={}
  shell(add(streams[wid],0x0a1a32),hood,nil,nil,24)
 end
 for _,j in ipairs(cab and {3,5,7} or {3,6}) do
  local x,y,h,w=unpack(hood[j])
  local function row(dx,r) return {x+dx,y,h+r,w+r} end
  shell(add(skin,dark),{row(-.057,-.025),row(-.03,.017),row(.018,.017),row(.055,-.023)},nil,nil,24)
  shell(add(skin,edge),{row(-.017,.02),row(-.005,.02)},nil,nil,24)
 end
 if cab then
  box(0,.819,0,.49,.108,.51,dark)
  box(0,.893,0,.375,.07,.432,0xffbb48,0,0,lit)
  for j=-1,1 do box(.05,.932,.12*j,.157,.016,.05,dark) end
 elseif swift then
  box(-1.09,.431,0,.68,.268,1.08,dark)
  box(-1.09,.585,0,.66,.073,1.016,trim)
  for s=-1,1,2 do box(-1.09,.626,.319*s,.701,.067,.095,dark) end
 end
 box(-1.65,.375,0,.48,.068,.72,dark,.126)
 for j=0,5 do box(-1.84+j*.076,.386+j*.01,0,.042,.064,.633,metal,.34) end
 for s=-1,1,2 do
  local function band(rows,lo,hi,a,b,r,color,z,dst)
   local strip={}
   for k=lo+1,hi do
    local q=rows[k]
    strip[#strip+1]={q[1],q[2],q[3]+r,q[4]+r}
   end
   shell(add(dst or skin,color,0,0,s*(z or 0)),strip,s>0 and a or -b,s>0 and b or -a,8)
  end
  band(body,1,11,.91,1.99,.008,dark)
  band(body,2,10,.76,.99,.015,trim)
  band(body,6,10,1.25,1.46,.022,light,0,lit)
  band(body,3,10,2.3,2.48,.012,trim)
  band(body,2,10,2.75,2.78,.011,metal)
  band(hood,0,10,.91,1.9,.016,dark)
  band(hood,0,10,.9,.947,.023,edge)
  if not cab and not rescue then
   for _,q in ipairs({{0,.092,trim},{.127,.031,dark}}) do
    box(1.752+q[1],.171-.24*q[1],s*.168,q[2],.018,.364,q[3],-.219,-s*.472)
   end
  end
  local tip=swift and -1.84 or rescue and -.69 or -1.46
  local function blade(u,v,color,dst)
   local rows={}
   for _,t in ipairs(v==1 and {u,v,1.015} or {u,v}) do
    rows[#rows+1]={.51+t*(wing-.51),.015+t*.108,t>1 and 0 or .124*(1-t)+.031,t>1 and 0 or .93-.78*t}
   end
   shell(add(dst or skin,color,0,0,0,0,-s*pi/2),rows,nil,nil,24,function(x,y,z)
    return x,y,z-s*(-.18+(x-.51)/(wing-.51)*(tip+.18))
   end)
  end
  blade(0,.74,base);blade(.74,.87,trim);blade(.87,.98,dark);blade(.98,1,light,lit)
  local z=span*s
  shell(add(skin,base,0,0,z),pod,nil,nil,24)
  band(pod,1,9,-.4,.522,.009,cab and base or trim,span)
  band(pod,1,9,.54,.627,.016,cab and trim or dark,span)
  band(pod,5,9,-.19,-.083,.019,cab and trim or base,span)
  if cab then
   for j=0,7 do box(-.96+j*.13,.429-.013*math.max(0,j-4),z+s*(j%2-.5)*.106,.115,.035,.105,dark) end
  elseif not swift then
   for _,x in ipairs({-.622,-.496}) do box(x,.431,z,.054,.026,.203,base,0,-s*.476) end
  end
  band(pod,1,9,1.11,2.1,.011,dark,span)
  band(pod,2,8,1.45,1.61,.019,light,span,lit)
  band(pod,2,9,2.65,3.41,.009,trim,span)
  for _,j in ipairs({2,5,8}) do
   local x,y,h,w=unpack(pod[j])
   shell(add(skin,dark,0,0,z),{{x-.026,y,h+.01,w+.01},{x+.019,y,h+.015,w+.015}},nil,nil,24)
  end
  for j=0,4 do
   box(-.12+.103*j,.398-.013*j,z,.062,.026,.203,dark,-.12,-s*.22)
   box(-.12+.103*j,-.294+.006*j,z,.063,.024,.207,dark,.055,-s*.22)
  end
  local height=swift and .59 or cab and .24 or .425
  local function fin(a,b,color,dst)
   local rows={}
   for _,t in ipairs(b==1 and {a,b,1.02} or {a,b}) do
    rows[#rows+1]={t*height,0,t>1 and 0 or .058-.033*t,t>1 and 0 or .47-.345*t}
   end
   shell(add(dst or skin,color,-1.21,.31,z),rows,nil,nil,12,function(x,y,d)
    return d-x/height*.49,x,y+s*x/height*.26
   end)
  end
  fin(0,.66,dark);fin(.66,.91,trim);fin(.91,1,s>0 and 0xff3854 or 0x59ffcd,lit)
  for _,q in ipairs({{-1.74,.306,.143,dark},{-1.814,.282,.049,edge},{-1.873,.267,.075,dark},
    {-1.919,.243,.042,light,lit},{-1.96,.213,.087,metal},{-2.01,.184,.025,dark},{-2.03,.148,.02,light,lit}}) do
   cylinder(q[5] or skin,q[4],q[1],.05,z,q[2],q[3],true)
  end
  for k=0,7 do
   local a=k*pi/4
   block(skin,metal,-1.818,.05+.27*cos(a),z+.27*sin(a),.19,.036,.071,a)
  end
  lamp(lit,1.379,-.049,z)
 end
 if rescue then
  local fan={}
  streams[364]=fan
  for i=0,9 do
   local a=i*pi/5
   block(fan,metal,.181*cos(a),0,.181*sin(a),.176,.021,.057,.164,-a+.29)
  end
  for s=-1,1,2 do
   for _,q in ipairs({{-.36,.425,.174,dark},{-.434,.395,.055,edge},{-.46,.355,.038,dark},
     {-.476,.317,.021,light,lit},{-.49,.289,.018,dark},{-.513,.11,.041,metal},{-.538,.071,.014,trim}}) do
    cylinder(q[5] or skin,q[4],s*.667,q[1],0,q[2],q[3])
   end
   for j=0,3 do
    box(1.225+.096*j,-.365+.016*j,s*.158,.055,.034,.224,dark,.16,.15*s)
    box(-1.337-.088*j,-.328+.011*j,s*.19,.046,.04,.247,metal,-.123,-.247*s)
   end
   box(0,-.363,s*.48,1.89,.134,.106,dark)
   box(0,-.438,s*.48,1.63,.02,.072,trim)
   for j=0,2 do box(-.851+j*.135,-.457,s*.48,.072,.024,.079,light,0,0,lit) end
  end
  box(0,-.433,0,.407,.067,.493,dark)
  for _,q in ipairs({{.259,-.469,trim},{.158,-.48,base},{.061,-.491,light}}) do
   box(0,q[2],0,q[1],.015,q[1],q[3],0,pi/4,q[3]==light and lit or skin)
  end
 end
end
local function build()
 local streams,out={},{}
 for i,craft in ipairs(fleet) do ship(i,craft,streams) end
 -- RenderBatch requires a nonempty static span; the last vertex stays in the asset.
 for _,id in ipairs({241,242,243,244,245,246,303,304,305,362,363,364}) do
  local data=streams[id]
  out[#out+1]=table.concat(data,"",1,#data-1)
 end
 return table.concat(out)
end
return {build=build}
