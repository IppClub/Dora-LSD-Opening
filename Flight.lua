-- Street-level pass. Position follows the rescue craft root, while opposite
-- rotor angles are sampled from absolute shot time for deterministic seeking.
local sin,cos=math.sin,math.cos
local function smooth(a,b,x)
 local u=math.max(0,math.min(1,(x-a)/(b-a)))
 return u*u*(3-2*u)
end
local turnRate=14.86
local function update(i,m)
 if i<479 or i>522 then return "" end
 local t=i/30-14.7323
 local pitch=.189-.27*smooth(.474,.589,t/4)
 local a,b,c,d,e,f=cos(pitch),sin(pitch),cos(math.pi+.081),sin(math.pi+.081),cos(.117),sin(.117)
 -- Slot 12 is the rigid body in world space. Slot 7 includes view.
 local function axis(k,x,y,z,w)
  m[177+k],m[178+k],m[179+k],m[180+k]=x,y,z,w
  for j=1,4 do
   m[96+k+j]=m[j]*x+m[j+4]*y+m[j+8]*z+m[j+12]*w
  end
 end
 axis(0,c*e,a*f+b*e*d,b*f-a*e*d,0)
 axis(4,-c*f,a*e-b*f*d,b*e+a*f*d,0)
 axis(8,d,-b*c,a*c,0)
 axis(12,-18.17*(t-2.097),6.68,-.827,1)
 -- Non-uniform hull scale acts before each rotor. The normal matrix
 -- needs reciprocal scale before the same rotation.
 for side=-1,1,2 do
  local angle=t*turnRate*side
  local u,v=cos(angle),sin(angle)
  local q=side<0 and 112 or 128
  for j=1,4 do
   local x,y,z=m[96+j],m[100+j],m[104+j]
   local h,k,w=x*1.0192,y*.98,z*.98
   m[q+j],m[q+j+4],m[q+j+8]=u*h-v*w,k,v*h+u*w
   m[q+j+12]=m[108+j]+.667*side*h-.506*k
   h,k,w=x/1.0192,y/.98,z/.98
   m[q+j+32],m[q+j+36],m[q+j+40]=u*h-v*w,k,v*h+u*w
   m[q+j+44]=j==4 and 1 or 0
  end
 end
 local p={}
 for side=-1,1,2 do
  local phase=6+side
  local length=5.1*(1+.036*cos(t*22+phase))
  for edge=1,-1,-2 do
   for n=24,0,-1 do
    local v=n/24
    local y=.076*v*sin(t*4+phase-7*v)-.37*v*v
    local z=v*v*(.42*side+.23*sin(t*6.4-3.6*v+3))+.062*v*sin(8*v-8*t+phase)
    p[#p+1]=string.pack("<fff",-length*v,y,z+edge*.5*side*(.86+.89*v))
   end
  end
 end
 return table.concat(p)
end
return update
