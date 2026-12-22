-- World-space effects for the city and aircraft. The fixed slots are
-- independent of the camera and of the order of the transparent pass.
local sin,cos,pi,exp=math.sin,math.cos,math.pi,math.exp
local lots=require("Lots").lots
local function S(a,b,x)
  local v=math.min(1,math.max(0,(x-a)/(b-a)))
  return v*v*(3-2*v)
end
local rng=946141369 -- generator immediately before the eight scattered fires
local function rand()
  rng=(rng*1664525+1013904223)&0xffffffff
  return rng/4294967296
end
local fires={}
for i=1,8 do
  local size=rand()>.6 and 1.458 or .81
  fires[i]={rand()*34-17,.28,rand()*6-9.42,size,2,12*rand()}
end
local seeds={}
for i=1,5 do seeds[i]=12*rand() end
local street={{-3.89,-4.75,2.31},{4.28,-6.68,2.04},{-5.38,-9.11,1.97},{1.57,-9.08,.713},{-1.173,-6.89,.364}}
for _,q in ipairs(street) do fires[#fires+1]={q[1],.12,q[2],q[3],4,12*rand()} end
local ships={{1,1,.93,.425,.403},{.8,1.06,.84,.59,.487},{.96,.9,.91,.24,.638}}
local format="<"..string.rep("f",18)
local function world(t,x,y,z,columns,describe)
  local u=t/3.28
  local out={string.pack("<ffff",x,y,z,t)}
  local function sprite(color,a,b,c,w,h,d,alpha,active,parent,rot)
    if describe then describe(color,parent or 1) end
    local co,si=1,0
    if rot then co,si=cos(rot),sin(rot) end
    out[#out+1]=string.pack(format,w,0,0,0,0,h*co,h*si,0,0,-d*si,d*co,0,a,b,c,1,alpha,active and 1 or 0)
  end
  local flicker=1+.116*sin(21*t)+.087*sin(14*t+.4)+.072*sin(33*t+.9)
  local function fire(a,b,c,r,n,seed,boom)
    local k=u-(boom or 0)
    local scale=boom and S(0,.025,k)*(.46+1.98*exp(-math.max(0,k)*8)) or 1
    local size=scale*r
    sprite("flame",a,b+size*.45,c,size*1.25,size,scale,t,k>0,1,-1.27)
    sprite("ff2302",a,b+size*.21,c,size*3.3,size*2.8,scale,.69*flicker+.094*sin(24*t+seed),k>0)
    for j=0,n-1 do
      local v=(t*.27+j/n+seed)%1
      local s=size*(.29+v*1.64)
      sprite(j%2==0 and "090606" or "040304",a+(sin(seed*6+v*3)*.32+v*.51)*size,
        b+(.44+v*2.6)*size,c+.098*size,s,s,s,sin(pi*v)*.89,true)
    end
    if boom then
      for j=0,6 do
        local angle=2*pi*j/7
        local s=(1.78+.32*sin(33*t+j))*size*(1-S(.043,.166,k))
        sprite(j%3==0 and "ff2a04" or "ff8507",a+.21*size*cos(angle),b+size*(j%2==1 and .191 or .152),
          c+.226*size*sin(angle),s,s,s,1.29,k>0 and k<.166)
      end
    end
  end
  for _,q in ipairs(fires) do fire(table.unpack(q)) end
  for i=1,5 do local q=columns[i];fire(q[1],q[2]-.6,q[3],3,0,seeds[i],q[4]) end
  for i,q in ipairs(lots) do
    sprite("ff0402",q[1]+q[3]*.37,q[4]+4.72,q[2]+4.08,1.71,1.37,1,.37+.45*cos(t*6.13+2.2*(i-1)),true)
  end
  for i=-2,2 do sprite("0e2a67",i*6,16+2.4*sin(i*3),-4.1,13,8,1,.127*(1-S(.48,.84,u)),u<.84) end
  for i,q in ipairs(ships) do
    local r,l,span,fin,exit=table.unpack(q)
    local h=r*l
    for side=-1,1,2 do
      local phase=2*(i-1)+side
      sprite("d2f4ff",1.48*h,-.049*r,span*side*r,.827*h,.415*r,r,.59,u<exit,i+2)
      sprite(({"24d2ff","2effc0","ff8024"})[i],-2.115*h,.05*r,span*side*r,1.644*h,.76*r,r,.795+.15*cos(t*22+phase),u<exit,i+2)
      sprite(side>0 and "ff0816" or "06ffc0",-1.72*h,(.31+fin)*r,(span+.26)*side*r,.51*h,.51*r,r,
        .13+.85*math.max(0,cos(t*8+phase))^8,u<exit,i+2)
    end
  end
  local center=columns[6]
  local time=u-center[4]+.892
  local flash=S(.876,.949,time)
  local exposure=S(2.902,2.907,time*3.28)*(1-S(2.956,2.961,time*3.28))
  local bloom=flash*(1-.938*exposure)
  sprite("ff4803",center[1]+.04,center[2]+2.24,center[3]+.174,11.8+5.2*flash,8.93+4.55*flash,1,.594*bloom,true)
  sprite("ffe99a",center[1]-.08,center[2]+1.98,center[3]+.422,7,5,1,.185*bloom,true)
  for _,q in ipairs(columns) do
    out[#out+1]=string.pack("<ff",q[4]*3.28*4.11,u>q[4] and 1 or 0)
  end
  return table.concat(out)
end
return world
