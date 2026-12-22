-- Optional workshop preview. Before running Stage, set
-- require("Character").redwing = "path/to/Redwing.glb".
-- Other options are .wuyun = "path/to/Wuyun.glb" and
-- .yulingling = "path/to/Yulingling.glb". They can be combined.
-- The shipping scene uses its compact geometry and never opens the source GLB.
-- Overrides require unchanged triangle order, material names and skin layout.
local Character={}
-- Material -> {vertex count, index fingerprint, {stream, float stride}...}.
-- One primitive may serve a shadow, a portrait and a body pass.
local redwing={
  ["Mouth"]={343,2029637764,{370,19},{627,13},{671,19},{945,19}},
  ["Sclera"]={74,2245243605,{848,13},{851,19},{988,19}},
  ["Liner"]={260,1157999857,{628,13},{672,19},{946,19}},
  ["Lashes"]={150,1415185406,{629,13},{673,19},{947,19}},
  ["Brows"]={110,1948037360,{630,13},{674,19},{948,19}},
  ["Iris"]={122,1992831142,{849,13},{852,21},{990,21}},
  ["Glint"]={122,1768402308,{850,13},{853,19},{992,19}},
  ["Face"]={3052,306738346,{371,19},{631,13},{675,19},{949,19}},
  ["Skin.Blush"]={2145,921616096,{372,17},{632,11},{676,17}},
  ["Tunic.Satin"]={1392,1817136818,{373,17},{633,11},{985,14}},
  ["Tunic.Hem"]={290,3350824006,{374,17},{634,11}},
  ["Metal.Fringe"]={1000,78010560,{375,17},{635,11}},
  ["Tunic.Inlay"]={172,1081117053,{376,17},{636,11}},
  ["Tunic.Collar"]={500,3197831825,{377,17},{637,11}},
  ["Skirt.Lining"]={256,2820376760,{378,17},{638,11}},
  ["Skirt.Crimson"]={1242,1364146253,{379,17},{639,11}},
  ["Skirt.Wrap"]={1248,716683045,{380,17},{640,11}},
  ["Skirt.Cloud"]={264,1190692854,{381,17},{641,11}},
  ["Skirt.Bias"]={135,3386176813,{382,17},{642,11}},
  ["Metal.Hook"]={224,1741945581,{383,17},{643,11}},
  ["Metal.Sling"]={96,3735868597,{384,17},{644,11}},
  ["Belt.Leather"]={552,482493850,{385,17},{645,11}},
  ["Belt.Loops"]={128,579886533,{386,17},{646,11}},
  ["Belt.Cases"]={378,316022821,{387,17},{647,11}},
  ["Glove.Kidskin"]={813,264957288,{388,17},{648,11}},
  ["Stocking.Scarlet"]={1320,2217847777,{389,17},{649,11}},
  ["Stocking.Welt"]={176,3661050613,{390,17},{650,11}},
  ["Stocking.Drops"]={1024,753910597,{391,17},{651,11}},
  ["Stocking.Braid"]={352,3217320405,{392,17},{652,11}},
  ["Stocking.Guard"]={244,580745309,{393,17},{653,11}},
  ["Boot.Sole"]={356,3815336593,{394,17},{654,11}},
  ["Boot.Shell"]={616,4182729625,{395,17},{655,11}},
  ["Boot.Gusset"]={252,1295807061,{396,17},{656,11}},
  ["Boot.Frost"]={616,1564088589,{397,17},{657,11}},
  ["Sleeve.Silk"]={440,2364661637,{398,17},{658,11}},
  ["Sleeve.Band"]={198,2901324837,{399,17},{659,11},{986,14}},
  ["Sleeve.Rosette"]={344,3091181461,{400,17},{660,11}},
  ["Cuff.Leather"]={418,1170667405,{401,17},{661,11}},
  ["Cuff.Clasp"]={98,1363479669,{402,17},{662,11}},
  ["Glove.Patch"]={124,2354291797,{403,17},{663,11}},
  ["Stocking.Garter"]={300,3872849713,{404,17},{664,11}},
  ["Stocking.Pouch"]={202,440676165,{405,17},{665,11}},
  ["Cuff.Cord"]={660,2794264081,{406,17},{666,11}},
  ["Cuff.Ribbon"]={88,4227303757,{407,17},{667,11}},
  ["Hair.Crown"]={1080,2474706151,{408,17},{668,11}},
  ["Cap.Crown"]={1216,115641873,{827,11},{835,17},{951,17}},
  ["Cap.Emblem"]={190,1405495308,{828,11},{836,17}},
  ["Cap.Band"]={932,3342586384,{829,11},{837,17}},
  ["Hair.Fringe"]={1888,1284615637,{409,17},{669,11}},
  ["Hair.Glint"]={300,1835200098,{410,17},{670,11}},
  ["Gem.Tears"]={240,2428488781,{830,11},{838,17}},
  ["Gem.Drops"]={592,3540066861,{447,17}},
  ["Hair.Lengths"]={6060,2513332325,{831,11},{839,17}},
  ["Scarf.Silk"]={2044,4146097736,{847,17}},
  ["Scarf.Edge"]={516,4031859659,{832,11},{840,17}},
  ["Scarf.Inlay"]={88,2394448093,{833,11},{841,17}},
  ["Scarf.Braid"]={240,795069429,{834,11},{842,17}},
}

local wuyun={
  ["Brow"]={110,3505889472,{498,16}},
  ["Mouth"]={384,518087470,{499,16}},
  ["Iris"]={122,1911170755,{574,16}},
  ["EyeHighlight"]={122,709318438,{575,16}},
  ["EyeWhite"]={74,711594037,{573,16}},
  ["Face"]={3062,3951305952,{500,16}},
  ["Eyelash"]={150,2474426577,{501,16}},
  ["Eyeline"]={260,1172143756,{502,16}},
  ["EyeExtra"]={50,3871134661,{503,16}},
  ["Skin.Head"]={370,2503828990,{504,17}},
  ["Skin.Hand"]={830,263303159,{505,17}},
  ["Glove.Graphite"]={817,1848519398,{506,17}},
  ["Hair.Coal"]={2070,3089433189,{507,17}},
  ["Hair.Brush"]={1476,383004877,{508,17}},
  ["Metal.Earrings"]={1752,1400097329,{509,17}},
  ["Hide.Slouch"]={2108,110390037,{510,17}},
  ["Hide.Hatband"]={768,1968811725,{511,17}},
  ["Ivory"]={132,3974615509,{512,17}},
  ["Metal.Hatband"]={1281,586428301,{513,17}},
  ["Quill"]={675,3913490803,{514,17}},
  ["Skin.Deltoid"]={1260,2387107957,{515,17}},
  ["Ink.Sun"]={742,382713459,{516,17}},
  ["Cuff.Lining"]={98,2331999453,{517,17}},
  ["Metal.Elbow"]={84,1261714581,{518,17}},
  ["Metal.Ceramic"]={70,3449354853,{519,17}},
  ["Metal.Facets"]={64,3150316757,{520,17}},
  ["Metal.Reveal"]={96,2490684133,{521,17}},
  ["Metal.Pivots"]={840,2943013853,{522,17}},
  ["Gauntlet"]={70,3449354853,{523,17}},
  ["Metal.Knuckles"]={336,3644280537,{524,17}},
  ["Metal.Rivet"]={456,2415029577,{525,17}},
  ["Onyx.Vest"]={2450,486056362,{526,17}},
  ["Onyx.Binding"]={436,101312266,{527,17}},
  ["Onyx.Edges"]={1424,4169691029,{528,17}},
  ["Onyx.Neck"]={480,984520970,{529,17}},
  ["Onyx.Sash"]={343,2732237598,{530,17}},
  ["Robe.Shawl"]={1330,3885174090,{531,17}},
  ["Robe.Jacquard"]={1134,3368021078,{532,19}},
  ["Robe.Piping"]={1096,3068576277,{533,17}},
  ["Robe.Sleeve"]={1551,1260693735,{534,17}},
  ["Robe.Shoulder"]={128,2702295493,{535,17}},
  ["Robe.Cuff"]={192,2884291541,{536,17}},
  ["Metal.Cuff"]={376,2845454618,{537,17}},
  ["Robe.Bracelet"]={96,3264073813,{538,17}},
  ["Robe.Apron"]={527,667081687,{539,17}},
  ["Robe.Tails"]={1536,2279517341,{540,17}},
  ["Robe.TailEdges"]={704,1471878225,{541,17}},
  ["Robe.Cord"]={408,3871979037,{542,17}},
  ["Robe.Prayer"]={3032,2134432637,{543,17}},
  ["Leather.Waist"]={658,56172814,{544,17}},
  ["Leather.Edges"]={1292,4046604901,{545,17}},
  ["Leather.Stitch"]={304,2515722557,{546,17}},
  ["Leather.Loops"]={324,2277237593,{547,17}},
  ["Metal.Loops"]={240,3480329861,{548,17}},
  ["Metal.Buckle"]={456,80078621,{549,17}},
  ["Buckle.Ivory"]={144,3052796501,{550,17}},
  ["Buckle.Skull"]={480,5983625,{551,17}},
  ["Buckle.Horns"]={378,3764174436,{552,17}},
  ["Buckle.Ridge"]={16,2719037141,{553,17}},
  ["Leather.Bag"]={867,3581658504,{554,17}},
  ["Leather.Clasp"]={120,4275374421,{555,17}},
  ["Metal.Bag"]={135,3555420699,{556,17}},
  ["Leather.BagStrap"]={102,2013691557,{557,17}},
  ["Breeches"]={1674,3535704007,{558,17}},
  ["Boot.Gaiter"]={1100,1678053761,{559,17}},
  ["Boot.Bindings"]={1344,2646356605,{560,17}},
  ["Metal.Bindings"]={819,2520606515,{561,17}},
  ["Boot.Greave"]={1344,20507677,{562,17}},
  ["Boot.Inlay"]={720,3391921477,{563,17}},
  ["Boot.Upper"]={864,202030881,{564,17}},
  ["Boot.Sole"]={828,79761884,{565,17}},
  ["Boot.Quarter"]={1052,4192849329,{566,17}},
  ["Boot.Tongue"]={1410,528110095,{567,17}},
  ["Metal.Patella"]={841,3443486325,{568,17}},
}
local yulingling={
  ["Mouth"]={386,4014829942,{1,16},{938,16}},
  ["Sclera"]={74,2245243605,{115,16},{987,16}},
  ["Liner"]={260,1157999857,{2,16},{939,16}},
  ["Lashes"]={150,1415185406,{3,16},{940,16}},
  ["Brows"]={110,1948037360,{4,16},{941,16}},
  ["Iris"]={122,1992831142,{116,16},{989,18}},
  ["Glint"]={122,1768402308,{117,16},{991,16}},
  ["Face"]={3052,306738346,{5,16},{942,16}},
  ["Hair.Crown"]={2640,1999819093,{6,17},{943,17}},
  ["Hair.Fall"]={7878,3720423264,{7,17}},
  ["Hair.Fringe"]={6960,2826125513,{8,17},{944,17}},
  ["Skin"]={1918,3586816565,{9,17}},
}

local cast={
  {key="redwing",parts=redwing,rig=1570255289},
  {key="wuyun",parts=wuyun,rig=3352460727},
  {key="yulingling",parts=yulingling,rig=1330671006},
}

local pack,unpack=string.pack,string.unpack
local function fingerprint(s)
  local hash=2166136261
  for i=1,#s do hash=((hash~s:byte(i))*16777619)&0xffffffff end
  return hash
end
local function readGLB(data,decode,actor)
  local magic,version,size,n,kind=unpack("<c4I4I4I4c4",data)
  assert(magic=="glTF" and version==2 and size==#data and kind=="JSON" and n<=size-28,
    "Expected a binary glTF 2.0 model")
  local doc=assert(decode(data:sub(21,n+20)))
  local len,tag,start=unpack("<I4c4",data,21+n)
  assert(tag=="BIN\0" and start+len-1==size,"Missing GLB binary chunk")
  local names={}
  for i,node in ipairs(doc.skins[1].joints) do names[i]=doc.nodes[node+1].name end
  assert(fingerprint(table.concat(names,"|"))==actor.rig,"Different skeleton or joint order for "..actor.key)
  local function attribute(id,count,width,short)
    local a=doc.accessors[id+1]
    local view=doc.bufferViews[a.bufferView+1]
    local unit=short and 2 or 4
    local bytes=width*unit
    local off=a.byteOffset or 0
    assert(not a.sparse and not a.normalized and view.buffer==0 and
      a.type==({"SCALAR","VEC2","VEC3","VEC4"})[width] and a.count==count and
      a.componentType==(short and 5123 or 5126) and (view.byteStride or bytes)==bytes,
      "Expected tightly packed GLB attributes")
    local base=view.byteOffset or 0
    assert(off>=0 and base>=0 and off+count*bytes<=view.byteLength and base+view.byteLength<=len,
      "Truncated glTF attribute")
    return data:sub(start+base+off,start+base+off+count*bytes-1)
  end
  return doc,attribute
end

-- Rebuild area-weighted vertex normals on the
-- rounded rest face, then apply the street shot's additional lip sculpt.
local function smooth(a,b,x)
  local t=math.max(0,math.min(1,(x-a)/(b-a)))
  return t*t*(3-2*t)
end
local function bell(x,mid,width)
  return math.exp(-((x-mid)/width)^2)
end
local function profile(p,soft)
  local x,y,z=unpack("<fff",p)
  local _,dy,dz=unpack("<fff",soft)
  local a,b=y+dy,z+dz
  if a>=1.462 or b<.032 then return p end
  local lower=1-smooth(1.423,1.448,a)
  return pack("<fff",x,y+lower*(.0037-.0024*bell(b,.061,.009)),
    z+smooth(.032,.075,b)*(.0018*bell(a,1.433,.009)-.0021*lower+.0014*bell(a,1.453,.0047)))
end
local function street(p,neck)
  local x,y,z=unpack("<fff",p)
  if neck then
    if y<=1.39 or math.abs(x)>=.054 or z<=.004 then return p end
    local join=smooth(1.39,1.424,y)*smooth(.004,.029,z)
    return pack("<fff",x,y+.0027*join,z+.0021*join)
  end
  if z<.035 or y<1.412 or y>1.51 then return p end
  local f=smooth(.035,.065,z)
  local corner=bell(math.abs(x),.015,.009)*bell(y,1.454,.008)
  local nose=.0031*bell(y,1.485,.011)*bell(x,0,.013)
  local pout=(.0043*bell(y,1.457,.0038)+.0036*bell(y,1.451,.0036)-.003*bell(y,1.443,.006))*bell(x,0,.012)
  return pack("<fff",x,y-.0033*f*corner,z+f*(nose+pout-.0032*bell(y,1.422,.021)*bell(x,0,.026)))
end
local function normals(positions,indices)
  local ns={}
  for i=1,#positions do ns[i]={0,0,0} end
  local function add(i,x,y,z)
    local v=ns[i]
    v[1],v[2],v[3]=unpack("<fff",pack("<fff",v[1]+x,v[2]+y,v[3]+z))
  end
  for i=1,#indices,6 do
    local a,b,c=unpack("<I2I2I2",indices,i)
    a,b,c=a+1,b+1,c+1
    local ax,ay,az=unpack("<fff",positions[a])
    local bx,by,bz=unpack("<fff",positions[b])
    local cx,cy,cz=unpack("<fff",positions[c])
    ax,ay,az=ax-bx,ay-by,az-bz
    cx,cy,cz=cx-bx,cy-by,cz-bz
    local x,y,z=cy*az-cz*ay,cz*ax-cx*az,cx*ay-cy*ax
    add(a,x,y,z);add(b,x,y,z);add(c,x,y,z)
  end
  for i,v in ipairs(ns) do
    local l=math.sqrt(v[1]^2+v[2]^2+v[3]^2)
    if l==0 then l=1 end
    ns[i]=pack("<fff",v[1]/l,v[2]/l,v[3]/l)
  end
  return ns
end
-- The academy scene mirrors lens bounds. The flashback uses per-eye bounds.
local function catchlight(positions,mirrored)
  local boxes={}
  local function coord(p)
    local x,y=unpack("<ff",p)
    if mirrored then return math.abs(x),y,1,x<0 and -1 or 1 end
    return x,y,x<0 and -1 or 1,1
  end
  for _,p in ipairs(positions) do
    local x,y,key=coord(p)
    local b=boxes[key] or {x,y,x,y}
    b[1],b[2]=math.min(b[1],x),math.min(b[2],y)
    b[3],b[4]=math.max(b[3],x),math.max(b[4],y)
    boxes[key]=b
  end
  return function(p)
    local x,y,key,s=coord(p)
    local b=boxes[key]
    assert(b[1]<b[3] and b[2]<b[4],"Degenerate iris")
    return pack("<ff",s*((2*x-b[1]-b[3])/(b[3]-b[1])),(2*y-b[2]-b[4])/(b[4]-b[2]))
  end
end

-- Her fringe rests on the headrest in the clinic. The flashback reuses the
-- same head in the taller uniform rig, registered at the eye midpoint.
local function patient(id,name,p)
  local x,y,z=unpack("<fff",p)
  if id==8 then
    local f=1-smooth(1.285,1.465,y)
    return pack("<fff",x*(1+.68*f),y,z-.267*f)
  end
  if id<938 then return p end
  if name=="Face" then
    local under=(1-smooth(1.431,1.446,y))*bell(x,0,.024)
    y=y+under*(.0053*bell(z,.029,.02)-.0017*bell(z,.058,.011)+.0011*bell(z,.073,.005))
  end
  return pack("<fff",x-.000039615,y+.077049017,z+.001069935)
end
local function primitive(out,doc,read,name,mesh,part,spec,actor)
  local count=spec[1]
  local indices=read(part.indices,doc.accessors[part.indices+1].count,1,true)
  assert(fingerprint(indices)==spec[2] and (part.mode or 4)==4,"Changed triangle order on "..name)
  local a=part.attributes
  local pos=read(a.POSITION,count,3)
  local normal=read(a.NORMAL,count,3)
  local tex=a.TEXCOORD_0 and read(a.TEXCOORD_0,count,2)
  local color=a.COLOR_0 and read(a.COLOR_0,count,3)
  local joints=read(a.JOINTS_0,count,4,true)
  local weights=read(a.WEIGHTS_0,count,4)
  local soft
  if actor.key=="redwing" and name=="Face" then
    for i,key in ipairs(mesh.extras.targetNames) do
      if key=="Soft" then soft=read(part.targets[i].POSITION,count,3) end
    end
    assert(soft,"Missing Redwing Soft morph")
  end
  local positions,skin,streetPos={},{},{}
  for i=1,count do
    local p=pos:sub(i*12-11,i*12)
    if soft then p=profile(p,soft:sub(i*12-11,i*12)) end
    positions[i]=p
    if name=="Skin.Blush" then streetPos[i]=street(p,true) end
    local j,k,l,m=unpack("<I2I2I2I2",joints,i*8-7)
    assert(math.max(j,k,l,m)<#doc.skins[1].joints,"Invalid skin index")
    skin[i]=pack("<ffff",j,k,l,m)..weights:sub(i*16-15,i*16)
  end
  local faceNormal=soft and normals(positions,indices)
  local neckNormal=name=="Skin.Blush" and normals(streetPos,indices)
  local rows={}
  for j=3,#spec do
    local id,stride=spec[j][1],spec[j][2]
    local source=positions
    if actor.key=="yulingling" and (id==8 or id>=938) then
      source={}
      for i,p in ipairs(positions) do source[i]=patient(id,name,p) end
    end
    local lens=(stride==21 or stride==18) and catchlight(source,id==852)
    for i,p in ipairs(source) do
      if id==370 or id==371 then p=street(p,false)
      elseif id==372 then p=streetPos[i]
      elseif id==951 then
        local x,y,z=unpack("<fff",p)
        local lift=smooth(1.599,1.705,y)
        p=pack("<fff",x*(1+.075*lift),y+.023*lift*(1-.64*x/.15),z)
      end
      local n=id==372 and neckNormal[i] or faceNormal and faceNormal[i] or normal:sub(i*12-11,i*12)
      local uv=tex and tex:sub(i*8-7,i*8) or ""
      local rgb=color and color:sub(i*12-11,i*12) or ""
      if stride==11 or stride==13 then rows[i]=p..uv..skin[i]
      elseif stride==14 then rows[i]=p..n..skin[i]
      else rows[i]=p..n..uv..rgb..skin[i]..(lens and lens(p) or "") end
    end
    local binary=table.concat(rows)
    assert(#binary==count*stride*4,"Unexpected layout for "..name)
    out[#out+1]=pack("<I4I4",id,#binary)..binary
  end
end

local function append(out,actor,path)
  local D=require("Dora")
  local data=assert(D.Content:load(path),"Cannot load "..path)
  local doc,read=readGLB(data,D.json.decode,actor)
  local parts,seen=actor.parts,{}
  for _,mesh in ipairs(doc.meshes) do
    for _,part in ipairs(mesh.primitives) do
      local name=doc.materials[part.material+1].name
      local spec=parts[name]
      if spec then
        assert(not seen[name],"Ambiguous mesh "..name)
        seen[name]=true
        primitive(out,doc,read,name,mesh,part,spec,actor)
      end
    end
  end
  for name in pairs(parts) do assert(seen[name],"Missing mesh "..name) end
end

function Character.build()
  local out={}
  for _,actor in ipairs(cast) do
    local path=Character[actor.key]
    if path then append(out,actor,path) end
  end
  if #out==0 then return "" end
  return pack("<c4I4","VTX1",#out)..table.concat(out)
end
return Character
