-- Aseprite Lua: paints OMAHA '44 soldier sprite sheets (8 frames of 64x64)
local OUT = "sprites/"
local W,H=64,64
local B
local floor,ceil,sqrt,min,max,cos,sin=math.floor,math.ceil,math.sqrt,math.min,math.max,math.cos,math.sin
local function hash(x,y)
  local n=sin(x*127.1+y*311.7)*43758.5453
  return n-floor(n)
end
local function newbuf() local b={} for y=0,H-1 do b[y]={} end return b end
local function set(x,y,c) x=floor(x) y=floor(y) if x>=0 and x<W and y>=0 and y<H then B[y][x]=c end end
local function get(x,y) x=floor(x) y=floor(y) if x<0 or x>=W or y<0 or y>=H then return nil end return B[y][x] end
local bay={{0,8,2,10},{12,4,14,6},{3,11,1,9},{15,7,13,5}}
local function bayer(x,y) return bay[(y%4)+1][(x%4)+1]/16 end
local function mul(c,f) return {min(255,floor(c[1]*f+.5)),min(255,floor(c[2]*f+.5)),min(255,floor(c[3]*f+.5))} end
local function ramp(c) return {mul(c,.5),mul(c,.78),mul(c,1.04),mul(c,1.34)} end
local function tone(v,x,y) v=v+(bayer(x,y)-.5)*.28 if v>.72 then return 4 elseif v>.12 then return 3 elseif v>-.5 then return 2 else return 1 end end
local function ell(cx,cy,rx,ry,pal,o) o=o or {}
  for y=floor(cy-ry),ceil(cy+ry) do for x=floor(cx-rx),ceil(cx+rx) do
    local dx,dy=(x+.5-cx)/rx,(y+.5-cy)/ry local d=dx*dx+dy*dy
    if d<=1 and (not o.ymax or y<=o.ymax) and (not o.ymin or y>=o.ymin) then
      local light=-(dx*.58+dy*.58)+sqrt(1-d)*.32-.13
      local t=tone(light,x,y)
      if o.edge and d>.8 then t=max(1,t-1) end
      set(x,y,pal[t])
    end
  end end
end
local function cap(x0,y0,x1,y1,r0,r1,pal,o) o=o or {} r1=r1 or r0
  local m=max(r0,r1)+1 local vx,vy=x1-x0,y1-y0 local l2=vx*vx+vy*vy
  for y=floor(min(y0,y1)-m),ceil(max(y0,y1)+m) do for x=floor(min(x0,x1)-m),ceil(max(x0,x1)+m) do
    local px,py=x+.5,y+.5 local t=0 if l2>0 then t=max(0,min(1,((px-x0)*vx+(py-y0)*vy)/l2)) end
    local dx,dy=px-(x0+vx*t),py-(y0+vy*t) local r=r0+(r1-r0)*t local d=sqrt(dx*dx+dy*dy)
    if d<=r then
      local edge=d/r
      local light=-(dx*.63+dy*.55)/r+sqrt(max(0,1-edge*edge))*.22-.12
      local tn=o.flat or tone(light,x,y)
      if o.edge and edge>.75 then tn=max(1,tn-1) end
      set(x,y,pal[tn])
    end
  end end
end
local function rect(x,y,w,h,c) for j=0,h-1 do for i=0,w-1 do set(x+i,y+j,c) end end end
local function srect(x,y,w,h,pal) for j=0,h-1 do for i=0,w-1 do
  local nx=(i+.5-w/2)/(w/2) local ny=(j+.5-h/2)/(h/2) set(x+i,y+j,pal[tone(-(nx*.6+ny*.3)*.9,x+i,y+j)]) end end end
local function line(x0,y0,x1,y1,c) local dx,dy=x1-x0,y1-y0 local s=max(math.abs(dx),math.abs(dy)) if s==0 then set(x0,y0,c) return end
  for i=0,s do set(x0+dx*i/s,y0+dy*i/s,c) end end
local function outline()
  local add={}
  for y=0,H-1 do for x=0,W-1 do if not B[y][x] then
    local n=get(x,y-1) or get(x-1,y) or get(x+1,y) or get(x,y+1)
    if n then add[#add+1]={x,y,mul(n,get(x,y-1) and .5 or .66)} end end end end
  for _,a in ipairs(add) do B[a[2]][a[1]]=a[3] end end
-- Subtle cloth weave and scuffing tied to each pose, including the helmet and kit.
local function finishUniform(X)
  for y=3,60 do for x=X-21,X+21 do
    local c=get(x,y)
    if c then
      local speck=hash(x-X,y)
      local fleck=hash(floor((x-X)/2),floor(y/2))
      set(x,y,mul(c,.98+(speck-.5)*.15+(fleck-.5)*.13))
    end
  end end
  outline()
end
local function rot(src,ang,px,py,dx,dy)
  local out=newbuf() local c,s=cos(ang),sin(ang)
  for y=0,H-1 do for x=0,W-1 do
    local ux,uy=x-px-dx,y-py-dy local sx=floor(px+c*ux+s*uy+.5) local sy=floor(py-s*ux+c*uy+.5)
    if sx>=0 and sx<W and sy>=0 and sy<H and src[sy][sx] then out[y][x]=src[sy][sx] end end end
  return out end
local function clr(c) return {c[1],c[2],c[3]} end
local function blood() return ramp({150,20,16}) end

-- ---------------------------------------------------------------- poses
local POSES={
 idle ={lk={-5,48},la={-5,57},rk={5,48},ra={5,57},hx=0,hy=0,lean=0},
 walkA={lk={-5,45},la={-4,51},rk={7,49},ra={9,57},hx=0,hy=-1,lean=0},
 walkB={lk={-7,49},la={-9,57},rk={5,45},ra={4,51},hx=0,hy=-1,lean=0},
 aim  ={lk={-6,48},la={-7,57},rk={6,48},ra={7,57},hx=-2,hy=1,lean=-1,aim=true},
 fire ={lk={-6,48},la={-7,57},rk={6,48},ra={7,57},hx=-2,hy=1,lean=-1,aim=true,fire=true},
 pain ={lk={-4,47},la={-3,56},rk={7,49},ra={9,58},hx=1,hy=-2,lean=3,pain=true},
}

local function paintLegs(P,po,X,back)
  local pants,boots=P.pantsR,P.bootsR
  local function leg(s,k,a)
    local hx=X+s*4 cap(hx,37,X+k[1],k[2],4.4,3.8,pants,{edge=true}) cap(X+k[1],k[2],X+a[1],a[2]-1,3.8,3.1,pants,{edge=true})
    if P.coat then return end
    local bx=X+a[1] ell(bx+s*0.8,a[2]+2.4,4.4,3,boots,{edge=false}) rect(floor(bx-3.5+s*0.8),floor(a[2]+4.3),8,1,boots[1]) end
  leg(-1,po.lk,po.la) leg(1,po.rk,po.ra)
  if P.coat then
    cap(X-7,34,X-7,53,3,3.4,P.coatR) cap(X+7,34,X+7,53,3,3.4,P.coatR) srect(X-9,34,18,17,P.coatR) rect(X-9,52,18,1,P.coatR[1])
    ell(X-5+po.la[1]+5,po.la[2]+2.8,4.4,3,boots) ell(X+5+po.ra[1]-5,po.ra[2]+2.8,4.4,3,boots) end
end

local function paintFront(P,pn)
  local po=POSES[pn] local X=32+po.lean B=newbuf()
  local cloth,skin=P.clothR,P.skinR
  paintLegs(P,po,32,false)
  -- torso
  ell(X,28,9.6,10.6,cloth,{edge=true}) ell(X,35,9.4,4.4,cloth)
  if P.camo then for i=0,60 do local x=X-9+hash(i,3)*18 local y=18+hash(i,5)*20 if get(x,y) then set(x,y,hash(i,9)>.5 and P.camoA or P.camoB) end end end
  -- collar + neck
  rect(X-2,17,4,3,skin[2]) rect(X-4,18,3,2,cloth[1]) rect(X+1,18,3,2,cloth[1]) set(X-4,19,P.metalR[3]) set(X+3,19,P.metalR[3])
  -- Y straps, pockets, buttons
  if not P.nostraps then cap(X-7,20,X-3,35,1.1,1.1,P.strapR,{flat=2}) cap(X+7,20,X+3,35,1.1,1.1,P.strapR,{flat=2}) end
  rect(X-8,24,5,4,cloth[1]) rect(X-7,25,3,2,cloth[3]) rect(X+3,24,5,4,cloth[1]) rect(X+4,25,3,2,cloth[3])
  for y=21,34,3 do set(X,y,P.metalR[4]) end
  -- belt, buckle, pouches
  rect(X-9,36,18,3,P.beltR[2]) rect(X-2,36,4,3,P.metalR[4]) rect(X-1,37,2,1,P.metalR[2])
  srect(X-8,35,4,5,P.pouchR) srect(X+4,35,4,5,P.pouchR)
  if P.stick then cap(X+10,37,X+11,47,1.4,1.4,P.woodR) rect(X+9,36,4,3,P.metalR[3]) end
  ell(X-11,40,2.6,3.6,P.packR)
  -- head
  local hx,hy=po.hx,po.hy
  ell(X+hx,13+hy,4.4,5,skin,{edge=false}) ell(X-4.5+hx,13.5+hy,1.2,1.8,skin) ell(X+4.8+hx,13.5+hy,1.2,1.8,skin)
  rect(X-3+hx,16+hy,6,3,skin[2]) -- jaw shadow
  P.helmet(P,X+hx,hy,false)
  local e={40,30,26} rect(X-3+hx,13+hy,2,1,e) rect(X+1+hx,13+hy,2,1,e) rect(X-3+hx,12+hy,2,1,skin[1]) rect(X+1+hx,12+hy,2,1,skin[1])
  if po.pain then rect(X-3+hx,13+hy,2,1,{230,230,220}) rect(X+1+hx,13+hy,2,1,{230,230,220}) rect(X-1+hx,17+hy,3,2,{60,24,20}) else set(X+hx,16+hy,skin[1]) rect(X-1+hx,17+hy,3,1,{120,62,48}) end
  -- arms and rifle
  local function arm(sx,sy,ex,ey,hx2,hy2) cap(sx,sy,ex,ey,3.2,2.9,cloth,{edge=true}) cap(ex,ey,hx2,hy2,2.9,2.5,cloth,{edge=true}) ell(hx2,hy2,2.2,2.2,skin) end
  local function rifle(x0,y0,x1,y1) cap(x0,y0,x1,y1,1.7,1.2,P.woodR,{edge=true}) local mx,my=x0+(x1-x0)*.55,y0+(y1-y0)*.55 cap(mx,my,x1+(x1-x0)*.28,y1+(y1-y0)*.28,.9,.9,P.metalR,{flat=2}) end
  if po.pain then
    arm(X-9,21,X-16,26,X-19,20) arm(X+9,21,X+17,24,X+20,18) rifle(X+16,40,X+9,50)
  elseif po.aim then
    rifle(X+9,24,X-13,33) arm(X+9,21,X+13,29,X+3,29) arm(X-9,21,X-12,29,X-8,32)
    if po.fire then local fx,fy=X-20,36 for i=1,5 do local a=i*1.256 line(fx,fy,fx+cos(a)*5,fy+sin(a)*4,{255,210,90}) end ell(fx,fy,2.4,2.4,{{255,240,170},{255,240,170},{255,250,220},{255,250,220}}) end
  else
    rifle(X+8,43,X-7,25) arm(X-9,21,X-12,30,X-5,32) arm(X+9,21,X+12,30,X+7,40)
  end
  finishUniform(X) return B end

local function paintBack(P,pn)
  local po=POSES[pn] local X=32+po.lean B=newbuf() local cloth,skin=P.clothR,P.skinR
  paintLegs(P,po,32,true)
  ell(X,28,9.6,10.6,cloth,{edge=true}) ell(X,35,9.4,4.4,cloth)
  -- pack, bedroll, straps, canteen, shovel
  ell(X,27.3,7.4,8.1,P.packR,{edge=true})
  cap(X-4,23,X+4,23,1.8,1.8,P.packR)
  line(X-4,25,X+4,25,P.packR[1])
  line(X-5,29,X-4,33,P.packR[2])
  line(X-3,33,X+2,34,P.packR[1])
  cap(X-7,19.5,X+7,19.5,2.1,2.1,P.extraR)
  cap(X-5,18,X-4,33,1,1,P.strapR)
  cap(X+5,18,X+4,33,1,1,P.strapR)
  set(X-4,27,P.metalR[4])
  set(X+4,27,P.metalR[3])
  cap(X+9,28,X+10,42,1.5,1.5,P.metalR,{edge=true})
  ell(X-10,38,3,4,P.extraR,{edge=true}) rect(X-11,36,2,1,P.extraR[4])
  rect(X-9,36,18,3,P.beltR[2]) for i=0,4 do rect(X-8+i*4,36,2,4,P.pouchR[3]) end
  -- head: helmet from behind
  local hx,hy=po.hx,po.hy
  ell(X+hx,15.1+hy,3.4,3.6,skin,{ymax=18+hy})
  ell(X-4.6+hx,13+hy,1,1.6,skin)
  ell(X+4.6+hx,13+hy,1,1.6,skin)
  P.helmet(P,X+hx,hy,true)
  local function arm(sx,sy,ex,ey,hx2,hy2) cap(sx,sy,ex,ey,3.2,2.9,cloth,{edge=true}) cap(ex,ey,hx2,hy2,2.8,2.4,cloth,{edge=true}) ell(hx2,hy2,2.1,2.1,skin) end
  local function rifle(x0,y0,x1,y1) cap(x0,y0,x1,y1,1.7,1.3,P.woodR,{edge=true}) cap(x0+(x1-x0)*.6,y0+(y1-y0)*.6,x1+(x1-x0)*.2,y1+(y1-y0)*.2,.9,.9,P.metalR,{flat=2}) end
  if po.pain then arm(X-9,21,X-16,27,X-19,20) arm(X+9,21,X+17,25,X+20,18) rifle(X+15,42,X+10,52)
  elseif po.aim then
    arm(X-9,21,X-13,27,X-3,23) arm(X+9,21,X+14,27,X+5,22) rifle(X+8,25,X+1,15)
  else
    rifle(X+8,43,X+12,22) arm(X-9,21,X-12,30,X-5,36) arm(X+9,21,X+12,30,X+9,37)
  end
  finishUniform(X) return B end

-- ---------------------------------------------------------------- helmets
local function mkHelmet(kind)
  return function(P,X,hy,back)
    local h=P.helR
    if kind=='stahl' then
      ell(X,9.5+hy,6.6,5.4,h,{ymax=11+hy,edge=true}) cap(X-7.4,11.2+hy,X+7.4,11.2+hy,1.3,1.3,h,{edge=true})
      if not back then cap(X-7.2,11.5+hy,X-7.4,14+hy,1.1,1.1,h) cap(X+7.2,11.5+hy,X+7.4,14+hy,1.1,1.1,h) else rect(X-6,12+hy,12,3,h[2]) end
      rect(X-3,6+hy,6,1,h[4]) if P.camo then for i=0,40 do local x=X-7+hash(i,13)*14 local y=4+hy+hash(i,17)*7 if get(x,y) and y<11+hy then set(x,y,hash(i,19)>.5 and P.camoA or P.camoB) end end end
      if not back and P.eagle then rect(X-4,9+hy,2,2,{200,200,190}) end
    elseif kind=='m1' then
      ell(X,9+hy,8.2,6.4,h,{ymax=12+hy,edge=true}) cap(X-9,12.4+hy,X+9,12.4+hy,1.4,1.4,h,{edge=true})
      for y=3,11 do for x=-8,8 do local c=get(X+x,y+hy)
        if c and hash(x,y)>.79 then set(X+x,y+hy,mul(c,.77)) end end end
      if P.snowhat then rect(X-3,5+hy,6,1,{250,250,255}) end
      if not back then set(X-7,14+hy,P.strapR[2]) set(X+7,14+hy,P.strapR[2]) cap(X-7,13+hy,X-4,18+hy,.8,.8,P.strapR,{flat=2}) cap(X+7,13+hy,X+4,18+hy,.8,.8,P.strapR,{flat=2}) end
    elseif kind=='brodie' then
      ell(X,9.5+hy,8,4.8,h,{ymax=12+hy,edge=true}) cap(X-11,12.4+hy,X+11,12.4+hy,1.8,1.8,h,{edge=true})
      rect(X-4,6+hy,8,1,h[4]) if not back then cap(X-7,13+hy,X-4,18+hy,.8,.8,P.strapR,{flat=2}) cap(X+7,13+hy,X+4,18+hy,.8,.8,P.strapR,{flat=2}) end
    elseif kind=='beret' then
      ell(X+2,9+hy,8.6,4.6,h,{ymax=12+hy,edge=true}) cap(X-7,11.5+hy,X+7,11.5+hy,1.1,1.1,h,{edge=true}) set(X+9,7+hy,h[1])
      rect(X-4,6+hy,5,1,h[4]) if not back and P.badge then rect(X-3,10+hy,3,2,P.badge) end
    elseif kind=='ushanka' then
      ell(X,8.5+hy,8.8,6.8,P.hatR,{ymax=13+hy,edge=true})
      for y=2,13 do for x=-9,9 do if get(X+x,y+hy) and hash(x*3,y*5)>.55 then set(X+x,y+hy,P.hatR[4]) end end end
      cap(X-8.6,11+hy,X-9.2,19+hy,2.2,1.6,P.hatR,{edge=true}) cap(X+8.6,11+hy,X+9.2,19+hy,2.2,1.6,P.hatR,{edge=true})
      if not back then rect(X-1,6+hy,3,3,{190,30,30}) rect(X,7+hy,1,1,{255,210,90}) end
    end
  end end

-- ---------------------------------------------------------------- characters
local function pal(t) local P={} for k,v in pairs(t) do P[k]=v end
  P.clothR=ramp(t.cloth) P.pantsR=ramp(t.pants) P.helR=ramp(t.helmet) P.skinR=ramp(t.skin) P.bootsR=ramp(t.boots or {34,31,29}) P.beltR=ramp(t.belt or {38,34,28})
  P.strapR=ramp(t.strap or {100,76,46}) P.woodR=ramp(t.wood or {112,72,42}) P.metalR=ramp({60,62,68}) P.packR=ramp(t.pack or {86,74,54}) P.extraR=ramp(t.extra or {110,100,70}) P.pouchR=ramp(t.pouch or {110,76,44})
  P.coatR=t.coat and ramp(t.coat) or nil P.hatR=t.hat and ramp(t.hat) or nil P.helmet=mkHelmet(t.kind or 'm1') return P end
local CH={}
CH.german=pal{front=true,cloth={100,108,96},pants={88,94,88},helmet={78,86,80},skin={206,160,128},kind='stahl',pouch={96,66,40},stick=true,eagle=true,pack={80,72,56},extra={92,96,72}}
CH.german_w=pal{front=true,cloth={214,218,220},pants={168,174,176},helmet={228,230,232},skin={206,160,128},kind='stahl',pouch={120,110,96},pack={150,152,150},extra={176,180,182},strap={150,140,120},belt={70,70,60},stick=false}
CH.german_ss=pal{front=true,cloth={92,106,62},pants={78,82,64},helmet={74,88,54},skin={206,160,128},kind='stahl',camo=true,camoA={52,62,40},camoB={132,118,70},pouch={90,64,38},stick=true,pack={70,70,50},extra={80,92,56}}
CH.ally=pal{cloth={128,118,80},pants={92,88,56},helmet={86,92,56},skin={204,156,122},kind='m1',pack={112,104,72},extra={160,150,112},belt={150,138,96},strap={136,124,86},pouch={150,138,96},boots={82,56,34}}
CH.ally_brit=pal{cloth={112,102,70},pants={104,94,64},helmet={92,90,62},skin={204,156,122},kind='brodie',pack={100,92,66},extra={140,128,92},belt={130,120,84},strap={122,110,76},pouch={130,120,84},boots={50,40,30}}
CH.ally_fr=pal{cloth={112,92,68},pants={66,76,102},helmet={52,60,86},skin={204,156,122},kind='beret',badge={196,40,40},pack={96,80,60},extra={96,86,70},belt={90,70,50},boots={60,44,30}}
CH.ally_su=pal{cloth={120,108,68},pants={84,86,66},helmet={100,76,54},hat={100,76,54},coat={112,100,64},skin={204,156,122},kind='ushanka',pack={96,88,60},extra={78,72,52},belt={70,56,38},boots={30,26,22}}
CH.ally_usw=pal{cloth={200,204,206},pants={190,196,198},helmet={214,218,220},skin={204,156,122},kind='m1',snowhat=true,pack={150,150,140},extra={150,156,160},belt={110,110,100},strap={150,150,140},pouch={140,140,130},boots={90,86,80}}

local function sheet(name,P,back)
  local spr=Sprite(W*8,H) local img=spr.cels[1].image
  local frames={} for i,n in ipairs{'idle','walkA','walkB','aim','fire','pain'} do frames[i]=back and paintBack(P,n) or paintFront(P,n) end
  local dying=rot(frames[6],0.68,32,60,-15,0) local dead=rot(frames[6],1.5708,32,34,-9,17)
  -- blood pool under the dead frame
  local bl=blood() local pool=newbuf()
  for y=50,62 do for x=0,62 do local nx,ny=(x-30)/29,(y-57)/6 local q=nx*nx+ny*ny if q<1 and bayer(x,y)<1.3-q*1.1 then pool[y][x]=bl[(q<.45) and 2 or 1] end end end
  for y=0,H-1 do for x=0,W-1 do if not dead[y][x] and pool[y][x] then dead[y][x]=pool[y][x] end end end
  frames[7]=dying frames[8]=dead
  for i=1,8 do for y=0,H-1 do for x=0,W-1 do local c=frames[i][y][x] if c then img:putPixel((i-1)*W+x,y,app.pixelColor.rgba(c[1],c[2],c[3],255)) end end end end
  spr:saveAs(OUT.."src/"..name..".aseprite") spr:saveAs(OUT..name..".png") spr:close() end
for _,name in ipairs{'german','german_w','german_ss','ally','ally_brit','ally_fr','ally_su','ally_usw'} do local ok,e=xpcall(function() sheet(name,CH[name],not CH[name].front) end,debug.traceback) if not ok then print(name,e) end end
print("done")
