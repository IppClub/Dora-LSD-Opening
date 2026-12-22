-- Optional local GLB actions, sampled at absolute film frames (30 fps).
-- edits.redwing.clip={path="Redwing.glb",name="Salute",first=1820,last=1995,
--   blend=8,speed=1,weight=1,loop=false}
-- blend is measured in frames at BOTH ends. A mask table, e.g.
-- mask={J_Bip_C_Head=1,J_Bip_C_Neck=.5}, leaves all unlisted bones alone.
-- A clip must use the project's joint order and translation-only bind pose.
-- Protect the wrist chains while a prop is animated on its own track.
-- Explicit spec.freeHands=true lets the director replace that blocking.
local function locked(bone)
  return bone=="Root" or bone=="J_Bip_C_Hips" or bone=="J_Bip_C_Spine"
    or bone=="J_Bip_C_Chest" or bone=="J_Bip_C_UpperChest"
    or bone:find("Shoulder") or bone:find("Arm") or bone:find("Hand")
    or bone:find("Index") or bone:find("Thumb") or bone:find("Ring")
    or bone:find("Middle") or bone:find("Little")
end
local unpack=string.unpack
local max=math.max
-- Keep only referenced channels in memory. Geometry, images and other
-- actions become collectible as soon as the actor is configured.
local function read(spec,model)
  local D=require("Dora")
  local data=assert(D.Content:load(spec.path),"Cannot load "..spec.path)
  local magic,version,size,n,kind=unpack("<c4I4I4I4c4",data)
  assert(magic=="glTF" and version==2 and size==#data and kind=="JSON" and n<=size-28,"Expected GLB 2.0")
  local doc=assert(D.json.decode(data:sub(21,20+n)))
  local len,tag,start=unpack("<I4c4",data,21+n)
  assert(tag=="BIN\0" and start+len-1==size,"Missing GLB binary chunk")
  local action
  for _,a in ipairs(doc.animations or {}) do
    if a.name==spec.name then action=a;break end
  end
  assert(action,"Missing GLB action "..tostring(spec.name))
  local labels=assert(require("Joints")[model],model)
  local order=assert(doc.skins[1].joints)
  local count=0
  for _ in pairs(labels) do count=count+1 end
  assert(count==#order,"Incompatible skeleton for "..model)
  local byNode,bones={},{}
  for j,id in ipairs(order) do
    local node=doc.nodes[id+1]
    assert(labels[node.name]==j-1,"Incompatible joint order for "..model)
    local q,s=node.rotation,node.scale
    assert(not node.matrix and (not q or q[1]==0 and q[2]==0 and q[3]==0 and math.abs(q[4])==1)
      and (not s or s[1]==1 and s[2]==1 and s[3]==1),"Expected translation-only bind pose")
    local b={bind=node.translation or {0,0,0},locked=not not locked(node.name)}
    byNode[id],bones[j]=b,b
  end
  local attrs={}
  local function attribute(id,width)
    local a=doc.accessors[id+1]
    assert(a and a.type==({[1]="SCALAR",[3]="VEC3",[4]="VEC4"})[width] and
      a.componentType==5126 and not a.normalized and not a.sparse and a.count>0,"Invalid GLB animation accessor")
    if attrs[id] then return attrs[id] end
    local view=doc.bufferViews[a.bufferView+1]
    local base,off,stride=view.byteOffset or 0,a.byteOffset or 0,view.byteStride or width*4
    assert(view.buffer==0 and base>=0 and off>=0 and stride>=width*4 and
      base+view.byteLength<=len and off+(a.count-1)*stride+width*4<=view.byteLength,"Truncated GLB animation")
    local values={}
    for i=0,a.count-1 do
      for j=0,width-1 do
        local v=unpack("<f",data,start+base+off+stride*i+4*j)
        assert(math.abs(v)<math.huge,"Nonfinite GLB key")
        if width==1 then assert(v>=0 and (i==0 or v>values[i]),"Unordered GLB times") end
        values[#values+1]=v
      end
    end
    attrs[id]=values
    return values
  end
  local duration,used=0,0
  for _,c in ipairs(action.channels) do
    local b,path=byNode[c.target.node],c.target.path
    if b and path~="weights" then
      assert(path=="rotation" or path=="translation","Unsupported joint channel "..path)
      local sampler=action.samplers[c.sampler+1]
      local mode=sampler.interpolation or "LINEAR"
      assert(mode=="LINEAR" or mode=="STEP" or mode=="CUBICSPLINE","Unsupported GLB interpolation")
      local width=path=="rotation" and 4 or 3
      local times=attribute(sampler.input,1)
      local v=attribute(sampler.output,width)
      assert(not b[path] and #v==#times*width*(mode=="CUBICSPLINE" and 3 or 1),"Invalid GLB key count")
      b[path]={times=times,v=v,width=width,mode=mode}
      duration=max(duration,times[#times])
      used=used+1
    end
  end
  assert(used>0,"No joint channels in "..spec.name)
  return {duration=duration,native=D.RenderBatch._cineClip(bones)}
end

return function(edits,names,models,curve)
  local cine=require("Cine3D")
  local labels=require("Joints")
  local cache,rigs={},{}
  local function motion(spec,model,name)
    local key=model.."\0"..spec.path.."\0"..spec.name
    cache[key]=cache[key] or read(spec,model)
    local action=cache[key]
    local mask
    if spec.mask then
      mask={}
      for label,w in pairs(spec.mask) do
        mask[assert(labels[model][label],label)+1]=curve(w)
      end
    end
    local function at(age,frame)
      local speed=spec.speed or 1
      local t=age/30*math.abs(speed)
      if spec.loop and action.duration>0 then t=t%action.duration end
      if speed<0 then t=action.duration-t end
      local protect=name=="redwing" and not spec.freeHands and
        ((frame>=1368 and frame<1554) or (frame>=1593 and frame<1618) or frame>=1772)
      return action.native,t,protect
    end
    return {first=spec.first,last=spec.last,fade=spec.blend,mask=mask,weight=curve(spec.weight),sample=at}
  end
  local function vector(v)
    if type(v)=="function" then return v end
    local function axis(x)
      local c=curve(x)
      if type(c)=="number" then return function() return c end end
      return c
    end
    local x,y,z=axis(v[1]),axis(v[2]),axis(v[3])
    return function(t) return {x(t),y(t),z(t)} end
  end
  for i,name in ipairs(names) do
    local e=edits[name] or {}
    local model=models[i]
    local count=0
    for _ in pairs(labels[model]) do count=count+1 end
    local layers,goals={},{}
    if e.clip then layers[1]=motion(e.clip,model,name) end
    for _,spec in ipairs(e.clips or {}) do layers[#layers+1]=motion(spec,model,name) end
    for j,g in ipairs(e.ik or {}) do
      goals[j]={joint=assert(labels[model][g.joint],g.joint),weight=curve(g.weight),
        target=vector(g.target),pole=vector(g.pole)}
    end
    rigs[i]=cine.rig(count,layers,goals)
  end
  return cine.rigs(rigs)
end
