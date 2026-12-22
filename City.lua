local street=require("Street")
local embers=require("Embers")
local weather=require("Atmosphere")
local effects=weather.build
local world=require("World")
-- Shot 03. Key times are normalized, offsets in world units, roll and zoom in degrees.
-- Slots 3 through 5 are children of the camera in the native scene.
local keys = {
 -- time, truck, rise, dolly, aimX, aimY, roll, extra vertical FOV
 {0,0,0,0,0,0,0,0},
 {.32,0,0,0,0,0,0,0},
 {.51,0,0,0,0,0,0,0},
 {.86,0,0,0,0,0,0,0},
 {1,0,0,0,0,0,0,0}
}
local sin,cos,pi,sqrt=math.sin,math.cos,math.pi,math.sqrt
local function ease(a,b,u)
 local x=math.max(0,math.min(1,(u-a)/(b-a)))
 return x*x*(3-2*x)
end
local cine=require("Cine3D")
-- Optional world-space camera cuts, measured in seconds from frame 344.
local cuts={}
local direct=#cuts>0 and cine.director(cuts,30)
local sample=cine.track(keys)
local channels={}
-- Patrol, courier, taxi. Per-route offsets: X, altitude, Z, bank (degrees).
local routes={{0,0,0,0},{0,0,0,0},{0,0,0,0}}
local params={}
local function craft(id,x,y,z,pitch,yaw,bank)
 local q=routes[id]
 x,y,z=x+q[1],y+q[2],z+q[3]
 bank=bank+math.rad(q[4])
 local a,b,c,d,e,f=cos(pitch),sin(pitch),cos(yaw),sin(yaw),cos(bank),sin(bank)
 local start=16*(id+1)
 local function column(j,h,v,w,t)
  local k=start+j
  params[k+1],params[k+2],params[k+3],params[k+4]=h,v,w,t
 end
 column(0,c*e,a*f+b*e*d,b*f-a*e*d,0)
 column(4,-c*f,a*e-b*f*d,b*e+a*f*d,0)
 column(8,d,-b*c,a*c,0)
 column(12,x,y,z,1)
end
return function(i)
 if i>=303 and i<344 then local t=3.28*.019*ease(.575,1,(i/30-8.2523)/3.2)
  return nil,effects(i,t)..string.rep("\0",608)..street(i,t)
 end
 if i>=442 and i<926 then return nil,street(i)..embers(i) end
 if i<344 or i>=442 then return end
 local u=(i/30-11.4523)/3.28
 u=u+.019*(1-ease(0,.18,u))
 local t=u*3.28
 sample(u,channels)
 local function key(k) return channels[k-1] end
 local function bell(c,w) return math.exp(-((u-c)/w)^2) end
 local push=.47*u+.53*ease(-.03,1.019,u)
 local d=1-push
 local boom=.25*bell(.07,.044)+.64*bell(.259,.046)+.41*bell(.4,.043)+.68*bell(.664,.046)+2.9*bell(.93,.067)
 local rush=bell(.325,.057)
 local intercept=ease(.207,.293,u)*(1-ease(.334,.423,u))
 local cross=ease(.352,.45,u)*(1-ease(.538,.642,u))
 local impulse=boom*.012+.016*rush
 local follow=.64*bell(.157,.073)+intercept*(ease(.265,.362,u)-.5)*1.77+cross*(.5-ease(.418,.59,u))*1.38
 local roll=.143*(1-2*push)+.106*sin(2*pi*push)-.106*rush-.058*cross+impulse*sin(37*t)+math.rad(key(7))
 local x=-11.3*d*d+.203+follow+impulse*sin(58*t)+key(2)
 local y=4.19+50.48*d^1.16+impulse*cos(61*t)+key(3)
 local z=-2.914+17.9*d^1.42+key(4)
 cine.lookAt(x,y,z,1.12*d+follow+key(5),1.32-.9*d+key(6),-6.93+.7*d-.91*cross,roll,params)
 local camera=direct and direct(i-344)
 if camera then
  for j=1,16 do params[j]=camera.view[j] end
  local m=params
  x,y,z=0,0,0
  for k=1,3 do
   x,y,z=x-m[k]*m[k+12],y-m[k+4]*m[k+12],z-m[k+8]*m[k+12]
  end
 end
 local f=1/math.tan(math.rad(camera and camera.fov or (42.21+11.24*ease(.38,.93,u)+key(8)))*.5)
 local n=.55+(.084-.55)*ease(.67,.914,u)
 for k=17,32 do params[k]=0 end
 params[17],params[22],params[27],params[28],params[31]=f*9/16,f,-(300+n)/(300-n),-1,-600*n/(300-n)
 craft(1,-5.092+34*(t-1.018),32.02+.68*sin(3*t),4.893-3.746*(t-1.018),
       -.308+.573*ease(.267,.375,u),.129,.011+.073*rush)
 craft(2,-25+27*t,21.91,-6.707,.162-.188*ease(.11,.34,u),-.036,.072)
 craft(3,29.43-18.834*t,15.097-.77*cross,-5.61+2.37*cross,
       -.178+.312*ease(.35,.57,u),pi-.046+.079*cross,.094)
 -- The follow focus is measured along the optical axis, including shot edits.
 local function depth(a,b,c)
  return math.max(n,cine.depth(params,a,b,c))
 end
 local lane=weather.columns[6]
 local plane=depth(lane[1],lane[2]+1.14,lane[3])
 local function rack(k,weight)
  local d=depth(params[k+13],params[k+14],params[k+15])
  plane=plane+weight*(d-plane)
 end
 rack(48,ease(.022,.129,u)*(1-ease(.204,.284,u)))
 rack(32,intercept)
 rack(64,cross)
 return params,effects(i,t)..street(i,t)..world(t,x,y,z,weather.columns)..embers(i,t),camera and camera.focus or plane
end
