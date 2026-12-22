-- Head-local and torso-local surfaces.
-- Position streams are followed by the area-weighted normals in vertex order.
local sin,cos,pi,sqrt,abs=math.sin,math.cos,math.pi,math.sqrt,math.abs
local pack,unpack=string.pack,string.unpack
local function smooth(a,b,x)
  if x<=a then return 0 end
  if x>=b then return 1 end
  x=(x-a)/(b-a)
  return x*x*(3-2*x)
end

-- Reuse the same working buffers for every patch. Round the positions once
-- before taking cross products, as the reference mesh uses Float32 attributes.
local p,n={},{}
local formats={}
local function fmt(count)
  if not formats[count] then formats[count]="<"..string.rep("f",count) end
  return formats[count]
end
local function stream(a,size,round)
  local parts={}
  for first=1,size,240 do
    local last=math.min(size,first+239)
    local f=fmt(last-first+1)
    local block=pack(f,table.unpack(a,first,last))
    parts[#parts+1]=block
    if round then
      local b={unpack(f,block)}
      table.move(b,1,last-first+1,first,a)
    end
  end
  return table.concat(parts)
end
local function triangle(a,b,c)
  local bx,by,bz=p[b],p[b+1],p[b+2]
  local x,y,z=p[c]-bx,p[c+1]-by,p[c+2]-bz
  local u,v,w=p[a]-bx,p[a+1]-by,p[a+2]-bz
  local i,j,k=y*w-z*v,z*u-x*w,x*v-y*u
  n[a],n[a+1],n[a+2]=n[a]+i,n[a+1]+j,n[a+2]+k
  n[b],n[b+1],n[b+2]=n[b]+i,n[b+1]+j,n[b+2]+k
  n[c],n[c+1],n[c+2]=n[c]+i,n[c+1]+j,n[c+2]+k
end
local function surface(w,h,cowl)
  local stride=(w+1)*3
  local size=stride*(h+1)
  local positions=stream(p,size,true)
  for i=1,size do n[i]=0 end
  for row=0,h-1 do
    for a=row*stride+1,(row+1)*stride-3,3 do
      local b=a+stride
      if cowl then
        triangle(a,a+3,b+3)
        triangle(a,b+3,b)
      else
        triangle(a,b,a+3)
        triangle(b,b+3,a+3)
      end
    end
  end
  for i=1,size,3 do
    local x,y,z=n[i],n[i+1],n[i+2]
    local l=sqrt(x*x+y*y+z*z)
    if l>0 then n[i],n[i+1],n[i+2]=x/l,y/l,z/l end
  end
  return positions..stream(n,size,false)
end

-- The crown rolls over the head first; the trailing edge then gathers
-- under its own weight. Only the two settled shapes are cached.
local h,s,side={},{},{}
for j=0,64 do
  local phi=pi*(j/32-1)*.5
  h[j],s[j]=cos(phi)^.74,sin(phi)
  side[j]=(1-h[j])^1.38
end
local settled={}
local function hood(u)
  local key=u<=.231 and 1 or u>=.687 and 2
  if key and settled[key] then return settled[key] end
  local lift,fall=smooth(.231,.607,u),smooth(.469,.687,u)
  local gather=sin(pi*lift)
  local edge=-.30+3.47*lift
  local k=1
  for row=0,40 do
    local v=row/40
    local drop=fall*(.253-.028*cos(9*v))
    for col=0,64 do
      local j=col/32-1
      local a=edge+(4.31-edge)*v+.236*gather*(j-.33)*(1-v)
      local fold=.003*sin(28*j+2*a)+.003*sin(17*j-3*a)+.016*fall*sin(14*v+4*j)
      local x=(.157+fold*h[col])*s[col]
      local y=.083+(.181+fold)*sin(a)*h[col]-.205*side[col]-.071*smooth(3.19,4.31,a)*h[col]
      local z=-.017+(.21+fold)*cos(math.min(pi,a))*h[col]+.044*side[col]
      p[k],p[k+1],p[k+2]=x*(1-.31*fall),y-drop,z-.053*fall
      k=k+3
    end
  end
  local result=surface(64,40,true)
  if key then settled[key]=result end
  return result
end

local function tips(t)
  local k=1
  for row=0,42 do
    local v=row/42
    local f=sin(8.84*t-v*4)
    local curl=sin(pi*1.32*v)
    for col=0,8 do
      local u=col/8
      p[k]=-.045-.39*v+.026*v*v*f+.008*v^6+.02*(u-.5)*(1-v)
      p[k+1]=1.566-.451*v-.077*curl-.109*sin(pi*v)+v*(.057*f+.015*(u-.5))+.09*v^15
      p[k+2]=-.075+.051*v-.041*sin(pi*u)*(1-v)+.054*v*f
      k=k+3
    end
  end
  return surface(8,42)
end
local function cape(t)
  local k=1
  for row=0,25 do
    local v=row/25
    for col=0,36 do
      local u=col/36
      local angle=(u-.5)*2.76
      local ripple=sin(5*u*pi-v*2.3+8.84*t)
      p[k]=(.16+.115*v)*sin(angle)-.134*v*v+.167*v*sin(8.84*t-4*v)
      p[k+1]=1.441-.955*v+.015*v*ripple
      p[k+2]=-.025-(.11+.18*v)*cos(angle)-.14*v+.048*ripple*v
      k=k+3
    end
  end
  return surface(36,25)
end
local function silk(t,border)
  local k=1
  local rows=border and 1 or 6
  for row=0,rows do
    local v=border and (.905+.067*row) or row/rows
    for col=0,30 do
      local u=col/30
      local phase=6.2*t-6.4*u
      local curl=.66*sin(phase-.86)+.61*u
      local width=(v-.5)*(.087+.035*sin(pi*u))*(1-u^4)
      p[k]=.054+.349*u+.014*sin(phase)*u
      p[k+1]=.081-.097*u+.034*sin(phase)*u+.064*u^6+width*cos(curl)
      p[k+2]=-.048-.126*u+.047*sin(phase+.7)*u+width*sin(curl)+(border and .0015 or 0)
      k=k+3
    end
  end
  return surface(30,rows)
end
local function sunshower(t)
  local out={}
  local f=fmt(16)
  for i=0,189 do
    local x,y,z=((i*.3716+.052*t)%1)*2-.97,((i*.67124-.132*t+1)%1)*1.37+.64,((i*.7465)%1)*1.44-.64
    local avoid=smooth(1.452,1.524,y)*(1-smooth(1.699,1.775,y))*(1-smooth(.277,.434,abs(x)))*smooth(-.15,.03,z)
    local r=(.012+.017*((i%9)/9)+(i%13==0 and .093 or 0))*(1-.94*avoid)*(.68+.43*sin(i+4*t))
    out[i+1]=pack(f,r,0,0,0,0,r,0,0,0,0,r,0,x,y,z,1)
  end
  local c,d=cos(.85),sin(.85)
  for i=0,41 do
    local x,y,z=((i*.3819+t*.275)%1)*2.55-1.1,((i*.719-.212*t+1)%1)*1.5+.57,-.45-(i%4)*.13
    local r=.007+.006*(i%6)
    out[i+191]=pack(f,c*.0011,d*.0011,0,0,-d*r,c*r,0,0,0,0,.0015,0,x,y,z,1)
  end
  return table.concat(out)
end
return function(i)
  local time=i/30-6.2523
  if i>=1138 and i<=1233 then return hood((time-31.68)/3.2) end
  if i<1615 or i>1698 then return "" end
  -- The overlapping flash is sampled within its own cut's time domain.
  local t=time-47.68
  if i<1618 then t=.019*smooth(0,.108,-t)
  elseif i>=1695 then t=2.56-.021*smooth(0,.138,time-50.24) end
  local result=tips(t)..cape(t)..sunshower(t)
  if i>=1639 then result=result..silk(t,false)..silk(t,true) end
  return result
end
