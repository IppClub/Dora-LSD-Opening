-- Periodic noise field. Each octave needs only the two
-- bracketing slices. Interpolate in x and y once per lattice plane.
return function()
  local seed = 22037
  local function lattice(k)
    local values = {}
    for i = 0, k*k*k-1 do
      seed = (seed*1664525+1013904223) & 0xffffffff
      values[i] = (seed>>8)/16777216
    end
    return values
  end
  local function field(values,k,step,channel)
    local mask, weight = k-1, {}
    for i=0,63 do
      local u = i%step/step
      weight[i] = u*u*(3-2*u)
    end
    local function at(x,y,z)
      if channel==3 then x,y,z=z+3,x+2,y
      elseif channel==4 then x,y,z=y,z+1,x+5 end
      return values[(x&mask)+k*((y&mask)+k*(z&mask))]
    end
    local rows = {}
    local function slice(z,out)
      for y=0,64//step do
        for x=0,64//step-1 do
          local a,b=at(x,y,z),at(x+1,y,z)
          local base=y*64+x*step
          for i=0,step-1 do rows[base+i]=a+weight[i]*(b-a) end
        end
      end
      for y=0,63 do
        local base=y//step*64
        for x=0,63 do
          local a,b=rows[base+x],rows[base+64+x]
          out[y*64+x]=a+weight[y]*(b-a)
        end
      end
      return out
    end
    local lower,upper={},slice(0,{})
    return function(z)
      if z%step==0 then lower,upper=upper,slice(z//step+1,lower) end
      return lower,upper,weight[z]
    end
  end
  local a,b,c,d=lattice(4),lattice(8),lattice(16),lattice(32)
  local coarse,medium,fine,grain=field(a,4,16),field(b,8,8),field(c,16,4),field(d,32,2)
  local windX,windY,windZ=field(b,8,16),field(b,8,16,3),field(b,8,16,4)
  local planes,plane={},{}
  local char,floor=string.char,math.floor
  for z=0,63 do
    local A,B,u=coarse(z)
    local C,D,v=medium(z)
    local E,F,w=fine(z)
    local G,H,t=grain(z)
    local I,J=windX(z)
    local K,L=windY(z)
    local M,N=windZ(z)
    for i=0,4095 do
      local density=.465*(A[i]+u*(B[i]-A[i]))+.301*(C[i]+v*(D[i]-C[i]))
                  +.157*(E[i]+w*(F[i]-E[i]))+.077*(G[i]+t*(H[i]-G[i]))
      plane[i+1]=char(floor(255*density),floor(255*(I[i]+u*(J[i]-I[i]))),
        floor(255*(K[i]+u*(L[i]-K[i]))),floor(255*(M[i]+u*(N[i]-M[i]))))
    end
    planes[z+1]=table.concat(plane)
  end
  return table.concat(planes)
end
