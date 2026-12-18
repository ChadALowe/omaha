-- Aseprite Lua: ground detail tiles (grayscale, 64x64, tileable) + vehicle skins and decals
local OUT = "C:/Users/ChadLowe/AppData/Local/Claude-Data/anthropicpbc.claude_fnn82j28hfe8t/scratch-workspaces/9d824f61-7d90-4165-9cb2-23047074d82c/e0e5c511-6323-4ff6-a272-bc1c2fbd81a5/scratch-2026-12-18-a51512/sprites/"
local floor,min,max,abs,sin,cos,sqrt=math.floor,math.min,math.max,math.abs,math.sin,math.cos,math.sqrt
local N=64
local function hash(a,b,c) local v=sin(a*127.1+b*311.7+(c or 0)*74.7)*43758.5453 return v-floor(v) end
local B,SZ,ALPHA
local function newb(w,h,fill) SZ=w B={} ALPHA={} for i=0,w*h-1 do B[i]=fill end end
local function mul(c,f) return {min(255,max(0,floor(c[1]*f+.5))),min(255,max(0,floor(c[2]*f+.5))),min(255,max(0,floor(c[3]*f+.5)))} end
local function set(x,y,c) B[(y%SZ)*SZ+(x%SZ)]=c end
local function get(x,y) return B[(y%SZ)*SZ+(x%SZ)] end
local function save(name,w,h,transparent)
  local spr=Sprite(w,h) local img=spr.cels[1].image
  for y=0,h-1 do for x=0,w-1 do local c=B[y*w+x] if c then img:putPixel(x,y,app.pixelColor.rgba(c[1],c[2],c[3],255)) end end end
  spr:saveAs(OUT.."src/"..name..".aseprite") spr:saveAs(OUT..name..".png") spr:close() end
local function G(v) v=min(255,max(0,floor(v+.5))) return {v,v,v} end

-- ================================================================ GROUND DETAIL TILES (128 = neutral)
-- grass: dark root pixels and lighter blades in clumps
newb(N,N,G(128))
for y=0,N-1 do for x=0,N-1 do local h=hash(x,y,1) if h<.2 then set(x,y,G(112)) elseif h>.92 then set(x,y,G(142)) end end end
for i=1,150 do local x,y=floor(hash(i,1,2)*N),floor(hash(i,2,2)*N) local len=2+floor(hash(i,3,2)*3) local lean=hash(i,4,2)>.5 and 1 or -1
  for k=0,len do set(x+floor(k*.35*lean),y-k,G(150+k*7)) end set(x,y+1,G(88)) set(x+1,y+1,G(100)) end
for i=1,14 do local cx,cy=floor(hash(i,5,2)*N),floor(hash(i,6,2)*N) for dy=-2,2 do for dx=-3,3 do if hash(cx+dx,cy+dy,3)>.5 then set(cx+dx,cy+dy,G(100)) end end end end
save("gd_grass",N,N)
-- dirt: pebbles with shadow, cracks, ruts
newb(N,N,G(128))
for y=0,N-1 do for x=0,N-1 do local h=hash(x,y,11) if h<.22 then set(x,y,G(108)) elseif h>.9 then set(x,y,G(146)) end end end
for i=1,34 do local cx,cy=floor(hash(i,1,12)*N),floor(hash(i,2,12)*N) local r=1+floor(hash(i,3,12)*2)
  for dy=-r,r do for dx=-r-1,r+1 do if dx*dx/((r+1)^2)+dy*dy/(r*r)<=1 then set(cx+dx,cy+dy,G((dx+dy<0) and 172 or 140)) end end end
  for dx=-r,r+1 do set(cx+dx,cy+r+1,G(78)) end end
for i=1,5 do local x,y=floor(hash(i,1,13)*N),floor(hash(i,2,13)*N) for k=0,9 do set(x+k,y+floor(sin(k*.9+i)*1.5),G(84)) end end
save("gd_dirt",N,N)
-- sand: ripples and shells
newb(N,N,G(128))
for y=0,N-1 do for x=0,N-1 do local r=sin((y+sin(x*.19)*3.2)*.7)*.5+.5 local v=128+(r-.5)*34+(hash(x,y,21)-.5)*14 set(x,y,G(v)) end end
for i=1,22 do local x,y=floor(hash(i,1,22)*N),floor(hash(i,2,22)*N) set(x,y,G(190)) set(x+1,y,G(170)) set(x,y+1,G(84)) end
save("gd_sand",N,N)
-- rock / shingle: voronoi slabs with dark crevices
newb(N,N,G(128))
local pts={} local CN=5 for cy=0,CN-1 do for cx=0,CN-1 do pts[#pts+1]={(cx+.15+hash(cx,cy,31)*.7)*N/CN,(cy+.15+hash(cx,cy,32)*.7)*N/CN,hash(cx,cy,33)} end end
for y=0,N-1 do for x=0,N-1 do local d1,d2,idx=1e9,1e9,1
  for i,p in ipairs(pts) do for ox=-1,1 do for oy=-1,1 do local dx,dy=x-(p[1]+ox*N),y-(p[2]+oy*N) local d=sqrt(dx*dx+dy*dy) if d<d1 then d2=d1 d1=d idx=i elseif d<d2 then d2=d end end end end
  local p=pts[idx] local v=104+p[3]*52 if d2-d1<1.5 then v=62 elseif d2-d1<3 then v=v-12 end
  if (x-p[1])+(y-p[2])<-3 then v=v+10 end v=v+(hash(x,y,34)-.5)*14 set(x,y,G(v)) end end
save("gd_rock",N,N)
-- snow: soft drifts + sparkle + wind lines
newb(N,N,G(140))
for y=0,N-1 do for x=0,N-1 do local d=sin(x*.1+sin(y*.13)*2)*.5+sin(y*.21+x*.07)*.5 local v=140+d*14+(hash(x,y,41)-.5)*8 set(x,y,G(v)) end end
for i=1,70 do local x,y=floor(hash(i,1,42)*N),floor(hash(i,2,42)*N) set(x,y,G(176)) end
for i=1,10 do local x,y=floor(hash(i,1,43)*N),floor(hash(i,2,43)*N) for k=0,6 do set(x+k,y,G(112)) end end
for i=1,6 do local cx,cy=floor(hash(i,1,44)*N),floor(hash(i,2,44)*N) for dy=-1,1 do for dx=-3,3 do set(cx+dx,cy+dy,G(112)) end end end
save("gd_snow",N,N)
-- cobblestones (Paris road)
newb(N,N,G(110))
for r=0,7 do local off=(r%2)*4 for c=-1,8 do local cx=c*8+off local base=100+hash(c,r,51)*44
  for y=0,7 do for x=0,7 do local v=base if x==0 or y==0 then v=70 elseif x==1 or y==1 then v=v+22 elseif x==7 or y==7 then v=v-24 end
    local dx,dy=x-3.5,y-3.5 if dx*dx+dy*dy>14 then v=v-16 end v=v+(hash(cx+x,r*8+y,52)-.5)*14 set(cx+x,r*8+y,G(v)) end end end end
save("gd_cobble",N,N)

-- ================================================================ VEHICLE SKINS (neutral light, tinted in game)
-- armour plate: panel seams, bolts, welds, grime
newb(N,N,G(214))
for y=0,N-1 do for x=0,N-1 do local h=hash(x,y,61) local v=214 if h<.16 then v=198 elseif h>.93 then v=228 end
  if hash(floor(x/6),floor(y/2),62)>.9 then v=v-14 end set(x,y,G(v)) end end
for _,y in ipairs{0,21,42} do for x=0,N-1 do set(x,y,G(120)) set(x,y+1,G(232)) end end
for _,x in ipairs{0,32} do for y=0,N-1 do set(x,y,G(130)) set(x+1,y,G(230)) end end
for _,y in ipairs{4,25,46} do for _,x in ipairs{5,15,25,37,47,57} do set(x,y,G(236)) set(x+1,y,G(150)) set(x,y+1,G(150)) set(x+1,y+1,G(110)) end end
for i=1,10 do local x,y=floor(hash(i,1,63)*N),floor(hash(i,2,63)*N) for k=0,5 do set(x,y+k,G(176-k*3)) end end
for i=1,6 do local x,y=floor(hash(i,1,64)*N),floor(hash(i,2,64)*N) for k=0,9 do set(x+k,y+floor(k*.3),G(236)) end end
save("tex_armor",N,N)
-- aircraft skin: aluminium/painted panels, rivet rows, access hatches
newb(N,N,G(220))
for y=0,N-1 do for x=0,N-1 do local v=220+(hash(x,floor(y/3),71)-.5)*12 if hash(x,y,72)<.07 then v=v-16 end set(x,y,G(v)) end end
for _,x in ipairs{0,16,32,48} do for y=0,N-1 do set(x,y,G(132)) set(x+1,y,G(236)) end end
for _,y in ipairs{0,32} do for x=0,N-1 do set(x,y,G(132)) set(x,y+1,G(236)) end end
for x=3,N-1,4 do for _,y in ipairs{3,35} do set(x,y,G(168)) set(x,y+1,G(120)) end end
for x=3,N-1,4 do for _,y in ipairs{14,46} do set(x,y,G(168)) end end
for _,p in ipairs{{20,8},{52,40}} do for dy=0,8 do for dx=0,9 do if dx==0 or dx==9 or dy==0 or dy==8 then set(p[1]+dx,p[2]+dy,G(150)) end end end set(p[1]+8,p[2]+4,G(120)) end
for i=1,8 do local x,y=floor(hash(i,1,73)*N),floor(hash(i,2,73)*N) for k=0,8 do set(x+floor(k*.4),y+k,G(196)) end end
save("tex_alu",N,N)
-- canvas tarp for trucks
newb(N,N,G(210))
for y=0,N-1 do for x=0,N-1 do local v=210+(hash(x,y,81)-.5)*16 if (x%8==0) then v=v-34 elseif (x%8==1) then v=v+12 end if y%32==0 then v=v-40 end set(x,y,G(v)) end end
for y=4,N-1,16 do for x=0,N-1 do set(x,y,G(150)) end end
save("tex_tarp",N,N)

-- ================================================================ DECALS (16x16, transparent where unset)
local function dnew() newb(16,16,nil) end
local function disc(cx,cy,r,c) for y=0,15 do for x=0,15 do if (x+.5-cx)^2+(y+.5-cy)^2<=r*r then B[y*16+x]=c end end end end
-- US star and bar roundel
dnew() disc(8,8,7.6,{245,245,240}) disc(8,8,6.4,{36,62,120})
local poly={} for i=0,9 do local r=(i%2==0) and 5.7 or 2.4 local a=-math.pi/2+i*math.pi/5 poly[#poly+1]={8+math.cos(a)*r,8.5+math.sin(a)*r} end
local function inpoly(px,py) local c=false local j=#poly for i=1,#poly do local xi,yi,xj,yj=poly[i][1],poly[i][2],poly[j][1],poly[j][2] if ((yi>py)~=(yj>py)) and (px<(xj-xi)*(py-yi)/(yj-yi)+xi) then c=not c end j=i end return c end
for y=0,15 do for x=0,15 do if inpoly(x+.5,y+.5) then B[y*16+x]={245,245,240} end end end
for y=7,9 do for x=0,2 do B[y*16+x]={245,245,240} B[y*16+15-x]={245,245,240} end end
save("decal_star",16,16)
-- Balkenkreuz
dnew() local W2={238,238,230} local K={18,18,18}
local function cross(c,t,l) for y=0,15 do for x=0,15 do local dx,dy=abs(x+.5-8),abs(y+.5-8) local arm=(dx<=t and dy<=l) or (dy<=t and dx<=l) if arm then B[y*16+x]=c end end end end
cross(W2,3.4,7.6) cross(K,2.4,6.6) for y=0,15 do for x=0,15 do local dx,dy=abs(x+.5-8),abs(y+.5-8) if dx<=1.2 and dy<=1.2 then B[y*16+x]=K end end end
for _,p in ipairs{{4,4},{11,4},{4,11},{11,11}} do end
save("decal_cross",16,16)
-- RAF roundel
dnew() disc(8,8,7.7,{250,200,40}) disc(8,8,6.6,{36,62,120}) disc(8,8,4.6,{240,240,235}) disc(8,8,2.4,{200,30,36})
save("decal_raf",16,16)
print("vehicles done")
