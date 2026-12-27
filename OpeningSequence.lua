-- Real-time cut. Plays entirely from local assets.
local D=require("Dora")
local keys=D.Keyboard
local names={"入舱","同步","俯瞰","街区","逃离","喘息","回望","","门锁","乌云","学院","卸下斗篷",
  "辅助机","催促","抗议","开仓","取枪","启动","","长廊","警戒","闪回","凝视","载入","门启","瞄准"}

return function(options)
  options=options or {}
  local score=require("Soundtrack")
  local root,gate=D.Node(),D.Node()
  D.Director.ui:addChild(root)
  local black=D.DrawNode()
  root:addChild(black)
  root:addChild(gate)
  local stage=require("Stage")(gate,true)
  local count,rate=stage.count,stage.rate
  local vsync,limited,target,idled=D.View.vsync,D.App.fpsLimited,D.App.targetFPS,D.App.idled
  -- Let the audio clock drive the cut. A second sync to a variable-refresh
  -- display can quantize the 30 Hz pose stream to a lower rate.
  D.View.vsync=false
  D.App.targetFPS,D.App.fpsLimited,D.App.idled=60,true,true
  root:slot("Cleanup",function()
    D.View.vsync=vsync
    D.App.targetFPS,D.App.fpsLimited,D.App.idled=target,limited,idled
    score.stop()
  end)
  local frame=-1
  local playing,started,finished=false,false,false
  local x,baseTime,lastTime=0,0,0
  local function label(size,y,colour)
    local node=assert(D.Label("sarasa-mono-sc-regular",size))
    node.y,node.color3=y,D.Color3(colour)
    root:addChild(node,5)
    return node
  end
  local title=label(32,26,0xfff1ce)
  title.text="灵 数 奇 缘    /    序 幕"
  local msg=label(16,-22,0x82ced7)
  msg.text="加载场景"
  local bar=D.DrawNode()
  root:addChild(bar,3)
  local tip=label(17,-317,0xeeeeff)
  local function fit()
    local s=D.App.bufferSize
    local zoom=math.min(s.width/1280,s.height/720)
    if zoom<=0 then return end
    root.scaleX,root.scaleY=zoom,zoom
    local w,h=s.width/zoom,s.height/zoom
    black:clear()
    black:drawRect(D.Rect(-w/2,-h/2,w,h),D.Color(0xff03060f))
  end
  fit()
  root:gslot("AppChange",function(e) if e=="Size" then fit() end end)
  local help=false
  local function updateControls()
    bar:clear()
    tip.visible=help or finished
    if not help then
      if finished then tip.text="空格  重播      H  镜头导航" end
      return
    end
    local id=stage.shot(frame)
    local position=math.max(0,frame)/rate
    tip.text=string.format("%02d   %s     %02d:%02d / 01:06      空格  播放暂停      ← →  切镜      J K  逐帧      A D  视差      R  重播      H  隐藏",
      id,names[id],position//60,math.floor(position)%60)
    bar:drawRect(D.Rect(-555,-340,1110,48),D.Color(0xe20c1423))
    bar:drawRect(D.Rect(-555,-340,1110*(frame+1)/count,2),D.Color(0xffffd197))
  end
  local function paint(index,shift)
    index=math.min(count-1,math.max(0,index))
    if frame==index and shift==x then return end
    local prev=frame
    frame,x=index,shift
    local before=D.App.runningTime
    local draws=stage.show(frame,x)
    if help then updateControls() end
    if options.onFrame then options.onFrame(frame,prev,draws,D.App.runningTime-before) end
  end
  local function pause()
    if playing then score.pause() end
    playing=false
  end
  local function play(i)
    if i or finished then
      pause()
      paint(i or 0,0)
      assert(score.play(frame/rate),"配乐加载失败")
    else
      paint(frame,0)
      assert(score.play(),"配乐恢复失败")
    end
    lastTime=score.now()
    baseTime=D.App.runningTime-lastTime
    finished,playing=false,true
    updateControls()
  end
  local function seek(i)
    pause()
    finished=false
    paint(i,0)
    updateControls()
    score.stop()
  end
  local function toggle()
    if playing then pause()
    elseif finished then play(0)
    elseif score.now()==0 then play(frame)
    else play() end
  end
  local function nextShot(step)
    local _,k=stage.shot(frame)
    local i=stage.marks[math.min(#stage.marks,math.max(1,k+step))].first
    if playing then play(i) else seek(i) end
  end
  local function start()
    local ok,progress=stage.ready()
    if not ok then
      if progress>0 then msg.text="预热材质    "..math.floor(progress*100).."%" end
      return
    end
    title.visible,msg.visible=false,false
    started=true
    play(0)
  end
  tip.visible=false
  local controls=D.Node()
  root:addChild(controls)
  controls:onTapBegan(function(t)
    if not started or not t.first or controls.width <= 0 then return end
    local x=t.location.x/controls.width
    if t.location.y>controls.height*.84 then
      if x<.5 then play(0) else help=not help;updateControls() end
    elseif x<.25 then nextShot(-1)
    elseif x>.75 then nextShot(1)
    else toggle() end
  end)
  local pad=D.Controller
  root:schedule(function(dt)
    controls.size=D.Size(D.App.bufferSize.width/root.scaleX,D.App.bufferSize.height/root.scaleY)
    if not started then start(); return false end
    if keys:isKeyDown("H") or pad:isButtonDown(0,"y") then help=not help;updateControls() end
    if keys:isKeyDown("Space") or pad:isButtonDown(0,"a") then toggle() end
    if keys:isKeyDown("Left") or pad:isButtonDown(0,"dpleft") then nextShot(-1) end
    if keys:isKeyDown("Right") or pad:isButtonDown(0,"dpright") then nextShot(1) end
    if keys:isKeyDown("J") or pad:isButtonDown(0,"leftshoulder") then seek(frame-1) end
    if keys:isKeyDown("K") or pad:isButtonDown(0,"rightshoulder") then seek(frame+1) end
    if keys:isKeyDown("R") or pad:isButtonDown(0,"x") then play(0) end
    local dir=(keys:isKeyPressed("D") and 1 or 0)-(keys:isKeyPressed("A") and 1 or 0)
    if dir~=0 and stage.shot(frame)~=24 then
      pause()
      paint(frame,math.max(-.018,math.min(.018,x+.022*dir*math.min(dt,.1))))
    end
    if playing then
      -- The mixer advances a block at a time. Interpolate its clock at
      -- display refresh and gently correct drift without losing short accents.
      local audio=score.now()
      local t=D.App.runningTime-baseTime
      local drift=audio-t
      if math.abs(drift)>.1 then
        baseTime=D.App.runningTime-audio
        t=audio
      else
        baseTime=baseTime-drift*.07
      end
      lastTime=math.max(t,lastTime)
      local target=math.floor(lastTime*rate)
      if audio>=score.duration then target=count-1 end
      -- A late display tick can catch up on the next refresh. Only skip
      -- ahead on a prolonged stall such as resuming the app from sleep.
      if target-frame<=6 then target=math.min(frame+1,target) end
      paint(target,0)
      if audio>=score.duration and frame==count-1 then
        playing,finished=false,true
        updateControls()
        if options.onEnd then options.onEnd() end
      end
    end
    return false
  end)
  return {root=root,stage=stage,play=play,seek=seek,toggle=toggle,step=nextShot,
    current=function() return frame,playing end}
end
