-- World-space camera paths.
-- The moving reference points (eyes, handed-off prop, face) are extracted
-- separately at build time. Orientation uses a Y-up frame with camera roll.
local sin,cos,pi,sqrt=math.sin,math.cos,math.pi,math.sqrt
local function S(a,b,t)
  if t<=a then return 0 end
  if t>=b then return 1 end
  local v=(t-a)/(b-a)
  return v*v*(3-2*v)
end
local function mix(a,b,u) return a+(b-a)*u end
local function unit(x,y,z)
  local r=sqrt(x*x+y*y+z*z)
  return x/r,y/r,z/r,r
end
local frame=require("Cine3D").lookAt
local function pod(x,y,z)
  local d=y*sin(-.73)+z*cos(-.73)
  return x*cos(-.086)+d*sin(-.086),.94+y*cos(-.73)-z*sin(-.73),d*cos(-.086)-x*sin(-.086)
end
local function clinic(i,ax,ay,az)
  local t=i/30
  local lead,wide=6.2523,4.7523
  local x,y,z,a,b,c
  local follows=false
  if i>=248 then
    local u=(t-lead-2)/3.2
    local push,through=S(.07,.43,u),S(.304,.536,u)
    local f=math.max(0,(u-.43)/.57)
    local rush=S(.74,1,f)
    local dolly=.422-.139*S(0,.86,f)-.129*rush
    a,b=.008,.365+.062*push
    local dx,dy,dz,start=unit(.033-.059*u-a,.374+.033*u-b,1.827-.111*u)
    local rx,ry=-.026*(1-S(0,.79,f))+.0027*rush,.001-.002*rush
    local ex,ey,ez,finish=unit(-.009+.035*f-rx,.004+.012*f-ry,dolly)
    local travel=start*(finish/start)^through
    dx,dy,dz=unit(mix(dx,ex,through),mix(dy,ey,through),mix(dz,ez,through))
    -- The eye's world displacement is shared by the target and the camera.
    a,b=mix(a,rx,through),mix(b,ry,through)
    x,y,z=pod(a+dx*travel+.232*through*(1-through),b+dy*travel,dz*travel)
    a,b,c=pod(a,b,0)
    return frame(x+ax,y+ay,z+az,a+ax,b+ay,c+az,.018-.083*S(.43,1,u)),through>0 and "follow"
  elseif t<wide then
    local f=t/wide
    local drift,swing=S(.09,1,f),S(.19,.95,f)
    local transfer,release=S(.57,1.33,t),S(1.59,3.08,t)
    local track=S(0,.84,t)
    local distance=.204+.224*transfer+.31*S(0,1,f)+3.182*drift*drift+.18*transfer*(1-release)
    local angle=.065+.24*transfer+.745*swing
    a,b,c=pod(.022+.076*track,.432,.353-.009*track)
    a=mix(mix(a,-.015,transfer),.44,swing)
    b=mix(mix(b,-.012,transfer),1.12,swing)
    c=mix(mix(c,.036,transfer),.04,swing)
    follows=transfer>0 and swing<1
    local dx,dy,dz=unit(sin(angle),mix(.83,.086,swing),cos(angle))
    x,y,z=a+distance*dx,b+distance*dy,c+distance*dz
  else
    local f=.066*S(wide,lead+.36,t)+.934*S(lead-.15,lead+2,t)
    local surge,align=S(.43,1,f),S(.355,1,f)
    local px,py,pz=pod(.033,.374,1.827)
    local qx,qy,qz=pod(.008,.365,0)
    x,y,z=mix(3.828-2.028*f-1.70*surge,px,align),mix(1.456+.724*f,py,align),mix(1.983+.787*f-1.68*surge,pz,align)
    a,b,c=mix(.44-.44*f,qx,align),mix(1.12+.394*f,qy,align),mix(.04-.15*f,qz,align)
  end
  local arc=.176*(1-S(wide-1.36,lead+1.12,t))*S(0,wide-.86,t)
  local dx,dz=x-a,z-c
  x,z=a+dx*cos(arc)+dz*sin(arc),c+dz*cos(arc)-dx*sin(arc)
  y=y-.212*S(2.65,5.17,t)*(1-S(5.17,7.71,t))
  local roll=-.082*(1-S(.59,wide-.13,t))+.018*S(lead,lead+2,t)
  return frame(x+ax,y+ay,z+az,a+ax,b+ay,c+az,roll),follows and "follow"
end
local function academy(i,A,B,C,D,E)
  local time=i/30-6.2523
  if i<1138 then
    local u=(time-27.946667)/3.733333
    local g,n=S(-.075,.789,u),S(.57,1.13,u)
    return frame(2.61-2.38*g-1.15*n,.154+.692*g+.71*n,7.381-1.326*g-2.598*n,
      -.78+.683*g-.462*n,1.498-.27*g+.297*n,-.44+.97*n,-.041*(1-g))
  elseif i<1234 then
    local u=(time-31.68)/3.2
    local r,h=S(.505,1.039,u),S(.028,.413,u)
    return frame(A+.073-.297*h-.325*r,B-.092+.154*h-.048*r,C+1.222-.125*h-.492*r,
      A-.096+.047*h-.045*r,B-.005+.095*h-.087*r,C+.019,.024*(1-h)-.019*r),"follow"
  elseif i<1270 then
    local u=(time-34.88)/1.2
    local f,r=S(.235,.943,u),S(.012,.421,u)
    return frame(-1.203+1.022*f,1.086+.692*f,-.444-.986*f,
      -.449+D,1.599+.079*r+E,-2.729,-.046+.051*f),f>0 and "aim"
  elseif i<1306 then
    local t=time-36.08
    local u=t/1.2
    local pose=mix(u,(math.floor(t*15)+.5)/18,S(.329,.40,u)-S(.704,.817,u))
    local r=S(.463,.83,pose)
    local elapsed=math.max(0,t-.259)
    local shock=math.exp(-6.31*elapsed)
    local shake=sin(elapsed*39)*.026*shock
    local zoom=S(.067,.247,u)-S(.293,.694,u)
    return frame(-.445+.934*r+shake,.373+.116*(1-S(.028,.193,u))+.481*r,1.673-.253*zoom,
      -.137-.037*zoom+.075*r,.955+shake+.101*zoom+.032*r,-1.701,-.071+.057*r+.023*shock*sin(elapsed*23))
  elseif i<1368 then
    local t=time-37.28
    local u=t/2.053333
    local spin=S(.613,1,u)
    return frame(.579-.254*u-.289*spin,1.517-.109*spin,-.112-.27*spin,
      -.236-.276*spin,1.563+.003*sin(t*3)-.058*spin,-2.616,-.025+.024*u)
  elseif i<1444 then
    local p=i<1408 and ((time-39.333333)/1.333333-1)*1.111 or (time-40.666667)/1.2
    local s,g=S(-.89,-.023,p),S(-.11,.454,p)-S(.516,.74,p)
    local w,t=S(.595,.833,p),S(.536,.734,p)
    return frame(.124+.166*s+.207*g+.299*w,1.528+.061*s-.206*g+.103*w,
      2.239-.516*s-.38*g+.079*S(.503,.838,p)-2.43,.197+.01*s+.048*g+.177*t,
      1.456+.026*s-.031*g+.045*w-.044*S(.832,1,p),.327+.217*t-2.43,-.035*(1-s)-.052*g+.021*w)
  elseif i<1554 then
    local t=time-41.866667
    local u=t/3.68
    local rise,turn=S(.037,.442,u),S(.753,.926,u)
    local lock=S(.439,.766,u)-S(.78,.926,u)
    local tilt,kick=S(.018,.327,u),sin(pi*S(.64,.745,u))
    local level=mix(.893,1.477,tilt)
    return frame(.49-1.114*rise-.15*turn,level-.06+.091*rise,-.581-.245*rise-.293*lock-.714*turn,
      .197-.374*tilt+.102*S(.738,.919,u)-.068*sin(pi*tilt),level+.003*sin(t*3)-.014-.009*kick+.016*turn,-1.899,-.051+.071*rise-.039*kick)
  elseif i<1593 then
    local u=(time-45.546667)/1.28
    local truck,hit=S(-.244,1.032,u),sin(pi*S(.549,.762,u))
    return frame(8.069-5.072*truck,.162+.482*truck+.029*hit,5.193-1.217*truck,
      -7.41+7.151*truck,1.181+.243*truck,.17,-.023+.047*truck+.006*hit)
  elseif i<1615 then
    local u=(time-46.826667)/.853333
    local turn,race=S(.086,.538,u),S(.285,.727,u)
    return frame(A+.021-.379*turn,B+.016+.052*sin(pi*S(.13,.609,u)),C+1.448-.33*turn-.326*race,
      A+.072-.149*race,B-.076+.109*race,C+.005,.041-.087*turn),"follow"
  elseif i<1699 then
    -- The flashback view owns the shared slot during both overlapping cuts.
    local t=time-47.68
    if i<1618 then t=.019*S(0,.108,-t)
    elseif i>=1695 then t=2.56-.021*S(0,.138,time-50.24) end
    local u=t/2.56
    if u<.268 then
      local f=S(.01,.201,u)
      return frame(-.193+.759*u,.81+.183*u,.889-.39*u,-.054+.042*f,.965+.02*f,.063,-.077+.208*u)
    end
    local f=1-((1-u)/.732)^1.54
    local a,r=.413-.579*f,1.935-.635*f
    return frame(A+r*sin(a),1.546+.126*f,C+r*cos(a),A-.046+.082*f,1.519+.068*f,.08,.035-.064*f),"pair"
  elseif i<1731 then
    local u=(time-50.24)/1.2
    local f=S(.275,.871,u)
    return frame(A-.104+.041*f,B+.008+.004*S(.482,.743,u),C+.685-.243*f,
      A-.014+.021*f,B+.002+.011*f,C,-.084+.056*f),"follow"
  elseif i<1772 then return nil
  elseif i<1836 then
    local u=(time-52.808889)/2.133333
    local roll=S(.31,.948,u)
    local path=.43*roll+.57*S(.296,1.12,u)
    local track=sin(pi*S(.308,.77,u))
    return frame(-.66+.728*roll-.415*track,.214+.99*path,6.43-5.201*path,
      .059-.376*track,1.264-.261*S(.159,.843,u)+.384*roll,-.986,.033*(1-roll))
  else
    local t=time-54.942222
    local u=t/5.333333
    local push=.192*S(3.146,4.455,t)+.808*S(3.952,4.765,t)
    local track=S(.116,.654,u)
    local breath=S(3.39,4.093,t)-S(4.204,4.831,t)
    return frame(A+.068-.104*track+.02*push,B-.071+.019*track+.054*push,C+2.715-.216*track-1.094*push,
      A+.006+D,B-.009-.012*breath+E,C,.012*(1-track)-.008*push),push>0 and "eyes" or "follow"
  end
end
local function bell(x,c,w) return math.exp(-((x-c)/w)^2) end
local function rz(x,y,z,a) return cos(a)*x-sin(a)*y,sin(a)*x+cos(a)*y,z end
local function ry(x,y,z,a) return cos(a)*x+sin(a)*z,y,cos(a)*z-sin(a)*x end
local function rx(x,y,z,a) return x,cos(a)*y-sin(a)*z,sin(a)*y+cos(a)*z end
local function street(i,head)
  local time=i/30-6.2523
  if i<344 then
    -- Reflection in the eye: City.lua takes over from this pre-roll at 344.
    local u=.019*S(.575,1,(time-2)/3.2)
    local t=u*3.28
    local k=.47*u+.53*S(-.03,1.019,u)
    local d=1-k
    local rush=bell(u,.325,.057)
    local boom=.25*bell(u,.07,.044)+.64*bell(u,.259,.046)+.41*bell(u,.4,.043)+.68*bell(u,.664,.046)+2.9*bell(u,.93,.067)
    local j=.012*boom+.016*rush
    local follow=.64*bell(u,.157,.073)
    return frame(-11.3*d*d+.203+follow+j*sin(58*t),4.19+50.48*d^1.16+j*cos(61*t),-2.914+17.9*d^1.42,
      1.12*d+follow,1.32-.9*d,-6.93+.7*d,.143*(1-2*k)+.106*sin(2*pi*k)-.106*rush+j*sin(37*t))
  elseif i<442 then return nil
  elseif i<562 then
    local t=time-8.48
    local u=t/4
    local a,r,d=S(.313,.775,u),S(.59,1,u),S(-.057,.376,u)
    local pitch=mix(.358-.056*d,1.57,a)
    local shake=.011*bell(u,.09,.049)+.019*bell(u,.304,.032)
    local lead=bell(u,.491,.054)-.82*bell(u,.582,.055)
    local x=(-.385+1.34*d)*(1-a)+.172*lead+shake*sin(39*t)
    local y=.843+.234*d+a*2.33+11.75*r+shake*sin(27*t)
    local z=2.99-.556*d*(1-a)
    return frame(x,y,z,x+(.49-.39*d)*(1-a)+.564*lead,y+sin(pitch)*8,z-cos(pitch)*8,
      -.047+.097*d+.364*a+.209*r+shake*cos(53*t))
  elseif i<878 then
    local function point(x,y,z)
      return head[1]*x+head[2]*y+head[3]*z+head[4],
             head[5]*x+head[6]*y+head[7]*z+head[8],
             head[9]*x+head[10]*y+head[11]*z+head[12]
    end
    if i<690 then
      local t=time-12.48
      local u=t/4.266667
      if u<.307 then
        -- Head-local point of interest follows the rolling ruby and ear hinge.
        local arc=S(.023,.309,u)
        local pull=arc*(.78+.22*arc)
        local x,y,z=point(.185+.308*pull,.157-.195*pull*pull,.119+.201*pull)
        local phase=2.36*(t-.109)
        local a,b,c=rz(-2.9*pull*.011,.31*pull*.011,.385*.011,.03)
        a,b,c=ry(a,b,c,-.094+.071*sin(phase*2.12))
        a,b,c=rx(a,b,c,.092)
        a,b,c=rz(a+.004,b-.031,c+.006,.059*sin(phase))
        a,b,c=rx(a,b,c,-.477-.91*cos(phase)*math.exp(-1.3*math.max(0,t-.308)))
        a,b,c=ry(a,b,c,1.02)
        a,b,c=point(.086+.915*a,.004+.915*b,.052+.915*c)
        return frame(x,y,z,a,b,c,-.147+.093*pull)
      end
      local push=S(.332,.95,u)
      local age,duration=t-(t<3 and 1.94 or 3.32),t<3 and .43 or .48
      local exhale=S(-.112,.066,age)*(1-S(.125,duration+.09,age))
      local brace=S(.368,.417,u)-S(.452,.528,u)
      local x,y,z=point(.532,-.063,.292-.055*push+.044*exhale)
      local a,b,c=point(.022,-.012,.116)
      b=b+.48*(1.393-head[8])+.009*brace-.008*exhale
      c=c+.011*sin(5.2*t+.2)+.015*(1-push)
      return frame(mix(x,a-.031+.096*push,.49),mix(y,b-.06,.49),mix(z,c+.529,.49),a,b,c,
        .055+.022*sin(t*6.81)+.057*brace-.071*exhale)
    elseif i<810 then
      local t=time-16.746667
      local u=t/4
      if u<.532 then
        local hush=S(1.79,1.925,t)
        local x,y,z=point(.425,-.052,.208+.11*u)
        local a,b,c=point(.012,-.019+.012*S(.54,.908,t)+.003*sin(t*7.41)*(1-hush),.086)
        return frame(x,y,z,a,b,c,-.022+.021*sin(5.6*t)*(1-hush))
      end
      local step=S(.55,.976,u)
      return frame(-.343+.61*step,1.357+.13*step,1.217-.243*step,
        head[4]+.086-.172*step,head[8]-.061+.06*step,head[12],.096*(1-step))
    end
    local u=(time-20.746667)/2.266667
    if u<.553 then
      local slide,reach=S(0,.584,u),S(.413,.566,u)
      return frame(.483-.556*slide,1.367+.163*slide,1.263+.063*slide,
        head[4]+.133-.11*slide+.123*reach,1.466-.051*slide-.105*reach,.026,.051-.071*slide-.032*reach)
    elseif u<.813 then
      local snap=S(.55,.693,u)
      return frame(.397+.124*snap,1.147-.012*snap,.49-.16*snap,.641+.034*snap,1.066,-.184,-.038-.101*snap)
    end
    local retreat=S(.816,1.011,u)
    return frame(.041-.134*retreat,1.379,1.452+.11*retreat,.094+.054*retreat,1.319,-.17,-.054*(1-retreat))
  elseif i<926 then
    local u=(time-23.013333)/1.6
    local track,slide=S(.014,.643,u),1-S(.008,.229,u)
    local rebound=math.exp(-math.max(0,u-.237)*24)*S(.211,.244,u)
    local relief=sin(track*pi)
    return frame(.124-.566*track+.124*relief,1.191-.141*track+.013*rebound*cos(86*u),.798-.51*track-.067*relief,
      -.142-.271*track+.114*slide-.072*relief,1.067-.007*track,-.167,
      .136*(1-track)+.031*rebound-.006*bell(u,.512,.043))
  else
    local t=time-24.613333
    local portrait=.52*S(1.78,2.141,t)+.48*S(2.56,3.27,t)
    return frame(-.134*portrait,1.436-.051*portrait,4.32,0,1.436,0,0)
  end
end
local data=assert(require("Dora").Content:load("Native/Aim.bin"))
local aim={}
-- Positions of the runner's head joint, followed by moving focal anchors.
local heads={}
for i=562,877 do
  heads[i]={string.unpack("<ffffffffffff",data,1+48*(i-562))}
end
for k=1+48*316,#data,22 do
  local i,x,y,z,d,e=string.unpack("<I2fffff",data,k)
  aim[i]={x,y,z,d,e}
end
return function(i)
  local q=aim[i]
  local x,y,z,d,e=0,0,0,0,0
  if q then x,y,z,d,e=table.unpack(q) end
  if i<303 then return clinic(i,x,y,z) end
  if i<344 then
    local reflection=street(i)
    -- Directional lights only need rotation, independent of the eye anchor.
    reflection.clinic=clinic(i,0,0,0)
    return reflection
  end
  if i<1026 then return street(i,heads[i]) end
  if i<1996 then return academy(i,x,y,z,d,e) end
end
