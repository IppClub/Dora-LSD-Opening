-- Generated once. Two instanced cube streams retain the opaque / emissive split.
local signs={{-6,12.19,2.65,7.83,-1.32,.76},{0,6.42,-8.93,8.14,-.41,1.17}}
local sin,cos=math.sin,math.cos
local pack=string.pack
local function snapped(x)
 return math.floor(x*8192+.5)/8192
end
local function build()
 local map=require("Lots")
 local function stream(data)
  local rows={}
  local function add(a,b,c,d,e,f,g,h,i,x,y,z)
   local color=data[1][data[2]:byte(#rows+1)-64]
   rows[#rows+1]=pack("<ffffffffffffffffffff",snapped(a),snapped(b),snapped(c),0,
    snapped(d),snapped(e),snapped(f),0,snapped(g),snapped(h),snapped(i),0,
    snapped(x),snapped(y),snapped(z),1,color[1],color[2],color[3],1)
  end
  local function box(x,y,z,w,h,d,r)
   local c,s=cos(r or 0),sin(r or 0)
   add(w*c,0,-w*s,0,h,0,d*s,0,d*c,x,y,z)
  end
  return box,add,rows
 end
 local wall,solid,A=stream(map.walls)
 local lamp,glow,B=stream(map.lamps)
 local window=0
 for _,lot in ipairs(map.lots) do
  local X,Z,w,h=table.unpack(lot)
  local d=12
  wall(X,h/2,Z,w,h,d)
  for i=0,7 do
   local r=i*math.pi/4
   lamp(X+.34*w*sin(r),h+.196,Z+.34*d*cos(r),i%2==0 and 2.51 or 1.89,.07,.069,r)
  end
  for i=0,3 do wall(X+w*.37,h+.74+.47*i,Z+d*.34,.63-.15*i,.85,.61-.14*i) end
  wall(X+w*.37,h+3.48,Z+d*.34,.042,2.55,.057)
  for side=-1,1,2 do
   local y=h*(side<0 and .61 or .33)
   lamp(X+w*side/2,y,Z,.16,.1,d*.94)
   lamp(X+w*side/2,y,Z-d*.469,.17,h*.21,.1)
   for i=0,4 do wall(X+w*.414*side,h+.233,Z-2.51+i*.3,.72,.15,.103) end
  end
  for _,y in ipairs({.3,h-.4,h}) do wall(X,y,Z,w+.34,.28,d+.34) end
  for j=-1,1,2 do
   wall(X+w*.23*j,h+.27,Z+.19*d,.35*w,.54,.4*d)
   for i=-2,2 do wall(X+w*.23*j,h+.57,Z+.19*d+i*d*.063,.24*w,.04,.19) end
   wall(X+.42*w*j,h+.06,Z-d*.3,.3,.12,d*.35)
  end
  for j=0,3 do
   local r=j*math.pi/2
   local l=j%2==0 and w or d
   local extent=(j%2==0 and d or w)/2
   local function face(box,x,y,z,a,b,c)
    box(X+cos(r)*x+sin(r)*(extent+z),y,Z-sin(r)*x+cos(r)*(extent+z),a,b,c,r)
   end
   for k=0,math.floor(h/2.8)-1 do
    local row=1.75+2.8*k
    face(wall,0,row,0,l-.1,1.37,.125)
    face(wall,0,row+.735,.16,l-.14,.14,.38)
    for col=1.28-l/2,l/2-1,1.21 do
     window=window+1
     face(map.windows:byte(window)==49 and lamp or wall,col,row,.09,.86,1.12,.052)
    end
   end
   for edge=-1,1,2 do
    face(wall,(l/2-.48)*edge,(h-.16)/2,.1,.51,h-.16,.34)
    face(wall,(l/2-.48)*edge,(h-.19)/2,.3,.22,h-.19,.12)
   end
   face(wall,l*.282,1.1,.18,l*.18,2.2,.38)
   face(lamp,l*.282,2.24,.4,l*.18,.054,.12)
  end
 end
 assert(#A==5497 and #B==1500 and window==#map.windows)
 for _,sign in ipairs(signs) do
  local x,y,z,w,r=table.unpack(sign)
  local h,c,s=w*3/8,cos(r),sin(r)
  local function part(add,u,v,t,a,b,d)
   add(a,0,0,0,c*b,s*b,0,-s*d,c*d,x+u,y+c*v-s*t,z+s*v+c*t)
  end
  part(solid,0,0,-.14,w+.091,h+.104,.18)
  for side=-1,1,2 do
   part(solid,side*.39*w,0,-.95,.11,h*.62,1.76)
   part(glow,0,side*(.5*h+.022),-.003,w,.027,.05)
  end
 end
 return table.concat(A)..table.concat(B)
end
return {build=build,signs=signs}
