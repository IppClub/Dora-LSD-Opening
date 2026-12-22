-- Packed float slots consumed by the shot's annotated draw templates.
local signs=require("District").signs
local sin,cos,exp,pi=math.sin,math.cos,math.exp,math.pi
local pack=string.pack
local function smooth(lo,hi,x)
 local u=math.max(0,math.min(1,(x-lo)/(hi-lo)))
 return u*u*(3-2*u)
end
local engines={{5.64,.403},{6.9,.487},{4.52,.638}}
local columns={
 {6,1,-8,.052},{-6,12.34,-1,.225},{13,.7,-7,.36},
 {.4,.72,10,.587},{-4,.8,-5,.63},{.16,.13,-6.922,.892}
}
local function plume(out,t,id,side,engine)
 local phase=2*id+side
 local length=engine[1]*(1+.036*cos(t*22+phase))
 local a,b,c={},{},{}
 for i=1,25 do
  local u=(25-i)/24
  a[i]=-length*u
  b[i]=.076*u*sin(t*4+phase-7*u)-.37*u*u
  c[i]=u*u*(.42*side+.23*sin(t*6.4-3.6*u+id))+.062*u*sin(8*u-8*t+phase)
 end
 for edge=1,-1,-2 do
  for i=1,25 do
   out[#out+1]=pack("<fff",a[i],b[i],c[i]+edge*.5*side*(.86+.89*(25-i)/24))
  end
 end
end
local function smoke(t,q,centre)
 local age=math.max(0,t-q[4]*3.28)
 local size=centre and 2.97 or 1.746
 local fill=1-exp(-age*9)
 local w=size*fill*(1+.26*math.min(2,age))
 local x=q[1]-.64*age-.73*math.max(0,age-.42)
 local y=q[2]+1.33*age+1.34*math.max(0,age-.46)+size*fill*.472
 local z=q[3]+.144*age
 local heat=(centre and 1.09*exp(-age*2.87) or .99*exp(-age*3.57))+.305*(1-smooth(.67,1.75,age))
 local life=(1-smooth(1.48,3.65,age))*smooth(0,.061,age)
 return pack("<fffffffffffffffffff",w*1.26,0,0,0,0,w*.976,0,0,0,0,w*.93,0,x,y,z,1,heat,life,age)
end
local blank=string.rep("\0",600)
local function effects(frame,t)
 local out={}
 for j,engine in ipairs(engines) do
  for s=-1,1,2 do
   if t<engine[2]*3.28 then plume(out,t,j-1,s,engine) else out[#out+1]=blank end
  end
 end
 if frame>=344 then
  for j,q in ipairs(columns) do out[#out+1]=smoke(t,q,j==6) end
  for _,q in ipairs(signs) do
   local x,y,z,w,r,light=table.unpack(q)
   local c,s,h=cos(r),sin(r),w*3/8
   out[#out+1]=pack("<fffffffffffffffffff",w,0,0,0,0,h*c,h*s,0,0,-s,c,0,x,y,z,1,light,light,light)
  end
 end
 return table.concat(out)
end
return {build=effects,columns=columns}
