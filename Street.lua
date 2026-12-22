-- Rebuild each shot from an independent initial state. Never consume random
-- numbers during playback: a seek must produce the same instance matrices.
local sin,cos,abs,sqrt=math.sin,math.cos,math.abs,math.sqrt
local function seeds(seed,n)
  local function rand()
    seed=(seed*1664525+1013904223)&0xffffffff
    return seed/4294967296
  end
  local a={}
  for i=1,n do a[i]={rand(),rand(),rand(),rand(),rand()} end
  return a
end
local canopy=seeds(1973,180)
local fire=seeds(1879118715,170)
local ash=seeds(1714330031,130)
local cinders=seeds(745148359,29)
local people=seeds(2459776585,48)
local pack=string.pack
local fmt="<ffffffffffffffff"
local function sparks(out,set,t,w,h,d,s)
  for _,q in ipairs(set) do
    local x,y,z,a,b=table.unpack(q)
    local u=(t*.47*(.5+a)+y)%1
    local X,Y,Z=w*((x+t*.17*a)%1-.5)+.073*w*sin(t*3+5*y),h*(u-.5),d*(z-.5)
    local scale=s*sin(u*math.pi)
    local l,m=scale*(4+5*a),scale*(6+15*b)
    local rx,ry,rz=.177*b,.23*sin(a*83+t),.79+sin(t*3+a*18)*.61
    local A,B,C,D,E,F=cos(rx),sin(rx),cos(ry),sin(ry),cos(rz),sin(rz)
    out[#out+1]=pack(fmt,C*E*l,(A*F+B*E*D)*l,(B*F-A*E*D)*l,0,
      -C*F*m,(A*E-B*F*D)*m,(B*E+A*F*D)*m,0,D*scale,-B*C*scale,A*C*scale,0,X,Y,Z,1)
  end
end
local function crowd(out,t)
  local body,shadow={},{}
  for _,q in ipairs(people) do
    local x,z,s,d,k=table.unpack(q)
    x,z=x*39-19.5,z*6.4-9.42
    d=abs(x)<18 and (x<0 and -1 or 1) or (d>.5 and 1 or -1)
    x,k=x+(4.66+s*1.87)*d*t,13*k+t*9.87
    z=z+.31*sin(k*.2)
    local step=sin(k)
    local r=.082*abs(step)
    local function put(dst,dx,y,dz,l,m,n,angle)
      local a,b=cos(angle),sin(angle)
      dst[#dst+1]=pack(fmt,a*l,b*l,0,0,-b*m,a*m,0,0,0,0,n,0,x+dx,y,z+dz,1)
    end
    put(body,.079*d,1.046+r,.024*step,.176,.384,.203,-.278*d)
    put(body,.267*d,1.463+r,.023*step,.131,.149,.124,0)
    local a,b=cos(-.42),sin(-.42)
    local function shade(dx,y,dz,l,m)
      shadow[#shadow+1]=pack(fmt,a*l,0,-b*l,0,-b*m,0,-a*m,0,0,1,0,0,x+dx,y,z+dz,1)
    end
    shade(-.485,.066,.22,1.793,.514)
    shade(-.243,.06,.119,.942,.559)
    for side=-1,1,2 do
      local v=side*step
      local knee,ankle=.19+.243*v,.49*v-.083
      local ky,fy=.414+r+.078*v,.091+.18*abs(v)
      local function limb(u,y,U,Y,dz,width)
        local dx,dy=U-u,Y-y
        put(out,(u+U)*d*.5,(y+Y)*.5,dz*side,width,sqrt(dx*dx+dy*dy)*.57,width,math.atan(-dx*d,dy))
      end
      limb(0,.798+r,knee,ky,.102,.087)
      limb(knee,ky,ankle,fy,.103,.068)
      put(out,(ankle+.063)*d,fy,.103*side,.133,.057,.063,v*d*.551)
      local ex,ey=.11-v*.23,1.002+r
      limb(.173,1.303+r,ex,ey,.229,.078)
      limb(ex,ey,ex+.25,ey+.13-.171*v,.233,.062)
    end
  end
  out[#out+1]=table.concat(body)
  out[#out+1]=table.concat(shadow)
end
return function(i,t)
  local out={}
  if i<442 then
    crowd(out,t)
    sparks(out,canopy,t,29,21,23,.0118)
    sparks(out,fire,t,13,6,7,.018)
  elseif i<562 then
    sparks(out,ash,i/30-14.7323,13,9,6,.016)
  else
    local start=i<690 and 562 or i<810 and 690 or i<878 and 810 or 878
    sparks(out,cinders,(i-start)/30+(.00103333333333333),1.97,1.16,.72,.00259)
  end
  return table.concat(out)
end
