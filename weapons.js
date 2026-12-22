import {loadImage as sheet} from './assets.js';

// Both the campaigns and The Belfry use these image layers and registration points.
const {hypot, sin, cos, abs, max, min, PI:pi} = Math;
const clamp = (v,a,b) => max(a,min(b,v));
const mix = (a,b,t) => a+(b-a)*t;
function canvas(width,height) {
 const layer = document.createElement('canvas');
 layer.width=width;
 layer.height=height;
 return layer.getContext('2d');
}
function smooth(start, end, value) {
 const t = clamp((value-start)/(end-start), 0, 1);
 return t*t*(3-2*t);
}
// Coordinates below are registration points in the original ImageGen sheets.
// Extract the front and rear sights independently so the level is visible
// through the aperture, with the post fixed to the camera ray.
function cutout(sheet, x, y, width, height, keep) {
 const layer = canvas(width, height);
 layer.drawImage(sheet, x, y, width, height, 0, 0, width, height);
 const pixels = layer.getImageData(0, 0, width, height);
 const rgba = pixels.data;
 for (let row = 0; row < height; row++) {
  for (let column = 0; column < width; column++) {
   const alpha = (row * width + column) * 4 + 3;
   if (rgba[alpha] < 115 || (keep && !keep(x+column, y+row))) rgba[alpha] = 0;
  }
 }
 layer.putImageData(pixels, 0, 0);
 return layer.canvas;
}

export async function loadWeaponArt(campaign=false) {
 const modernReady=campaign?Promise.all(['primaries','support','optics'].map(
  key=>sheet('art/modern-'+key+'.webp'))).catch(error=>{
   console.warn('Modern sheets unavailable',error);return null;
  }):null;
 const [equipment, shoulderArt, handArt, supplySheet, flashArt, atlas] = await Promise.all([
  sheet('art/weapons.webp'), sheet('art/shoulder.webp'), sheet('art/long-arms.webp'),
  sheet('art/supplies.webp'), sheet('art/flash.webp'), sheet('art/arsenal.webp')
 ]);

 const modernSheets=await modernReady;
 const sightParts = {
  rifle: cutout(shoulderArt, 0, 764, 1086, 684),
  ring: cutout(equipment, 318, 376, 62, 76, (x,y) => {
   const radius = hypot(x-348.5, y-408.5);
   return radius > 20.5 && (radius < 29.8 || (y > 420 && abs(x-349) < 20));
  }),
  front: cutout(equipment, 79, 202, 32, 54,
   (x,y) => y >= 231 || x < 87 || x > 101),
  rear: cutout(equipment, 512+220, 330, 86, 38, (x,y) => {
   const localX = x-512;
   if (localX < 223 || localX > 303 || y < 333) return false;
   if (localX >= 253 && localX <= 273 && y < 350) return false;
   return y >= 337 || (localX > 225 && localX < 300);
  }),
  slide: cutout(equipment, 512, 382, 512, 642, (x,y) => {
   const localX = x-512;
   if (y < 478) return localX >= 216 && localX <= 335;
   if (y < 520) return localX > 170 || y > 503;
   return true;
  }),
  blade: cutout(equipment, 91, 215, 8, 23),
  glint: cutout(equipment, 191, 376, 5, 5)
 };

 const pickupArt = {
  clip: cutout(supplySheet, 54, 140, 563, 532),
  magazine: cutout(supplySheet, 725, 43, 294, 638),
  casing: cutout(supplySheet, 1222, 209, 235, 456),
  empty: cutout(supplySheet, 1614, 389, 544, 277)
 };
 const armFrames = [0,1].map(i => cutout(handArt, 512*i, 0, 512, 1536));
 const cuff = cutout(handArt, 128, 362, 289, 936,
  (x,y)=>y>368+max(0,x-253)*.34 || x<222);
 const flashFrames = [[326,348],[823,445],[324,919],[913,997]].map(([x,y]) =>
  cutout(flashArt, x-210, y-210, 420, 420));
 const handled = [0,1,2].map(i => cutout(equipment, 512*i, 0, 512, 1024,
  (x,y) => i!==1 || y < 843 - max(0,x-756)*.51));

 // Standard Colt uses the same grip and slide without the suppressor.
 const colt = cutout(handled[1],0,0,512,1024,(x,y) =>
  y>348 || (x>=134 && y>=290 && (x-134)*.75+y>=318));

 function muzzleLight(c, x, y, radius, {shotAge:age,lower}) {
  if (age < 0 || age >= .082 || lower>.5) return;
  const index = age < .028 ? 0 : age < .053 ? 2 : 3;
  c.save();
  c.globalAlpha = 1 - age/.09;
  c.globalCompositeOperation = 'lighter';
  c.drawImage(flashFrames[index],x-radius,y-radius,radius*2,radius*2);
  c.restore();
 }

 function sightPicture(c, x, y, lift, frame) {
  const {height:H, pistol, kick} = frame;
  // Uniform screen scale. The sleeves can run under the lower bezel on phones.
  const recoil = kick*kick;
  const unit = H/500;
  const travel = (1-lift)**1.6;
  const displacement = travel * (pistol ? 165 : 194);
  c.save();
  c.translate(x, y);
  c.scale(unit,unit);
  c.translate(displacement, travel * (pistol ? 197 : 232));
  const approachScale = 1 - .66*travel;
  c.scale(approachScale,approachScale);
  muzzleLight(c,0,-4,pistol ? 21 : 61,frame);
  const parts = sightParts;
  if (!pistol) c.drawImage(parts.front, -16, -14, 32, 51);
  c.drawImage(parts.blade,-3.5,0,7,22);
  c.drawImage(parts.glint,-2.5,0,5,4);
  if (pistol) {
   c.translate(0, recoil*14);
   c.drawImage(parts.slide, -155, 18, 286, 359);
   c.drawImage(parts.rear, -39, -2, 78, 27);
  } else {
   c.translate(displacement*.2, recoil*4);
   c.drawImage(parts.rifle, -181, 29, 362, 228);
   c.drawImage(parts.ring, -38, -40, 77, 94);
  }
  c.restore();
 }

 function looseBrass(c, x, y, lift, {height:H,shotAge:age,lastClip,lower}) {
  if (age < 0 || age > .52 || lower>.5) return;
  const origin = mix(.225, .065, lift);
  c.save();
  c.translate(x+H*(origin + age*1.48), y+H*(.15-age*1.7+age*age*4.6));
  c.rotate(age*29);
  c.drawImage(pickupArt.casing,-H*.006,-H*.013,H*.012,H*.026);
  c.restore();
  if (lastClip && age>.03) {
   c.save();
   c.translate(x+H*(origin+age*.61),y+H*(.18-age*2.61+age*age*6.3));
   c.rotate(-age*18);
   c.drawImage(pickupArt.empty,-H*.034,-H*.019,H*.068,H*.038);
   c.restore();
  }
 }

 // The hands are separate sprite frames. Register the thumb against the
 // moving object so the grip stays in contact through the seating motion.
 function supportingHand(c, x, y, index, right, size, angle) {
  const [thumbX,thumbY] = [[364,213],[374,247]][index];
  c.save();
  c.translate(x,y);
  c.rotate(angle);
  c.scale(right ? -size : size, size);
  c.drawImage(armFrames[index],-thumbX,-thumbY);
  c.restore();
 }

 function rifleReload(c, t) {
  const reach = smooth(.22,.47,t);
  const seat = smooth(.46,.59,t);
  const withdraw = smooth(.64,.84,t);
  const x = 252 + 700*(1-reach) + 710*withdraw;
  const y = 282 - 120*(1-reach) + 117*seat + 100*withdraw;
  if (t > .22 && t < .84) {
   c.save();
   c.translate(x,y);
   c.rotate(-.24+seat*.13);
   const exposed = clamp((394-y)/123,0,1);
   if (exposed > 0) {
    const sprite = pickupArt.clip;
    c.drawImage(sprite,0,0,sprite.width,sprite.height*exposed,-61,0,122,123*exposed);
   }
   c.restore();
   supportingHand(c,x+63,y+78+16*seat,withdraw>.18 ? 1 : 0,true,.90,-.55);
  }
 }
 function pistolMagazine(c,t) {
  const fall = smooth(.18,.42,t);
  if (fall > 0 && fall < 1) {
   c.save();
   c.translate(205-57*fall,829+fall*557);
   c.rotate(.03+.15*fall);
   c.drawImage(pickupArt.magazine,-49,-210,102,225);
   c.restore();
  }
  const align = smooth(.32,.51,t);
  const push = smooth(.50,.61,t);
  const grip = 830 + 242*(1-push) + 440*(1-align);
  if (t > .32 && t < .74) {
   c.drawImage(pickupArt.magazine,153-44*(1-align),grip-214,100,222);
  }
 }
 function pistolHand(c,t) {
  if (t < .31 || t >= .91) return;
  const align = smooth(.32,.51,t);
  const push = smooth(.50,.61,t);
  const rack = smooth(.62,.735,t);
  const release = smooth(.77,.91,t);
  const x = 193-75*(1-align)+97*rack-420*release;
  const y = 1010+440*(1-align)-172*push-416*rack+315*release;
  const frame = t < .66 ? 0 : 1;
  supportingHand(c,x,y,frame,false,.97,.28-.08*rack);
 }

 function hipView(c, x, y, lift, t, drop, frame) {
  const {pistol,id,kick,bob,speed,lean,width:W,height:H} = frame;
  const show = smooth(0,.20,t) - smooth(.8,1,t);
  const hit = (smooth(.49,.59,t)-smooth(.59,.68,t));
  const recoil = kick*kick;
  const sway = (sin(bob)*min(speed,5)*.003-lean*.008)*(1-lift);
  const bounce = abs(cos(bob))*min(speed,5)*.0016*(1-lift);
  const [muzzleX,muzzleY] = id==='colt' ? [152,301] : pistol ? [89,215] : [95,220];
  // Bring the stock inboard on narrow phones, keeping the art proportional.
  const narrow = smooth(.9,.45,W/H);
  const homeX = (pistol ? .097 : .077) - narrow*.135;
  const moveX = mix(homeX, -.036, lift);
  const moveY = mix(pistol ? .116 : .065,.012,lift);
  const side = mix(moveX, pistol ? .032-narrow*.132 : -.115-narrow*.066, show);
  const height = mix(moveY, pistol ? -.143 : .015, show);
  const angle = lift*.49 + narrow*.175*(1-lift) + show*(pistol ? -.12 : -.14) - recoil*.078;
  const scale = (pistol ? .00078 : .0009) * H * (1 + lift*.08 + recoil*.02);
  c.save();
  c.translate(x + H*(side+sway), y + H*(height+drop+bounce+.018*hit-.035*recoil));
  c.rotate(angle);
  c.scale(scale,scale);
  c.translate(-muzzleX,-muzzleY);
  if (t && pistol) pistolMagazine(c,t);
  c.drawImage(id==='colt' ? colt : handled[+pistol],0,0);
  if (pistol) {
   c.save();
   c.translate(333,738);
   c.rotate(-.35);
   c.scale(-1.71,1.71);
   c.drawImage(cuff,-148,-22);
   c.restore();
  }
  if (!t) muzzleLight(c,muzzleX,muzzleY,id==='colt' ? 103 : pistol ? 58 : 130,frame);
  if (t) {
   if (pistol) pistolHand(c,t);
   else rifleReload(c,t);
  }
  c.restore();
 }


 // Coordinates are measured on the original sheet. The front post, rather
 // than the bounds of the receiver, is the datum for all three aimed poses.
 const arsenal={};
 for(const [id,left,right,mx,my,post,tip,mag] of [
  ['thompson',0,515,65,78,255,593,[190,205,52,232]],
  ['trench',515,1007,534,68,759,592,null],
  ['bar',1007,1536,1025,67,1278,598,[1205,244,72,170]]
 ]){
  const hip=cutout(atlas,left,0,right-left,506);
  const sights=cutout(atlas,left,520,right-left,504);
  const belowWell=(x,y)=>x>=mag[0]&&x<mag[0]+mag[2]&&
    y>=mag[1]+(x-mag[0])*(id==='bar'?.72:.48);
  const magazine=mag && cutout(atlas,...mag,belowWell);
  const empty=mag && cutout(atlas,left,0,right-left,506,(x,y)=>!belowWell(x,y));
  arsenal[id]={hip,sights,mx:mx-left,my,post:post-left,tip:tip-520,magazine,empty,
    magX:mag && mag[0]-left,magY:mag && mag[1]};
 }

 function longArm(c,x,y,lift,t,frame){
  const {height:H,id,kick,speed,bob,lean,lower,shotAge}=frame;
  const gun=arsenal[id], shotgun=id==='trench';
  const pump=shotgun?smooth(.19,.34,shotAge)-smooth(.35,.52,shotAge):0;
  const change=smooth(0,.22,t)-smooth(.76,1,t);
  const recoil=kick*kick;
  const drift=(sin(bob)*min(speed,5)*.003-lean*.008)*(1-lift);
  const bounce=abs(cos(bob))*min(speed,5)*.0016*(1-lift);
  c.save();
  if(lift>.58 && !change){
   const scale=H*.00126*(1+.018*recoil);
   c.translate(x,y+H*(.006+.18*(1-lift)-.035*recoil+.68*lower+.038*pump));
   c.scale(scale,scale);
   c.drawImage(gun.sights,-gun.post,-gun.tip);
   muzzleLight(c,0,0,shotgun?108:76,frame);
  }else{
   const scale=H*.00172;
   c.translate(x+H*(.077+drift-.09*lift-.21*change+.035*pump),
               y+H*(.072+bounce+.17*lift+.68*lower-.12*change-.029*recoil+.055*pump));
   c.rotate(.23+.20*lift+.16*change-.045*recoil);
   c.scale(scale,scale);
   c.translate(-gun.mx,-gun.my);
   if(gun.magazine && change){
    const {magX,magY,magazine,empty}=gun;
    // Slide the original magazine out of the well, then seat its replacement.
    const drop=smooth(.2,.37,t)-smooth(.49,.62,t);
    c.drawImage(empty,0,0);
    c.drawImage(magazine,magX,magY+drop*250);
   }else c.drawImage(gun.hip,0,0);
   if(!t)muzzleLight(c,gun.mx,gun.my,shotgun?92:66,frame);
  }
  c.restore();
 }

 // Each pose has its own registration. Source coordinates are in the
 // full ImageGen sheets, not in the cropped cell (reserve/MODERN.md).
 const modern={}, optics=[], icons={};
 if(modernSheets){
  const [primary,support,rims]=modernSheets;
  for(const [id,img,x0,x1,mx,my,col,post,tip,join,kind,mag] of [
   ['l119',primary,0,507,30,103,0,262,655,694,0,[186,295,52,178]],
   ['mp5sd',primary,507,993,521,130,1,764,654,696,6,[684,301,57,179]],
   ['l129',primary,993,1536,1007,116,2,1277,680,752,3,[1187,319,62,125]],
   ['bullpup',support,0,512,50,96,0,259,634,673,0],
   ['shotgun',support,512,1024,565,124,1,767,613,0,6],
   ['lmg',support,1024,1536,1082,110,2,1284,616,672,6]
  ]){
   const hip=cutout(img,x0,0,x1-x0,504);
   const ads=cutout(img,col*512,512,512,512,(_,y)=>y>=join);
   const gun=modern[id]={hip,ads,mx:mx-x0,my,post:post-col*512,tip:tip-512,kind};
   if(mag){
    const [x,y,w,h]=mag;
    gun.mag=cutout(img,x,y,w,h);
    gun.empty=cutout(img,x0,0,x1-x0,504,(u,v)=>u<x||u>=x+w||v<y||v>=y+h);
    gun.magX=x-x0;gun.magY=y;
   }
   const icon=canvas(128,40);
   icon.drawImage(hip,0,0,hip.width,504,39,-2,50,50);
   icons[id]=icon.canvas;
  }
  // Pin the transparent aperture, not the outer housing, to the camera.
  const centers=[[205,192],[625,213],[1048,210],[216,636],[631,633],[1044,644],
                 [201,1027],[616,1005],[1040,1030]];
  centers.forEach(([cx,cy],i)=>{
   const x=(i%3)*418,y=Math.floor(i/3)*418;
   optics.push({img:cutout(rims,x,y,418,418),x:cx-x,y:cy-y});
  });
 }
 function drawOptic(c,i,x,y,scale){
  const o=optics[i];
  c.drawImage(o.img,x-o.x*scale,y-o.y*scale,418*scale,418*scale);
 }
 function modernView(c,x,y,lift,t,frame){
  const {height:H,id,shotAge,kick,bob,speed,lower,lean,optic=0}=frame;
  const g=modern[id],pump=id==='shotgun',quiet=id==='mp5sd';
  const cycle=pump?smooth(.12,.31,shotAge)-smooth(.32,.51,shotAge):0;
  const recoil=kick*kick*(quiet?.52:pump?1.25:1);
  const sway=(sin(bob)*min(speed,5)*.003-lean*.007)*(1-lift);
  const bounce=abs(cos(bob))*min(speed,5)*.002*(1-lift);
  const reload=smooth(0,.25,t)-smooth(.74,1,t);
  c.save();
  if(lift>.57&&!t){
   // The marksman optic takes over at full zoom in drawScope.
   if(g.kind===3&&frame.aim>=.85){c.restore();return;}
   c.translate(x,y+H*(.31*(1-lift)+lower*.68+cycle*.055-.024*recoil));
   const scale=H*(pump?.00133:.00158);
   c.scale(scale,scale);
   c.drawImage(g.ads,-g.post,-g.tip);
   const i=g.kind+optic;
   const k=[.30,.33,.31,.39,.41,.43,.30,.32,.32][i];
   const off=pump?9:0;
   drawOptic(c,i,0,off,k);
   if(g.kind===0)c.drawImage(redDot,-4,-4,8,8);
   if(g.kind===6&&optic!==2&&!pump)c.drawImage(post,-5,0,10,36);
   if(!quiet)muzzleLight(c,0,-8,pump?83:48,frame);
  }else{
   c.translate(x+H*(.078+sway-.102*lift-.19*reload+.035*cycle),
               y+H*(.075+bounce+.16*lift+lower*.7-.114*reload-.019*recoil+.05*cycle));
   c.rotate(.17+.18*lift+.24*reload-.04*recoil);
   c.scale(H*.00153,H*.00153);
   c.translate(-g.mx,-g.my);
   if(t&&g.mag){
    const drop=smooth(.18,.35,t)-smooth(.48,.62,t);
    c.drawImage(g.empty,0,0);
    c.drawImage(g.mag,g.magX-drop*20,g.magY+drop*330);
   }else c.drawImage(g.hip,0,0);
   if(!quiet&&!t)muzzleLight(c,g.mx,g.my,pump?85:58,frame);
  }
  c.restore();
 }
 const post=modernSheets&&cutout(modernSheets[0],759,654,11,39);
 const redDot=modernSheets&&cutout(modernSheets[1],762,608,11,11);

 // Timers supplied by the active game are in seconds for shotAge and normalized
 // 0..1 for reload, lowering, knife swing and aim. No game state is mutated here.
 function draw(c, frame) {
  const {width:W,height:H,knife=0,lower=0,aim=0,reload=0}=frame;
  const x=Math.round(W/2), y=Math.round(H/2);
  if (knife>0) {
   const stroke=sin(pi*knife);
   c.save();
   c.translate(x+H*(.22-.28*stroke),H+H*(.125-.10*stroke));
   c.rotate(-.58*stroke);
   const w=H*.36;
   c.drawImage(handled[2],-w/2,-2*w,w,2*w);
   c.restore();
   return;
  }
  const lift=smooth(0,1,aim);
  if(modern[frame.id])modernView(c,x,y,lift,reload,frame);
  else if (arsenal[frame.id]) longArm(c,x,y,lift,reload,frame);
  else if (lift>.56) sightPicture(c,x,y,lift,frame);
  else hipView(c,x,y,lift,reload,.7*lower,frame);
  looseBrass(c,x,y,lift,frame);
 }
 return {draw,icons,drawOptic};
}
