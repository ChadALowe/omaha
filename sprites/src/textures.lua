-- Aseprite Lua: hand-built tiling 64x64 textures for OMAHA '44
local OUT = "sprites/"
local N=64
local floor,min,max=math.floor,math.min,math.max
local function hash(a,b,c) local v=math.sin(a*127.1+b*311.7+(c or 0)*74.7)*43758.5453 return v-floor(v) end
local B
local function mul(c,f) return {min(255,max(0,floor(c[1]*f+.5))),min(255,max(0,floor(c[2]*f+.5))),min(255,max(0,floor(c[3]*f+.5)))} end
local function mix(a,b,t) return {floor(a[1]+(b[1]-a[1])*t+.5),floor(a[2]+(b[2]-a[2])*t+.5),floor(a[3]+(b[3]-a[3])*t+.5)} end
local function set(x,y,c) B[(y%N)*N+(x%N)]=c end
local function get(x,y) return B[(y%N)*N+(x%N)] end
local function fill(c) for i=0,N*N-1 do B[i]=c end end
local bay={{0,8,2,10},{12,4,14,6},{3,11,1,9},{15,7,13,5}}
local function bayer(x,y) return bay[(y%4)+1][(x%4)+1]/16 end
local function save(name,w,h)
  w=w or N h=h or N local spr=Sprite(w,h) local img=spr.cels[1].image
  for y=0,h-1 do for x=0,w-1 do local c=B[y*N+x] img:putPixel(x,y,app.pixelColor.rgba(c[1],c[2],c[3],255)) end end
  spr:saveAs(OUT.."src/"..name..".aseprite") spr:saveAs(OUT..name..".png") spr:close() end
local function speckle(amt,seed) for y=0,N-1 do for x=0,N-1 do local h=hash(x,y,seed) if h<amt then set(x,y,mul(get(x,y),.82)) elseif h>1-amt then set(x,y,mul(get(x,y),1.16)) end end end end

-- Periodic value noise keeps weathering continuous at the tile edges.
local function mottling(x,y,sx,sy,seed)
  local ix,iy=floor(x/sx),floor(y/sy)
  local fx,fy=x/sx-ix,y/sy-iy
  fx,fy=fx*fx*(3-2*fx),fy*fy*(3-2*fy)
  local a,b=ix%(N/sx),(ix+1)%(N/sx)
  local c,d=iy%(N/sy),(iy+1)%(N/sy)
  local top=hash(a,c,seed)*(1-fx)+hash(b,c,seed)*fx
  local bot=hash(a,d,seed)*(1-fx)+hash(b,d,seed)*fx
  return top*(1-fy)+bot*fy
end

-- ---------------------------------------------------------------- STONE (ashlar blocks, moss, cracks)
B={} fill({120,112,98})
local rows={10,12,9,11,10,12} local y0=0
local base={{150,140,120},{132,124,108},{160,148,126},{120,112,100},{142,128,106}}
for ri,rh in ipairs(rows) do
  local cuts={} local x=floor(hash(ri,1)*10) while x<N+30 do cuts[#cuts+1]=x x=x+14+floor(hash(ri,x)*14) end
  for ci=1,#cuts-1 do
    local xa,xb=cuts[ci],cuts[ci+1] local col=base[1+floor(hash(ri,ci,5)*#base)] col=mul(col,.9+hash(ci,ri,9)*.2)
    for y=0,rh-1 do for x=xa,xb-1 do
      local lx,ly=x-xa,y local c=col
      if y==0 or lx==0 then c=mul(col,1.32) elseif y==rh-1 or x==xb-1 then c=mul(col,.58) elseif y==1 or lx==1 then c=mul(col,1.14) elseif y==rh-2 or x==xb-2 then c=mul(col,.8) end
      if hash(x,y0+y,3)<.16 then c=mul(c,.84) elseif hash(x,y0+y,4)>.9 then c=mul(c,1.12) end
      set(x,y0+y,c) end end
  end
  y0=y0+rh end
-- mortar darkening and moss in lower rows, a few cracks
for y=0,N-1 do for x=0,N-1 do if y>44 and hash(x,y,8)<(y-44)/70 and hash(x/3,y/3,2)>.45 then set(x,y,mix(get(x,y),{74,92,52},.7)) end end end
for k=1,3 do local cx,cy=floor(hash(k,3)*60),floor(hash(k,4)*50) for i=0,7 do set(cx+floor(i*.6*(hash(k,i)>.5 and 1 or -1)),cy+i,mul(get(cx,cy),.45)) end end
save("tex_stone")

-- ---------------------------------------------------------------- ROOF (curved terracotta pantiles)
B={} fill({72,32,24})
local tw,th=16,8
for r=0,7 do local off=(r%2)*8 for c=-1,4 do
  local col=mul({184,92,58},.78+hash(c,r,11)*.4) if hash(c,r,12)>.9 then col=mul({150,104,76},1) end
  for y=0,th-1 do for x=0,tw-1 do local px,py=c*tw+x+off,r*th+y
    local nx=(x-7.5)/8 local edge=(y>=th-1-math.floor(nx*nx*3)) -- rounded lower lip
    if not (y==th-1 and math.abs(nx)>.55) then
      local k=col
      if y==0 then k=mul(col,1.3) elseif y>=th-2 then k=mul(col,.55) elseif y>=th-4 then k=mul(col,.8) end
      if x==0 or x==tw-1 then k=mul(k,.55) elseif x<4 then k=mul(k,1.12) elseif x>11 then k=mul(k,.84) end
      if edge then k=mul(k,.62) end
      if hash(px,py,13)<.12 then k=mul(k,.86) end
      set(px,py,k) end end end end end
for y=0,N-1 do for x=0,N-1 do if hash(x,y,14)<.02 then set(x,y,{84,104,60}) end end end
save("tex_roof")

-- ---------------------------------------------------------------- SANDBAG
B={} fill({70,58,40})
for r=0,3 do local off=(r%2)*8 for c=-1,4 do
  local col=mul({176,158,112},.88+hash(c,r,21)*.26)
  for y=0,15 do for x=0,15 do local px,py=c*16+x+off,r*16+y
    local nx,ny=(x-7.5)/8,(y-7.5)/8 local d=(math.abs(nx)^3+math.abs(ny)^3) local k=col
    if d>.8 then k=mul(col,.42) elseif d>.5 then k=mul(col,.74) elseif nx+ny<-.45 then k=mul(col,1.22) end
    if y==8 and x>3 and x<12 and (x%2==0) then k=mul(col,.6) end
    if hash(px,py,22)<.18 then k=mul(k,.9) elseif hash(px,py,23)>.93 then k=mul(k,1.1) end
    set(px,py,k) end end end end
save("tex_sandbag")

-- ---------------------------------------------------------------- CONCRETE (form lines, stains, rebar rust)
B={} fill({128,126,118})
for y=0,N-1 do for x=0,N-1 do local k={128,126,118} local h=hash(x,y,31)
  if h<.18 then k=mul(k,.84) elseif h>.93 then k=mul(k,1.16) elseif h>.8 then k=mul(k,.93) end
  local damp=mottling(x,y,8,16,32)
  local aggregate=mottling(x,y,4,4,33)
  k=mix(k,{81,84,66},max(0,damp-.25)*.64)
  k=mul(k,.93+aggregate*.18)
  set(x,y,k)
end end
for _,y in ipairs{0,21,42} do for x=0,N-1 do set(x,y,mul(get(x,y),.55)) set(x,y+1,mul(get(x,y+1),1.18)) end end
for _,x in ipairs{0,32} do for y=0,N-1 do set(x,y,mul(get(x,y),.7)) end end
for _,p in ipairs{{12,2},{44,23},{20,44},{52,6}} do for i=0,10 do local x,y=p[1]+floor(hash(i,p[1])*3),p[2]+i set(x,y,mix(get(x,y),{120,70,40},.55)) end end
for _,p in ipairs{{6,14},{38,36},{26,52}} do for i=0,9 do set(p[1]+floor(i*.5*(p[2]%2==0 and 1 or -1)),p[2]+i,mul(get(p[1],p[2]),.5)) end end
for _,p in ipairs{{6,10},{26,31},{58,52},{36,56}} do for dy=-1,1 do for dx=-1,1 do set(p[1]+dx,p[2]+dy,mul(get(p[1]+dx,p[2]+dy),.78)) end end set(p[1],p[2],mul(get(p[1],p[2]),.5)) end
save("tex_concrete")

-- ---------------------------------------------------------------- WOOD (vertical planks, grain, nails)
B={} fill({110,76,44})
for c=0,5 do local px0=c*11 local col=mul({128,88,52},.84+hash(c,41)*.34) if px0+11>N then px0=N-11 end
  for y=0,N-1 do for x=0,10 do local k=col
    if x==0 then k=mul(col,.45) elseif x==1 then k=mul(col,1.2) elseif x==10 then k=mul(col,.7) end
    local g=hash(x*2,floor(y/5)+c*7,42) if g<.18 then k=mul(k,.82) elseif g>.88 then k=mul(k,1.12) end
    set(c*11+x,y,k) end end
  local ky=floor(hash(c,43)*50)+6 for dy=-2,2 do for dx=-1,1 do set(c*11+5+dx,ky+dy,mul(col,.52)) end end set(c*11+5,ky,mul(col,.35))
  for _,ny in ipairs{3,60} do set(c*11+2,ny,{40,38,36}) set(c*11+8,ny,{40,38,36}) set(c*11+2,ny-1,{150,140,130}) set(c*11+8,ny-1,{150,140,130}) end end
for y=0,N-1 do set(0,y,mul(get(0,y),.5)) end
for _,y in ipairs{0,32} do for x=0,N-1 do set(x,y,mul(get(x,y),.6)) end end
save("tex_wood")

-- ---------------------------------------------------------------- METAL (steel plates, rivets, rust)
B={} fill({78,82,88})
for y=0,N-1 do for x=0,N-1 do local k={78,82,88} local h=hash(x,y,51)
  if hash(x,floor(y/2),52)<.1 then k=mul(k,1.15) end if h<.14 then k=mul(k,.86) end set(x,y,k) end end
for _,py in ipairs{0,32} do for x=0,N-1 do set(x,py,mul(get(x,py),.45)) set(x,py+1,mul(get(x,py+1),1.3)) end end
for _,px in ipairs{0,32} do for y=0,N-1 do set(px,y,mul(get(px,y),.5)) set(px+1,y,mul(get(px+1,y),1.25)) end end
for _,ry in ipairs{4,28,36,60} do for _,rx in ipairs{4,28,36,60} do
  set(rx,ry,mul(get(rx,ry),1.5)) set(rx+1,ry,mul(get(rx,ry),.9)) set(rx,ry+1,mul(get(rx,ry),.9)) set(rx+1,ry+1,{30,30,34}) set(rx-1,ry,mul(get(rx,ry),.5)) set(rx,ry-1,mul(get(rx,ry),.6)) end end
for y=0,N-1 do for x=0,N-1 do if hash(x/2,y/2,53)>.86 and hash(x,y,54)>.35 then set(x,y,mix(get(x,y),{120,66,38},.6)) end end end
for k=1,4 do local x,y=floor(hash(k,55)*58),floor(hash(k,56)*58) for i=0,6 do set(x+i,y+floor(i*.4),mul({78,82,88},1.4)) end end
save("tex_metal")

-- ---------------------------------------------------------------- HULL (grey-painted steel planks, ship/boat)
B={} fill({90,98,100})
for y=0,N-1 do for x=0,N-1 do local k={90,98,100} local h=hash(x,y,61) if h<.12 then k=mul(k,.86) elseif h>.94 then k=mul(k,1.15) end
  if (y%16)<2 then k=mul(k,(y%16==0) and .5 or 1.22) end if hash(x/2,floor(y/3),62)>.9 then k=mix(k,{110,64,40},.45) end set(x,y,k) end end
for y=0,N-1 do for x=0,N-1 do
  local wear=mottling(x,y,16,4,63)
  local rust=mottling(x,y,4,16,64)
  local k=mul(get(x,y),.8+wear*.4)
  set(x,y,mix(k,{119,81,55},max(0,rust-.54)*1.1))
end end
for _,ry in ipairs{8,24,40,56} do for rx=4,60,8 do
  set(rx,ry,mul(get(rx,ry),1.4))
  set(rx+1,ry+1,mul(get(rx,ry),.5))
end end
save("tex_hull")
print("textures done")
