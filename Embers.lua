-- Octahedral blast fragments. Two camera angles share the launch clock.
local sin,cos,exp,sqrt=math.sin,math.cos,math.exp,math.sqrt
local matrix="<"..string.rep("f",16)
local cfg=require("Atmosphere").columns[6]
local blank=string.rep("\0",93*19*4)
return function(i,t)
  if i<344 or i>=562 then return "" end
  local x,y,z=cfg[1],cfg[2],cfg[3]
  if i>=442 then x,y,z=x-.446,y,z+2.904 end
  local age=(t or (i/30-11.4523))-cfg[4]*3.28
  if age<=0 or age>=1.91 then return blank end
  local parts={}
  for j=0,92 do
    local a=j*2.39996
    local h=age-.312*((j*.317)%1)^2
    local speed=9+14*((j*.793)%1)
    local lift=3.4+16*((j*.518)%1)
    local drag=exp(-3.87*h)
    local flight=(1-drag)/3.87
    local dark=j%6==0
    local life=math.max(0,1-h/(.72+1.19*((j*.137)%1)))
    local vx,vz=sin(a)*speed,cos(a)*speed
    local height=.55+lift*flight-3.18*h*h
    local r=(dark and .035 or .012)*(1+.69*sin(2.73*j))*sqrt(life)
    local X,Y,Z=vx*drag,lift*drag-6.36*h,vz*drag
    local n=sqrt(X*X+Y*Y+Z*Z)
    local b=r+math.min(.24,.0097*n)*life
    if h<0 or height<.01 or life==0 then r,b=0,0 end
    X,Y,Z=X/n,Y/n,Z/n
    local k=1/(1+Y)
    parts[j+1]=string.pack(matrix,(1-k*X*X)*r,-X*r,-k*X*Z*r,0,
      X*b,Y*b,Z*b,0,-k*X*Z*r,-Z*r,(1-k*Z*Z)*r,0,x+vx*flight,y+height,z+vz*flight,1)
    local l=dark and .02 or life*life
    parts[j+94]=string.pack("<fff",.065+4.035*l,.018+1.722*l,.012+.335*l)
  end
  return table.concat(parts)
end
