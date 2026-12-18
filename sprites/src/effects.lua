-- Aseprite Lua: explosion strip (10x 64x64), smoke puff (32x32), muzzle flash (3x 32x32), spark (8x8)
local OUT = "C:/Users/ChadLowe/AppData/Local/Claude-Data/anthropicpbc.claude_fnn82j28hfe8t/scratch-workspaces/9d824f61-7d90-4165-9cb2-23047074d82c/e0e5c511-6323-4ff6-a272-bc1c2fbd81a5/scratch-2026-12-18-a51512/sprites/"
local ceil=math.ceil local floor,min,max,abs,sin,cos,sqrt,pi=math.floor,math.min,math.max,math.abs,math.sin,math.cos,math.sqrt,math.pi
local function hash(a,b,c) local v=sin(a*127.1+b*311.7+(c or 0)*74.7)*43758.5453 return v-floor(v) end
local function vn(x,y,s) local xi,yi=floor(x),floor(y) local fx,fy=x-xi,y-yi fx=fx*fx*(3-2*fx) fy=fy*fy*(3-2*fy)
  local a,b,c,d=hash(xi,yi,s),hash(xi+1,yi,s),hash(xi,yi+1,s),hash(xi+1,yi+1,s) return a+(b-a)*fx+(c-a)*fy+(a-b-c+d)*fx*fy end
local bay={{0,8,2,10},{12,4,14,6},{3,11,1,9},{15,7,13,5}}
local function bayer(x,y) return bay[(y%4)+1][(x%4)+1]/16 end
local function mix(a,b,t) return {floor(a[1]+(b[1]-a[1])*t+.5),floor(a[2]+(b[2]-a[2])*t+.5),floor(a[3]+(b[3]-a[3])*t+.5)} end
local function mul(c,f) return {min(255,floor(c[1]*f+.5)),min(255,floor(c[2]*f+.5)),min(255,floor(c[3]*f+.5))} end
local FIRE={{40,16,12},{120,30,14},{196,60,20},{236,118,34},{255,176,56},{255,224,110},{255,248,200}}
local function fireCol(h) h=max(0,min(.999,h)) local f=h*(#FIRE-1) local i=floor(f) return FIRE[i+1] end
local SMK={{22,20,20},{44,42,40},{70,67,64},{102,98,92},{136,130,122},{170,164,154}}
local function smokeCol(v) v=max(0,min(.999,v)) return SMK[floor(v*#SMK)+1] end

local function Frame(w,h) local f={w=w,h=h} for y=0,h-1 do f[y]={} end return f end
local function put(F,x,y,c) if x>=0 and x<F.w and y>=0 and y<F.h then F[y][x]=c end end
local function outline(F,col)
  local add={} for y=0,F.h-1 do for x=0,F.w-1 do if not F[y][x] then
    if (y>0 and F[y-1][x]) or (y<F.h-1 and F[y+1][x]) or (x>0 and F[y][x-1]) or (x<F.w-1 and F[y][x+1]) then add[#add+1]={x,y} end end end end
  for _,a in ipairs(add) do F[a[2]][a[1]]=col end end

local function explosion(f)
  local F=Frame(64,64) local t=f/9
  local gy=50
  -- lobes
  local fr=7+ 17*sin(min(1,t*1.9)*pi*0.5)*(1-max(0,t-.55)*1.1)           -- fireball radius
  local fcy=gy-fr*0.7-t*9
  local fl={} for k=0,6 do local a=hash(k,f,1)*6.28 local o=fr*(0.15+hash(k,2)*0.5) fl[#fl+1]={32+cos(a)*o*1.2,fcy+sin(a)*o*0.8,fr*(0.55+hash(k,3)*0.4)} end
  local sl={} if t>0.2 then local sh=(t-.15)*30 for k=0,6 do local a=hash(k,f,4)*6.28 local o=7+ (t-.15)*14*hash(k,5) sl[#sl+1]={32+cos(a)*o*1.3+ (hash(k,6)-.5)*6,fcy-sh*0.9+sin(a)*o*0.5-k*0.6,7+t*8+hash(k,7)*6} end end
  local erode=max(0,t-.62)*2.6
  for y=0,63 do for x=0,63 do
    local nz=vn(x/4.5+f*1.7,y/4.5+f*1.3,3)
    local bestF,bestFr=-1,0 for _,l in ipairs(fl) do local d=sqrt((x-l[1])^2+((y-l[2])*1.05)^2)/(l[3]*(0.78+0.44*nz)) if 1-d>bestF then bestF=1-d bestFr=l end end
    local bestS,bestSl=-1,nil for _,l in ipairs(sl) do local d=sqrt((x-l[1])^2+(y-l[2])^2)/(l[3]*(0.8+0.4*nz)) if 1-d>bestS then bestS=1-d bestSl=l end end
    local c=nil
    if bestF>0 then
      local heat=bestF*(1.7-t*1.9)+nz*.35-t*.25
      if heat>0.14 then c=fireCol(heat*0.95) else
        local l=-((x-bestFr[1])*.5+(y-bestFr[2])*.6)/bestFr[3] c=smokeCol(0.34+l*0.4+nz*.2-bestF*0.05) end
    elseif bestS>0 then
      local l=-((x-bestSl[1])*.5+(y-bestSl[2])*.6)/bestSl[3] local v=0.4+l*0.38+nz*.22
      c=smokeCol(v) local warm=max(0,(1-t*1.2))*max(0,(y-bestSl[2])/bestSl[3])*0.35 if warm>0 then c=mix(c,{210,90,30},warm*(bayer(x,y)<.6 and 1 or .5)) end
    end
    if c and erode>0 and bayer(x,y)<erode*1.1+((y>gy-14) and 0 or .08) then c=nil end
    if c and t>0.35 and y>gy+1 then c=nil end
    if c and bestF<=0.12 and bayer(x,y)>0.5+ (bestF*3) and bestF>0 then c=nil end
    if c then put(F,x,y,c) end
  end end
  -- dust skirt on the ground
  if t<0.8 then local sw=8+t*30 for x=floor(32-sw),ceil(32+sw) do local d=abs(x-32)/sw local hgt=floor((1-d)*(5-t*3)) for k=0,hgt do
      if hash(x,k,f)>.15 and not F[gy-k] or (F[gy-k] and F[gy-k][x]==nil) then put(F,x,gy-k,smokeCol(0.42+(hash(x,k,9)-.5)*.3+k*0.05)) end end end end
  -- debris chunks and sparks
  if t<0.7 then for i=0,10 do local a=-pi*(0.05+hash(i,1,7)*0.9) local sp=(6+hash(i,2,7)*20)*t*1.7 local x=32+cos(a)*sp*1.4 local y=gy-8+sin(a)*sp+ (t*t*20*hash(i,3,7))
    local c=(i%3==0) and {255,200,80} or {44,32,26} put(F,floor(x),floor(y),c) if i%2==0 then put(F,floor(x)+1,floor(y),mul(c,.8)) end end end
  -- shockwave ring (first frames)
  if f<=2 then local r=10+f*9 for a=0,40 do local ang=a/40*6.28 local x,y=32+cos(ang)*r*1.15,gy-2+sin(ang)*r*0.28 if bayer(floor(x),floor(y))<.55 then put(F,floor(x),floor(y),{255,244,210}) end end end
  if f<=1 then local r=4+f*5 for y=-r,r do for x=-r,r do if x*x+y*y<=r*r then put(F,32+x,gy-6-f*2+y,(x*x+y*y<r*r*.45) and {255,250,225} or {255,222,120}) end end end end
  if t<0.9 then outline(F,{30,22,20}) end
  return F end

local function smokePuff()
  local F=Frame(32,32)
  local lobes={{16,17,10},{10,15,7},{22,14,7.5},{15,9,7},{18,22,6}}
  for y=0,31 do for x=0,31 do
    local best,bl=-1,nil local nz=vn(x/3,y/3,8)
    for _,l in ipairs(lobes) do local d=sqrt((x-l[1])^2+(y-l[2])^2)/(l[3]*(0.82+0.36*nz)) if 1-d>best then best=1-d bl=l end end
    if best>0 then local lit=-((x-bl[1])*.5+(y-bl[2])*.6)/bl[3] local v=0.72+lit*.28+(nz-.5)*.22-(1-best)*.1
      if bayer(x,y)<(0.1-best)*3 then v=nil end
      if v then v=max(.35,min(1,v)) local g=floor(255*v) put(F,x,y,{g,g,g}) end end end end
  return F end

local function muzzle(i)
  local F=Frame(32,32) local n=5+i local base=hash(i,1,9)*6.28
  for k=0,n-1 do local a=base+k/n*6.28+(hash(k,i,2)-.5)*.5 local len=(k%2==0) and (9+hash(k,i,3)*6) or (5+hash(k,i,4)*4)
    for s=0,len,0.5 do local w=(1-s/len)*((k%2==0) and 2.4 or 1.6) local px,py=16+cos(a)*s,16+sin(a)*s
      local c=(s/len<.3) and {255,250,225} or (s/len<.6) and {255,214,90} or {240,130,36}
      local r=w for yy=floor(py-r),ceil(py+r) do for xx=floor(px-r),ceil(px+r) do if (xx+.5-px)^2+(yy+.5-py)^2<=r*r+.2 then put(F,xx,yy,c) end end end end end
  for y=-3,3 do for x=-3,3 do if x*x+y*y<=9 then put(F,16+x,16+y,(x*x+y*y<=4) and {255,255,240} or {255,236,160}) end end end
  outline(F,{120,50,16}) return F end
local function spark() local F=Frame(8,8) for y=0,7 do for x=0,7 do local d=sqrt((x-3.5)^2+(y-3.5)^2) if d<3.6 then local v=floor(255*(1-d/4)^0.8) put(F,x,y,{v,v,v}) end end end return F end

local function save(name,frames,w,h)
  local spr=Sprite(w*#frames,h) local img=spr.cels[1].image
  for i,F in ipairs(frames) do for y=0,h-1 do for x=0,w-1 do local c=F[y][x] if c then img:putPixel((i-1)*w+x,y,app.pixelColor.rgba(c[1],c[2],c[3],255)) end end end end
  spr:saveAs(OUT.."src/"..name..".aseprite") spr:saveAs(OUT..name..".png") spr:close() end
local ex={} for f=0,9 do ex[#ex+1]=explosion(f) end save("explosion",ex,64,64)
save("smoke",{smokePuff()},32,32)
save("flash",{muzzle(0),muzzle(1),muzzle(2)},32,32)
save("glow",{spark()},8,8)
print("effects done")
